# Services

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-services

Arjun was the only platform engineer at a food delivery startup in Hyderabad, running about 40 microservices on an OpenShift cluster. One Tuesday at 12:40 PM, right in the lunch rush, the order page started throwing errors. The frontend could not reach the menu API. Nothing had crashed. The menu team had simply rolled out a new version ten minutes earlier.

It took Arjun 18 minutes to find the cause. Months ago someone had copied a pod IP, `10.128.2.15`, into the frontend config because it "worked in testing". The rollout replaced every menu pod, the new pods got new IPs, and the old address now pointed at nothing. About 3,400 orders failed, worth roughly ₹11 lakh. The fix was one small object that should have been there from day one: a Service.

![Map of this topic. A black header node named Services points to six parts: stable name and IP while pods come and go, how traffic flows through DNS, OVN and a pod, the Service YAML with selector, port and targetPort, the four Service types and OpenShift extras, working with oc using expose, describe and EndpointSlices, and interview questions.](../images/openshift-services/1796025507455-278148077.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Actually Is

> 💡 **In one line**
> 
> A Service is a Kubernetes object that gives a changing group of pods one stable name, one stable virtual IP and one port, and spreads traffic across whichever of those pods are ready right now.

Pods in OpenShift are temporary. A Deployment rollout, a node drain, a crash or an autoscaler can replace them at any time, and every new pod gets a new IP from the cluster network. A Service sits in front of them and never moves. Clients talk to the Service, and the Service finds the pods.

The Service does not find pods by name. It uses a **label selector**. Any running, ready pod in the same project whose labels match the selector becomes an endpoint of the Service. Add a pod with the right labels and it starts receiving traffic. Remove it and traffic stops going there.

> Pods are cattle with changing addresses. The Service is the address that never changes.

---

## 2. Why Pod IPs Are Not Enough

Arjun's outage is the classic reason Services exist. Here is what changes and what stays when the menu team runs `oc rollout restart deployment/menu-api`.

| Thing | Before rollout | After rollout | Safe to hard code? |
|---|---|---|---|
| Pod name | menu-api-6d9f8c7b5-4kq2x | menu-api-7c4b9d6f8-zp7mw | No |
| Pod IP | 10.128.2.15 | 10.129.0.58 | No |
| Service name | menu-api | menu-api | Yes |
| Service ClusterIP | 172.30.41.120 | 172.30.41.120 | Yes, but prefer the name |
| DNS name | menu-api.food-prod.svc.cluster.local | same | Yes |

On a default OpenShift 4 install, pod IPs come from the cluster network `10.128.0.0/14` and Service IPs come from a separate service network `172.30.0.0/16`. Your cluster may use other ranges, which you can check with `oc get network.config cluster -o yaml`.

![Frontend pods call menu-api on port 80. That reaches the Service menu-api with ClusterIP 172.30.41.120, highlighted in yellow. The Service points to an EndpointSlice that lists ready pods with the label app=menu-api. The EndpointSlice fans out to three pods: Pod 1 at 10.128.2.15 port 8080, Pod 2 at 10.129.0.41 port 8080 and Pod 3 at 10.131.0.9 port 8080.](../images/openshift-services/1796025508227-578986684.png)

*The Service stays fixed while the EndpointSlice tracks which pods are ready.*

---

## 3. Anatomy of a Service YAML

Here is the Service Arjun added, along with the part of the menu Deployment it depends on. The labels and the named port are what tie the two together.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: menu-api
  namespace: food-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: menu-api
  template:
    metadata:
      labels:
        app: menu-api
    spec:
      containers:
        - name: menu-api
          image: quay.io/example/menu-api:2.4.1
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
---
apiVersion: v1
kind: Service
metadata:
  name: menu-api
  namespace: food-prod
  labels:
    app: menu-api
spec:
  type: ClusterIP
  selector:
    app: menu-api
  ports:
    - name: http
      protocol: TCP
      port: 80
      targetPort: http
```

*menu-api.yaml: a Deployment with a named container port and a Service that selects its pods.*

- **selector:** `app: menu-api` must match the pod template labels exactly. One typo and the Service has zero endpoints.
- **port:** the port clients use on the Service, here 80.
- **targetPort:** the port on the pod. Using the name `http` instead of 8080 means the container can change its port later without touching the Service.
- **type:** ClusterIP is the default and is reachable only inside the cluster.
- **readinessProbe:** a pod joins the Service only after this check passes, so half started pods do not get traffic.

---

## 4. Creating and Inspecting Services with oc

You can apply the YAML above with `oc apply -f menu-api.yaml`, or create a quick Service from an existing Deployment. `oc expose` copies the Deployment's selector for you.

```bash
oc expose deployment/menu-api --port=80 --target-port=8080 -n food-prod
oc get svc menu-api -n food-prod
```

*`oc expose` on a Deployment creates a ClusterIP Service by default.*

On an OpenShift 4.18 cluster the output looks like this; your IPs and ages will differ.

```plaintext
service/menu-api exposed
NAME       TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)   AGE
menu-api   ClusterIP   172.30.41.120   <none>        80/TCP    3s
```

#### Which pods are behind it?

```bash
oc describe svc menu-api -n food-prod
```

```plaintext
Name:                     menu-api
Namespace:                food-prod
Labels:                   app=menu-api
Annotations:              <none>
Selector:                 app=menu-api
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       172.30.41.120
IPs:                      172.30.41.120
Port:                     <unset>  80/TCP
TargetPort:               8080/TCP
Endpoints:                10.128.2.15:8080,10.129.0.41:8080,10.131.0.9:8080
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
```

The **Endpoints** line is the first thing to read when a Service misbehaves. If it is empty, either no pod matches the selector or none of the matching pods is ready. The data behind it lives in EndpointSlice objects, which you can list by the label the control plane puts on them.

```bash
oc get endpointslices -n food-prod -l kubernetes.io/service-name=menu-api
```

```plaintext
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                            AGE
menu-api-7xk2p   IPv4          8080    10.128.2.15,10.129.0.41,10.131.0.9   3s
```

#### Does the name resolve and answer?

```bash
oc exec deploy/frontend -n food-prod -- getent hosts menu-api
oc exec deploy/frontend -n food-prod -- curl -s http://menu-api/healthz
```

*Run the test from a pod in the same project, because the ClusterIP only exists inside the cluster.*

```plaintext
172.30.41.120   menu-api.food-prod.svc.cluster.local
{"status":"ok"}
```

---

## 5. How Traffic Reaches a Pod

A ClusterIP is not attached to any network card. It is a virtual address that the cluster network plugin understands. On OpenShift 4, that plugin is **OVN-Kubernetes**, the default and the only supported option since OpenShift SDN was removed in 4.17. OVN-Kubernetes programs a load balancer for every Service into Open vSwitch on each node, so the translation happens on the node where the client pod runs.

![Request flow in two rows. First row: the frontend pod asks for menu-api, cluster DNS returns 172.30.41.120, and the OVN load balancer on the same node receives the packet, highlighted in yellow. Second row: the load balancer does DNAT to a pod, picking one ready endpoint, highlighted in yellow, and the menu-api pod answers on port 8080, shown in black as the final outcome.](../images/openshift-services/1796025509019-438037233.png)

*The Service IP is rewritten to a real pod IP on the client's own node, before the packet leaves it.*

1. The frontend looks up `menu-api`. The cluster DNS, run by the DNS Operator in the `openshift-dns` project, answers with the ClusterIP.
2. The frontend opens a TCP connection to `172.30.41.120:80`.
3. OVN-Kubernetes on that node matches the Service IP and port, and rewrites the destination to one ready endpoint such as `10.129.0.41:8080`. This rewrite is called DNAT.
4. The packet travels over the pod network to that pod, and the reply comes back the same way with the addresses translated back.

> **Note**
> 
> OpenShift Routes also point at a Service, but the default HAProxy ingress controller reads the Service's endpoints and sends traffic straight to pod IPs. The Service still matters: it defines which pods are in the pool.

---

## 6. The Four Service Types and OpenShift Extras

Every Service has a type. The next three topics in this module cover the first three in depth.

| Type | Who can reach it | Typical use on OpenShift |
|---|---|---|
| ClusterIP | Pods inside the cluster | Default for app to app calls and behind Routes |
| NodePort | Anyone who can reach a node IP on a port in 30000 to 32767 | Non HTTP traffic on bare metal, external load balancers |
| LoadBalancer | Clients through a cloud or MetalLB load balancer | TCP or UDP services on AWS, Azure, GCP or MetalLB |
| ExternalName | Pods, as a DNS alias | Give an outside database a cluster name |
| Headless (clusterIP: None) | Pods, by individual pod DNS records | StatefulSets like Kafka or PostgreSQL clusters |

OpenShift adds a feature plain Kubernetes does not have: **service serving certificates**. Add one annotation and the Service CA Operator creates a TLS secret signed by the cluster's internal CA, valid for the Service's DNS name, and rotates it before it expires.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: menu-api
  namespace: food-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: menu-api-tls
spec:
  selector:
    app: menu-api
  ports:
    - name: https
      port: 443
      targetPort: 8443
```

