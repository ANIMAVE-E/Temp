# Real-time workloads

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-real-time-workloads

Saanvi is a platform engineer at a telecom software company in Bengaluru. The company runs a private 5G network for an automotive plant in Pune, where 60 automated guided vehicles carry parts between welding cells. The 5G distributed unit, the software that processes every radio slot, had just moved from an old lab server to a three node OpenShift cluster sitting in the plant's server room.

Within a day the plant manager was on the phone. The radio link dropped six to eight times an hour, and each time the vehicles stopped for about 40 seconds until they reconnected. Across a shift that was nearly 25 minutes of lost production. The vendor's guide said the node must keep scheduling latency under 20 microseconds. Saanvi ran a latency test on a normal worker node and saw spikes of 412 microseconds. The pods were healthy, CPU was at 35%, and nothing in the logs looked wrong. The problem was not speed. It was predictability.

![Map of this topic. At the top is a black header, Real-time workloads. Below it, inside a dashed box, are six parts. What real time means, predictable and not just fast, in yellow. The real time pod, runtime class and annotations, in yellow. Where latency hides, IRQs, ticks and shared cores. Proving it, cyclictest and the fix. PerformanceProfile, RT kernel and isolated CPUs. And interview questions, what they really ask, in grey.](../images/openshift-real-time-workloads/1796028185941-275041727.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Real Time Actually Means

> 💡 **In one line**
> 
> A real-time workload is one where an answer that arrives late is a wrong answer, so the platform must guarantee a small, predictable worst case delay between an event and the code that handles it, not just a good average.

People often hear "real time" and think "very fast". That is not quite it. A web API that answers in 80 ms on average but sometimes takes 300 ms is fine. A radio unit that must finish processing a 0.5 ms slot cannot be late even once in a million slots, because a late slot is a lost slot.

- **Latency:** the time between an event, such as a timer firing or a packet arriving, and your code actually running.
- **Jitter:** how much that latency varies. Real-time work cares about the maximum, not the average.
- **Hard real time:** missing a deadline is a failure, like motor control or radio processing.
- **Soft real time:** missing a deadline hurts quality but is survivable, like audio streaming or market data feeds.

Common real-time users on OpenShift are telecom, industrial control, trading and media processing.

---

## 2. Where Latency Hides on a Normal Node

A standard OpenShift worker is tuned for throughput and fair sharing. That is great for most apps and terrible for a deadline. These are the usual sources of the spikes Saanvi saw.

| Source | What happens | How OpenShift fixes it |
|---|---|---|
| Shared CPU cores | Other pods and system daemons run on the same core | Isolated CPUs and the static CPU manager give the pod whole cores |
| Hardware interrupts | A network or disk IRQ lands on the core mid task | IRQs are moved to reserved CPUs only |
| Timer ticks | The kernel interrupts every core many times a second | nohz_full stops the tick on isolated cores |
| CFS quota throttling | The pod is paused when it uses its CPU quota | The cpu-quota.crio.io annotation disables the quota |
| Non preemptible kernel code | A long kernel path blocks a high priority task | The real-time kernel (PREEMPT_RT) makes most of the kernel preemptible |
| Memory page faults and TLB misses | 4 KB pages cause extra lookups | 1 GB hugepages, locked in memory |
| Crossing NUMA nodes | CPU, memory and NIC sit on different sockets | Topology manager with single-numa-node policy |

---

## 3. How OpenShift Tunes a Node

The **Node Tuning Operator** ships with every OpenShift cluster. Since OpenShift 4.11 it also owns the low latency work that the older Performance Addon Operator used to do. You describe what you want in a **PerformanceProfile**, and the operator generates the lower level objects for you.

![How a PerformanceProfile becomes a tuned node, from top to bottom. A yellow PerformanceProfile named du-rt describes CPUs, hugepages and the RT kernel. It flows into the Node Tuning Operator, which turns it into node config. The operator creates four objects in a dashed box: a MachineConfig with kernel-rt and kernel arguments, a KubeletConfig with the static CPU manager and topology manager, a Tuned profile for IRQ affinity and sysctls, and a RuntimeClass named performance-du-rt. Together they produce a black worker-cnf node that reboots once and then is ready.](../images/openshift-real-time-workloads/1796028186790-913037897.png)

*One profile, four generated objects, one tuned node pool.*

- **MachineConfig:** installs the real-time kernel (kernel-rt) on RHCOS and adds kernel arguments like isolcpus and nohz_full.
- **KubeletConfig:** turns on the static CPU manager policy, reserves CPUs for the system and sets the topology manager policy.
- **Tuned profile:** pins IRQs to reserved CPUs and sets sysctls and CPU frequency behaviour.
- **RuntimeClass:** named `performance-<profile name>`. Pods that use it get the CRI-O tuning hooks.

---

## 4. A Dedicated Pool for Real-time Nodes

You never tune every worker. Real-time nodes get their own role label and their own MachineConfigPool, so a reboot or kernel change touches only them. The common convention is the role `worker-cnf`.

```bash
oc label node worker-3.plant.example.com node-role.kubernetes.io/worker-cnf=
oc apply -f mcp-worker-cnf.yaml
```

*Label the bare metal node, then create its pool.*

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: worker-cnf
  labels:
    machineconfiguration.openshift.io/role: worker-cnf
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

*mcp-worker-cnf.yaml. The pool takes every normal worker MachineConfig plus the worker-cnf ones.*

---

## 5. Writing the PerformanceProfile

Saanvi's node is a 32 core single socket server with hyperthreading turned off in the BIOS, a common choice for strict latency. Cores 0 to 3 stay with the operating system, kubelet and CRI-O. Cores 4 to 31 are isolated for workloads.

```yaml
apiVersion: performance.openshift.io/v2
kind: PerformanceProfile
metadata:
  name: du-rt
spec:
  cpu:
    reserved: "0-3"
    isolated: "4-31"
  hugepages:
    defaultHugepagesSize: 1G
    pages:
      - size: 1G
        count: 16
  realTimeKernel:
    enabled: true
  numa:
    topologyPolicy: single-numa-node
  workloadHints:
    realTime: true
    highPowerConsumption: false
    perPodPowerManagement: false
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
  machineConfigPoolSelector:
    machineconfiguration.openshift.io/role: worker-cnf
```

*performanceprofile-du-rt.yaml*

- **cpu.reserved and cpu.isolated:** together they must cover every CPU on the node, with no overlap.
- **hugepages:** 16 pages of 1 GB each, allocated at boot through kernel arguments.
- **realTimeKernel.enabled:** switches RHCOS to the PREEMPT_RT kernel.
- **numa.topologyPolicy:** single-numa-node rejects a pod if its CPUs, memory and devices cannot all come from one NUMA node.
- **workloadHints.realTime:** applies low latency settings such as limiting deep CPU sleep states. `highPowerConsumption: true` goes further at the cost of more power.

```bash
oc apply -f performanceprofile-du-rt.yaml
oc get mcp worker-cnf
oc get performanceprofile du-rt -o jsonpath='{.status.runtimeClass}{"\n"}'
```

*Apply, watch the pool roll out, then read the RuntimeClass name the operator created.*

After the node reboots and the pool settles, the output looks like this on an OpenShift 4.17 cluster; names and ages will differ.

```plaintext
NAME         CONFIG                                                 UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker-cnf   rendered-worker-cnf-6b1d0f4c2a7e93d8b5f1e0c7a9d2b483   True      False      False      1              1                   1                     0                      3h12m
performance-du-rt
```

---

## 6. Running a Real-time Pod

A tuned node does nothing on its own. The pod has to ask for whole cores and opt in to the CRI-O tuning. Four things matter: Guaranteed QoS with integer CPUs, the runtime class, three annotations and the capabilities to use real-time scheduling.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: du-app
  namespace: ran-du
  annotations:
    cpu-load-balancing.crio.io: "disable"
    cpu-quota.crio.io: "disable"
    irq-load-balancing.crio.io: "disable"
spec:
  runtimeClassName: performance-du-rt
  nodeSelector:
    node-role.kubernetes.io/worker-cnf: ""
  containers:
    - name: du
      image: registry.example.internal/ran/du-app:4.2.1
      securityContext:
        capabilities:
          add: ["SYS_NICE", "IPC_LOCK"]
      resources:
        requests:
          cpu: "8"
          memory: 16Gi
          hugepages-1Gi: 8Gi
        limits:
          cpu: "8"
          memory: 16Gi
          hugepages-1Gi: 8Gi
      volumeMounts:
        - name: hugepages
          mountPath: /dev/hugepages
  volumes:
    - name: hugepages
      emptyDir:
        medium: HugePages
```

*du-app.yaml. Requests equal limits and CPU is a whole number, so the pod is Guaranteed and gets exclusive cores.*

- **cpu-load-balancing.crio.io:** removes the pod's cores from kernel scheduler load balancing.
- **cpu-quota.crio.io:** turns off CFS quota so the pod is never throttled.
- **irq-load-balancing.crio.io:** keeps device interrupts off the pod's cores.
- **SYS_NICE and IPC_LOCK:** let the app use SCHED_FIFO priorities and lock memory. The service account needs an SCC that allows these capabilities, because the default restricted-v2 SCC does not.

```bash
oc exec -n ran-du du-app -- cat /sys/fs/cgroup/cpuset.cpus.effective
```

```plaintext
4-11
```

Eight exclusive cores, all from the isolated set. If you see `0-31` here, the pod is not Guaranteed and is sharing cores with everything else.

---

## 7. Checking the Node Itself

Before blaming the app, confirm the node really got the tuning. `oc debug` starts a pod on the node with the host filesystem at `/host`.

```bash
oc debug node/worker-3.plant.example.com -- chroot /host uname -r
oc debug node/worker-3.plant.example.com -- chroot /host cat /proc/cmdline
```

On the tuned RHCOS node the output looks like this, trimmed to the interesting kernel arguments; versions will differ on your cluster.

```plaintext
5.14.0-427.44.1.el9_4.x86_64+rt
... skew_tick=1 tsc=reliable nohz=on rcu_nocbs=4-31 tuned.non_isolcpus=0000000f systemd.cpu_affinity=0,1,2,3 intel_iommu=on iommu=pt isolcpus=managed_irq,4-31 nohz_full=4-31 default_hugepagesz=1G hugepagesz=1G hugepages=16 ...
```

- **+rt in the kernel release:** the real-time kernel is running.
- **isolcpus and nohz_full:** cores 4 to 31 are isolated and run without the periodic tick when possible.
- **systemd.cpu_affinity=0,1,2,3:** system services start on the reserved cores only.

---

## 8. Proving It With Latency Tests

Real-time tuning is only real once you measure it. The standard tools come from the `rt-tests` package: **cyclictest** measures scheduling latency, **oslat** measures operating system noise on a busy core and **hwlatdetect** catches latency caused by firmware. Red Hat also publishes a cnf-tests container image that runs these tools against a PerformanceProfile.

```bash
oc exec -n ran-du rt-check -- cyclictest --mlockall --priority=95 --interval=200 --distance=0 --threads=2 --affinity=12,13 --duration=10m --quiet
```

*Run from a Guaranteed test pod that owns cores 12 and 13, while the DU app runs under normal load.*

On Saanvi's tuned node, the ten minute run printed this. Each thread woke up 3 million times.

```plaintext
# /dev/cpu_dma_latency set to 0us
T: 0 (   91) P:95 I:200 C:3000000 Min:      2 Act:    3 Avg:    3 Max:      9
T: 1 (   92) P:95 I:200 C:2999998 Min:      2 Act:    3 Avg:    3 Max:     11
```

Read the **Max** column first. 9 and 11 microseconds are well inside a 20 microsecond budget. On the untuned worker the same test showed Max values above 400.

![A loop for proving real-time behaviour. Start with a white box, run cyclictest on isolated CPUs under load. A yellow decision asks whether max latency is under the budget. If yes, a black box says ship the workload and keep the test in CI. If no, check the node, meaning the kernel, cmdline and IRQs, then check the pod, meaning Guaranteed QoS and the annotations, and run cyclictest again.](../images/openshift-real-time-workloads/1796028187590-161946120.png)

*Measure, fix, measure again. Never trust tuning you have not tested.*

> 💡 **Average lies, maximum tells the truth**
> 
> A node with an average latency of 3 microseconds and a maximum of 400 is a bad real-time node. One spike in a million is enough to drop a radio slot. Always report the worst case and how long the test ran.

---

## 9. Saanvi's Fix, Step by Step

1. **Separate the nodes:** label the two bare metal servers `worker-cnf` and create the matching MachineConfigPool.
2. **Apply the profile:** create the du-rt PerformanceProfile and wait for one planned reboot per node during the plant's lunch break.
3. **Verify the node:** confirm the +rt kernel, the isolcpus arguments and IRQ affinity with `oc debug`.
4. **Fix the pod:** make the DU pod Guaranteed with 8 whole cores, add the runtime class and the three CRI-O annotations.
5. **Measure:** run cyclictest for 12 hours under real radio load. Max latency stayed at 14 microseconds.
6. **Guard it:** add a short cyclictest run to the upgrade checklist, so a cluster update cannot quietly break the tuning.

The next week the radio link did not drop once. The vehicles stopped losing their connection, and the plant got its 25 minutes per shift back. Nothing got faster. It just stopped being late.

---

## 10. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: real time is about a guaranteed worst case, and average speed can even drop slightly.
- Reality: the RT kernel helps only when CPUs are isolated and the pod is Guaranteed with exclusive cores.
- Reality: OpenShift supports real-time tuning through the Node Tuning Operator on regular RHCOS nodes.
- Reality: tuning applies to a dedicated pool, so normal workers keep their usual throughput settings.

**❌ Cons**

- Myth: a real-time kernel makes every app faster.
- Myth: switching on the RT kernel alone fixes latency.
- Myth: containers can never meet real-time deadlines.
- Myth: you must tune the whole cluster for one latency sensitive app.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| CPU request of 7.5 or requests not equal to limits | Pod is Burstable and shares cores | Use whole CPUs and equal requests and limits |
| Forgetting the runtime class | CRI-O ignores the annotations, IRQs still hit the cores | Set runtimeClassName to performance-<profile> |
| Reserved and isolated sets that overlap or miss CPUs | The profile fails or the node misbehaves | Make the two sets cover every CPU exactly once |
| Testing for five minutes on an idle node | Rare spikes appear in production | Test for hours under realistic load |
| Applying the profile to the worker pool | Every worker reboots and loses throughput tuning | Use a dedicated worker-cnf pool |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a workload real time? | Deadlines, worst case latency and jitter, hard vs soft |
| How do you enable low latency on OpenShift? | PerformanceProfile through the Node Tuning Operator, dedicated MachineConfigPool |
| What does the RT kernel change? | PREEMPT_RT makes most kernel code preemptible so high priority tasks run sooner |
| How does a pod get exclusive cores? | Guaranteed QoS, integer CPU, static CPU manager, the runtime class and CRI-O annotations |
| How do you prove the tuning works? | cyclictest, oslat and hwlatdetect, focus on max latency over long runs |

#### A weak answer and a strong one

> I would enable the real-time kernel on the cluster so the app runs faster.

> I would create a worker-cnf pool and a PerformanceProfile that reserves a few cores for the system, isolates the rest, enables the RT kernel, 1 GB hugepages and single-numa-node. The pod must be Guaranteed with whole CPUs, use the performance runtime class and disable CPU quota, load balancing and IRQ balancing through CRI-O annotations. Then I would run cyclictest for hours and judge it on max latency, not average.

---

## 12. Try This Today and Key Takeaways

#### Try this today

You need no cluster for this. Any Fedora, RHEL, Ubuntu VM or WSL instance works, and it takes about 20 minutes.

- **Install the tools:** `sudo dnf install rt-tests stress-ng` on Fedora or RHEL, or `sudo apt install rt-tests stress-ng` on Ubuntu.
- **Measure idle:** run `sudo cyclictest --mlockall --priority=95 --interval=200 --threads=1 --duration=2m --quiet` and note the Max value.
- **Measure under load:** start `stress-ng --cpu 0 --timeout 3m` in another terminal and run the same test. Compare the Max values.
- **Write the profile:** write the du-rt PerformanceProfile from this lesson for a 16 core machine and check it with `kubeconform -ignore-missing-schemas`.

#### Key takeaways

- Real time means a guaranteed worst case latency, so judge it by max latency and jitter, never the average.
- On OpenShift, a PerformanceProfile handled by the Node Tuning Operator sets up the RT kernel, isolated CPUs, hugepages and NUMA policy on a dedicated pool.
- A real-time pod must be Guaranteed with whole CPUs, use the performance runtime class and add the three CRI-O annotations.
- Verify the node with oc debug and prove the result with cyclictest, oslat and hwlatdetect over long runs.
- Next up is **Confidential containers**, which shows how OpenShift protects data while it is being processed, even from the people who run the hardware.
