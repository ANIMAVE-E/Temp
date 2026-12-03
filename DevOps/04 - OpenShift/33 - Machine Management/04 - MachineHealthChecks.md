# MachineHealthChecks

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machinehealthchecks

Kartik was the on call SRE for a UPI payments company in Pune. Their transaction APIs ran on OpenShift 4.16 on AWS in Mumbai, with nine m6i.2xlarge workers, three per zone. Every few weeks one worker would hang. The kernel stopped responding, the kubelet stopped reporting, and the node went *NotReady*. OpenShift moved the stateless pods off it after a few minutes, but the cluster ran a ninth smaller until a human replaced the server.

That human was usually Kartik, at 3 AM. The pager went off, Kartik woke up, logged in, found the dead node, worked out its Machine and ran `oc delete machine`. Last quarter it happened five times, and on average the cluster spent 46 minutes short of capacity each time, mostly waiting for a sleepy engineer. During one of those nights a traffic spike from a cricket match pushed checkout latency past 2 seconds. The fix Kartik kept doing by hand had a name in OpenShift, and it could run without waking anyone.

![Map of this topic. At the top is MachineHealthChecks. Below it are six parts in two columns: how it decides, using conditions and timeouts. The safety brake, the maxUnhealthy short circuit. Writing the YAML, selector and conditions. Kartik's 3 AM pages, no more manual fixes. Timeouts and upgrades, and when to pause it. And interview questions, what they really ask.](../images/openshift-machinehealthchecks/1796030152662-770141245.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a MachineHealthCheck Is

> 💡 **In one line**
> 
> A MachineHealthCheck watches the nodes behind a group of Machines and, when a node stays unhealthy longer than a timeout you set, remediates it, by default by deleting the Machine so its MachineSet creates a fresh one.

In the last two topics you saw that a Failed Machine just sits there, and that a MachineSet only counts Machines; it never checks whether they work. A **MachineHealthCheck**, often shortened to MHC, fills that gap. It is an object in the `openshift-machine-api` namespace, and a controller called `machine-healthcheck-controller` acts on it.

An MHC does not repair anything itself. It decides that a Machine is beyond saving, then hands the problem back to the Machine API: delete the Machine, let the MachineSet create a new one. Only Machines owned by a MachineSet are remediated this way, because a standalone Machine would never come back.

> A MachineHealthCheck automates the one command Kartik kept typing at 3 AM.

---

## 2. How a MachineHealthCheck Decides

Every MHC follows the same decision path for each Machine it selects.

![MachineHealthCheck decision flow from top to bottom. It starts by watching Machines matching the selector, shown as a header. First question, in yellow: has the Machine been unhealthy past its timeout? If no, it is healthy and the MHC keeps watching. If yes, second question, also yellow: are there more unhealthy Machines than maxUnhealthy? If yes, it short circuits, shown in grey: no remediation happens and you should be alerted. If no, it deletes the Machine or calls external remediation. Finally, as the outcome, the MachineSet replaces it with a new Machine and node.](../images/openshift-machinehealthchecks/1796030154271-310746323.png)

*Two questions stand between a sick node and a replacement: how long, and how many.*

- **Unhealthy conditions:** a list of node condition types, statuses and timeouts. The usual pair is `Ready` equal to `False` (the kubelet says it is not ready) and `Ready` equal to `Unknown` (the kubelet has stopped reporting at all).
- **Timeout:** the condition must hold continuously for this long. A short blip does not count.
- **nodeStartupTimeout:** a new Machine that has no node joined after this long is also treated as unhealthy. This catches instances that boot but never become nodes.
- **Failed phase:** a Machine in the Failed phase is treated as unhealthy too, which cleans up the kind of mess you met in the Machines topic.

---

## 3. Writing the MachineHealthCheck

Here is the MHC Kartik's team applied to all nine workers.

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
      machine.openshift.io/cluster-api-machine-type: worker
  unhealthyConditions:
    - type: Ready
      status: "False"
      timeout: 300s
    - type: Ready
      status: Unknown
      timeout: 300s
  maxUnhealthy: 3
  nodeStartupTimeout: 20m

```

*worker-health.yaml. The selector matches labels on Machines, not on nodes.*

| Field | What it does | Kartik's value and why |
|---|---|---|
| selector | Which Machines this MHC watches | All worker Machines across the three MachineSets |
| unhealthyConditions | Node conditions that count as unhealthy | Ready False or Unknown |
| timeout | How long a condition must last | 300s, longer than a normal reboot |
| maxUnhealthy | Stop if more than this many are unhealthy | 3 of 9, one zone's worth |
| nodeStartupTimeout | Time a new Machine gets to become a node | 20m, enough for a slow boot |
| remediationTemplate | Use an external remediator instead of delete | Not set; deleting is right on AWS |

On bare metal clusters, deleting a Machine means reprovisioning a physical host, which is slow. There, teams often set `remediationTemplate` to an external remediator such as the Self Node Remediation operator, which reboots the node instead of replacing it.

---

## 4. The Safety Brake: maxUnhealthy

Imagine a network problem in one zone. Three healthy servers suddenly cannot reach the API server, so all three nodes go *Unknown*. Without a limit, an MHC would delete all three Machines at once, even though nothing was wrong with them. During a wider outage it could delete half the cluster.

`maxUnhealthy` prevents this. If the number of unhealthy Machines is more than this value, the MHC **short circuits**: it remediates nothing and sets its `RemediationAllowed` condition to False. You can write it as a number, like `3`, or as a percentage of the selected Machines, like `40%`.

> **Note**
> 
> Short circuiting is a signal, not a fix. Alert on it. When an MHC stops itself, something bigger than one bad server is going on, and a human needs to look.

---

## 5. Commands You Will Use

The outputs below are from Kartik's cluster; your values will differ.

#### List health checks

```bash
oc apply -f worker-health.yaml
oc get machinehealthcheck -n openshift-machine-api
```

*The short name `mhc` also works. The first entry is created by OpenShift itself for spot instances.*

```plaintext
machinehealthcheck.machine.openshift.io/worker-health created
NAME                              MAXUNHEALTHY   EXPECTEDMACHINES   CURRENTHEALTHY
machine-api-termination-handler   100%           0                  0
worker-health                     3              9                  9
```

#### Read its status

```bash
oc get mhc worker-health -n openshift-machine-api -o yaml | sed -n '/^status:/,$p'
```

```plaintext
status:
  conditions:
  - lastTransitionTime: "2026-11-18T21:42:07Z"
    status: "True"
    type: RemediationAllowed
  currentHealthy: 9
  expectedMachines: 9
  remediationsAllowed: 3
```

#### See what it decided

```bash
oc logs -n openshift-machine-api deployment/machine-api-controllers -c machine-healthcheck-controller --since=30m
```

*The controller logs each Machine it finds unhealthy and each remediation it starts.*

#### Pause and resume during maintenance

```bash
oc annotate mhc worker-health -n openshift-machine-api cluster.x-k8s.io/paused=""
oc annotate mhc worker-health -n openshift-machine-api cluster.x-k8s.io/paused-
```

*The first line pauses remediation. The second removes the annotation and resumes it.*

---

## 6. Choosing Timeouts, and Living With Upgrades

Timeouts are where most teams get MHCs wrong. Kartik's first attempt used 60 seconds. The next cluster update rebooted each worker to apply a new machine config, a reboot took about four minutes, and the MHC deleted a perfectly good worker in the middle of the update. It was replaced, but the update took 40 minutes longer than it should have.

| Situation | What happens to the node | What to do |
|---|---|---|
| Planned reboot for a cluster update | NotReady for a few minutes | Keep timeouts above your normal reboot time |
| Long bare metal firmware boot | NotReady for longer than usual | Pause the MHC during the upgrade |
| Kernel hang or dead instance | Unknown until someone acts | Let the MHC remediate after the timeout |
| Zone network outage | Many nodes Unknown together | maxUnhealthy stops remediation |
| Instance boots but never joins | No node at all | nodeStartupTimeout catches it |

A good starting point is a timeout of at least 300 seconds, measured against how long your nodes really take to reboot. Check that on your own cluster by watching `oc get nodes -w` during an update.

---

## 7. Kartik's Nights, Fixed Properly

With the 300 second version in place, the next hang went very differently.

![Timeline of the next incident in two rows. First row: at 03:02 a worker hangs and its Ready condition goes Unknown. At 03:07 the timeout passes after 300 seconds unhealthy, highlighted in yellow. The MHC deletes the Machine because the count is within maxUnhealthy, also yellow. Second row: the instance is terminated and pods are rescheduled. A new Machine is created and the MachineSet is back to 3. At 03:14 the new node is Ready, shown as the outcome, and nobody was paged.](../images/openshift-machinehealthchecks/1796030155558-948414024.png)

*Twelve minutes, zero humans. The page now fires only if the MHC short circuits.*

1. **Apply the MHC:** one object covering all worker Machines, as in the YAML above.
2. **Rehearse safely:** on a staging cluster, stop the kubelet on one worker with `oc debug node/NAME` then `chroot /host systemctl stop kubelet`, and watch the Machine get replaced.
3. **Measure reboots:** during a staging update, time how long nodes stay NotReady and keep the timeout well above it.
4. **Change the alerts:** page on `RemediationAllowed` being False, not on every NotReady node.
5. **Write the runbook:** how to pause the MHC for bare metal or risky maintenance, and how to resume it.

> 💡 **What actually changed**
> 
> Kartik did not make the servers more reliable. Hangs still happen about as often. What changed is that the cluster now spends about 12 minutes short of capacity instead of 46, and the on call engineer sleeps through it. The pager is saved for the rare night when many nodes fail together.

---

## 8. Common Myths

**✅ Pros**

- Reality: by default an MHC deletes the Machine and the MachineSet replaces it; it does not repair the server.
- Reality: maxUnhealthy exists so a network outage does not wipe out healthy nodes.
- Reality: only Machines owned by a MachineSet get remediated by deletion.
- Reality: an MHC acts on node conditions, not on pod crashes or app errors.

**❌ Cons**

- Myth: a MachineHealthCheck fixes a broken node in place.
- Myth: more aggressive remediation is always safer.
- Myth: an MHC can protect any node, even ones added by hand.
- Myth: an MHC restarts nodes when an application keeps crashing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Timeouts shorter than a reboot | Healthy nodes are deleted during updates | Use 300s or more, measured on your cluster |
| No maxUnhealthy limit | A zone outage deletes many good nodes | Set a number or percentage, about one zone |
| Selector written with node labels | The MHC matches no Machines | Select on Machine labels such as machine-role |
| Ignoring the short circuit | Nobody notices remediation has stopped | Alert on RemediationAllowed being False |
| Leaving it active during bare metal upgrades | Slow boots trigger needless reprovisioning | Pause with the paused annotation, then resume |

---

## 10. Interview Questions on This Topic

SRE and OpenShift admin interviews love this topic because it mixes automation with judgement.

| Question | What a strong answer includes |
|---|---|
| What does a MachineHealthCheck do? | Watches node conditions for selected Machines, deletes unhealthy ones so the MachineSet replaces them |
| What is maxUnhealthy for? | Short circuit that stops remediation when too many fail at once, such as a zone outage |
| How do you pick the timeout? | Longer than a normal reboot during updates, usually 300s or more |
| Which Machines can it remediate? | Machines owned by a MachineSet; external remediation for bare metal |
| How do you stop it during maintenance? | cluster.x-k8s.io/paused annotation, then remove it |

#### A weak answer and a strong one

> A MachineHealthCheck checks if nodes are healthy and restarts them if they are not.

> An MHC selects Machines by label and watches their node conditions. If Ready stays False or Unknown longer than the timeout, it deletes the Machine and the MachineSet creates a new one. We use 300 second timeouts because updates reboot nodes for about four minutes, and maxUnhealthy of 3 out of 9 so a zone outage short circuits instead of deleting good nodes. We page on the short circuit, not on single node failures.

The strong answer explains the mechanism, justifies the numbers and shows how alerting changed.

---

## 11. Try This Today

You can practise this for free, and safely.

- **Write and lint:** save the MHC from this lesson and check it with `yamllint` and `kubeconform -ignore-missing-schemas`. Then write a second MHC that only selects one MachineSet, using the `cluster-api-machineset` label.
- **Read the schema:** on any OpenShift cluster with the Machine API enabled, run `oc explain machinehealthcheck.spec` and find unhealthyConditions, maxUnhealthy and nodeStartupTimeout.
- **Do the maths:** for a cluster of 12 workers in 3 zones, choose a maxUnhealthy value and a timeout, and write one sentence defending each.
- **Plan an alert:** write the alert rule description you would want: what condition fires it, who it pages and the first command the on call engineer should run.

---

## 12. Key Takeaways

- A MachineHealthCheck watches node conditions for Machines picked by a label selector.
- When a condition lasts past its timeout, it deletes the Machine and the owning MachineSet creates a replacement.
- maxUnhealthy is a safety brake that stops remediation during outages bigger than one server.
- Timeouts must be longer than normal reboots, and you can pause an MHC with the cluster.x-k8s.io/paused annotation.
- Page on the short circuit, not on every NotReady node.
- Next up is **Worker nodes**, which looks at what actually runs on the hosts these Machines create and how to manage them day to day.
