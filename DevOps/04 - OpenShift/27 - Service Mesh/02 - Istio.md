# Istio

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-istio

Advik was an SRE at a logistics company in Chennai. Their shipment tracking platform ran 22 services on OpenShift Service Mesh, and about 40,000 delivery partners checked parcel status through it every hour. One Tuesday afternoon a developer renamed the subsets in the `tracking` DestinationRule from `v1` and `v2` to `stable` and `next`. The pull request looked tidy. Nobody noticed that the VirtualService still sent traffic to subset `v1`.

Within seconds every call to `tracking` started returning 503. The pods were healthy, CPU was flat and the application logs were silent, because no request reached the app at all. Advik spent 40 minutes restarting pods and reading Deployment events before someone spotted the stale subset name. About 18,000 status lookups failed, and the partner app's rating dropped by half a star in a week.

The fix was one word in a YAML file. The real lesson was that Advik had been using Istio without knowing how it thinks. This topic is about that engine.

![Map of this topic. A black header node, Istio, points to six parts in two rows. The idea, one control plane and many proxies. Sidecar or ambient, the two data plane modes. istiod, which handles config, certificates and discovery. istioctl, used to analyze and debug. The APIs, VirtualService and friends. Interview questions, what they really ask.](../images/openshift-istio/1796031725601-254249195.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Istio Is

> 💡 **In one line**
> 
> Istio is an open source service mesh: a control plane called istiod reads your Kubernetes Services and Istio resources, turns them into configuration for Envoy proxies, and those proxies then secure, route and measure every call between your services.

Istio was started by Google, IBM and Lyft and released in 2017. It joined the CNCF and became a **graduated** project in July 2023, the same level as Kubernetes and Prometheus. OpenShift Service Mesh 3, which you met in the last topic, is Red Hat's supported build of upstream Istio, so almost everything here applies directly on OpenShift.

Istio does not carry traffic itself. It is a *configuration system* for proxies. Once that clicks, debugging gets much easier: when traffic misbehaves, the question is always what config the proxy received and why.

---

## 2. How Istio Is Built

Early versions of Istio had several control plane services called Pilot, Citadel, Galley and Mixer. In version 1.5 they were merged into one binary, **istiod**, and Mixer was removed. You may still see the old names in blog posts and in some log lines.

![Istio architecture from top to bottom. The Kubernetes API server holds Services, pods and Istio resources. istiod, in yellow, watches it and translates everything into Envoy config. istiod pushes that config over xDS on gRPC, port 15012, to a group of Envoy proxies: the ingress gateway at the edge, a sidecar in pod A and a sidecar in pod B. The proxies send metrics, logs and traces to telemetry, shown in black.](../images/openshift-istio/1796031727480-592810138.png)

*istiod is the brain and never sits in the request path. Envoy proxies do all the real work.*

- **Discovery:** istiod watches Services, EndpointSlices and pods, so every proxy knows the current healthy addresses for every service.
- **Configuration:** it reads VirtualService, DestinationRule, Gateway and other resources and converts them into Envoy listeners, routes and clusters.
- **Certificates:** it acts as a certificate authority, giving every workload a short lived certificate tied to its service account. That identity powers mutual TLS.
- **Injection:** a mutating webhook on port 15017 adds the sidecar to new pods in labelled namespaces.

Because istiod is not in the data path, a short istiod outage does not stop traffic. Proxies keep their last good config. New pods and config changes wait until istiod returns, which is why production meshes run at least two istiod replicas.

---

## 3. The Istio APIs You Will Write

Most daily Istio work is writing a handful of custom resources. Each one has its own topic later in this module, so here is the map.

| Resource | API group | What it controls |
|---|---|---|
| VirtualService | networking.istio.io | How requests to a host are routed: matches, weights, timeouts, retries |
| DestinationRule | networking.istio.io | What happens after routing: subsets, load balancing, connection pools, outlier detection |
| Gateway | networking.istio.io | Ports and TLS on an edge proxy for traffic entering or leaving the mesh |
| ServiceEntry | networking.istio.io | Adds outside services, like a vendor API, to the mesh registry |
| PeerAuthentication | security.istio.io | Whether mutual TLS is required between workloads |
| AuthorizationPolicy | security.istio.io | Which identities may call which workloads, paths and methods |
| Telemetry | telemetry.istio.io | Access logs, metrics and tracing settings |

Here is the tracking setup Advik's team should have had. The DestinationRule defines the subsets by pod label, and the VirtualService must use exactly those names.

```yaml
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata:
  name: tracking
  namespace: logistics
spec:
  host: tracking.logistics.svc.cluster.local
  subsets:
    - name: stable
      labels:
        version: v4
    - name: next
      labels:
        version: v5
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata:
  name: tracking
  namespace: logistics
spec:
  hosts:
    - tracking.logistics.svc.cluster.local
  http:
    - timeout: 3s
      retries:
        attempts: 2
        perTryTimeout: 1s
        retryOn: 5xx,connect-failure
      route:
        - destination:
            host: tracking.logistics.svc.cluster.local
            subset: stable
```

*Subsets live in the DestinationRule. The VirtualService refers to them by name, adds a 3 second timeout and up to two retries.*

Outside services get a ServiceEntry, so the mesh can apply policy and telemetry to them too.

```yaml
apiVersion: networking.istio.io/v1
kind: ServiceEntry
metadata:
  name: sms-gateway
  namespace: logistics
spec:
  hosts:
    - api.sms-vendor.example.com
  location: MESH_EXTERNAL
  ports:
    - number: 443
      name: https
      protocol: TLS
  resolution: DNS
```

*Registers an outside SMS vendor on port 443. The mesh now sees and can measure calls to it.*

> **Note**
> 
> Istio also supports the Kubernetes Gateway API, with resources such as Gateway and HTTPRoute from gateway.networking.k8s.io. New ingress setups and ambient mode lean on it, so learn both styles.

---

## 4. How a Config Change Reaches the Proxies

When Advik's teammate merged the rename, this is what happened in about two seconds.

![Flow of one config change. First row: oc apply saves the VirtualService. istiod sees it through its watch on the API server. istiod translates it into Envoy routes and clusters, in yellow. Second row: istiod pushes the result over xDS only to the affected proxies, in yellow. The next request follows the new route, shown in black.](../images/openshift-istio/1796031729759-11027196.png)

*There is no restart and no rollout. That speed is great for fixes and dangerous for mistakes.*

The route pointed at a cluster for subset `v1` that no longer existed. Envoy answered with 503 and the response flag `NC`, meaning no cluster found. The app never saw the request, which is why its logs were empty.

---

## 5. Sidecar Mode and Ambient Mode

Istio now has two ways to run the data plane. Sidecar mode is what most production meshes use today. **Ambient mode** became generally available upstream in Istio 1.24 and removes the per pod proxy.

|  | Sidecar mode | Ambient mode |
|---|---|---|
| Proxy location | One Envoy in every pod | ztunnel per node, optional waypoint proxies |
| mTLS and L4 policy | Sidecar | ztunnel |
| L7 routing and policy | Sidecar | Waypoint proxy, an Envoy per namespace or service |
| Joining | istio-injection=enabled and restart pods | istio.io/dataplane-mode=ambient, no restart |
| Resource cost | CPU and memory in every pod | Lower, shared per node |
| Maturity | Years of production use | Newer, check your platform's support |

OpenShift Service Mesh 3 supports ambient mode in its newer releases. Read the release notes for your exact version before you plan around it.

---

## 6. istioctl: The Debugging Kit

`istioctl` is the Istio command line tool. Use the version that matches your control plane. Three commands cover most problems.

#### Find mistakes before they hurt

```bash
istioctl analyze -n logistics
```

*Runs dozens of checks on live config in one namespace: missing subsets, unknown hosts, conflicting rules.*

Run against Advik's cluster during the outage, the output would have looked like this; the version in the link matches your istioctl.

```plaintext
Error [IST0101] (VirtualService logistics/tracking) Referenced host+subset in destinationrule not found: "tracking.logistics.svc.cluster.local+v1"
Error: Analyzers found issues when analyzing namespace: logistics.
See https://istio.io/v1.27/docs/reference/config/analysis for more information about causes and resolutions.
```

#### Check every proxy got its config

```bash
istioctl proxy-status
```

```plaintext
NAME                                            CLUSTER        CDS      LDS      EDS      RDS      ECDS       ISTIOD                     VERSION
tracking-v4-7c9d6f5b8-2xkqp.logistics           Kubernetes     SYNCED   SYNCED   SYNCED   SYNCED   IGNORED    istiod-7d9c6b8f5d-q2lmx    1.27.3
parcel-api-5b8f7d9c6-mz7lt.logistics            Kubernetes     SYNCED   SYNCED   SYNCED   SYNCED   IGNORED    istiod-7d9c6b8f5d-q2lmx    1.27.3
```

`SYNCED` means the proxy has the latest config istiod sent. `STALE` means a push was not acknowledged, which points to a network or resource problem between the proxy and istiod.

#### Explain what applies to one pod

```bash
istioctl x describe pod parcel-api-5b8f7d9c6-mz7lt -n logistics
```

*Lists the Service, VirtualService, DestinationRule and mTLS mode that affect this pod.*

---

## 7. Advik's Fix, Done Properly

Fixing the subset name took one minute. Making sure it never happened again took an afternoon.

1. **Restore traffic:** change `subset: v1` to `subset: stable` and apply. Calls recovered within two seconds.
2. **Confirm the push:** `istioctl proxy-status` showed every proxy `SYNCED`.
3. **Move mesh YAML into Git:** all VirtualServices and DestinationRules now live in one `mesh/` folder deployed by Argo CD.
4. **Analyze in CI:** every pull request runs `istioctl analyze` on the folder, without needing cluster access.
5. **Alert on 503 with NC or NR flags:** a Prometheus alert on `istio_requests_total` filtered by `response_flags`.

```bash
#!/usr/bin/env bash
set -euo pipefail
DIR="${1:-mesh}"
istioctl analyze --use-kube=false --recursive "$DIR"
echo "mesh config in $DIR passed istioctl analyze"
```

*A CI step that fails the pull request when istioctl analyze finds an error in the mesh folder.*

Two weeks later another developer made the same rename. The pipeline failed with `IST0101` and the pull request never merged.

> 💡 **What changed**
> 
> Advik stopped treating Istio YAML as harmless settings. It is live routing code that reaches every proxy in seconds, so it gets the same review, tests and alerts as application code.

---

## 8. Common Myths

**✅ Pros**

- Reality: istiod is outside the request path; proxies keep working on their last config.
- Reality: OpenShift Service Mesh 3 tracks upstream Istio, so Istio docs and istioctl apply.
- Reality: Istio config is applied in seconds, so a typo is an instant outage without checks.
- Reality: ambient mode can run without any sidecar in the pod.

**❌ Cons**

- Myth: if istiod goes down, all traffic stops.
- Myth: OpenShift's mesh is too different for Istio knowledge to help.
- Myth: mesh YAML is just settings and does not need review.
- Myth: Istio always means a sidecar in every pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming subsets without updating routes | 503 with the NC flag for every call | Run istioctl analyze before merging |
| Reading only app logs during a 503 | The request never reached the app | Check proxy access logs and response flags |
| Short host names across namespaces | Rules match the wrong service or none | Use the full name like tracking.logistics.svc.cluster.local |
| Running a single istiod replica | New pods cannot start during its restart | Run two or more replicas with a PodDisruptionBudget |
| Mixing istioctl versions | Wrong output or failed commands | Match istioctl to the control plane version |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain Istio's architecture. | istiod as control plane, Envoy proxies as data plane, xDS between them |
| What does istiod do? | Discovery, config translation, certificate authority, sidecar injection webhook |
| VirtualService vs DestinationRule? | Routing decision first, then subsets, load balancing and connection policy |
| Sidecar vs ambient? | Per pod Envoy versus ztunnel per node plus optional waypoints |
| A service returns 503 but pods are healthy. Steps? | istioctl analyze, proxy-status, access log response flags, config diff |

#### A weak answer and a strong one

> Istio is a service mesh that gives you traffic management and security. It uses sidecars.

> Istio has a control plane, istiod, that watches Kubernetes and Istio resources, converts them to Envoy config and pushes it over xDS. It is also the CA that gives every workload an identity for mTLS. The Envoy proxies, as sidecars or in ambient mode, carry the traffic. When we had 503s with healthy pods, istioctl analyze showed a VirtualService pointing at a missing subset, and we added that check to CI.

The strong answer shows the mechanism, not just features, and proves it with a real debugging story.

---

## 11. Try This Today

Break and fix Istio on purpose in about 30 minutes, free on your laptop.

- **Set up:** create a kind cluster, run `istioctl install --set profile=demo -y` and label the default namespace with `istio-injection=enabled`.
- **Deploy:** apply the Bookinfo sample and its `destination-rule-all.yaml` from the Istio download folder.
- **Break it:** write a VirtualService for `reviews` that points at a subset named `v9`.
- **Find it:** run `istioctl analyze` and read the IST0101 error, then call the page and see the 503.
- **Fix it:** change the subset to `v1` and confirm with `istioctl proxy-status`.

---

## 12. Key Takeaways

- Istio is a CNCF graduated service mesh; istiod is its single control plane binary.
- istiod handles discovery, config translation, certificates and injection, and stays out of the request path.
- VirtualService routes, DestinationRule shapes what happens after routing, and subset names must match exactly.
- Sidecar mode puts Envoy in every pod; ambient mode uses ztunnel per node and optional waypoints.
- istioctl analyze, proxy-status and x describe solve most config problems, and analyze belongs in CI.
- Next up is **Envoy**, which looks inside the proxy itself: listeners, routes, clusters, ports and the response flags that explain every failed request.
