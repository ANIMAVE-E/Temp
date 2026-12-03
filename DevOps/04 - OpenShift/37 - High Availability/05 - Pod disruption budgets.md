# Pod disruption budgets

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-disruption-budgets

Vanya was the platform engineer at a general insurance company in Pune, looking after an OpenShift 4 cluster with six worker nodes. The busiest app on it was `payments-api`, three pods that handled every premium payment from the website and the mobile app. On the second Saturday of the month Vanya started a cluster update at 11 PM, the quiet window everyone had agreed on.

To finish faster, someone had raised the worker pool to update two nodes at a time. By bad luck, all three payment pods were sitting on those two nodes. Both nodes were drained together, all three pods were evicted within seconds, and the new pods took four minutes to pull their image and pass readiness checks. In those four minutes about 1,800 renewal payments failed and the support team spent Monday morning on refunds and apology emails. Nothing in the cluster had said "stop, you are about to take the whole app down". That missing guard rail is exactly what a Pod Disruption Budget provides.

![Map of this topic. A black header node reads Pod disruption budgets and points to six parts. What a PDB is, a floor for healthy pods. What it can stop, voluntary versus involuntary disruptions. How eviction checks, drain asks first. Writing a PDB, YAML and oc get pdb. PDBs in upgrades, the Machine Config Operator drains every node. Interview questions, what they really ask.](../images/openshift-pod-disruption-budgets/1796028894724-437063505.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Disruption Budget Actually Is

> 💡 **In one line**
> 
> A Pod Disruption Budget (PDB) is a small Kubernetes object that tells the cluster how many pods of an app must stay healthy, or how many may be down, during planned maintenance such as node drains and cluster updates.

A PDB does not run anything and does not create pods. It is a rule written down in the API, kind `PodDisruptionBudget` in the `policy/v1` group. It picks pods with a label selector and sets one number: `minAvailable` or `maxUnavailable`. The disruption controller in the cluster keeps counting how many of those pods are healthy and works out how many more can be taken away right now.

Any tool that evicts pods politely asks this rule first. `oc adm drain`, the Machine Config Operator during updates and the cluster autoscaler when it removes a node all go through the same check. If the answer is no, they wait and try again.

---

## 2. What a PDB Can Stop, and What It Cannot

Kubernetes splits pod disruptions into two kinds. A PDB only controls one of them, and mixing them up is the most common misunderstanding about this feature.

| Disruption | Examples | Does the PDB block it? |
|---|---|---|
| Voluntary, through eviction | oc adm drain, MCO node updates, cluster autoscaler scale down | Yes, the eviction waits until the budget allows it |
| Voluntary, direct delete | oc delete pod, scaling the Deployment down | No, a delete skips the eviction API |
| Rolling update of the app | New image in a Deployment | No, the Deployment strategy (maxSurge, maxUnavailable) controls it |
| Involuntary | Node crash, kernel panic, VM deleted, OOM kill | No, but these pods still count against the budget |

That last row matters. If one of three pods dies because its node crashed, the budget is already used up, so a drain on another node will now wait. The PDB protects the app as a whole, not one particular pod.

---

## 3. How an Eviction Checks the Budget

When you drain a node, the tool does not delete pods. For each pod it sends a request to the **Eviction API**, the `pods/eviction` subresource. The API server finds every PDB that selects that pod and looks at its status field `disruptionsAllowed`.

![Eviction flow in two rows. Top row from left to right: oc adm drain wants a pod gone, then the Eviction API receives a POST to pods/eviction, then the disruption check reads the PDB status, highlighted in yellow. Bottom row shows the two results. Budget left: the pod is evicted and replaced, shown in black. Budget at zero: HTTP 429, retry later, shown in grey.](../images/openshift-pod-disruption-budgets/1796028896708-86328413.png)

*Every eviction is a question to the API server. The PDB decides the answer.*

- **Budget left:** the pod gets a graceful shutdown, its ReplicaSet creates a replacement on another node, and `disruptionsAllowed` drops by one until the new pod is Ready.
- **Budget at zero:** the API server returns `429 Too Many Requests`. The drain prints an error, waits five seconds and tries again.
- **No PDB at all:** every eviction is allowed straight away, which is what happened to Vanya's payment pods.

---

## 4. Writing Your First PDB

Here is the budget Vanya wrote for the payment service. The selector must match the pod labels of the Deployment exactly.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: payments-api-pdb
  namespace: payments
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: payments-api
  unhealthyPodEvictionPolicy: AlwaysAllow
```

*At most one payment pod may be taken down by evictions at any moment.*

- **maxUnavailable: 1:** only one pod may be missing at a time. With three replicas, two always keep serving.
- **selector:** the same `app: payments-api` label the Deployment puts on its pods.
- **unhealthyPodEvictionPolicy: AlwaysAllow:** pods that are already not Ready, such as a pod stuck in CrashLoopBackOff, can still be evicted. Without it, one broken pod can block a whole drain.

```bash
oc apply -f payments-api-pdb.yaml
oc get pdb -n payments
oc describe pdb payments-api-pdb -n payments
```

On an OpenShift 4 cluster with three healthy replicas the output looks like this; ages and names will differ.

```plaintext
poddisruptionbudget.policy/payments-api-pdb created
NAME               MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
payments-api-pdb   N/A             1                 1                     8s
Name:             payments-api-pdb
Namespace:        payments
Max unavailable:  1
Selector:         app=payments-api
Status:
    Allowed disruptions:  1
    Current:              3
    Desired:              2
    Total:                3
Events:                   <none>
```

**Current** is the number of healthy pods, **Desired** is the floor the cluster must keep, and **Allowed disruptions** is the difference. You can also create a quick budget from the command line with `oc create poddisruptionbudget payments-api-pdb --selector=app=payments-api --max-unavailable=1 -n payments`. The web console lists them under Workloads too.

---

## 5. minAvailable or maxUnavailable

A PDB takes exactly one of the two fields. Both accept a number or a percentage, and percentages are rounded up.

|  | minAvailable | maxUnavailable |
|---|---|---|
| Meaning | At least this many pods must stay healthy | At most this many pods may be down |
| Example with 3 replicas | minAvailable: 2 allows 1 eviction | maxUnavailable: 1 allows 1 eviction |
| After scaling to 6 replicas | Still needs 2, so 4 may go at once | Still only 1 may go at once |
| Works with | Any pods, including bare pods | Pods owned by a Deployment, ReplicaSet or StatefulSet |
| Good fit | Quorum systems that need a fixed count | Stateless services that scale up and down |

For most web services `maxUnavailable: 1` is the safer choice because it keeps meaning the same thing when autoscaling changes the replica count. For a three member database cluster that needs two members for quorum, `minAvailable: 2` says the real requirement directly.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: policy-db-pdb
  namespace: payments
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: policy-db
```

*A quorum based database keeps two of its three members during any drain.*

---

## 6. PDBs During OpenShift Updates

On OpenShift, node drains are not rare events. The **Machine Config Operator** (MCO) drains and reboots nodes whenever a machine config changes: cluster updates, new kernel arguments, registry settings and similar changes. It walks through each machine config pool node by node.

![Node update flow in two rows. Top row from left to right: the MCO picks a node, one at a time by default. Cordon and drain, so no new pods land there. Evictions, where each one checks the PDB, highlighted in yellow. Bottom row from left to right: replacement pods become Ready on other workers. The node reboots with the new config applied. Uncordon and move to the next node, shown in black.](../images/openshift-pod-disruption-budgets/1796028898312-87699584.png)

*The PDB check sits in the middle of every node update.*

The pool setting `maxUnavailable` on a MachineConfigPool decides how many nodes update together. In Vanya's incident it had been raised to 2, and no PDB existed to slow things down. A good PDB makes that setting safe: even with two nodes draining, only one payment pod can be evicted until its replacement is Ready.

The opposite problem is just as real. A PDB that never allows a disruption will stall the update. You can spot it like this:

```bash
oc get mcp worker
oc get pdb -A | awk 'NR==1 || $5==0'
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-8c41d2e9b07f3a5e6d1c9b2a4f8e7d10   False     True       False      6              5                   3                     0                      214d
NAMESPACE   NAME             MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
reports     report-gen-pdb   1               N/A               0                     41d
```

Here the pool has been stuck at 3 of 6 updated nodes, and the culprit is a PDB with `minAvailable: 1` over a Deployment that has only one replica. That pod can never be evicted. Cluster monitoring also fires the `PodDisruptionBudgetAtLimit` alert when a budget sits at zero allowed disruptions, and the MCO raises `MCCDrainError` when a drain keeps failing for a long time.

> 💡 **The rule of thumb**
> 
> A PDB must always leave room for at least one eviction when every pod is healthy. If ALLOWED DISRUPTIONS reads 0 on a healthy app, the budget is not protecting anything, it is just blocking maintenance.

---

## 7. Vanya's Update, Replayed Properly

The next month Vanya ran the same update with a short checklist. The upgrade finished in 70 minutes and the payment graph did not even dip.

1. **List the critical apps:** payments-api, policy-db and the customer portal.
2. **Check replicas first:** every one of them ran at least 3 replicas, because a PDB cannot help a single pod.
3. **Add budgets:** `maxUnavailable: 1` for stateless services, `minAvailable: 2` for the three member database.
4. **Look for blockers:** `oc get pdb -A` and fix any budget showing 0 allowed disruptions on a healthy app.
5. **Rehearse:** drain one worker by hand and watch the evictions wait.
6. **Start the update:** keep the worker pool at 2 nodes at a time, now protected by the budgets.

```bash
oc adm drain worker-2.ocp.insure.local --ignore-daemonsets --delete-emptydir-data --timeout=10m
```

*A manual rehearsal on one worker that holds two payment pods.*

```plaintext
node/worker-2.ocp.insure.local cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-dns/dns-default-7xk2p, openshift-machine-config-operator/machine-config-daemon-q8w4n
evicting pod payments/payments-api-6d9f7c8b5-k2lqz
evicting pod payments/payments-api-6d9f7c8b5-x9wvt
error when evicting pods/"payments-api-6d9f7c8b5-x9wvt" -n "payments" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
pod/payments-api-6d9f7c8b5-k2lqz evicted
evicting pod payments/payments-api-6d9f7c8b5-x9wvt
pod/payments-api-6d9f7c8b5-x9wvt evicted
node/worker-2.ocp.insure.local drained
```

This is the PDB doing its job. The second eviction was refused until the first replacement pod was Ready elsewhere, so two payment pods were serving the whole time. After the rehearsal Vanya ran `oc adm uncordon worker-2.ocp.insure.local`.

> **Note**
> 
> Two pods of the same app on one node is still a risk, because a node crash takes both and a PDB cannot stop a crash. Spreading replicas across nodes is the job of anti-affinity, the next topic.

---

## 8. Common Myths

**✅ Pros**

- Reality: a PDB only slows down evictions; crashes and deletes go straight through.
- Reality: with one replica, any strict PDB blocks drains forever, so run at least two.
- Reality: Deployment rolling updates follow their own strategy, not the PDB.
- Reality: a good budget lets maintenance finish while keeping the app serving.

**❌ Cons**

- Myth: a PDB keeps my pods alive if a node dies.
- Myth: a PDB on a single pod app makes it highly available.
- Myth: a PDB slows down my own image rollouts.
- Myth: the stricter the budget, the safer the cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| minAvailable equal to replicas | Allowed disruptions is 0, node drains and updates hang | Use maxUnavailable: 1 or minAvailable one below replicas |
| PDB over a single replica | That pod can never be evicted | Run 2 or more replicas before adding a PDB |
| Selector does not match pod labels | PDB covers 0 pods and protects nothing | Check Total in oc describe pdb |
| Two PDBs selecting the same pods | Evictions fail with an error about multiple budgets | Keep one PDB per set of pods |
| Forgetting crashlooping pods | A broken pod blocks the drain | Set unhealthyPodEvictionPolicy: AlwaysAllow |

---

## 10. Interview Questions on This Topic

PDBs come up whenever an interview moves to upgrades, node maintenance or high availability on OpenShift or Kubernetes.

| Question | What a strong answer includes |
|---|---|
| What is a PodDisruptionBudget? | policy/v1 object, selector plus minAvailable or maxUnavailable, guards voluntary evictions |
| Does a PDB protect against node failure? | No, only evictions; involuntary losses still count against the budget |
| minAvailable vs maxUnavailable? | Fixed floor versus fixed ceiling, behaviour when replicas change, percentages round up |
| An OpenShift update is stuck on one node. Why? | Drain blocked by a PDB with 0 allowed disruptions, check oc get mcp and oc get pdb -A |
| How does drain interact with a PDB? | Drain uses the Eviction API, gets 429 when the budget is used, retries until timeout |

#### A weak answer and a strong one

> A PDB makes sure my pods are always available, so the app never goes down.

> A PDB is a policy/v1 object that limits voluntary evictions for pods matching a selector, using minAvailable or maxUnavailable. Drains and the Machine Config Operator go through the Eviction API, which returns 429 when no disruptions are allowed. It does nothing for node crashes, so I pair it with at least three replicas spread across nodes. I once found a minAvailable: 1 budget on a single replica app that had stalled our worker pool update, and changed the app to two replicas with maxUnavailable: 1.

The strong answer names the API, explains the mechanism, admits the limit and ends with a real fix the candidate made.

---

## 11. Try This Today

You can see a PDB refuse an eviction in about 30 minutes on your own laptop, for free.

- **Set up:** install OpenShift Local (it needs a free Red Hat developer account and about 4 CPU cores and 11 GB of RAM), then run `crc setup` and `crc start`.
- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3` in a new project.
- **Protect:** `oc create poddisruptionbudget web-pdb --selector=app=web --min-available=2`, then `oc get pdb` should show 1 allowed disruption.
- **Test:** log in as kubeadmin, find the node with `oc get nodes`, then run `oc adm drain NODE --pod-selector=app=web --ignore-daemonsets --delete-emptydir-data --timeout=60s`. One pod is evicted, its replacement stays Pending because the only node is cordoned, and the next eviction is refused.
- **Clean up:** `oc adm uncordon NODE` and watch all three pods come back.

---

## 12. Key Takeaways

- A Pod Disruption Budget sets how many pods must stay up, or may go down, during voluntary evictions.
- Drains, Machine Config Operator updates and the cluster autoscaler all respect PDBs through the Eviction API.
- PDBs do not stop node crashes, direct deletes or Deployment rolling updates.
- Prefer maxUnavailable: 1 for stateless services and minAvailable for quorum systems.
- A healthy app should always show at least 1 allowed disruption, or it will block cluster updates.
- Next up is **Anti-affinity**, which spreads replicas across nodes so one failure cannot take them all.
