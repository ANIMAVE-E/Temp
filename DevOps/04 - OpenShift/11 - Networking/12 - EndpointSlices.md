# EndpointSlices

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-endpointslices

Trisha was an SRE at a movie and event ticketing company in Hyderabad. The `booking-api` service ran on OpenShift with 60 pods spread over three zones in the AWS Mumbai region, and it handled seat locks for every show. The team shipped about eight releases a day. Each release came with an ugly side effect: for roughly 45 seconds, a small stream of requests failed with HTTP 502. On a busy Friday with a big Telugu release, that meant about 1,800 failed seat locks per deploy and a lot of users staring at "Something went wrong".

The team had stared at `oc get endpoints booking-api` during deploys many times. It only showed which IPs were ready and which were not. It could not tell them which pods were already shutting down, or whether those pods were still able to serve. Trisha switched to reading the EndpointSlices instead, and within one deploy the problem was obvious: pods were marked as terminating and the app process quit the same instant, while some connections were still on their way. This lesson covers the API that showed Trisha the truth, and how the fix took deploy errors to zero.

![Map of this topic. A black header node, EndpointSlices, points to six parts. What a slice is, a chunk of a Service. Why Endpoints fell short, one big object. Reading slices with oc, using labels, yaml and jsonpath. Ready, serving, terminating, the three endpoint conditions. Trisha's deploy errors, fixed with conditions. Interview questions, what they really ask.](../images/openshift-endpointslices/1796025605548-424574715.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EndpointSlices Are

> 💡 **In one line**
> 
> An EndpointSlice is a small object in the discovery.k8s.io/v1 API that holds a chunk of the network endpoints behind a Service, up to 100 by default, along with their ports, zones and ready, serving and terminating conditions.

In the previous lesson you saw that a Service has exactly one Endpoints object with the same name. EndpointSlices take a different approach. A Service gets *one or more* slices, each with a generated name like `booking-api-4tq8n`. They are linked back to the Service through the label `kubernetes.io/service-name`, not through the name.

The API has been stable since Kubernetes 1.21. On OpenShift it is not an optional extra. OVN-Kubernetes, the default network plugin, builds Service load balancing from EndpointSlices. The OpenShift router and CoreDNS read them too. If you want to know what the network actually sees, this is the object to read.

> Endpoints tell you who is behind a Service. EndpointSlices also tell you who is on the way out.

---

## 2. Why One Endpoints Object Was Not Enough

The old Endpoints object puts every pod of a Service into one document. Every time a single pod changes, the whole object is rewritten and sent to every component that watches it, on every node.

A rough example: a Service with 1,000 pods has an Endpoints object of around 120 KB. In a cluster of 100 nodes, one pod restart pushes about 12 MB across the control plane. A rolling update of all 1,000 pods pushes around 12 GB. With slices, only the changed slice of 100 endpoints, roughly 12 KB, is rewritten and sent.

| Problem with Endpoints | How EndpointSlices fix it |
|---|---|
| Whole object rewritten on every pod change | Only the slice holding that pod is rewritten |
| Hard cap of 1,000 addresses, then truncated | As many slices as needed, 100 endpoints each by default |
| Only ready or not ready | Ready, serving and terminating conditions per endpoint |
| No zone information | Each endpoint carries its zone and node name |
| IPv4 and IPv6 mixed together | One address type per slice: IPv4 or IPv6 |

The limit of 100 per slice is set by the `--max-endpoints-per-slice` flag of kube-controller-manager, which can go up to 1,000. On OpenShift you leave this alone; the control plane is managed by operators, and the default is a good balance between object size and number of objects.

---

## 3. Anatomy of an EndpointSlice

Here is one slice of `booking-api`, trimmed to two endpoints. It comes from `oc get endpointslice booking-api-4tq8n -n ticketing -o yaml` on an OpenShift 4.20 cluster on AWS.

```yaml
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: booking-api-4tq8n
  namespace: ticketing
  labels:
    kubernetes.io/service-name: booking-api
    endpointslice.kubernetes.io/managed-by: endpointslice-controller.k8s.io
addressType: IPv4
ports:
  - name: http
    port: 8080
    protocol: TCP
endpoints:
  - addresses:
      - 10.128.4.21
    conditions:
      ready: true
      serving: true
      terminating: false
    nodeName: worker-a1.ocp.ticketing.internal
    zone: ap-south-1a
    targetRef:
      kind: Pod
      name: booking-api-5c9d7f6b8-2xq7l
      namespace: ticketing
  - addresses:
      - 10.129.2.37
    conditions:
      ready: false
      serving: true
      terminating: true
    nodeName: worker-b2.ocp.ticketing.internal
    zone: ap-south-1b
    targetRef:
      kind: Pod
      name: booking-api-5c9d7f6b8-h4w9t
      namespace: ticketing
```

*The second endpoint is a pod that is shutting down but can still answer requests already sent to it.*

- **kubernetes.io/service-name:** the label that ties the slice to its Service. Always select slices with this label.
- **endpointslice.kubernetes.io/managed-by:** who owns the slice. The built in controller uses `endpointslice-controller.k8s.io`.
- **addressType:** `IPv4` or `IPv6`. A dual stack Service gets separate slices for each.
- **ports:** shared by every endpoint in this slice. Pods with different port numbers end up in different slices.
- **conditions:** the per endpoint state, covered in section 5.
- **zone and nodeName:** where the pod runs, used for topology features and handy during zone outages.

![How a Service maps to slices, from top to bottom. The Service booking-api with selector app=booking-api feeds the EndpointSlice controller, highlighted in yellow, which groups 240 pod IPs. The controller writes three slices side by side inside a dashed box: slice 4tq8n with 100 endpoints, slice 9jz2c with 100 endpoints and slice kx7wm with 40 endpoints, short for booking-api-4tq8n and so on. The slices are read by OVN-Kubernetes, shown in black, which builds the Service load balancers, and by the router and CoreDNS, shown in grey.](../images/openshift-endpointslices/1796025606664-682509363.png)

*One Service, many slices. When one pod changes, only its slice is rewritten.*

---

## 4. Reading Slices with oc

These commands work with `oc` or `kubectl`. Outputs are from the same OpenShift 4.20 cluster; your names and IPs will differ.

#### List the slices of one Service

```bash
oc get endpointslices -n ticketing -l kubernetes.io/service-name=booking-api
```

*Never guess slice names. Always select by the service-name label.*

```plaintext
NAME                ADDRESSTYPE   PORTS   ENDPOINTS                                      AGE
booking-api-4tq8n   IPv4          8080    10.128.4.21,10.129.2.37,10.130.0.15 + 97 more...   63d
booking-api-9jz2c   IPv4          8080    10.128.6.8,10.131.2.44,10.129.4.12 + 97 more...    63d
booking-api-kx7wm   IPv4          8080    10.130.2.9,10.128.4.30,10.131.0.27 + 37 more...    9d
```

#### See the conditions of every endpoint

```bash
oc get endpointslices -n ticketing -l kubernetes.io/service-name=booking-api \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\t"}{.zone}{"\t"}{.conditions.ready}{"\t"}{.conditions.serving}{"\t"}{.conditions.terminating}{"\n"}{end}' | head -4
```

*Columns: IP, zone, ready, serving, terminating.*

```plaintext
10.128.4.21	ap-south-1a	true	true	false
10.129.2.37	ap-south-1b	false	true	true
10.130.0.15	ap-south-1c	true	true	false
10.128.6.8	ap-south-1a	true	true	false
```

#### Watch them change during a rollout

```bash
oc get endpointslices -n ticketing -l kubernetes.io/service-name=booking-api -w
```

Every line that appears is a slice being rewritten. During a rollout you see the same few slices update again and again, which is exactly the point: the rest stay untouched.

---

## 5. Endpoint Conditions: Ready, Serving, Terminating

This is the feature that solved Trisha's problem. Each endpoint carries three conditions, and they mean different things.

| Condition | Meaning | Who uses it |
|---|---|---|
| ready | Serving and not terminating. Safe for new traffic | Load balancing picks ready endpoints first |
| serving | Readiness probe passes, even while terminating | Fallback when no ready endpoints are left |
| terminating | The pod has a deletion timestamp and is shutting down | Tells proxies and humans the pod is on its way out |

When a pod is deleted, its endpoint does not vanish at once. It flips to `ready: false` and `terminating: true`, and `serving` keeps following the readiness probe. New connections stop going to it, but the pod still has time to finish what it is doing. The old Endpoints object collapses all of this into a single "not ready", which is why the team could never see it.

![Lifecycle of a pod endpoint during a deploy, in two rows. First row, left to right: the pod is running, ready and serving. The pod is deleted and the preStop sleep starts, highlighted in yellow. The slice is updated with terminating true, also yellow. Second row, left to right: traffic drains as open requests finish. SIGTERM arrives after the sleep and the app exits cleanly. The endpoint is removed, shown in black, with zero failed requests.](../images/openshift-endpointslices/1796025607483-272941056.png)

*A graceful exit gives the network time to notice the terminating condition before the app stops listening.*

---

## 6. Trisha's Deploy Errors, Fixed Properly

Reading the slices during one deploy, Trisha saw a pattern. A pod got `terminating: true`, and in the same second the Node.js process received SIGTERM and exited. Updating every node and router takes a moment, so for a second or two some requests still reached a pod that had already closed its port. Here is what fixed it.

1. **Observe:** run the jsonpath command above with `-w` during a deploy and note when `terminating` flips.
2. **Add a preStop pause:** a 10 second `sleep` in a preStop hook, so the process keeps serving while the network catches up.
3. **Shut down gracefully:** on SIGTERM the app stops accepting new connections and finishes open requests.
4. **Give enough time:** set `terminationGracePeriodSeconds` longer than the preStop sleep plus the longest request.
5. **Keep readiness honest:** the readiness probe returns 503 once shutdown begins, so `serving` turns false too.
6. **Verify:** run a load test with `hey` or `k6` during a rollout and count non 2xx responses.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: ticketing
spec:
  replicas: 60
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 25%
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: booking-api
          image: quay.io/ticketing/booking-api:3.8.2
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: http
            periodSeconds: 5
          lifecycle:
            preStop:
              exec:
                command: ["/bin/sh", "-c", "sleep 10"]
```

*The preStop sleep runs before SIGTERM reaches the app, and 45 seconds leaves room for it plus slow requests.*

After the change, Trisha checked the slices during the next rollout. Each old pod sat in the terminating state for about 10 seconds with no traffic arriving, then disappeared. The load test showed 0 errors out of 52,000 requests.

```plaintext
Status code distribution:
  [200]	52000 responses
```

> 💡 **What changed**
> 
> Not the cluster, not the network plugin. Trisha simply looked at the object the network actually reads, saw the terminating condition, and gave each pod time to leave cleanly. The 45 seconds of errors were a timing problem that the old Endpoints view could not show.

---

## 7. Mirrored and Custom Slices

Remember the selectorless Service with manual Endpoints for an outside database? You do not need to write slices for it. The **EndpointSlice mirroring controller** copies those Endpoints into a slice automatically, labelled `endpointslice.kubernetes.io/managed-by: endpointslicemirroring-controller.k8s.io`.

You can also write EndpointSlices directly, which is the modern way to point a Service at outside IPs. Use your own `managed-by` value so the built in controllers leave the slice alone.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments-db
  namespace: ticketing
spec:
  ports:
    - name: postgres
      port: 5432
      targetPort: 5432
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: payments-db-1
  namespace: ticketing
  labels:
    kubernetes.io/service-name: payments-db
    endpointslice.kubernetes.io/managed-by: platform-team
addressType: IPv4
ports:
  - name: postgres
    port: 5432
    protocol: TCP
endpoints:
  - addresses:
      - 10.40.8.15
    conditions:
      ready: true
```

*The service-name label is what links this slice to the Service. The port name must match.*

> **Note**
> 
> Do not edit slices owned by endpointslice-controller.k8s.io. The controller rewrites them within seconds. Fix the Service selector, the pod labels or the readiness probe instead.

---

## 8. Common Myths

**✅ Pros**

- Reality: OVN-Kubernetes, the router and CoreDNS read EndpointSlices, so they are what the network really uses.
- Reality: a slice name is generated; you find slices by the kubernetes.io/service-name label.
- Reality: a terminating pod can still be serving, and the conditions show both facts separately.
- Reality: slices hold 100 endpoints by default and a Service can have as many slices as it needs.

**❌ Cons**

- Myth: EndpointSlices are an optional extra that only huge clusters need.
- Myth: a Service's slice always has the same name as the Service.
- Myth: a pod that is shutting down stops serving the instant it is deleted.
- Myth: slices still stop at 1,000 addresses like the old Endpoints object.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running oc get endpointslice booking-api | NotFound, because slice names have a random suffix | Select with -l kubernetes.io/service-name=booking-api |
| Checking only the ready condition | Terminating but serving pods look broken | Read ready, serving and terminating together |
| Exiting the app on SIGTERM immediately | Short bursts of 502 on every deploy | Use a preStop sleep and graceful shutdown |
| Custom slice without the service-name label | The Service never sees the endpoints | Add kubernetes.io/service-name and a matching port name |
| Editing controller managed slices | Changes vanish within seconds | Change the Service, pods or probes instead |

---

## 10. Interview Questions on This Topic

EndpointSlices show up in senior OpenShift and Kubernetes rounds, often as a follow up to a question about Services or zero downtime deploys.

| Question | What a strong answer includes |
|---|---|
| Why were EndpointSlices introduced? | One big Endpoints object rewritten on every change, 1,000 address cap, no terminating state |
| How do you find the slices of a Service? | Label kubernetes.io/service-name, names are generated |
| Explain ready, serving and terminating | Ready for new traffic; serving follows readiness even while terminating; terminating means deletion started |
| Who reads slices on OpenShift? | OVN-Kubernetes, the router, CoreDNS |
| Requests fail for a few seconds on each deploy. Why? | App exits on SIGTERM before the network removes it; fix with preStop sleep and graceful shutdown |

#### A weak answer and a strong one

> EndpointSlices are a newer version of Endpoints that scale better.

> EndpointSlices split a Service's endpoints into chunks of 100 by default, linked by the kubernetes.io/service-name label, so a pod change rewrites one small slice instead of one huge Endpoints object. Each endpoint has ready, serving and terminating conditions plus zone and node. On OpenShift, OVN-Kubernetes and the router read them. I once traced 502s during deploys by watching the terminating condition, and a preStop sleep took errors to zero.

The strong answer explains the why, names the linking label and the conditions, says who consumes the API, and finishes with a real problem solved. That combination reads as someone who has run production traffic, not someone who read a changelog.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or kind or minikube on your laptop. It takes about 20 minutes.

- **Create and scale:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`, `oc expose deployment web --port=8080`, then `oc get endpointslices -l kubernetes.io/service-name=web`.
- **Read the conditions:** run the jsonpath command from section 4 against your `web` Service.
- **Watch a deletion:** in one terminal run the jsonpath command with `-w`; in another run `oc delete pod` on one web pod and note when `terminating` becomes true.
- **Compare views:** run `oc get endpoints web -o yaml` at the same moment and notice that it only shows not ready, with no terminating detail.

---

## 12. Key Takeaways

- EndpointSlices split a Service's endpoints into small objects, 100 endpoints each by default, so changes stay cheap at scale.
- Slices have generated names; find them with the kubernetes.io/service-name label.
- Each endpoint carries ready, serving and terminating conditions, plus its zone and node.
- On OpenShift, OVN-Kubernetes, the router and CoreDNS read EndpointSlices, so they show what the network really sees.
- Errors during deploys often come from apps exiting too fast; a preStop sleep and graceful shutdown fix them.
- Next up is **Network policies**, which control which pods are allowed to talk to these endpoints in the first place.
