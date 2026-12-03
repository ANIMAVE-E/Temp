# Node maintenance

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-maintenance

Charvi was an SRE at an online grocery company in Hyderabad. The company ran its own OpenShift 4.18 cluster on six bare metal worker servers in a colocation data centre, because the order and inventory services needed low latency to the warehouse systems. One Monday the hardware monitoring flagged worker 5: its NVMe disk was reporting media errors. The vendor engineer would come on Tuesday at 11 AM to replace it.

On Tuesday Charvi simply powered worker 5 off from the server's management console when the engineer arrived. For the next five minutes OpenShift still thought the pods on worker 5 might come back, because that is the default wait before pods on an unreachable node are evicted. The Redis pod that held shopping carts was part of a StatefulSet, and it stayed stuck in Terminating, so no replacement started at all. For 18 minutes cart updates failed. To make it worse, a colleague had merged a MachineConfig change that morning, so the moment worker 5 came back after lunch, the Machine Config Operator drained and rebooted it again and then rolled through the other workers during the evening order peak. About 2,100 checkouts broke, and the team estimated ₹6.4 lakh in lost orders.

Nothing was wrong with the hardware plan. What was missing was a node maintenance plan. This lesson is that plan.

![Map of this topic. At the top is Node maintenance. Below it are six parts: what it means, planned work on one node. Picking the right tool, the MCO, a drain or a replacement. The manual runbook with oc adm and oc debug. The Maintenance Operator, one object from start to end. Pausing the pool to keep the MCO waiting. And interview questions, what they really ask.](../images/openshift-node-maintenance/1796030800023-367946293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Maintenance Means on OpenShift

> 💡 **In one line**
> 
> Node maintenance is planned work on a single node, such as a disk swap, firmware update or reboot, done by first moving workloads away safely, keeping automatic changes paused, doing the work, and then returning the node to service and checking it.

The key word is **planned**. A node that crashes is an incident; the cluster reacts after the damage. A node you take down for maintenance is a choice, so you can move its pods first, at a pace your apps can handle. Done properly, users never notice.

OpenShift adds one big difference compared to a plain Linux server. Worker and control plane nodes run **Red Hat Enterprise Linux CoreOS** (RHCOS), and the cluster owns their operating system. You do not run `dnf update` on a node or edit files in `/etc` by hand. OS updates, kernel arguments and config files arrive through the Machine Config Operator (MCO), which has its own built in drain and reboot cycle.

---

## 2. Pick the Right Tool for the Job

Most maintenance mistakes start with using the wrong tool. This table is the first thing to check.

| Kind of work | Right tool | Why |
|---|---|---|
| OS patches, kernel updates | A cluster upgrade through the MCO | RHCOS updates ship with the OpenShift release |
| Kernel arguments, files, chrony settings | A MachineConfig for the pool | The MCO drains and reboots each node for you |
| Disk, RAM or firmware work on bare metal | Cordon and drain, or a NodeMaintenance object | The node must be empty before power off |
| A sick cloud VM in a MachineSet | Delete the Machine | The MachineSet builds a clean replacement |
| A one off reboot to clear a problem | Drain, reboot, uncordon | Same safety, no config change needed |

![Decision flow for maintenance. At the top, a node needs work, shown in black. First question, in yellow: is it an OS or config change, such as patches, kernel arguments or files? If yes, use the MCO with a MachineConfig or an upgrade. If no, the next question, in yellow: is it a cloud MachineSet node, an AWS, Azure or GCP VM? If yes, delete the Machine and a fresh one replaces it. If no, it is a bare metal repair, shown in black: create a NodeMaintenance object first, then do the work.](../images/openshift-node-maintenance/1796030803680-775254340.png)

*Only bare metal repairs and one off reboots really need a manual maintenance runbook.*

On a cloud cluster, deleting a Machine is often the cleanest maintenance of all. The machine controller drains the node before it deletes the instance, and the MachineSet creates a new one from the same template:

```bash
oc get machines -n openshift-machine-api -o wide | grep worker-b
oc delete machine ocp-prod-7xk2p-worker-ap-south-1b-9fz4q -n openshift-machine-api
```

*The machine controller cordons and drains the node first, then removes the VM. A replacement joins in roughly 5 to 10 minutes on AWS.*

---

## 3. The Maintenance Lifecycle

Whatever the work is, a safe maintenance follows the same six steps.

![Maintenance lifecycle in two rows. Top row: check health, meaning capacity, PDBs and the pool. Pause the pool so there are no surprise reboots. Cordon and drain so pods move away, shown in yellow. Bottom row: do the work, such as a disk swap, firmware or a reboot, shown in yellow. The node is Ready, then uncordon it. Finally unpause the pool and verify that the pool is Updated and apps are fine, shown in black.](../images/openshift-node-maintenance/1796030801954-357757303.png)

*Check, pause, drain, work, return, verify. Skipping any one of them is how incidents start.*

- **Check:** can the other nodes absorb this node's pods, and does any PDB already allow zero disruptions?
- **Pause:** stop the MCO from rolling a config change through the pool while a node is down.
- **Drain:** cordon the node and evict its pods, with a timeout.
- **Work:** power off, swap the part, update firmware, or just reboot.
- **Return:** wait for `Ready`, then uncordon.
- **Verify:** unpause the pool, confirm it catches up, and watch app dashboards.

---

## 4. The Manual Runbook With oc

The outputs below are from an OpenShift 4.18 bare metal cluster; your names and numbers will differ.

#### Check before you start

```bash
oc adm top nodes
oc get mcp
oc get pdb -A | awk 'NR==1 || $5==0'
```

*Spare CPU and memory, pool state, and any PDB that allows zero disruptions right now.*

```plaintext
NAME                    CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
worker-1.ocp.internal   5210m        16%    41208Mi         32%
worker-2.ocp.internal   6034m        18%    44873Mi         35%
worker-5.ocp.internal   4877m        15%    38114Mi         29%
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-0b6f2e81c4d97a35e1f08c2b9d4a7e63   True      False      False      3              3                   3                     0                      301d
worker   rendered-worker-91c7d3a0b5e24f68a1d9c0e7b3f2a456   True      False      False      6              6                   6                     0                      301d
NAMESPACE   NAME          MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
```

Only the header line came back for the PDB check, which is what you want. The worker pool is Updated, so no rollout is in progress.

#### Start and end the maintenance

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: maint.sh NODE_NAME start|end}"
action="${2:?usage: maint.sh NODE_NAME start|end}"

