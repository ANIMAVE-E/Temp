# Operator failures

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-operator-failures

Harsh was an SRE on the platform team of a private bank's digital arm in Mumbai. The team ran a 30 node OpenShift cluster that carried UPI and card payment services for about 2 million customers. The upgrade from 4.16 to 4.17 was booked for a Saturday window from 11 PM to 3 AM, signed off by the change board two weeks earlier.

Things went wrong twice. At 11:05 PM the upgrade would not even start, because the console said the cluster was not upgradeable. Harsh lost 50 minutes finding out why. Then at 1:30 AM the progress bar sat at 78% and did not move. One ClusterOperator showed `Degraded=True`, and two engineers on the bridge call wanted to restart the operator pods to "unstick" it. Harsh had a feeling that would not help. At 2:40 AM, with 20 minutes left in the window, the team rolled back the change request. A month later Harsh ran the same upgrade in 2 hours with no surprises. This lesson is what changed.

![Map of this topic. A black header node, Operator failures, points to six parts. Two kinds: platform and add on operators. Reading conditions: Available and Degraded. Degraded platform: a drain that never ends. OLM operators: subscription, install plan, CSV and catalog. Upgrade blockers and must-gather. Interview questions, what they really ask.](../images/openshift-operator-failures/1796028877816-267949858.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Operator Failure Really Is

> 💡 **In one line**
> 
> An operator failure is an operator reporting through its status conditions that it cannot bring the thing it manages to the desired state, and the fix is almost always in that managed thing, not in the operator pod itself.

OpenShift has two families of operators, and they fail in different ways.

- **Platform operators:** the cluster operators that ship with OpenShift, such as `ingress`, `authentication`, `machine-config` and `kube-apiserver`. The Cluster Version Operator (CVO) installs and upgrades them. You see them with `oc get clusteroperators`.
- **Add on operators:** operators you install from OperatorHub or your own catalog, managed by Operator Lifecycle Manager (OLM). They live as Subscriptions, InstallPlans and ClusterServiceVersions (CSVs) in a namespace.

An operator is a controller. It keeps comparing desired state with real state and reports how that is going. When it says Degraded, it is telling you what it could not do. Restarting the messenger rarely changes the message.

> A Degraded operator is usually a symptom reporter, not the patient.

---

## 2. Reading Cluster Operator Conditions

Every cluster operator publishes four conditions. Learn what each one means and the first screen of any incident becomes readable.

| Condition | Healthy value | When it is wrong |
|---|---|---|
| Available | True | False means the component it manages is not serving, a real outage |
| Progressing | False when idle | True for a long time means a rollout or upgrade is not finishing |
| Degraded | False | True means the operator cannot reach desired state; the message says why |
| Upgradeable | True or unset | False blocks minor version upgrades until the reason is fixed |

```bash
oc get clusteroperators | awk 'NR==1 || $3!="True" || $4!="False" || $5!="False"'
```

*Print the header and only the operators that are not Available, still Progressing or Degraded.*

At 1:30 AM on Harsh's cluster the output looked like this; your versions and times will differ.

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-config   4.16.21   True        True          True       58m     Unable to apply 4.17.8: error during syncRequiredMachineConfigPools: [context deadline exceeded, error MachineConfigPool worker is not ready, retrying. Status: (pool degraded: true total: 27, ready 21, updated: 21, unavailable: 1)]
```

The message already points away from the operator. It says the *worker pool* is not ready, with 21 of 27 nodes updated. The machine-config operator is fine. Something is stopping a node from updating.

![Decision flow from top to bottom. A black node, an operator looks broken, leads to a yellow question: is it in oc get co? If yes, it is a platform operator managed by the CVO, so read the message and follow it to the operand, highlighted yellow. If no, it is an add on operator installed through OLM, so walk the chain of subscription, install plan, CSV and pod, highlighted yellow. Both paths end at a black node: fix the cause, not the operator.](../images/openshift-operator-failures/1796028878777-366431255.png)

*First decide which family the operator belongs to. The commands differ, the method does not.*

---

## 3. A Degraded Platform Operator: The Drain That Never Ends

During an upgrade, the machine-config operator cordons each node, drains its pods, applies the new config and reboots. If a drain cannot finish, the pool stops and, after a while, reports Degraded.

```bash
oc get mcp worker
oc logs -n openshift-machine-config-operator deploy/machine-config-controller -c machine-config-controller --since=30m | grep -m 3 'evict'
```

*Check the pool, then search the controller log for eviction errors.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-5f1c9a4e7b2d8c3e6a0f9b1d4c7e2a58   False     True       True       27             21                  21                    1                      412d

I1123 20:14:07.512381       1 drain_controller.go:182] node worker-14: evicting pod payments/payments-api-7d9f8b6c5-xk2lp
E1123 20:14:07.531902       1 drain_controller.go:152] node worker-14: error when evicting pods/"payments-api-7d9f8b6c5-xk2lp" -n "payments" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

```bash
oc get pdb -n payments
```

```plaintext
NAME           MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
payments-api   3               N/A               0                     201d
```

There it is. `payments-api` ran 3 replicas, and its PodDisruptionBudget demanded 3 available at all times. `ALLOWED DISRUPTIONS 0` means no pod can ever be evicted, so the node can never drain. The operator was honest. The PDB was wrong.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: payments-api
  namespace: payments
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: payments-api
```

*A PDB that protects the service but still lets one pod move at a time, so nodes can drain.*

> **Note**
> 
> Restarting machine-config pods would have changed nothing. The controller would start again, try the same eviction and hit the same PDB.

---

## 4. OLM Operators: Walking the Chain

Add on operators fail somewhere along a chain of objects. Check each link in order and stop at the first one that is not healthy.

![The OLM chain in two rows. First row: CatalogSource, which can fail with TRANSIENT_FAILURE, then Subscription, which can show ResolutionFailed, then InstallPlan, waiting for approval, highlighted yellow. Second row: CSV, Pending or Failed, highlighted yellow, then the operator Deployment, which can be in CrashLoopBackOff, then a black node, operator running and reconciling its custom resources.](../images/openshift-operator-failures/1796028879525-418222599.png)

*Each object hands off to the next. The first unhealthy link is where to look.*

Harsh's team ran its own `ledger-operator`, published through an internal catalog. These are the two objects that wire it up.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: CatalogSource
metadata:
  name: bank-internal-catalog
  namespace: openshift-marketplace
spec:
  sourceType: grpc
  image: registry.bank.internal/platform/ledger-catalog:v1.8
  displayName: Bank internal operators
  updateStrategy:
    registryPoll:
      interval: 30m
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: ledger-operator
  namespace: ledger-system
spec:
  channel: stable
  name: ledger-operator
  source: bank-internal-catalog
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*A CatalogSource polled every 30 minutes, and a Subscription that needs a human to approve every new version.*

#### Check each link

```bash
oc get catalogsource bank-internal-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}{"\n"}'
oc get sub ledger-operator -n ledger-system -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.reason}{"\n"}{end}'
oc get installplan -n ledger-system
oc get csv -n ledger-system
```

```plaintext
READY
CatalogSourcesUnhealthy=False AllCatalogSourcesHealthy
InstallPlanPending=True RequiresApproval
NAME            CSV                      APPROVAL   APPROVED
install-7xq2m   ledger-operator.v1.8.0   Manual     false
install-k4d9p   ledger-operator.v1.7.2   Manual     true
NAME                     DISPLAY           VERSION   REPLACES                 PHASE
ledger-operator.v1.7.2   Ledger Operator   1.7.2     ledger-operator.v1.7.1   Succeeded
```

The catalog was fine. Version 1.8.0 had been waiting for approval for 9 days because nobody watched for pending InstallPlans. Approving it is one patch.

```bash
oc patch installplan install-7xq2m -n ledger-system --type merge -p '{"spec":{"approved":true}}'
```

| Where it stops | What you see | Usual cause |
|---|---|---|
| CatalogSource | lastObservedState TRANSIENT_FAILURE, catalog pod ImagePullBackOff | Catalog image missing, pull secret or mirror problem |
| Subscription | ResolutionFailed condition | Wrong channel or package name, conflicting dependencies |
| InstallPlan | APPROVED false | Manual approval nobody gave |
| CSV Pending | RequirementsNotMet | Missing CRD, API or permission the operator needs |
| CSV Failed | InstallCheckFailed, install timeout | Operator Deployment never became ready; read its pod logs |

---

## 5. Upgrade Blockers and Collecting Evidence

Harsh's first problem at 11:05 PM was not a broken operator but a blocked upgrade. The answer was in `oc adm upgrade`. Output trimmed; your text will differ.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.16.21

Upgradeable=False

  Reason: IncompatibleOperatorsInstalled
  Message: Cluster operator operator-lifecycle-manager should not be upgraded between minor versions: ClusterServiceVersions blocking minor version upgrades to 4.17.0 or higher:
- maximum supported OCP version for ledger-system/ledger-operator.v1.7.2 is 4.16
```

The team's own operator, version 1.7.2, declared `olm.maxOpenShiftVersion` as 4.16 in its CSV. OLM correctly refused to let the cluster move past it. Version 1.8.0, sitting unapproved, supported 4.17. The pending InstallPlan and the upgrade blocker were the same problem.

> 💡 **Read the condition before the console**
> 
> The web console shows a short banner. The full reason and message on the condition name the exact operator, namespace and version. Ten seconds with oc adm upgrade would have saved Harsh 50 minutes of clicking.

When a problem needs a Red Hat support case or a deeper look, collect evidence before you change anything.

```bash
oc adm inspect clusteroperator/machine-config --dest-dir=./inspect-mco
oc adm must-gather --dest-dir="./must-gather-$(date +%F)"
```

*`oc adm inspect` collects one operator with its namespaces and logs. `oc adm must-gather` collects the whole cluster's diagnostic data for a support case.*

---

## 6. Harsh's Upgrade, Replayed Properly

1. **Two days before:** run `oc adm upgrade` and see `IncompatibleOperatorsInstalled` for `ledger-operator.v1.7.2`.
2. **Fix the blocker:** approve `install-7xq2m`, wait for `ledger-operator.v1.8.0` to reach `Succeeded`, and confirm Upgradeable is no longer False.
3. **Check PDBs:** `oc get pdb -A` and look for any with `ALLOWED DISRUPTIONS 0`. Fix `payments-api` to `maxUnavailable: 1`.
4. **Run a health script:** confirm every cluster operator is Available and not Degraded before the window opens.
5. **During the window:** watch `oc get co` and `oc get mcp`, and read messages instead of restarting pods.
6. **Result:** the upgrade finished in 2 hours, all 27 workers updated one at a time, and payments never dropped below 2 replicas.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Cluster operators that need attention:"
oc get clusteroperators \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="Available")].status}{"\t"}{.status.conditions[?(@.type=="Degraded")].status}{"\n"}{end}' |
  awk -F'\t' '$2 != "True" || $3 != "False" { print "  " $1 "  available=" $2 "  degraded=" $3 }'

echo "Installed operators not in Succeeded:"
oc get csv -A --no-headers \
  -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,PHASE:.status.phase |
  awk '$3 != "Succeeded" { print "  " $1 "/" $2 "  " $3 }'
```

*operator-health.sh: one pre flight check for both platform and add on operators.*

---

## 7. Common Myths

**✅ Pros**

- Reality: Degraded describes the managed component; the message tells you where the real problem is.
- Reality: Upgradeable=False is a deliberate safety check with a specific reason you can fix.
- Reality: a Manual InstallPlan waits forever until someone approves it.
- Reality: must-gather and inspect collect evidence safely and change nothing.

**❌ Cons**

- Myth: a Degraded operator is fixed by deleting its pods.
- Myth: the upgrade block is a bug you can force past.
- Myth: once an operator is installed, OLM keeps it current with no action.
- Myth: you should fix things first and gather logs later.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting a Degraded operator | Same error returns in minutes | Read the condition message and follow it |
| PDB minAvailable equal to replicas | Nodes never drain, upgrades stall | Use maxUnavailable: 1 or more replicas |
| Ignoring pending InstallPlans | Old operator versions block cluster upgrades | Alert on InstallPlans with APPROVED false |
| Checking only oc get co | Add on operator failures stay hidden | Also check CSV phases across namespaces |
| Forcing an upgrade past a blocker | Unsupported cluster and broken operators | Fix the Upgradeable reason first |

---

## 9. Interview Questions on This Topic

Senior OpenShift interviews almost always include an upgrade story, and operators sit in the middle of it.

| Question | What a strong answer includes |
|---|---|
| A cluster operator is Degraded. What do you do? | Read the message, follow it to the operand or pool, check events and logs there |
| The upgrade is stuck at machine-config. Why? | A node cannot drain, often a PDB with zero allowed disruptions |
| An operator from OperatorHub will not install. | Walk CatalogSource, Subscription, InstallPlan, CSV, then the operator pod |
| What does Upgradeable=False mean? | A specific reason blocks minor upgrades, such as IncompatibleOperatorsInstalled |
| How do you prepare a support case? | oc adm must-gather, oc adm inspect for one operator, before changing things |

#### A weak answer and a strong one

> If an operator is degraded I restart its pods, and if that does not work I open a ticket with Red Hat.

> I read the Degraded message first, because it names what the operator could not do. For machine-config during an upgrade that usually means a pool that cannot drain, so I check the controller log for eviction errors and look for PDBs with zero allowed disruptions. For OLM operators I walk catalog, subscription, install plan and CSV in order. Before changing anything big I run oc adm inspect so support has the evidence.

The strong answer follows the message, knows the two families and keeps evidence.

---

## 10. Try This Today

Use OpenShift Local on your laptop, which is free with a Red Hat developer account. It takes about 40 minutes.

- **Read conditions:** run `oc get co` and `oc describe co ingress`, and note what each condition says.
- **Walk the chain:** install any small operator from OperatorHub with Manual approval, then run the four commands from section 4 and approve the InstallPlan yourself.
- **Break a drain:** create a deployment with 2 replicas and a PDB with `minAvailable: 2`, then check `oc get pdb` for zero allowed disruptions.
- **Collect evidence:** run `oc adm inspect clusteroperator/ingress --dest-dir=./inspect` and browse what it saved.

---

## 11. Key Takeaways

- Platform operators live in oc get co; add on operators live as Subscriptions, InstallPlans and CSVs.
- Degraded is a message about the managed component, so follow the message instead of restarting pods.
- Stuck machine-config upgrades usually mean a node cannot drain, often because of a PDB.
- For OLM operators, check catalog, subscription, install plan, CSV and pod in that order.
- Upgradeable=False always has a reason; fix it and collect evidence with inspect or must-gather.
- Next up is **Certificate issues**, which shows how to find and fix expired, untrusted and mismatched certificates on routes, the API server and internal services.
