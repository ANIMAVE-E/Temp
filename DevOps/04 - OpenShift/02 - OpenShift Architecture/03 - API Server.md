# API Server

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-server

Charvi was a platform engineer at a logistics software company in Pune. The team ran one OpenShift 4.18 cluster on AWS with three control plane nodes, 24 workers and about 1,800 pods. On a Monday at 11 AM, the release train started as usual. Within ten minutes, every `oc get pods` took 15 seconds, Tekton pipelines timed out, and Argo CD showed *the server has received too many requests and has asked us to try again later*.

Fourteen releases got stuck. The worker nodes were fine, CPU on the apps was normal, and no pod had crashed. Yet the whole cluster felt frozen. After 70 painful minutes, Charvi found the cause: a new cost reporting tool from the finance team ran 30 replicas, and each replica listed every pod in every namespace every two seconds. That is about 900 heavy LIST calls a minute, all hitting one component. That component was the **API server**, and this lesson is about how it works and how Charvi made sure one noisy client could never freeze the cluster again.

![Map of this topic. A black header node reads API Server and points to a dashed box with six parts. The front door, every request goes here. Audit logs, who did what and when. Three API servers, kube, openshift and oauth. Priority and fairness, stop one noisy client. Life of a request, authentication, authorization and admission. Interview questions, what they really ask.](../images/openshift-api-server/1796032807715-132113899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the API Server Actually Is

> 💡 **In one line**
> 
> The API server is the front door of an OpenShift cluster: a REST service on port 6443 that checks who you are, checks what you are allowed to do, validates your request and then reads or writes the cluster state in etcd.

Nothing in OpenShift talks to etcd directly except the API server. When you run `oc apply`, when the scheduler places a pod, when a kubelet reports node status, when the console shows your deployments, every one of those is an HTTPS call to the API server. Controllers do not call each other either. They all watch the API server for changes and react.

That makes the API server the single most important process in the cluster. If it is slow, everything is slow. If it is down, running pods keep running, but nothing new can be created, scaled, scheduled or healed.

> Every component in OpenShift is just a client of the API server. Learn that one idea and most of the architecture falls into place.

---

## 2. Three API Servers, One Address

Plain Kubernetes has one API server. OpenShift runs three, but you only ever see one URL, such as `https://api.prod.example.in:6443`. The main kube-apiserver serves the core Kubernetes APIs and forwards OpenShift specific API groups to the other two using a feature called **API aggregation**.

![Architecture of the OpenShift API servers. At the top, oc and controllers use one URL on port 6443. They reach the kube-apiserver, highlighted in yellow, which serves pods, services and secrets. The kube-apiserver forwards some API groups to the openshift-apiserver, which serves routes, builds and projects, and to the oauth-apiserver, which serves users, groups and tokens. All three store their objects in etcd, shown in black at the bottom.](../images/openshift-api-server/1796032809145-626844858.png)

*Clients see one address. Behind it, the kube-apiserver hands some API groups to two aggregated servers.*

| API server | Namespace | Runs as | Serves |
|---|---|---|---|
| kube-apiserver | openshift-kube-apiserver | Static pod on each control plane node | Core APIs: pods, services, deployments, secrets, CRDs |
| openshift-apiserver | openshift-apiserver | Deployment, one pod per control plane node | route.openshift.io, build, image, apps, project, template |
| oauth-apiserver | openshift-oauth-apiserver | Deployment, one pod per control plane node | oauth.openshift.io and user.openshift.io |

Each one is managed by its own cluster operator. You never edit these pods by hand. The kube-apiserver operator, for example, rolls out a new *revision* of the static pods one node at a time whenever its configuration changes.

---

## 3. The Life of One Request

Say Charvi runs `oc create deployment web --image=nginx`. Here is the path that request takes.

![Request flow in two rows. First row: a client such as oc, a kubelet or a controller sends the request to the API load balancer at the api cluster domain on port 6443, which passes it to authentication, highlighted in yellow, where a token or certificate is checked. Second row: authorization, also yellow, where RBAC decides whether this user may do it. Then admission, where mutating plugins, the SCC check and validating plugins run. Finally the object is saved in etcd and the client gets 201 Created, shown in black.](../images/openshift-api-server/1796032808411-289589139.png)

*Every write passes authentication, authorization and admission before it reaches etcd.*

- **Authentication:** who are you? The API server checks a bearer token from OpenShift OAuth, a client certificate, or a service account token. Failure returns `401 Unauthorized`.
- **Authorization:** are you allowed? RBAC checks roles and bindings for this verb, resource and namespace. Failure returns `403 Forbidden`.
- **Admission:** should this object be changed or rejected? Mutating admission fills defaults, the SCC admission plugin assigns a security context constraint, and validating admission and webhooks can reject the object.
- **Validation and storage:** the object is checked against its schema, then written to etcd. Watchers such as the deployment controller see it straight away.

You can watch this conversation yourself. The `-v` flag on `oc` prints the HTTP calls it makes.

```bash
oc get pods -n payments -v=6
```

*Verbosity 6 shows each URL, the response code and how long the API server took.*

```plaintext
I1130 11:04:12.418213   48211 loader.go:402] Config loaded from file:  /home/charvi/.kube/config
I1130 11:04:12.506877   48211 round_trippers.go:560] GET https://api.prod.example.in:6443/api/v1/namespaces/payments/pods?limit=500 200 OK in 84 milliseconds
NAME                       READY   STATUS    RESTARTS   AGE
payments-7c9d5f8b6-k2xqp   1/1     Running   0          3d4h
```

*Sample output from a workstation; the exact log prefix changes between oc versions. During Charvi's incident the same call took over 14,000 milliseconds.*

---

## 4. Checking API Server Health

These are the first commands to run when the cluster feels slow. They need cluster admin rights. The outputs below are from an OpenShift 4.18 cluster on AWS; your names and ages will differ.

#### Where am I connected, and are the operators happy?

```bash
oc whoami --show-server
oc get clusteroperators kube-apiserver openshift-apiserver authentication
```

```plaintext
https://api.prod.example.in:6443
NAME                  VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-apiserver        4.18.21   True        False         False      41d
openshift-apiserver   4.18.21   True        False         False      12d
authentication        4.18.21   True        False         False      12d
```

#### Are the API server pods running on every control plane node?

```bash
oc get pods -n openshift-kube-apiserver -l app=openshift-kube-apiserver -o wide
```

```plaintext
NAME                                                   READY   STATUS    RESTARTS   AGE   IP           NODE
kube-apiserver-ip-10-0-14-21.ap-south-1.compute.internal   5/5     Running   0          41d   10.0.14.21   ip-10-0-14-21.ap-south-1.compute.internal
kube-apiserver-ip-10-0-45-87.ap-south-1.compute.internal   5/5     Running   0          41d   10.0.45.87   ip-10-0-45-87.ap-south-1.compute.internal
kube-apiserver-ip-10-0-77-36.ap-south-1.compute.internal   5/5     Running   0          41d   10.0.77.36   ip-10-0-77-36.ap-south-1.compute.internal
```

Five containers per pod is normal: the API server itself plus helpers that sync certificates and check endpoints.

#### What does the API server say about itself?

```bash
oc get --raw '/readyz?verbose' | tail -3
oc get apiservices | grep openshift.io | head -4
```

*`/readyz` runs the server's own readiness checks. `apiservices` shows whether the aggregated OpenShift APIs are reachable.*

```plaintext
[+]poststarthook/apiservice-openapiv3-controller ok
[+]shutdown ok
readyz check passed
v1.apps.openshift.io          openshift-apiserver/api         True        412d
v1.authorization.openshift.io openshift-apiserver/api         True        412d
v1.build.openshift.io         openshift-apiserver/api         True        412d
v1.image.openshift.io         openshift-apiserver/api         True        412d
```

> **Note**
> 
> If `oc get pods` works but `oc get routes` fails with *the server is currently unable to handle the request*, the kube-apiserver is fine and the problem is the aggregated openshift-apiserver. Check `oc get apiservices` for an entry showing False.

---

## 5. Audit Logs and the APIServer Config

Every request the API server handles can be recorded in an audit log on the control plane nodes, under `/var/log/kube-apiserver/`. This is how Charvi found the cost reporting tool. The audit policy is set in one cluster wide object called `apiserver/cluster`.

```yaml
apiVersion: config.openshift.io/v1
kind: APIServer
metadata:
  name: cluster
spec:
  audit:
    profile: Default
  encryption:
    type: aesgcm
  tlsSecurityProfile:
    type: Intermediate
    intermediate: {}
```

*Apply with `oc apply -f` or change fields with `oc edit apiserver cluster`. Each change rolls out a new API server revision node by node.*

- **audit.profile:** `Default` logs metadata for every read and write request. `WriteRequestBodies` also stores the body of writes, `AllRequestBodies` stores bodies of reads too, and `None` turns auditing off, which Red Hat does not recommend.
- **encryption.type:** `aesgcm` or `aescbc` encrypts secrets, config maps, routes and OAuth tokens at rest in etcd.
- **tlsSecurityProfile:** controls TLS versions and ciphers the API server accepts.

To find the noisiest caller, read the audit log from one control plane node and count users. Charvi saved this as a small script.

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: top-callers.sh <control-plane-node>}"

