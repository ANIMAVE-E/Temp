# Patch upgrades

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-patch-upgrades

Samar was the only SRE at a hospital chain in Hyderabad. One OpenShift cluster, 3 control plane nodes and 24 workers, ran appointment booking and the lab report service that sends results to about 6,000 patients a day. The cluster had sat on 4.19.2 for five months. Every update felt risky, so Samar kept postponing them.

Then the security team flagged a high severity CVE in a platform component, already fixed in a newer 4.19 patch, with a seven day deadline. Samar thought, "It is only a patch, nothing will restart," and started the update at 11 AM on a Tuesday. The control plane went fine. Then the worker nodes started rebooting one by one. The lab report API ran a single replica, and it was down for six minutes while its pod moved. Worse, one node refused to drain for two hours because a Redis PodDisruptionBudget allowed zero pods to be evicted. Reports for about 1,100 patients were delayed, and the hospital help desk took the calls.

The patch itself was harmless. What hurt was not knowing what a patch update actually does to the nodes. That is what this topic covers.

![Map of this topic. A black header node, Patch upgrades, points to six parts. What a patch is, for example 4.19.2 to 4.19.17. How it rolls out, the CVO then the MCO. Running the update with oc adm upgrade --to. Safe drains with PDBs, replicas and pools. Samar's lab reports, a two hour stuck drain. And interview questions, what they ask.](../images/openshift-patch-upgrades/1796030170353-729300327.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Patch Upgrade Is

> 💡 **In one line**
> 
> A patch upgrade moves an OpenShift cluster to a newer z release inside the same minor version, such as 4.19.2 to 4.19.17, bringing bug and security fixes without new Kubernetes APIs, and it usually still reboots every node to apply a new operating system image.

In `4.y.z`, the z is the patch number. Red Hat ships patch releases for supported minors regularly, often every week or two. Each one comes with an errata advisory: an **RHSA** when it fixes security issues and an **RHBA** for bug fixes. The release notes for each minor list them in an asynchronous errata section.

You do not need to step through every patch in between. The update graph usually has a direct edge from an older patch to the newest one, so 4.19.2 to 4.19.17 is a single update.

---

## 2. What Changes and What Does Not

| Area | In a patch upgrade | In a minor upgrade |
|---|---|---|
| Kubernetes version | Same minor, maybe a newer patch of it | Next minor, for example 1.32 to 1.33 |
| APIs | No APIs removed | Deprecated APIs can be removed |
| Channel | Stays the same, for example stable-4.19 | Must change to the next minor's channel |
| Upgradeable=False | Does not block it | Blocks it |
| Node operating system | Usually a new RHCOS image, so nodes reboot | New RHCOS image, so nodes reboot |
| Typical risk | Low, but drains can still hurt workloads | Higher, needs pre checks and admin acks |

The row that surprises people is the node operating system. Most patch releases include a new Red Hat Enterprise Linux CoreOS image with kernel and package fixes. Applying it means draining and rebooting every node, exactly like a minor upgrade. A patch is low risk for the platform, but it is not zero impact for your apps.

---

## 3. How a Patch Rolls Through the Cluster

![Two rows showing a patch rollout. Top row from left to right: the cluster stays on the same channel, stable-4.19, a target of 4.19.17 is picked using a direct edge, and the Cluster Version Operator updates the platform Operators, in yellow. Bottom row: control plane nodes update one at a time, then worker nodes update maxUnavailable at a time, in yellow, ending with a patched cluster where CVEs and bugs are fixed, in black.](../images/openshift-patch-upgrades/1796030173948-187085226.png)

*Platform first, then nodes. The node part is where your apps feel it.*

The Cluster Version Operator applies the new release image and updates the platform Operators. Then the Machine Config Operator (MCO) updates the nodes. Control plane nodes go one at a time. Worker nodes go according to the pool's `maxUnavailable`, which defaults to 1. Here is what the MCO does on each node.

![Steps on each node from top to bottom. Cordon, so no new pods are scheduled there. Drain, which evicts pods while respecting PodDisruptionBudgets, in yellow. Drain then has two outcomes: drain done with pods running elsewhere, or drain blocked because a PDB allows zero evictions, in grey. After a successful drain the node gets the new RHCOS image and reboots, and finally it is uncordoned, in black, and the next node starts.](../images/openshift-patch-upgrades/1796030175575-980523399.png)

*One node at a time, and one bad PDB can stop the whole line.*

A drain uses the Kubernetes eviction API, so it respects PodDisruptionBudgets. If a PDB says no pod may be disrupted, the MCO keeps retrying and the pool stops moving. When a drain keeps failing for about an hour, the MCO fires the `MCDDrainError` alert. That is exactly what stalled Samar's worker pool.

---

## 4. Running the Update

Start by reading what you are offered. These outputs are from a connected 4.19 cluster; your versions and digests will differ.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.19.2

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.19 (available channels: candidate-4.19, candidate-4.20, fast-4.19, fast-4.20, stable-4.19, stable-4.20)

Recommended updates:

  VERSION     IMAGE
  4.19.17     quay.io/openshift-release-dev/ocp-release@sha256:7a3e9c1f5b2d84e0a6c9f3b7d1e5a20c8f4b6d9e3a7c1f0b5e2d8a4c6f9b3e71
  4.19.16     quay.io/openshift-release-dev/ocp-release@sha256:c2f8a4e6b1d93c07e5a2f9b4d6c1e83a0f7b5d2c9e4a1f6b3d8c0e5a7f2b9d46
  4.19.15     quay.io/openshift-release-dev/ocp-release@sha256:5e1b7d3a9f2c64e8b0d5a3f7c9e1b42d6a8f0c3e5b7d9a1f4c2e6b8d0a3f5c97
```

Pick the exact version you tested on a lower environment, and avoid `--to-latest` on production for the same reason.

```bash
oc adm upgrade --include-not-recommended | grep -A4 'not recommended'
oc adm upgrade --to=4.19.17
```

```plaintext
Requested update to 4.19.17
```

No output from the first line means no known risks for this cluster. Now watch progress. This small loop shows the whole picture every 30 seconds.

```bash
#!/usr/bin/env bash
set -euo pipefail
while true; do
  clear
  date
  oc get clusterversion
  oc get mcp
  oc get nodes --no-headers | awk '$2!="Ready"'
  sleep 30
done
```

*Shows ClusterVersion, the pools and any node that is not plain Ready.*

```plaintext
Tue Nov 24 11:52:10 IST 2026
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.17   True        False         4m      Cluster version is 4.19.17
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-3d7b1e9a5c2f08d64b1a7e3c9f5d2b80   True      False      False      3              3                   3                     0                      403d
worker   rendered-worker-8c4f2a6e1d9b37c05a8e2f6d4b1c9a73   False     True       False      24             23                  9                     0                      403d
worker-11   Ready,SchedulingDisabled   worker   403d   v1.32.5
```

This snapshot is from Samar's first attempt. Read it like this: the control plane is done and ClusterVersion already says 4.19.17, but only 9 of 24 workers are updated. One node, worker-11, is cordoned and still on the old kubelet because its drain has not finished, and no other worker can start until it does. The update is finished only when the worker pool shows `UPDATED True`.

#### When a drain is stuck

If one node sits in `SchedulingDisabled` for a long time, the machine config controller logs say why.

```bash
oc logs -n openshift-machine-config-operator deployment/machine-config-controller -c machine-config-controller | grep -i drain | tail -2
```

```plaintext
I1124 11:41:07.512338       1 drain_controller.go:182] node worker-11: initiating drain
E1124 11:42:38.904417       1 drain_controller.go:152] node worker-11: Drain failed, retrying. Error message from drain: error when evicting pods/"redis-cache-0" -n "lab-reports": global timeout reached: 1m30s
```

---

## 5. Making Drains Safe

Patch day is smooth when every important app can lose one pod at any moment. Three settings make that true.

- **At least two replicas:** a single replica Deployment is down every time its node drains. Samar's lab report API now runs 3 replicas spread across nodes.
- **PDBs that allow progress:** a PDB should protect quorum or capacity, never block everything. For a 3 pod Redis set, `maxUnavailable: 1` is right.
- **Pool pace:** `maxUnavailable` on the pool decides how many workers drain together. Raise it only if the cluster has spare capacity.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: redis-cache
  namespace: lab-reports
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: redis-cache
```

