# Scheduling constraints

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scheduling-constraints

Aadhya was a platform engineer at a health insurance company in Pune. The claims team ran on an OpenShift 4.16 cluster with 3 control plane nodes and 9 workers spread across three AWS availability zones in ap-south-1. On a Tuesday evening the team scaled `claims-api` from 6 to 12 replicas ahead of a festival season campaign that was expected to double claim uploads. Six new pods started. The other six sat in *Pending*.

For 45 minutes nobody could say why. The nodes had plenty of free CPU, about 60% idle across the workers. The developers blamed the cluster, the cluster team blamed the YAML, and around 18,000 customers saw slow claim uploads because the six running pods were each handling double load. The truth was quieter: three different people had added three different placement rules over six months, and each rule looked sensible on its own. Together they made it impossible to place more than six pods.

![Map of this topic. A black header node, Scheduling constraints, points to a dashed box with six parts in two rows. Top row: hard and soft rules, must versus prefer, in yellow. Filter, score, bind, how rules combine. OpenShift layers, project and cluster selectors. Bottom row: reading FailedScheduling, the node count line, in yellow. Aadhya's rollout, 12 replicas and 6 Pending. Interview questions, what they really ask, in grey.](../images/openshift-scheduling-constraints/1796032157322-554737266.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scheduling Constraints Are

> 💡 **In one line**
> 
> Scheduling constraints are all the rules that limit which nodes a pod may run on or should prefer, from resource requests and node selectors to affinity, taints, topology spread and OpenShift project node selectors, and the scheduler must satisfy every hard rule at the same time.

The earlier topics in this module each covered one tool: node selectors, node affinity, pod affinity and anti affinity, taints and tolerations, priority classes and topology spread. This topic is about what happens when you use several of them together, which is what every real production workload does.

The key idea is simple. Every hard constraint removes nodes from the list of candidates. The scheduler does not choose one rule over another. It intersects them. If the intersection is empty, the pod stays Pending, no matter how idle the cluster looks on a dashboard.

---

## 2. How the Scheduler Applies Constraints

The OpenShift scheduler is the upstream Kubernetes `kube-scheduler`, run and managed by the Kubernetes Scheduler Operator in the `openshift-kube-scheduler` namespace. For every pod without a node, it runs a scheduling cycle with three phases.

![Flow of one scheduling cycle from top to bottom. A black node, new pod with no node, where spec.nodeName is empty. It enters a dashed box of three filter steps: filter on resources fit, CPU and memory requests. Then filter on selector and affinity, the pod selector plus the project selector. Then filter on taints and spread, anti affinity and volumes, in yellow. If nodes are left, they go to score survivors, where preferred rules add points, and then bind to the best node, where the kubelet starts the pod, in black. If zero nodes are left, the pod goes to Pending with a FailedScheduling event, in grey.](../images/openshift-scheduling-constraints/1796032158750-384970057.png)

*Hard rules filter nodes out. Soft rules only change the score of the nodes that remain.*

- **Filter:** plugins such as NodeResourcesFit, NodeAffinity (which also handles nodeSelector), TaintToleration, InterPodAffinity, PodTopologySpread and VolumeBinding each remove nodes that break a hard rule.
- **Score:** the surviving nodes get points from plugins. Preferred affinity, PreferNoSchedule taints, ScheduleAnyway spread rules and resource balance all live here.
- **Bind:** the scheduler writes the chosen node into `spec.nodeName`, and the kubelet on that node starts the containers.

If the filter phase leaves zero nodes and the pod has a priority class higher than some running pods, the scheduler also tries **preemption**: it checks whether evicting lower priority pods would make room. If that does not help either, the pod waits and the scheduler retries when the cluster changes.

---

## 3. The Constraint Toolbox

Here is every common constraint in one place, with its hard and soft form. Keep this table handy when you read someone else's YAML.

| Constraint | Field in the pod spec | Hard form | Soft form |
|---|---|---|---|
| Resource requests | resources.requests | Always hard: node must have the free capacity | None |
| Node selector | nodeSelector | Always hard: every label must match | None |
| Node affinity | affinity.nodeAffinity | requiredDuringSchedulingIgnoredDuringExecution | preferredDuringSchedulingIgnoredDuringExecution |
| Pod affinity and anti affinity | affinity.podAffinity, podAntiAffinity | required... | preferred... with a weight from 1 to 100 |
| Taints and tolerations | tolerations (taints live on nodes) | NoSchedule, NoExecute | PreferNoSchedule |
| Topology spread | topologySpreadConstraints | whenUnsatisfiable: DoNotSchedule | whenUnsatisfiable: ScheduleAnyway |
| Project node selector | openshift.io/node-selector annotation | Always hard, merged into nodeSelector | None |
| Fixed node | nodeName | Skips the scheduler entirely | None |

> **Note**
> 
> The phrase IgnoredDuringExecution matters. Affinity rules are checked only when a pod is placed. If someone changes a node label later, running pods are not moved. The Kube Descheduler Operator can evict pods that now break their rules, but it is an add on you install separately.

---

## 4. Hard Rules Versus Soft Rules

Most scheduling trouble comes from using a hard rule where a soft one was enough. A hard rule says *never place the pod unless this is true*. A soft rule says *try for this, but run the pod anyway*.

Take Aadhya's case. The developer who added pod anti affinity wanted replicas on different nodes, so that one node failure would not take out many pods. That is a good goal. But they wrote it as `requiredDuringScheduling` with `topologyKey: kubernetes.io/hostname`. That means at most one claims pod per node, forever. Six eligible nodes, so six pods. Replica seven has nowhere to go.

| Goal | Usually the right form | Why |
|---|---|---|
| Survive a zone outage | Hard spread across zones, maxSkew 1 | Losing a zone must never take most replicas |
| Spread across nodes | Soft anti affinity or ScheduleAnyway spread | Replica count can grow past node count |
| Keep off control plane | Leave the default master taint alone | Already hard, nothing to add |
| Run only on licensed or PCI nodes | Hard selector plus taint on those nodes | Compliance is not a preference |
| Sit near a cache pod | Soft pod affinity | The app still works if it lands elsewhere |

> 💡 **A useful rule of thumb**
> 
> Make a constraint hard only when breaking it would cause an outage, a compliance failure or wrong behaviour. If breaking it only costs some performance or some resilience, make it soft and let the scheduler do its best.

---

## 5. Constraints That OpenShift Adds On Top

OpenShift has two extra layers that are invisible in the Deployment YAML, and they catch many engineers out.

#### Project node selector

A cluster admin can pin a whole project to certain nodes with the `openshift.io/node-selector` annotation on the namespace. The admission controller merges it into the `nodeSelector` of every pod created in that project. If the pod's own selector conflicts with it, the pod is rejected at creation.

```bash
oc adm new-project claims --node-selector='tier=app'
oc get namespace claims -o jsonpath='{.metadata.annotations.openshift\.io/node-selector}{"\n"}'
```

*Create a project whose pods may only land on nodes labelled `tier=app`, then read the annotation back.*

```plaintext
tier=app
```

#### Cluster default node selector

The cluster wide Scheduler resource can set a `defaultNodeSelector`. It applies to pods in every project that has no project node selector of its own. The same resource also picks the scheduler **profile**: `LowNodeUtilization` (the default, spreads pods out), `HighNodeUtilization` (packs pods onto fewer nodes) or `NoScoring` (skips scoring for speed).

```yaml
apiVersion: config.openshift.io/v1
kind: Scheduler
metadata:
  name: cluster
spec:
  mastersSchedulable: false
  defaultNodeSelector: node-role.kubernetes.io/worker=
  profile: LowNodeUtilization
```

*Apply with `oc apply -f` or edit live with `oc edit scheduler cluster`. The Scheduler Operator rolls out the change to the scheduler pods.*

To see what a pod really got, look at the pod, not the Deployment. The merged selector shows up only on the pod object.

```bash
oc get pod -n claims -l app=claims-api -o jsonpath='{.items[0].spec.nodeSelector}{"\n"}'
```

```plaintext
{"tier":"app"}
```

---

## 6. Reading a FailedScheduling Message

When a pod is Pending, the scheduler leaves an event that lists every node and why it was rejected. Learning to read this one line saves hours. These outputs are from Aadhya's cluster; your names and counts will differ.

```bash
oc get pods -n claims -l app=claims-api
oc describe pod claims-api-7d9f8c6b5-x2kqp -n claims | tail -4
```

```plaintext
NAME                         READY   STATUS    RESTARTS   AGE
claims-api-7d9f8c6b5-4hn8w   1/1     Running   0          6d
claims-api-7d9f8c6b5-x2kqp   0/1     Pending   0          45m
...
Events:
  Type     Reason            Age                From               Message
  ----     ------            ----               ----               -------
  Warning  FailedScheduling  2m (x10 over 45m)  default-scheduler  0/12 nodes are available: 3 node(s) didn't match Pod's node affinity/selector, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 node(s) didn't match pod anti-affinity rules. preemption: 0/12 nodes are available: 6 No preemption victims found for incoming pod, 6 Preemption is not helpful for scheduling.
```

Read the counts as a budget. Twelve nodes in total. Three control plane nodes were removed by their taint, which is normal. Three workers were removed by the node selector, because they carry `tier=batch` and the project wants `tier=app`. The last six were removed by anti affinity, because each already runs a claims pod. Nothing left, so the pod waits.

To see every Pending reason in a project at once, filter the events.

```bash
oc get events -n claims --field-selector reason=FailedScheduling --sort-by=.lastTimestamp
oc get nodes -L tier -L topology.kubernetes.io/zone
```

```plaintext
NAME                                         STATUS   ROLES                  AGE   VERSION    TIER    ZONE
ip-10-0-14-21.ap-south-1.compute.internal   Ready    control-plane,master   210d  v1.29.10+7aa4c0e   <none>  ap-south-1a
ip-10-0-21-88.ap-south-1.compute.internal    Ready    worker                 210d  v1.29.10+7aa4c0e   app     ap-south-1a
ip-10-0-22-47.ap-south-1.compute.internal    Ready    worker                 98d   v1.29.10+7aa4c0e   batch   ap-south-1a
...
```

![Debugging flow from top to bottom. A black node, pod is Pending, found with oc get pods. Then read the event with oc describe pod. Then, in yellow, group the node counts to see which filter removed which nodes. This splits into two checks: check the merged selector that the project annotation added, and check the hard rules marked required or DoNotSchedule. Both lead to a yellow step, relax a rule or add capacity, by using a soft rule, adding a label or adding a node. The final black node is all replicas Running.](../images/openshift-scheduling-constraints/1796032160125-643761191.png)

*The FailedScheduling line tells you which filters to look at. The fix is usually one rule, not the whole spec.*

---

## 7. Aadhya's Rollout, Fixed Properly

Aadhya listed every constraint on the pod, decided which ones truly had to be hard, and rewrote the spec. Zone spread stayed hard because the claims API must survive the loss of one zone. Node spread became soft so the replica count could grow past the node count.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 12
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      priorityClassName: business-critical
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: claims-api
        - maxSkew: 2
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: claims-api
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 100
              podAffinityTerm:
                topologyKey: kubernetes.io/hostname
                labelSelector:
                  matchLabels:
                    app: claims-api
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:2.14.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*One hard rule (zone spread), two soft rules (node spread and anti affinity), plus the project selector added by OpenShift. The priority class must already exist in the cluster.*

These are the steps Aadhya followed, and they work for any stuck rollout.

1. **Read the event:** `oc describe pod` on one Pending pod and note each node count.
2. **List every constraint:** Deployment spec, project annotation, cluster default selector and node taints.
3. **Mark each one hard or soft** and ask whether breaking it would really cause an outage.
4. **Change the smallest thing:** here, required anti affinity became preferred.
5. **Roll out and watch:** `oc rollout status deployment/claims-api -n claims` until all 12 are ready.
6. **Check the spread:** `oc get pods -n claims -l app=claims-api -o wide` shows two pods per node and four per zone.

```plaintext
Waiting for deployment "claims-api" rollout to finish: 9 of 12 updated replicas are available...
Waiting for deployment "claims-api" rollout to finish: 11 of 12 updated replicas are available...
deployment "claims-api" successfully rolled out
```

The whole fix took 12 minutes once the team stopped guessing. Upload latency fell back under 300 ms, and Aadhya added a check to the pull request template: any new `required` rule needs a one line reason.

---

## 8. Common Myths

**✅ Pros**

- Reality: Pending with idle CPU usually means the filters left zero nodes, not that the cluster is full.
- Reality: hard rules are intersected, so every extra rule shrinks the set of valid nodes.
- Reality: the project node selector is merged into every pod even though it is not in your YAML.
- Reality: changing node labels does not move running pods; only new placements see the change.

**❌ Cons**

- Myth: a Pending pod means the cluster needs more nodes.
- Myth: adding more placement rules always makes an app safer.
- Myth: if the Deployment has no nodeSelector, the pod can go anywhere.
- Myth: relabelling a node instantly reshuffles pods to match.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Required anti affinity by hostname on a scalable app | Replicas above the node count stay Pending | Use preferred anti affinity or ScheduleAnyway spread |
| Reading only the Deployment YAML | Project and cluster selectors are missed | Check the pod spec and the namespace annotation |
| Pod selector that clashes with the project selector | Pods are rejected at creation, ReplicaSet shows errors | Match the project label or ask the admin to change it |
| No resource requests | Scheduler packs pods blindly, nodes get overloaded | Set CPU and memory requests on every container |
| Using nodeName to force placement | Scheduler, taints and preemption are all bypassed | Use a selector or required node affinity |

---

## 10. Interview Questions on This Topic

Scheduling questions show up in OpenShift and Kubernetes admin interviews, often as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| A pod is Pending but nodes are idle. What do you check? | oc describe pod, read the FailedScheduling counts, map each count to a filter |
| What is the difference between required and preferred affinity? | Required filters nodes out, preferred only adds score with a weight |
| How does a project node selector work? | openshift.io/node-selector annotation, merged into pod nodeSelector, conflicts rejected |
| DoNotSchedule versus ScheduleAnyway? | Hard versus soft topology spread, when each fits |
| Do affinity rules move running pods? | No, IgnoredDuringExecution; the descheduler can evict pods that break them |

#### A weak answer and a strong one

> If a pod is Pending I would add more nodes or restart the scheduler.

> First I run oc describe pod and read the FailedScheduling line, which says how many nodes each filter removed. Then I check the merged nodeSelector on the pod, because OpenShift adds the project node selector. Last month six claims pods were Pending because required anti affinity allowed one pod per node; we made it preferred, kept a hard zone spread, and all 12 replicas scheduled.

The strong answer starts with evidence, mentions the OpenShift specific layer and ends with a concrete fix that kept the important guarantee.

---

## 11. Try This Today

Use OpenShift Local (free, runs a single node cluster on your laptop) or any kind or minikube cluster. It takes about 20 minutes once the cluster is up.

- **Create a project:** `oc new-project sched-lab`.
- **Break it on purpose:** create a Deployment with 3 replicas and required pod anti affinity on `kubernetes.io/hostname`. On one node, two pods will stay Pending.
- **Read the evidence:** run `oc describe pod` on a Pending pod and find the *didn't match pod anti-affinity rules* count.
- **Fix it:** switch to `preferredDuringSchedulingIgnoredDuringExecution` with weight 100 and watch all three pods start.

---

## 12. Key Takeaways

- Scheduling constraints are intersected: every hard rule removes nodes, and an empty result means Pending.
- The scheduler filters with hard rules, scores with soft rules and then binds the pod to the best node.
- OpenShift adds project and cluster default node selectors that never appear in your Deployment YAML.
- The FailedScheduling event lists node counts per reason; treat it as a budget that must add up.
- Keep hard rules for real outage or compliance risks, and make everything else soft.
- Next up is **Dedicated nodes**, which shows how to reserve a group of nodes for one team or workload using labels, taints and MachineSets together.
