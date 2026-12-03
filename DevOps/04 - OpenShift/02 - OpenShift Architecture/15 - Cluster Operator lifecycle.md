# Cluster Operator lifecycle

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-operator-lifecycle

Aarav ran the platform team at a logistics company in Pune. Their OpenShift cluster had 3 control plane nodes and 9 workers, and it carried the tracking API that 40,000 delivery partners hit every few seconds. On a Saturday night Aarav started the upgrade from 4.16 to 4.17. After 72 minutes the web console said the update was complete. `oc get clusterversion` showed the new version with Progressing set to False.

At 9 AM on Sunday the support channel lit up. Tracking pages were slow, and 6 new pods were stuck in Pending. Aarav found that 2 of the 9 workers were still on the old version and one of them had been sitting in SchedulingDisabled for almost 10 hours. The cluster had lost a ninth of its worker capacity overnight and nobody had noticed. Aarav had read one line of status and ignored the rest of the lifecycle. This topic is about reading all of it.

![Map of this topic. At the top is Cluster Operator lifecycle. Below it are six parts: status conditions, Available, Progressing and Degraded. Where operators come from, the release payload and the CVO. Reading the state with oc get co and versions. Upgrades in order, run levels and waits. Managed or Removed, the states you can change. And interview questions, what they really ask.](../images/openshift-cluster-operator-lifecycle/1796032933180-564090576.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Operator Lifecycle Is

> 💡 **In one line**
> 
> The Cluster Operator lifecycle is the path every core OpenShift component follows, from being created out of the release payload, through rolling out and running steady, to being upgraded or getting stuck, and each step is reported through a ClusterOperator object with standard conditions.

You have already met cluster operators and the Cluster Version Operator (CVO). The router, image registry, DNS, console, API server and about 30 more platform parts each have an operator. Each operator publishes one **ClusterOperator** object, a small status report that anybody can read with `oc get clusteroperators`, or the short name `oc get co`.

The lifecycle is a contract. The CVO decides which version every operator should run, the operator does the work and reports back, and you read those reports and act when one says something is wrong.

---

## 2. The Four Conditions Every Operator Reports

Every ClusterOperator carries the same set of conditions. Learn what each one means and most of the lifecycle becomes easy to read.

| Condition | True means | False means | How worried to be |
|---|---|---|---|
| Available | The component works and serves requests | The feature is down for users | Very. This is the most serious signal |
| Progressing | The operator is rolling out a change or a new version | Nothing is moving, the desired state is reached | Not at all during an upgrade; worrying if it lasts hours |
| Degraded | Actual state does not match desired state for a while | The operator is healthy | Look now. It usually needs a human |
| Upgradeable | Safe to move to the next minor version | A minor upgrade is blocked, with a reason | Fix it before your next upgrade window |

A healthy, settled operator is **Available True, Progressing False, Degraded False**. During an upgrade it is normal to see Progressing True for a few minutes per operator. Degraded is rarely a blip, so treat it as a real failure.

Here is the status part of a real ClusterOperator. You get the same shape from `oc get co ingress -o yaml` on any 4.x cluster; the dates and image digests will differ.

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterOperator
metadata:
  name: ingress
status:
  conditions:
  - type: Available
    status: "True"
    reason: IngressAvailable
    lastTransitionTime: "2026-11-21T22:41:07Z"
  - type: Progressing
    status: "False"
    reason: AsExpected
    lastTransitionTime: "2026-11-21T22:44:19Z"
  - type: Degraded
    status: "False"
    reason: IngressNotDegraded
    lastTransitionTime: "2026-11-21T22:41:07Z"
  - type: Upgradeable
    status: "True"
    reason: IngressControllersUpgradeable
    lastTransitionTime: "2026-11-21T22:41:07Z"
  versions:
  - name: operator
    version: 4.17.5
  - name: ingress-controller
    version: quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:3c1e
  relatedObjects:
  - group: ""
    resource: namespaces
    name: openshift-ingress-operator
  - group: operator.openshift.io
    resource: ingresscontrollers
    name: default
    namespace: openshift-ingress-operator
```

*Trimmed. The conditions say how it feels, `versions` says what it runs, and `relatedObjects` says where to look when it breaks.*

---

## 3. Where Cluster Operators Come From

Cluster operators are not installed from OperatorHub. They arrive inside the **release payload**, one container image that defines an exact OpenShift version such as 4.17.5 and holds every core operator's manifests.

The CVO reads the payload and applies the manifests in order. Each manifest file name starts with a **run level**, like `0000_50_cluster-ingress-operator_02-deployment.yaml`. Lower numbers go first. The CVO applies one run level, waits for the operators in it to report the expected version, then moves to the next. Inside a run level, components roll out in parallel.

![Lifecycle of one cluster operator in two rows. Top row: the release payload, where the CVO applies manifests, shown in black. Then rolling out, with Progressing True. Then steady state, with Available True, highlighted in yellow. Steady state leads down to the second row: an upgrade target is set with a new release version. Then rolling out again with Progressing True. Then new version reported, where status.versions is updated, in yellow. From rolling out again, a grey branch leads to Degraded True, stuck and needing a human.](../images/openshift-cluster-operator-lifecycle/1796032934497-332813.png)

*Every core operator goes through the same loop: roll out, settle, and roll out again on each upgrade.*

As cluster admin you can see which payload you run and what is inside a release.

```bash
oc get clusterversion
oc adm release info 4.17.5 --commits | head -8
```

*The first shows what the cluster runs now. The second lists the components inside a given release.*

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.17.5    True        False         10h     Cluster version is 4.17.5
```

---

## 4. Reading the State Like an Admin

Three commands cover most lifecycle questions. On a healthy 4.17 cluster the first looks like this, trimmed; your ages will differ.

```bash
oc get co
```

```plaintext
NAME                    VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication          4.17.5    True        False         False      9h
console                 4.17.5    True        False         False      9h
dns                     4.17.5    True        False         False      10h
image-registry          4.17.5    True        False         False      10h
ingress                 4.17.5    True        False         False      10h
kube-apiserver          4.17.5    True        False         False      10h
machine-config          4.17.5    True        False         False      9h
network                 4.17.5    True        False         False      10h
```

#### Find anything that is not settled

```bash
oc get co | grep -v 'True        False         False'
```

*A quick filter. It prints the header plus any operator that is not Available, not settled or is Degraded.*

#### Read the reason behind a condition

```bash
oc get co machine-config -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.reason}: {.message}{"\n"}{end}'
```

*Prints each condition with its reason and message on one line.*

#### Check the nodes, not just the operators

```bash
oc get machineconfigpools
```

*The machine-config operator applies OS updates through pools. This is where Aarav's missing workers were hiding.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6f1c0a8e2b7d4c93a1f05e2d8b6c7a41   True      False      False      3              3                   3                     0                      214d
worker   rendered-worker-0d9e3b52a7c1f4e86b2a9d0c5e1f7b38   False     True       False      9              7                   7                     0                      214d
```

> **Note**
> 
> The worker pool says UPDATED False and UPDATING True, with 7 of 9 machines on the new config. The cluster version can say finished while pools still roll, so always check them.

---

## 5. How the Lifecycle Plays Out During an Upgrade

When you start an upgrade with `oc adm upgrade --to=4.17.5` or from the console, the CVO sets a new target and walks the run levels again. etcd and the API server move early. The machine-config operator sits near the end because it changes the operating system on every node.

![Upgrade order in three rows. Top row: the Cluster Version Operator, in black, reads the 4.17 payload, then applies run levels in order, from 0000_10 up to 0000_90. Second row: it waits on each operator until the new version is reported, highlighted in yellow, then the machine-config operator updates the node pools. Third row: the worker pool rolls, with drain, reboot, one node at a time, highlighted in yellow. Finally, in black, fully upgraded, with every pool Updated.](../images/openshift-cluster-operator-lifecycle/1796032935599-855682527.png)

*The CVO moves level by level. The last stretch, the worker pool rollout, can carry on after the cluster version says it is done.*

For each worker the machine-config side cordons the node, drains it by evicting pods, applies the new OS image, reboots it and uncordons it. By default only one node in a pool changes at a time, set by `maxUnavailable` on the pool. If one drain cannot finish, the whole worker pool waits behind it.

That is what hit Aarav. The tracking API ran 2 replicas behind a PodDisruptionBudget demanding 2 available pods.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: tracking-api
  namespace: logistics
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: tracking-api
```

*With 2 replicas and minAvailable 2, zero pods may ever be evicted, so no node running one of them can be drained.*

The controller logs showed the same line repeating every few seconds. You can read them with `oc logs -n openshift-machine-config-operator deployment/machine-config-controller -c machine-config-controller`; this is a trimmed example.

```plaintext
error when evicting pods/"tracking-api-7c9d8b6f5-kq2xz" -n "logistics" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

---

## 6. Upgradeable, Managed and Removed

#### Upgradeable False blocks minor upgrades

When any operator sets Upgradeable to False, the CVO refuses a **minor** upgrade such as 4.16 to 4.17. Patch upgrades like 4.17.5 to 4.17.9 still work. The reason field says what to fix, for example APIs the next Kubernetes version removes.

```bash
oc adm upgrade
```

*Shows the current version, the Upgradeable condition and the updates available on your channel.*

#### managementState on operator configs

Many operator config resources have `spec.managementState`. **Managed** means the operator owns and reconciles the component. **Unmanaged** means it stops reconciling, so your manual changes stay but nothing gets fixed or upgraded. **Removed** means the operator deletes the component. The internal image registry starts as Removed on bare metal because there is no storage for it.

```bash
oc get configs.imageregistry.operator.openshift.io cluster -o jsonpath='{.spec.managementState}{"\n"}'
oc patch configs.imageregistry.operator.openshift.io cluster --type merge -p '{"spec":{"managementState":"Managed"}}'
```

*Read the state, then bring the registry under the operator's care. Configure storage for it first, or the registry cannot start.*

#### CVO overrides are a last resort

`spec.overrides` on the ClusterVersion object makes the CVO stop managing a component. It is an unsupported state and blocks minor upgrades, so use it only when Red Hat support asks.

---

## 7. Aarav's Upgrade, Done Properly

For the next upgrade, 4.17.5 to 4.17.9, Aarav followed a short runbook.

1. **Before starting:** `oc get co` and `oc get mcp` show everything settled, and `oc adm upgrade` shows the target on the channel.
2. **Fix blocking budgets:** every PodDisruptionBudget must allow at least one eviction. The tracking API PDB moved to `maxUnavailable: 1` and the Deployment went to 3 replicas.
3. **Start the upgrade:** `oc adm upgrade --to=4.17.9`.
4. **Watch the operators:** `watch -n 30 oc get co` shows each one go Progressing True and back to False with the new version.
5. **Watch the pools:** `oc get mcp -w` until master and worker both show UPDATED True.
6. **Sign off only with a script:** the check below must pass before anyone closes the change ticket.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: tracking-api
  namespace: logistics
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: tracking-api
```

*One pod at a time may go, so drains can finish while 2 of the 3 replicas keep serving.*

```bash
#!/usr/bin/env bash
set -euo pipefail

oc wait clusteroperators --all --for=condition=Available=True --timeout=10m
oc wait clusteroperators --all --for=condition=Progressing=False --timeout=60m
oc wait machineconfigpools --all --for=condition=Updated=True --timeout=90m

degraded=$(oc get clusteroperators -o json | jq -r '.items[] | select(any(.status.conditions[]; .type == "Degraded" and .status == "True")) | .metadata.name')

if [[ -n "$degraded" ]]; then
  echo "Degraded cluster operators: $degraded"
  exit 1
fi

oc get clusterversion
echo "Cluster operators and machine config pools are settled"
```

*settled.sh: waits for every operator to be Available and settled, for every pool to be Updated, and fails if anything is Degraded.*

```plaintext
clusteroperator.config.openshift.io/authentication condition met
clusteroperator.config.openshift.io/console condition met
...
machineconfigpool.machineconfiguration.openshift.io/master condition met
machineconfigpool.machineconfiguration.openshift.io/worker condition met
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.17.9    True        False         41m     Cluster version is 4.17.9
Cluster operators and machine config pools are settled
```

> 💡 **What changed**
> 
> No new tool was needed. What changed was treating the lifecycle as a set of signals: operators settled, pools updated, nothing Degraded. The 4.17.9 upgrade took 96 minutes end to end, all 9 workers rolled, and nobody woke up to Pending pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: Progressing True is normal for a few minutes per operator during an upgrade.
- Reality: the cluster version can say complete while worker pools are still rolling.
- Reality: Upgradeable False blocks minor upgrades, but patch upgrades still work.
- Reality: core operators come from the release payload and the CVO, not OperatorHub.

**❌ Cons**

- Myth: any operator showing Progressing True means something is broken.
- Myth: when the console says the update is done, every node is upgraded.
- Myth: Upgradeable False freezes all updates until you fix it.
- Myth: you can uninstall a cluster operator from OperatorHub like any add on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only oc get clusterversion | Workers stay on the old version unnoticed | Also check oc get co and oc get mcp |
| PDB with minAvailable equal to replicas | Node drains block and the pool stalls | Use maxUnavailable: 1 or run more replicas |
| Deleting a Degraded operator's pods at random | Evidence is lost and the root cause stays | Read the condition message and relatedObjects first |
| Setting a CVO override to stop a change | Unsupported state and minor upgrades blocked | Use the operator's own config, ask support |
| Ignoring Upgradeable False for weeks | The upgrade window arrives and is blocked | Fix the reason as soon as it appears |

---

## 10. Interview Questions on This Topic

Senior OpenShift interviews often include an upgrade story.

| Question | What a strong answer includes |
|---|---|
| What does a ClusterOperator object tell you? | Conditions, versions and relatedObjects, and what each condition means |
| Difference between Degraded and Available False? | Degraded is a mismatch that needs attention; Available False means users are affected |
| How does the CVO order an upgrade? | Release payload, run levels in file names, waits for each operator's reported version |
| Upgrade says complete but nodes are old. Why? | Worker pool still rolling, drain blocked by a PDB, check oc get mcp and controller logs |
| What does Upgradeable False block? | Minor upgrades only; read the reason and fix it before the window |

#### A weak answer and a strong one

> Cluster operators manage OpenShift components. If something is wrong you check oc get co and restart the pods.

> Each core component reports through a ClusterOperator with Available, Progressing, Degraded and Upgradeable. The CVO applies the release payload by run level and waits for every operator to report the new version. Once our console said an upgrade was done, but oc get mcp showed 2 workers stuck behind a PDB with minAvailable 2 on 2 replicas. We moved to maxUnavailable 1 and now sign off only when operators and pools are settled.

---

## 11. Try This Today

You can watch the whole lifecycle for free on your laptop with OpenShift Local. It needs a free Red Hat developer account, about 10.5 GB of RAM for the VM and 35 GB of disk.

- **Install:** download OpenShift Local from the Red Hat developer site, then run `crc setup` and `crc start`, pasting your pull secret when asked.
- **Log in:** run `eval $(crc oc-env)` and the `oc login` command that `crc console --credentials` prints for kubeadmin.
- **Read the lifecycle:** run `oc get co`, then `oc get co dns -o yaml`, and find its conditions, versions and relatedObjects.
- **Write the check:** save the settled.sh script above and run it. OpenShift Local turns off cluster monitoring by default to save memory, so expect a few differences from a full cluster.

---

## 12. Key Takeaways

- Every core component reports through a ClusterOperator with Available, Progressing, Degraded and Upgradeable.
- Settled and healthy means Available True, Progressing False, Degraded False.
- The CVO applies the release payload by run level and waits for each operator to report the new version.
- Worker pools can still be rolling after the cluster version says done, so always check oc get mcp.
- Upgradeable False blocks minor upgrades; managementState and CVO overrides change what operators own.
- Next up is **Installing OpenShift**, which walks through the install methods, the one input file and what happens between bootstrap and a working cluster.
