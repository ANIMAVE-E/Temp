# Cloud load balancers

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-load-balancers

Saanvi was a platform engineer at a ticket booking company in Hyderabad, running everything on a ROSA cluster in `ap-south-1`. A cricket final sale was set to open at 12 PM on a Saturday, and marketing expected 3 lakh users in the first ten minutes. Over the past year, each team had exposed its microservice with its own `type: LoadBalancer` Service, because that was the first example they found. The cluster had 11 public Network Load Balancers, and the mobile app called three of them by their raw AWS hostnames.

At 12:04 PM a developer deleted and recreated the seat map Service to fix a port typo. AWS deleted the old load balancer and built a new one with a new hostname. The app still called the old hostname. For 35 minutes, about 22,000 users saw *Unable to load seats*, and the company refunded convenience fees worth ₹6.4 lakh. In the review, Saanvi found two more problems: an internal admin API was open to the internet, and the 11 load balancers were costing about ₹48,000 a month on their own. Every one of these issues came from not knowing how OpenShift uses cloud load balancers.

![Map of this topic. A black header node labelled Cloud load balancers points to six parts. Where they appear, the API, the router and services. Request path, DNS, load balancer, router and pod. NLB, Azure, Google, what each cloud builds. Internal vs external, scope and annotations. Saanvi's sale day, 12 load balancers down to 3. And interview questions, what they really ask.](../images/openshift-cloud-load-balancers/1796028506983-432661804.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Load Balancers Do for OpenShift

> 💡 **In one line**
> 
> On AWS, Azure and Google Cloud, OpenShift asks the cloud to create real load balancers for three things, the Kubernetes API, the ingress router and any Service of type LoadBalancer, and keeps them in sync with the nodes and pods behind them.

You never click through the cloud console to build these. The installer creates the API load balancers. The **Ingress Operator** creates one for each IngressController. The **cloud controller manager** creates one for every Service of `type: LoadBalancer`, and deletes it when the Service is deleted. That last sentence caused Saanvi's outage.

---

## 2. Where Load Balancers Appear

| Load balancer | Created by | Ports | Typical scope |
|---|---|---|---|
| API (api.cluster.domain) | Installer | 6443 | External or private |
| Internal API (api-int) | Installer, self managed clusters | 6443 and 22623 | Internal only |
| Default router (*.apps) | Ingress Operator | 80 and 443 | External or internal |
| Extra IngressControllers | Ingress Operator | 80 and 443 | Your choice per controller |
| Service type LoadBalancer | Cloud controller manager | Whatever the Service lists | External unless annotated |

Port 22623 is the Machine Config Server, which new nodes call to fetch their configuration, so it must never be public. On ROSA with hosted control planes and on ARO, Red Hat or Microsoft runs the control plane side, so you mostly deal with the router and your own Services.

---

## 3. How a Request Reaches a Pod

![Request path in two rows. Top row: a user's phone calls tickets.apps.prod, wildcard DNS for *.apps points to the load balancer, highlighted in yellow, and the cloud load balancer, an NLB, listens on ports 80 and 443. Bottom row: the load balancer sends traffic to a worker node, whose NodePort leads to a router pod; the router, HAProxy, highlighted in yellow, matches the Route host; and the request reaches the app pod tickets-api, shown in black.](../images/openshift-cloud-load-balancers/1796028507924-157365697.png)

*One cloud load balancer and one wildcard DNS record serve every Route in the cluster.*

1. **DNS:** the Ingress Operator creates a wildcard record, `*.apps.<cluster domain>`, pointing at the router's load balancer.
2. **Cloud load balancer:** forwards TCP on 80 and 443 to the NodePorts of the `router-default` Service on the worker nodes.
3. **Router:** HAProxy reads the host name (or the TLS SNI) and picks the matching Route.
4. **Pod:** HAProxy sends the request straight to a ready pod endpoint behind the Route's Service.

The `router-default` Service uses `externalTrafficPolicy: Local`, so traffic only goes to nodes that run a router pod, and the client IP is preserved. In the AWS console, nodes without a router pod show as *unhealthy* targets. That is expected, not a fault.

---

## 4. Looking at Your Cluster's Load Balancers

On Saanvi's ROSA cluster the commands below gave this output; your names and ages will differ.

```bash
oc get svc -n openshift-ingress
oc get dnsrecord -n openshift-ingress-operator
```

*The router Service and the DNS record the Ingress Operator manages for it.*

```plaintext
NAME                      TYPE           CLUSTER-IP      EXTERNAL-IP                                                                PORT(S)                      AGE
router-default            LoadBalancer   172.30.84.201   a4f0c2e9b17d44e2a8c3b5d6e7f81234-6c1e2f3a4b5d6e7f.elb.ap-south-1.amazonaws.com   80:31842/TCP,443:30517/TCP   92d
router-internal-default   ClusterIP      172.30.12.77    <none>                                                                     80/TCP,443/TCP,1936/TCP      92d
NAME               AGE
default-wildcard   92d
```

```bash
oc get svc -A | grep LoadBalancer
```

*Lists every Service that owns its own cloud load balancer. Saanvi's list had 12 lines: the router plus 11 team Services.*

---

## 5. What Each Cloud Builds

|  | AWS | Azure | Google Cloud |
|---|---|---|---|
| Router and Service LBs | Network Load Balancer, or Classic on older setups | Azure Load Balancer, Standard SKU | Passthrough Network Load Balancer |
| Layer | Layer 4 TCP | Layer 4 TCP and UDP | Layer 4 TCP and UDP |
| Make it internal | aws-load-balancer-internal annotation or scope Internal | azure-load-balancer-internal annotation or scope Internal | Internal annotation or scope Internal |
| Layer 7 option | AWS Load Balancer Operator for ALB | Application Gateway, outside the cluster | External Application Load Balancer, outside the cluster |

These are all layer 4 load balancers. They forward TCP and do not read HTTP. All the HTTP work, such as host matching, TLS termination and sticky sessions, happens in the OpenShift router. If a team truly needs an AWS Application Load Balancer, the **AWS Load Balancer Operator** from OperatorHub can create ALBs from Ingress objects.

#### Choosing an NLB for the default router on AWS

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  endpointPublishingStrategy:
    type: LoadBalancerService
    loadBalancer:
      scope: External
      providerParameters:
        type: AWS
        aws:
          type: NLB
```

*Changing the type replaces the load balancer and its hostname, so do it in a maintenance window. The wildcard DNS record follows automatically.*

---

## 6. Internal and External Load Balancers

Admin tools and back office APIs should never get a public address. There are two clean ways to keep them private.

#### An internal IngressController for private HTTP apps

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: internal
  namespace: openshift-ingress-operator
spec:
  domain: intapps.prod.example.com
  replicas: 2
  endpointPublishingStrategy:
    type: LoadBalancerService
    loadBalancer:
      scope: Internal
      providerParameters:
        type: AWS
        aws:
          type: NLB
  namespaceSelector:
    matchLabels:
      ingress: internal
```

*Routes in namespaces labelled `ingress=internal` are served on a private NLB reachable only from the VPC and connected networks.*

> **Note**
> 
> Add a matching `namespaceSelector` that excludes those namespaces on the default IngressController too. Otherwise the default router also admits the same Routes, and the internal app is published on the public load balancer as well.

#### A private LoadBalancer Service for raw TCP

```yaml
apiVersion: v1
kind: Service
metadata:
  name: gate-scanner-feed
  namespace: venue
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: nlb
    service.beta.kubernetes.io/aws-load-balancer-internal: "true"
spec:
  type: LoadBalancer
  selector:
    app: gate-scanner-feed
  ports:
    - name: feed
      port: 7000
      targetPort: 7000
      protocol: TCP
```

*Only use this for protocols the router cannot carry. Without the internal annotation, the NLB is public.*

![Decision diagram. A black node asks how should traffic get in. Three white branches: public HTTP or HTTPS for web apps and APIs; internal HTTP only for admin tools and back office; raw TCP or UDP for non HTTP protocols. Each leads to a yellow answer: a Route on the default router, which shares one load balancer; an internal IngressController with scope Internal; and a Service of type LoadBalancer, one load balancer per Service.](../images/openshift-cloud-load-balancers/1796028508832-571568945.png)

*Most apps need a Route, not their own load balancer.*

---

## 7. Saanvi's Sale, Rebuilt Properly

Before the next big sale, Saanvi changed how every app was exposed.

1. **Routes for public HTTP:** 8 of the 11 Services became ClusterIP Services with edge Routes, for example `oc create route edge seat-map --service=seat-map -n booking`.
2. **Stable names:** the mobile app now calls `api.tickets.example.com`, a CNAME to the router's wildcard host, so no AWS hostname is ever hard coded again.
3. **Internal controller:** the admin API and two back office tools moved behind the internal IngressController.
4. **One raw TCP Service:** the gate scanner feed kept a private NLB, because its protocol is not HTTP.
5. **Guard rails:** a policy check in the GitOps pipeline now rejects new `type: LoadBalancer` Services without a platform team review.

> 💡 **Why it works**
> 
> A Route lives inside the cluster. Deleting and recreating a Service or Route changes nothing outside, because the cloud load balancer and the DNS name belong to the router, which stays put. Only Services of type LoadBalancer tie a cloud resource to one Service's lifetime.

The cluster went from 12 load balancers to 3: the default router, the internal router and the scanner feed. The next sale served 4.1 lakh users in the first ten minutes with no errors from the edge, and the load balancer bill fell by about ₹36,000 a month.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: most HTTP apps should share the router's load balancer through Routes.
- Reality: a LoadBalancer Service is public unless you add the internal annotation.
- Reality: unhealthy targets on nodes without router pods are normal with the Local policy.
- Reality: deleting a LoadBalancer Service deletes the cloud load balancer and its hostname.

**❌ Cons**

- Myth: every microservice needs its own load balancer.
- Myth: cloud load balancers created by OpenShift are private by default.
- Myth: unhealthy targets in the console always mean the cluster is broken.
- Myth: a load balancer hostname stays the same forever.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One LoadBalancer Service per app | Many bills, many hostnames, more public exposure | Use Routes on the shared router |
| Hard coding the AWS hostname | Recreating the Service breaks every client | Use your own DNS name as a CNAME |
| Forgetting the internal annotation | An admin API gets a public address | Annotate or use an internal IngressController |
| Internal router without exclusions | Routes also appear on the public router | Use namespaceSelector on both controllers |
| Changing the router LB type at peak time | Hostname changes during traffic | Change it in a maintenance window |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which load balancers does OpenShift create on AWS? | API, api-int on self managed, router, LoadBalancer Services |
| Route or LoadBalancer Service? | Route for HTTP through the shared router, LoadBalancer for raw TCP or UDP |
| How do you keep an app private? | Internal IngressController or internal annotation, plus namespace selectors |
| Why are some NLB targets unhealthy? | externalTrafficPolicy Local, only router nodes pass checks |
| What happens when you delete a LoadBalancer Service? | The cloud LB and its hostname are deleted |

#### A weak answer and a strong one

> I would expose each service with type LoadBalancer so it gets its own IP and scales well.

> For HTTP I use Routes on the default router, which already sits behind one cloud NLB and a wildcard DNS record. Private apps go on an internal IngressController with scope Internal, and I only create LoadBalancer Services for non HTTP protocols, always with the internal annotation unless they must be public. Clients use our own DNS names, because a recreated Service gets a new load balancer hostname. That is exactly how we fixed a sale day outage.

The strong answer separates layer 4 from layer 7, keeps private things private, and names the hostname trap from real experience.

---

## 10. Try This Today

- **Free cluster:** in the Developer Sandbox or on OpenShift Local, deploy a sample app and run `oc expose svc/<name>`, then open the Route host in a browser.
- **Read the router:** if you can, run `oc get svc -n openshift-ingress` and note the router's type and ports.
- **Compare:** create a Service of `type: LoadBalancer` on OpenShift Local and see that it stays *pending*, because there is no cloud to build one. That shows exactly whose job the load balancer is.
- **Sketch it:** draw the path from a phone to a pod for one of your own apps, naming every hop from section 3.

---

## 11. Key Takeaways

- OpenShift creates cloud load balancers for the API, each IngressController and every LoadBalancer Service.
- The default router shares one layer 4 load balancer and a wildcard DNS record across all Routes.
- Use Routes for HTTP, internal IngressControllers for private apps and LoadBalancer Services only for raw TCP or UDP.
- LoadBalancer Services are public unless annotated, and their hostname dies with the Service.
- Unhealthy targets on nodes without router pods are normal with externalTrafficPolicy Local.
- Next up is **Cloud IAM**, which explains how the cluster and its pods get cloud permissions safely through short lived credentials instead of stored keys.
