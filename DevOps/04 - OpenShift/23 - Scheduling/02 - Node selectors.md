# Node selectors

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-selectors

Harsh was a DevOps engineer at an OTT streaming company in Mumbai. Live cricket ran through a `transcoder` Deployment on Red Hat OpenShift on AWS. Transcoding needs fast local disk, so the team had four `c6id.4xlarge` worker nodes with NVMe drives, and Harsh had pinned the transcoder pods to them with a node selector. The label on those nodes, `workload=transcode`, had been added by hand with one `oc label` command a few months earlier.

The week before the IPL final, AWS retired the hardware under two of those instances. A MachineHealthCheck noticed the unhealthy nodes and OpenShift replaced them with fresh ones, exactly as designed. On final night at 7:30 PM, the transcoder scaled from 8 to 16 pods. Eight started. Eight stayed `Pending` for 40 minutes, and about 1.8 lakh viewers on the regional language feeds got 480p instead of 1080p. The two new NVMe nodes were sitting almost idle. They simply did not have the label, because the label had lived only on the old machines.

![Map of this topic. A black header node reads Node selectors and points to six parts. What it is, labels a pod must match. Node labels, see, add and remove. In a Deployment, and how it schedules. Project selectors, one rule for a namespace. Labels that survive, MachineSets and pools. Interview questions, what they really ask.](../images/openshift-node-selectors/1796032426972-449426251.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Node Selector Is

> 💡 **In one line**
> 
> A node selector is a set of key value labels in a pod spec, and the scheduler will only place that pod on a node that carries every one of those labels with exactly those values.

It is the simplest placement rule in Kubernetes and OpenShift. You put a map under `spec.nodeSelector`. If you list two labels, a node must have both. There are no operators like "not equal" or "one of these", and there is no "prefer". It is a hard, exact match.

Node selectors work in two halves. Someone labels the nodes, and the workload asks for the label. If either half goes missing, as Harsh found out, the pod has nowhere to go.

---

## 2. Node Labels: See, Add and Remove

Every node already carries labels that OpenShift and the cloud provider set for you. The ones you will use most often are in this table.

| Label | Example value | Set by |
|---|---|---|
| kubernetes.io/hostname | ip-10-0-133-71.ap-south-1.compute.internal | Kubelet |
| kubernetes.io/arch | amd64 or arm64 | Kubelet |
| kubernetes.io/os | linux | Kubelet |
| node.kubernetes.io/instance-type | c6id.4xlarge | Cloud provider integration |
| topology.kubernetes.io/zone | ap-south-1a | Cloud provider integration |
| node-role.kubernetes.io/worker | empty value | OpenShift, for worker nodes |

Use `-L` to show chosen labels as columns. `--show-labels` also works but prints a wall of text. The output below is from Harsh's cluster after the replacement; your names and versions will differ.

```bash
oc get nodes -l node.kubernetes.io/instance-type=c6id.4xlarge -L workload -L node.kubernetes.io/instance-type
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION            WORKLOAD    INSTANCE-TYPE
ip-10-0-133-71.ap-south-1.compute.internal   Ready    worker   96d   v1.29.10+67d3387   transcode   c6id.4xlarge
ip-10-0-150-18.ap-south-1.compute.internal   Ready    worker   96d   v1.29.10+67d3387   transcode   c6id.4xlarge
ip-10-0-162-44.ap-south-1.compute.internal   Ready    worker   5d    v1.29.10+67d3387               c6id.4xlarge
ip-10-0-171-9.ap-south-1.compute.internal    Ready    worker   5d    v1.29.10+67d3387               c6id.4xlarge
```

The empty WORKLOAD column on the two 5 day old nodes is the whole incident in one line. Adding, changing and removing a label looks like this:

```bash
oc label node ip-10-0-162-44.ap-south-1.compute.internal workload=transcode
oc label node ip-10-0-162-44.ap-south-1.compute.internal workload=live-transcode --overwrite
oc label node ip-10-0-162-44.ap-south-1.compute.internal workload-
```

*Changing an existing value needs --overwrite. A trailing minus removes the label.*

```plaintext
node/ip-10-0-162-44.ap-south-1.compute.internal labeled
node/ip-10-0-162-44.ap-south-1.compute.internal labeled
node/ip-10-0-162-44.ap-south-1.compute.internal unlabeled
```

---

## 3. Adding a Node Selector to a Deployment

The selector goes in the pod template, not at the top of the Deployment. Here is the transcoder:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: transcoder
  namespace: live-video
spec:
  replicas: 16
  selector:
    matchLabels:
      app: transcoder
  template:
    metadata:
      labels:
        app: transcoder
    spec:
      nodeSelector:
        workload: transcode
        kubernetes.io/arch: amd64
      containers:
        - name: ffmpeg
          image: quay.io/streamco/transcoder:4.2.0
          resources:
            requests:
              cpu: "3"
              memory: 6Gi
```

*Both labels must be on a node. Values are strings, so quote numbers or true and false.*

The scheduler handles node selectors inside its NodeAffinity filter plugin. Nodes without every label are dropped before scoring even begins.

![How a node selector is used, in two rows. Top row from left to right: a new pod with workload transcode. Filter by labels, every pair must match, highlighted in yellow. Labelled nodes, only these stay in. Bottom row: on the left in grey, no node matches, so the pod stays Pending with a didn't match message, reached from the filter. Next, score the rest by free CPU and spread, in yellow, reached from the labelled nodes. Then bound to a node with the label, shown in black.](../images/openshift-node-selectors/1796032427642-211898261.png)

*A node selector removes nodes in the filter stage. Scoring only happens among the nodes that match.*

When the labelled nodes are full or missing, the pod event says so clearly. On final night it looked like this:

```bash
oc describe pod transcoder-5f7c9d8b6d-q8wzt -n live-video | tail -1
```

```plaintext
  Warning  FailedScheduling  6m    default-scheduler  0/13 nodes are available: 2 Insufficient cpu, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 8 node(s) didn't match Pod's node affinity/selector. preemption: 0/13 nodes are available: 11 Preemption is not helpful for scheduling, 2 No preemption victims found for incoming pod.
```

Read the counts. Two labelled nodes were full on CPU, three were control plane nodes, and eight, including the two fresh NVMe machines, did not match the selector.

---

## 4. Project Node Selectors in OpenShift

OpenShift adds something plain Kubernetes does not have: a node selector for a whole project. It lives in the `openshift.io/node-selector` annotation on the namespace, and every pod created in that project gets it automatically.

```bash
oc adm new-project live-video --node-selector='workload=transcode'
oc annotate namespace live-video openshift.io/node-selector='workload=transcode' --overwrite
oc get namespace live-video -o jsonpath='{.metadata.annotations.openshift\.io/node-selector}{"\n"}'
```

*Use the first for a new project and the second for an existing one. Both need cluster admin rights.*

```plaintext
Created project live-video
namespace/live-video annotated
workload=transcode
```

Three levels can apply, and they combine in a fixed way.

![How node selectors combine, in two rows. Top row from left to right: the cluster default, defaultNodeSelector on the Scheduler object. The project annotation, which replaces the default, highlighted in yellow. The pod nodeSelector, merged with the project one. Bottom row: in grey, same key with a new value, the pod is rejected. In black, the final selector used by the scheduler.](../images/openshift-node-selectors/1796032428437-193605238.png)

*The project selector wins over the cluster default, and pod selectors are added on top of it.*

- **Cluster default:** `spec.defaultNodeSelector` on the `Scheduler` object named `cluster`. It applies to projects with no annotation of their own.
- **Project:** the namespace annotation replaces the cluster default. An empty value, `openshift.io/node-selector=''`, opts that project out of the default.
- **Pod:** the pod's own `nodeSelector` is merged with the project one, so the pod must match both.
- **Conflict:** if the pod uses the same key with a different value, the pod is refused with *pod node label selector conflicts with its project node label selector*. For a Deployment, this appears as a FailedCreate event on the ReplicaSet.

> **Note**
> 
> Developers cannot remove a project node selector by editing their own pods. That is the point: an admin can pin a whole team's workloads to a node pool, and nothing inside the project can escape it.

---

## 5. Labels That Survive Node Replacement

This is the lesson Harsh learned the hard way. A label added with `oc label` lives on that Node object only. When a MachineHealthCheck, the cluster autoscaler or an upgrade replaces the machine, the new node starts with the default labels. On installer provisioned clusters, put the label in the **MachineSet** so every node it creates gets it.

```yaml
spec:
  template:
    spec:
      metadata:
        labels:
          workload: transcode
```

*The relevant part of a MachineSet. Labels under spec.template.spec.metadata are applied to each new node.*

```bash
oc get machinesets -n openshift-machine-api
oc patch machineset streamco-7xk2p-transcode-ap-south-1a -n openshift-machine-api --type=merge -p '{"spec":{"template":{"spec":{"metadata":{"labels":{"workload":"transcode"}}}}}}'
```

```plaintext
NAME                                     DESIRED   CURRENT   READY   AVAILABLE   AGE
streamco-7xk2p-transcode-ap-south-1a     4         4         4       4           96d
streamco-7xk2p-worker-ap-south-1a        2         2         2       2           310d
streamco-7xk2p-worker-ap-south-1b        2         2         2       2           310d
streamco-7xk2p-worker-ap-south-1c        2         2         2       2           310d
machineset.machine.openshift.io/streamco-7xk2p-transcode-ap-south-1a patched
```

A MachineSet change only affects machines created after it, so label the nodes that already exist once by hand. On ROSA you set the same thing on the machine pool with `rosa edit machinepool --cluster=streamco --labels=workload=transcode transcode`, and on ARO through MachineSets just like self managed OpenShift.

---

## 6. Node Selectors Compared With Other Placement Tools

| Tool | Where it is set | What it can say | Best for |
|---|---|---|---|
| nodeSelector | Pod spec | Must have these exact labels | Simple, hard pinning to a node pool |
| Project node selector | Namespace annotation | Every pod here must have these labels | Admins pinning a whole team or app |
| Node affinity | Pod spec, affinity | In, NotIn, Exists, Gt, Lt, required or preferred | Choices, exclusions and soft preferences |
| Taints and tolerations | Node and pod | Keep pods off unless they tolerate it | Reserving nodes so others stay away |

The last row matters. A node selector pulls the transcoder *towards* NVMe nodes, but it does nothing to stop a random web pod from landing on them. To reserve nodes, you pair a selector with a taint on the node and a toleration on the pod.

---

## 7. Harsh's IPL Night, Replayed Properly

Here is how Harsh fixed the cluster the morning after, so the next match would not repeat the night.

1. **Find the gap:** `oc get nodes -L workload -L node.kubernetes.io/instance-type` showed two NVMe nodes with no workload label.
2. **Fix the live nodes:** `oc label node` on both, and the 8 Pending pods were bound within 30 seconds.
3. **Fix the source:** patch the transcode MachineSet so every future node is born with `workload=transcode`.
4. **Pin the project:** annotate `live-video` with `openshift.io/node-selector=workload=transcode` so no team can forget the selector.
5. **Test it:** delete one transcode Machine in a quiet hour with `oc delete machine` and confirm the replacement node arrives already labelled.
6. **Alert on it:** add an alert for transcoder pods Pending longer than 2 minutes.

At the next match, the transcoder scaled to 20 pods across all four NVMe nodes in under a minute, and every regional feed stayed at 1080p.

> 💡 **What changed**
> 
> The selector was never the problem. The label lived in the wrong place. Once it lived in the MachineSet, the cluster could replace any node without anyone remembering a manual command.

---

## 8. Common Myths

**✅ Pros**

- Reality: a node selector only attracts pods; taints are what keep other pods away.
- Reality: labels added with oc label vanish when the machine is replaced.
- Reality: changing a node label does not evict pods that are already running there.
- Reality: a project node selector is merged into every pod and cannot be dodged from inside.

**❌ Cons**

- Myth: labelling nodes for a workload reserves them for that workload.
- Myth: once a node is labelled, it stays labelled for good.
- Myth: removing a label from a node moves its pods elsewhere right away.
- Myth: a developer can override the project selector in a Deployment.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Labelling nodes only with oc label | Replacement nodes come up without it | Put labels in the MachineSet or machine pool |
| Putting nodeSelector at the Deployment top level | The API rejects or ignores the field | Put it under spec.template.spec |
| Unquoted true or 1 as a value | YAML reads a boolean or number and the apply fails | Quote values such as "true" and "1" |
| Typo in the label key or value | Pods stay Pending with didn't match | Copy labels from oc get nodes -L output |
| Expecting a selector to reserve nodes | Other pods fill the special nodes | Add a taint and a matching toleration |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a node selector? | Exact key value labels in the pod spec; node must have all of them; filter stage |
| How is it different from node affinity? | Affinity has operators and preferred rules; selector is exact and hard only |
| What is a project node selector? | openshift.io/node-selector annotation, merged into every pod, conflict rejects the pod |
| Pods are Pending with didn't match. Steps? | Read the event, compare pod selector with oc get nodes -L, check project annotation |
| How do you keep labels after node replacement? | MachineSet template labels or ROSA machine pool labels, not oc label |

#### A weak answer and a strong one

> A node selector is used to run a pod on a particular node.

> A node selector is a map of labels under spec.nodeSelector. The scheduler's NodeAffinity filter keeps only nodes that have every label with the exact value. It only attracts pods, so for dedicated nodes I add a taint too. In OpenShift I also use the openshift.io/node-selector annotation to pin a whole project, and I keep the labels in the MachineSet so replaced nodes still match. We once had eight pods Pending on match night because labels were only added by hand.

The strong answer explains the mechanism, names its limits and shows real operational experience.

---

## 11. Try This Today

This takes about 15 minutes on OpenShift Local, which is free with a Red Hat developer account. You need cluster admin to label nodes.

- **See the labels:** `oc get nodes --show-labels`, then `oc get nodes -L kubernetes.io/arch -L node-role.kubernetes.io/worker`.
- **Create a pod that cannot land:** `oc run pinned --image=registry.access.redhat.com/ubi9/ubi-minimal --restart=Never --overrides='{"spec":{"nodeSelector":{"lab":"ssd"}}}' -- sleep 3600` and confirm it is Pending.
- **Read the reason:** `oc describe pod pinned` and find *didn't match Pod's node affinity/selector*.
- **Make it land:** `oc label node crc lab=ssd` and watch the pod start without touching it. The OpenShift Local node is usually called `crc`; check with `oc get nodes`.
- **Try a project selector:** `oc annotate namespace $(oc project -q) openshift.io/node-selector=lab=hdd --overwrite`, then create another pod with `lab: ssd` in its selector and read the conflict error.

---

## 12. Key Takeaways

- A node selector is an exact, hard match: the node must have every listed label with the same value.
- It is checked in the scheduler's filter stage, so a typo or missing label leaves pods Pending.
- OpenShift adds project node selectors through the openshift.io/node-selector annotation, merged into every pod.
- Labels added by hand disappear with the machine; keep them in MachineSets or machine pools.
- Selectors attract pods but do not reserve nodes; use taints for that.
- Next up is **Node affinity**, which adds operators like In and NotIn and soft preferences, for the cases a plain node selector cannot express.