oc adm node-logs "$node" --path=kube-apiserver/audit.log \
  | jq -r 'select(.verb == "list") | .user.username' \
  | sort | uniq -c | sort -rn | head -5
```

*`oc adm node-logs` reads files under /var/log on the node without SSH. `jq` keeps only LIST calls and prints the user name.*

```plaintext
  48210 system:serviceaccount:finops:cost-reporter
   1934 system:serviceaccount:openshift-gitops:openshift-gitops-argocd-application-controller
    811 system:serviceaccount:openshift-monitoring:prometheus-k8s
    402 system:node:ip-10-0-91-12.ap-south-1.compute.internal
    377 charvi
```

*Sample output during the incident. One service account made 25 times more LIST calls than the next caller.*

---

## 6. API Priority and Fairness

Why did one tool freeze everything? The API server can only work on a limited number of requests at once. Large LIST calls across all namespaces are expensive, because the server must read thousands of objects and serialise them. When 30 replicas send those nonstop, they take the seats that Argo CD, Tekton and kubelets also need.

Kubernetes and OpenShift solve this with **API Priority and Fairness** (APF). Requests are sorted by *FlowSchemas* into *priority levels*, and each level gets its own share of concurrency and its own queues. When a level is full, extra requests wait in a queue, and if the queue overflows they get `429 Too Many Requests`. Built in levels such as `system`, `leader-election`, `workload-high` and `workload-low` already protect core components.

```bash
oc get prioritylevelconfigurations
oc get flowschemas | head -6
```

```plaintext
NAME              TYPE      NOMINALCONCURRENCYSHARES   QUEUES   HANDSIZE   QUEUELENGTHLIMIT   AGE
catch-all         Limited   5                          <none>   <none>     <none>             412d
exempt            Exempt    <none>                     <none>   <none>     <none>             412d
global-default    Limited   20                         128      6          50                 412d
leader-election   Limited   10                         16       4          50                 412d
node-high         Limited   40                         64       6          50                 412d
system            Limited   30                         64       6          50                 412d
workload-high     Limited   40                         128      6          50                 412d
workload-low      Limited   100                        128      6          50                 412d
```

*Sample output; the list on your cluster may include extra OpenShift specific levels.*

Charvi added a dedicated, small priority level for the cost reporter, so it could never take more than its share.

```yaml
apiVersion: flowcontrol.apiserver.k8s.io/v1
kind: PriorityLevelConfiguration
metadata:
  name: batch-readers
