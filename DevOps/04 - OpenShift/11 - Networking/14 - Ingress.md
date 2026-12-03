# Ingress

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ingress

Anaya was the platform engineer at a general insurance company in Pune. For three years the team had run 14 microservices on a self managed Kubernetes cluster with the community NGINX ingress controller in front. Now the company had bought OpenShift, and the customer portal had to move over in a four hour Saturday window. In March about 40,000 policy holders renew their motor policies online, so the portal could not afford a bad week.

The Helm charts went in cleanly. Every pod showed *Running*, every Service had endpoints. But opening the portal URL gave a plain grey page that said *Application is not available*. The team lead suggested rewriting all 14 charts to use OpenShift Routes instead of Ingress, which meant about three days of work and a missed window. Anaya asked for 30 minutes first. The fix turned out to be one line per chart, and this lesson shows why.

![Map of this topic. A black header node, Ingress on OpenShift, points to six parts. Two meanings, the object and the operator. TLS on Ingress, the termination annotation. Router pods, HAProxy proxies traffic. Ingress at work, Anaya's cutover fix. Ingress to Route, the automatic conversion. Interview questions, what they really ask.](../images/openshift-ingress/1796025411670-768137536.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ingress Means on OpenShift

> 💡 **In one line**
> 
> Ingress on OpenShift is the way outside HTTP and HTTPS traffic reaches pods: the Ingress Operator runs HAProxy router pods, and both Kubernetes Ingress objects and OpenShift Routes tell those routers which host and path go to which Service.

The word **ingress** is used for two different things on OpenShift, and mixing them up causes most of the confusion.

- **The Ingress object:** the standard Kubernetes resource `networking.k8s.io/v1 Ingress`. You write it in your app's namespace to say "send `portal.example.in/` to the `portal` Service".
- **Cluster ingress:** the machinery that actually receives traffic. On OpenShift this is the **Ingress Operator**, which manages **IngressController** resources, and each IngressController runs a set of HAProxy based **router** pods.

On plain Kubernetes you must install an ingress controller yourself, such as NGINX, Traefik or a cloud load balancer controller. OpenShift ships one out of the box. Every cluster has an IngressController called `default` from the moment it is installed.

---

## 2. The Pieces of Cluster Ingress

A request from a customer's phone passes through four pieces before it reaches a pod.

![Request flow in two rows. First row: a browser asks for portal.apps.ocp-prod and so on, wildcard DNS sends star dot apps to the routers, and a load balancer listens on ports 80 and 443. Second row: the router pod, running HAProxy and highlighted in yellow, matches the host name, then sends the request to the app pod, the portal on port 8080, shown in black.](../images/openshift-ingress/1796025412506-45847386.png)

*The router is the only piece that knows host names. DNS and the load balancer just deliver packets to it.*

| Piece | Where it lives | What it does |
|---|---|---|
| Ingress Operator | Namespace `openshift-ingress-operator` | Watches IngressController resources and creates router deployments for them |
| IngressController `default` | Same namespace, kind `IngressController` | Declares domain, replica count, how routers are exposed, which routes they serve |
| Router pods | Namespace `openshift-ingress`, deployment `router-default` | Run HAProxy, watch Routes, proxy traffic to pod IPs directly |
| Wildcard DNS | Your DNS provider or the cloud | Points `*.apps.<cluster domain>` at the routers |
| Cluster ingress config | `ingresses.config.openshift.io/cluster` | Holds the default apps domain used for generated host names |

Notice that the router sends traffic straight to pod IPs taken from the Service's endpoints. It does not go through the Service's ClusterIP. That keeps one less hop in the path and lets features like sticky sessions work per pod.

How the routers are exposed depends on the platform. On AWS, Azure and GCP installs the IngressController uses `LoadBalancerService`, so the cloud creates a load balancer for you. On bare metal and VMware installs it often uses `HostNetwork`, which binds ports 80, 443 and 1936 (health and stats) directly on the nodes that run router pods, and an external load balancer such as F5 or HAProxy sits in front.

---

## 3. Looking at the Default Ingress Controller

Anaya's first step was to check that cluster ingress itself was healthy. These commands need cluster admin or at least read access to the operator namespaces. The outputs are from an OpenShift 4.x cluster on VMware; your names and ages will differ.

#### What is the apps domain?

```bash
oc get ingresses.config.openshift.io cluster -o jsonpath='{.spec.domain}{"\n"}'
```

*Every generated host name ends with this domain.*

```plaintext
apps.ocp-prod.insure.example.in
```

#### Which IngressControllers exist?

```bash
oc get ingresscontroller -n openshift-ingress-operator
```

```plaintext
NAME      AGE
default   212d
```

#### Are the router pods running?

```bash
oc get pods -n openshift-ingress
oc get svc -n openshift-ingress
```

```plaintext
NAME                              READY   STATUS    RESTARTS   AGE
router-default-6d9f7c8b5d-4xk2p   1/1     Running   0          9d
router-default-6d9f7c8b5d-r7m8n   1/1     Running   0          9d

NAME                      TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)                   AGE
router-internal-default   ClusterIP   172.30.128.41   <none>        80/TCP,443/TCP,1936/TCP   212d
```

Two router replicas, both ready, and only an internal Service. That matches a `HostNetwork` setup, where the external load balancer talks to the nodes directly. On a cloud install you would also see a `router-default` Service of type `LoadBalancer` with an external address.

#### Which ingress classes are available?

```bash
oc get ingressclass
```

```plaintext
NAME                CONTROLLER                      PARAMETERS                                        AGE
openshift-default   openshift.io/ingress-to-route   IngressController.operator.openshift.io/default   212d
```

This last output was the clue. The only class on the cluster was `openshift-default`. Anaya's Helm charts all said `ingressClassName: nginx`, a class nobody on this cluster was serving.

---

## 4. How an Ingress Becomes a Route

OpenShift routers do not read Ingress objects directly. They read **Routes**, the OpenShift resource you will study in the next topic. To support standard Kubernetes manifests, a controller inside the OpenShift controller manager, often called the **ingress to route controller**, watches Ingress objects and creates a matching Route for each host and path.

![Conversion flow in two rows. First row: you apply an Ingress with class openshift-default, the route controller watches Ingresses and is highlighted in yellow, and a Route is created that is owned by the Ingress, also yellow. Second row: router pods watch every Route, HAProxy reloads with a new backend, and traffic flows to the portal pods, shown in black.](../images/openshift-ingress/1796025413260-413974601.png)

*You write an Ingress, OpenShift writes the Route, and the routers act on the Route.*

Here is the corrected Ingress from Anaya's portal chart. The only change from the old cluster is the class name.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portal
  namespace: policy-portal
spec:
  ingressClassName: openshift-default
  rules:
    - host: portal.apps.ocp-prod.insure.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: portal
                port:
                  name: http
```

*A standard Kubernetes Ingress. `ingressClassName: openshift-default` hands it to the OpenShift ingress to route controller.*

- **ingressClassName:** picks who handles this Ingress. `openshift-default` means the built in conversion. A class like `nginx` with no matching controller means nothing happens at all.
- **host:** should sit under the apps domain, or under any domain whose DNS points at the routers.
- **path and pathType:** `Prefix` with `/` sends everything for that host to the Service. Routes match paths as prefixes, so Prefix is the natural fit.
- **backend.service.port.name:** using the port name `http` instead of a number keeps the Ingress valid if the number changes.

```bash
oc apply -f portal-ingress.yaml
oc get ingress,route -n policy-portal
```

```plaintext
NAME                               CLASS               HOSTS                                    ADDRESS                                          PORTS   AGE
ingress.networking.k8s.io/portal   openshift-default   portal.apps.ocp-prod.insure.example.in   router-default.apps.ocp-prod.insure.example.in   80      6s

NAME                                    HOST/PORT                                PATH   SERVICES   PORT   TERMINATION   WILDCARD
route.route.openshift.io/portal-7xk2d   portal.apps.ocp-prod.insure.example.in   /      portal     http                 None
```

The Route name is the Ingress name plus a short random suffix. You can confirm who owns it:

```bash
oc get route portal-7xk2d -n policy-portal -o jsonpath='{.metadata.ownerReferences[0].kind}{"\n"}'
```

```plaintext
Ingress
```

> **Note**
> 
> Treat generated Routes as read only. The controller keeps them in sync with the Ingress, so any manual edit to the Route is overwritten. Change the Ingress instead, or write a Route yourself if you need features Ingress cannot express.

---

## 5. TLS and Annotations on an Ingress

Ingress has a `tls` section, and OpenShift maps it onto Route TLS. With a `tls` entry and a `secretName`, the generated Route uses **edge** termination by default, which means HAProxy decrypts the traffic and sends plain HTTP to the pod. The `route.openshift.io/termination` annotation lets you ask for `reencrypt` or `passthrough` instead.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: claims
  namespace: policy-portal
  annotations:
    route.openshift.io/termination: reencrypt
spec:
  ingressClassName: openshift-default
  tls:
    - hosts:
        - claims.apps.ocp-prod.insure.example.in
      secretName: claims-tls
  rules:
    - host: claims.apps.ocp-prod.insure.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: claims
                port:
                  name: https
```

*The claims service serves HTTPS itself, so the router decrypts and then encrypts again to the pod.*

The secret must be a `kubernetes.io/tls` secret in the same namespace as the Ingress. For a reencrypt Route the router must also trust the certificate the pod presents. The simplest way is to let the OpenShift service CA issue the pod's certificate, which the routers already trust; Anaya's team did that with the `service.beta.openshift.io/serving-cert-secret-name` annotation on the Service.

---

## 6. Ingress Object or Route: Which to Write

|  | Kubernetes Ingress | OpenShift Route |
|---|---|---|
| API | networking.k8s.io/v1, portable to any Kubernetes | route.openshift.io/v1, OpenShift only |
| Who reads it | Converted to a Route by OpenShift | Read directly by the routers |
| TLS options | Edge by default, others through an annotation | Edge, passthrough and reencrypt as first class fields |
| Traffic split | Not supported by the conversion | Weighted backends for canary and blue green |
| Host name | You must set it | Generated from route name, namespace and apps domain if left empty |
| Best for | Helm charts that also run on EKS, AKS or GKE | OpenShift native apps and advanced routing |

#### More than one IngressController

Large clusters often split traffic across several IngressControllers, called **router sharding**. For example, internal admin tools get their own routers on infra nodes so a traffic spike on the public portal cannot starve them.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: internal
  namespace: openshift-ingress-operator
spec:
  domain: internal.ocp-prod.insure.example.in
  replicas: 2
  endpointPublishingStrategy:
    type: HostNetwork
  namespaceSelector:
    matchLabels:
      ingress: internal
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
```

*A second IngressController that only serves namespaces labelled ingress=internal.*

With `HostNetwork`, two router sets cannot share a node because both want ports 80 and 443, which is why this one is pinned to infra nodes. Remember that the `default` controller still serves every namespace unless you also give it a selector that excludes the internal ones.

---

## 7. Anaya's Cutover, Done Properly

Back to the Saturday window. Once Anaya saw the IngressClass list, the fix was clear and took about 20 minutes for all 14 services.

1. **Confirm the symptom:** `oc get route -n policy-portal` printed *No resources found*. No Route meant HAProxy had no backend for that host, hence the *Application is not available* page.
2. **Find the cause:** `oc get ingress -n policy-portal` showed class `nginx`, and `oc get ingressclass` showed only `openshift-default`.
3. **Fix the chart:** made the class a Helm value, set to `openshift-default` for OpenShift and `nginx` for the old cluster.
4. **Fix the hosts:** moved host names under `apps.ocp-prod.insure.example.in` and added a CNAME from the public name.
5. **Upgrade and verify:** `helm upgrade` for each chart, then checked one Route per service with `oc get route` and a `curl -I` from outside.
6. **Add TLS:** added the `tls` section with the company certificate so the portal served HTTPS.

```bash
curl -sI https://portal.apps.ocp-prod.insure.example.in/ | head -3
```

```plaintext
HTTP/1.1 200 OK
content-type: text/html; charset=utf-8
set-cookie: 1b7e3c9f0a4d2e8b6c5a7f1d3e9b0c24=8a1f3d9e2b7c4a6f0e5d1b9c3a7f2e84; path=/; HttpOnly; Secure; SameSite=None
```

That cookie with a long hex name is set by the OpenShift router for sticky sessions, which is a quick way to confirm the response really came through HAProxy.

> 💡 **What changed**
> 
> No charts were rewritten and no Routes were written by hand. Anaya stopped assuming Ingress works the same everywhere and checked which ingress class the cluster actually serves. The window closed with two hours to spare, and the March renewals ran on OpenShift.

---

## 8. Common Myths

**✅ Pros**

- Reality: standard Ingress objects work on OpenShift and are turned into Routes for you.
- Reality: the cluster already has HAProxy routers managed by the Ingress Operator.
- Reality: generated Routes are owned by the Ingress and are rebuilt from it.
- Reality: the router sends traffic to pod endpoints directly, not through the ClusterIP.

**❌ Cons**

- Myth: OpenShift ignores Ingress, so every chart must be rewritten as Routes.
- Myth: you must install the NGINX ingress controller before any app is reachable.
- Myth: you can safely tweak a generated Route by hand.
- Myth: router traffic always passes through the Service's ClusterIP.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping `ingressClassName: nginx` | No Route is created and users see Application is not available | Use `openshift-default` or make the class a chart value |
| Host outside any domain that points at the routers | DNS never reaches the cluster | Use the apps domain or add a CNAME to it |
| Editing the generated Route | The controller reverts the change | Edit the Ingress, or write your own Route |
| Expecting weighted traffic from Ingress | No canary split happens | Write a Route with alternate backends |
| Two HostNetwork controllers on the same nodes | Router pods stay Pending on port conflicts | Pin each shard to separate nodes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does external traffic reach a pod on OpenShift? | Wildcard DNS, load balancer or host network, HAProxy router, pod endpoints |
| Does OpenShift support Kubernetes Ingress? | Yes, the ingress to route controller creates Routes for class openshift-default |
| What does the Ingress Operator manage? | IngressController resources and the router deployments in openshift-ingress |
| What is router sharding? | Multiple IngressControllers with route or namespace selectors, separate router pods |
| Users see Application is not available. Where do you look? | Whether a Route exists and is admitted, the ingress class, host name and endpoints |

#### A weak answer and a strong one

> OpenShift does not use Ingress, it uses Routes, so you have to convert your YAML.

> OpenShift has cluster ingress built in. The Ingress Operator runs HAProxy router pods from the default IngressController, and wildcard DNS for the apps domain points at them. Kubernetes Ingress objects with class openshift-default are converted into Routes automatically, and the routers read those Routes. I write Ingress when a chart must stay portable and a Route when I need weighted backends or passthrough TLS. In a migration I fixed a dead portal by changing the ingress class from nginx to openshift-default.

---

## 11. Try This Today

You can do this in about 20 minutes on the free Developer Sandbox for Red Hat OpenShift, or on OpenShift Local if your laptop has enough memory.

- **Deploy an app:** `oc new-app --name hello --image=quay.io/openshift/origin-hello-openshift`.
- **Find your apps domain:** run `oc expose svc/hello`, read the host from `oc get route`, then `oc delete route hello`. Now write an Ingress for host `hello-<your namespace>.<apps domain>` with class `openshift-default`, pointing at the `hello` Service.
- **Watch the conversion:** `oc get ingress,route` and note the generated Route name and its owner.
- **Break it on purpose:** change the class to `nginx`, apply, and see the Route disappear and the page return the router's error. Then fix it.

---

## 12. Key Takeaways

- Ingress on OpenShift means both the Kubernetes Ingress object and the cluster ingress machinery run by the Ingress Operator.
- The default IngressController runs HAProxy router pods in openshift-ingress, reached through wildcard DNS for the apps domain.
- Ingress objects with class openshift-default are converted into Routes, and the routers only ever read Routes.
- A wrong ingress class silently creates nothing, so check `oc get ingressclass` first.
- Use Ingress for portable charts and Routes when you need weighted traffic or richer TLS control.
- Next up is **Routes**, which shows how to write OpenShift Routes directly, from `oc expose` to weighted backends.
