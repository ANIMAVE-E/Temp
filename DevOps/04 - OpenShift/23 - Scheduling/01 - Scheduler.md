# Scheduler

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-scheduler-2

Esha was a platform engineer at a general insurance company in Pune. The company ran Red Hat OpenShift Container Platform on VMware in its own data centre: three control plane nodes and six worker nodes, each worker with 16 vCPU and 64 GB of RAM. On the last night of every month, a Deployment called `renewal-worker` scaled to 40 replicas to calculate premiums for about 3 lakh policy renewals. The job had to finish before 6 AM, when agents started calling customers.

In November, only 18 of the 40 pods started. The other 22 sat in `Pending` for 55 minutes. The team lead looked at the screen and said the cluster was full, and by morning a request was drafted for three more worker VMs, about ₹4.8 lakh a year in hardware and subscriptions. Esha was not convinced. The monitoring dashboard showed the workers at barely a third of their CPU. Something was deciding the cluster was full while the CPUs sat mostly idle. That something was the scheduler, and it was doing exactly what it had been told.

![Map of this topic. A black header node reads Scheduler and points to six parts. What it is, picks a node per pod. Where it runs, static pods and one leader. Filter, score, bind, the scheduling cycle. Requests, not usage, what it really sees. Profiles and settings, spread or pack. Interview questions, what they really ask.](../images/openshift-scheduler-2/1796032267515-188351249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Scheduler Actually Is

> 💡 **In one line**
> 
> The scheduler is the control plane component that watches for new pods with no node assigned, picks the best node for each one based on its requests and rules, and records that choice so the kubelet on that node can start the pod.

OpenShift uses the standard upstream **kube-scheduler**. What OpenShift adds is management: an operator installs it, configures it, upgrades it and repairs it, so you never edit its flags by hand.

The scheduler never starts containers itself. It only answers one question per pod: *which node?* Once it decides, it writes the node name into the pod's `spec.nodeName` through a binding. The kubelet on that node sees a pod assigned to it and starts the containers through CRI-O. If the scheduler cannot find a node, the pod stays `Pending`

---

## 2. Where the Scheduler Runs in OpenShift

The scheduler runs as a static pod on every control plane node, in the `openshift-kube-scheduler` namespace. The **Kubernetes Scheduler Operator**, which lives in `openshift-kube-scheduler-operator`, writes those static pod manifests and rolls out a new revision whenever the configuration changes. On a cluster with three control plane nodes the output looks like this; your names and ages will differ.

```bash
oc get pods -n openshift-kube-scheduler
oc get clusteroperator kube-scheduler
```

*You need cluster admin rights to see this namespace.*

```plaintext
NAME                                READY   STATUS      RESTARTS   AGE
installer-9-master-0                0/1     Completed   0          12d
openshift-kube-scheduler-master-0   3/3     Running     0          12d
openshift-kube-scheduler-master-1   3/3     Running     0          12d
openshift-kube-scheduler-master-2   3/3     Running     0          12d
revision-pruner-9-master-0          0/1     Completed   0          12d

NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-scheduler   4.16.21   True        False         False      12d
```

The `installer` and `revision-pruner` pods are short lived helpers the operator uses to roll out and clean up revisions. The three scheduler pods each show `3/3` because a cert syncer and a recovery controller run beside the main `kube-scheduler` container.

Three copies run, but only one makes decisions at a time. They use **leader election** through a Lease object. If the leader's node goes down, another copy takes the lease within seconds.

```bash
oc get lease kube-scheduler -n openshift-kube-scheduler -o jsonpath='{.spec.holderIdentity}{"\n"}'
```

```plaintext
master-1_6f2c9a14-3b7e-4d0a-9c55-0e8b1d2f7a61
```

---

## 3. The Scheduling Cycle: Filter, Score, Bind

Every pod goes through the same cycle. The scheduler is built from plugins, and each plugin takes part in one or more stages.

![Scheduling cycle in two rows. Top row from left to right: pod created with nodeName empty. Scheduling queue, where it waits its turn. Filter, which drops nodes that cannot fit, highlighted in yellow. From Filter, arrows go down to the bottom row. On the left, a grey node reads no node fits, pod stays Pending and is retried later. Next to it, Score ranks the nodes left, also yellow, and leads to Bind, which writes nodeName, shown in black.](../images/openshift-scheduler-2/1796032268146-57950996.png)

*Filter removes nodes. Score ranks what is left. Bind makes the choice official.*

- **Queue:** new pods wait in a priority ordered queue. Pods that failed before wait in a back off area and are retried when something changes in the cluster, such as a node being added or a pod being deleted.
- **Filter:** plugins remove every node that cannot run the pod: not enough CPU or memory, a taint the pod does not tolerate, a node selector that does not match, a volume in another zone.
- **Score:** the remaining nodes get points from scoring plugins, and the highest total wins. Ties are broken at random.
- **Bind:** the scheduler writes the chosen node into the pod. From here the kubelet takes over.
- **Preemption:** if no node passes the filter and the pod has a higher PriorityClass than some running pods, the scheduler may evict lower priority pods to make room.

| Plugin | Stage | What it checks |
|---|---|---|
| NodeResourcesFit | Filter and score | Pod requests against the node's allocatable CPU and memory |
| NodeAffinity | Filter and score | nodeSelector and node affinity rules |
| TaintToleration | Filter and score | Taints on the node against tolerations on the pod |
| InterPodAffinity | Filter and score | Pod affinity and anti-affinity rules |
| PodTopologySpread | Filter and score | Even spread across nodes or zones |
| VolumeBinding | Filter | Whether the pod's volumes can attach on that node |
| ImageLocality | Score | Small bonus if the image is already on the node |

---

## 4. Requests Are What the Scheduler Sees

This is the single most important idea in this topic. The scheduler does **not** look at live CPU or memory usage. It adds up the *requests* of every pod already placed on a node and compares that sum, plus the new pod's request, with the node's *allocatable* capacity. A node can be 30% busy and still be full in the scheduler's eyes.

Here is the Deployment that caused Esha's trouble, already fixed. The old version had `cpu: "2"` under requests, copied from a template for a much heavier service.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: renewal-worker
  namespace: renewals
spec:
  replicas: 40
  selector:
    matchLabels:
      app: renewal-worker
  template:
    metadata:
      labels:
        app: renewal-worker
    spec:
      containers:
        - name: worker
          image: image-registry.openshift-image-registry.svc:5000/renewals/renewal-worker:2.3.1
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              cpu: "1"
              memory: 1Gi
```

*Requests decide placement. Limits only cap what the container may use once it runs.*

Two commands show the gap between what is reserved and what is used. The first reads requests from the node, the second reads live usage from the metrics pipeline. The outputs below are from one of Esha's workers on the bad night.

```bash
oc describe node worker-2 | grep -A 6 'Allocated resources'
oc adm top nodes
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                15100m (97%)   22 (141%)
  memory             21Gi (34%)     38Gi (61%)

NAME       CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
master-0   1480m        19%    11240Mi         36%
master-1   1655m        21%    12108Mi         39%
master-2   1390m        18%    10984Mi         35%
worker-0   4980m        32%    23410Mi         37%
worker-1   5630m        36%    25002Mi         39%
worker-2   5210m        33%    24180Mi         38%
```

> **Note**
> 
> CPU requests at 97% while real CPU use is 33% means pods are asking for far more than they need. The scheduler trusts the request, so the cluster looks full long before it is.

---

## 5. Reading a FailedScheduling Message

When a pod cannot be placed, the scheduler records a `FailedScheduling` event. Learning to read it saves hours.

```bash
oc get events -n renewals --field-selector reason=FailedScheduling
oc describe pod renewal-worker-6c8d9f7b54-x2kqp | tail -4
```

*The first lists every FailedScheduling event in the project. The second shows the event for one pod, which is the output below.*

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  2m    default-scheduler  0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 Insufficient cpu. preemption: 0/9 nodes are available: 3 Preemption is not helpful for scheduling, 6 No preemption victims found for incoming pod.
```

Read it piece by piece. **0/9 nodes are available**: every node was filtered out. **3 node(s) had untolerated taint**: the control plane nodes carry a NoSchedule taint, which is normal. **6 Insufficient cpu**: all six workers failed the NodeResourcesFit check on CPU requests. The preemption part says evicting other pods would not help, because nothing running there has a lower priority.

| Message fragment | Usual meaning | First thing to check |
|---|---|---|
| Insufficient cpu or memory | Requests do not fit any node | Pod requests and node allocatable |
| untolerated taint | Node is reserved or unhealthy | oc describe node, look at Taints |
| didn't match Pod's node affinity/selector | No node has the labels the pod wants | Node labels and the pod's nodeSelector |
| had volume node affinity conflict | Volume lives in another zone | PV zone against node zones |
| node(s) were unschedulable | Nodes are cordoned | oc get nodes, look for SchedulingDisabled |

---

## 6. Scheduler Profiles and Cluster Settings

OpenShift exposes scheduler settings through one cluster scoped object named `cluster` of kind `Scheduler`. You change behaviour there and the operator rolls out new scheduler pods.

```yaml
apiVersion: config.openshift.io/v1
kind: Scheduler
metadata:
  name: cluster
spec:
  mastersSchedulable: false
  profile: HighNodeUtilization
```

*Leave profile out and OpenShift uses LowNodeUtilization.*

| Profile | What it does | Good fit |
|---|---|---|
| LowNodeUtilization (default) | Spreads pods so each node stays lightly used | Most clusters, fewer noisy neighbours |
| HighNodeUtilization | Packs pods onto as few nodes as possible | Clusters with an autoscaler that removes empty nodes to save cost |
| NoScoring | Skips scoring plugins and takes the first nodes that pass | Very large clusters where scheduling speed matters most |

```bash
oc patch scheduler cluster --type=merge -p '{"spec":{"profile":"HighNodeUtilization"}}'
oc get clusteroperator kube-scheduler -w
```

```plaintext
scheduler.config.openshift.io/cluster patched
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-scheduler   4.16.21   True        True          False      5s      NodeInstallerProgressing: 1 node is at revision 9; 2 nodes are at revision 10
```

Two other fields matter. `mastersSchedulable` set to `true` lets normal workloads run on control plane nodes, which is common on three node compact clusters and a bad idea on larger ones. `defaultNodeSelector` applies a node selector to pods in every project that does not set its own, which you will meet in the next topic.

---

## 7. Esha's Month End, Replayed Properly

Esha did not order new VMs. The whole fix took about 30 minutes, most of it spent checking numbers.

![Esha's diagnosis in two rows. Top row from left to right: 22 pods Pending in renewal-worker. Read the events, which say Insufficient cpu. Compare numbers, requests at 97% and usage at 33%, highlighted in yellow. An arrow leads to the bottom row: right size requests from 2 CPU down to 500m, also yellow. Then all 40 pods bound in under a minute, shown in black.](../images/openshift-scheduler-2/1796032268836-978604527.png)

*The scheduler was right about the requests. The requests were wrong about the work.*

1. **Read the event:** `oc describe pod` on one Pending pod showed *6 Insufficient cpu*.
2. **Check reservations:** `oc describe node` showed CPU requests at 95 to 97% on every worker.
3. **Check real usage:** `oc adm top nodes` showed 32 to 36%, and `oc adm top pods -n renewals` showed each worker pod using about 300m.
4. **Fix the request:** change requests from 2 CPU to 500m, with a 1 CPU limit for bursts.
5. **Apply and watch:** `oc apply -f renewal-worker.yaml`, then `oc get pods -n renewals -w`.
6. **Guard it:** add a LimitRange to the project so new containers get sensible default requests.

All 40 pods were bound within a minute. The renewal run finished in 25 minutes instead of failing the 6 AM deadline, and the ₹4.8 lakh hardware request was withdrawn.

> 💡 **What changed**
> 
> Nothing about the cluster. The same nine nodes ran the same workload. What changed was understanding that the scheduler plans with requests, so honest requests are what make a cluster look as big as it really is.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler only reads requests and allocatable capacity, never live usage.
- Reality: OpenShift runs the upstream kube-scheduler, managed by an operator.
- Reality: three scheduler pods run, but only the lease holder makes decisions.
- Reality: a Pending pod is retried automatically when the cluster changes.

**❌ Cons**

- Myth: the scheduler moves pods to quieter nodes when a node gets busy.
- Myth: OpenShift has its own scheduler that works differently from Kubernetes.
- Myth: three scheduler pods means three times the scheduling speed.
- Myth: you must delete a Pending pod after fixing the cause.

The first myth deserves a note. Once a pod is bound, the scheduler is done with it. Moving running pods to rebalance a cluster is the job of the Kube Descheduler Operator, a separate optional component.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying resource requests from another service | Nodes fill up on paper while CPUs sit idle | Set requests from measured usage with oc adm top pods |
| Leaving requests out entirely | Pods pile onto one node and fight for CPU | Always set requests, and use a LimitRange for defaults |
| Reading only oc adm top nodes | You miss that requests are the real limit | Also read Allocated resources in oc describe node |
| Making masters schedulable on big clusters | App pods starve etcd and the API server | Keep mastersSchedulable false beyond compact clusters |
| Ignoring the event text | Hours spent guessing at the cause | Read every count in the FailedScheduling message |

---

## 10. Interview Questions on This Topic

These usually come right after a question about a Pending pod.

| Question | What a strong answer includes |
|---|---|
| What does the scheduler do? | Watches unassigned pods, filters and scores nodes, binds the pod; does not start containers |
| How is it deployed in OpenShift? | Static pods on control plane nodes, managed by the Kubernetes Scheduler Operator, leader election |
| A pod is Pending. How do you debug it? | Read FailedScheduling events, check requests against allocatable, taints, selectors, volumes |
| Does the scheduler use real CPU usage? | No, it uses requests; usage matters for eviction and autoscaling, not placement |
| What are scheduler profiles? | LowNodeUtilization, HighNodeUtilization, NoScoring, set on the Scheduler cluster object |

#### A weak answer and a strong one

> The scheduler decides where pods go based on which node has the most free resources.

> The scheduler watches pods with no nodeName, filters out nodes that fail checks like resource requests, taints and affinity, scores the rest and binds the pod to the winner. It uses requests, not live usage. In OpenShift it runs as static pods on the control plane under an operator, with one leader. I once fixed 22 Pending pods by cutting oversized CPU requests from 2 cores to 500m instead of buying new nodes.

The weak answer says "free resources", which suggests live usage. The strong one names the stages, says requests clearly and ends with a real fix.

---

## 11. Try This Today

You can see the scheduler at work for free in about 20 minutes, using the Red Hat Developer Sandbox or OpenShift Local on a laptop with enough RAM.

- **Create a project:** `oc new-project sched-lab` on OpenShift Local, or use the project the Sandbox gives you.
- **Ask for a label nobody has:** `oc run lost --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never --overrides='{"spec":{"nodeSelector":{"lab":"nowhere"}}}' -- sleep 3600`
- **Read the reason:** `oc describe pod lost` and find the FailedScheduling line. Count the nodes it mentions and which check failed.
- **Fix and compare:** delete the pod with `oc delete pod lost`, run it again without the override, and see where it lands with `oc get pod lost -o wide`.
- **On OpenShift Local:** also log in as kubeadmin and run `oc get pods -n openshift-kube-scheduler` and `oc get scheduler cluster -o yaml`, then compare `oc describe node` requests with `oc adm top nodes`.

---

## 12. Key Takeaways

- The scheduler picks a node for each pod and writes it into spec.nodeName; the kubelet starts the containers.
- In OpenShift it is the upstream kube-scheduler running as static pods, managed by an operator, with one leader at a time.
- Every pod goes through filter, score and bind, and each stage is made of plugins.
- Placement is based on requests against allocatable capacity, never on live usage.
- The FailedScheduling event tells you exactly which check failed on how many nodes.
- Next up is **Node selectors**, which shows the simplest way to tell the scheduler that a pod must run only on nodes with certain labels.
