# Performance profiles

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-performance-profiles

Saanvi was a platform engineer at a telecom software company in Bengaluru. The team ran a 5G user plane function, the part of the core network that actually moves subscriber packets, as pods on a bare metal OpenShift cluster with six worker nodes. Each pod pushed about 25 Gbps through DPDK, and the customer's acceptance test allowed zero packet loss under load.

The nodes had been tuned by hand over a year. Two MachineConfigs added kernel arguments, another reserved hugepages, a KubeletConfig turned on the CPU Manager, a custom Tuned object set sysctls and IRQ affinity, and a shell script disabled irqbalance. Seven objects, written by three different people. Then the team added two new servers to handle more traffic, and the acceptance test failed with 0.3% packet loss on exactly those two nodes. The contract had a penalty of ₹18 lakh for every week of delay.

After two days of diffing YAML, Saanvi found it: the new nodes had joined a pool that only matched four of the seven objects. Their CPUs were not isolated at all. That week the team threw away all seven files and replaced them with a single PerformanceProfile.

![Map of this topic. At the top is Performance profiles in a black box. Below it six parts in a dashed box: what a profile is, one object for many knobs. What it generates, four tuning objects. Creating one, with a pool plus the PPC tool. Field by field, covering cpu, hugepages and workload hints. Pods on tuned nodes, using the runtime class. And interview questions, what they really ask.](../images/openshift-performance-profiles/1796028832612-83218344.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Performance Profile Actually Is

> 💡 **In one line**
> 
> A PerformanceProfile is a single OpenShift custom resource that describes how a pool of nodes should be tuned for low latency work, covering CPU isolation, hugepages, NUMA alignment, the real time kernel and power settings, and the Node Tuning Operator turns it into all the lower level objects for you.

The resource lives in the API group `performance.openshift.io/v2` and is handled by the **Node Tuning Operator**, which is installed on every OpenShift cluster by default. It used to be a separate Performance Addon Operator, but that work was merged into the Node Tuning Operator years ago, so there is nothing extra to install.

The value is consistency. You describe the outcome once, for example "these CPUs run only my workload, these run the system, 16 one gigabyte hugepages sit on NUMA node 0", and the operator works out the kernel arguments, kubelet options and tuning daemon settings that produce it. Every node that matches the selector gets exactly the same result.

- **Who needs it:** telco network functions, DPDK and SR-IOV apps, trading systems, media streaming and anything where microseconds of jitter matter.
- **Who does not:** ordinary web APIs and batch jobs. For them a profile wastes CPUs and makes nodes harder to share.

---

## 2. What the Operator Builds From One Profile

When you apply a profile, the Node Tuning Operator renders four objects and keeps them in sync with the profile. You should read them, but never edit them by hand, because the operator will put them back.

![Flow from top to bottom. A black PerformanceProfile named upf-perf, one YAML file, goes to the yellow Node Tuning Operator, which reads and renders it. The operator produces four white objects in a dashed box: a MachineConfig with kernel arguments and the real time kernel, a KubeletConfig with CPU, memory and topology settings, a Tuned object with sysctls, IRQ and governor settings, and a RuntimeClass named performance-upf-perf. These go to the yellow worker-cnf pool, which drains and reboots nodes. The result, in black, is tuned nodes, identical everywhere.](../images/openshift-performance-profiles/1796028833656-434245685.png)

*One profile in, four generated objects out, applied through a MachineConfigPool.*

| Generated object | Name pattern | What it controls |
|---|---|---|
| MachineConfig | 50-performance-PROFILE | Kernel type (real time or not), extra kernel arguments, hugepage allocation units |
| KubeletConfig | performance-PROFILE | Static CPU Manager, reserved CPUs, Memory Manager, Topology Manager policy |
| Tuned | openshift-node-performance-PROFILE | Kernel arguments for isolation, sysctls, IRQ affinity, CPU governor |
| RuntimeClass | performance-PROFILE | Lets CRI-O apply per pod tweaks to pods that opt in |

Because the MachineConfig and KubeletConfig change the node's boot settings, every node in the pool is drained and rebooted once when you apply or change a profile. Plan it like any other MachineConfig rollout.

---

## 3. Preparing a Pool and Generating a Profile

A profile targets nodes by label and needs its own MachineConfigPool, so the rollout only touches the nodes you mean to tune. Saanvi labelled the six user plane servers and created a pool called `worker-cnf`.

```bash
oc label node worker-0 worker-1 worker-2 worker-3 worker-4 worker-5 node-role.kubernetes.io/worker-cnf=
```

*The trailing equals sign sets the label with an empty value, which is the usual style for role labels.*

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: worker-cnf
  labels:
    machineconfiguration.openshift.io/role: worker-cnf
    pools.operator.machineconfiguration.openshift.io/worker-cnf: ""
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values: [worker, worker-cnf]
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/worker-cnf: ""
```

*The pool inherits every normal worker MachineConfig and adds the worker-cnf ones the operator will generate.*

> **Note**
> 
> A node must belong to exactly one custom pool. If a node carries two custom role labels, the Machine Config Operator refuses to manage it. Add the new servers to this pool with the same label, and they pick up the full tuning automatically. That is the gap that caught Saanvi's team.

#### Generating the profile with the Performance Profile Creator

Writing CPU ranges by hand is where most mistakes start. Red Hat ships the **Performance Profile Creator** (PPC) inside the Node Tuning Operator image. It reads a must-gather from your cluster, looks at the real CPU and NUMA layout of the pool, and prints a profile.

```bash
oc adm must-gather --dest-dir=./must-gather
podman login registry.redhat.io
podman run --rm --entrypoint performance-profile-creator \
  -v ./must-gather:/must-gather:z \
  registry.redhat.io/openshift4/ose-cluster-node-tuning-rhel9-operator:v4.20 \
  --mcp-name=worker-cnf \
  --reserved-cpu-count=4 \
  --rt-kernel=true \
  --split-reserved-cpus-across-numa=false \
  --power-consumption-mode=low-latency \
  --must-gather-dir-path /must-gather > upf-perf.yaml
```

*Use the image tag that matches your cluster's minor version. The output is a starting point you review, not a final answer.*

- **--reserved-cpu-count:** how many logical CPUs stay for the OS, kubelet and CRI-O. Four here means two physical cores with their hyperthread siblings.
- **--split-reserved-cpus-across-numa:** false keeps all reserved CPUs on one NUMA node, leaving the other node fully free for workloads.
- **--power-consumption-mode:** default, low-latency or ultra-low-latency, which map to the workload hints you will see next.

---

## 4. Reading the Profile Field by Field

The servers had two sockets with 32 cores each and hyperthreading on, so 128 logical CPUs, where CPU 64 is the sibling of CPU 0. This is the reviewed profile Saanvi applied.

```yaml
apiVersion: performance.openshift.io/v2
kind: PerformanceProfile
metadata:
  name: upf-perf
spec:
  cpu:
    reserved: "0-1,64-65"
    isolated: "2-63,66-127"
  hugepages:
    defaultHugepagesSize: 1G
    pages:
      - size: 1G
        count: 16
        node: 0
      - size: 1G
        count: 8
        node: 1
  realTimeKernel:
    enabled: true
  workloadHints:
    realTime: true
    highPowerConsumption: false
    perPodPowerManagement: false
  numa:
    topologyPolicy: single-numa-node
  net:
    userLevelNetworking: true
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
  machineConfigPoolSelector:
    pools.operator.machineconfiguration.openshift.io/worker-cnf: ""
```

| Field | What it does | Watch out for |
|---|---|---|
| cpu.reserved | CPUs for the OS and platform daemons | Too few and the kubelet itself starves under load |
| cpu.isolated | CPUs for workloads, kept free of system noise | reserved and isolated together must cover every CPU |
| hugepages.pages | Preallocated pages, optionally per NUMA node | Put more pages on the node that holds the NIC |
| realTimeKernel.enabled | Boots the kernel-rt kernel | Only for workloads that truly need bounded latency |
| workloadHints | Picks latency versus power trade offs | highPowerConsumption raises power use noticeably |
| numa.topologyPolicy | Topology Manager policy for the kubelet | single-numa-node can reject pods that do not fit |
| net.userLevelNetworking | Limits NIC queues to the reserved CPU count | Meant for DPDK style apps that bypass the kernel |

#### Workload hints in plain words

| Mode | realTime | highPowerConsumption | perPodPowerManagement |
|---|---|---|---|
| Default | false | false | false |
| Low latency | true | false | false |
| Ultra low latency | true | true | false |
| Per pod power management | true | false | true |

Ultra low latency keeps cores out of deep sleep states, which removes wake up delays but costs electricity on every node. Per pod power management lets the latency sensitive pods ask for that through annotations while the rest of the node still saves power.

---

## 5. Applying and Verifying

```bash
oc apply -f upf-perf.yaml
oc get mcp worker-cnf -w
```

*Watch the pool until UPDATED is True. Nodes reboot one at a time by default.*

On Saanvi's cluster the rollout took about 50 minutes for six bare metal nodes. Once it finished, the output looked like this; your hash and timings will differ.

```plaintext
NAME         CONFIG                                                 UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker-cnf   rendered-worker-cnf-3c9e1f0a7b2d48e6a5f1c0d9e8b7a6f5   True      False      False      6              6                   6                     0                      2d
```

Next, check the profile's own status, then look at what really landed on a node.

```bash
oc get performanceprofile upf-perf -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
oc debug node/worker-0 -- chroot /host sh -c 'uname -r; grep -oE "nohz_full=[^ ]+|systemd.cpu_affinity=[^ ]+" /proc/cmdline; grep reservedSystemCPUs /etc/kubernetes/kubelet.conf'
```

```plaintext
Available=True
Upgradeable=True
Progressing=False
Degraded=False
5.14.0-570.42.1.el9_6.x86_64+rt
nohz_full=2-63,66-127
systemd.cpu_affinity=0,1,64,65
  "reservedSystemCPUs": "0-1,64-65",
```

Four facts confirm the tuning. The kernel name ends in `+rt`. `nohz_full` stops the scheduler tick on isolated CPUs. `systemd.cpu_affinity` pins system services to the reserved CPUs. The kubelet knows which CPUs it must never hand to pods.

---

## 6. Running a Pod on the Tuned Nodes

Tuning the node is half the job. The pod must be **Guaranteed** with whole CPUs so the CPU Manager gives it exclusive isolated cores, and it can use the generated RuntimeClass to switch off three more sources of jitter.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: upf-0
  namespace: upf
  annotations:
    cpu-load-balancing.crio.io: "disable"
    cpu-quota.crio.io: "disable"
    irq-load-balancing.crio.io: "disable"
spec:
  runtimeClassName: performance-upf-perf
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
  containers:
    - name: upf
      image: registry.example.in/core/upf:3.4.1
      resources:
        requests:
          cpu: "16"
          memory: 8Gi
          hugepages-1Gi: 8Gi
          openshift.io/upfnics: "2"
        limits:
          cpu: "16"
          memory: 8Gi
          hugepages-1Gi: 8Gi
          openshift.io/upfnics: "2"
      volumeMounts:
        - name: hugepages
          mountPath: /dev/hugepages
  volumes:
    - name: hugepages
      emptyDir:
        medium: HugePages
```

*In a real app these annotations go in the Deployment's pod template. The SR-IOV resource name comes from your SriovNetworkNodePolicy.*

- **cpu-load-balancing.crio.io:** removes the pod's CPUs from kernel scheduler load balancing, so no other thread is moved onto them.
- **cpu-quota.crio.io:** turns off CFS quota for the container, so a busy poll loop is never throttled in the middle of a burst.
- **irq-load-balancing.crio.io:** keeps device interrupts away from the pod's CPUs.

![Flow of a pod on a tuned node. Top row from left to right: a Guaranteed pod with runtimeClassName set, then the CPU Manager gives it 16 isolated CPUs, then the yellow CRI-O hooks read the annotations. Bottom row: on those CPUs, shown in yellow, there is no load balancing, no quota and no IRQs, and then the packet loop runs without interruptions, shown in black.](../images/openshift-performance-profiles/1796028834364-781349742.png)

*The annotations only work together with the runtime class and exclusive CPUs.*

---

## 7. Saanvi's Cluster, Fixed Properly

1. **Remove the hand made objects:** the two MachineConfigs, the hugepage MachineConfig, the KubeletConfig, the custom Tuned and the irqbalance script, after the new profile was ready.
2. **One pool, one label:** all eight servers, including the two new ones, labelled `node-role.kubernetes.io/worker-cnf`.
3. **Generate, then review:** PPC output checked against `lscpu` and the NIC's NUMA node.
4. **Roll out once:** profile applied in a maintenance window and the pool watched until UPDATED was True.
5. **Make pods match:** user plane Deployments set to Guaranteed with the runtime class and the three CRI-O annotations.
6. **Verify in the pipeline:** a post deploy job reads `/proc/cmdline` and the pod's cpuset on every node.

The retest ran for 72 hours at 25 Gbps per pod on all eight nodes with zero packet loss, and the customer signed off the following Monday. Adding a ninth server later took one label and one reboot.

> 💡 **What changed**
> 
> The hardware and the app stayed the same. Saanvi stopped describing how to tune each knob and started describing the outcome in one profile, so the operator now produces identical nodes every time, including servers nobody has bought yet.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Node Tuning Operator is already on every cluster; you only create the profile.
- Reality: a profile changes boot settings, so every node in the pool reboots once.
- Reality: a pod only gets isolated cores if it is Guaranteed with whole CPUs.
- Reality: the real time kernel adds predictability, not raw speed, and many apps do not need it.

**❌ Cons**

- Myth: you must install the Performance Addon Operator first.
- Myth: a profile applies live without touching running nodes.
- Myth: once nodes are tuned, every pod on them runs with low latency.
- Myth: turning on the real time kernel makes every app faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the generated MachineConfig or Tuned | The operator overwrites your change | Change the PerformanceProfile instead |
| Reserving one or two CPUs on a busy node | Kubelet and CRI-O lag, probes fail | Reserve at least one full core with its sibling per socket you use |
| Splitting hyperthread siblings across reserved and isolated | Workload shares a core with system noise | Keep sibling pairs together, as PPC does |
| Targeting the plain worker pool | Every worker reboots and loses CPUs | Use a dedicated pool such as worker-cnf |
| Burstable pods on tuned nodes | No exclusive CPUs, jitter stays | Equal requests and limits with whole CPUs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a PerformanceProfile? | Node Tuning Operator resource that renders MachineConfig, KubeletConfig, Tuned and RuntimeClass |
| Reserved versus isolated CPUs? | Reserved run the OS and platform, isolated run workloads, together they cover all CPUs |
| How do you create one safely? | must-gather plus the Performance Profile Creator, then review against lscpu and NUMA layout |
| Why does a tuned node still show jitter? | Pod not Guaranteed, missing runtime class or CRI-O annotations |
| What happens when you change a profile? | New rendered config, nodes in the pool drain and reboot one by one |

#### A weak answer and a strong one

> A performance profile makes OpenShift nodes faster by tuning the kernel.

> A PerformanceProfile is one resource that the Node Tuning Operator turns into a MachineConfig, KubeletConfig, Tuned profile and RuntimeClass for a dedicated pool. I set reserved and isolated CPUs, hugepages per NUMA node and the workload hints, then run Guaranteed pods with the runtime class and the CRI-O annotations. We replaced seven hand written tuning objects with one profile and passed a 72 hour zero packet loss test.

The strong answer explains what the profile generates, what the pod must do, and ends with a measured result.

---

## 11. Try This Today

You do not need bare metal to practise. In about 30 minutes, for free, you can do this:

- **Read the API:** on any OpenShift cluster, including the free Developer Sandbox, run `oc explain performanceprofile.spec.cpu` if your account can read cluster level types, or read the PerformanceProfile reference in the OpenShift docs.
- **Map a machine:** on any Linux box run `lscpu -e=CPU,NODE,CORE` and write reserved and isolated ranges that keep sibling pairs together.
- **Validate the YAML:** save the profile, pool and pod from this lesson and run `kubeconform -strict -ignore-missing-schemas` on each file.

---

## 12. Key Takeaways

- A PerformanceProfile describes the tuning outcome for a pool; the Node Tuning Operator renders the MachineConfig, KubeletConfig, Tuned and RuntimeClass.
- Give tuned nodes their own MachineConfigPool and label, so new servers get the full tuning by joining it.
- Generate CPU ranges with the Performance Profile Creator and review them against the real layout.
- Verify with the pool status, the profile conditions, /proc/cmdline and kubelet.conf.
- Pods need Guaranteed resources, the performance runtime class and the CRI-O annotations to benefit.
- Next up is **Network optimization**, which tunes the cluster network, MTU and ingress routers so traffic moves as fast as the nodes can process it.
