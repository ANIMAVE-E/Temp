# Node cordoning

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-cordoning

Saanvi was the only platform engineer on call at an online fashion store in Hyderabad on the first night of the festive sale. The OpenShift cluster had 3 control plane nodes and 9 workers, and the checkout service ran 12 pods. At 9:40 PM the payment success rate dropped from 98% to 91%. The logs pointed at one machine, worker-6, where the network card was dropping about 4% of packets. Every checkout pod on worker-6 kept timing out on calls to the payment gateway.

Saanvi did what felt natural and deleted the bad pods. The Deployment created new ones within seconds, and the scheduler placed most of them right back on worker-6, because that node now had the most free CPU in the cluster. Over 40 minutes Saanvi deleted pods 23 times, and roughly 1,800 payments failed. A teammate finally asked on the call: "Why not just cordon it?" One command stopped the node from receiving new pods, and the next deletion finally moved the work to healthy workers. This lesson is about that one command and everything around it.

![Map of this topic. A black header node, Node cordoning, points to six parts in a dashed box. What cordon does, the unschedulable flag and taint. What keeps running, pods, DaemonSets and traffic. Cordon vs drain, pause versus evict. Sale night, Saanvi's flaky worker. The commands, cordon, uncordon and selectors. Interview questions, what they really ask.](../images/openshift-node-cordoning/1796030354908-408543028.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cordoning Actually Does

> 💡 **In one line**
> 
> Cordoning marks an OpenShift node as unschedulable, so the scheduler places no new pods on it, while every pod already running there keeps running and keeps serving traffic.

When you run `oc adm cordon worker-6`, the API server sets `spec.unschedulable: true` on the Node object. The node lifecycle controller then adds a taint, `node.kubernetes.io/unschedulable:NoSchedule`. From that moment the scheduler leaves the node out when it picks a home for any new pod, unless that pod tolerates the taint.

Cordoning is a scheduling decision only. It does not restart the kubelet, it does not stop containers and it does not remove the node from the cluster. Think of it as putting a "no new guests" board outside a hotel. The guests already inside keep their rooms.

![How a cordon works, in two rows. Top row from left to right: Cordon, the oc adm cordon command, shown in black. The API server sets unschedulable to true. A taint is added with the NoSchedule effect, highlighted in yellow. An arrow goes down to the second row: the scheduler, in yellow, skips the node for new pods. Old pods keep serving. Finally, in black, the node status shows SchedulingDisabled.](../images/openshift-node-cordoning/1796030357446-417886978.png)

*A cordon changes one field and one taint. Everything else on the node carries on.*

---

## 2. Cordon, Drain and Delete Compared

These three actions are often mixed up during incidents. They do very different things to the pods on the node.

| Action | Command | New pods | Existing pods | When to use it |
|---|---|---|---|---|
| Cordon | oc adm cordon NODE | Blocked | Keep running | Something looks wrong and you want to stop the damage growing |
| Drain | oc adm drain NODE --ignore-daemonsets --delete-emptydir-data | Blocked (drain cordons first) | Evicted and recreated elsewhere | Planned maintenance, reboot, hardware swap |
| Uncordon | oc adm uncordon NODE | Allowed again | No change | The node is fixed and verified |
| Delete the Node object | oc delete node NODE | Blocked | Pods are cleaned up and rescheduled, no graceful eviction | Almost never by hand; the Machine API handles removal |

A drain is really a cordon followed by evictions that respect PodDisruptionBudgets. That is why the drain output starts with `node/worker-6 cordoned`. In most runbooks a drain follows a cordon, but the two do not have to happen at the same time, and that gap is where cordoning earns its keep.

---

## 3. The Commands You Will Use

The outputs below are from an OpenShift 4.20 cluster on bare metal with Kubernetes 1.33; your names and versions will differ. You need a user with permission to patch nodes, which normally means cluster-admin.

#### Cordon one node and check it

```bash
oc adm cordon worker-6
oc get nodes -l node-role.kubernetes.io/worker
```

*The first command flips the flag. The second lists the workers so you can see the new status.*

```plaintext
node/worker-6 cordoned
NAME       STATUS                     ROLES    AGE    VERSION
worker-0   Ready                      worker   212d   v1.33.5
worker-1   Ready                      worker   212d   v1.33.5
worker-5   Ready                      worker   212d   v1.33.5
worker-6   Ready,SchedulingDisabled   worker   212d   v1.33.5
worker-7   Ready                      worker   198d   v1.33.5
```

`Ready,SchedulingDisabled` means the kubelet is healthy and the node is cordoned. A node that is `NotReady,SchedulingDisabled` is cordoned and also unhealthy, which is a different and more serious situation.

#### Look at the flag and the taint

```bash
oc describe node worker-6 | grep -E 'Taints|Unschedulable'
```

```plaintext
Taints:             node.kubernetes.io/unschedulable:NoSchedule
Unschedulable:      true
```

#### Preview, select many, list all cordoned nodes

```bash
oc adm cordon worker-6 --dry-run=client
oc adm cordon -l topology.kubernetes.io/zone=rack-b
oc get nodes --field-selector spec.unschedulable=true
```

*`--dry-run=client` changes nothing. `-l` cordons every node with a label, so check the label first. The field selector lists only cordoned nodes.*

```plaintext
node/worker-6 cordoned (dry run)
node/worker-7 cordoned
node/worker-8 cordoned
NAME       STATUS                     ROLES    AGE    VERSION
worker-6   Ready,SchedulingDisabled   worker   212d   v1.33.5
worker-7   Ready,SchedulingDisabled   worker   198d   v1.33.5
worker-8   Ready,SchedulingDisabled   worker   198d   v1.33.5
```

#### Undo it

```bash
oc adm uncordon worker-6
```

*Prints `node/worker-6 uncordoned`. The taint disappears and the scheduler starts using the node again.*

In the web console the same actions live under **Compute**, **Nodes**, then the action menu on a node: **Mark as unschedulable** and **Mark as schedulable**.

---

## 4. What Keeps Running on a Cordoned Node

This is the part beginners get wrong most often. After a cordon, the node is still very much alive.

- **Existing application pods:** keep running. Their Service endpoints stay in place, so they keep receiving traffic. If those pods are the problem, a cordon alone does not move them.
- **DaemonSet pods:** stay and can even be created fresh. The DaemonSet controller adds a toleration for the unschedulable taint, which is why node exporters, the SDN or OVN pods and log collectors keep working on cordoned nodes.
- **Static pods:** on control plane nodes, such as etcd and kube-apiserver, are started by the kubelet from files on disk and ignore scheduling completely.
- **New pods that tolerate everything:** can still land. A toleration with `operator: Exists` and no key matches every taint, including the unschedulable one.

That last point bit Saanvi's team later. Someone had copied this pattern into the checkout Deployment to make pods start on tainted infra nodes during an earlier outage:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      tolerations:
        - operator: Exists
      containers:
        - name: checkout
          image: quay.io/example/checkout:2.14.0
          ports:
            - containerPort: 8080
```

*A blanket toleration. These pods ignore cordons, so keep tolerations narrow and name the exact key you mean.*

When too many nodes are cordoned at once, new pods simply wait. The scheduler explains why in the pod events:

```bash
oc get events -n shop --field-selector reason=FailedScheduling
```

```plaintext
LAST SEEN   TYPE      REASON             OBJECT                         MESSAGE
2m          Warning   FailedScheduling   pod/checkout-7d9f6c5b8-x2kqp   0/12 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 3 node(s) were unschedulable, 6 Insufficient cpu. preemption: 0/12 nodes are available: 6 No preemption victims found for incoming pod, 6 Preemption is not helpful for scheduling.
```

> **Note**
> 
> Before cordoning, check that the remaining schedulable nodes can hold whatever will be rescheduled later. Cordoning 3 of 9 workers takes a third of your capacity out of the scheduler's hands.

---

## 5. Cordon With a Reason Attached

A cordoned node with no explanation is a mystery for the next engineer. Months later someone finds worker-6 still at `SchedulingDisabled` and nobody knows if it is safe to uncordon. A small script that always records why, who and when fixes that.

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: cordon.sh NODE REASON}"
reason="${2:?usage: cordon.sh NODE REASON}"

oc get node "$node" >/dev/null
oc adm cordon "$node"
oc annotate node "$node" --overwrite \
  ops.example.com/cordon-reason="$reason" \
  ops.example.com/cordon-by="$(oc whoami)" \
  ops.example.com/cordon-at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
oc get node "$node" -o custom-columns=NAME:.metadata.name,UNSCHEDULABLE:.spec.unschedulable,REASON:.metadata.annotations.ops\\.example\\.com/cordon-reason
```

*cordon.sh: checks the node exists, cordons it, then writes three annotations. Swap ops.example.com for your own domain.*

```bash
./cordon.sh worker-6 "NIC packet loss INC-4471"
```

```plaintext
node/worker-6 cordoned
node/worker-6 annotated
NAME       UNSCHEDULABLE   REASON
worker-6   true            NIC packet loss INC-4471
```

When the node is fixed, remove the annotations along with the cordon by running `oc annotate node worker-6 ops.example.com/cordon-reason-` (the trailing minus deletes a key) for each one, then `oc adm uncordon worker-6`.

---

## 6. Cordoning and the Machine Config Operator

OpenShift cordons nodes by itself more often than you do. Whenever a MachineConfig changes, or during a cluster update, the **Machine Config Operator** walks through each MachineConfigPool and, for each node, cordons it, drains it, applies the new config or OS image, reboots it and then uncordons it. You will see `SchedulingDisabled` on nodes during every update, and that is normal.

Two practical effects follow from this.

- **A manual cordon can be undone:** if a rollout reaches your node. The MCO marks the node schedulable when it finishes updating it. After every update, list cordoned nodes again and re-cordon any that still have an open problem.
- **A cordon that never clears is a signal:** If a node stays `SchedulingDisabled` long after an update, check `oc get mcp` and the machine-config-controller logs. Usually a drain is stuck on a PodDisruptionBudget.

| You see | Likely cause | What to check |
|---|---|---|
| One node SchedulingDisabled, no update running | Someone cordoned it by hand | Annotations, audit log for the patch, the team channel |
| Nodes going SchedulingDisabled one by one | MCO rollout in progress | oc get mcp and the UPDATING column |
| SchedulingDisabled for hours during an update | Drain blocked by a PDB | oc get pdb -A, ALLOWED DISRUPTIONS 0 |
| NotReady,SchedulingDisabled | Node went down while cordoned or mid reboot | oc describe node, kubelet status via oc debug |

---

## 7. Saanvi's Sale Night, Replayed Properly

Here is the same incident with the right order of actions. It takes about six minutes instead of forty.

![Safe cordon workflow in two rows. Top row from left to right: problem seen, packet loss on worker-6. Cordon, highlighted in yellow, to stop new pods. Annotate with the reason, owner and time. An arrow goes down to the second row: drain later in a calm window, highlighted in yellow. Fix the node, such as the NIC, disk or kernel. Finally, in black, uncordon and verify that pods land.](../images/openshift-node-cordoning/1796030359060-285137449.png)

*Cordon first to stop the damage spreading, then move the existing pods on your own terms.*

1. **Confirm the node:** `oc get pods -n shop -o wide | grep worker-6` shows the 5 checkout pods that are timing out.
2. **Cordon with a reason:** `./cordon.sh worker-6 "NIC packet loss INC-4471"`.
3. **Move only the hurting pods:** delete the 5 checkout pods on worker-6. Their replacements now land on healthy workers because worker-6 is out of the scheduler's list.
4. **Watch the numbers:** payment success climbs back to 98% within three minutes.
5. **Drain at 2 AM:** once traffic is low, `oc adm drain worker-6 --ignore-daemonsets --delete-emptydir-data` moves everything else.
6. **Fix and return:** the data centre team swaps the network card next morning, Saanvi runs a quick packet test, then `oc adm uncordon worker-6`.

> 💡 **What changed**
> 
> Saanvi used the same cluster and the same Deployment. The difference was stopping the scheduler from feeding the broken node before touching the pods. Deleting pods without a cordon only reshuffles the problem.

---

## 8. Common Myths

**✅ Pros**

- Reality: cordon only blocks new scheduling; running pods stay where they are.
- Reality: Services keep sending traffic to pods on a cordoned node.
- Reality: DaemonSet pods tolerate the unschedulable taint and keep running.
- Reality: OpenShift cordons and uncordons nodes itself during every MCO rollout.

**❌ Cons**

- Myth: cordoning a node moves its pods to other nodes.
- Myth: a cordoned node is removed from load balancing straight away.
- Myth: cordoning stops monitoring and networking pods on the node.
- Myth: a cordon you set by hand stays until you remove it, whatever happens.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting pods on a bad node without cordoning | Replacements land on the same node again | Cordon first, then delete or drain |
| Cordoning with a broad label selector | Half the cluster stops taking pods and new pods go Pending | Run with --dry-run=client and check the node list |
| Forgetting to uncordon after a fix | Capacity silently shrinks for weeks | Annotate the reason and review cordoned nodes daily |
| Giving apps a blanket Exists toleration | Pods ignore cordons and taints everywhere | Tolerate only the specific taint key you need |
| Treating cordon as a fix | The broken node still serves traffic | Follow with a drain and a real repair |

---

## 10. Interview Questions on This Topic

Cordoning comes up in OpenShift and Kubernetes admin interviews, usually tied to maintenance or incident questions.

| Question | What a strong answer includes |
|---|---|
| What does cordoning a node do? | Sets spec.unschedulable, adds the unschedulable NoSchedule taint, running pods stay |
| Cordon versus drain? | Drain cordons first, then evicts pods respecting PDBs; cordon evicts nothing |
| Why do DaemonSet pods stay on a cordoned node? | The DaemonSet controller adds a toleration for the unschedulable taint |
| A node shows SchedulingDisabled for hours. What do you check? | Annotations and audit log, MCP status, PDBs blocking a drain |
| How do you find all cordoned nodes? | oc get nodes --field-selector spec.unschedulable=true |

#### A weak answer and a strong one

> Cordon takes the node out of the cluster so you can do maintenance on it.

> Cordon marks the node unschedulable and adds the node.kubernetes.io/unschedulable NoSchedule taint, so the scheduler stops placing new pods there while existing pods keep running and serving. Drain is cordon plus PDB aware evictions. On a sale night I cordoned a worker with a faulty NIC first, so replacement pods stopped landing on it, then drained it once traffic dropped.

The strong answer names the exact mechanism, separates cordon from drain and shows the candidate knows when the order matters.

---

## 11. Try This Today

You can practise all of this for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local (free with a Red Hat developer account) and run `crc start`, or use kind or minikube with `kubectl`, where the cordon commands are the same.
- **Deploy something:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`.
- **Cordon and observe:** cordon the node, delete one web pod and watch the new one stay Pending on a single node cluster. Read the FailedScheduling event.
- **Check what survives:** list pods on the node with `-o wide` and confirm the old pods and DaemonSet pods are still Running.
- **Clean up:** uncordon, watch the Pending pod start, and write down the three outputs you saw.

---

## 12. Key Takeaways

- Cordoning sets spec.unschedulable and adds the unschedulable NoSchedule taint. Nothing is evicted.
- Running pods and their traffic continue on a cordoned node; DaemonSet and static pods stay too.
- Cordon first, then delete or drain, so replacement pods do not land back on a broken node.
- Annotate every manual cordon with a reason, an owner and a time.
- The MCO cordons, drains and uncordons nodes during updates, which can clear your manual cordon.
- Next up is **Cluster upgrades**, which shows how OpenShift moves a whole cluster to a new version, node by node, using the same cordon and drain steps.
