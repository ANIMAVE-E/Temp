# Node NotReady

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-notready

Kartik ran the OpenShift platform for an online fashion retailer in Gurugram. The cluster on AWS had 3 control plane nodes and 8 workers, and on the first night of the winter sale it was taking about 1,800 orders a minute. At 11:04 PM the alerts started: two workers had gone **NotReady**. Five minutes later the pods on them were evicted and squeezed onto the remaining six workers. At 11:16 PM a third worker went NotReady too.

For 35 minutes checkout errors rose and fell like a wave. Kartik tried `oc debug node` on the first broken worker and it just hung. The cause, found much later, was a reporting workload with no memory limit that ate every last MiB on the node until the kubelet itself stopped answering. Each eviction carried the same pod to a fresh node. This lesson is about reading a NotReady node quickly and making sure one bad pod cannot take out three servers.

![Map of this topic. A black header node says Node NotReady and points to six parts. What NotReady means, False versus Unknown. Common causes, kubelet, CRI-O and network. How health is reported, leases and the controller. Pods and self healing, eviction and health checks. Getting onto the node, oc debug and journal. Interview questions, what they really ask.](../images/openshift-node-notready/1796029166289-397948437.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What NotReady Really Means

> 💡 **In one line**
> 
> A node is NotReady when its Ready condition is not True, either because the kubelet itself reports a problem (False) or because the kubelet has stopped reporting at all (Unknown), and OpenShift then stops scheduling new pods there and later evicts the pods it had.

Every node carries a list of **conditions**: `Ready`, `MemoryPressure`, `DiskPressure`, `PIDPressure` and a few more. `oc get nodes` shows *NotReady* for two quite different situations:

- **Ready is False:** the kubelet is alive and talking, but says something is wrong, for example the container runtime or the network plugin is not ready. The message usually names the problem.
- **Ready is Unknown:** the kubelet has gone silent. The node may be powered off, cut off from the network, frozen by memory starvation, or the kubelet process may have died. The message is *Kubelet stopped posting node status*.

Kartik's nodes were in the second state, which is the harder one, because the node cannot tell you anything about itself.

---

## 2. How Node Health Is Reported

Node health is a heartbeat system. The kubelet on each node keeps renewing a small **Lease** object in the `kube-node-lease` namespace, by default every 10 seconds, and also posts fuller node status when something changes. The node lifecycle controller, part of the kube controller manager, watches those leases.

![Node heartbeat flow in two rows, left to right. Top row: the kubelet renews its Lease often. The API server stores the Lease and node status. The node controller, highlighted in yellow, watches every Lease. Bottom row: if there is no renewal in time, highlighted in yellow, the grace period runs out. Ready becomes Unknown and the unreachable taint is added. Finally, in black, pods are evicted after 300 seconds.](../images/openshift-node-notready/1796029167143-438197765.png)

*A missed heartbeat turns into a taint, and the taint turns into evictions.*

- **Grace period:** if no renewal arrives within the node monitor grace period, under a minute by default, the controller sets Ready to Unknown.
- **Taints:** the controller adds `node.kubernetes.io/unreachable` (for Unknown) or `node.kubernetes.io/not-ready` (for False) with the `NoSchedule` and `NoExecute` effects.
- **Eviction:** pods get a default toleration of 300 seconds for these taints. After five minutes they are deleted from the node and their controllers create replacements elsewhere.

That five minute timer explains Kartik's wave: the bad job was evicted along with everything else and landed on a healthy worker, which then starved in turn.

---

## 3. First Look and Getting onto the Node

Start with the node list and the conditions. The outputs below are from an OpenShift 4 cluster on AWS during the sale night; your names and versions will differ.

```bash
oc get nodes
oc describe node ip-10-0-161-48.ap-south-1.compute.internal | grep -E -A 6 '^Conditions:'
```

```plaintext
NAME                                         STATUS     ROLES                  AGE   VERSION
ip-10-0-133-12.ap-south-1.compute.internal   Ready      control-plane,master   94d   v1.33.5
ip-10-0-148-77.ap-south-1.compute.internal   Ready      worker                 94d   v1.33.5
ip-10-0-161-48.ap-south-1.compute.internal   NotReady   worker                 94d   v1.33.5
ip-10-0-172-09.ap-south-1.compute.internal   NotReady   worker                 94d   v1.33.5

Conditions:
  Type             Status    LastHeartbeatTime                 LastTransitionTime                Reason              Message
  ----             ------    -----------------                 ------------------                ------              -------
  MemoryPressure   Unknown   Sat, 28 Nov 2026 23:03:58 +0530   Sat, 28 Nov 2026 23:04:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  DiskPressure     Unknown   Sat, 28 Nov 2026 23:03:58 +0530   Sat, 28 Nov 2026 23:04:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  PIDPressure      Unknown   Sat, 28 Nov 2026 23:03:58 +0530   Sat, 28 Nov 2026 23:04:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  Ready            Unknown   Sat, 28 Nov 2026 23:03:58 +0530   Sat, 28 Nov 2026 23:04:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
```

Unknown everywhere means the kubelet is silent. Next, try to get inside. `oc debug node` starts a privileged pod on that node and needs a working kubelet, so it only helps when Ready is False or the node has just recovered.

```bash
oc debug node/ip-10-0-161-48.ap-south-1.compute.internal -- chroot /host systemctl is-active kubelet crio
oc debug node/ip-10-0-161-48.ap-south-1.compute.internal -- chroot /host journalctl -k -b -1 --no-pager -g 'Out of memory'
```

*The second command reads kernel messages from the previous boot after the node was rebooted.*

```plaintext
Starting pod/ip-10-0-161-48ap-south-1computeinternal-debug-7kq2x ...
active
active

Starting pod/ip-10-0-161-48ap-south-1computeinternal-debug-m4z9c ...
Nov 28 23:09:41 ip-10-0-161-48 kernel: Out of memory: Killed process 48211 (python3) total-vm:15422104kB, anon-rss:14873120kB, file-rss:0kB, shmem-rss:0kB, UID:1000700000 pgtables:29240kB oom_score_adj:1000
```

The kernel only killed the process at 23:09, six minutes after the last heartbeat, because the node had been thrashing for memory. By then the eviction timer had already started. The `oom_score_adj:1000` value marks a BestEffort pod, the first choice for the OOM killer.

If `oc debug` hangs, the node is unreachable from the cluster. Then check from the outside: `oc get machines -n openshift-machine-api -o wide` shows whether the cloud instance still exists, the EC2 console's instance screenshot or serial console shows a frozen or rebooting system, and on bare metal the BMC console does the same job. SSH as the `core` user is the last resort and is usually reserved for exactly this case.

---

## 4. Common Causes and What They Look Like

| What you see | Likely cause | Fix |
|---|---|---|
| Ready Unknown, oc debug hangs | Node frozen, powered off or cut off from the network | Console check, reboot, or delete the Machine |
| Ready False, container runtime is down | CRI-O stopped or crashed | `systemctl restart crio` and read its journal |
| Ready False, NetworkPluginNotReady | OVN-Kubernetes pod on that node is not running | Check pods in `openshift-ovn-kubernetes` on that node |
| NotReady after a long shutdown, many Pending CSRs | Kubelet certificates need approval | `oc get csr`, then `oc adm certificate approve` |
| NotReady,SchedulingDisabled for a few minutes | Machine Config Operator is updating and rebooting it | Normal; watch `oc get mcp` |
| Kernel OOM lines in the journal | Pods without limits starved the node | Limits, LimitRange, reserved system memory |

The certificate case deserves a note. A cluster that was shut down for a long time can come back with kubelets whose client certificates need renewing, and their signing requests wait as *Pending*. Check each request before approving it, because approving blindly could let an unknown machine join the cluster.

```bash
oc get csr | grep Pending
oc adm certificate approve csr-8v2kd csr-q7lmx
```

---

## 5. What Happens to the Pods

A NotReady node does not touch its pods directly. The control plane only changes its own records, and that has side effects you must know on call.

- **Deployments:** replacement pods appear on healthy nodes after the 300 second toleration ends. The old pods show *Terminating* until the node returns or is removed.
- **StatefulSets:** the controller will not start a second copy of `db-0` while the first might still be running, so the pod waits. This protects your data.
- **ReadWriteOnce volumes:** a disk still attached to the dead node can block the new pod with a *Multi-Attach* error until the node is confirmed gone.
- **DaemonSets:** their pods tolerate these taints and are not moved; they come back with the node.

When you need to take a recovered node out of service on purpose, cordon and drain it so pods leave cleanly:

```bash
oc adm cordon ip-10-0-161-48.ap-south-1.compute.internal
oc adm drain ip-10-0-161-48.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data --timeout=10m
```

> **Note**
> 
> Never force delete StatefulSet pods on an unreachable node just to make the replacement start faster. If the old node is still running the pod, you get two writers on the same data. Confirm the node is really down or deleted first.

---

## 6. Self Healing with MachineHealthCheck

On clusters with Machine API support, such as AWS, Azure, GCP and vSphere installs, OpenShift can replace broken workers by itself. A **MachineHealthCheck** watches node conditions and deletes the Machine behind an unhealthy node, and the MachineSet creates a fresh one.

```yaml
apiVersion: machine.openshift.io/v1beta1
kind: MachineHealthCheck
metadata:
  name: worker-health
  namespace: openshift-machine-api
spec:
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-machine-role: worker
  unhealthyConditions:
    - type: Ready
      status: "False"
      timeout: 300s
    - type: Ready
      status: Unknown
      timeout: 300s
  maxUnhealthy: 40%
  nodeStartupTimeout: 10m
```

*Any worker that stays NotReady or Unknown for 5 minutes is replaced, but never more than 40% of matching machines at once.*

`maxUnhealthy` is the safety catch. If a network outage makes half the workers look dead, the check stops remediating instead of deleting healthy machines. Kartik also added reserved memory for system services, so the kubelet and CRI-O keep enough RAM even when pods misbehave:

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-auto-reserved
spec:
  autoSizingReserved: true
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
```

*Lets OpenShift size system reserved CPU and memory from the node's capacity. Check first whether your cluster already enables it.*

Applying a KubeletConfig makes the Machine Config Operator roll the change across the worker pool, rebooting nodes one at a time, so do it in a quiet window.

---

## 7. Kartik's Night, Replayed Properly

Here is the same sale night handled with the right order of steps.

![Triage decision tree. A black start node says node NotReady, read conditions and taints. It leads to a yellow question: does oc debug node work? If yes, check from inside: kubelet, CRI-O and journal, then a yellow node: fix the cause, whether service, CSRs, memory or disk. If no, the node is unreachable: use the console, reboot or replace. That leads to a black node: delete the Machine and the MachineSet builds a new one.](../images/openshift-node-notready/1796029167944-247922797.png)

*Whether you can reach the node decides the whole path.*

1. **Spot the pattern:** `oc get nodes` shows two workers NotReady with Ready Unknown.
2. **Stop the spread:** `oc get pods -A -o wide --field-selector spec.nodeName=ip-10-0-161-48.ap-south-1.compute.internal` lists the pods that were on the node, and the reporting pod stands out with no limits.
3. **Contain the culprit:** scale the reporting Deployment to zero before eviction carries it to another worker.
4. **Recover the nodes:** reboot the frozen instances from the console, or delete their Machines so fresh ones join.
5. **Confirm the cause:** the previous boot's kernel log shows the OOM kill of the python3 process with `oom_score_adj:1000`, the BestEffort score.
6. **Prevent a repeat:** a LimitRange with default memory limits in the reporting project, reserved system memory, and a MachineHealthCheck.

> 💡 **What changed**
> 
> The next sale weekend the same report ran with a 4Gi limit. It was OOMKilled once inside its own container, the alert fired, and every worker stayed Ready. One pod failed instead of three servers.

---

## 8. Common Myths

**✅ Pros**

- Reality: NotReady covers two states, kubelet reporting a problem and kubelet silent.
- Reality: pods on a NotReady node are only replaced after the toleration, five minutes by default.
- Reality: oc debug node needs a working kubelet, so it fails on an unreachable node.
- Reality: a short NotReady,SchedulingDisabled during an MCO update is planned and normal.

**❌ Cons**

- Myth: NotReady always means the server is powered off.
- Myth: OpenShift moves pods off a NotReady node instantly.
- Myth: oc debug node works on any broken node.
- Myth: every NotReady node is an incident that needs a page.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting before reading conditions | Evidence from the failed boot is harder to find | Describe the node and save the output first |
| Approving every Pending CSR | An unknown machine could join the cluster | Check the requester and node name first |
| Force deleting StatefulSet pods | Two copies may write the same data | Confirm the node is down or deleted |
| Running pods without memory limits | One job can starve the kubelet | Set limits and a LimitRange per project |
| MachineHealthCheck without maxUnhealthy | A network blip could replace many workers | Keep a sensible maxUnhealthy value |

---

## 10. Interview Questions on This Topic

Node failures test whether you understand the control plane, not just pods.

| Question | What a strong answer includes |
|---|---|
| What makes a node NotReady? | Ready condition False or Unknown; kubelet heartbeat through Leases |
| What happens to its pods? | unreachable or not-ready taints, 300 second toleration, eviction, StatefulSet caution |
| How do you debug one? | oc describe node, oc debug node with chroot /host, journalctl, Machines, console |
| How does OpenShift self heal nodes? | MachineHealthCheck deletes the Machine, MachineSet replaces it, maxUnhealthy |
| Node NotReady after a cluster restart? | Pending CSRs for kubelet certificates, check and approve |

#### A weak answer and a strong one

> If a node is NotReady I restart it and the pods come back.

> NotReady means the Ready condition is False or Unknown. False means the kubelet is reporting a problem such as CRI-O or the network plugin; Unknown means its Lease stopped renewing. I describe the node, try oc debug node and read the kubelet and kernel journal, and if it is unreachable I check the Machine and console. Pods are evicted after the 300 second toleration, so I watch StatefulSets and RWO volumes. In one sale we traced three NotReady workers to a job with no memory limit and added a LimitRange, reserved memory and a MachineHealthCheck.

The strong answer explains the mechanism, the debugging path and the prevention, and ends with a real story.

---

## 11. Try This Today

Break a node on purpose in about 20 minutes on your laptop, for free, using kind with Docker or Podman. The same ideas apply to OpenShift.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*Save as kind-lab.yaml: one control plane node and two workers.*

- **Create the cluster:** `kind create cluster --name lab --config kind-lab.yaml`, then `kubectl get nodes`.
- **Stop a kubelet:** `docker exec lab-worker2 systemctl stop kubelet`, then run `kubectl get nodes -w` and time how long until NotReady appears.
- **Read the evidence:** `kubectl describe node lab-worker2` and find the Unknown conditions and the unreachable taints.
- **Recover and clean up:** `docker exec lab-worker2 systemctl start kubelet`, watch it return to Ready, then `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- NotReady means the Ready condition is False, the kubelet reports a problem, or Unknown, the kubelet went silent.
- Kubelets renew Leases; when they stop, the node controller adds taints and evicts pods after 300 seconds.
- oc describe node, oc debug node with chroot /host and journalctl answer most cases; unreachable nodes need the console or Machine API.
- Pending CSRs, CRI-O, the network plugin and memory starvation are the usual causes.
- MachineHealthCheck with a sane maxUnhealthy, memory limits and reserved system memory stop one bad pod from taking out a node.
- Next up is **DNS problems**, which explains how name lookups work inside OpenShift and how to debug pods that cannot resolve services.
