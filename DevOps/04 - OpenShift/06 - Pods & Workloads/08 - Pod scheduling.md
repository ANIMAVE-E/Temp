# Pod scheduling

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-scheduling

Pranav was a platform engineer at a healthtech company in Chennai whose `lab-reports` service let 140 diagnostic centres download blood test reports. It ran on Red Hat OpenShift 4.18 on AWS in the Mumbai region: three control plane nodes and three workers, one worker in each availability zone, each with 8 vCPU and 32 GiB of memory. Ahead of a new hospital chain going live, the team scaled the service from 2 to 6 replicas. Two pods started. Four sat in `Pending` for fifty minutes.

The resource requests had been copied from a load test: 3 CPU and 6 GiB per pod. Real usage, according to the monitoring dashboard, was about 180m CPU and 900 MiB. Both running pods had also landed on the same worker in `ap-south-1a`. The next morning that worker was replaced during routine patching, both pods were evicted, nothing else had room, and the service was down for 12 minutes. About 3,000 report downloads failed. Pranav realised the cluster had not misbehaved at all. It had followed the pod spec exactly, and the pod spec was wrong.

![Map of this topic. A black header node reads Pod scheduling and points to six parts in a dashed box. Filter, score, bind, how a node is chosen. Requests decide fit, not real usage. Steering placement, selectors, taints and spread. Debugging Pending pods, reading FailedScheduling. Pranav's rollout fix, 4 Pending pods. Interview questions, what they really ask.](../images/openshift-pod-scheduling/1796026891328-341326764.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Scheduling Is

> 💡 **In one line**
> 
> Pod scheduling is the process in which the OpenShift scheduler picks one node for every new pod that has no node yet, using the pod's resource requests and placement rules, and records that choice in the pod's `spec.nodeName` so the kubelet on that node can start it.

The scheduler is a control plane component. In OpenShift it runs as pods in the `openshift-kube-scheduler` project, and the scheduler you get by default is called `default-scheduler`. It watches the API server for pods whose `nodeName` is empty, decides, and writes the answer back. It never starts containers itself. That is the kubelet's job once the decision is made.

Scheduling happens **once per pod**. After a pod is bound to a node, the scheduler does not move it, even if a better node appears later. A pod only gets a new node when it is deleted and a controller creates a replacement.

---

## 2. How the Scheduler Picks a Node

Every pod goes through the same pipeline, built from plugins that each check one thing.

![Scheduling pipeline in two rows. Top row from left to right: a white node, new pod in the queue with no nodeName yet. A yellow node, Filter, which drops nodes that cannot fit. A yellow node, Score, which ranks the nodes left. It continues to the second row: a white node, Bind, which writes nodeName to the pod. Then a black node, the kubelet on that node, which pulls the image and starts the pod.](../images/openshift-pod-scheduling/1796026892507-345087750.png)

*Filter removes nodes that cannot run the pod. Score picks the best of the rest. Bind records the choice.*

- **Filter:** removes every node that cannot run the pod. Plugins such as `NodeResourcesFit`, `NodeAffinity`, `TaintToleration` and `VolumeBinding` each give a yes or no. If no node passes, the pod stays Pending.
- **Score:** gives each remaining node points, for example for balanced resource use, for already having the image, or for spreading pods across zones. The highest total wins.
- **Bind:** writes the chosen node into `spec.nodeName`. The kubelet on that node sees the pod and starts it.
- **Preemption:** if nothing fits and the pod has a higher priority than some running pods, the scheduler may evict lower priority pods to make room.

---

## 3. Requests Decide the Fit, Not Real Usage

This is the single most important rule. The scheduler adds up the **requests** of pods already on a node and checks whether the new pod's requests still fit in the node's **allocatable** resources. It does not look at live CPU graphs, and it does not use limits.

```bash
oc describe node ip-10-0-71-24.ap-south-1.compute.internal | sed -n '/Allocatable:/,/memory/p;/Allocated resources:/,/memory/p'
```

```plaintext
Allocatable:
  cpu:                7500m
  ephemeral-storage:  114345831029
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             31620144Ki
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                5100m (68%)    9 (120%)
  memory             18788Mi (60%)  26Gi (86%)
```

Output from one of Pranav's workers; your numbers will differ. Allocatable is lower than the 8 vCPU on the machine, because OpenShift reserves some CPU and memory for the operating system and the kubelet. With 5100m already requested, only 2400m is left, so a pod requesting 3 CPU cannot fit here, even if the node's real CPU use is 15%.

| Setting | Used by the scheduler? | What it does |
|---|---|---|
| requests | Yes, for fit | Reserves capacity on the node for the pod |
| limits | No | Caps what the container may use at run time |
| Actual usage | No | Seen by monitoring, not by placement |
| Allocatable | Yes | Node capacity minus system reservations |

---

## 4. Ways to Steer Placement

Without any rules, the scheduler can use any worker that fits. These fields in the pod spec narrow or shape that choice. Module 23 gives each one its own topic, so here you only need to know what each is for.

| Tool | What it says | Example use |
|---|---|---|
| nodeSelector | Only nodes with these labels | Run on nodes labelled workload=apps |
| Node affinity | Required or preferred node label rules with operators | Prefer zone ap-south-1a, require amd64 |
| Taints and tolerations | Nodes repel pods unless the pod tolerates the taint | Keep apps off GPU or infra nodes |
| Pod affinity and anti affinity | Place near or away from other pods | Keep two replicas off the same node |
| topologySpreadConstraints | Spread matching pods evenly across nodes or zones | Two replicas per zone |
| priorityClassName | Who wins when space is short | Payments beat batch jobs |
| nodeName | Skip the scheduler and use this node | Rare, mostly for debugging |

#### Two OpenShift specific controls

- **Project node selector:** an admin can annotate a project with `openshift.io/node-selector`, and OpenShift adds that selector to every pod in the project. If a pod's own `nodeSelector` conflicts with it, the pod is rejected, so check the project annotation when placement looks strange.
- **Scheduler profiles:** the cluster wide `Scheduler` resource named `cluster` has a `spec.profile` of `LowNodeUtilization` (the default, spreads pods), `HighNodeUtilization` (packs pods onto fewer nodes) or `NoScoring` (fastest, skips scoring).

> **Note**
> 
> Because the scheduler never moves running pods, a cluster can drift out of balance over time. OpenShift offers the Kube Descheduler Operator, which evicts pods based on policies so they can be scheduled again in a better place.

---

## 5. A Deployment That Schedules Well

This is the version Pranav shipped. Requests match real usage with headroom, the pods stay on application nodes, and replicas spread across workers and zones.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: lab-reports
  namespace: diagnostics
spec:
  replicas: 6
  selector:
    matchLabels:
      app: lab-reports
  template:
    metadata:
      labels:
        app: lab-reports
    spec:
      nodeSelector:
        workload: apps
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: lab-reports
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: lab-reports
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/diagnostics/lab-reports:2.3.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1536Mi
            limits:
              memory: 2Gi
```

*Smaller, honest requests plus two spread rules: a hard one across nodes and a soft one across zones.*

- **requests:** 500m CPU and 1.5 GiB, about two and a half times the measured average CPU and well above measured memory. Six pods now need 3 CPU in total instead of 18.
- **nodeSelector:** only nodes labelled `workload=apps` pass the filter. The label is added by an admin or through the MachineSet.
- **maxSkew: 1 on hostname:** the number of `lab-reports` pods on any two nodes may differ by at most one. `DoNotSchedule` makes this a hard rule.
- **Zone spread:** `ScheduleAnyway` turns it into a preference, so a full zone slows nothing down but the scheduler still favours balance.

---

## 6. Debugging a Pending Pod

A pod in `Pending` with no node has not been scheduled. The scheduler always writes the reason into an event, so you never need to guess.

![Flow for debugging a Pending pod. A black node at the top reads Pod stuck in Pending, no node assigned. It leads to a yellow node, read the event with oc describe pod. That splits into three white causes: insufficient cpu or memory, taint or selector mismatch, and unbound volume claim. Each leads to a yellow fix: right size requests or add nodes; fix labels, selectors or tolerations; and check the PVC and its storage class.](../images/openshift-pod-scheduling/1796026893140-872611381.png)

*The FailedScheduling event names the reason. Each common reason has a clear fix.*

```bash
oc get pods -n diagnostics -l app=lab-reports -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,NODE:.spec.nodeName
```

```plaintext
NAME                           STATUS    NODE
lab-reports-6d4f9c7b8-2jxqw    Running   ip-10-0-14-88.ap-south-1.compute.internal
lab-reports-6d4f9c7b8-8kpln    Running   ip-10-0-14-88.ap-south-1.compute.internal
lab-reports-6d4f9c7b8-c7vrt    Pending   <none>
lab-reports-6d4f9c7b8-h2m5d    Pending   <none>
lab-reports-6d4f9c7b8-r9tzs    Pending   <none>
lab-reports-6d4f9c7b8-x4bnf    Pending   <none>
```

```bash
oc describe pod lab-reports-6d4f9c7b8-c7vrt -n diagnostics | sed -n '/Events:/,$p'
```

```plaintext
Events:
  Type     Reason            Age                From               Message
  ----     ------            ----               ----               -------
  Warning  FailedScheduling  2m14s (x11 over 50m)  default-scheduler  0/6 nodes are available: 3 Insufficient cpu, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }. preemption: 0/6 nodes are available: 3 No preemption victims found for incoming pod, 3 Preemption is not helpful for scheduling.
