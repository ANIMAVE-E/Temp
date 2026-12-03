# Cluster upgrades

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-upgrades

Advik looked after the OpenShift platform at a broadband provider in Ahmedabad. The cluster ran on VMware vSphere with 3 control plane nodes and 10 workers, and it hosted the self care portal used by about 1.2 lakh subscribers to pay bills and raise tickets. It was on 4.18, and the security team wanted it on 4.20 before the year closed. Advik booked a Sunday window from 1 AM to 5 AM.

At 1:05 AM Advik ran `oc adm upgrade --to=4.20.6` and the command refused, because 4.20 was not an available update from 4.18. Advik switched to a 4.19 channel instead and started again. The control plane finished by 2:40 AM, but at 3:30 AM the worker pool stopped moving. Worker-4 could not drain because a Redis PodDisruptionBudget allowed zero disruptions. The window ended with four workers on the old version, one cordoned, and the portal running on reduced capacity until 8:10 AM. Support took about 600 calls that morning, and 4.20 was still a whole second weekend away.

![Map of this topic. A black header node, Cluster upgrades, points to six parts in a dashed box. How updates work, the CVO, the release image and the graph. Running the update, oc adm upgrade. Channels and paths, stable, fast and eus. Upgrade night, Advik's stuck worker. Before you start, checks and an etcd backup. Interview questions, what they really ask.](../images/openshift-cluster-upgrades/1796030188797-294823419.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Cluster Upgrade Is in OpenShift 4

> 💡 **In one line**
> 
> An OpenShift cluster upgrade, which Red Hat calls an update, moves the whole platform, from etcd and the API server to the operating system on every node, to a new tested release image, driven by the Cluster Version Operator one supported step at a time.

In OpenShift 4 you do not upgrade components one by one. Red Hat ships a **release image**, a single container image that lists the exact versions of every platform component and its manifests. You tell the cluster which release you want, and the **Cluster Version Operator** (CVO) does the rest. It applies the manifests in a fixed order, each cluster operator upgrades its own part, and the **Machine Config Operator** (MCO) finally rolls the new Red Hat Enterprise Linux CoreOS image to every node.

Versions look like `4.20.6`. The middle number is the *minor* version, which brings a new Kubernetes release (4.20 ships Kubernetes 1.33). The last number is the *z-stream*, which carries bug and security fixes. Z-stream updates are routine. Minor updates need planning.

![How an update flows, in two rows. Top row from left to right: the update graph, which lists safe paths per channel. ClusterVersion, shown in black, where desiredUpdate is set. The CVO, highlighted in yellow, which pulls the release image. An arrow goes down to the second row: operators update, etcd and the API first, then the rest. The MCO, highlighted in yellow, rolls out the new OS and config. Finally, in black, nodes update, masters first and then workers.](../images/openshift-cluster-upgrades/1796030190527-143605282.png)

*You set one field. The CVO, the operators and the MCO carry the change through every layer.*

---

## 2. Channels and Update Paths

The cluster asks Red Hat's update service which versions it may move to. The answer depends on the **channel** you subscribe to and on the update graph, which only contains paths Red Hat has tested.

| Channel | What it contains | Who uses it |
|---|---|---|
| candidate-4.20 | Release candidates and new builds, before full support | Test clusters checking what is coming |
| fast-4.20 | Supported GA releases as soon as they ship | Teams that want fixes quickly and accept less field data |
| stable-4.20 | The same GA releases, promoted after more data from fast | Most production clusters |
| eus-4.20 | Releases for Extended Update Support on even minors | Production that moves from one even minor to the next |

- **One minor at a time:** a cluster on 4.18 must pass through 4.19 to reach 4.20. Skipping minors is not supported, which is why Advik's first command was refused.
- **No rollback:** OpenShift does not support going back to an older version. If an update goes badly, you fix forward or, as a last resort, restore from an etcd backup.
- **Conditional updates:** some edges are known to hit a bug on certain clusters. `oc adm upgrade` lists them as not recommended, with the reason, and `--include-not-recommended` shows them.
- **Upgradeable=False:** a condition on ClusterVersion that blocks minor updates (z-stream still works) until you fix what it reports.

---

## 3. Before You Start: Prechecks

Most failed upgrades fail because of something that was already broken. A ten minute check before the window saves hours inside it. Advik now runs this script every time.

```bash
#!/usr/bin/env bash
set -uo pipefail

fail=0

echo "== Cluster version"
oc get clusterversion version -o jsonpath='{.status.desired.version}{"  channel="}{.spec.channel}{"\n"}'

echo "== Cluster operators not healthy"
bad_co=$(oc get co --no-headers | awk '$3 != "True" || $4 != "False" || $5 != "False"')
if [[ -n "$bad_co" ]]; then echo "$bad_co"; fail=1; else echo "none"; fi

echo "== Machine config pools not updated"
bad_mcp=$(oc get mcp --no-headers | awk '$3 != "True" || $4 != "False" || $5 != "False"')
if [[ -n "$bad_mcp" ]]; then echo "$bad_mcp"; fail=1; else echo "none"; fi

echo "== Nodes not Ready or cordoned"
bad_nodes=$(oc get nodes --no-headers | awk '$2 != "Ready"')
if [[ -n "$bad_nodes" ]]; then echo "$bad_nodes"; fail=1; else echo "none"; fi

echo "== PodDisruptionBudgets that allow 0 disruptions"
oc get pdb -A --no-headers | awk '$5 == 0 {print $1"/"$2}'

echo "== Upgradeable condition"
oc get clusterversion version -o jsonpath='{range .status.conditions[?(@.type=="Upgradeable")]}{.status}{"  "}{.message}{"\n"}{end}'

exit "$fail"
```

*precheck.sh: operators must be Available True, Progressing False, Degraded False; pools must be UPDATED; nodes must be plain Ready; PDBs with 0 allowed disruptions will block drains.*

On Advik's cluster, run the week before the second attempt, the output looked like this; your names will differ.

```plaintext
== Cluster version
4.18.24  channel=eus-4.20
== Cluster operators not healthy
none
== Machine config pools not updated
none
== Nodes not Ready or cordoned
none
== PodDisruptionBudgets that allow 0 disruptions
portal/redis
== Upgradeable condition

```

Nothing printed under the last heading means there is no Upgradeable condition set, so nothing blocks a minor update. The `portal/redis` line is exactly what broke the first night. The fix was a budget that lets one pod go at a time:

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: redis
  namespace: portal
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: redis
```

*maxUnavailable: 1 keeps the app protected but lets the MCO drain nodes one at a time.*

#### Take an etcd backup

```bash
oc debug --as-root node/master-0 -- chroot /host /usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*Runs the backup script on one control plane node. Copy the files off the node afterwards.*

```plaintext
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-29_221504.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

Also check for deprecated APIs that the next Kubernetes version removes. `oc get apirequestcounts` shows which removed APIs are still being called, and by whom.

---

## 4. Running the Update

The main command is `oc adm upgrade`. Without arguments it shows where you are and where you can go. This output is from a 4.19 cluster on the stable-4.20 channel.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.19.17

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.20 (available channels: candidate-4.19, candidate-4.20, eus-4.20, fast-4.19, fast-4.20, stable-4.19, stable-4.20)

Recommended updates:

  VERSION     IMAGE
  4.20.6      quay.io/openshift-release-dev/ocp-release@sha256:51ac56481127e35fcb308fed011c8d5894acff4a27ca6ee8e4497fc95a8e25f2
```

```bash
oc adm upgrade channel stable-4.20
oc adm upgrade --to=4.20.6
```

*The first sets the channel. The second sets spec.desiredUpdate on ClusterVersion, which starts the update. `--to-latest` picks the newest recommended version instead.*

Under the hood both commands just edit one object. This is what ClusterVersion looks like after them:

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterVersion
metadata:
  name: version
spec:
  channel: stable-4.20
  clusterID: 6b623de9-ce7a-516a-f9e3-d0419b6e1796
  desiredUpdate:
    version: 4.20.6
```

*The web console does the same from Administration, Cluster Settings.*

#### Watch it move

```bash
oc get clusterversion
oc get mcp
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.17   True        True          24m     Working towards 4.20.6: 512 of 903 done (56% complete), waiting on network

NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-cbed83c3ffd550f16cea12dd9edcb133   True      False      False      3              3                   3                     0                      412d
worker   rendered-worker-f639b83f4d41a1df45da11b03b615f53   True      False      False      10             10                  10                    0                      412d
```

> **Note**
> 
> The update is finished only when ClusterVersion shows the new version with PROGRESSING False, every cluster operator reports the new version, and every MachineConfigPool shows UPDATED True. The worker pool often finishes an hour or more after the control plane.

---

## 5. How Nodes Get Updated

When the MCO reaches the node layer, it walks each pool. The master pool goes first, then the worker pool. For each node it cordons, drains, writes the new config and OS image, reboots, waits for Ready and uncordons. The pool's `maxUnavailable` setting, 1 by default, decides how many nodes update at once.

```bash
oc patch mcp worker --type merge -p '{"spec":{"maxUnavailable":2}}'
oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'
```

*Update two workers at a time if you have spare capacity. Pausing a pool holds its nodes on the old config until you unpause it.*

If a drain cannot evict a pod, the MCO keeps retrying. After about an hour it fires the `MCCDrainError` alert. That is what Advik should have been watching for at 3:30 AM.

---

## 6. Two Minors in One Window: Control Plane Only Updates

Between two even numbered EUS releases, such as 4.18 and 4.20, OpenShift supports a **Control Plane Only update**. You pause the worker pool, update the control plane through 4.19 to 4.20, then unpause. Workers skip 4.19 and reboot only once.

![Control Plane Only update in two rows. Top row from left to right: pause workers, the worker pool is paused. Update to 4.19, control plane only, highlighted in yellow. Admin ack, after API removals are checked. An arrow goes down to the second row: update to 4.20, control plane only, highlighted in yellow. Unpause workers, which reboot once each. Finally, in black, all nodes on 4.20 with pools UPDATED.](../images/openshift-cluster-upgrades/1796030192187-572064279.png)

*Workers wait on the old version while the control plane takes two steps, then catch up in a single reboot.*

1. Run the prechecks and take an etcd backup.
2. Pause the worker pool: `oc patch mcp worker --type merge -p '{"spec":{"paused":true}}'`.
3. Set the channel: `oc adm upgrade channel eus-4.20`, then `oc adm upgrade --to=4.19.17` (use the version your cluster recommends).
4. When ClusterVersion reports 4.19, read `oc -n openshift-config-managed get configmap admin-gates -o yaml` and acknowledge the gate it lists in the `admin-acks` config map in `openshift-config` after checking for removed APIs.
5. Update to 4.20: `oc adm upgrade --to=4.20.6`, and wait for the master pool to show UPDATED.
6. Unpause the worker pool and watch `oc get mcp worker` until UPDATED is True.

A pool cannot stay paused forever. Certificate rotation for nodes is held up while it is paused, so finish the full sequence in the same window or soon after.

---

## 7. Advik's Second Attempt

Two weeks later Advik tried again with a plan: prechecks clean, the Redis budget fixed, an etcd backup copied off the cluster, the worker pool paused, `maxUnavailable` set to 2 and the `MCCDrainError` alert routed to the on call phone.

The control plane went 4.18 to 4.19 to 4.20 in 2 hours 30 minutes. The workers rebooted once each, two at a time, in 70 minutes. The portal stayed up the whole time and the support line logged zero upgrade calls.

> 💡 **What changed**
> 
> The commands were almost the same. What changed was respecting the update path, fixing blockers before the window and treating the worker pool as part of the upgrade instead of an afterthought.

---

## 8. Common Myths

**✅ Pros**

- Reality: every minor version must be passed through, even with EUS.
- Reality: OpenShift does not support downgrades; plan to fix forward.
- Reality: the update is done only when every pool reports UPDATED.
- Reality: z-stream updates are routine and should happen every few weeks.

**❌ Cons**

- Myth: you can jump from 4.18 straight to 4.20 with one command.
- Myth: if something breaks you can roll back to the old version.
- Myth: once the console shows the new version, the upgrade is over.
- Myth: updates are risky, so it is safer to wait a year.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping prechecks | A degraded operator stalls the update halfway | Run the precheck script and fix every line first |
| PDBs with zero allowed disruptions | Worker drains hang for hours | Use maxUnavailable: 1 or enough replicas |
| Using --force or --to-image to skip checks | Unsupported path, possible broken cluster | Only take recommended updates from the channel |
| No etcd backup | No way out if the control plane breaks | Back up etcd before every minor update |
| Leaving a pool paused | Node certificates and fixes stop rolling out | Unpause as soon as the control plane is done |

---

## 10. Interview Questions on This Topic

Upgrades are a favourite topic in OpenShift admin interviews because they test operators, nodes and planning together.

| Question | What a strong answer includes |
|---|---|
| How does an OpenShift 4 upgrade work? | Release image, CVO applies manifests, operators update, MCO rolls nodes pool by pool |
| Difference between stable, fast and eus channels? | Same GA builds, stable after more data, eus for even minor to even minor |
| Can you roll back an upgrade? | No downgrade support; fix forward, etcd restore as last resort |
| The worker pool is stuck. What do you check? | oc get mcp, MCCDrainError, PDBs, cordoned nodes, machine-config-controller logs |
| How do you go from 4.18 to 4.20 with one worker reboot? | Control Plane Only update with the worker pool paused |

#### A weak answer and a strong one

> You click Update in the console and wait for it to finish.

> You pick a channel, check the recommended updates and prechecks, back up etcd, then set desiredUpdate. The CVO applies the release image, operators update in order, and the MCO cordons, drains and reboots nodes pool by pool. I moved a cluster from 4.18 to 4.20 with the worker pool paused so workers rebooted once, after fixing a PDB that had blocked our first attempt.

The strong answer explains the mechanism, mentions the safety steps and shows real experience with a failure.

---

## 11. Try This Today

A full OpenShift update needs a real cluster, but you can practise every read only step for free.

- **Get a cluster:** install OpenShift Local with `crc setup` and `crc start`. It runs a single node cluster on your laptop.
- **Read the state:** run `oc get clusterversion`, `oc adm upgrade`, `oc get co` and `oc get mcp` and note what each shows.
- **Run the precheck:** save the script above as precheck.sh, run it and explain every line of output.
- **Explore the graph:** open the Red Hat OpenShift Update Graph tool in the customer portal, pick 4.18 to 4.20 and see the paths it suggests.

OpenShift Local is not meant to be updated in place, so stop at reading. The point is to get fluent with the signals before you touch production.

---

## 12. Key Takeaways

- An OpenShift 4 update moves the whole platform to one release image, driven by the CVO.
- Pick the channel deliberately, go one minor at a time and accept only recommended updates.
- Prechecks, PDB fixes and an etcd backup prevent most upgrade night failures.
- The MCO cordons, drains and reboots nodes pool by pool; watch the pools, not just the version.
- Control Plane Only updates take EUS clusters across two minors with one worker reboot.
- Next up is **Cluster operators**, which explains the operators that run every part of the platform and how to read their Available, Progressing and Degraded conditions.
