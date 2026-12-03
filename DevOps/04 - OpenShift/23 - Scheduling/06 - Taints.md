# Taints

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-taints

Charvi was a platform engineer at an AI startup in Pune that built speech recognition models for Indian languages. Their OpenShift 4.16 cluster on AWS had eight general worker nodes and two GPU nodes, each a g5.12xlarge with four NVIDIA A10G GPUs, 48 vCPUs and 192 GiB of memory. The two GPU machines alone cost more than ₹6 lakh a month, and they existed for one reason: overnight training runs for a new Marathi model.

One Monday morning the research lead posted a screenshot in Slack. The training job submitted at 10 PM had sat in Pending for nine hours. Charvi looked at the GPU nodes and found 140 pods on them: web frontends, Jenkins agents, a Kafka consumer, even someone's test database. To the scheduler, the GPU nodes were simply the biggest machines with the most free memory, so every ordinary workload was happy to land there. The training job needed 4 GPUs and 160 GiB of memory on one node, and no node had that much memory left. The GPUs were idle while the bill kept running. The fix took one command and one line in a MachineSet. It was a taint.

![Map of this topic. A black header node, Taints, points to a dashed box with six parts in two rows. Top row: What a taint is, a node repels pods; Three effects, schedule or evict; Built in taints, not-ready and unreachable. Bottom row: oc adm taint, add, view and remove; At work, Charvi's GPU nodes; Interview questions, what they ask.](../images/openshift-taints/1796032528351-462862340.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Taint Actually Is

> 💡 **In one line**
> 
> A taint is a key, value and effect set on a node that makes the node repel every pod that does not carry a matching toleration.

Node selectors and node affinity are rules on the *pod* that attract it to certain nodes. A taint works from the other side: it is a rule on the *node* that pushes pods away. Only pods with a matching **toleration** are allowed past it, and tolerations get their own topic next.

A taint is written as `key=value:Effect`, for example `nvidia.com/gpu=present:NoSchedule`. The value is optional, so `dedicated:NoSchedule` is also valid. Taints live in the node object under `spec.taints`, and a node can have several.

Teams use taints to reserve expensive or special hardware such as GPU nodes, to keep user workloads off infrastructure nodes, to protect control plane nodes and to mark nodes that are unhealthy or about to be maintained.

---

## 2. The Three Effects

| Effect | New pods without a toleration | Pods already running without a toleration |
|---|---|---|
| NoSchedule | Never scheduled on the node | Keep running; nothing is evicted |
| PreferNoSchedule | Scheduler tries to avoid the node but may still use it | Keep running |
| NoExecute | Never scheduled on the node | Evicted, at once or after tolerationSeconds |

![A black node, NoExecute taint added to a running node, branches into three outcomes. No toleration, evicted at once, in grey. tolerationSeconds set, evicted when time ends. Tolerates with no limit, keeps running, highlighted yellow.](../images/openshift-taints/1796032532523-697032568.png)

*NoExecute is the only effect that touches pods already running.*

The difference between NoSchedule and NoExecute is the one that bites in production. Charvi's first taint was NoSchedule, which stopped new ordinary pods from arriving but left all 140 existing pods in place. Moving them was a separate step.

---

## 3. How the Scheduler Reads Taints

![Scheduling flow. A new pod waiting for a node goes to Read node taints, key, value and effect, then to Every taint tolerated, checked one by one, both highlighted yellow. Yes leads to node stays a candidate, the black outcome. No with NoSchedule leads to node filtered out, in grey. No with PreferNoSchedule leads to node scores lower.](../images/openshift-taints/1796032530561-243727723.png)

*A node is usable only if the pod tolerates every NoSchedule and NoExecute taint on it.*

- **Filter:** the TaintToleration plugin removes nodes with any NoSchedule or NoExecute taint the pod does not tolerate.
- **Score:** untolerated PreferNoSchedule taints lower a node's score, so the pod goes elsewhere when it can.
- **Taints do not attract:** a toleration only *allows* a pod onto a tainted node. To make GPU jobs *go* there, you still need a nodeSelector or node affinity. Dedicated nodes always use both.

---

## 4. Taints OpenShift Already Uses

Before adding your own, look at what is already there. On Charvi's cluster:

```bash
oc get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key
```

*Custom columns show the taint keys of every node in one view.*

```plaintext
NAME                                         TAINTS
ip-10-0-12-40.ap-south-1.compute.internal    node-role.kubernetes.io/master
ip-10-0-24-118.ap-south-1.compute.internal   node-role.kubernetes.io/master
ip-10-0-39-7.ap-south-1.compute.internal     node-role.kubernetes.io/master
ip-10-0-41-90.ap-south-1.compute.internal    <none>
ip-10-0-77-12.ap-south-1.compute.internal    <none>
```

The output above is shortened to five of the thirteen nodes. The GPU nodes, like `ip-10-0-77-12`, had no taint at all, which was the whole problem. For one node, the Taints line of `oc describe node` shows the full key, value and effect:

```bash
oc describe node ip-10-0-12-40.ap-south-1.compute.internal | grep -A1 Taints
```

```plaintext
Taints:             node-role.kubernetes.io/master:NoSchedule
Unschedulable:      false
```

| Taint | Effect | Who sets it and why |
|---|---|---|
| node-role.kubernetes.io/master | NoSchedule | Installer, keeps user pods off control plane nodes |
| node.kubernetes.io/not-ready | NoExecute | Node lifecycle controller, node not ready |
| node.kubernetes.io/unreachable | NoExecute | Node lifecycle controller, node stopped reporting |
| node.kubernetes.io/memory-pressure, disk-pressure, pid-pressure | NoSchedule | Node lifecycle controller, from kubelet conditions |
| node.kubernetes.io/unschedulable | NoSchedule | Added by `oc adm cordon` and drain |
| node-role.kubernetes.io/infra (your choice of value) | NoSchedule | Admins, recommended for dedicated infra nodes |

> **Note**
> 
> Every pod gets default tolerations for not-ready and unreachable with tolerationSeconds 300, added by an admission plugin. That is why pods on a dead node are only recreated elsewhere about five minutes after the node goes unreachable.

---

## 5. Adding, Viewing and Removing Taints

#### Add a taint to a node

```bash
oc adm taint nodes ip-10-0-77-12.ap-south-1.compute.internal nvidia.com/gpu=present:NoSchedule
oc adm taint nodes -l node-role.kubernetes.io/gpu nvidia.com/gpu=present:NoSchedule --overwrite
```

*The second form taints every node with a label, and `--overwrite` replaces an existing taint with the same key and effect.*

```plaintext
node/ip-10-0-77-12.ap-south-1.compute.internal tainted
node/ip-10-0-77-12.ap-south-1.compute.internal modified
node/ip-10-0-93-58.ap-south-1.compute.internal tainted
```

#### Remove a taint

```bash
oc adm taint nodes ip-10-0-77-12.ap-south-1.compute.internal nvidia.com/gpu=present:NoSchedule-
```

*The trailing minus removes the taint. `nvidia.com/gpu-` removes every effect for that key.*

```plaintext
node/ip-10-0-77-12.ap-south-1.compute.internal untainted
```

#### Make it permanent with a MachineSet

A taint added with `oc adm taint` lives on that node object only. When the machine API replaces the node, or the MachineSet scales up, the new node arrives without it. On installer provisioned clusters, put the taint in the MachineSet so every new machine is born with it.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineSet
metadata:
  name: ml-prod-x7k2p-gpu-ap-south-1a
  namespace: openshift-machine-api
spec:
  replicas: 2
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: ml-prod-x7k2p
      machine.openshift.io/cluster-api-machineset: ml-prod-x7k2p-gpu-ap-south-1a
  template:
    metadata:
      labels:
        machine.openshift.io/cluster-api-cluster: ml-prod-x7k2p
        machine.openshift.io/cluster-api-machine-role: worker
        machine.openshift.io/cluster-api-machine-type: worker
        machine.openshift.io/cluster-api-machineset: ml-prod-x7k2p-gpu-ap-south-1a
    spec:
      metadata:
        labels:
          node-role.kubernetes.io/gpu: ""
      taints:
        - key: nvidia.com/gpu
          value: present
          effect: NoSchedule
```

*An excerpt: the providerSpec with the instance type and AMI is left out. The label lets GPU jobs find the nodes; the taint keeps everyone else away.*

Changes to a MachineSet template apply only to machines created after the edit, so existing GPU nodes still need the `oc adm taint` command once.

---

## 6. What a GPU Job Needs Now

After the taint, a training Job must both tolerate the taint and ask for the GPU nodes. This is the Job Charvi's team now submits:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: marathi-asr-train
  namespace: ml-training
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      nodeSelector:
        node-role.kubernetes.io/gpu: ""
      tolerations:
        - key: nvidia.com/gpu
          operator: Equal
          value: present
          effect: NoSchedule
      containers:
        - name: trainer
          image: quay.io/example/asr-trainer:1.9.2
          resources:
            requests:
              cpu: "40"
              memory: 160Gi
            limits:
              nvidia.com/gpu: 4
              memory: 160Gi
```

*The toleration lets the pod past the taint. The nodeSelector makes sure it actually goes there.*

Any pod without that toleration now gets a clear event instead of quietly filling the GPU nodes. Here is a web pod that accidentally asked for a GPU:

```plaintext
Warning  FailedScheduling  12s  default-scheduler  0/13 nodes are available: 2 node(s) had untolerated taint {nvidia.com/gpu: present}, 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 8 Insufficient nvidia.com/gpu. preemption: 0/13 nodes are available: 13 Preemption is not helpful for scheduling.
```

---

## 7. Charvi's GPU Nodes, Fixed Properly

1. **Label and taint the GPU MachineSet** so every future GPU node has `node-role.kubernetes.io/gpu` and the NoSchedule taint.
2. **Taint the two existing nodes** with `oc adm taint nodes -l node-role.kubernetes.io/gpu nvidia.com/gpu=present:NoSchedule`.
3. **Check DaemonSets you need there**, such as the GPU operator and monitoring agents, already tolerate the taint.
4. **Clear the ordinary pods** one node at a time with `oc adm drain NODE --ignore-daemonsets --delete-emptydir-data`, then `oc adm uncordon NODE`.
5. **Update the training templates** with the toleration and nodeSelector.
6. **Verify** that only training pods and DaemonSet pods remain on the GPU nodes.

```bash
oc get pods -A -o wide --field-selector spec.nodeName=ip-10-0-77-12.ap-south-1.compute.internal | wc -l
```

```plaintext
19
```

Before the fix that count was 75 on this node alone. Now it was 18 pods plus the header line, all DaemonSet pods and one training pod. The Marathi model trained overnight, finished at 4:30 AM, and GPU utilisation for the month went from under 30 percent to over 80.

> 💡 **Why Charvi chose NoSchedule plus drain**
> 
> A NoExecute taint would also have cleared the nodes, but it evicts every non tolerating pod at the same moment, ignoring PodDisruptionBudgets. A drain respects PDBs and moves pods gradually, so the frontends never dropped below their minimum replicas.

---

## 8. Common Myths

**✅ Pros**

- Reality: a taint only repels; you still need a nodeSelector or affinity to attract.
- Reality: NoSchedule leaves running pods alone; only NoExecute evicts.
- Reality: taints set by hand vanish when the node is replaced; use the MachineSet.
- Reality: control plane nodes are tainted by default, which is why user pods avoid them.

**❌ Cons**

- Myth: tainting GPU nodes makes GPU jobs go there automatically.
- Myth: adding a NoSchedule taint clears the node.
- Myth: a taint on a node is permanent once added.
- Myth: the scheduler just knows not to use master nodes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Taint without a nodeSelector on the special pods | Tolerating pods can still land on any normal node | Pair the toleration with a nodeSelector or node affinity |
| Using NoExecute to clean up a busy node | All non tolerating pods die at once, ignoring PDBs | Use NoSchedule, then drain |
| Tainting only the node, not the MachineSet | New or replaced nodes come back untainted | Set spec.template.spec.taints in the MachineSet |
| Forgetting DaemonSets | Monitoring or GPU drivers stop running on the tainted nodes | Check every needed DaemonSet tolerates the taint |
| Typo in the key when removing | The taint stays and pods stay Pending | Copy the exact taint from oc describe node and add a minus |

---

## 10. Interview Questions on This Topic

Taints and tolerations come up together in nearly every OpenShift and Kubernetes interview, usually as "how do you dedicate nodes to a team or workload?"

| Question | What a strong answer includes |
|---|---|
| What is a taint? | Key, value and effect on a node that repels pods without a matching toleration |
| NoSchedule vs NoExecute? | NoExecute also evicts running pods, optionally after tolerationSeconds |
| How do you dedicate nodes? | Taint plus label on the nodes, toleration plus nodeSelector on the pods |
| Why do pods move five minutes after a node dies? | Unreachable NoExecute taint and the default 300 second toleration |
| How do you keep a taint on new nodes? | Put it in the MachineSet template |

#### A weak answer and a strong one

> A taint stops pods from running on a node, so we taint GPU nodes and the GPU pods go there.

> A taint is a key, value and effect on a node. NoSchedule blocks new pods without a toleration, PreferNoSchedule only discourages them, and NoExecute also evicts running pods. A taint repels but does not attract, so for GPU nodes I set the taint and a label in the MachineSet, and the training pods carry a toleration plus a nodeSelector. To clear the existing pods I used NoSchedule and a drain, so PodDisruptionBudgets were respected.

---

## 11. Try This Today

Tainting needs cluster admin rights, so use OpenShift Local, the free single node OpenShift you can run on a laptop with a Red Hat account. Plan about 30 minutes after it is installed.

- **Look first:** log in as kubeadmin, find the node name with `oc get nodes` (recent versions call it `crc`) and run `oc describe node crc | grep -A1 Taints`.
- **Add a taint:** `oc adm taint nodes crc demo=true:NoSchedule`, then create a test pod and watch it stay Pending with `oc describe pod`.
- **Tolerate it:** add a toleration for `demo=true:NoSchedule` to the pod spec and see it start.
- **Find the hidden tolerations:** run `oc get pod NAME -o yaml` on any pod and spot the not-ready and unreachable tolerations with tolerationSeconds 300.
- **Clean up:** remove the taint with the trailing minus right away, because system pods on the only node may need it. Do not try NoExecute on a single node cluster; it can evict system pods.

---

## 12. Key Takeaways

- A taint is a key, value and effect on a node that repels pods without a matching toleration.
- NoSchedule blocks new pods, PreferNoSchedule discourages them, and NoExecute also evicts running pods.
- Taints repel but never attract; dedicated nodes need a taint plus a label and nodeSelector.
- OpenShift already taints control plane nodes and unhealthy nodes; read them with oc describe node.
- Put taints in the MachineSet so new and replaced nodes keep them.
- Next up is **Tolerations**, which covers the pod side in depth: operators, empty keys, tolerationSeconds and how to let exactly the right pods through.
