# ResourceQuota

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resourcequota

Samar ran the platform team at an edtech company in Bengaluru. Five teams shared one Amazon EKS cluster that normally sat at 12 `m6i.2xlarge` nodes, with the Cluster Autoscaler allowed to grow it to 30. Each team had its own namespace, so Samar felt the cluster was well organised.

Then a Friday evening change to the data team's nightly feature Job set `parallelism: 100` instead of `10`. Each Pod asked for 2 CPU and 8 GiB of memory. The autoscaler did exactly what it was told and added 18 nodes. The Job kept retrying failed Pods all weekend. On Monday at 9 AM the live classes team shipped a release, and their new Pods sat in Pending for 25 minutes because the cluster had hit its 30 node ceiling. The AWS bill for that week came in about ₹1.1 lakh higher than normal. Namespaces had given every team a name. Nobody had given any team a budget.

![Map of this topic. A black header node reads ResourceQuota and points to six parts. A budget per namespace, what a quota is. Hands on, apply, describe and break it. What it can limit, CPU, memory and objects. Quotas at work, Samar's runaway job. How it is enforced, admission and used versus hard. Interview questions, what they really ask.](../images/kubernetes-resourcequota/1796029004736-313144612.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ResourceQuota Is

> 💡 **In one line**
> 
> A ResourceQuota is a namespaced object that sets hard ceilings on the total CPU, memory, storage and number of objects that everything in one namespace may request, and the API server rejects any new object that would cross a ceiling.

Think of it as a monthly budget for a team. The quota does not care about one Pod. It adds up the requests of every Pod in the namespace and compares the total with the limit you set. Each namespace can have several ResourceQuota objects, and every one of them must be satisfied.

Two details matter from day one. First, a quota counts what Pods *request* in their specs, not what they actually use at runtime. Second, it is checked only when something is created or updated. Lowering a quota never kills Pods that are already running.

---

## 2. What a Quota Can Limit

| Key in spec.hard | What it caps | Typical use |
|---|---|---|
| requests.cpu, requests.memory | Sum of requests of all non terminal Pods | Main team budget, matches what the scheduler reserves |
| limits.cpu, limits.memory | Sum of limits of all non terminal Pods | Stops huge limits that overcommit nodes |
| pods | Number of non terminal Pods | Stops runaway Jobs and loops |
| requests.storage, persistentvolumeclaims | Total PVC size and number of PVCs | Controls disk spend |
| <class>.storageclass.storage.k8s.io/requests.storage | PVC size for one StorageClass | Cap expensive fast disks only |
| services.loadbalancers, services.nodeports | Number of those Service types | Each cloud load balancer costs money |
| count/<resource>.<group> | Number of any object, like count/deployments.apps | Keep etcd and controllers healthy |
| requests.nvidia.com/gpu | Extended resources such as GPUs | Share a few costly GPU nodes fairly |

A plain `cpu` or `memory` key means the same as the `requests.` version. Most teams write the `requests.` form because it is clearer.

---

## 3. Writing Your First Quota

This is the compute quota Samar now gives the data team.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: data-staging
spec:
  hard:
    requests.cpu: "24"
    requests.memory: 96Gi
    limits.cpu: "48"
    limits.memory: 128Gi
    pods: "80"
```

*A compute budget for data-staging: 24 CPU and 96 GiB of requests, double that as limits, and at most 80 Pods.*

- **Quoted numbers:** `"24"` and `"80"` are quantities. Kubernetes accepts them with or without quotes, and quoting them keeps every value in the file a string, which is a common team habit.
- **requests.cpu: "24":** the sum of all CPU requests in the namespace cannot pass 24 cores. 24 is the same as `24000m`.
- **limits higher than requests:** Pods may burst above their requests, but the total possible burst is still capped.

A second quota caps objects and storage. Splitting them makes `kubectl describe` easier to read.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: object-quota
  namespace: data-staging
spec:
  hard:
    persistentvolumeclaims: "10"
    requests.storage: 500Gi
    gp3.storageclass.storage.k8s.io/requests.storage: 300Gi
    services.loadbalancers: "1"
    services.nodeports: "0"
    count/deployments.apps: "30"
    count/jobs.batch: "20"
```

*Object and storage limits. The gp3 line caps only claims that use the gp3 StorageClass.*

> **Note**
> 
> Once a namespace has a quota on requests.cpu or requests.memory, every new Pod there must set that request, or it is rejected. That is why a ResourceQuota almost always comes with a LimitRange that fills in defaults.

---

## 4. How the API Server Enforces It

Quotas are enforced by the ResourceQuota admission plugin inside the API server, which is on by default. It runs after authentication and authorization, before the object is saved to etcd.

![Admission flow from top to bottom. A create Pod request asks for 2 CPU and 8Gi. The API server runs authentication, then admission. The ResourceQuota admission step, highlighted in yellow, compares used plus new against hard. It splits into two outcomes: fits, the Pod is saved and used goes up; or over the limit, a 403 Forbidden error saying exceeded quota, shown in black.](../images/kubernetes-resourcequota/1796029005796-30618323.png)

*The check happens before the object exists. A rejected Pod never reaches the scheduler.*

- **Used:** kept in `status.used` of the quota and updated on every create and delete.
- **Hard:** the ceiling you wrote in `spec.hard`, copied into `status.hard`.
- **Rejected requests:** return HTTP 403 with a message that names the quota, the request, the used amount and the limit.

---

## 5. Seeing It on a Real Cluster

The outputs below are from an EKS 1.33 cluster with kubectl 1.33; your numbers will differ.

#### Apply and check usage

```bash
kubectl apply -f compute-quota.yaml
kubectl get resourcequota -n data-staging
kubectl describe resourcequota compute-quota -n data-staging
```

```plaintext
resourcequota/compute-quota created
NAME            AGE   REQUEST                                                  LIMIT
compute-quota   9d    pods: 15/80, requests.cpu: 24/24, requests.memory: 92Gi/96Gi   limits.cpu: 46/48, limits.memory: 124Gi/128Gi
Name:            compute-quota
Namespace:       data-staging
Resource         Used   Hard
--------         ----   ----
limits.cpu       46     48
limits.memory    124Gi  128Gi
pods             15     80
requests.cpu     24     24
requests.memory  92Gi   96Gi
```

#### A Pod with no requests

```bash
kubectl run test --image=nginx:1.27 -n data-staging
```

```plaintext
Error from server (Forbidden): pods "test" is forbidden: failed quota: compute-quota: must specify limits.cpu for: test; limits.memory for: test; requests.cpu for: test; requests.memory for: test
```

#### A controller that hits the ceiling

For a Deployment or a Job, `kubectl apply` succeeds, because the Deployment or Job object itself fits. The error shows up later, when the controller tries to create Pods. This is where people get confused.

```bash
kubectl get job feature-build -n data-staging
kubectl get events -n data-staging --field-selector reason=FailedCreate | tail -1
```

```plaintext
NAME            STATUS    COMPLETIONS   DURATION   AGE
feature-build   Running   0/100         4m         4m
3s          Warning   FailedCreate   job/feature-build   Error creating: pods "feature-build-7xk2m" is forbidden: exceeded quota: compute-quota, requested: requests.cpu=2, used: requests.cpu=24, limited: requests.cpu=24
```

![Flow in two rows. Top row: the Job controller wants 100 Pods, Pods 1 to 11 fit and use 22 CPU, and Pod 12 hits exceeded quota, highlighted in yellow. Bottom row: a FailedCreate event appears on the Job, highlighted in yellow, the controller retries with backoff when a Pod finishes, and other teams stay safe because no extra nodes are added, shown in black.](../images/kubernetes-resourcequota/1796029007186-340106726.png)

*The quota turns a runaway Job into a slow Job instead of a cluster wide outage.*

---

## 6. Scopes: Quotas for Some Pods Only

A quota can apply to a subset of Pods using `scopes` or a `scopeSelector`.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: besteffort-pods
  namespace: data-staging
spec:
  hard:
    pods: "5"
  scopes:
    - BestEffort
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: high-priority
  namespace: data-staging
spec:
  hard:
    requests.cpu: "4"
    pods: "10"
  scopeSelector:
    matchExpressions:
      - scopeName: PriorityClass
        operator: In
        values: ["high"]
```

*The first quota allows at most 5 BestEffort Pods, those with no requests or limits. The second gives Pods in the high PriorityClass their own small budget.*

| Scope | Matches | Example use |
|---|---|---|
| BestEffort | Pods with no requests and no limits | Allow only a handful of throwaway debug Pods |
| NotBestEffort | Pods with at least one request or limit | Budget for real workloads |
| Terminating | Pods with activeDeadlineSeconds set | Cap short batch Pods separately |
| NotTerminating | Pods without activeDeadlineSeconds | Cap long running services |
| PriorityClass (scopeSelector) | Pods with a given priority class | Stop everyone marking Pods as high priority |

---

## 7. Samar's Cluster, Fixed Properly

Samar spent one afternoon on quotas and one on alerts.

1. **Measure first:** `kubectl top pods -n data-staging` and two weeks of Prometheus data showed the data team really needed about 18 CPU at peak.
2. **Agree budgets:** each team got requests and limits for CPU and memory, a Pod count and a load balancer count, written in Git next to its namespace manifest.
3. **Add LimitRange defaults:** so Pods without requests still get sensible values instead of being rejected.
4. **Size the autoscaler to the quotas:** the sum of all teams' requests quotas plus headroom now matches the node group maximum.
5. **Alert before the wall:** a Prometheus rule on the `kube_resourcequota` metric from kube-state-metrics fires when used passes 90% of hard.

A month later the same typo happened again. This time 11 Pods started, the rest got FailedCreate events, the quota alert pinged the data team's Slack channel within five minutes, and the Job finished in 70 minutes instead of 40. The cluster stayed at 12 nodes, and the live classes release went out on time.

> 💡 **What changed**
> 
> The mistake was identical. The blast radius was not. A quota does not stop a team from making errors; it makes sure the error costs that team some speed instead of costing every team their cluster and the company its money.

---

## 8. Common Myths

**✅ Pros**

- Reality: a quota sums requests in the spec, not live usage from metrics.
- Reality: running Pods stay untouched when a quota is lowered; only new objects are checked.
- Reality: Deployments apply fine and the quota error appears as FailedCreate events on the ReplicaSet or Job.
- Reality: quotas can cap object counts, load balancers, storage and GPUs, not only CPU and memory.

**❌ Cons**

- Myth: a ResourceQuota throttles Pods that use too much CPU.
- Myth: lowering a quota evicts Pods until the namespace fits.
- Myth: kubectl apply will always show you the quota error.
- Myth: quotas are only about CPU and memory.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a CPU quota with no LimitRange | Every Pod without requests is rejected | Add LimitRange defaults in the same change |
| Watching only kubectl apply output | Deployment shows 3/5 ready and nobody knows why | Check FailedCreate events on the ReplicaSet or Job |
| Setting quotas by guesswork | Teams hit walls on normal days | Size from real usage and peak data |
| Quota totals far above node capacity | Pods pass the quota but stay Pending | Match quotas to autoscaler limits |
| No alert on quota usage | Teams discover the limit during a release | Alert at 80 to 90% of hard |
| Forgetting services.loadbalancers | Each test Service creates a paid cloud load balancer | Cap load balancers per namespace |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ResourceQuota? | Namespaced object, hard limits on summed requests, limits and object counts |
| When is a quota enforced? | At admission time in the API server, on create and update, never on running Pods |
| Why is my Deployment stuck at 3 of 5? | FailedCreate events with exceeded quota on the ReplicaSet |
| ResourceQuota vs LimitRange? | Quota caps the namespace total; LimitRange sets per Pod or container defaults and bounds |
| How do you size quotas? | Real usage data, peak load, autoscaler limits, alerts before the ceiling |

#### A weak answer and a strong one

> ResourceQuota limits the CPU and memory a Pod can use.

> A ResourceQuota is a namespace budget. The API server's admission plugin adds up the requests, limits and object counts of everything in the namespace and rejects new objects that would cross spec.hard. It counts requests, not real usage, and it never touches running Pods. I pair it with a LimitRange so Pods get defaults. On our EKS cluster a quota turned a runaway Job with 100 Pods into a slow Job instead of 18 extra nodes.

The strong answer separates namespace totals from per Pod limits and shows a real case.

---

## 11. Try This Today

Use a free kind or minikube cluster. It takes about 20 minutes.

- **Create a namespace:** `kubectl create namespace quota-lab`.
- **Add a quota:** `kubectl create quota lab --hard=requests.cpu=1,requests.memory=1Gi,limits.cpu=2,limits.memory=2Gi,pods=4 -n quota-lab`.
- **Break it once:** `kubectl run t --image=nginx:1.27 -n quota-lab` and read the must specify error.
- **Break it again:** create a Deployment with `kubectl create deployment web --image=nginx:1.27 --replicas=6 -n quota-lab`, then `kubectl set resources deployment web -n quota-lab --requests=cpu=200m,memory=128Mi --limits=cpu=400m,memory=256Mi`.
- **Investigate:** run `kubectl describe quota lab -n quota-lab` and `kubectl get events -n quota-lab`, and explain why only 4 Pods run.

---

## 12. Key Takeaways

- A ResourceQuota is a budget for a whole namespace, checked by the API server at admission time.
- It sums requests, limits and object counts from Pod specs, not live usage.
- Running Pods are never evicted by a quota; only new or updated objects are checked.
- Controllers hit quotas quietly, so look for FailedCreate events on ReplicaSets and Jobs.
- Scopes and scopeSelector let you budget BestEffort, batch or high priority Pods separately.
- Next up is **LimitRange**, which sets default and maximum requests and limits for each Pod and container in a namespace.
