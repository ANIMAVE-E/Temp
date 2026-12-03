# Route architecture

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-architecture

Tejas was a site reliability engineer at a food delivery company in Gurugram. Every weekday between 12:30 and 2 PM, the order API on their OpenShift 4.16 cluster on AWS took about 40,000 requests a minute. One Wednesday the p99 latency for placing an order jumped from 180 milliseconds to over 4 seconds. The app pods were fine: CPU at 35%, no errors, database calm. Yet customers in Delhi NCR were staring at a spinning button, and the support team logged 1,100 complaints in an hour.

The cause sat in a part of the cluster nobody on the team had ever looked at: the router. Both router pods shared worker nodes with a nightly batch job that had been moved to lunch hours, and HAProxy was starved of CPU. Tejas fixed the lunch peak by restarting the batch job later, but the real fix needed an understanding of how Routes actually work under the hood. That is what this lesson covers.

![Map of this topic. A black header node reads Route architecture and points to six parts. The pieces: the operator and the router. On a real cluster, the router objects. Route to traffic, covering admission and HAProxy. Scaling and sharding with replicas and shards. Publishing with LoadBalancer or HostNetwork. And interview questions, what they really ask.](../images/openshift-route-architecture/1796025701613-342388644.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Route Architecture Means

> 💡 **In one line**
> 
> Route architecture is the chain of components behind every Route: the Ingress Operator reads an IngressController resource, runs HAProxy router pods and a Service to reach them, and those routers watch Route objects and turn them into live HAProxy configuration that sends traffic straight to pod IPs.

In the previous lesson, the router was a single box. In reality it is several objects, each with a clear job, all managed by an operator. When something goes wrong with Routes, whether it is latency, a Route that never becomes reachable, or a certificate that is not served, the fix lives in one of these objects. Knowing which one saves a lot of guessing.

> A Route is only a request. The router is what makes it real.

---

## 2. The Pieces: Operator, IngressController and Router

![Components of OpenShift ingress. First row: the IngressController holds the desired state, the Ingress Operator, highlighted in yellow, reconciles it and runs the router pods, also yellow, which run HAProxy. Second row: the router Service creates a cloud load balancer, and the wildcard DNS record, shown in black, points *.apps to that load balancer.](../images/openshift-route-architecture/1796025702555-425708253.png)

*You change the IngressController. The operator changes everything else to match.*

| Component | Where it lives | What it does |
|---|---|---|
| Ingress Operator | `openshift-ingress-operator` namespace | Watches IngressController resources and creates the router, Service and DNS record |
| IngressController `default` | `openshift-ingress-operator` namespace | Desired state: replicas, domain, placement, certificate, which Routes to serve |
| Router Deployment `router-default` | `openshift-ingress` namespace | HAProxy pods that receive outside traffic |
| Service `router-default` | `openshift-ingress` namespace | Type LoadBalancer on clouds, so a cloud load balancer sits in front |
| DNSRecord `default-wildcard` | `openshift-ingress-operator` namespace | Wildcard record for `*.apps` on platforms with managed DNS |
| Routes | Your application namespaces | Hostname, path, TLS and backend for each app |

The key idea is that you never edit the router Deployment directly. If you scale it by hand, the operator scales it back. Every change goes through the IngressController, and the operator reports its health through the `ingress` ClusterOperator.

---

## 3. Looking at It on a Real Cluster

These commands need cluster reader or admin access. The outputs are from an OpenShift 4.16 cluster on AWS in the Mumbai region; your names, IPs and ages will differ.

#### The IngressController and the apps domain

```bash
oc get ingresscontroller -n openshift-ingress-operator
oc get ingresses.config/cluster -o jsonpath='{.spec.domain}{"\n"}'
```

```plaintext
NAME      AGE
default   212d
apps.prod.zipbite.in
```

#### The router pods and where they run

```bash
oc get pods -n openshift-ingress -o wide
```

```plaintext
NAME                              READY   STATUS    RESTARTS   AGE   IP            NODE       NOMINATED NODE   READINESS GATES
router-default-7c9d6b5f4d-8kq2m   1/1     Running   0          6d    10.129.2.8    worker-2   <none>           <none>
router-default-7c9d6b5f4d-tx7lw   1/1     Running   0          6d    10.130.0.12   worker-5   <none>           <none>
```

This is what Tejas saw on the Wednesday: two router pods on `worker-2` and `worker-5`, the same nodes the batch job had been scheduled onto.

#### The Services in front of the router

```bash
oc get svc -n openshift-ingress
```

```plaintext
NAME                      TYPE           CLUSTER-IP      EXTERNAL-IP                                                                PORT(S)                      AGE
router-default            LoadBalancer   172.30.141.77   a3f9c1e2b7d84e5fa6b7c8d9e0f1a2b3-1234567890.ap-south-1.elb.amazonaws.com   80:31842/TCP,443:30917/TCP   212d
router-internal-default   ClusterIP      172.30.52.180   <none>                                                                     80/TCP,443/TCP,1936/TCP      212d
```

`router-default` is the public entry point. `router-internal-default` exposes port 1936, which serves router metrics that Prometheus scrapes.

---

## 4. From Route Object to Live Traffic

Here is what happens between `oc apply` and the first customer request.

![Lifecycle of a Route. First row: a Route named orders is created, the router watches Routes and EndpointSlices, highlighted in yellow, and the Route is admitted with its status updated. Second row: the config is rewritten with a graceful reload, also yellow, and traffic goes to pod IPs with the Service IP skipped, shown in black.](../images/openshift-route-architecture/1796025703334-65559049.png)

*The router uses the Service only to find pods. Requests go straight to pod IPs.*

- **Watch:** each router pod watches Routes, Services and EndpointSlices through the API server.
- **Admit:** the router checks the Route: is the host valid, is it already claimed by another namespace, does this router's selector match? Then it writes its result into `status.ingress`.
- **Configure:** the router renders `/var/lib/haproxy/conf/haproxy.config` with a frontend rule and a backend for the Route, and reloads HAProxy without dropping live connections.
- **Serve:** the backend lists the ready pod IPs, so requests skip the Service ClusterIP entirely.

#### Checking admission

```bash
oc get route orders -n orders -o yaml
```

```plaintext
status:
  ingress:
  - conditions:
    - lastTransitionTime: "2026-11-18T06:12:40Z"
      status: "True"
      type: Admitted
    host: orders.apps.prod.zipbite.in
    routerCanonicalHostname: router-default.apps.prod.zipbite.in
    routerName: default
    wildcardPolicy: None
```

If a Route is not working, this status is the first place to look. `Admitted` set to `False` comes with a reason, such as `HostAlreadyClaimed` when another namespace owns the hostname.

#### Seeing the HAProxy backend

```bash
oc rsh -n openshift-ingress deploy/router-default grep -A4 'backend be_edge_http:orders:orders' /var/lib/haproxy/conf/haproxy.config
```

*Edge Routes get backends named `be_edge_http:NAMESPACE:ROUTE`. Plain HTTP Routes use `be_http`.*

```plaintext
backend be_edge_http:orders:orders
  mode http
  option redispatch
  option forwardfor
  balance random
```

Further down the same backend you find one `server` line per ready pod, each with a pod IP from the cluster network. When a pod stops being ready, its line disappears from the next config render.

---

## 5. Endpoint Publishing Strategies

The IngressController's `endpointPublishingStrategy` decides how outside traffic reaches the router pods. The installer picks a sensible default for your platform.

| Strategy | How traffic reaches the router | Typical platform |
|---|---|---|
| `LoadBalancerService` | A Service of type LoadBalancer, so the cloud creates a load balancer | AWS, Azure, GCP, IBM Cloud |
| `HostNetwork` | Router pods bind ports 80 and 443 on the node itself | Bare metal and VMware with an external load balancer |
| `NodePortService` | A NodePort Service that your own load balancer targets | Setups that need a custom front load balancer |
| `Private` | Nothing is published; you wire access yourself | Special or internal only designs |

> **Note**
> 
> With `HostNetwork`, only one router pod can run per node because it owns ports 80 and 443. Plan the number of nodes allowed to run routers accordingly.

---

## 6. Scaling, Placing and Sharding Routers

#### More replicas

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge -p '{"spec":{"replicas":3}}'
oc get deploy router-default -n openshift-ingress
```

```plaintext
ingresscontroller.operator.openshift.io/default patched
NAME             READY   UP-TO-DATE   AVAILABLE   AGE
router-default   3/3     3            3           212d
```

#### Dedicated infra nodes

Routers are latency sensitive, so production clusters usually run them on infra nodes away from batch work. This goes in the IngressController spec, added with `oc edit ingresscontroller/default -n openshift-ingress-operator`.

```yaml
spec:
  replicas: 3
  nodePlacement:
    nodeSelector:
      matchLabels:
        node-role.kubernetes.io/infra: ""
    tolerations:
      - key: node-role.kubernetes.io/infra
        operator: Exists
        effect: NoSchedule
```

*The operator rolls the router pods onto nodes labelled infra, one at a time.*

#### Sharding with a second IngressController

A shard is an extra IngressController that serves only selected Routes. Here internal admin tools get their own private router, so they never compete with customer traffic.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: internal
  namespace: openshift-ingress-operator
spec:
  domain: internal.prod.zipbite.in
  replicas: 2
  endpointPublishingStrategy:
    type: LoadBalancerService
    loadBalancer:
      scope: Internal
  routeSelector:
    matchLabels:
      type: internal
```

*Routes labelled `type: internal` are admitted by this shard and served through an internal load balancer.*

> 💡 **The mental model**
> 
> The IngressController is a template for a router. Each one you create becomes its own set of HAProxy pods, its own load balancer and its own slice of Routes. Scaling is more replicas; isolation is more IngressControllers.

---

## 7. Tejas's Lunch Peak, Replayed Properly

1. **Look at the router first:** `oc get pods -n openshift-ingress -o wide` and `oc adm top pods -n openshift-ingress` show both routers at their CPU limit on busy nodes.
2. **Confirm with metrics:** router metrics on port 1936 show request queueing while app pods stay healthy.
3. **Move routers:** label three infra nodes and set `nodePlacement` on the default IngressController.
4. **Scale:** patch `replicas` to 3 so one pod per infra node shares the peak.
5. **Isolate internal tools:** create the `internal` shard and add a `routeSelector` to the default controller so it skips Routes labelled internal.
6. **Verify:** check `status.ingress` on a few Routes and watch p99 latency during the next lunch peak.

The next Wednesday, the order API held a p99 of 210 milliseconds at 43,000 requests a minute, and the batch job could run whenever it liked.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: the router sends requests straight to pod IPs and uses the Service only to find them.
- Reality: router settings live on the IngressController, and the operator owns the Deployment.
- Reality: router pods need CPU like any app, and placement matters at peak traffic.
- Reality: a Route can be admitted by more than one router unless selectors keep shards apart.

**❌ Cons**

- Myth: traffic from the router goes through the Service ClusterIP.
- Myth: you tune the router by editing the router-default Deployment.
- Myth: the router is platform plumbing that never needs capacity planning.
- Myth: creating a shard automatically removes those Routes from the default router.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling router-default by hand | The operator reverts it within seconds | Patch `spec.replicas` on the IngressController |
| Routers on shared worker nodes | Batch jobs starve HAProxy at peak | Use nodePlacement on infra nodes |
| Adding a shard without changing default | Both routers admit the same Routes | Add an excluding routeSelector on default |
| Ignoring status.ingress | Hours spent on DNS for a Route that was never admitted | Read the Admitted condition first |
| HostNetwork with too few nodes | Extra router replicas stay Pending | Allow one router node per replica |

---

## 9. Interview Questions on This Topic

Senior OpenShift interviews often move from "what is a Route" to "how does a Route actually work". These are the usual follow ups.

| Question | What a strong answer includes |
|---|---|
| What happens after you create a Route? | Routers watch the API, admit it, update status.ingress, render haproxy.config and reload |
| What is the IngressController? | Operator managed resource that defines a router: replicas, domain, placement, publishing, selectors |
| Does router traffic go via the Service IP? | No, HAProxy backends list ready pod IPs from EndpointSlices |
| How do you isolate internal and public traffic? | Router sharding with routeSelector or namespaceSelector and an internal load balancer scope |
| How do you scale the router? | Patch replicas on the IngressController and place it on infra nodes |

#### A weak answer and a strong one

> The router is HAProxy and it forwards traffic to the service.

> The Ingress Operator reads the IngressController and runs HAProxy router pods in openshift-ingress behind a cloud load balancer and a wildcard DNS record. Routers watch Routes and EndpointSlices, admit each Route into its status, render haproxy.config and send traffic straight to pod IPs. I once fixed lunch time latency by moving routers to infra nodes, scaling to three and sharding internal Routes.

The strong answer walks the chain in order, gets the pod IP detail right and shows hands on experience.

---

## 10. Try This Today

Use OpenShift Local, which is free with a Red Hat developer account and gives you cluster admin access. It needs about 11 GB of free memory.

- **Find the pieces:** run `oc get ingresscontroller -n openshift-ingress-operator`, `oc get pods,svc -n openshift-ingress` and `oc get co ingress`.
- **Create a Route:** deploy any app, run `oc expose service/NAME` and read `status.ingress` in `oc get route NAME -o yaml`.
- **Read the config:** `oc rsh` into the router pod and grep `haproxy.config` for your Route's backend and server lines.
- **Watch it change:** scale your app to 3 replicas and grep again to see three server lines appear.

---

## 11. Key Takeaways

- The Ingress Operator turns an IngressController into router pods, a Service and a wildcard DNS record.
- Change routers through the IngressController, never by editing the router Deployment.
- Routers watch Routes and EndpointSlices, admit Routes into status.ingress and render haproxy.config.
- HAProxy sends traffic straight to ready pod IPs, not through the Service ClusterIP.
- Scale with replicas, protect latency with infra node placement and isolate traffic with shards.
- Next up is **HTTP routes**, which builds plain HTTP Routes with hostnames and paths and shows exactly how the router matches each request.