case "${action}" in
  start)
    oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'
    oc adm drain "${node}" --ignore-daemonsets --delete-emptydir-data --timeout=20m
    oc debug "node/${node}" -- chroot /host systemctl poweroff || true
    ;;
  end)
    oc wait --for=condition=Ready "node/${node}" --timeout=30m
    oc adm uncordon "${node}"
    oc patch mcp worker --type merge -p '{"spec":{"paused":false}}'
    oc get mcp worker
    ;;
  *)
    echo "action must be start or end" >&2
    exit 1
    ;;
esac
```

*maint.sh: start pauses the worker pool, drains the node and powers it off; end waits for Ready, uncordons and unpauses.*

Use `oc debug node/NAME` with `chroot /host` instead of SSH. It starts a privileged pod on the node and gives you a shell on the real host file system. On RHCOS this is the supported way in, and every session shows up in the cluster audit log.

```bash
oc debug node/worker-5.ocp.internal -- chroot /host journalctl -k --since "1 hour ago" | grep -i nvme | tail -2
```

```plaintext
Starting pod/worker-5ocpinternal-debug-8kq2m ...
To use host binaries, run `chroot /host`
Nov 24 10:12:41 worker-5 kernel: nvme nvme0: I/O 412 QID 7 timeout, aborting
Nov 24 10:12:41 worker-5 kernel: critical medium error, dev nvme0n1, sector 18731264 op 0x0:(READ)
Removing debug pod ...
```

---

## 5. The Node Maintenance Operator

Typing the same commands every time invites mistakes. The **Node Maintenance Operator**, installed from OperatorHub as part of Red Hat's workload availability operators, turns maintenance into one object. Create it, and the operator cordons the node and drains it. Delete it, and the node is uncordoned.

```yaml
apiVersion: nodemaintenance.medik8s.io/v1beta1
kind: NodeMaintenance
metadata:
  name: worker-5-disk-swap
spec:
  nodeName: worker-5.ocp.internal
  reason: "Replace failing NVMe disk, ticket INFRA-2291"
