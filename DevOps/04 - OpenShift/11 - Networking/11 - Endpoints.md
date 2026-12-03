# Endpoints

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-endpoints

Manav worked as an SRE at a logistics company in Pune whose app tracks about 18,000 delivery riders across six cities. The rider app talks to an `orders-api` service running on OpenShift, behind a route at `orders.apps.ocp.logistics.in`. One Thursday at 6:40 PM, peak dinner delivery time, a routine release went out. Three new pods came up, all green, all *Running* and *1/1 Ready*. Yet every rider request got the HAProxy page that says *Application is not available*.

For 22 minutes the team restarted pods, scaled from 3 to 6 replicas and even rolled back the database migration. Nothing changed. About 4,000 delivery status updates failed and the support team took 300 calls from restaurants. Finally a senior engineer ran one command, `oc get endpoints orders-api`, and the answer was a single word: `<none>`. The release had renamed the pod label from `app: orders-api` to `app.kubernetes.io/name: orders-api`, but the Service still selected the old label. The pods were healthy. The Service simply had nobody to send traffic to. This lesson makes sure that word `<none>` is the first thing you check, not the last.

![Map of this topic. A black header node, Endpoints, points to six parts. What Endpoints are, the pod IPs behind a Service. The Endpoints controller, which turns a selector into an IP list. Reading them with oc, using get, describe and yaml. Ready and not ready, where readiness decides the list. Manual Endpoints, for databases that live outside the cluster. Interview questions, what they really ask.](../images/openshift-endpoints/1796025416673-790285273.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Endpoints Actually Are

> 💡 **In one line**
> 
> An Endpoints object is the live list of pod IP addresses and ports that sit behind a Service, kept up to date by a controller so that traffic sent to the Service name reaches real, ready pods.

A **Service** in OpenShift is only a stable name and a virtual IP, for example `172.30.84.17` from the default service network `172.30.0.0/16`. That IP does not belong to any pod. Something has to answer the question "which pods are behind this Service right now?" That answer is stored in an object of kind **Endpoints**, in API group `v1`, with exactly the same name and namespace as the Service.

Pods come and go all the time. A rollout replaces them, the autoscaler adds them, a node drain moves them. Each new pod gets a new IP from the cluster network, usually `10.128.0.0/14` on OpenShift. The Endpoints object is how the cluster keeps track of those moving IPs without you editing anything.

> A Service is a promise. Endpoints are the proof that someone is there to keep it.

---

## 2. How the Endpoints Controller Fills the List

You almost never create Endpoints by hand. The **Endpoints controller**, part of `kube-controller-manager`, watches every Service that has a `selector` and every pod. When a pod's labels match the selector, its IP and the Service's target port go into the list. When the pod is deleted or stops matching, it leaves the list within seconds.

Next to it runs the **EndpointSlice controller**, which builds the newer EndpointSlice objects from the same Service and pods. This matters on OpenShift: the default network plugin, **OVN-Kubernetes**, and the router both read EndpointSlices, not Endpoints. The old Endpoints object is still created and still useful for reading, but it is no longer what moves the packets.

![How Endpoints are produced, from top to bottom. A Service called orders-api with selector app=orders-api, and the pods with that label along with their readiness probe result, both feed the Endpoints controller in kube-controller-manager, highlighted in yellow. The same two inputs also feed the EndpointSlice controller, which runs side by side. The Endpoints controller writes the Endpoints object, which has the same name as the Service, also yellow. The EndpointSlice controller writes EndpointSlices holding up to 100 IPs each. The Endpoints object is read by oc get endpoints, older tools and scripts, shown in grey. The EndpointSlices are read by OVN-Kubernetes, shown in black, which programs Service load balancing.](../images/openshift-endpoints/1796025417519-141002524.png)

*Two controllers build two views of the same pods. OVN-Kubernetes uses the slices; oc and older tools still read Endpoints.*

- **Selector:** the labels in `spec.selector` of the Service. An exact match is required, including the key name.
- **Target port:** the Service's `targetPort`, resolved per pod. A named port like `http` is looked up in each container's port list.
- **Readiness:** pods that fail their readiness probe go into a separate not ready list instead of the ready one.
- **Truncation:** an Endpoints object holds at most 1,000 addresses. Beyond that the controller cuts the list and adds the annotation `endpoints.kubernetes.io/over-capacity: truncated`.

---

## 3. Reading Endpoints with oc

These commands work with `oc` or `kubectl`. The outputs below are from an OpenShift 4.20 cluster on AWS; your IPs and names will differ.

#### The quick look

```bash
oc get endpoints orders-api -n logistics
```

*Shows every ready pod IP and port behind the Service. `ep` is the short name.*

```plaintext
Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
NAME         ENDPOINTS                                            AGE
orders-api   10.128.2.14:8080,10.129.0.31:8080,10.131.0.9:8080    41d
```

The warning line appears because OpenShift 4.20 is built on Kubernetes 1.33, where the Endpoints API was marked deprecated. The object still works. The warning goes to stderr, so it does not break scripts that parse stdout.

#### The detailed look

```bash
oc describe endpoints orders-api -n logistics
```

```plaintext
Name:         orders-api
Namespace:    logistics
Labels:       app=orders-api
Annotations:  endpoints.kubernetes.io/last-change-trigger-time: 2026-11-26T13:10:42Z
Subsets:
  Addresses:          10.128.2.14,10.129.0.31
  NotReadyAddresses:  10.131.0.9
  Ports:
    Name  Port  Protocol
    ----  ----  --------
    http  8080  TCP

Events:  <none>
```

Here two pods are ready and one is not. Only the two in *Addresses* receive traffic. The *last-change-trigger-time* annotation tells you when the list last changed, which is handy when you line it up with an incident timeline.

#### The raw object

```bash
oc get endpoints orders-api -n logistics -o yaml
```

```yaml
apiVersion: v1
kind: Endpoints
metadata:
  name: orders-api
  namespace: logistics
  labels:
    app: orders-api
subsets:
  - addresses:
      - ip: 10.128.2.14
        nodeName: worker-0.ocp.logistics.internal
        targetRef:
          kind: Pod
          name: orders-api-6f8d9c7b54-4kq2x
          namespace: logistics
      - ip: 10.129.0.31
        nodeName: worker-1.ocp.logistics.internal
        targetRef:
          kind: Pod
          name: orders-api-6f8d9c7b54-p7m9d
          namespace: logistics
    notReadyAddresses:
      - ip: 10.131.0.9
        nodeName: worker-2.ocp.logistics.internal
        targetRef:
          kind: Pod
          name: orders-api-6f8d9c7b54-zt5wb
          namespace: logistics
    ports:
      - name: http
        port: 8080
        protocol: TCP
```

*Trimmed output. `targetRef` tells you exactly which pod owns each IP.*

---

## 4. Ready and Not Ready Addresses

A pod lands in `addresses` only when its readiness probe passes. During startup, or when the probe fails, it sits in `notReadyAddresses` and gets no traffic. This is how a rolling update avoids sending users to a Java app that is still warming up.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: logistics
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: quay.io/logistics/orders-api:2.14.0
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: http
            initialDelaySeconds: 10
            periodSeconds: 5
            failureThreshold: 3
```

*The pod template label must match the Service selector, and the readiness probe decides which list the pod joins.*

With this probe, a pod that fails three checks in a row, about 15 seconds, moves from `addresses` to `notReadyAddresses`. When it passes again it moves back. No restart happens; readiness only controls traffic. Liveness is the probe that restarts containers.

Some apps need peers to find each other before they are ready, like a database cluster forming a quorum. For those, a headless Service can set `publishNotReadyAddresses: true`, and every pod is published as ready no matter what the probe says. Use it only for that kind of peer discovery, never for user traffic.

---

## 5. Manual Endpoints for Services Outside the Cluster

Sometimes the thing you want to reach is not a pod. A classic case at Indian banks and logistics firms is a PostgreSQL or Oracle database on a VM in the data centre. You can give it a normal Service name inside the cluster by creating a Service *without* a selector and writing the Endpoints yourself.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: billing-db
  namespace: logistics
spec:
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
---
apiVersion: v1
kind: Endpoints
metadata:
  name: billing-db
  namespace: logistics
subsets:
  - addresses:
      - ip: 10.20.5.40
      - ip: 10.20.5.41
    ports:
      - name: postgres
        port: 5432
```

*No selector on the Service, so the controller leaves the Endpoints alone. The names and the port name must match exactly.*

```bash
oc apply -f billing-db.yaml
oc get endpoints billing-db -n logistics
```

```plaintext
service/billing-db created
endpoints/billing-db created
NAME         ENDPOINTS                         AGE
billing-db   10.20.5.40:5432,10.20.5.41:5432   4s
```

Apps now connect to `billing-db.logistics.svc.cluster.local:5432`. If the database moves, you change one Endpoints object instead of redeploying every app. Behind the scenes the **EndpointSlice mirroring controller** copies your manual Endpoints into an EndpointSlice, so OVN-Kubernetes can route to them.

> **Note**
> 
> OpenShift guards this feature. A normal project user cannot point manual Endpoints at IPs inside the pod or service network, because that could hijack traffic meant for another team. Pointing at outside addresses like 10.20.5.40 works with the usual edit or admin role. Loopback and link local addresses are rejected for everyone.

---

## 6. Endpoints Compared with EndpointSlices

|  | Endpoints | EndpointSlices |
|---|---|---|
| API | v1, kind Endpoints | discovery.k8s.io/v1, kind EndpointSlice |
| Objects per Service | Exactly one, same name | One or more, named like orders-api-x7k2p |
| Size limit | 1,000 addresses, then truncated | 100 endpoints per slice by default, more slices as needed |
| Update cost | Whole object rewritten on any change | Only the changed slice is rewritten |
| Dual stack | Mixed in one object | Separate slices for IPv4 and IPv6 |
| Who reads it on OpenShift | oc, older tools, some monitoring | OVN-Kubernetes, the router, CoreDNS |
| Status in 2026 | Deprecated since Kubernetes 1.33, still served | The current, recommended API |

Deprecated does not mean gone. The Endpoints API is not scheduled for removal, because so much tooling depends on it. But new automation should read EndpointSlices, and the next lesson covers them in depth.

---

## 7. Manav's Incident, Replayed Properly

Here is the same 6:40 PM release once Manav treats Endpoints as the first check. The fix takes under four minutes.

![Debugging flow from top to bottom. A black node says the route returns 503, Application is not available. Next, run oc get endpoints for that Service. A yellow decision asks whether it shows none. If yes, compare the Service selector with the pod labels, then fix the selector or the pod labels, shown in black. If no, a second yellow decision asks whether all addresses are not ready. If yes, check the readiness probe path, port and timing. If no, check that targetPort matches the container port.](../images/openshift-endpoints/1796025418242-674122007.png)

*Empty Endpoints point to labels. Not ready Endpoints point to probes. Full Endpoints with errors point to ports.*

1. **Check the list:** `oc get endpoints orders-api -n logistics` shows `<none>`.
2. **Read the selector:** `oc get svc orders-api -n logistics -o jsonpath='{.spec.selector}'` prints `{"app":"orders-api"}`.
3. **Read the pod labels:** `oc get pods -n logistics --show-labels` shows only `app.kubernetes.io/name=orders-api`.
4. **Fix the mismatch:** update the Service selector in Git and let the pipeline apply it, or patch it during the incident and commit right after.
5. **Verify:** Endpoints show three IPs and the route answers with HTTP 200.
6. **Prevent it:** add a pipeline check that fails when any selector based Service has empty Endpoints after a deploy.

```bash
oc patch svc orders-api -n logistics --type=merge \
  -p '{"spec":{"selector":{"app":null,"app.kubernetes.io/name":"orders-api"}}}'
oc get endpoints orders-api -n logistics
```

*A merge patch: `null` removes the old key and the new key is added.*

```plaintext
service/orders-api patched
NAME         ENDPOINTS                                            AGE
orders-api   10.128.2.40:8080,10.129.0.52:8080,10.131.0.18:8080   41d
```

The post deploy check Manav added to the pipeline is a short script:

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: check-endpoints.sh <namespace>}"
failed=0

