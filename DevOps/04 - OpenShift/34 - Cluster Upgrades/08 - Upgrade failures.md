# Upgrade failures

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-upgrade-failures

Saanvi was the on call SRE at a health tech company in Hyderabad that runs appointment booking for about 220 clinics. Their OpenShift cluster on VMware vSphere had 3 control plane nodes and 9 workers. The update from 4.19.14 to 4.20.6 started at 6 AM on a Sunday so it would finish long before the Monday morning rush of around 18,000 bookings an hour.

The control plane finished in 70 minutes. Then the worker pool stopped at 3 of 9 nodes and turned Degraded. Saanvi restarted a few pods, refreshed the console, read forum threads about rollback and typed `oc adm upgrade --force` into the terminal before a senior colleague, Ravi, asked a simple question on the call: "What does the Degraded message actually say?" Saanvi had not read it. Two hours had gone into guessing, two workers were sitting cordoned, and the cluster was heading into Monday with less than 80% of its capacity.

![Map of this topic. A black header node, Upgrade failures, points to six parts in a dashed box. Where is it stuck, find the layer first. Stuck nodes, drains and file drift. Will not start, gates and admin acks. Saanvi's Sunday, fixed in 25 minutes. Degraded operators, webhooks and inspect. Interview questions, what they really ask.](../images/openshift-upgrade-failures/1796029697311-985689981.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Upgrade Failure Really Is

> 💡 **In one line**
> 
> An OpenShift upgrade failure is almost always an update that is blocked, not one that has broken: some precondition, operator or node cannot reach its target state, the Cluster Version Operator keeps retrying, and the fix is to find and remove the blocker so the update can roll forward.

This changes how you respond. OpenShift 4 has no automatic rollback, and Red Hat does not support rolling a cluster back to an older version as a normal operation. The Cluster Version Operator (CVO) and the Machine Config Operator (MCO) are reconcilers: they keep trying until the cluster matches the target release. When you fix what blocks them, they continue on their own, usually without you running any update command again.

So the job during a failed update is diagnosis. Find which layer is stuck, read the exact message, fix the cause, and watch the update move again.

---

## 2. Triage: Where Is It Stuck?

Every stuck update falls into one of three places. Your first two minutes should go into finding which one.

![Triage tree for a stuck update. At the top, in black, update looks stuck, read oc adm upgrade. It branches into three: not starting, check Upgradeable or ReleaseAccepted. Control plane, highlighted in yellow, an operator is Degraded. Nodes, highlighted in yellow, a pool is Degraded or slow. Each branch leads to its fix: for not starting, ack and remove old APIs. For control plane, describe the operator and run inspect. For nodes, read the daemon log, check PDBs and files.](../images/openshift-upgrade-failures/1796029703027-24396839.png)

*Find the layer first. Each layer has its own commands and its own usual causes.*

| Symptom | Where you see it | Usual cause | First fix |
|---|---|---|---|
| Minor update not offered or blocked | Upgradeable=False in oc adm upgrade | Admin ack needed, or an operator blocks the next minor | Read the reason, ack or update the operator |
| Update requested but never begins | ReleaseAccepted=False on ClusterVersion | Release image cannot be pulled or verified | Check pull access, proxy, mirror and signatures |
| Progress stuck on one operator | waiting on name, co Degraded True | Failing webhook, bad config, unhealthy pods | oc describe co, then that operator's pods |
| Pool stops, node cordoned | MCDDrainError, mcp UPDATING for hours | PodDisruptionBudget allows no evictions | Scale the app or fix its readiness |
| Pool Degraded | NodeDegraded condition on the pool | Hand edited file, failed reboot | Read the message, fix the node |

---

## 3. When the Update Will Not Start

A minor update such as 4.19 to 4.20 is blocked when the `Upgradeable` condition is False. Patch updates within the same minor version, such as 4.19.14 to 4.19.20, are not blocked by it. On Saanvi's cluster a dry run on Friday showed this:

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.19.14

Upgradeable=False

  Reason: IncompatibleOperatorsInstalled
  Message: Cluster operator operator-lifecycle-manager should not be upgraded between minor versions: ClusterServiceVersions blocking minor version upgrades to 4.20.0 or higher:
- maximum supported OCP version for clinic-sync/clinic-sync-operator.v2.3.1 is 4.19

Channel: stable-4.20
```

An installed Operator declared that it supports only up to 4.19. The fix is to update that Operator to a version that supports 4.20 first, then start the cluster update.

#### Admin acknowledgements

When a new Kubernetes version removes APIs, Red Hat adds a gate that an administrator must acknowledge. For example, the update from 4.12 to 4.13 needed this key. The gates for your cluster are listed in the `admin-gates` ConfigMap.

```bash
oc -n openshift-config-managed get configmap admin-gates -o yaml
oc get apirequestcounts -o jsonpath='{range .items[?(@.status.removedInRelease!="")]}{.status.removedInRelease}{"\t"}{.status.requestCount}{"\t"}{.metadata.name}{"\n"}{end}'
oc -n openshift-config patch configmap admin-acks --type=merge --patch '{"data":{"ack-4.12-kube-1.26-api-removals-in-4.13":"true"}}'
```

*Read the gate, find workloads still calling APIs that will be removed, and only then acknowledge.*

`apirequestcounts` tracks every API call, so you can see whether anything still uses a soon to be removed API. Migrate those manifests first; acknowledging without checking just moves the failure to the day after the update.

#### The release is never accepted

If `ReleaseAccepted` is False, the CVO could not load the new release payload. The message usually says the image could not be pulled, or its signature could not be verified. This is common behind a corporate proxy or in clusters that use a mirror registry. Fix the network path or the mirror; do not reach for `--force`, which skips signature and precondition checks and is meant only for cases Red Hat Support directs.

---

## 4. When a Cluster Operator Stays Degraded

If the CVO message keeps saying *waiting on* the same operator, or ClusterVersion shows `Failing=True`, go to that operator.

```bash
oc get co | awk 'NR==1 || $5 == "True" || $3 == "False"'
oc describe co authentication | sed -n '/Conditions:/,/Extension:/p'
```

*List only unhealthy operators, then read the full condition messages of one.*

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication   4.19.14   True        True          True       38m     OAuthServerDeploymentDegraded: Internal error occurred: failed calling webhook "validate.policy.example.com": failed to call webhook: Post "https://policy-webhook.policy-system.svc:443/validate?timeout=10s": no endpoints available for service "policy-webhook"
```

This is a classic. A third party admission webhook with `failurePolicy: Fail` had no running pods, so the API server rejected the operator's own changes. The fix is to bring the webhook pods back, or to scope the webhook with a `namespaceSelector` so it never blocks `openshift-*` namespaces.

```bash
oc get validatingwebhookconfigurations,mutatingwebhookconfigurations
oc -n policy-system get pods
oc adm inspect clusteroperator/authentication --dest-dir=inspect-auth
```

*List the webhooks, check the pods behind the failing one, and collect the operator's resources and logs into a folder.*

Other usual causes are an operator pod in CrashLoopBackOff, an expired or wrong custom certificate, or a node problem underneath the control plane. If you cannot find it in 30 minutes, run `oc adm must-gather` and open a support case with the archive attached.

---

## 5. When Nodes Will Not Update

This is where most real world update failures happen, and where Saanvi's cluster was stuck.

```bash
oc get mcp worker
oc get mcp worker -o jsonpath='{.status.conditions[?(@.type=="NodeDegraded")].message}{"\n"}'
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-4b8e2d1c7a9f3e5066d2b8c1a7e4f903   False     True       True       9              3                   3                     1                      388d

Node worker-3 is reporting: "unexpected on-disk state validating against rendered-worker-4b8e2d1c7a9f3e5066d2b8c1a7e4f903: content mismatch for file \"/etc/chrony.conf\""
```

The Machine Config Daemon checks that files it manages still match the old rendered config before it applies the new one. Someone had changed `/etc/chrony.conf` on worker 3 by hand over SSH months earlier, so the daemon refused to continue. That is a safety check, not a bug.

- **Best fix:** put the file back the way the MachineConfig defines it, and make any permanent change through a MachineConfig instead.
- **Documented shortcut:** tell the daemon to skip validation once with `oc debug node/worker-3 -- chroot /host touch /run/machine-config-daemon-force`, after you understand what was changed.

![Fixing a degraded pool, in two rows. Top row: pool Degraded, highlighted in yellow, read its message. Find the node and read its daemon log. Root cause, such as a file, a PDB or a reboot. Arrow down to the second row: fix the cause, not the symptom, highlighted in yellow. The daemon retries on its own. Finally, in black, the pool shows UPDATED with all nodes Ready.](../images/openshift-upgrade-failures/1796029704535-518806158.png)

*You fix the blocker. The daemon and the pool do the rest.*

#### A drain blocked by a disruption budget

```bash
oc get pdb -A | awk 'NR==1 || $5 == "0"'
```

```plaintext
NAMESPACE   NAME              MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
booking     booking-api-pdb   1               N/A               0                     210d
```

The booking API ran a single replica with `minAvailable: 1`, so no eviction was ever allowed. Scale it up, and change the budget to something that allows one pod to move at a time.

```bash
oc -n booking scale deployment/booking-api --replicas=3
```

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: booking-api-pdb
  namespace: booking
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: booking-api
```

*With three replicas and maxUnavailable 1, a drain can evict one pod at a time while two keep serving.*

> **Note**
> 
> Never fix a stuck drain by deleting nodes or force deleting every pod on them. That can lose data from stateful apps and turns one blocked node into an outage.

---

## 6. Saanvi's Sunday, Fixed Properly

Ravi stopped the `--force` command before it ran, and they worked through it together.

1. **Find the layer:** `oc get clusterversion` showed 4.20.6 done, so the control plane was fine. The problem was in the worker pool.
2. **Read the message:** the NodeDegraded condition named worker 3 and a content mismatch for `/etc/chrony.conf`.
3. **Fix the node:** the hand edit added an NTP server nobody needed any more, so they used the force file and let the daemon write the managed version back.
4. **Watch the next node:** worker 5 then stayed cordoned. Its daemon log showed the eviction blocked by `booking-api-pdb`.
5. **Fix the budget:** scale the booking API to 3 replicas and switch the budget to `maxUnavailable: 1`.
6. **Verify:** the pool reached UPDATED True with 9 of 9 nodes, all Ready, and no update alerts.

From reading the first message to the last node finishing took 25 minutes. Monday's rush ran on all nine workers.

> 💡 **What changed**
> 
> Saanvi stopped treating the update as something to retry or undo and started treating it as a reconciler that was blocked. Every blocker had a clear message; reading it was the whole fix.

---

## 7. Common Myths

**✅ Pros**

- Reality: most failed updates are blocked, and they continue on their own once the blocker is fixed.
- Reality: --force skips safety checks and is used only when Red Hat Support says so.
- Reality: Upgradeable False blocks minor updates only; patch updates still go through.
- Reality: the condition messages usually name the exact node, file, webhook or operator.

**❌ Cons**

- Myth: a stuck update must be cancelled and started again.
- Myth: --force is the quick way past any update error.
- Myth: Upgradeable False means the cluster can never be updated.
- Myth: update failures need deep Red Hat internals to debug.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Not reading the Degraded message | Hours go into guessing and restarting pods | Read the condition message first, every time |
| Using --force to get past errors | Safety checks are skipped and the cluster can end up in an unsupported state | Fix the reported cause or open a support case |
| Acknowledging API removals blindly | Apps break after the update when old APIs disappear | Check apirequestcounts and migrate manifests first |
| Editing node files over SSH | The daemon finds a content mismatch and stops the pool | Change node config only through MachineConfigs |
| Single replica apps with strict PDBs | Drains block forever and nodes stay cordoned | Run at least 2 replicas and allow 1 disruption |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| An update is stuck. Where do you start? | Find the layer: start, control plane or nodes, then read the exact condition message |
| What does Upgradeable False mean? | Minor updates are blocked for a stated reason such as admin ack or an incompatible Operator |
| A worker stays cordoned for an hour. Why? | Often a PDB allowing zero evictions; read the daemon log and oc get pdb |
| What is unexpected on-disk state? | A file managed by a MachineConfig was changed by hand; fix it or use the force file |
| Would you roll back a failed update? | No; fix forward, because rollback is not supported, and involve support if needed |

#### A weak answer and a strong one

> If the update fails I would roll it back, or run it again with the force flag so it goes through.

> Most update failures are blocks, not breakage. I first find the layer with oc adm upgrade, oc get co and oc get mcp. Then I read the exact message: Upgradeable False with its reason, a Degraded operator, or a NodeDegraded condition on a pool. In one update a hand edited chrony.conf stopped the worker pool and then a single replica app with a strict PDB blocked a drain. Fixing those let the MCO continue on its own. I avoid --force, and since rollback is not supported, I fix forward or open a case with must-gather.

---

## 10. Try This Today

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account.
- **Read the gates:** run `oc adm upgrade` and look for any Upgradeable condition, then view the `admin-gates` ConfigMap.
- **Find old API calls:** run the `apirequestcounts` jsonpath command from section 3 and see whether anything is listed.
- **Break a drain safely:** create a one replica deployment and a PDB with `minAvailable: 1`, then run `oc get pdb` and see ALLOWED DISRUPTIONS at 0, which is exactly what blocks a drain. Delete both when you are done.
- **Practise inspect:** run `oc adm inspect clusteroperator/ingress --dest-dir=inspect-ingress` and browse the folder it creates.

---

## 11. Key Takeaways

- Most OpenShift update failures are blocked reconcilers; fix the blocker and the update continues on its own.
- Triage first: will not start, a Degraded operator, or a pool that will not move.
- Upgradeable False blocks minor updates; read the reason, update Operators and check apirequestcounts before acking.
- Failing webhooks, hand edited node files and strict PDBs are the most common real blockers.
- Avoid --force and node deletion; collect must-gather and involve support when stuck.
- Next up is **Rollback considerations**, which explains why OpenShift updates are forward only and how to plan for the day something does go wrong.