*Lets one Redis pod move at a time. The old version had maxUnavailable: 0, which blocked every drain.*

```bash
oc get pdb -A -o jsonpath='{range .items[?(@.status.disruptionsAllowed==0)]}{.metadata.namespace}{"/"}{.metadata.name}{"\n"}{end}'
```

*Lists every PDB that currently allows zero disruptions. Run it before each patch day.*

```bash
oc patch mcp/worker --type merge -p '{"spec":{"maxUnavailable":2}}'
```

*Drains two workers at a time. Samar's 24 workers finished in about 70 minutes instead of 2 hours.*

#### Canary pools for bigger clusters

On large clusters you can move a few workers into a custom pool, update only them first, and pause the main worker pool until the canaries look healthy.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: workerpool-canary
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values:
          - worker
          - workerpool-canary
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/workerpool-canary: ""
```

*A custom pool that inherits the worker configuration and selects nodes with the canary role label.*

```bash
oc label node worker-01 worker-02 node-role.kubernetes.io/workerpool-canary=
oc patch mcp/worker --type merge -p '{"spec":{"paused":true}}'
```

*Label two canary nodes and pause the main pool. Unpause it once the canaries are healthy, and do not leave it paused for long.*

> 💡 **A patch is a rolling restart of your whole cluster**
> 
> Every pod on every worker will be evicted and rescheduled at least once. If an app would not survive a rolling restart on a normal day, it will not survive patch day. Fix the app's replicas and PDBs once, and every future patch becomes boring.

---

## 6. Samar's Patch Day, Done Properly

After the incident Samar wrote a monthly patch routine and ran it for the next update, from 4.19.17 to the newest patch.

1. **First week of the month:** read the errata for the newest recommended patch and note any CVE the security team cares about.
2. **Staging first:** update the small staging cluster and let it run for three days.
3. **Prepare workloads:** list PDBs with zero disruptions allowed and any single replica Deployments, and fix them with the app teams.
4. **Check risks:** run `oc adm upgrade --include-not-recommended` on production and confirm the tested version is recommended.
5. **Evening window:** start at 9 PM with `oc adm upgrade --to` the tested version and worker `maxUnavailable` set to 2.
6. **Watch until the end:** follow ClusterVersion, pools and nodes until the worker pool shows `UPDATED True`, then close the change.

The whole update took 1 hour 50 minutes. The lab report API never returned an error, because two of its three pods were always running. The CVE ticket closed four days before the deadline, and nobody at the help desk noticed anything.

---

## 7. Common Myths

**✅ Pros**

- Reality: most patch releases carry a new RHCOS image, so every node drains and reboots.
- Reality: you can usually jump straight to the newest patch through a direct edge.
- Reality: patch updates are not blocked by Upgradeable=False, so you can always take security fixes.
- Reality: small, regular patches are safer than one big jump after many months.

**❌ Cons**

- Myth: a patch only updates containers, so nothing reboots.
- Myth: you must install every patch in order, one by one.
- Myth: a blocked minor upgrade also blocks security patches.
- Myth: skipping patches for months reduces risk.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Patching at peak hours | Every drain lands on live traffic | Use a quiet window even for patches |
| Single replica apps | Downtime each time the node drains | Run at least two replicas spread across nodes |
| PDB with maxUnavailable 0 | Drains block for hours and the pool stalls | Allow at least one pod to move |
| Trusting ClusterVersion alone | Workers are still rolling when you close the change | Wait for the worker pool to show UPDATED True |
| Raising maxUnavailable on a full cluster | Evicted pods have nowhere to run | Check spare capacity before raising it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a patch upgrade in OpenShift? | 4.y.z to a newer z in the same channel, bug and CVE fixes, no API removals |
| Does a patch upgrade reboot nodes? | Usually yes, new RHCOS image, MCO cordons, drains and reboots each node |
| A worker pool is stuck mid update. What do you check? | Node in SchedulingDisabled, MCO controller logs, PDBs with zero disruptions |
| How do you speed up worker updates safely? | maxUnavailable on the pool, only with spare capacity |
| How often should you patch? | Regularly, for example monthly, staging first, pinned tested version |

#### A weak answer and a strong one

> Patch updates are small, so I just run the update and it finishes on its own.

> A patch moves 4.y.z to a newer z in the same channel. The CVO updates the platform, then the MCO usually rolls a new RHCOS image, cordoning, draining and rebooting each node, so I check PDBs that allow zero disruptions and single replica apps first. I update staging, pin production with --to, and watch the worker pool until it is updated. Once a Redis PDB with maxUnavailable 0 blocked a drain for two hours, and fixing it made later patches routine.

---

## 10. Try This Today

You can feel a blocked drain on your laptop for free with kind, which runs Kubernetes in Docker. This is plain Kubernetes, but the MCO uses the same eviction rules.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*Save as kind.yaml: one control plane node and two workers.*

```bash
kind create cluster --config kind.yaml
kubectl create deployment web --image=nginx:1.27 --replicas=1
kubectl create pdb web --selector=app=web --min-available=1
kubectl get pod -l app=web -o wide
kubectl drain kind-worker --ignore-daemonsets --timeout=60s
```

*Drain the node where the web pod landed; it may be kind-worker2.*

```plaintext
node/kind-worker cordoned
Warning: ignoring DaemonSet-managed Pods: kube-system/kindnet-7xq2m, kube-system/kube-proxy-9fwlc
evicting pod default/web-7d9c6b8f5d-x2k4q
error when evicting pods/"web-7d9c6b8f5d-x2k4q" -n "default" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

- **Fix it:** scale to 2 replicas with `kubectl scale deployment web --replicas=2` and drain again. It now succeeds.
- **Clean up:** `kubectl uncordon kind-worker` and later `kind delete cluster`.
- **Write it down:** list three apps at your work that would block a drain today and why.

---

## 11. Key Takeaways

- A patch upgrade moves to a newer z in the same channel and brings bug and CVE fixes without API removals.
- You can usually jump straight to the newest recommended patch, and Upgradeable=False does not block it.
- Most patches still roll a new RHCOS image, so every node is cordoned, drained and rebooted.
- PDBs that allow zero disruptions and single replica apps are the usual cause of stuck or painful patch days.
- Patch regularly, staging first, pin the tested version and wait for the worker pool to finish.
- Next up is **Upgrade prerequisites**, which turns everything you check before an update into one repeatable checklist.
