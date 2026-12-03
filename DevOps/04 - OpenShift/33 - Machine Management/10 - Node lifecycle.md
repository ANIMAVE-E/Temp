# Node lifecycle

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-lifecycle

Yuvan worked as an SRE at a health tech company in Chennai that ran its appointment booking platform on OpenShift 4.16, installed on VMware vSphere in the company's own data centre. There were three control plane nodes and eight workers. One Wednesday at 11 AM a teammate applied a small MachineConfig to change the NTP servers on every worker. The worker pool started updating, as expected.

By 2 PM the pool still showed *Updating*. One worker had been cordoned for almost three hours and would not move on. Yuvan did not know what stage the node was in, so Yuvan rebooted the VM from vCenter to "unstick" it. That killed one of the two pods of the patient records API without warning, and booking was down for 12 minutes for about 8,000 users. The node was simply waiting on a drain. Knowing the life stages of a node would have shown that in two minutes.

![Map of this topic. At the top is Node lifecycle. Below it are six parts in two rows of three. First row: birth of a node, Machine, ignition and CSRs. Staying alive, leases and conditions. Maintenance, cordon and uncordon. Second row: updates by the Machine Config Operator, cordon, drain and reboot. Yuvan's stuck pool, a drain that never ended. And interview questions, what they really ask.](../images/openshift-node-lifecycle/1796030067198-321426713.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Node Lifecycle Is

> 💡 **In one line**
> 
> The node lifecycle in OpenShift is the sequence every node goes through: a Machine is provisioned, RHCOS boots and joins the cluster, the node stays Ready by reporting health, it is cordoned, drained and rebooted for updates and maintenance, and finally it is drained and removed when its Machine is deleted.

A node is never just "up" or "down". At any moment it is in one of several stages, and each stage has its own signals. Two controllers own most of the journey. The **Machine API** owns the VM: creating it and deleting it. The **Machine Config Operator** (MCO) owns the operating system: its first configuration and every update after that. The kubelet on the node ties both to the Kubernetes API.

> Before you touch a node, find out which stage it is in. The stage tells you who is in charge.

---

## 2. The Stages at a Glance

| Stage | What you see | Who is in charge |
|---|---|---|
| Provisioning | Machine phase Provisioning, then Provisioned | Machine API and the cloud or vSphere |
| Joining | Pending CSRs, then a NotReady node | Kubelet, machine approver, network operator |
| Running | Node Ready, Machine phase Running | Kubelet reporting through leases |
| Updating | SchedulingDisabled, MCO state Working | Machine Config Daemon on the node |
| Maintenance | SchedulingDisabled, set by a person | You, until you uncordon |
| Unhealthy | NotReady or Unknown, taints added | Node controller, MachineHealthCheck if set |
| Removal | Machine phase Deleting, then gone | Machine API and the MachineSet |

---

## 3. Birth: How a Node Joins

When a MachineSet creates a Machine, the provider builds a VM with a small *pointer* ignition config. On first boot, RHCOS uses it to fetch the full configuration from the Machine Config Server on port 22623, at a path like `/config/worker`. That full config writes files, systemd units and the kubelet setup before the kubelet ever starts.

![How a node joins, in two rows. First row: the Machine is provisioned and the VM is created by the cloud or vSphere. RHCOS boots and fetches its ignition config from port 22623, in yellow. The kubelet starts and sends certificate signing requests. Second row: the CSRs are approved and the Node is registered, in yellow. The node is NotReady while the network starts. Finally it becomes Ready and pods can schedule, shown as the outcome.](../images/openshift-node-lifecycle/1796030071082-161169435.png)

*A node is born NotReady. Ready comes only after the network on it is up.*

- **Two CSRs:** the kubelet first requests a client certificate to talk to the API server, then a serving certificate for its own endpoint. For Machine API nodes, the cluster machine approver checks them against the Machine and approves them.
- **NotReady at first:** the Node object exists before the pod network on it is working. OVN-Kubernetes pods start on the node, and once the network is configured the kubelet reports Ready.
- **Machine Running:** the Machine moves to Running once it is linked to its Node.

```bash
oc get csr --sort-by=.metadata.creationTimestamp | tail -2
oc get nodes -l node-role.kubernetes.io/worker -w
```

*Watch a new worker arrive. Output from Yuvan's vSphere cluster; your names will differ.*

```plaintext
csr-6m2kq   2m10s   kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>   Approved,Issued
csr-r9xtd   1m32s   kubernetes.io/kubelet-serving                 system:node:chn-ocp-r8t2m-worker-0-6hvbz                                    <none>   Approved,Issued
NAME                           STATUS     ROLES    AGE   VERSION
chn-ocp-r8t2m-worker-0-6hvbz   NotReady   worker   58s   v1.29.8+f10c92d
chn-ocp-r8t2m-worker-0-6hvbz   Ready      worker   2m4s  v1.29.8+f10c92d
```

---

## 4. Staying Alive: Leases and Conditions

A running node proves it is alive in two ways. Every few seconds the kubelet renews a Lease object named after the node in the `kube-node-lease` namespace. Less often, it updates the node's status with a set of conditions.

```bash
oc get lease chn-ocp-r8t2m-worker-0-6hvbz -n kube-node-lease -o jsonpath='{.spec.renewTime}{"\n"}'
oc get node chn-ocp-r8t2m-worker-0-6hvbz -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

```plaintext
2026-11-30T05:12:41.318402Z
MemoryPressure	False	KubeletHasSufficientMemory
DiskPressure	False	KubeletHasNoDiskPressure
PIDPressure	False	KubeletHasSufficientPID
Ready	True	KubeletReady
```

- **Ready True:** the kubelet is healthy and posting status.
- **Ready False:** the kubelet is talking, but something is wrong, for example the container runtime or network.
- **Ready Unknown:** the lease stopped being renewed. The control plane cannot reach the kubelet at all.
- **Pressure conditions:** MemoryPressure, DiskPressure and PIDPressure turn True before the kubelet starts evicting pods to protect the node.

> **Note**
> 
> When a node goes NotReady or Unknown, it gets a NoExecute taint. Pods tolerate that taint for 300 seconds by default, then they are evicted and recreated on other nodes.

---

## 5. Planned Maintenance: Cordon, Drain, Uncordon

When you need a node quiet, for example to check a disk on vSphere, you walk it through three steps yourself.

```bash
oc adm cordon chn-ocp-r8t2m-worker-0-6hvbz
oc adm drain chn-ocp-r8t2m-worker-0-6hvbz --ignore-daemonsets --delete-emptydir-data --timeout=15m
oc adm uncordon chn-ocp-r8t2m-worker-0-6hvbz
```

- **cordon:** marks the node unschedulable. Running pods stay; new ones go elsewhere. `oc get nodes` shows *Ready,SchedulingDisabled*.
- **drain:** evicts pods through the eviction API so PodDisruptionBudgets are respected. DaemonSet pods are skipped.
- **uncordon:** makes the node schedulable again. Existing pods do not move back on their own; new pods will land there.

---

## 6. Updates: The Machine Config Operator Cycle

Every change to a node's operating system, from an NTP server to a cluster upgrade, flows through the MCO. You change a MachineConfig, the MCO renders a new combined config for the pool, and the Machine Config Daemon on each node applies it. By default only one node per pool updates at a time, set by `maxUnavailable`.

![The update cycle for one node, in two rows. First row: a new rendered config arrives and the pool picks a node, in yellow. The node is cordoned so no new pods arrive. The node is drained with PodDisruptionBudgets respected, in yellow. Second row: the daemon applies files, OS changes and kubelet settings, and reboots. The node state becomes Done because its config matches. The node is uncordoned and the next node starts, shown as the outcome.](../images/openshift-node-lifecycle/1796030072580-340641638.png)

*Each node in a pool goes through this loop, one at a time by default.*

```bash
oc get mcp
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-7c1b2e0f4b5a6d8e9f0a1b2c3d4e5f60   True      False      False      3              3                   3                     0                      412d
worker   rendered-worker-1f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c   False     True       False      8              5                   5                     0                      412d
```

*During Yuvan's change: 5 of 8 workers updated, the pool still Updating.*

```bash
oc get node chn-ocp-r8t2m-worker-0-k2w9p -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/state}{"\n"}'
```

```plaintext
Working
```

Each node carries three MCO annotations: `currentConfig`, `desiredConfig` and `state`. When state is *Working* and the node is cordoned, the daemon is draining or applying. *Done* means the node matches its desired config. *Degraded* means it failed and needs you.

---

## 7. Yuvan's Stuck Pool, Read Properly

The right move at 2 PM was to ask the daemon on that node what it was waiting for. Its logs say exactly why a drain is not finishing.

```bash
oc get pods -n openshift-machine-config-operator -l k8s-app=machine-config-daemon --field-selector spec.nodeName=chn-ocp-r8t2m-worker-0-k2w9p -o name
oc logs -n openshift-machine-config-operator machine-config-daemon-x7lq4 -c machine-config-daemon --since=10m | tail -2
```

```plaintext
pod/machine-config-daemon-x7lq4
I1130 08:31:02.418331    4421 drain.go:144] evicting pod records/records-api-5f8c9d7b6-2xkqp
E1130 08:31:02.425917    4421 drain.go:144] error when evicting pods/"records-api-5f8c9d7b6-2xkqp" -n "records" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

