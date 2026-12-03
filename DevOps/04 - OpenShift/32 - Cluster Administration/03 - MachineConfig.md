# MachineConfig

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-machineconfig

Samar ran the platform team at a stock broking firm in Mumbai. The order audit service lived on OpenShift 4.16 on AWS in ap-south-1, with eight workers in a MachineSet and the cluster autoscaler allowed to add four more. Company policy said every server clock had to stay within 100 milliseconds of the two internal NTP servers, because order timestamps were checked against them. When the cluster went live, Samar opened a debug shell on each of the eight workers, edited `/etc/chrony.conf` and restarted chronyd. Twenty minutes of work, and every clock was perfect.

Then came Budget Day. Trading volume tripled by 11 AM, and the autoscaler added four new workers. Nobody touched them, so they booted with the stock chrony settings from the image, which pointed at public time servers the firewall blocked. Their clocks drifted quietly. Three days later the compliance team flagged 1,800 order records stamped up to 2.3 seconds off. The eight original nodes were fine. Only the new ones were wrong, and Samar realised a hand edit only fixes the machines you can see today. A **MachineConfig** fixes every machine, including the ones that do not exist yet.

![Map of this topic. At the top is MachineConfig. Below it are six parts in two columns: what it is, node config as YAML. Files, kernel and units, the common changes. Anatomy of the YAML, Ignition inside spec. Samar's clock drift, fixed the right way. Rendered configs, how the MCO merges. And interview questions, what they really ask.](../images/openshift-machineconfig/1796030574197-709517909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a MachineConfig Is

> 💡 **In one line**
> 
> A MachineConfig is a cluster scoped OpenShift object that describes operating system level settings for nodes, such as files, systemd units, kernel arguments and extensions, and the Machine Config Operator applies it to every node in the matching pool, including nodes created later.

OpenShift 4 nodes run **Red Hat Enterprise Linux CoreOS** (RHCOS), an image based operating system meant to be managed by the cluster, not by people logging in. You do not install packages with `dnf` or tweak files over SSH. Instead you describe the change as a MachineConfig, and the **Machine Config Operator** (MCO) rolls it out.

In the previous topic you saw that cluster configuration objects like Image and Proxy reach the nodes through the MCO too. Those are generated for you. MachineConfig is the layer you write yourself when no higher level object covers what you need, for example an NTP server, a kernel argument or a systemd drop in.

> RHCOS nodes are cattle with a recipe. The MachineConfig is the recipe.

---

## 2. Anatomy of a MachineConfig

A MachineConfig has two parts that matter. The label `machineconfiguration.openshift.io/role` says which pool it targets, usually `worker` or `master`. The `spec` says what to change.

| Field in spec | What it does | Example use |
|---|---|---|
| config | An Ignition config: files, systemd units, users | Write /etc/chrony.conf |
| kernelArguments | Extra kernel command line arguments | Huge pages, audit settings |
| extensions | Optional RHCOS packages from a supported list | usbguard or sysstat |
| kernelType | Switch kernel flavour | realtime for low latency workloads |
| fips | Enable FIPS mode | Only at install time, not later |
| osImageURL | Point nodes at a different OS image | Normally set by upgrades, not by hand |

The `config` field uses **Ignition**, the same format RHCOS reads on first boot. Two Ignition details catch everyone. File `mode` is written in decimal, so 0644 becomes 420. And file `contents` is a data URL, usually base64 encoded.

---

## 3. Rendered Configs: How the MCO Merges Them

A pool never applies your MachineConfig on its own. The MCO controller takes every MachineConfig whose role label matches the pool, merges them in lexical order of their names, and produces one combined object named `rendered-worker-` followed by a hash. When names clash on the same file, the later name wins, which is why custom configs often start with `99-`. The output below is trimmed from an OpenShift 4.16 cluster; your hashes will differ.

```bash
oc get machineconfig
```

```plaintext
NAME                                               GENERATEDBYCONTROLLER                      IGNITIONVERSION   AGE
00-master                                          5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
00-worker                                          5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
01-master-container-runtime                        5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
01-master-kubelet                                  5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
01-worker-container-runtime                        5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
01-worker-kubelet                                  5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
99-master-generated-registries                     5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
99-master-ssh                                                                                 3.2.0             188d
99-worker-generated-registries                     5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             188d
99-worker-ssh                                                                                 3.2.0             188d
rendered-master-a41f7c2e9b0d3e6f8a1c5b7d9e2f4a6c   5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             12d
rendered-worker-7d3e9b1c5a8f2e4d6b0c3a7e9f1d5b8c   5f2c8a1e7b3d9c4f6a0e2b8d1c7f3a9e5b2d4c6a   3.4.0             12d
```

Configs with a value in GENERATEDBYCONTROLLER were created by OpenShift. The `99-*-ssh` ones came from the installer. The `rendered-*` ones are the merged results. Never edit a rendered config. It gets replaced the moment any source config changes.

![How a MachineConfig reaches a node, in two rows. First row from left to right: MachineConfigs labelled with role worker. The controller merges them in name order, highlighted in yellow. The result is one hashed rendered-worker config. Second row: the Machine Config Daemon on each node sees a new desiredConfig. It cordons and drains the node, writes files and reboots. Finally the node state is Done, with the current config equal to the desired config.](../images/openshift-machineconfig/1796030575543-147956381.png)

*Many small configs become one rendered config, and a daemon on every node applies it.*

- **Machine Config Controller:** renders configs and decides which node updates next.
- **Machine Config Daemon:** a DaemonSet pod on every node that writes files, sets kernel arguments and reboots.
- **Machine Config Server:** serves the full Ignition config on port 22623 to brand new nodes when they first boot.

---

## 4. Writing a File With a MachineConfig

Here is the chrony file Samar needed. The first block is the plain file, and the second is the MachineConfig that delivers it to every worker.

```plaintext
server ntp1.tradeline.internal iburst
server ntp2.tradeline.internal iburst
driftfile /var/lib/chrony/drift
makestep 1.0 3
rtcsync
logdir /var/log/chrony
```

*chrony.conf, the content to put on every worker.*

```bash
base64 -w0 chrony.conf
```

*On Linux this prints the file as one base64 line, ready to paste after the data URL prefix.*

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-worker-chrony
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  config:
    ignition:
      version: 3.4.0
    storage:
      files:
        - path: /etc/chrony.conf
          mode: 420
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,c2VydmVyIG50cDEudHJhZGVsaW5lLmludGVybmFsIGlidXJzdApzZXJ2ZXIgbnRwMi50cmFkZWxpbmUuaW50ZXJuYWwgaWJ1cnN0CmRyaWZ0ZmlsZSAvdmFyL2xpYi9jaHJvbnkvZHJpZnQKbWFrZXN0ZXAgMS4wIDMKcnRjc3luYwpsb2dkaXIgL3Zhci9sb2cvY2hyb255Cg==

```

*99-worker-chrony.yaml. Mode 420 is decimal for 0644.*

#### Butane: the friendlier way to write it

Writing base64 and decimal modes by hand is error prone. **Butane** is the Red Hat tool that turns a readable config into a MachineConfig. You write octal modes and inline text, and Butane does the encoding.

```yaml
variant: openshift
version: 4.16.0
metadata:
  name: 99-worker-chrony
  labels:
    machineconfiguration.openshift.io/role: worker
storage:
  files:
    - path: /etc/chrony.conf
      mode: 0644
      overwrite: true
      contents:
        inline: |
          server ntp1.tradeline.internal iburst
          server ntp2.tradeline.internal iburst
          driftfile /var/lib/chrony/drift
          makestep 1.0 3
          rtcsync
          logdir /var/log/chrony

```

*99-worker-chrony.bu. The openshift variant and version decide which Ignition version Butane writes.*

```bash
butane --strict 99-worker-chrony.bu -o 99-worker-chrony.yaml
```

*The --strict flag turns warnings into errors, so typos fail early.*

---

## 5. Kernel Arguments and systemd Units

Not every change is a file. A trading engine that needs huge pages gets them through kernel arguments, which the daemon applies with a reboot.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 05-worker-kernelarg-hugepages
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  kernelArguments:
    - default_hugepagesz=1G
    - hugepagesz=1G
    - hugepages=4

```

Services are changed with systemd units or drop ins inside the Ignition config. A drop in is safer than replacing a whole unit, because the base unit from RHCOS keeps working after upgrades.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-worker-chronyd-restart
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  config:
    ignition:
      version: 3.4.0
    systemd:
      units:
        - name: chronyd.service
          dropins:
            - name: 10-restart.conf
              contents: |
                [Service]
                Restart=always
                RestartSec=10s

```

*A drop in that restarts chronyd within 10 seconds if it ever stops on a worker.*

> **Note**
> 
> Most MachineConfig changes drain and reboot each node in the pool, one at a time by default. A few, such as SSH keys for the core user and the global pull secret, are applied without a reboot. Since OpenShift 4.17 you can also declare node disruption policies in the MachineConfiguration object named cluster to say which file changes only need a service reload.

---

## 6. Applying and Verifying a Change

Apply the MachineConfig and watch the worker pool. The controller renders a new config, and nodes move to it one by one. Samar's cluster had grown to 12 workers by then; your timings and hashes will differ.

```bash
oc apply -f 99-worker-chrony.yaml
oc get mcp worker -w
```

```plaintext
machineconfig.machineconfiguration.openshift.io/99-worker-chrony created
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-7d3e9b1c5a8f2e4d6b0c3a7e9f1d5b8c   False     True       False      12             0                   0                     0                      188d
worker   rendered-worker-7d3e9b1c5a8f2e4d6b0c3a7e9f1d5b8c   False     True       False      12             1                   1                     0                      188d
worker   rendered-worker-0b8e4c2a6d9f1e3b5c7a9d2f4e6b8a1c   True      False      False      12             12                  12                    0                      188d
```

Then confirm on a node. The annotations show what config the node runs and whether the daemon is finished. A debug pod lets you check chrony without SSH.

```bash
oc get node ip-10-0-61-24.ap-south-1.compute.internal -o yaml | grep machineconfiguration.openshift.io/
oc debug node/ip-10-0-61-24.ap-south-1.compute.internal -- chroot /host chronyc sources
```

```plaintext
    machineconfiguration.openshift.io/currentConfig: rendered-worker-0b8e4c2a6d9f1e3b5c7a9d2f4e6b8a1c
    machineconfiguration.openshift.io/desiredConfig: rendered-worker-0b8e4c2a6d9f1e3b5c7a9d2f4e6b8a1c
    machineconfiguration.openshift.io/reason: ""
    machineconfiguration.openshift.io/state: Done
MS Name/IP address         Stratum Poll Reach LastRx Last sample
===============================================================================
^* ntp1.tradeline.internal       2   6   377    23   -112us[ -140us] +/- 1843us
^- ntp2.tradeline.internal       2   6   377    22   +305us[ +305us] +/- 2101us
```

The asterisk next to ntp1 means chrony has selected it as the current time source. *state: Done* and matching current and desired configs mean the node has nothing left to do.

---

## 7. Samar's Clock Drift, Fixed Properly

The real fix took 15 minutes to write and about 90 minutes of unattended rollout across 12 workers, done after market hours.

1. **Write the file once:** put the internal NTP servers in a Butane file and generate `99-worker-chrony.yaml`.
2. **Review it in Git:** a pull request lets a teammate catch a wrong server name before 12 nodes reboot.
3. **Apply after hours:** `oc apply -f` at 4 PM, once the market closed, and watch `oc get mcp worker -w`.
4. **Verify on a node:** run `chronyc sources` through `oc debug node` and look for the asterisk.
5. **Prove new nodes are covered:** scale the MachineSet up by one and check the new node's clock before it takes traffic.
6. **Cover the control plane too:** add a matching `99-master-chrony` so every node uses the same source.

![How a brand new node gets the configuration, top to bottom: the autoscaler adds a Machine, a new EC2 instance. The instance boots RHCOS with a small stub Ignition. It fetches the full Ignition from the Machine Config Server on port 22623, highlighted in yellow. It gets the rendered-worker config, including 99-worker-chrony. It has the right clock from first boot and then joins the cluster.](../images/openshift-machineconfig/1796030576910-166252819.png)

*New nodes receive the rendered config at first boot, so they never miss a change.*

> 💡 **Why this worked where the hand edit failed**
> 
> The fix did not live on any node. It lived in the rendered worker config, which the Machine Config Server hands to every new machine at first boot. When the autoscaler added four workers on the next busy day, their clocks were correct before a single pod landed on them.

Two weeks later, on the next big trading day, the autoscaler added five workers. The compliance report showed zero records out of tolerance.

---

## 8. Common Myths

**✅ Pros**

- Reality: changes to RHCOS nodes belong in MachineConfigs so every node, old and new, gets them.
- Reality: MachineConfigs are merged into one rendered config per pool, in name order.
- Reality: most changes reboot nodes, so you plan them like maintenance.
- Reality: Butane writes valid MachineConfigs, so you rarely hand write base64.

**❌ Cons**

- Myth: a debug shell and a quick edit is fine for small node changes.
- Myth: each MachineConfig is applied separately, one after another.
- Myth: applying a MachineConfig is instant and harmless.
- Myth: you must encode every file by hand in base64.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing mode: 644 | Ignition reads it as decimal, wrong permissions | Write 420, or use Butane with 0644 |
| Missing or wrong role label | Nothing happens, no pool picks it up | Set machineconfiguration.openshift.io/role |
| Editing a rendered-* config | Your change is replaced on the next render | Create or edit a source MachineConfig |
| Applying during peak traffic | Nodes drain and reboot under load | Apply in a window and watch the pool |
| Invalid Ignition content | Pool goes Degraded and stops rolling | Use butane --strict and test on a small pool |
| Fixing only workers | Control plane clocks or settings differ | Add a master version where it makes sense |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a MachineConfig? | OS level node config, role label, Ignition plus kernelArguments and extensions |
| What is a rendered config? | Merged result per pool, lexical order, never edited by hand |
| How does a new node get its config? | Stub Ignition fetches the full config from the Machine Config Server on 22623 |
| Does applying a MachineConfig reboot nodes? | Usually yes, one node at a time; a few changes do not |
| Why not SSH and edit? | New nodes miss it, drift can degrade nodes, nothing is in Git |

#### A weak answer and a strong one

> A MachineConfig is used to configure machines in OpenShift.

> A MachineConfig is how you change RHCOS nodes: files, systemd units, kernel arguments and extensions, targeted by the role label. The MCO merges all configs for a pool into a rendered config, and the daemon on each node drains, applies and reboots one at a time. New nodes get the rendered config from the Machine Config Server at first boot. I used one to point chrony at internal NTP servers so autoscaled nodes had correct clocks.

The strong answer explains the merge, the rollout and first boot, and it ends with a real problem the candidate solved.

---

## 11. Try This Today

You can practise the writing part on any laptop for free, and the applying part on a disposable lab cluster if you have one.

- **Install Butane:** download the release binary for your OS from the coreos/butane GitHub releases page.
- **Write a config:** create a Butane file that writes `/etc/motd` with a short message, using the openshift variant and role worker.
- **Translate it:** run `butane --strict motd.bu -o 99-worker-motd.yaml` and read the output. Find the decimal mode and the data URL.
- **Break it on purpose:** change the version to one Butane does not support and read the error.
- **On a lab cluster:** apply it, watch `oc get mcp worker -w`, then check the file with `oc debug node`. Never try this first on a shared cluster.

---

## 12. Key Takeaways

- A MachineConfig changes RHCOS nodes: files, units, kernel arguments and extensions.
- The role label picks the pool; the MCO merges configs in name order into one rendered config.
- The Machine Config Daemon applies changes node by node, usually with a drain and reboot.
- New nodes get the rendered config at first boot, so the fix covers machines that do not exist yet.
- Use Butane, Git review and a quiet window for every change.
- Next up is **MachineConfigPool**, which explains how nodes are grouped, how fast changes roll out and how to pause a pool.