*The secret menu-api-tls appears with tls.crt and tls.key for menu-api.food-prod.svc.*

> 💡 **Why the name beats the IP**
> 
> The ClusterIP stays the same for the life of the Service, but if someone deletes and recreates the Service, it gets a new IP. The DNS name survives that. Always configure clients with the name, never the number.

---

## 7. Arjun's Outage, Replayed Properly

After the lunch rush settled, Arjun fixed the setup so a rollout could never break the order page again.

1. **Create the Service:** apply the menu-api.yaml above, with a selector on `app: menu-api` and a named targetPort.
2. **Check endpoints:** `oc describe svc menu-api` showed three pod IPs on port 8080.
3. **Change the client:** the frontend config moved from `http://10.128.2.15:8080` to `http://menu-api`.
4. **Add readiness:** the readinessProbe on `/healthz` kept starting pods out of the pool.
5. **Prove it:** during the next rollout Arjun ran `oc get endpointslices -w` and watched old IPs leave and new ones join while the order page kept working.

The next rollout replaced all three pods in under two minutes with zero failed orders. The frontend never noticed, because it only knew one name.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Service is just configuration; OVN-Kubernetes does the forwarding on every node.
- Reality: a ClusterIP Service is private to the cluster unless a Route or another type exposes it.
- Reality: a pod gets traffic only when it matches the selector and passes its readiness probe.
- Reality: Routes still need a Service to know which pods belong in the pool.