1. **Find the stage:** `oc get mcp` shows the pool Updating; the node annotation shows state Working; the node is SchedulingDisabled. It is in the drain step.
2. **Read the daemon:** its log names the pod and the reason, a PodDisruptionBudget.
3. **Check the budget:** `oc get pdb -n records` showed minAvailable 2 for a Deployment with 2 replicas, so zero disruptions were ever allowed.
4. **Fix the cause:** scale the Deployment to 3 replicas so one pod can move while two stay up.
5. **Let it finish:** the drain completed in a minute, the node rebooted, reported Done and was uncordoned, and the pool moved on.

> 💡 **What changed**
> 
> No reboot from vCenter, no outage. Yuvan learnt that a cordoned node in an updating pool is not stuck, it is waiting, and the wait always has a reason in the daemon log. The team also added a check in CI that rejects any PodDisruptionBudget allowing zero disruptions.

If you ever need to stop updates during a busy period, you can pause a pool with `oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'`. Do not leave it paused for long, because certificate rotations are delivered through the same pool.

---

## 8. Common Myths

**✅ Pros**

- Reality: a node stays NotReady until its network is up, even after it has registered.
- Reality: a cordoned node in an updating pool is usually waiting on a drain, and the daemon log says why.
- Reality: OS changes go through MachineConfigs and the MCO, which reboots nodes one at a time by default.
- Reality: uncordon allows new pods only; existing pods do not move back by themselves.