for svc in $(oc get svc -n "$ns" -o jsonpath='{range .items[?(@.spec.selector)]}{.metadata.name}{"\n"}{end}'); do
  ips=$(oc get endpoints "$svc" -n "$ns" -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null || true)
  if [[ -z "$ips" ]]; then
    echo "EMPTY endpoints: $svc"
    failed=1
  fi
done

exit "$failed"
```

*Lists only Services that have a selector, then fails the job if any of them has no ready address.*

```plaintext
EMPTY endpoints: orders-api
```

> 💡 **What changed**
> 
> Nothing about the cluster. The pods were healthy the whole time. What changed was the order of questions: before blaming pods, the network or the database, Manav asks whether the Service has any ready Endpoints at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: Running and even Ready pods get no traffic if the Service selector does not match their labels.
- Reality: on OpenShift, OVN-Kubernetes and the router read EndpointSlices; Endpoints are a parallel view.
- Reality: deprecated APIs keep working; Endpoints are still served and still useful for reading.
- Reality: a Service without a selector plus manual Endpoints is a clean way to name an outside database.

**❌ Cons**

- Myth: if the pods are Running, the Service must be working.
- Myth: kube-proxy reads the Endpoints object to route every packet.
- Myth: Endpoints are deprecated, so they have already stopped working.
- Myth: a Service can only ever point at pods inside the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing pod labels without the Service selector | Endpoints go empty and the route returns 503 | Change both in the same commit and check Endpoints after deploy |
| Editing controller managed Endpoints by hand | The controller overwrites your change in seconds | Fix the Service or the pods, not the Endpoints |
| Port name in manual Endpoints not matching the Service | Connections fail even though IPs are listed | Use the same port name in both objects |
| Treating NotReadyAddresses as a network fault | Hours spent on network policies and DNS | Check the readiness probe path, port and timing first |
| Building new tools on the Endpoints API | Deprecation warnings and the 1,000 address limit | Read EndpointSlices in new automation |

---

## 10. Interview Questions on This Topic

Endpoints come up in almost every OpenShift or Kubernetes networking round, usually inside a troubleshooting question.

| Question | What a strong answer includes |
|---|---|
| What is an Endpoints object? | Live list of ready pod IPs and ports behind a Service, same name, kept by a controller |
| A route returns 503 but pods are Running. What do you check? | oc get endpoints first, then selector versus labels, then readiness, then targetPort |
| What are NotReadyAddresses? | Pods failing readiness; listed but get no traffic until the probe passes |
| How do you point a Service at an outside database? | Service without selector plus manual Endpoints with matching name and port name |
| Endpoints or EndpointSlices? | Endpoints deprecated since 1.33, 1,000 address limit; slices scale and are what OVN-Kubernetes reads |

#### A weak answer and a strong one

> Endpoints are the IPs of the pods. Kubernetes creates them automatically.

> An Endpoints object has the same name as its Service and lists the ready pod IPs and ports, with failing pods under notReadyAddresses. The Endpoints controller builds it from the selector. On OpenShift the dataplane actually reads EndpointSlices, and Endpoints are deprecated since 1.33 but still served. When a route returned 503 during a release at my last job, oc get endpoints showed none because a label was renamed, and we added a post deploy check for empty Endpoints.

The strong answer covers what fills the object, the ready versus not ready split, the current state of the API and a real troubleshooting story. Interviewers love that last part because it proves the candidate has actually used the command under pressure.

---

## 11. Try This Today

You can practise on the free Developer Sandbox for Red Hat OpenShift, or on any local Kubernetes cluster like kind or minikube. It takes about 20 minutes.

- **Create an app:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2` then `oc expose deployment web --port=8080`.
- **Look at the list:** run `oc get endpoints web` and `oc describe endpoints web`, and match each IP with `oc get pods -o wide`.
- **Break it on purpose:** `oc label pods -l app=web app=broken --overwrite`, then watch the Endpoints go to `<none>` while the Deployment creates fresh pods that bring them back.
- **Go outside:** create a selectorless Service and a manual Endpoints object pointing at any public IP on port 443, then run `oc get endpointslices` to see the mirrored slice.

---

## 12. Key Takeaways

- An Endpoints object lists the ready pod IPs and ports behind a Service and always shares the Service's name.
- The Endpoints controller builds it from the Service selector; one wrong label leaves it empty and the route returns 503.
- Pods failing readiness sit in notReadyAddresses and get no traffic until the probe passes again.
- A Service without a selector plus manual Endpoints gives an outside database a stable in cluster name.
- Endpoints are deprecated since Kubernetes 1.33 but still served; OVN-Kubernetes and the router read EndpointSlices.
- Next up is **EndpointSlices**, which explains how the newer API splits large Services into slices and why OpenShift networking depends on it.
