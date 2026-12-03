# EndpointSlice

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-endpointslice

Harsh worked on the platform team of a food delivery company in Hyderabad. The order service ran on a 150 node Kubernetes cluster on Amazon EKS, and on normal evenings it needed about 400 Pods. On the night of the IPL final, the Horizontal Pod Autoscaler did exactly what it was told and pushed the Deployment to 1,240 Pods. The graphs should have flattened. Instead the p99 latency climbed from 180 ms to 2.4 seconds and stayed there for 35 minutes.

The cause was a small internal library. Years earlier, someone had written a client side load balancer for gRPC calls that watched the old `Endpoints` object of the order service to learn the Pod IPs. An Endpoints object holds at most 1,000 addresses. Past that, Kubernetes truncates it and adds an annotation saying so. So 240 brand new Pods sat at 3% CPU while the first 1,000 ran at 92%. Nothing was down, nothing was red, and the autoscaler kept adding Pods that no client ever called.

Harsh spent the next morning reading about **EndpointSlice**, the object kube-proxy and CoreDNS already used. This lesson follows what Harsh learned.

![Map of this topic. A black header node named EndpointSlice points to six parts in a dashed box. What a slice is, small groups of Pod IPs. Why Endpoints broke, one huge list. The slice controller, 100 per slice. Inside one slice, conditions and zones. Slices by hand, for Services without a selector. And interview questions, what they really ask.](../images/kubernetes-endpointslice/1796028663924-347895070.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an EndpointSlice Is

> 💡 **In one line**
> 
> An EndpointSlice is a Kubernetes object in the `discovery.k8s.io/v1` API that holds a small group of network endpoints (Pod IPs, ports and their health) for one Service, so a big Service is described by many small slices instead of one huge list.

A Service gives clients a stable name and a virtual IP. Something still has to keep track of the real Pod IPs behind it, and that list changes every time a Pod starts, dies or fails a probe. That list is what EndpointSlices store.

Each slice belongs to exactly one Service and carries the label `kubernetes.io/service-name` pointing at it. A Service with 30 Pods usually has one slice. A Service with 1,240 Pods has at least 13. The slices are created, filled and deleted by a controller, so for a normal Service you never write one yourself.

---

## 2. Why the Old Endpoints Object Stopped Scaling

Before slices, every Service had one `Endpoints` object with the same name, holding every address. That design has two problems at scale.

- **Every change rewrites everything:** if one Pod out of 1,240 fails its readiness probe, the whole object is rewritten and sent to every watcher. In Harsh's cluster that means kube-proxy on 150 nodes receives the full list again, for a change of one line.
- **There is a hard ceiling:** the Endpoints controller stops at 1,000 addresses and sets the annotation `endpoints.kubernetes.io/over-capacity: truncated`. Anything reading Endpoints simply never sees the rest.

A rough estimate shows the first problem. If each endpoint takes about 100 bytes, a 1,240 Pod list is about 124 KB. Sent to 150 nodes, one Pod change costs about 18 MB of traffic from the API server. During a rolling update with thousands of Pod changes, that becomes many gigabytes. With slices, one change sends one slice of at most 100 endpoints, roughly 10 KB per node.

|  | Endpoints (old) | EndpointSlice (current) |
|---|---|---|
| API group | core v1 | discovery.k8s.io/v1, stable since Kubernetes 1.21 |
| Objects per Service | Exactly one, same name as the Service | One or more, names like order-service-4tq9z |
| Size limit | Truncated at 1,000 addresses | 100 per slice by default, as many slices as needed |
| Cost of one Pod change | Whole list resent to every watcher | Only the changed slice is resent |
| Dual stack | Mixed in one object | Separate slices per addressType, IPv4 or IPv6 |
| Status | Deprecated since Kubernetes 1.33 | What kube-proxy and CoreDNS read |

The Endpoints API still works, and the old controller still fills it, but since Kubernetes 1.33 `kubectl` prints a deprecation warning when you read it. New code should read EndpointSlices.

---

## 3. How the EndpointSlice Controller Works

The **EndpointSlice controller** runs inside kube-controller-manager on the control plane. It watches Services and Pods, and for every Service with a selector it keeps a set of slices in step with the matching Pods.

![How slices are built. A Service named order-service with selector app=order-service and 1,240 matching Pods, each with an IP and status, both feed the EndpointSlice controller inside kube-controller-manager, highlighted in yellow. The controller writes slice 1 with up to 100 endpoints, slice 2 with up to 100 endpoints, and so on to slice 13 with the last 40 endpoints. All slices feed a black node: watchers read all slices, kube-proxy, CoreDNS and Ingress controllers.](../images/kubernetes-endpointslice/1796028664726-434073354.png)

*One Service, many slices, and every watcher merges them back into one list.*

- **Slice size:** by default a slice holds at most 100 endpoints. The kube-controller-manager flag `--max-endpoints-per-slice` changes it, up to 1,000. Most clusters, including managed ones like EKS, GKE and AKS, keep the default.
- **Ownership:** slices made by the controller carry the label `endpointslice.kubernetes.io/managed-by: endpointslice-controller.k8s.io` and an owner reference to the Service, so deleting the Service deletes its slices.
- **Packing:** the controller prefers updating an existing slice over creating a new one, so slices are not always perfectly full. 1,240 Pods might sit in 13 or 14 slices.
- **Address type:** each slice has one `addressType`: IPv4 or IPv6. A dual stack Service gets separate slices for each family.

The **EndpointSlice mirroring controller** copies hand made Endpoints objects into slices, so old manifests keep working.

---

## 4. Reading Slices With kubectl

The outputs below come from Harsh's EKS cluster running Kubernetes 1.34; your names and IPs will differ.

#### List the slices of one Service

```bash
kubectl get endpointslices -n orders -l kubernetes.io/service-name=order-service
```

*Always select slices by the service-name label. Slice names are random, so never guess them.*

```plaintext
NAME                  ADDRESSTYPE   PORTS   ENDPOINTS                                        AGE
order-service-4tq9z   IPv4          8080    10.244.3.17,10.244.7.4,10.244.1.22 + 97 more...   41m
order-service-8mjxw   IPv4          8080    10.244.9.31,10.244.2.15,10.244.5.8 + 97 more...    41m
order-service-c2vnr   IPv4          8080    10.244.6.40,10.244.4.12,10.244.8.3 + 37 more...    6m
```

#### See what the old object says

```bash
kubectl get endpoints order-service -n orders -o jsonpath='{.metadata.annotations}'
```

```plaintext
Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
{"endpoints.kubernetes.io/over-capacity":"truncated"}
```

That one annotation was the whole incident. The library read an object that openly said it was incomplete.

#### Count endpoints across every slice

```bash
#!/usr/bin/env bash
set -euo pipefail

svc="${1:?usage: slice-count.sh SERVICE [NAMESPACE]}"
ns="${2:-default}"

kubectl get endpointslices -n "$ns" -l "kubernetes.io/service-name=${svc}" -o json |
  jq -r --arg svc "$svc" '
    [.items[] | (.endpoints // [])[]] as $eps
    | "service:     \($svc)",
      "slices:      \(.items | length)",
      "endpoints:   \($eps | length)",
      "unique IPs:  \([$eps[].addresses[0]] | unique | length)",
      "ready:       \([$eps[] | select(.conditions.ready == true)] | length)",
      "terminating: \([$eps[] | select(.conditions.terminating == true)] | length)"'
```

*slice-count.sh merges all slices of a Service with jq. Counting unique IPs matters because an endpoint can briefly appear in two slices during an update.*

```plaintext
service:     order-service
slices:      13
endpoints:   1240
unique IPs:  1240
ready:       1240
terminating: 0
```

---

## 5. Inside One Slice: Conditions and Topology

Here is one slice, trimmed to a single endpoint, from `kubectl get endpointslice order-service-4tq9z -n orders -o yaml`.

```yaml
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: order-service-4tq9z
  namespace: orders
  generateName: order-service-
  labels:
    kubernetes.io/service-name: order-service
    endpointslice.kubernetes.io/managed-by: endpointslice-controller.k8s.io
addressType: IPv4
endpoints:
  - addresses:
      - 10.244.3.17
    conditions:
      ready: true
      serving: true
      terminating: false
    nodeName: ip-10-0-12-48.ap-south-1.compute.internal
    zone: ap-south-1a
    targetRef:
      kind: Pod
      name: order-service-6d9f7c8b5-k2xwq
      namespace: orders
ports:
  - name: http
    port: 8080
    protocol: TCP
```

The three conditions are the part to understand well, because they decide where traffic goes.

| Condition | Meaning | Who uses it |
|---|---|---|
| ready | The Pod passes its readiness probe and is not terminating | kube-proxy sends normal traffic only to ready endpoints |
| serving | The Pod passes its readiness probe, even while terminating | Lets traffic drain gracefully during a rollout |
| terminating | The Pod is shutting down | Clients stop sending new connections |

When every endpoint of a Service is terminating, kube-proxy can fall back to the ones still *serving*, so a rolling update does not drop requests in its last seconds. The `zone` and `nodeName` fields power topology features. When a Service sets `trafficDistribution: PreferClose`, the controller adds `hints.forZones` to endpoints and kube-proxy prefers Pods in the caller's zone, which cuts cross zone data transfer charges.

Now look at what happens when a single Pod goes bad.

![Flow of one Pod change in two rows. First row: one Pod fails as its probe goes red. The slice controller finds its slice. One slice is updated with ready set to false, highlighted in yellow. Second row: the API server sends that slice only, highlighted in yellow. kube-proxy drops the Pod IP, shown in black.](../images/kubernetes-endpointslice/1796028665451-970735288.png)

*One Pod change touches one slice, not the whole Service.*

---

## 6. Slices for Services Without a Selector

Sometimes a Service should point at something outside the cluster, such as a database VM at 10.0.40.15. You create the Service without a selector, and because no controller fills slices for it, you write the slice yourself.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: legacy-db
  namespace: orders
spec:
  ports:
    - name: postgres
      port: 5432
      protocol: TCP
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: legacy-db-1
  namespace: orders
  labels:
    kubernetes.io/service-name: legacy-db
    endpointslice.kubernetes.io/managed-by: platform-team
addressType: IPv4
ports:
  - name: postgres
    port: 5432
    protocol: TCP
endpoints:
  - addresses:
      - 10.0.40.15
    conditions:
      ready: true
```

*The port name in the slice must match the Service port name, and managed-by must not claim the built in controller.*

- **service-name label:** this is the only link between the slice and the Service. Without it, kube-proxy ignores the slice.
- **managed-by label:** set it to your team or tool name. If you write `endpointslice-controller.k8s.io`, the controller may treat the slice as its own and delete it.
- **No health checks:** nobody probes 10.0.40.15 for you. If the VM moves, you update the slice.

> **Note**
> 
> Pods can now reach the database at `legacy-db.orders.svc.cluster.local:5432`. When the database later moves into the cluster, you add a selector to the Service and delete the hand written slice. Client config never changes.

---

## 7. Harsh's Fix, Replayed Properly

The next week Harsh's team fixed the library and the habits around it. This is what they did.

1. **Confirm the cause:** the over-capacity annotation on the Endpoints object proved truncation at 1,000.
2. **Switch the watch:** the library now lists and watches EndpointSlices with the selector `kubernetes.io/service-name=order-service` instead of one Endpoints object.
3. **Merge correctly:** it keys endpoints by IP across all slices, so a Pod seen in two slices during an update is counted once.
4. **Respect conditions:** it sends new requests only to endpoints with `ready: true`, and lets `serving` endpoints finish in flight calls.
5. **Add a check:** slice-count.sh runs in a CronJob and alerts if ready endpoints differ from ready Pods by more than 2% for 5 minutes.
6. **Load test:** a scale test to 1,500 Pods showed CPU spread between 48% and 55% across all Pods.

On the next big match night the service scaled to 1,310 Pods and p99 latency stayed under 210 ms. The autoscaler had worked the first time too. The traffic just had not followed it.

> 💡 **What changed**
> 
> The cluster was never broken. kube-proxy had been reading EndpointSlices all along and routing fine. Only the one tool that still read the old, truncated object was wrong. When something in Kubernetes discovers Pods, ask which object it reads.

---

## 8. Common Myths

**✅ Pros**

- Reality: kube-proxy and CoreDNS read EndpointSlices, so slices decide real traffic.
- Reality: a slice is created per 100 endpoints by default, so big Services have many.
- Reality: the Endpoints API is deprecated since 1.33, though it still works for now.
- Reality: selectorless Services need a slice you write and maintain yourself.

**❌ Cons**

- Myth: EndpointSlice is an optional add on most clusters do not use.
- Myth: every Service has exactly one EndpointSlice with the same name.
- Myth: Endpoints and EndpointSlices are the same thing, so either is fine forever.
- Myth: Kubernetes fills slices automatically for every Service.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading the Endpoints object in custom tools | Lists stop at 1,000 addresses and a deprecation warning appears | Watch EndpointSlices by the service-name label |
| Fetching a slice by the Service name | Not found, because slice names have a random suffix | Use -l kubernetes.io/service-name=NAME |
| Reading only the first slice | Big Services lose most of their Pods | Merge every slice for the Service |
| Ignoring the conditions block | Traffic goes to Pods that are failing or shutting down | Route new requests only to ready endpoints |
| Using the controller's managed-by value on a hand written slice | The controller may delete or overwrite it | Set managed-by to your own team or tool |

---

## 10. Interview Questions on This Topic

This topic usually comes up as a follow up to "how does a Service find its Pods?".

| Question | What a strong answer includes |
|---|---|
| Why was EndpointSlice introduced? | Endpoints resent the whole list on every change and truncated at 1,000; slices split the list |
| How many endpoints fit in one slice? | 100 by default, set with --max-endpoints-per-slice on kube-controller-manager, max 1,000 |
| How do you find the slices of a Service? | Label selector kubernetes.io/service-name, not the object name |
| ready vs serving vs terminating? | ready excludes terminating Pods; serving shows probe status during shutdown for graceful draining |
| How do you point a Service at an external IP? | Service without a selector plus a hand written EndpointSlice with your own managed-by |

#### A weak answer and a strong one

> EndpointSlice is the new version of Endpoints. It stores the Pod IPs for a Service.

> Endpoints kept every Pod IP of a Service in one object, so one Pod change resent the whole list to kube-proxy on every node, and it truncated at 1,000 addresses. EndpointSlice splits the list into slices of 100 by default, linked to the Service by the kubernetes.io/service-name label, so a change only resends one slice. Each endpoint carries ready, serving and terminating conditions plus zone for topology routing. We once had a custom load balancer reading truncated Endpoints at 1,240 Pods, and moving it to slices fixed the uneven load.

The strong answer gives the scaling reason, names the label and default size, and ends with a real incident.

---

## 11. Try This Today

You can watch a second slice appear on your laptop for free with kind and about 15 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*kind.yaml: one control plane and two workers, so 105 tiny Pods fit comfortably.*

```bash
kind create cluster --name slices --config kind.yaml
kubectl create deployment web --image=registry.k8s.io/pause:3.10 --replicas=3
kubectl expose deployment web --port=80
kubectl get endpointslices -l kubernetes.io/service-name=web
kubectl scale deployment web --replicas=105
kubectl get endpointslices -l kubernetes.io/service-name=web -w
```

- **Watch:** a second slice appears once the first passes 100 endpoints.
- **Then:** delete one Pod with `kubectl delete pod` and see only one slice change its endpoint list.
- **Finally:** run `kubectl get endpoints web` and read the deprecation warning, then `kind delete cluster --name slices`.

---

## 12. Key Takeaways

- An EndpointSlice holds a group of endpoints for one Service, 100 per slice by default.
- Slices link to their Service through the kubernetes.io/service-name label, so always select by label.
- One Pod change rewrites one slice, which is why slices scale where the old Endpoints object did not.
- The ready, serving and terminating conditions decide where traffic goes during rollouts.
- Selectorless Services need a slice you write yourself, with your own managed-by value.
- Next up is **What is Ingress?**, which shows how one entry point can route outside HTTP traffic to many Services instead of one load balancer per Service.
