# Endpoint

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-endpoint

Esha was a DevOps engineer at a logistics company in Chennai that ran its own Kubernetes cluster in a data centre near the office. One Tuesday at 11:05 AM, a routine release of the tracking API went out. All 6 pods came up `Running` and `1/1` ready. Two minutes later the ingress started returning `503 Service Unavailable`, and about 6,000 delivery riders could not mark parcels as delivered from their phones.

The team restarted the pods. Then they restarted the ingress controller. Then they rolled back the ingress config, which had not changed. For 40 minutes everyone looked at the pods, because the pods were the thing that had been released. Finally Esha ran one command and saw the answer in a single word: the Service had `<none>` for endpoints. The new Helm chart had renamed the pod label, and the Service was now pointing at nobody.

The object that showed the problem is called Endpoints. It is the list a Service actually sends traffic to, and reading it is the fastest check in Service debugging.

![Map of this topic. A black header node reads Endpoint and points to six parts in a dashed box. What it holds, the real pod IPs, in yellow. The controller, keeps the list in sync. Ready and not ready, readiness decides traffic. Manual Endpoints, Services without selectors, in yellow. Esha's empty Service, 45 minutes of 503s. And interview questions, what they really ask, in grey.](../images/kubernetes-endpoint/1796029013512-391905346.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Endpoints Object Is

> 💡 **In one line**
> 
> An Endpoints object is a Kubernetes API object, with the same name as its Service, that lists the IP addresses and ports of the pods currently behind that Service, split into ready and not ready addresses.

A Service is only a stable name and a virtual IP. It does not know where the pods are by itself. For a Service with a selector, the control plane keeps a separate object up to date with the actual addresses. In the original API that object is **Endpoints** in the core `v1` group.

Today there are two objects that hold this list. Endpoints is the original. **EndpointSlice** is the newer, scalable version, and it is what kube-proxy and CoreDNS read on current clusters. Both are still created for every Service with a selector, and Endpoints is still the clearest way to learn the idea, so this topic covers it first and the next topic covers EndpointSlice.

---

## 2. Reading Endpoints

Esha's cluster ran Kubernetes 1.34. Here is the command that ended the outage, and what it printed.

```bash
kubectl -n delivery get endpoints tracking-api
```

*Show the address list for the tracking-api Service. The short name `ep` works too.*

```plaintext
Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
NAME           ENDPOINTS   AGE
tracking-api   <none>      214d
```

The warning appears on Kubernetes 1.33 and newer because the Endpoints API is deprecated, which you will read more about in section 6. The important part is `<none>`. The Service exists and has a ClusterIP, but no pod matches it, so the ingress had nowhere to send requests. After the fix, the same command shows real addresses.

```plaintext
Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
NAME           ENDPOINTS                                                     AGE
tracking-api   10.244.1.27:8080,10.244.2.31:8080,10.244.2.44:8080 + 3 more...   214d
```

To see everything the object holds, ask for YAML. This sample was taken during a later rollout, so one pod is still not ready, and it is trimmed to the useful fields.

```bash
kubectl -n delivery get endpoints tracking-api -o yaml
```

```plaintext
apiVersion: v1
kind: Endpoints
metadata:
  name: tracking-api
  namespace: delivery
subsets:
- addresses:
  - ip: 10.244.1.27
    nodeName: worker-1
    targetRef:
      kind: Pod
      name: tracking-api-7c9d6f8b4-kq2lm
      namespace: delivery
  notReadyAddresses:
  - ip: 10.244.3.18
    nodeName: worker-3
    targetRef:
      kind: Pod
      name: tracking-api-7c9d6f8b4-w8xtn
      namespace: delivery
  ports:
  - name: http
    port: 8080
    protocol: TCP
```

- **subsets:** groups of addresses that share the same set of ports.
- **addresses:** pods that matched the selector and are ready. Only these get traffic.
- **notReadyAddresses:** pods that matched but are not ready yet, or are failing readiness.
- **targetRef and nodeName:** which pod owns the IP and which node it runs on, very handy while debugging.
- **ports:** the target port on the pods, here 8080, named after the Service port `http`.

---

## 3. The Controller That Keeps It in Sync

You never write this object for a normal Service. The **Endpoints controller**, one of the controllers inside kube-controller-manager, does it for you.

![How an Endpoints object is maintained, from top to bottom. The kube-apiserver, in black, holds the Service selector and the pods. The Endpoints controller in kube-controller-manager, in yellow, watches them and writes an Endpoints object with the same name as the Service. That object has two lists: addresses, in yellow, where ready pods get traffic, and notReadyAddresses, in grey, for pods that matched but are held back.](../images/kubernetes-endpoint/1796029014318-264908235.png)

*The controller turns a selector and a set of pods into a concrete address list.*

1. It watches Services, pods and their readiness through the API server.
2. For each Service with a selector, it finds pods in the same namespace whose labels match.
3. It puts ready pods in `addresses` and the rest in `notReadyAddresses`.
4. When a pod is added, deleted, moved or changes readiness, it rewrites the object within moments.

The same controller pattern you saw for ReplicaSets applies here: watch the current state, compare with what it should be, and fix the difference. A Service without a selector is skipped completely, which is exactly what makes manual Endpoints possible.

---

## 4. Ready and Not Ready Addresses

A matching label is not enough to receive traffic. The pod must also be ready, which means every container has passed its readiness probe. During a rollout, new pods first appear under `notReadyAddresses` and move to `addresses` once their probe passes.

```bash
kubectl -n delivery get endpoints tracking-api -o jsonpath='{range .subsets[*].notReadyAddresses[*]}{.targetRef.name}{"\n"}{end}'
```

*Print only the names of pods that match the Service but are not ready.*

```plaintext
tracking-api-7c9d6f8b4-w8xtn
```

This is why a pod that is `Running` but shows `0/1` in the READY column gets no requests. Some workloads, such as databases that must find each other before they can become ready, need peers to be visible early. For them a Service can set `publishNotReadyAddresses: true`, which lists every matching pod as ready for that Service. Use it only for that purpose, never to hide a broken probe.

---

## 5. Services Without Selectors: Manual Endpoints

Sometimes the backend is not a pod. Esha's team still had a PostgreSQL server on a VM in the data centre at `10.20.5.14`. To let pods reach it by a cluster name, create a Service with no selector and an Endpoints object you manage yourself, with exactly the same name.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: legacy-postgres
  namespace: delivery
spec:
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
---
apiVersion: v1
kind: Endpoints
metadata:
  name: legacy-postgres
  namespace: delivery
subsets:
  - addresses:
      - ip: 10.20.5.14
    ports:
      - name: postgres
        port: 5432
```

*No selector, so the controller leaves the Endpoints alone. The port name in the Endpoints must match the Service port name.*

Pods can now connect to `legacy-postgres.delivery:5432`. Behind the scenes, the EndpointSlice mirroring controller copies your manual Endpoints into an EndpointSlice, so kube-proxy programs the route as usual.

- **Allowed addresses:** real IPs outside the cluster's Service range. Loopback (127.0.0.0/8) and link local (169.254.0.0/16) addresses are not allowed, and neither are other Services' ClusterIPs.
- **No health checks:** nothing watches that VM. If the database moves to a new IP, the Endpoints stays wrong until you update it.
- **For new manifests:** you can write an EndpointSlice directly instead. The next topic shows how.

> **Note**
> 
> If the outside system has a stable DNS name, an ExternalName Service is often simpler. Manual Endpoints fit when you only have an IP address, or when the client needs a real ClusterIP and port.

---

## 6. Limits and Where Endpoints Stand Today

Endpoints was designed when clusters were small. One object holds every address for a Service, and every change rewrites the whole object and sends it to every watcher. For a Service with thousands of pods that is a lot of traffic for a one pod change. It also has a hard cap.

|  | Endpoints (v1) | EndpointSlice (discovery.k8s.io/v1) |
|---|---|---|
| Objects per Service | Exactly one | One or more slices, 100 endpoints each by default |
| Size limit | 1,000 addresses, then truncated | Grows by adding slices |
| Status in late 2026 | Deprecated since v1.33, still served | The current API |
| Who reads it | Older tools and scripts | kube-proxy, CoreDNS, ingress controllers |
| Dual stack | Only the Service's primary IP family | Separate slices for IPv4 and IPv6 |

When a Service passes 1,000 endpoints, the controller keeps only 1,000 in Endpoints and adds the annotation `endpoints.kubernetes.io/over-capacity: truncated`. Traffic is fine because kube-proxy uses EndpointSlices, but any script reading Endpoints sees a partial list. Deprecated does not mean removed: the Endpoints controller still runs and `kubectl get endpoints` still works, so knowing how to read it remains useful.

---

## 7. Esha's Debugging Path

After the outage Esha wrote a short runbook for the team. It starts at the Service, not at the pods.

![Debugging decision tree from top to bottom. At the top in black: the Service fails with 503 or connection refused. First question, in yellow: are the Endpoints empty, checked with kubectl get endpoints. If yes, compare the Service selector with the pod labels. If no, the next question in yellow: are all addresses in notReady, checked in the yaml. If yes, fix readiness, the probe path, port or timing. If no, check that targetPort matches the container port.](../images/kubernetes-endpoint/1796029014936-499705594.png)

*Three questions find most Service traffic problems in under five minutes.*

```bash
kubectl -n delivery get svc tracking-api -o jsonpath='{.spec.selector}'; echo
kubectl -n delivery get pods -l app.kubernetes.io/name=tracking-api --show-labels
```

*Compare what the Service selects with what the pods carry. Two of the six pods are shown.*

```plaintext
{"app":"tracking-api"}
NAME                           READY   STATUS    RESTARTS   AGE   LABELS
tracking-api-7c9d6f8b4-kq2lm   1/1     Running   0          9m    app.kubernetes.io/name=tracking-api,pod-template-hash=7c9d6f8b4
tracking-api-7c9d6f8b4-p5rjc   1/1     Running   0          9m    app.kubernetes.io/name=tracking-api,pod-template-hash=7c9d6f8b4
```

The Service looked for `app=tracking-api`. The new chart put `app.kubernetes.io/name=tracking-api` on the pods and nothing else. For the immediate fix Esha patched the selector, then changed the chart so the next release would not undo it.

```bash
kubectl -n delivery patch svc tracking-api -p '{"spec":{"selector":{"app":null,"app.kubernetes.io/name":"tracking-api"}}}'
kubectl -n delivery get endpoints tracking-api
```

*Setting a key to null in a merge patch removes it, so the selector now has only the new label.*

Endpoints filled up within a second, the ingress stopped returning 503s, and riders' updates started flowing again. Total outage: 45 minutes, of which 40 were spent looking in the wrong place. The team then added a check in their release pipeline: after every deploy, fail the job if `kubectl get endpointslices -l kubernetes.io/service-name=tracking-api` shows no ready addresses.

> 💡 **The lesson Esha kept**
> 
> Pods being healthy says nothing about whether a Service can reach them. The Endpoints list is the meeting point of selector, labels and readiness, so checking it first turns a long hunt into a two minute answer.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Running pod gets Service traffic only when its labels match and it is ready.
- Reality: the Endpoints controller writes the object for Services with selectors; you write it only for selectorless Services.
- Reality: Endpoints is deprecated but still served and maintained, so existing tools keep working.
- Reality: manual Endpoints have no health checks, so a dead backend stays listed.

**❌ Cons**

- Myth: if a pod is Running, the Service will send traffic to it.
- Myth: you should edit Endpoints by hand to add or remove pods.
- Myth: Endpoints was removed when EndpointSlice arrived.
- Myth: Kubernetes checks the health of IPs you add to manual Endpoints.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Debugging pods first when a Service fails | Time lost while the real issue is the selector | Run kubectl get endpoints first |
| Changing pod labels in a chart without the Service | Endpoints become empty and traffic stops | Change selector and labels together |
| Giving manual Endpoints a different name | The Service never links to it | Use exactly the Service's name |
| Mismatched port names in manual Endpoints | Connections fail even with the right IP | Match the Service port name |
| Reading Endpoints for very large Services | You see at most 1,000 addresses | Read EndpointSlices instead |

---

## 10. Interview Questions on This Topic

Endpoints questions are usually framed as a debugging story, so practise answering them as steps.

| Question | What a strong answer includes |
|---|---|
| What is an Endpoints object? | Same name as the Service, ready and not ready pod IPs and ports |
| Who creates it? | The Endpoints controller in kube-controller-manager, for Services with selectors |
| Service shows no endpoints. Why? | Selector and label mismatch, wrong namespace, or no ready pods |
| How do you point a Service at an external IP? | Selectorless Service plus manual Endpoints or EndpointSlice |
| Endpoints vs EndpointSlice? | One object capped at 1,000 vs sliced and scalable; Endpoints deprecated in v1.33 |

#### A weak answer and a strong one

> Endpoints are the IPs of the pods. Kubernetes manages them automatically.

> An Endpoints object has the same name as its Service and lists ready pod IPs under addresses and the rest under notReadyAddresses. The Endpoints controller fills it from the selector and pod readiness. If a Service returns 503 I check it first: empty means a selector problem, everything not ready means a probe problem. For a VM database I use a selectorless Service with manual Endpoints. On new clusters kube-proxy reads EndpointSlices, and Endpoints is deprecated since 1.33.

The strong answer explains both lists, uses the object as a debugging tool and shows awareness of where the API is heading.

---

## 11. Try This Today

A free 20 minute lab on kind or minikube.

- **Create a Service:** `kubectl create deployment web --image=nginx:1.27 --replicas=3` and `kubectl expose deployment web --port=80`, then `kubectl get endpoints web`.
- **Break the selector:** `kubectl label pods -l app=web app=other --overwrite` and watch the old IPs leave the Endpoints as the ReplicaSet creates fresh pods with new IPs.
- **Watch readiness:** add a readiness probe on a wrong path such as `/healthz` with `kubectl edit deployment web`, then read `notReadyAddresses` in the YAML.
- **Go selectorless:** apply the legacy-postgres example from section 5 with any IP from your LAN and run `kubectl describe svc legacy-postgres`.

---

## 12. Key Takeaways

- An Endpoints object shares its Service's name and lists the pod IPs and ports behind it.
- The Endpoints controller keeps it in sync from the selector, pod labels and readiness.
- Ready pods go in addresses; matching but unready pods go in notReadyAddresses and get no traffic.
- Selectorless Services with manual Endpoints point a cluster name at outside IPs, with no health checks.
- Endpoints is capped at 1,000 addresses and deprecated since v1.33, yet still the fastest first check when a Service fails.
- Next up is **EndpointSlice**, which covers the scalable replacement that kube-proxy and CoreDNS read today.