**❌ Cons**

- Myth: a Service is a running proxy pod you can exec into.
- Myth: creating a Service puts your app on the internet.
- Myth: every pod with the right labels gets traffic the moment it starts.
- Myth: with Routes on OpenShift, you can skip Services.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding pod IPs | Every rollout or restart breaks the client | Use the Service DNS name |
| Selector typo like app: menuapi | Service exists but Endpoints is empty | Compare with oc get pods --show-labels |
| targetPort does not match the container | Connections are refused or time out | Use a named port shared by pod and Service |
| No readiness probe | Pods get traffic before the app has started | Add a readinessProbe on a health path |
| Testing the ClusterIP from a laptop | Nothing answers and you blame the Service | Test from a pod with oc exec or oc debug |

---

## 10. Interview Questions on This Topic

Services come up in almost every OpenShift and Kubernetes interview, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| Why do we need Services? | Pod IPs change; a Service gives a stable name, IP and port with load spreading |
| How does a Service find pods? | Label selector plus readiness; results stored in EndpointSlices |
| port vs targetPort? | port is what clients call, targetPort is the container port, ideally named |
| How does a ClusterIP packet reach a pod on OpenShift? | DNS gives the ClusterIP, OVN-Kubernetes DNATs it to a ready pod on the client's node |
| Service has no endpoints. What do you check? | Selector vs pod labels, pod readiness, namespace, then targetPort |

#### A weak answer and a strong one

> A Service is used to expose pods. It load balances traffic to them.

> Pods are replaced all the time and get new IPs, so a Service gives a group of pods a stable DNS name and ClusterIP. It picks pods by label selector, and only ready pods land in its EndpointSlices. On OpenShift 4, OVN-Kubernetes turns the ClusterIP into a real pod IP on the client's node. When a Service is broken, I first read the Endpoints line in oc describe; at my last job an empty list turned out to be a label typo.

The strong answer explains why Services exist, how they pick pods, what OpenShift does underneath and how the candidate debugs them. That is exactly what an interviewer is probing for.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox for OpenShift, which gives you a free project on a shared cluster for a trial period, or OpenShift Local on your laptop.

- **Deploy:** `oc create deployment hello --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2`.
- **Expose:** `oc expose deployment/hello --port=80 --target-port=8080`, then `oc describe svc hello` and note the two endpoints.
- **Break it:** `oc set selector svc/hello app=wrong` and watch the Endpoints line go empty.
- **Fix it:** `oc set selector svc/hello app=hello`, then delete one pod and watch `oc get endpointslices -w` swap its IP.

---

## 12. Key Takeaways

- A Service gives a changing set of pods one stable DNS name, ClusterIP and port.
- Pods are chosen by label selector, and only ready pods receive traffic.
- port is what clients call; targetPort is the container port, and naming it avoids drift.
- On OpenShift 4, OVN-Kubernetes translates the ClusterIP to a pod IP on the client's own node.
- An empty Endpoints line almost always means a selector, readiness or namespace problem.
- Next up is **ClusterIP**, which looks closely at the default Service type, how its virtual IP works and how to debug it.
