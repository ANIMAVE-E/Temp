# Service discovery

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-service-discovery-2

Yuvan was a site reliability engineer at a logistics company in Pune. About 160 microservices ran on an OpenShift cluster in the company data centre, spread across 35 namespaces, and OpenShift Service Mesh 3 had been installed a month earlier for mTLS. On a Monday at 10 AM the security team switched the mesh to block unknown outbound traffic. Nobody told the tracking team.

Within minutes the `eta` service stopped reaching the external maps API it used to calculate delivery times. Every call ended in a connection reset. For 50 minutes about 18,000 shipments showed no delivery time, and the support desk took more than 600 calls. Yuvan first suspected DNS, but `getent hosts` inside the pod resolved the maps API perfectly. The problem was somewhere else: the mesh simply had no entry for that host.

While digging, Yuvan also noticed that each Envoy sidecar used about 210 MB of memory, because every proxy held routes and endpoints for all 160 services, even services it never called. Both problems came from the same place: how the mesh discovers services.

![Map of this topic. A black header node, Service discovery in a mesh, points to six parts. The idea, istiod knows every endpoint, in yellow. The registry, Services and EndpointSlices. Inside the proxy, istioctl proxy-config. External services, ServiceEntry. Scoping, discoverySelectors and Sidecar, in yellow. Interview questions, what they really ask, in grey.](../images/openshift-service-discovery-2/1796031678644-693736269.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Discovery Means in a Mesh

> 💡 **In one line**
> 
> Service discovery in OpenShift Service Mesh is the process where istiod reads every Service and its healthy pod addresses from the cluster, adds any extra entries you declare, and pushes that list to each Envoy proxy so the proxy can send a request straight to a real pod.

You already know plain Kubernetes discovery from the earlier networking lessons. An app calls `eta.tracking.svc.cluster.local`, the cluster DNS returns a ClusterIP such as `172.30.88.14`, and the cluster network forwards the packet to one of the pods behind it.

A mesh keeps DNS but adds a second layer. The control plane, **istiod**, builds a **service registry**: a list of every service the mesh knows, its ports and the IP of every ready pod. Each sidecar gets a copy. When a request leaves the app, Envoy already knows which pods exist and picks one itself. That is why the mesh can retry on another pod or skip a failing one.

---

## 2. Where the Mesh Gets Its List

istiod watches the Kubernetes API, just like a controller. It reads **Services** for names and ports and **EndpointSlices** for the pod IPs that are currently ready. It also reads mesh resources you create, mainly **ServiceEntry** for things outside the cluster and **WorkloadEntry** for virtual machines that join the mesh.

![Where the registry comes from. At the top, the Kubernetes API with Services and EndpointSlices, and mesh config with ServiceEntry and WorkloadEntry. Both feed istiod, in yellow, which builds one service registry. istiod sends an xDS push with CDS and EDS to the Envoy sidecar, shown in black, which holds clusters and pod IPs. From the sidecar, arrows go to two eta pods at 10.129.2.41 port 8080 and 10.130.0.77 port 8080.](../images/openshift-service-discovery-2/1796031680500-136133732.png)

*istiod turns cluster objects into proxy config, and every sidecar ends up with its own copy of the pod list.*

The push uses Envoy's **xDS** APIs over a long lived gRPC stream. You will see these names in debugging output.

| xDS piece | What it carries | Discovery example |
|---|---|---|
| CDS, cluster discovery | One cluster per service and port | outbound\|8080\|\|eta.tracking.svc.cluster.local |
| EDS, endpoint discovery | Ready pod IPs inside each cluster | 10.129.2.41:8080 and 10.130.0.77:8080 |
| LDS, listener discovery | Ports the proxy listens on | Outbound capture on port 15001 |
| RDS, route discovery | Which host and path goes to which cluster | Requests for eta on 8080 go to the eta cluster |

When a pod becomes ready or is deleted, the EndpointSlice changes, istiod notices, and an EDS update reaches the proxies, usually within a second or two. This is why readiness probes matter so much: a pod that is not ready never appears in EDS.

---

## 3. What Happens When an App Calls a Name

Follow one call from the `dispatch` service to `eta` on port 8080.

1. **DNS lookup:** the app resolves `eta.tracking.svc.cluster.local` and the cluster DNS returns the ClusterIP `172.30.88.14`.
2. **Capture:** the app opens a connection to `172.30.88.14:8080`. Traffic rules set up by the Istio CNI plugin redirect it to the local Envoy on port 15001.
3. **Match:** Envoy matches the destination and the HTTP Host header to the `eta` cluster from its config.
4. **Pick a pod:** Envoy chooses one ready pod from its EDS list, using a least requests model by default, and opens an mTLS connection straight to that pod's IP, where the receiving sidecar hands it to the app.

The ClusterIP is only used as a key. The real load balancing happens in Envoy.

|  | Plain Kubernetes discovery | Mesh discovery |
|---|---|---|
| Who knows pod IPs | The cluster network layer | Every Envoy sidecar, from istiod |
| Who picks the pod | Service load balancing per connection | The caller's Envoy, per request for HTTP |
| Retry on another pod | Only if the app does it | Yes, the proxy can retry elsewhere |
| External hosts | Just DNS, no policy | ServiceEntry, with policy and metrics |
| Config size per pod | Nothing extra | Grows with services you let it see |

---

## 4. Looking Inside the Proxy

The fastest way to answer "does the mesh know this service?" is to ask the proxy. The upstream `istioctl` command, at the same minor version as your mesh, works for read only checks against Service Mesh 3. First, check that every proxy is in sync with istiod.

```bash
istioctl proxy-status | head -3
```

```plaintext
NAME                                CLUSTER        CDS                LDS                EDS              RDS                ECDS        ISTIOD                      VERSION
dispatch-7f9c6d5b8-k2lmx.tracking   Kubernetes     SYNCED (4m12s)     SYNCED (4m12s)     SYNCED (38s)     SYNCED (4m12s)     IGNORED     istiod-6b8d9c7f5-qm2xv      1.26.3
eta-6d8f7c9b5d-4kx2p.tracking       Kubernetes     SYNCED (4m12s)     SYNCED (4m12s)     SYNCED (38s)     SYNCED (4m12s)     IGNORED     istiod-6b8d9c7f5-qm2xv      1.26.3
```

This is how the output looks on a Service Mesh 3 cluster; your names and version will differ. **SYNCED** means the proxy accepted the latest config. **STALE** points at istiod or the network between them.

Next, look up one host from the caller's side. This small script wraps the two commands Yuvan used most.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS="${1:?usage: mesh-lookup.sh namespace deployment host}"
APP="${2:?usage: mesh-lookup.sh namespace deployment host}"
HOST="${3:?usage: mesh-lookup.sh namespace deployment host}"
echo "Clusters for $HOST seen by $APP:"
istioctl proxy-config clusters "deploy/$APP" -n "$NS" --fqdn "$HOST"
echo
echo "Endpoints for $HOST:"
istioctl proxy-config endpoints "deploy/$APP" -n "$NS" | grep -E "^ENDPOINT|\|$HOST$" || echo "No endpoints, this proxy does not know $HOST"
```

*mesh-lookup.sh: shows the cluster and the endpoints a workload's proxy has for one host.*

```bash
./mesh-lookup.sh tracking dispatch eta.tracking.svc.cluster.local
```

```plaintext
Clusters for eta.tracking.svc.cluster.local seen by dispatch:
SERVICE FQDN                         PORT     SUBSET     DIRECTION     TYPE     DESTINATION RULE
eta.tracking.svc.cluster.local       8080     -          outbound      EDS

Endpoints for eta.tracking.svc.cluster.local:
ENDPOINT              STATUS      OUTLIER CHECK     CLUSTER
10.129.2.41:8080      HEALTHY     OK                outbound|8080||eta.tracking.svc.cluster.local
10.130.0.77:8080      HEALTHY     OK                outbound|8080||eta.tracking.svc.cluster.local
```

TYPE **EDS** means istiod supplies the pod list. Two HEALTHY endpoints match the two ready pods. If the clusters table is empty, the proxy has never heard of that host.

---

## 5. Services Outside the Mesh: ServiceEntry

The mesh setting `outboundTrafficPolicy` decides what happens to a host that is not in the registry.

- **ALLOW_ANY:** the default. Unknown traffic passes straight through, with no routing rules and little visibility.
- **REGISTRY_ONLY:** unknown hosts are blocked. Plain HTTP calls get a 502 from a cluster named BlackHoleCluster, and TLS calls see the connection reset. This is what hit Yuvan.

A **ServiceEntry** adds an outside host to the registry so the mesh treats it like a known service.

```yaml
apiVersion: networking.istio.io/v1
kind: ServiceEntry
metadata:
  name: maps-api
  namespace: tracking
spec:
  hosts:
    - maps-api.example.com
  location: MESH_EXTERNAL
  resolution: DNS
  ports:
    - number: 443
      name: tls
      protocol: TLS
```

*maps-api.yaml: the app still makes its own HTTPS call; the mesh now knows the host and lets the TLS traffic through on port 443.*

- **hosts:** the exact name the app calls. A wildcard like `*.example.com` is allowed but needs `resolution: NONE`.
- **location:** `MESH_EXTERNAL` for things outside the cluster, so the mesh does not expect a sidecar or mTLS on the other side.
- **resolution:** `DNS` makes Envoy resolve the name itself and spread calls across the returned addresses.
- **protocol:** `TLS` because the app does its own HTTPS. The proxy routes on the SNI name without decrypting anything.

```bash
oc -n tracking apply -f maps-api.yaml
istioctl proxy-config clusters deploy/eta -n tracking --fqdn maps-api.example.com
```

```plaintext
serviceentry.networking.istio.io/maps-api created
SERVICE FQDN             PORT     SUBSET     DIRECTION     TYPE           DESTINATION RULE
maps-api.example.com     443      -          outbound      STRICT_DNS
```

> **Note**
> 
> A ServiceEntry is visible to every namespace by default. Add `exportTo: ["."]` when only its own namespace should use it, which keeps other proxies smaller.

---

## 6. Controlling Who Sees What

By default every sidecar receives config for every service in every namespace the control plane watches. With 160 services that costs memory and push traffic on every pod restart. Service Mesh 3 gives you two controls.

#### discoverySelectors: what istiod watches

In Service Mesh 3 the control plane is defined by an `Istio` resource managed by the Service Mesh operator. `discoverySelectors` tell istiod to ignore namespaces that do not carry a label, so their services never enter the registry.

```yaml
apiVersion: sailoperator.io/v1
kind: Istio
metadata:
  name: default
spec:
  namespace: istio-system
  updateStrategy:
    type: InPlace
  values:
    meshConfig:
      discoverySelectors:
        - matchLabels:
            istio-discovery: enabled
      outboundTrafficPolicy:
        mode: REGISTRY_ONLY
```

*The Istio resource for the mesh. Only namespaces labelled istio-discovery=enabled are watched, and unknown outbound hosts are blocked.*

```bash
oc label namespace tracking istio-discovery=enabled
oc label namespace orders istio-discovery=enabled
```

This replaces the ServiceMeshMemberRoll from Service Mesh 2. Remember that the label only controls discovery. Sidecar injection still needs its own label, such as `istio-injection=enabled` for the default revision.

#### Sidecar resource: what each proxy keeps

A **Sidecar** resource named `default` in a namespace limits which hosts the proxies there receive.

```yaml
apiVersion: networking.istio.io/v1
kind: Sidecar
metadata:
  name: default
  namespace: tracking
spec:
  egress:
    - hosts:
        - "./*"
        - "orders/*"
        - "istio-system/*"
```

*Proxies in tracking only get config for their own namespace, the orders namespace and istio-system.*

---

## 7. Yuvan's Monday, Fixed Properly

After the incident Yuvan wrote a short runbook, and the team used it for every "cannot reach X" ticket after that.

![A troubleshooting flow, top to bottom. It starts with a black node: call fails in the mesh with a 503, a reset or a timeout. First question: is the proxy synced, checked with istioctl proxy-status. If no, check istiod logs and pod health, in grey. If yes, next question in yellow: is the host in clusters, checked with proxy-config clusters. If no, add it with a ServiceEntry or a discovery selector label. If yes, next question in yellow: are endpoints healthy, checked with proxy-config endpoints. If no, fix the pods: readiness, labels and ports. If yes, look at routing, covered in the next lessons, shown in black.](../images/openshift-service-discovery-2/1796031693415-142771329.png)

*Three questions in order: is the proxy synced, does it know the host, and are there healthy endpoints.*

1. **Check sync:** `istioctl proxy-status` showed everything SYNCED.
2. **Ask the proxy:** `mesh-lookup.sh tracking eta maps-api.example.com` printed an empty clusters table. The host was unknown.
3. **Register the host:** Yuvan applied the `maps-api` ServiceEntry with `exportTo` set to the tracking namespace only. Calls recovered in under a minute.
4. **Find other gaps:** the team searched a week of access logs for `BlackHoleCluster` and found two more external hosts, an SMS gateway and a GST lookup API, and added entries for both.
5. **Shrink the proxies:** a `default` Sidecar resource in each namespace listed only the namespaces it really calls.
6. **Measure:** sidecar memory dropped from about 210 MB to about 60 MB, and config pushes after a deploy got much smaller.

> 💡 **What changed**
> 
> Nothing in the app code. The mesh only routes what it knows, so Yuvan made the registry match reality: outside hosts declared with ServiceEntry, and each proxy given only the services its namespace actually calls.

---

## 8. Common Myths

**✅ Pros**

- Reality: apps still use normal DNS names; the mesh adds a pod list inside each proxy.
- Reality: with REGISTRY_ONLY, a host must be in the registry or the call is blocked.
- Reality: each proxy holds config for what it can see, so scoping saves real memory.

**❌ Cons**

- Myth: a service mesh replaces cluster DNS.
- Myth: if DNS resolves a name, the mesh will let the call through.
- Myth: sidecar size is fixed whatever the mesh size.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning on REGISTRY_ONLY without an audit | External calls fail at once | Search access logs for outbound hosts and add ServiceEntries first |
| Debugging with nslookup only | DNS looks fine while the proxy blocks the host | Check proxy-config clusters from the caller |
| Labelling a namespace for injection but not discovery | Pods get sidecars but istiod ignores the namespace | Apply both labels when discoverySelectors are on |
| Sidecar egress list missing a namespace | Calls to that namespace stop matching mesh rules | List every namespace the workload calls, plus istio-system |
| ServiceEntry host differs from the name the app calls | The proxy still treats the host as unknown | Copy the exact host from the app config or access log |

---

## 10. Interview Questions on This Topic

Mesh discovery questions usually come as a scenario: a call fails only after the mesh was added.

| Question | What a strong answer includes |
|---|---|
| How does a sidecar know where pods are? | istiod watches Services and EndpointSlices and pushes clusters and endpoints over xDS |
| What is a ServiceEntry for? | Adding outside hosts or VMs to the registry so mesh policy applies |
| ALLOW_ANY versus REGISTRY_ONLY? | Pass unknown hosts versus block them with BlackHoleCluster |
| Why are sidecars using so much memory? | Full mesh config in every proxy; fix with Sidecar egress and discoverySelectors |
| How do you debug a call that fails in the mesh? | proxy-status, then proxy-config clusters and endpoints from the caller |

#### A weak answer and a strong one

> The mesh uses Kubernetes DNS to find services, so discovery works the same as without a mesh.

> Apps still resolve DNS names, but routing is decided by Envoy. istiod watches Services and EndpointSlices, adds ServiceEntries, and pushes clusters and ready pod IPs over CDS and EDS. When a call fails I run proxy-status, then proxy-config clusters and endpoints from the caller. Once an external maps API broke after REGISTRY_ONLY was enabled, and a ServiceEntry fixed it in a minute.

The strong answer separates DNS from proxy routing and shows a real debugging order.

---

## 11. Try This Today

You can see mesh discovery on a laptop for free in about 45 minutes.

- **Set up:** create a kind cluster, install upstream Istio with `istioctl install --set profile=demo -y` and label the default namespace with `istio-injection=enabled`.
- **Deploy:** apply the Bookinfo sample from the Istio release folder and wait until every pod shows READY 2/2.
- **Look inside:** run `istioctl proxy-config clusters deploy/productpage-v1` and `istioctl proxy-config endpoints deploy/productpage-v1`, then scale `reviews-v1` to zero and run the endpoints command again.
- **Block and allow:** set `meshConfig.outboundTrafficPolicy.mode=REGISTRY_ONLY`, try `curl -sI https://example.com` from a meshed pod, then add a ServiceEntry for example.com and try again.

---

## 12. Key Takeaways

- istiod builds a service registry from Services, EndpointSlices and ServiceEntries and pushes it to every proxy over xDS.
- Apps keep using DNS names, but the caller's Envoy picks the actual pod from its endpoint list.
- With REGISTRY_ONLY, outside hosts need a ServiceEntry or calls are blocked.
- discoverySelectors limit what istiod watches, and Sidecar resources limit what each proxy keeps.
- proxy-status, proxy-config clusters and proxy-config endpoints answer most discovery questions.
- Next up is **Traffic management**, which uses this registry to control timeouts, retries, circuit breaking and where every request goes.
