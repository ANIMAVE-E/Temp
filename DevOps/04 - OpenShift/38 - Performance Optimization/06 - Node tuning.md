# Node tuning

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-tuning

Vanya was a platform engineer at a sports streaming company in Bengaluru. During the IPL final, the live scoreboard and highlights API served about 1.8 lakh concurrent viewers, all through three OpenShift infra nodes that ran the ingress router pods. At 8:40 PM, in the last two overs, about 6% of requests started failing. Viewers saw a frozen score for 11 minutes, exactly when nobody wanted to look away.

The node logs showed one line again and again: `nf_conntrack: nf_conntrack: table full, dropping packet`. The kernel's connection tracking table on each router node was capped at 262,144 entries, and the traffic needed far more. An engineer on the call SSHed into the three nodes and ran `sysctl -w` to raise the limit. The errors stopped within a minute.

Two weeks later the cluster was upgraded, every node rebooted, and the manual change quietly disappeared. At the next big match the same error came back. That is when Vanya learnt the OpenShift way to tune nodes: describe the settings once, attach them to the right nodes by label, and let an operator keep them in place through reboots and upgrades.

![Map of this topic. At the top is a black header node, Node tuning, pointing into a dashed box with six parts. Node Tuning Operator, one tuned pod per node. Built in profiles, openshift-node and friends. Custom Tuned CR, with profile and recommend sections. Matching nodes with labels and priority. Vanya at work, the IPL final drops. And interview questions, what they really ask.](../images/openshift-node-tuning/1796029164882-674313279.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Tuning Means on OpenShift

> 💡 **In one line**
> 
> Node tuning on OpenShift is changing host level settings such as kernel parameters, sysfs values and CPU behaviour through the Node Tuning Operator, which applies TuneD profiles to chosen nodes and keeps them applied across reboots and upgrades.

On a plain RHEL server you might edit `/etc/sysctl.d/` files or run `tuned-adm profile throughput-performance`. On OpenShift, nodes run Red Hat Enterprise Linux CoreOS (RHCOS), which is managed by operators. Manual edits drift, get lost on upgrade and are invisible to the next engineer. So OpenShift gives you one supported path for most runtime host tuning: the **Node Tuning Operator** (NTO).

NTO is installed by default on every OpenShift 4 cluster. It is built on **TuneD**, the same tuning daemon RHEL uses, so the profile syntax is the same one RHEL admins already know.

---

## 2. How the Node Tuning Operator Works

![How node tuning flows, top to bottom. You apply a Tuned CR as YAML. The Node Tuning Operator, highlighted in yellow, picks a profile for each node. It writes a Profile object, one per node, with status. The tuned pod on that node runs the TuneD daemon. The TuneD daemon changes the host kernel: sysctl, sysfs and CPU settings, shown as the black final node.](../images/openshift-node-tuning/1796029166241-658423760.png)

*You describe the tuning once; the operator and a pod on every node do the rest.*

- **Tuned CR:** a custom resource in the `openshift-cluster-node-tuning-operator` namespace. It holds profiles and rules for which nodes get them. A CR named `default` ships with the cluster.
- **Operator:** the `cluster-node-tuning-operator` pod. It reads every Tuned CR and decides one profile per node.
- **Profile object:** one per node, named after the node. It records the chosen profile and whether it applied.
- **tuned pods:** a DaemonSet runs one `tuned` pod on every node. Each pod runs TuneD and changes that host's settings.

A quick health check is the cluster operator itself. On an OpenShift 4.18 cluster the output looks like this; your version will differ.

```bash
oc get clusteroperator node-tuning
```

```plaintext
NAME          VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
node-tuning   4.18.12   True        False         False      12d     Cluster version is "4.18.12"
```

---

## 3. The Built In Profiles

The `default` Tuned CR gives every node a sensible profile. Do not edit it; the operator resets it. You build on it instead.

| Profile | Given to | What it is for |
|---|---|---|
| openshift-control-plane | nodes with the master or infra role label | control plane and infra services, priority 30 |
| openshift-node | all other nodes | general worker settings, priority 40 |
| throughput-performance | stock TuneD profile the OpenShift ones build on | high throughput servers |
| latency-performance | stock TuneD profile you can include | lower latency at the cost of power |
| network-latency | stock TuneD profile you can include | latency profile plus network tweaks |

Each profile is an INI style text with sections such as `[main]`, `[sysctl]`, `[sysfs]`, `[vm]` and `[cpu]`. The `include=` line lets one profile start from another and only add what is different.

---

## 4. Seeing Which Profile Each Node Got

The Profile objects answer the most common question: what is actually applied on this node?

```bash
oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator
```

```plaintext
NAME       TUNED                     APPLIED   DEGRADED   AGE
infra-1    openshift-control-plane   True      False      212d
infra-2    openshift-control-plane   True      False      212d
infra-3    openshift-control-plane   True      False      212d
master-0   openshift-control-plane   True      False      212d
worker-1   openshift-node            True      False      212d
```

- **TUNED:** the profile the operator picked for that node.
- **APPLIED:** True once TuneD has applied it on the host.
- **DEGRADED:** True if some setting failed, for example a sysctl name the kernel does not know.

---

## 5. Writing a Custom Tuned CR

Here is the profile Vanya wrote for the router nodes. It keeps everything the infra nodes already had and adds three network settings.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: ingress
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: openshift-ingress
      data: |
        [main]
        summary=Router nodes that carry heavy live traffic
        include=openshift-control-plane

        [sysctl]
        net.netfilter.nf_conntrack_max=1048576
        net.ipv4.ip_local_port_range="1024 65535"
        net.ipv4.tcp_tw_reuse=1
  recommend:
    - match:
        - label: tuned.openshift.io/ingress-node-label
      priority: 20
      profile: openshift-ingress
```

*ingress-tuned.yaml*

- **profile.name:** the name nodes will show in the TUNED column.
- **include=openshift-control-plane:** infra nodes get this profile by default, so including it keeps those settings and layers the new ones on top.
- **[sysctl]:** raises the conntrack table to about a million entries, widens the source port range for the router's connections to backends and lets the kernel reuse sockets in TIME_WAIT for new outgoing connections.
- **recommend.match:** applies the profile to any node carrying the label `tuned.openshift.io/ingress-node-label`, with any value.
- **priority:** lower numbers win. 20 beats the default 30 and 40.

> **Note**
> 
> Each conntrack entry uses a few hundred bytes of kernel memory, so a full table of a million entries costs a few hundred MB. That was fine on 32 GiB infra nodes; check memory before copying large values to small nodes.

---

## 6. How a Node Picks Its Profile

![How the operator picks a profile for a node, top to bottom. It reads the labels of node infra-1. First yellow question: does the node have the ingress tuning label? If yes, openshift-ingress with priority 20 wins, shown as the black final node. If no, second yellow question: does it have the master or infra role label? If yes, it gets openshift-control-plane with priority 30. If no, it gets openshift-node with priority 40.](../images/openshift-node-tuning/1796029167096-122144831.png)

*All matching rules are compared, and the lowest priority number wins.*

Matching is by node label, so rolling the profile out is just labelling nodes:

```bash
oc apply -f ingress-tuned.yaml
oc label node infra-1 infra-2 infra-3 tuned.openshift.io/ingress-node-label=
```

```plaintext
tuned.tuned.openshift.io/ingress created
node/infra-1 labeled
node/infra-2 labeled
node/infra-3 labeled
```

If two matching rules share the same priority, which profile wins is hard to predict, so always give custom rules a clear unique priority. For settings that need a reboot, such as kernel boot arguments in a `[bootloader]` section, match with `machineConfigLabels` instead of node labels, so the Machine Config Operator can roll the change out pool by pool.

---

## 7. Verifying the Change

Never assume a tuning change worked. Check three places: the Profile object, the tuned pod log and the host itself.

```bash
oc get profiles.tuned.openshift.io infra-1 -n openshift-cluster-node-tuning-operator
oc logs -n openshift-cluster-node-tuning-operator tuned-7xk2p | grep applied
oc debug node/infra-1 -- chroot /host sysctl net.netfilter.nf_conntrack_max net.ipv4.ip_local_port_range
```

*Replace tuned-7xk2p with the tuned pod running on infra-1. `oc get pods -n openshift-cluster-node-tuning-operator -o wide` shows which pod is on which node.*

```plaintext
NAME      TUNED               APPLIED   DEGRADED   AGE
infra-1   openshift-ingress   True      False      212d
2026-11-18 16:02:41,118 INFO     tuned.daemon.daemon: static tuning from profile 'openshift-ingress' applied
Starting pod/infra-1-debug-q8m4t ...
To use host binaries, run `chroot /host`
net.netfilter.nf_conntrack_max = 1048576
net.ipv4.ip_local_port_range = 1024	65535

Removing debug pod ...
```

If DEGRADED is True, read the tuned pod log. The usual causes are a typo in a sysctl name or a setting that the kernel or the cloud VM does not support.

---

## 8. Vanya's Fix, Step by Step

1. **Confirm the cause:** counted live entries with `sysctl net.netfilter.nf_conntrack_count` on a router node during a league match: about 240,000 against a limit of 262,144.
2. **Remove the drift:** listed every manual change made over SSH, so nothing outside Git would fight the new profile.
3. **Write the Tuned CR:** the `ingress` profile above, stored in the platform Git repository and applied by Argo CD.
4. **Label the router nodes:** all three infra nodes got `tuned.openshift.io/ingress-node-label`.
5. **Verify:** Profile showed APPLIED True, the log showed the profile applied, and the host showed 1048576.
6. **Prove it survives:** drained and rebooted infra-2 on purpose and checked the value again after it came back.
7. **Watch it:** added an alert when conntrack usage passes 75% of the limit.

At the next playoff match the router nodes peaked at about 610,000 tracked connections. No packets were dropped, and the scoreboard API stayed under 0.1% errors through the final over.

> 💡 **Why the operator matters**
> 
> The setting Vanya used was the same one the engineer typed over SSH. The difference was where it lived. A Tuned CR is declared, reviewed in Git, matched to nodes by label and reapplied by a pod on every boot, so a cluster upgrade can no longer erase it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the Node Tuning Operator reapplies settings after every reboot and upgrade.
- Reality: you include the default profile and add only your changes.
- Reality: labels decide exactly which nodes get a profile.
- Reality: Profile objects show what is applied on each node at a glance.

**❌ Cons**

- Myth: sysctl -w over SSH is a fine permanent fix.
- Myth: you should edit the default Tuned CR directly.
- Myth: a Tuned CR changes every node in the cluster.
- Myth: you must SSH into each node to see what is tuned.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tuning nodes by hand over SSH | Settings vanish on reboot or upgrade | Put them in a Tuned CR |
| Not including the default profile | Node loses the settings OpenShift relies on | Start with include=openshift-node or openshift-control-plane |
| Two rules with the same priority | Unclear which profile a node gets | Give each custom rule a unique, lower number |
| Huge values copied from a blog | Kernel memory wasted or DEGRADED status | Size from measured usage and check node memory |
| Boot options matched by node label | Reboot needed but not coordinated | Use machineConfigLabels for bootloader changes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you tune nodes on OpenShift? | Node Tuning Operator, Tuned CRs, TuneD daemon in a tuned pod on every node |
| How does a node get a profile? | recommend rules matched by node label or machineConfigLabels, lowest priority number wins |
| How do you check what is applied? | Profile objects with TUNED, APPLIED, DEGRADED, plus tuned pod logs and oc debug |
| Why not sysctl -w on the node? | Not persistent, not reviewed, lost on upgrade, invisible to others |
| Why include a default profile? | Keeps OpenShift's base settings and layers only your changes on top |

#### A weak answer and a strong one

> I would SSH into the node and change the sysctl, then add it to /etc/sysctl.conf so it stays.

> On OpenShift I use the Node Tuning Operator. I write a Tuned CR whose profile includes openshift-control-plane or openshift-node and adds only the sysctls I need, then match it to nodes with a label and a priority below the defaults. I check the Profile objects for APPLIED and DEGRADED and confirm on the host with oc debug. We fixed conntrack drops on our router nodes this way, and the setting survived the next upgrade.

The strong answer uses the supported tool, explains matching and verification, and ends with a real result.

---

## 11. Try This Today

You need cluster admin access, so use OpenShift Local (CRC), which is free with a Red Hat developer account. Allow about 30 minutes, most of it for the first start.

- **Start the cluster:** `crc start`, then log in as kubeadmin with the command it prints.
- **See the default:** `oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator` should show `openshift-control-plane` for the single node.
- **Apply a lab profile:** save the YAML below as `lab-tuned.yaml`, run `oc apply -f lab-tuned.yaml`, then label the node with `oc label node crc tuned.openshift.io/lab=`. Use `oc get nodes` if your node has a different name.
- **Verify:** check that the TUNED column now shows `openshift-lab` and run `oc debug node/crc -- chroot /host sysctl net.core.somaxconn`.
- **Clean up:** `oc delete tuned lab -n openshift-cluster-node-tuning-operator` and `oc label node crc tuned.openshift.io/lab-`, then watch the profile switch back.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: lab
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: openshift-lab
      data: |
        [main]
        summary=Practice profile for OpenShift Local
        include=openshift-control-plane

        [sysctl]
        net.core.somaxconn=8192
  recommend:
    - match:
        - label: tuned.openshift.io/lab
      priority: 20
      profile: openshift-lab
```

*lab-tuned.yaml*

---

## 12. Key Takeaways

- The Node Tuning Operator applies TuneD profiles to nodes and keeps them applied through reboots and upgrades.
- Tuned CRs hold profiles plus recommend rules; nodes are matched by label, and the lowest priority number wins.
- Custom profiles should include openshift-node or openshift-control-plane and add only what is different.
- Profile objects, tuned pod logs and oc debug together prove a change really landed.
- Manual sysctl changes over SSH are temporary fixes that drift and disappear.
- Next up is **Kernel tuning**, which goes deeper into which kernel parameters matter for OpenShift workloads and how to change them safely, from node sysctls to pod level sysctls.