```

Read it like a tally. Six nodes in total. Three are control plane nodes, filtered out by their taint, which is normal. The other three are workers that do not have 3 CPU left. Preemption could not help either, because no lower priority pods were there to evict. Other messages you will meet include *node(s) didn't match Pod's node affinity/selector* and *pod has unbound immediate PersistentVolumeClaims*.

```bash
oc get nodes -l node-role.kubernetes.io/worker -L workload,topology.kubernetes.io/zone
```

```plaintext
NAME                                        STATUS   ROLES    AGE   VERSION   WORKLOAD   ZONE
ip-10-0-14-88.ap-south-1.compute.internal   Ready    worker   41d   v1.31.6   apps       ap-south-1a
ip-10-0-71-24.ap-south-1.compute.internal   Ready    worker   41d   v1.31.6   apps       ap-south-1b
ip-10-0-90-5.ap-south-1.compute.internal    Ready    worker   41d   v1.31.6   apps       ap-south-1c
```

`-L` adds label values as columns. It is the quickest way to confirm a nodeSelector or zone rule can actually be satisfied.

---

## 7. Pranav's Rollout, Fixed Properly

1. **Read the event:** the FailedScheduling message said Insufficient cpu on all three workers, not a cluster fault.
2. **Compare with reality:** monitoring showed about 180m CPU and 900 MiB per pod against requests of 3 CPU and 6 GiB.
3. **Right size requests:** 500m CPU and 1.5 GiB memory, with a 2 GiB memory limit.
4. **Spread the replicas:** a hard spread across nodes and a soft spread across zones.
5. **Roll out and check:** `oc rollout status deployment/lab-reports`, then the custom columns command showed two pods on each worker.
6. **Test a failure:** the team drained one worker on purpose during a quiet hour; four pods kept serving while two were rescheduled.

> 💡 **The real lesson**
> 
> The scheduler is honest and literal. It places pods by what you request and the rules you write, not by what the app really uses. Good placement starts with accurate requests.

The hospital chain went live a week later. When the next patching window replaced a worker, the downloads graph did not even dip.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler checks requests against allocatable, not live CPU and memory use.
- Reality: once bound, a pod stays on its node until it is deleted or evicted.
- Reality: replicas can land on the same node unless you add spread or anti affinity rules.
- Reality: control plane nodes are tainted, so normal pods never land on them.

**❌ Cons**

- Myth: the scheduler places pods on the least busy node by CPU graph.
- Myth: the scheduler moves pods around when a new node joins.
- Myth: a Deployment always spreads its replicas across nodes on its own.
- Myth: a Pending pod can just use spare room on the control plane.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying requests from a load test | Pods stay Pending and nodes look full but idle | Base requests on measured usage plus headroom |
| No requests at all | The scheduler packs pods blindly and nodes get overloaded | Always set CPU and memory requests |
| No spread rules for replicas | One node failure takes every replica down | Add topologySpreadConstraints or anti affinity |
| Typo in a nodeSelector label | No node matches, pod Pending forever | Check with oc get nodes -L label |
| Using nodeName to force placement | The scheduler and its checks are skipped | Use nodeSelector or node affinity |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does the scheduler choose a node? | Filter, score, bind, plugins, writes spec.nodeName |
| Does it use limits or actual usage? | Neither; requests against allocatable |
| A pod is Pending. What do you do? | oc describe pod, read FailedScheduling, map the reason to a fix |
| How do you keep replicas off one node? | Topology spread on hostname or pod anti affinity |
| Does the scheduler rebalance pods? | No; it places once, the descheduler can evict for rebalancing |

#### A weak answer and a strong one

> The scheduler puts the pod on a free node. If it is Pending, the cluster is full, so we add more nodes.

> The scheduler watches for pods with no nodeName, filters out nodes that fail resource fit, selectors, taints or volume rules, scores the rest and binds the pod to the winner. Fit is based on requests against allocatable, not real usage. For a Pending pod I read the FailedScheduling event first. Once it said Insufficient cpu on every worker while real usage was tiny, so the fix was right sizing requests, not buying nodes.

The strong answer explains the mechanism, names requests and allocatable, and shows that adding nodes is not always the right fix.

---

## 11. Try This Today

About 20 minutes on the free Developer Sandbox for Red Hat OpenShift, OpenShift Local, or a kind cluster with `kubectl`.

- **Make it Pending:** create a Deployment with one replica that requests `cpu: 64`, apply it and confirm the pod stays Pending.
- **Read why:** run `oc describe pod` and find the FailedScheduling event and its tally of nodes.
- **Fix it:** change the request to `100m`, apply again and see the pod get a node with `oc get pods -o wide`.
- **Break placement:** add `nodeSelector: {workload: nothing}`, apply, and read the new *didn't match Pod's node affinity/selector* message.

---

## 12. Key Takeaways

- The scheduler picks a node for every pod without one, in three steps: filter, score and bind.
- Fit is decided by requests against allocatable, never by limits or live usage.
- nodeSelector, affinity, taints, spread rules and priority all steer the choice, and OpenShift adds project node selectors and scheduler profiles.
- A Pending pod always has a FailedScheduling event that tells you why.
- The scheduler places a pod once and never moves it, so spread replicas on purpose.
- Next up is **ReplicaSets**, which explains how OpenShift keeps the right number of identical pods running and replaces the ones that disappear.
