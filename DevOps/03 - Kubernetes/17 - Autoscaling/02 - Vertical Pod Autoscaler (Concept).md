# Vertical Pod Autoscaler (Concept)

*Kubernetes › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-vertical-pod-autoscaler-concept

Charvi was an SRE at a B2B invoicing company in Chennai. Their 38 microservices ran on a GKE cluster in the Mumbai region, and almost every service had the same resources block: 1 CPU and 2Gi of memory, copied from a template someone wrote three years earlier. The cluster had grown to 22 nodes and the cloud bill was about ₹7.2 lakh a month. When Charvi checked real usage, the average pod used 9% of the CPU it had reserved.

The same template hurt in the other direction too. On the last working day of the month, the `report-worker` service that builds GST invoice PDFs needed about 3.1Gi of memory. It had a 2Gi limit, so it was OOMKilled again and again. About 1,200 customers got their invoices three hours late, and the support team spent the evening apologising.

So one cluster was paying for CPU it never used while starving one service of memory. Charvi needed a way to find the right requests for every container from real data, and that is what the Vertical Pod Autoscaler is for.

![Map of this topic. A black header node, Vertical Pod Autoscaler (Concept), points to a dashed box with six parts. What VPA does, right sized requests. Update modes, Off, Initial and Recreate. Three components, recommend, evict and rewrite. VPA and HPA, when they clash. How it recommends, from usage history with margins. And interview questions, what they really ask.](../images/kubernetes-vertical-pod-autoscaler-concept/1796029401737-228581209.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Vertical Pod Autoscaler Is

> 💡 **In one line**
> 
> The Vertical Pod Autoscaler watches how much CPU and memory each container really uses over time, recommends right sized requests, and can optionally apply them to pods so every container gets about what it needs, no more and no less.

Where the Horizontal Pod Autoscaler changes *how many* pods run, VPA changes *how big* each pod is. It works on the `resources.requests` of containers, and by default it scales limits in proportion too.

VPA is not built into core Kubernetes. It lives in the `kubernetes/autoscaler` GitHub repository, maintained by SIG Autoscaling, and you install it as a set of controllers plus a custom resource called `VerticalPodAutoscaler` in the `autoscaling.k8s.io/v1` API. GKE can enable it for you with one flag; on EKS, AKS and self managed clusters you install it yourself.

| Requests set | What happens | Cost to you |
|---|---|---|
| Far too high | Scheduler reserves capacity nobody uses | Extra nodes, a bigger cloud bill |
| Far too low on CPU | Container is throttled under load | Slow responses, timeouts |
| Far too low on memory | Container is OOMKilled at its limit | Restarts, failed jobs, angry users |
| Right sized | Pods pack well and have headroom | What VPA aims for |

---

## 2. The Three Components of VPA

VPA is three separate Deployments that usually run in `kube-system`. Each has one job.

![VPA architecture from top to bottom. Metrics Server provides live CPU and memory usage. The Recommender, shown in yellow, builds usage history. It writes to the VPA object status with a target, lower bound and upper bound. Two components read that status: the Updater, which evicts pods far from the target, and the Admission Controller, which rewrites requests on new pods. Both lead to the final black node: a new pod that starts with right sized requests.](../images/kubernetes-vertical-pod-autoscaler-concept/1796029402440-929887466.png)

*The Recommender thinks, the Updater evicts, and the Admission Controller writes the new numbers into each new pod.*

- **Recommender:** reads usage from the metrics API (and optionally Prometheus for longer history), builds a histogram per container and writes recommendations into the VPA object's status.
- **Updater:** compares running pods with the recommendation. If a pod is far outside the recommended range, it evicts the pod so it can come back with new values. It respects PodDisruptionBudgets.
- **Admission Controller:** a mutating webhook. Every time a pod covered by a VPA is created, it rewrites the container requests to the recommended values before the pod is scheduled.

Notice that the Updater never edits a running pod in the classic modes. It only evicts. The real change happens when the replacement pod passes through the Admission Controller.

---

## 3. How the Recommender Decides

The Recommender does not look at one busy minute. It keeps a decaying histogram of usage per container, by default covering about 8 days, with recent samples counting more than old ones. From that history it produces four numbers:

| Field | Meaning | Rough basis |
|---|---|---|
| Target | What the requests should be | About the 90th percentile of usage, plus a safety margin |
| Lower Bound | Below this the pod is clearly too small | A lower percentile of usage |
| Upper Bound | Above this the pod is clearly too big | A higher percentile, wide when history is short |
| Uncapped Target | Target before your min and max rules | Same as target if no policy capped it |

Two details matter in practice. First, it adds a safety margin (15% by default) on top of observed usage. Second, when a container is OOMKilled, the Recommender treats that as a strong signal and bumps the memory recommendation above the level where it died. That is exactly the signal Charvi's `report-worker` kept sending.

> **Note**
> 
> Bounds are wide for the first day or two because there is little history. Do not apply a recommendation from a VPA that is only a few hours old, especially for services with weekly or month end peaks.

---

## 4. Update Modes: How Much Control VPA Gets

The `updatePolicy.updateMode` field decides whether VPA only advises or actually acts.

| Mode | What VPA does | Good for |
|---|---|---|
| Off | Only writes recommendations; never touches pods | Every new VPA, and teams that apply changes through Git |
| Initial | Sets requests only when a pod is created; never evicts | Workloads that restart often anyway |
| Recreate | Sets requests at creation and evicts pods that drift too far | Stateless services with 2 or more replicas |
| InPlaceOrRecreate | Tries to resize the running pod in place, evicts if that fails | Newer VPA releases on clusters with in place pod resize |
| Auto | The default if you set nothing; currently behaves like Recreate | Avoid; write the mode you mean |

In place resize lets the kubelet change a running container's CPU and memory without a restart. It graduated to stable in recent Kubernetes releases, and VPA added the `InPlaceOrRecreate` mode to use it. Check your cluster and VPA versions before relying on it.

---

## 5. Writing a VPA and Reading Its Advice

Charvi started every service in `Off` mode. This is the safest possible VPA: pure advice, zero risk.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: invoice-api
  namespace: billing
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: invoice-api
  updatePolicy:
    updateMode: "Off"
```

*Quote "Off" in YAML. Unquoted, some YAML parsers read off as the boolean false.*

```bash
kubectl -n billing get vpa
kubectl -n billing describe vpa invoice-api
```

After a week on Charvi's GKE cluster the output looked like this (trimmed); your numbers will differ. Memory is often shown in plain bytes.

```plaintext
NAME          MODE   CPU    MEM         PROVIDED   AGE
invoice-api   Off    163m   380258472   True       8d

Status:
  Conditions:
    Status:  True
    Type:    RecommendationProvided
  Recommendation:
    Container Recommendations:
      Container Name:  invoice-api
      Lower Bound:
        Cpu:     118m
        Memory:  301989888
      Target:
        Cpu:     163m
        Memory:  380258472
      Uncapped Target:
        Cpu:     163m
        Memory:  380258472
      Upper Bound:
        Cpu:     412m
        Memory:  629145600
```

The target memory of 380258472 bytes is about 363Mi. The service was requesting 1 CPU and 2Gi. VPA was saying it needed about one sixth of the CPU and less than a fifth of the memory.

---

## 6. Guardrails: Letting VPA Act Safely

For `report-worker`, Charvi wanted VPA to act on its own, but inside firm limits.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: report-worker
  namespace: billing
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: report-worker
  updatePolicy:
    updateMode: "Recreate"
    minReplicas: 2
  resourcePolicy:
    containerPolicies:
      - containerName: report-worker
        minAllowed:
          cpu: 100m
          memory: 256Mi
        maxAllowed:
          cpu: "2"
          memory: 4Gi
        controlledResources: ["cpu", "memory"]
        controlledValues: RequestsAndLimits
      - containerName: log-shipper
        mode: "Off"
```

*VPA may resize report-worker between the floor and ceiling, and leaves the log-shipper sidecar alone.*

- **minAllowed and maxAllowed:** keep recommendations inside sane limits, so a bad week of data cannot ask for 30Gi.
- **controlledValues:** `RequestsAndLimits` scales limits in proportion to requests. `RequestsOnly` leaves limits untouched.
- **mode: "Off" per container:** excludes a sidecar you size yourself.
- **minReplicas: 2:** the Updater will not evict pods of a workload with fewer live replicas than this, so a single pod service is not taken down.

Pair this with a PodDisruptionBudget. The Updater uses the eviction API, so a PDB with `maxUnavailable: 1` makes sure only one pod is replaced at a time.

---

## 7. VPA and HPA: Friends or Rivals?

|  | Horizontal Pod Autoscaler | Vertical Pod Autoscaler |
|---|---|---|
| Changes | Number of replicas | CPU and memory requests per container |
| Built into Kubernetes | Yes, in kube-controller-manager | No, an add on from kubernetes/autoscaler |
| Reacts in | Seconds to minutes | Hours to days of history |
| Restarts pods | No, adds or removes them | Yes in Recreate mode, unless resized in place |
| Best for | Spiky traffic on stateless services | Finding the right size, steady or batch workloads |

> 💡 **The rule that avoids the fight**
> 
> Never let HPA and VPA both act on CPU or memory for the same workload. If VPA raises the CPU request, utilization drops, so HPA removes pods, which raises utilization again. Use VPA in Off mode for sizing advice alongside a CPU based HPA, or let VPA own CPU and memory while HPA scales on a custom metric such as requests per second.

---

## 8. Charvi's Cluster, Right Sized Properly

1. **Enable VPA** on the GKE cluster with `gcloud container clusters update invoicing-prod --enable-vertical-pod-autoscaling --location asia-south1`.
2. **Create an Off mode VPA** for all 38 Deployments from one templated manifest in the GitOps repo.
3. **Wait two full weeks** so the history includes a month end peak.
4. **Export targets** with `kubectl get vpa -A` and round them up to clean values, like 200m and 512Mi.
5. **Apply new requests through pull requests**, five services per day, watching latency and restarts after each batch.
6. **Switch report-worker to Recreate** with a 4Gi ceiling and a PodDisruptionBudget, because its memory need really changes through the month.

Six weeks later the cluster ran on 13 nodes instead of 22, and the bill dropped by about ₹2.9 lakh a month. At month end, VPA had already raised `report-worker` to 3.4Gi based on its OOM history. Invoices went out on time for all 1,200 customers, with zero OOMKilled events.

![How Recreate mode fixes an undersized pod. First row: a recommendation is ready with a target of 3.4Gi memory. The Updater compares and finds the pod still requests 2Gi, shown in yellow. It evicts the pod, only if the PodDisruptionBudget allows. Second row: the ReplicaSet creates a replacement pod. The admission webhook sets its requests to 3.4Gi, shown in yellow. Final black node: the pod runs right sized, with no more OOMKilled.](../images/kubernetes-vertical-pod-autoscaler-concept/1796029403603-147575371.png)

*Recreate mode in action. The fix arrives through a fresh pod, not by editing the old one.*

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Off mode only writes advice, so it is safe to run on every workload from day one.
- Reality: in Recreate mode VPA evicts pods to apply changes, so plan for restarts.
- Reality: VPA recommendations rely on history, so new services need days of data first.
- Reality: VPA sizes pods; if pods no longer fit on nodes, you still need node autoscaling.

**❌ Cons**

- Myth: turning on VPA can only break things.
- Myth: VPA silently resizes running pods with no impact.
- Myth: VPA knows the right size from the first hour.
- Myth: VPA replaces the need for more nodes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Recreate mode on a single replica Deployment | Every resize is a brief outage, or nothing happens | Run 2 or more replicas with a PDB, or use Off |
| HPA on CPU plus VPA on CPU | The two controllers fight and pods churn | Split the signals or keep VPA in Off mode |
| No maxAllowed | A memory leak makes VPA ask for huge pods that cannot schedule | Always set a ceiling per container |
| Applying advice after one day | Misses weekly or month end peaks | Wait until history covers a full cycle |
| Writing updateMode: Off without quotes | Some tools parse it as a boolean | Always quote the mode |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does VPA change? | Container CPU and memory requests, with limits scaled in proportion by default |
| Name the VPA components. | Recommender, Updater, Admission Controller, and what each does |
| What are the update modes? | Off, Initial, Recreate, InPlaceOrRecreate, and Auto as the legacy default |
| Can you use VPA with HPA? | Not on the same CPU or memory metric; split signals or use VPA in Off mode |
| How does VPA handle OOMKills? | The Recommender raises memory above the level where the container died |
| Why might VPA not evict a pod? | Too few replicas, a PDB blocking, or the pod is within the recommended range |

#### A weak answer and a strong one

> VPA increases the CPU and memory of pods automatically when they need more.

> VPA is an add on with three parts. The Recommender builds a usage histogram over about 8 days and writes a target with bounds, the Updater evicts pods that drift outside them, and the Admission Controller writes the new requests into replacement pods. I start every service in Off mode, apply targets through Git, and only use Recreate with min and max limits and a PDB. On our invoicing cluster that took us from 22 nodes to 13 and stopped month end OOMKills.

The strong answer shows the mechanism, a safe rollout habit and a measured result.

---

## 11. Try This Today

You can see VPA advice on a free local cluster in about 30 minutes.

- **Start a cluster:** `minikube start` and `minikube addons enable metrics-server`.
- **Install VPA:** `git clone https://github.com/kubernetes/autoscaler.git`, then `cd autoscaler/vertical-pod-autoscaler` and run `./hack/vpa-up.sh`.
- **Run something:** `kubectl create deployment web --image=nginx:1.27 --replicas=2` and give it a generous request with `kubectl set resources deployment web --requests=cpu=500m,memory=512Mi`.
- **Add an Off mode VPA:** apply the `invoice-api` example above with the name and target changed to `web`.
- **Read the advice:** after 10 to 15 minutes run `kubectl describe vpa web` and compare the target with the 500m and 512Mi you set.

---

## 12. Key Takeaways

- VPA right sizes container requests from real usage; HPA changes the number of pods.
- Its three parts are the Recommender, the Updater and the Admission Controller.
- Start every workload in Off mode and apply recommendations through Git.
- Recreate mode evicts pods to apply changes, so use replicas, a PDB and min and max limits.
- Never let HPA and VPA act on the same CPU or memory signal.
- Next up is **Cluster Autoscaler (Concept)**, which adds and removes whole nodes when pods cannot fit or nodes sit empty.
