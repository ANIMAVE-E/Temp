# Cluster Operators

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-operators-2

Esha was a platform engineer on the infrastructure team of a private bank's technology centre in Mumbai. The team ran an OpenShift cluster with 3 control plane nodes and 9 workers, hosting the UPI payments gateway, the loan origination app and about 40 smaller services. A minor upgrade from 4.17 to 4.18 was booked for a Saturday window from 11 PM to 3 AM, the only hours when payment traffic dropped below 2,000 transactions a minute.

The upgrade started well. By 1:40 AM the progress line read 84% and then stopped moving. It stayed there for 70 minutes. The `machine-config` cluster operator was still progressing, five workers were updated and four were not, and nobody on the bridge call could say why. At 3 AM the window closed with the cluster half upgraded. Esha spent Sunday morning reading logs and found the cause in ten seconds once looking in the right place: a PodDisruptionBudget on the UPI gateway allowed zero pods to be evicted, so one worker could never drain.

This lesson looks at cluster operators from the administrator's chair: how to check them every day, what each condition means for upgrades, and where to look when one is stuck.

![Map of this topic. A black header node, Cluster Operators, points to six parts. The admin's view, the platform as operators. Daily health check, oc get co and a script. Four conditions, including Upgradeable. During an upgrade, who waits on whom. Digging deeper, inspect and must-gather. And interview questions, what they really ask.](../images/openshift-cluster-operators-2/1796030867680-665790167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Cluster Operators From the Admin's Chair

> 💡 **In one line**
> 
> Cluster operators are the operators that install, configure and update each core part of OpenShift itself, such as the API server, ingress, DNS, networking and node configuration, and each one reports its health in a cluster scoped `ClusterOperator` resource.

You met the idea in the Operators module: an operator watches a resource and keeps fixing reality until it matches. In OpenShift 4, the platform itself is built this way. There is no separate installer that you run again to change things. The **Cluster Version Operator** (CVO) manages the other cluster operators, and each of those manages one component.

For an administrator, this means the list of cluster operators *is* the health of the platform. If every one is Available and none is Degraded, the platform is fine, whatever the apps on top are doing.

---

## 2. The Daily Health Check

The first command of every shift, and the first command before any change, is the same.

```bash
oc get clusteroperators
```

*The short name co also works: oc get co.*

```plaintext
NAME                                       VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication                             4.17.14   True        False         False      9d
cloud-credential                           4.17.14   True        False         False      412d
console                                    4.17.14   True        False         False      9d
dns                                        4.17.14   True        False         False      31d
etcd                                       4.17.14   True        False         False      31d
image-registry                             4.17.14   True        False         False      31d
ingress                                    4.17.14   True        False         False      9d
kube-apiserver                             4.17.14   True        False         False      31d
machine-config                             4.17.14   True        False         False      31d
monitoring                                 4.17.14   True        False         False      9d
network                                    4.17.14   True        False         False      412d
operator-lifecycle-manager                 4.17.14   True        False         False      412d
...
```

*Shortened output from a 4.17 cluster. A real cluster lists about 30 to 35 operators, depending on platform and enabled capabilities.*

Healthy means three columns read **True, False, False**. The VERSION column should show the same release for every operator, except during an upgrade.

#### A precheck script

Reading 35 lines by eye at 11 PM is where mistakes happen. Esha's team now runs this script before every change window. It also checks machine config pools and PodDisruptionBudgets, because those are what stalled the Saturday upgrade.

```bash
#!/usr/bin/env bash
set -euo pipefail

bad=0

while read -r name avail prog degr upg; do
  if [[ "$avail" != "True" || "$prog" != "False" || "$degr" != "False" ]]; then
    echo "NOT HEALTHY   $name  Available=$avail Progressing=$prog Degraded=$degr"
    bad=$((bad + 1))
  fi
  if [[ "$upg" == "False" ]]; then
    echo "BLOCKS MINOR  $name  Upgradeable=False"
  fi
done < <(oc get clusteroperators -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.conditions[?(@.type=="Available")].status}{" "}{.status.conditions[?(@.type=="Progressing")].status}{" "}{.status.conditions[?(@.type=="Degraded")].status}{" "}{.status.conditions[?(@.type=="Upgradeable")].status}{"\n"}{end}')

while read -r pool updated degraded; do
  if [[ "$updated" != "True" || "$degraded" != "0" ]]; then
    echo "POOL NOT READY $pool  Updated=$updated DegradedMachines=$degraded"
    bad=$((bad + 1))
  fi
done < <(oc get machineconfigpools -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.conditions[?(@.type=="Updated")].status}{" "}{.status.degradedMachineCount}{"\n"}{end}')

while read -r pdb; do
  [[ -z "$pdb" ]] && continue
  echo "PDB BLOCKS DRAIN $pdb"
  bad=$((bad + 1))
done < <(oc get pdb -A -o jsonpath='{range .items[?(@.status.disruptionsAllowed==0)]}{.metadata.namespace}{"/"}{.metadata.name}{"\n"}{end}')

if (( bad > 0 )); then
  echo "Precheck failed with $bad problem(s). Do not start the upgrade."
  exit 1
fi
echo "All cluster operators, pools and PDBs look ready."
```

*precheck.sh. It needs only read access to cluster scoped resources and PDBs.*

```plaintext
PDB BLOCKS DRAIN payments/upi-gateway
Precheck failed with 1 problem(s). Do not start the upgrade.
```

*What the script would have printed on the bank's cluster before that Saturday.*

---

## 3. The Four Conditions

Every `ClusterOperator` carries a list of conditions. Three are shown by `oc get co`; the fourth matters most before upgrades.

| Condition | Healthy value | What the other value means | What you do |
|---|---|---|---|
| Available | True | The component is not serving; something is down now | Treat as an incident; describe the operator at once |
| Progressing | False | The operator is rolling out a change, normal during upgrades | Wait, but investigate if it lasts well beyond the usual time |
| Degraded | False | The current state does not match the desired state | Read the message; it usually names the failing object |
| Upgradeable | True or absent | A minor version update is blocked | Fix the reason before planning 4.17 to 4.18 |

**Upgradeable=False** blocks minor updates (4.17 to 4.18) but normally still allows patch updates within the same minor (4.17.14 to 4.17.20). Common reasons are deprecated APIs still in use, an override set on the ClusterVersion, or an operator that needs an admin acknowledgement first.

![Flow from top to bottom. A cluster operator reconciles its component. It writes the ClusterOperator status, highlighted, with four conditions and versions. That status feeds three places: the Cluster Version Operator, which decides if updates may go on; alerts such as ClusterOperatorDegraded and ClusterOperatorDown; and you and the console, through oc get co and Cluster Settings, shown as the black node.](../images/openshift-cluster-operators-2/1796030868815-838265881.png)

*One status resource feeds the CVO, the alerts and the people on call.*

Platform monitoring raises alerts such as `ClusterOperatorDown` when an operator stays unavailable, and `ClusterOperatorDegraded` when it stays degraded. Route them to your on call channel so you hear about it before users do.

---

## 4. Cluster Operators During an Upgrade

An upgrade is the CVO walking through the release payload and updating each cluster operator in a fixed run level order. Control plane operators such as etcd and the kube-apiserver go early. The `machine-config` operator comes late, and it is the one that drains and reboots every node.

![Upgrade flow in two rows. First row: oc adm upgrade, the release is chosen. Then the CVO applies the payload, highlighted, in run level order. Then the control plane operators such as etcd and kube-apiserver. Second row: machine-config, highlighted, drains and reboots nodes. Then node drain, which respects every PDB. Finally all operators are updated to the new version, shown as the black outcome node.](../images/openshift-cluster-operators-2/1796030870131-970707716.png)

*Most stuck upgrades stop in the second row, where real workloads meet node drains.*

```bash
oc adm upgrade
oc get clusteroperators machine-config
oc get machineconfigpools
```

*Progress, the operator that is waiting, and the node pools it is updating.*

```plaintext
info: An upgrade is in progress. Working towards 4.18.9: 761 of 903 done (84% complete), waiting on machine-config

NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-config   4.17.14   True        True          False      71m     Working towards 4.18.9

NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6b1f0c4e8a2d9f7c3e5b1a0d4c8f2e6a   True      False      False      3              3                   3                     0                      412d
worker   rendered-worker-2c7e9a1b5d3f8e0a6c4b2d9f1e7a3c5b   False     True       False      9              5                   5                     0                      412d
```

*Shortened output at 1:40 AM on the bank's cluster. Five of nine workers updated, and the count stopped there.*

The machine config pool shows the work is stuck on workers, not on the control plane. The next stop is the machine config daemon on the node being drained.

```bash
oc get nodes -l node-role.kubernetes.io/worker | grep SchedulingDisabled
oc get pods -n openshift-machine-config-operator -o wide | grep worker-06
oc logs -n openshift-machine-config-operator machine-config-daemon-x7k2p -c machine-config-daemon --tail=5
```

```plaintext
worker-06   Ready,SchedulingDisabled   worker   412d   v1.30.10
...
error when evicting pods/"upi-gateway-6f9c8d7b5-kq2mz" -n "payments" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

*Shortened. The same eviction error repeated every few seconds for over an hour.*

---

## 5. Digging Into a Degraded Operator

When the trouble is inside an operator rather than a workload, follow the same path every time.

```bash
oc describe clusteroperator ingress
oc get clusteroperator ingress -o jsonpath='{.status.relatedObjects}'
oc adm inspect clusteroperator/ingress --dest-dir=inspect-ingress
```

*Describe for the condition messages, relatedObjects for the namespaces and resources the operator owns, and oc adm inspect to collect their YAML and logs into one folder.*

`relatedObjects` is the map you need at 2 AM. It lists the operator's namespace, its config resource and its operands, so you know exactly where to run `oc get pods` and `oc logs`.

For a support case, Red Hat will ask for `oc adm must-gather`. It starts a pod that collects data about cluster operators, nodes and core namespaces into a local folder named like `must-gather.local.5023718843121`. Run it as soon as you open the case, before you change anything, so the evidence is captured.

> **Note**
> 
> Do not delete a degraded operator's pods or edit its deployments to "reset" it. The CVO and the operator will restore them, and your edit hides the real cause. Fix the input the operator is complaining about.

---

## 6. Overrides and Optional Capabilities

#### Overrides: the emergency switch

Sometimes Red Hat support asks you to stop the CVO managing a component for a short time. That is done with an override on the ClusterVersion.

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterVersion
metadata:
  name: version
spec:
  overrides:
    - kind: Deployment
      group: apps
      name: network-operator
      namespace: openshift-network-operator
      unmanaged: true
```

*An override that marks one deployment as unmanaged. Use only under support guidance.*

While any override is set, the cluster is in an unsupported state and updates are blocked. Remove it as soon as the issue is fixed, and check for leftovers with `oc get clusterversion version -o jsonpath='{.spec.overrides}'`.

#### Capabilities: why some operators are missing

Since OpenShift 4.11 some components are optional **capabilities**, such as the console, Insights, the image registry, the samples operator and the bare metal operator. If a capability was disabled at install time, its cluster operator is simply not in the list.

```bash
oc get clusterversion version -o jsonpath='{.status.capabilities.enabledCapabilities}{"\n"}'
```

```plaintext
["Build","CSISnapshot","CloudControllerManager","CloudCredential","Console","DeploymentConfig","ImageRegistry","Ingress","Insights","MachineAPI","NodeTuning","OperatorLifecycleManager","Storage","baremetal","marketplace","openshift-samples"]
```

*From a 4.17 cluster installed with the default capability set. Your list depends on the version and on what was chosen at install time.*

A capability can be enabled later, but once enabled it cannot be disabled again. Treat that as a one way decision.

---

## 7. Esha's Upgrade, Replayed Properly

The bank rebooked the upgrade for the next Saturday. This time Esha's runbook started two days early.

1. **Thursday precheck:** `precheck.sh` flagged `payments/upi-gateway` with zero allowed disruptions.
2. **Fix the PDB with the app team:** the gateway went from 2 to 3 replicas, and the PDB changed to `maxUnavailable: 1`, so one pod can always move.
3. **Check Upgradeable:** no operator reported Upgradeable=False. After `oc adm upgrade channel stable-4.18`, `oc adm upgrade` listed 4.18.9 as a recommended update.
4. **Saturday 11 PM:** precheck passed, then `oc adm upgrade --to=4.18.9`.
5. **Watch, not guess:** one engineer watched `oc get co` and the other watched `oc get mcp`, calling out any operator Progressing far longer than expected.
6. **Close:** at 1:55 AM every operator showed 4.18.9 with True, False, False, and both pools were Updated.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: upi-gateway
  namespace: payments
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app.kubernetes.io/name: upi-gateway
```

*The corrected PDB. With 3 replicas, one pod can be evicted at a time and the gateway keeps 2 running.*

> 💡 **What changed**
> 
> The release, the cluster and the team were the same. What changed was treating cluster operators and their conditions as a checklist to clear before the window, not a screen to stare at during it. The stuck upgrade was never an OpenShift bug; it was a workload rule the platform had to obey.

---

## 8. Common Myths

**✅ Pros**

- Reality: Progressing=True is normal during upgrades and config changes; only a long stall is a problem.
- Reality: changes go through the operator's config resource; direct edits to its pods are reverted.
- Reality: most stuck upgrades are caused by workloads such as PDBs, not by OpenShift itself.
- Reality: a missing operator often just means that capability was not enabled.

**❌ Cons**

- Myth: any operator showing Progressing=True means something is broken.
- Myth: you can fix a degraded operator by editing its deployment directly.
- Myth: if an upgrade stalls, the release itself must be faulty.
- Myth: a cluster missing the console or samples operator is damaged.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting an upgrade with a Degraded operator | The upgrade stalls or makes the problem worse | Clear every operator to True, False, False first |
| Ignoring PDBs with zero allowed disruptions | machine-config cannot drain a node and waits forever | Check oc get pdb -A before every window |
| Restarting operator pods to fix Degraded | The real cause stays and evidence is lost | Read the condition message and relatedObjects |
| Leaving a ClusterVersion override in place | Updates stay blocked and the cluster is unsupported | Remove overrides once support is done |
| Running must-gather after changing things | Support sees the fixed state, not the failure | Collect must-gather first, then change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a cluster operator? | Operator for a core platform component, managed by the CVO, reporting via ClusterOperator |
| What does healthy look like? | Available True, Progressing False, Degraded False, same version on all |
| What does Upgradeable=False do? | Blocks minor updates; patch updates usually still allowed; fix the reason |
| An upgrade is stuck on machine-config. Where do you look? | oc get mcp, the draining node, MCD logs, PDBs with zero disruptions |
| What do you collect for Red Hat support? | oc adm must-gather before changes, plus oc adm inspect for one operator |

#### A weak answer and a strong one

> Cluster operators are pods in OpenShift. If one fails, I restart it.

> Cluster operators manage the platform's own components, like ingress, etcd and machine-config, under the Cluster Version Operator, and each reports Available, Progressing, Degraded and Upgradeable. Before any upgrade I run a precheck for those conditions, machine config pools and PDBs. Once a 4.17 to 4.18 upgrade stalled at 84% because a PDB allowed zero evictions; the MCD logs showed it, and after we fixed the PDB the rerun finished in under three hours.

The strong answer explains ownership, names the conditions and walks through a real diagnosis path. That is exactly what an interviewer wants to probe.

---

## 11. Try This Today

Use OpenShift Local on your laptop, which is free and gives you cluster admin.

- **List:** every operator with `oc get co` and note any that are not True, False, False.
- **Explore:** one operator with `oc describe co dns` and read its relatedObjects.
- **Run:** the precheck script above and read each line of the output.
- **Collect:** data with `oc adm inspect clusteroperator/dns --dest-dir=inspect-dns` and browse the folder.
- **Check:** which capabilities are enabled with the jsonpath command from section 6.

---

## 12. Key Takeaways

- Cluster operators run the platform itself, and the Cluster Version Operator manages them.
- Healthy is Available True, Progressing False, Degraded False, with one version across all operators.
- Upgradeable=False blocks minor updates; overrides block updates and make the cluster unsupported.
- Stuck upgrades usually stop at machine-config, often because a PDB allows zero evictions.
- Use describe, relatedObjects, oc adm inspect and must-gather instead of restarting operator pods.
- Next up is **Cluster configuration**, which covers the cluster scoped config resources, such as OAuth, proxy and ingress settings, that these operators read and act on.