**❌ Cons**

- Myth: a node is ready the moment it appears in oc get nodes.
- Myth: if a node is cordoned for hours, rebooting it is the fix.
- Myth: you update RHCOS nodes by SSH and package installs.
- Myth: uncordon moves the old pods back to the node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting a cordoned node from the hypervisor | Pods die without a graceful drain | Read the MCO state and daemon log first |
| PDB that allows zero disruptions | Drains and pool updates hang forever | Keep replicas above minAvailable |
| Editing files on a node over SSH | MCO marks the node Degraded on config drift | Change it with a MachineConfig |
| Leaving a pool paused for weeks | Updates and certificate rotations pile up | Pause briefly and unpause after the busy window |
| Forgetting uncordon after maintenance | Node sits empty and capacity is lost | Make uncordon the last step of every runbook |
| Treating Unknown like False | You debug the runtime when the node is unreachable | Unknown means check network and the VM first |

---

## 10. Interview Questions on This Topic

Lifecycle questions usually arrive as scenarios: a node that will not join, a pool that will not finish, a node that went Unknown.

| Question | What a strong answer includes |
|---|---|
| How does a new node join an OpenShift cluster? | Pointer ignition, Machine Config Server on 22623, kubelet CSRs, approval, NotReady then Ready |
| How does the control plane know a node is alive? | Lease renewals in kube-node-lease plus node conditions |
| Ready False vs Unknown? | False means kubelet reports a problem; Unknown means no heartbeat at all |
| How are OS updates applied? | MachineConfig, rendered config per pool, daemon cordons, drains, applies, reboots |
| A worker pool is stuck Updating. What do you do? | Find the Working node, read the daemon log, fix the PDB or pod blocking the drain |

#### A weak answer and a strong one

> Nodes are added, they run pods, and when they have problems we restart them.

> A Machine is provisioned, RHCOS fetches its ignition from the Machine Config Server on 22623, and the kubelet joins through two CSRs. It turns Ready once the network is up and stays healthy by renewing its lease. Updates come from the MCO, which cordons, drains, applies and reboots one node at a time. Removal is a Machine deletion. When a pool once hung for three hours, the daemon log showed a PDB blocking the drain, and scaling the app fixed it without a reboot.

The strong answer walks the stages in order, names the component in charge of each one, and finishes with a real debugging story.

---

## 11. Try This Today

OpenShift Local is free and has a real node, kubelet, MCO and pools. Give yourself 30 minutes.

- **Start it:** run `crc setup` and `crc start` after installing OpenShift Local with a free Red Hat developer account.
- **Read the heartbeat:** run `oc get lease -n kube-node-lease` twice, a minute apart, and compare the renew time with `-o yaml`.
- **Read the conditions:** run the jsonpath command from section 4 against your node.
- **Read the MCO:** run `oc get mcp` and print the node's `currentConfig`, `desiredConfig` and `state` annotations.
- **Cordon and back:** run `oc adm cordon` on the node, see SchedulingDisabled, then `oc adm uncordon`.

---

## 12. Key Takeaways

- Every node moves through provisioning, joining, running, updating or maintenance, and removal.
- New nodes fetch ignition from the Machine Config Server on port 22623 and join through two kubelet CSRs.
- Leases in kube-node-lease and node conditions tell the control plane a node is alive and healthy.
- The MCO updates one node per pool at a time: cordon, drain, apply, reboot, Done, uncordon.
- A node that looks stuck is usually waiting on a drain; the machine config daemon log names the blocker.
- Next up is **OpenShift release channels**, which explains how stable, fast, candidate and eus channels decide which updates your cluster is offered.