```

*A NodeMaintenance object is cluster scoped. The reason field shows up for anyone who checks why the node is empty.*

```bash
oc apply -f worker-5-disk-swap.yaml
oc get nodemaintenance worker-5-disk-swap -o jsonpath='{.status.phase}{"\n"}'
oc get node worker-5.ocp.internal
```

```plaintext
nodemaintenance.nodemaintenance.medik8s.io/worker-5-disk-swap created
Succeeded
NAME                    STATUS                     ROLES    AGE    VERSION
worker-5.ocp.internal   Ready,SchedulingDisabled   worker   301d   v1.31.6
```

When the work is done and the node is back, `oc delete nodemaintenance worker-5-disk-swap` ends the maintenance. The benefit is visibility: anyone can run `oc get nodemaintenance` and see which nodes are under work, and why, instead of guessing from a cordon.

---

## 6. Keeping the MCO Out of Your Way

Charvi's second problem was the MCO starting a rollout right on top of the maintenance. A MachineConfigPool can be paused so it accepts new configs but does not apply them:

```bash
oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'
oc get mcp worker -o jsonpath='{.spec.paused}{"\n"}'
```

```plaintext
machineconfigpool.machineconfiguration.openshift.io/worker patched
true
```

> **Note**
> 
> Pause only for the length of the maintenance. A paused pool also holds back certificate updates that must reach the nodes, and Red Hat advises against long pauses. Unpause as the last step and check that UPDATED becomes True.

Pausing also makes your intent clear to everyone: any MachineConfig merged during the window waits, and rolls out after you unpause, when you are ready to watch it.

---

## 7. Charvi's Disk Swap, Replayed Properly

Three weeks later worker 3 needed a firmware update. This time Charvi wrote the plan in the change ticket the day before.

1. **Check:** `oc adm top nodes` showed about 20% CPU used on the other workers, and no PDB had zero allowed disruptions.
2. **Fix the cart cache first:** the Redis StatefulSet already had 3 replicas, and its PDB used `maxUnavailable: 1`.
3. **Pause:** the worker pool was paused and the team channel told not to merge MachineConfigs until noon.
4. **Start maintenance:** a NodeMaintenance object drained worker 3 in 2 minutes 40 seconds.
5. **Work:** the vendor updated the firmware and rebooted the server.
6. **Return and verify:** deleting the object uncordoned the node, the pool was unpaused and showed Updated, and the checkout error rate stayed at zero.

> 💡 **What changed**
> 
> The hardware work was identical. What changed was the order: pods moved before the power went off, the MCO was told to wait, and the end of maintenance was a clear step instead of a forgotten cordon.

---

## 8. Common Myths

**✅ Pros**

- Reality: RHCOS nodes get OS updates through the MCO and cluster upgrades.
- Reality: pods on a powered off node wait about 5 minutes, and StatefulSet pods may wait until someone acts.
- Reality: on cloud clusters, replacing a Machine is often faster and cleaner than repairing it.
- Reality: oc debug node is the supported, audited way onto a node.

**❌ Cons**

- Myth: patch OpenShift nodes with dnf like any RHEL server.
- Myth: just power the node off, Kubernetes moves the pods at once.
- Myth: every broken node must be fixed in place.
- Myth: you need SSH keys on every node for maintenance.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Powering off without draining | Pods wait about 5 minutes; StatefulSet pods can hang | Drain first, then power off |
| Editing files on the node by hand | The MCO marks the node Degraded or overwrites the change | Ship changes as MachineConfigs |
| Leaving the pool unpaused | A rollout reboots nodes in the middle of your window | Pause, and unpause as the last step |
| Forgetting to uncordon | The node sits empty and capacity shrinks quietly | End every runbook with uncordon and a check |
| Pausing the pool for weeks | Config and certificate updates pile up | Pause only for the window |

---

## 10. Interview Questions on This Topic

Expect at least one maintenance scenario in an OpenShift admin interview.

| Question | What a strong answer includes |
|---|---|
| How do you patch the OS on OpenShift nodes? | RHCOS updates come with cluster upgrades through the MCO, not dnf |
| Walk me through replacing a disk on a worker | Check capacity and PDBs, pause pool, drain, power off, work, uncordon, unpause |
| Why pause a MachineConfigPool? | So the MCO does not drain and reboot another node during your work |
| How do you get a shell on a node? | oc debug node/NAME then chroot /host; audited, no SSH needed |
| Repair or replace a cloud node? | Delete the Machine; the MachineSet builds a fresh node after a drain |

#### A weak answer and a strong one

> I would SSH into the node, run the updates, and reboot it. Kubernetes moves the pods automatically.

> On OpenShift the OS comes from the MCO, so OS patches are a cluster upgrade. For hardware work I check spare capacity and PDBs, pause the worker pool, then create a NodeMaintenance object or drain with a timeout. After the work I wait for Ready, uncordon, unpause the pool and watch the app metrics. On cloud nodes I usually delete the Machine and let the MachineSet replace it.

The strong answer knows who owns the OS, keeps the MCO in mind, and has a clear start and end to the maintenance.

---

## 11. Try This Today

Practise the full cycle for free in about 30 minutes.

- **Get a cluster:** create a kind cluster with one control plane and two workers, or use OpenShift Local with `crc start` to practise the `oc debug node` and MachineConfigPool commands.
- **Run a workload:** deploy an app with 3 replicas and a PDB with `maxUnavailable: 1`.
- **Do a maintenance:** drain one worker with a timeout, restart its container with `docker restart` on kind to act as a reboot, wait for Ready, then uncordon.
- **Write it down:** turn the steps into your own runbook with a check at the start and a verify at the end.

---

## 12. Key Takeaways

- Node maintenance is planned: move pods first, then do the work, then return the node and verify.
- On RHCOS the MCO owns the OS, so patches and config changes go through MachineConfigs and upgrades.
- Pause the MachineConfigPool during manual work and unpause it as the last step.
- The Node Maintenance Operator makes start and end of maintenance one visible object.
- On cloud clusters, deleting a Machine is often the cleanest maintenance.
- Next up is **Node draining**, which goes deep into how evictions, PodDisruptionBudgets and drain flags really work.
