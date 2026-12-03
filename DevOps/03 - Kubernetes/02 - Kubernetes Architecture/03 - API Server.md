# API Server

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-api-server

Yuvan was a DevOps engineer at a logistics startup in Gurugram that tracked about 40,000 parcels an hour. Their self managed Kubernetes cluster had three control plane VMs, 60 worker nodes and around 18,000 Pods. One Monday at 10:15 AM, deploys started failing with `the server is currently unable to handle the request`, and a simple `kubectl get pods` took 25 seconds.

Nothing had crashed. CPU on all three control plane VMs sat above 90%. After an hour of digging, Yuvan found the cause: a new internal tool called inventory-sync, running 40 replicas, each listing every Pod in the cluster every 2 seconds. That was 20 full lists a second, each around 70 MB of JSON. One well meaning script had turned the API server into the bottleneck for the whole company.

![Map of this topic. A black header node named API Server points to six parts arranged in two rows. Request journey: authn, authz, admission, highlighted in yellow. Watches, not polling: how controllers listen, highlighted in yellow. The REST API: paths behind kubectl. Priority and Fairness: stopping noisy clients. Admission policies: rules before etcd. Interview questions: what they really ask, shown in grey.](../images/kubernetes-api-server/1796028533459-106310201.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the API Server Is

> 💡 **In one line**
> 
> kube-apiserver is the HTTPS REST server at the centre of every Kubernetes cluster: every read and write from kubectl, controllers, kubelets and CI tools passes through it, gets checked, and is stored in etcd, which only the API server talks to.

You can think of the API server as the cluster's reception desk. Nobody walks straight into etcd. Every request shows an identity, gets checked against the rules, and only then is recorded. Everything else in Kubernetes, including the scheduler and every controller, is just a client of this one server.

The API server is **stateless**. All state lives in etcd, so you can run three or more copies behind a load balancer and any copy can answer any request. That is why it scales by adding replicas, unlike the scheduler and controller manager, which elect a leader.

---

## 2. The Journey of One Request

When Yuvan's CI pipeline runs `kubectl apply -f deploy.yaml`, the request passes through fixed stages. If any stage says no, the request stops there.

![Request journey in two rows. Top row from left to right: the request arrives over HTTPS on port 6443. Authentication, highlighted in yellow, asks who is calling. Authorization, highlighted in yellow, checks with RBAC whether it is allowed. Bottom row from left to right: mutating admission adds defaults and injected fields. Validation checks the schema, policies and webhooks. Finally, shown in black, the object is stored in etcd and watchers are notified.](../images/kubernetes-api-server/1796028534220-432787822.png)

*Each stage can reject the request. Only a request that passes all of them reaches etcd.*

- **Authentication:** client certificates, ServiceAccount tokens, OIDC tokens or a cloud specific method such as EKS access entries. Failure returns 401 Unauthorized.
- **Priority and Fairness:** decides whether the request may run now or must queue. More on this in section 7.
- **Authorization:** usually the Node and RBAC authorizers. Failure returns 403 Forbidden.
- **Mutating admission:** plugins and webhooks that change the object, such as adding a default StorageClass or injecting a sidecar.
- **Validation:** schema checks, then validating admission plugins, ValidatingAdmissionPolicy rules and webhooks.
- **Persist:** the object is written to etcd and every client watching that resource gets an event.

---

## 3. The REST API Underneath kubectl

kubectl is only an HTTP client. Turn up its verbosity and you see the real calls. The outputs in this lesson are from a kubeadm v1.34 cluster; the log format of `-v=6` varies between kubectl versions.

```bash
kubectl get pods -n default -v=6 2>&1 | grep Response
```

*Level 6 logs each HTTP request and status.*

```plaintext
I1130 10:42:11.318204   48213 round_trippers.go:632] "Response" verb="GET" url="https://k8s-api.internal:6443/api/v1/namespaces/default/pods?limit=500" status="200 OK" milliseconds=14
```

| Path | What lives there | Example |
|---|---|---|
| /api/v1 | The core group: Pods, Services, ConfigMaps, Secrets, Nodes | /api/v1/namespaces/default/pods |
| /apis/GROUP/VERSION | Named groups such as apps, batch, networking.k8s.io | /apis/apps/v1/namespaces/default/deployments |
| /apis/flowcontrol.apiserver.k8s.io/v1 | API Priority and Fairness objects | /apis/flowcontrol.apiserver.k8s.io/v1/flowschemas |
| /livez and /readyz | Health checks used by load balancers and probes | /readyz?verbose |
| /metrics | Prometheus metrics for the API server itself | apiserver_request_total |
| /openapi/v3 | Schemas that kubectl explain and validation use | /openapi/v3/apis/apps/v1 |

You can call the API yourself through `kubectl proxy`, which handles authentication and listens on port 8001 by default.

```bash
kubectl proxy --port=8001 &
curl -s localhost:8001/api/v1/namespaces/default/pods | head -7
kubectl api-resources | grep -E '^(NAME|pods|deployments|flowschemas) '
```

```plaintext
{
  "kind": "PodList",
  "apiVersion": "v1",
  "metadata": {
    "resourceVersion": "4815162"
  },
  "items": [
NAME                                SHORTNAMES   APIVERSION                        NAMESPACED   KIND
pods                                po           v1                                true         Pod
deployments                         deploy       apps/v1                           true         Deployment
flowschemas                                      flowcontrol.apiserver.k8s.io/v1   false        FlowSchema
```

---

## 4. Who Are You and What May You Do

Two commands answer most permission questions without reading a single RBAC file.

```bash
kubectl auth whoami
kubectl auth can-i list pods --all-namespaces --as=system:serviceaccount:tools:inventory-sync
kubectl auth can-i delete pods -n payments --as=system:serviceaccount:tools:inventory-sync
```

*`--as` impersonates another identity, which needs impersonate permission, normally only for admins.*

```plaintext
ATTRIBUTE   VALUE
Username    kubernetes-admin
Groups      [kubeadm:cluster-admins system:authenticated]
yes
no
```

On kubeadm, the API server is a static pod, so its flags sit in a file on each control plane node.

```bash
sudo grep -E -- '--(authorization-mode|enable-admission-plugins|etcd-servers|secure-port|service-cluster-ip-range)=' /etc/kubernetes/manifests/kube-apiserver.yaml
```

```plaintext
    - --authorization-mode=Node,RBAC
    - --enable-admission-plugins=NodeRestriction
    - --etcd-servers=https://127.0.0.1:2379
    - --secure-port=6443
    - --service-cluster-ip-range=10.96.0.0/12
```

`Node` authorization limits each kubelet to objects for its own node, and the NodeRestriction admission plugin stops a kubelet from editing other nodes. Many other admission plugins are on by default even though they are not listed here.

---

## 5. Admission Policies: Rules Before etcd

Admission is where a platform team enforces house rules. Since v1.30, **ValidatingAdmissionPolicy** is generally available, letting you write rules in CEL directly in the API server with no webhook to run. Yuvan used one to require a `team` label on every Deployment, so the next noisy tool could be traced to its owners in seconds.

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: require-team-label
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
      - apiGroups: ["apps"]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["deployments"]
  validations:
    - expression: "has(object.metadata.labels) && 'team' in object.metadata.labels"
      message: "Every Deployment needs a team label."
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: require-team-label-binding
spec:
  policyName: require-team-label
  validationActions: ["Deny"]
```

*The policy holds the rule; the binding switches it on. Start with validationActions Warn or Audit, then move to Deny.*

```plaintext
Error from server (Forbidden): error when creating "cart.yaml": deployments.apps "cart" is forbidden: ValidatingAdmissionPolicy 'require-team-label' with binding 'require-team-label-binding' denied request: Every Deployment needs a team label.
```

> **Note**
> 
> A validating webhook with failurePolicy Fail that goes down blocks every matching request in the cluster. In-process policies like this one avoid that risk, which is a big reason teams are moving simple rules off webhooks.

---

## 6. Watches, Not Polling

The scheduler and controllers never poll. They **list** once, then open a **watch** that streams only changes, each tagged with a `resourceVersion`. Client libraries wrap this in an *informer* with a local cache. Here is a watch by hand:

```bash
curl -sN 'localhost:8001/api/v1/namespaces/default/pods?watch=1&resourceVersion=4815162' \
  | jq -c '{type, name: .object.metadata.name, phase: .object.status.phase}'
```

```plaintext
{"type":"ADDED","name":"web-6d4f8b9c7-k2xqp","phase":"Pending"}
{"type":"MODIFIED","name":"web-6d4f8b9c7-k2xqp","phase":"Pending"}
{"type":"MODIFIED","name":"web-6d4f8b9c7-k2xqp","phase":"Running"}
```

Yuvan rewrote inventory-sync to do the same, using the official Python client. One list at startup, then only changes.

```python
from kubernetes import client, config, watch

config.load_incluster_config()
v1 = client.CoreV1Api()

while True:
    w = watch.Watch()
    for event in w.stream(v1.list_pod_for_all_namespaces, timeout_seconds=300):
        pod = event["object"]
        print(event["type"], pod.metadata.namespace, pod.metadata.name, pod.status.phase)
```

*The stream ends after 300 seconds and the loop opens a new one. Production code would also keep the last resourceVersion to resume cleanly.*

---

## 7. API Priority and Fairness: Yuvan's Fix

Rewriting the tool fixed this client. **API Priority and Fairness** (APF) protects the cluster from the next one. Every request is matched to a **FlowSchema**, which sends it to a **priority level** with a share of the API server's concurrency. Within a level, requests are queued fairly per user, so one noisy client cannot starve the rest.

![API Priority and Fairness in two rows. Top row from left to right: a LIST pods request from inventory-sync. A FlowSchema match by user and verb, highlighted in yellow. The priority level batch-low with few seats, highlighted in yellow. Bottom part: a fair queue with one flow per user, which branches two ways. If a seat is free, the request is served and gets a concurrency seat. If the queue is full, the request is rejected, shown in black, and the client gets HTTP 429 and retries later.](../images/kubernetes-api-server/1796028535091-43014227.png)

*A noisy client fills its own small queue and gets 429s, while everyone else keeps their seats.*

```bash
kubectl get --raw /metrics | grep '^apiserver_flowcontrol_rejected_requests_total'
```

*During the incident this counter was climbing for the shared workload-low level, which also held the CI deployer.*

```plaintext
apiserver_flowcontrol_rejected_requests_total{flow_schema="service-accounts",priority_level="workload-low",reason="queue-full"} 1843
```

```yaml
apiVersion: flowcontrol.apiserver.k8s.io/v1
kind: PriorityLevelConfiguration
metadata:
  name: batch-low
spec:
  type: Limited
  limited:
    nominalConcurrencyShares: 5
    lendablePercent: 0
    limitResponse:
      type: Queue
      queuing:
        queues: 16
        handSize: 4
        queueLengthLimit: 50
---
apiVersion: flowcontrol.apiserver.k8s.io/v1
kind: FlowSchema
metadata:
  name: inventory-sync
spec:
  priorityLevelConfiguration:
    name: batch-low
  matchingPrecedence: 500
  distinguisherMethod:
    type: ByUser
  rules:
    - subjects:
        - kind: ServiceAccount
          serviceAccount:
            name: inventory-sync
            namespace: tools
      resourceRules:
        - verbs: ["get", "list", "watch"]
          apiGroups: [""]
          resources: ["pods"]
          clusterScope: true
          namespaces: ["*"]
```

*A lower matchingPrecedence wins, so 500 beats the built in service-accounts schema at 9000.*

1. **Find the caller:** the API server audit log showed 96% of LIST calls came from `system:serviceaccount:tools:inventory-sync`.
2. **Stop the bleeding:** `kubectl scale deployment inventory-sync -n tools --replicas=0`.
3. **Fix the client:** switch from polling to a watch, with 2 replicas instead of 40.
4. **Fence it off:** apply the FlowSchema and priority level so any future storm stays in its own lane.
5. **Alert on it:** page when `apiserver_flowcontrol_rejected_requests_total` grows for any priority level other than batch-low.

> 💡 **What changed**
> 
> Control plane CPU dropped from above 90% to about 18%, and kubectl get pods came back in under a second. Three weeks later a bad release of inventory-sync brought the polling loop back. It hit 429s inside batch-low, and deploys never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: the API server is stateless; etcd holds the data and the API server can run many replicas.
- Reality: controllers and the scheduler watch the API server; none of them read etcd directly.
- Reality: a 429 from the API server is usually APF protecting the cluster, and clients should back off and retry.
- Reality: simple rules now fit in ValidatingAdmissionPolicy without running any webhook server.

**❌ Cons**

- Myth: the API server stores the cluster data itself.
- Myth: controllers poll etcd to find changes.
- Myth: a 429 means the API server is broken.
- Myth: every admission rule needs a custom webhook.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Polling with LIST in a loop | Huge responses burn API server CPU and memory | Use watches or informers |
| Listing all namespaces when one is enough | Every call returns thousands of objects | Scope to a namespace and use label selectors |
| Webhook with failurePolicy Fail and one replica | Webhook down means no deploys anywhere | Run several replicas, or use an in-process policy |
| Giving tools cluster-admin | A bug can delete anything | Least privilege RBAC, checked with kubectl auth can-i |
| Ignoring 429 responses | Clients retry instantly and make the storm worse | Honour Retry-After and back off |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you run kubectl apply? | Authentication, authorization, mutating admission, validation, etcd write, watchers notified |
| 401 versus 403? | 401 is failed authentication; 403 is authenticated but not authorized or rejected by admission |
| How do controllers learn about changes? | List then watch with resourceVersion, informers with local caches |
| How do you protect the API server from a noisy client? | API Priority and Fairness with FlowSchemas and priority levels, plus fixing the client |
| Webhook versus ValidatingAdmissionPolicy? | Webhook is an external service with latency and failure risk; VAP is CEL inside the API server |

#### A weak answer and a strong one

> The API server is the main component that kubectl talks to. It exposes the Kubernetes API.

> The API server is a stateless REST front end and the only client of etcd. Each request is authenticated, passed through priority and fairness, authorized with RBAC, mutated, validated by policies and webhooks, then stored, and watchers get an event. I once traced a slow cluster to a tool polling LIST every 2 seconds, switched it to a watch and fenced it off with a FlowSchema, which brought control plane CPU from above 90% to about 18%.

The strong answer gives the full pipeline in order and backs it with a measured fix.

---

## 11. Try This Today

All of this works for free on a kind cluster on your laptop.

```bash
kind create cluster --name api-lab
kubectl get pods -A -v=6 2>&1 | grep Response | head -2
kubectl get --raw='/readyz?verbose' | tail -3
kubectl get flowschemas
kubectl get prioritylevelconfigurations
```

*See the real HTTP calls, the health checks and the built in APF configuration.*

- **Admission:** apply the require-team-label policy from section 5, then run `kubectl create deployment cart --image=nginx` and read the error.
- **Watch:** start `kubectl proxy`, run the curl watch from section 6 in one terminal, and create a Pod in another.
- **Permissions:** create a ServiceAccount and test it with `kubectl auth can-i` and `--as`.
- **Clean up:** `kind delete cluster --name api-lab`.

---

## 12. Key Takeaways

- kube-apiserver is the single, stateless front door to the cluster and the only component that talks to etcd.
- Every request goes through authentication, priority and fairness, authorization, admission and validation before etcd.
- Everything in Kubernetes is a REST resource under /api or /apis, and kubectl -v=6 shows the real calls.
- Controllers list once and then watch; polling with LIST is the fastest way to overload a cluster.
- API Priority and Fairness and ValidatingAdmissionPolicy let you protect the API server and enforce rules without extra services.
- Next up is **etcd**, which explains the key value store behind the API server, Raft quorum and how to back it up and restore it.