spec:
  type: Limited
  limited:
    nominalConcurrencyShares: 5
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
  name: cost-reporter
spec:
  priorityLevelConfiguration:
    name: batch-readers
  matchingPrecedence: 1000
  distinguisherMethod:
    type: ByUser
  rules:
    - subjects:
        - kind: ServiceAccount
          serviceAccount:
            name: cost-reporter
            namespace: finops
      resourceRules:
        - verbs: ["get", "list", "watch"]
          apiGroups: ["*"]
          resources: ["*"]
          namespaces: ["*"]
          clusterScope: true
```

*A lower `matchingPrecedence` number is checked first. Any request from this service account now lands in the small batch-readers level.*

> 💡 **Why not just block the tool?**
> 
> Blocking hides the problem and breaks a team. A priority level keeps the tool working, only slower, while everyone else gets their fair share. The real fix is still in the tool: replace a LIST every two seconds with one watch that receives changes as they happen.

---

## 7. Charvi's Incident, Fixed Properly

Here is how Charvi handled it, and how the same incident plays out today in under ten minutes.

1. **Confirm the API server is the bottleneck:** `oc get pods -v=6` shows 14 second responses while workers look healthy.
2. **Check the operators and pods:** `oc get co kube-apiserver` is Available and not Degraded, so the server is overloaded, not broken.
3. **Find the caller:** run the audit log script; `finops:cost-reporter` stands out with 48,210 LIST calls.
4. **Stop the bleeding:** `oc scale deployment/cost-reporter -n finops --replicas=1` and response times fall below 200 milliseconds.
5. **Fence it in:** apply the FlowSchema and priority level above, so a future spike only slows that tool.
6. **Fix the client:** the finance team switches to a client library informer, which does one LIST and then a watch, cutting API calls by more than 99%.

```bash
oc get flowschema cost-reporter
```

```plaintext
NAME            PRIORITYLEVEL   MATCHINGPRECEDENCE   DISTINGUISHERMETHOD   AGE   MISSINGPL
cost-reporter   batch-readers   1000                 ByUser                20s   False
```

*`MISSINGPL False` means the priority level it points to exists.*

A week later the tool shipped a bad release that again looped on LIST calls. This time only the cost report was delayed. Releases, pipelines and kubelets carried on as normal, and nobody outside the finance team noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods keep serving traffic when the API server is down; only changes and healing stop.
- Reality: OpenShift runs three API servers behind one URL, using API aggregation.
- Reality: an overloaded API server can look healthy in cluster operators while every call is slow.
- Reality: API Priority and Fairness is on by default and can be tuned per client.

**❌ Cons**

- Myth: if the API server goes down, every app in the cluster goes down.
- Myth: OpenShift has exactly one API server, like any Kubernetes cluster.
- Myth: if cluster operators are green, the API server must be fine.
- Myth: you cannot stop one client from overloading the API server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Polling with LIST in a loop | Heavy load on the API server and etcd | Use watches or informers from a client library |
| Listing all namespaces without need | Thousands of objects serialised per call | Scope calls to one namespace and use label selectors |
| Editing kube-apiserver pods by hand | The operator overwrites changes or the rollout breaks | Change apiserver/cluster and let the operator roll it out |
| Setting the audit profile to None | No record of who deleted or changed what | Keep Default, or WriteRequestBodies for stricter teams |
| Giving tools cluster admin | A bug can delete objects across the cluster | Use a service account with only the verbs it needs |

---

## 10. Interview Questions on This Topic

API server questions come up in almost every OpenShift and Kubernetes interview, often as the first architecture question.

| Question | What a strong answer includes |
|---|---|
| What does the API server do? | Front door on 6443, authn, authz, admission, validation, only component talking to etcd |
| How is OpenShift different here? | kube-apiserver plus openshift-apiserver and oauth-apiserver through aggregation |
| 401 versus 403? | 401 means not authenticated; 403 means authenticated but RBAC denies it |
| What happens if the API server is down? | Running pods continue; no scheduling, scaling, deploys or self healing |
| How do you find who deleted something? | Audit logs under /var/log/kube-apiserver read with oc adm node-logs |
| What is a 429 from the API server? | API Priority and Fairness queue full; find the client, tune FlowSchemas |

#### A weak answer and a strong one

> The API server is the main component of the cluster. It handles all the requests that come in.

> The API server is the only component that talks to etcd. Every call goes through authentication, RBAC authorization and admission, including the SCC check in OpenShift, before it is stored. OpenShift adds the openshift-apiserver and oauth-apiserver behind the same URL. Once a finance tool flooded ours with LIST calls; I found it in the audit log and fenced it with a FlowSchema.

The strong answer explains the request path, shows what is special about OpenShift and ends with a real incident, which gives the interviewer an easy follow up to ask.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local with `crc setup` and `crc start` using a free Red Hat developer account, then log in as kubeadmin. The free Developer Sandbox also works for the non admin steps.
- **Watch the HTTP calls:** run `oc get pods -v=6` and `oc get routes -v=6` and compare the URLs: one is under `/api/v1`, the other under `/apis/route.openshift.io/v1`.
- **Explore the APIs:** run `oc api-resources --api-group=route.openshift.io` and `oc get apiservices | grep openshift`.
- **Test RBAC:** run `oc auth can-i delete pods -n default --as=system:serviceaccount:default:default` and read the answer.
- **Read the audit log:** as kubeadmin, list files with `oc adm node-logs --role=master --path=kube-apiserver/` and count callers with the script above.

---

## 12. Key Takeaways

- The API server is the front door of the cluster and the only component that reads and writes etcd.
- Every request passes authentication, authorization and admission before anything is stored.
- OpenShift serves its own APIs through the openshift-apiserver and oauth-apiserver behind one URL on port 6443.
- Audit logs under /var/log/kube-apiserver show exactly who called what.
- API Priority and Fairness, with FlowSchemas and priority levels, stops one noisy client from freezing everyone.
- Next up is **etcd**, which explains the key value store behind the API server, how it keeps quorum, and why its disk speed matters so much.
