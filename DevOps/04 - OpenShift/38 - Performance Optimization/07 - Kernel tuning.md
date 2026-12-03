# Kernel tuning

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kernel-tuning

Kartik was a platform engineer at a logistics company in Pune that moved about 1.8 lakh parcels a day. Every delivery partner's phone sent a location ping every 10 seconds into a Kafka cluster on the company's own OpenShift 4.20 cluster on AWS, on three dedicated worker nodes with 256 GB of RAM each. Customers watched those pings move a little bike icon across a map.

Twice a minute, the bike froze. Kafka's p99 produce latency, normally 15 milliseconds, jumped to 3.8 seconds for a few seconds and then recovered. CPU on the Kafka nodes stayed under 30%. A second, quieter problem sat next to it: every morning around 7 AM, the first few hundred requests to the tracking API failed with *connection reset by peer*. The vendor's suggestion was to move to bigger nodes, about ₹4.2 lakh a month more. Kartik suspected the real culprits were a handful of kernel defaults that nobody in the team had ever chosen.

![Map of this topic. A black header node reads Kernel tuning and points to six parts in a dashed box. Kernel knobs, /proc/sys and sysctl. Pod sysctls, safe keepalive settings. Reading a node, oc debug and sysctl. Kartik's 3.8 s spikes, a Kafka writeback storm. Tuned profiles, node wide and live. Interview questions, what they really ask.](../images/openshift-kernel-tuning/1796028905406-575035880.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kernel Tuning Really Is

> 💡 **In one line**
> 
> Kernel tuning is changing the Linux kernel's runtime parameters, such as memory writeback, network buffers and process limits, so they fit your workload, and on OpenShift it means doing that through cluster resources so every matching node and pod gets the same value after every reboot and upgrade.

Kernel defaults are a sensible middle for laptops, databases and web servers at once. They are not tuned for a Kafka broker writing 400 MB a second, or for an API holding connections open across a NAT gateway. When a workload pushes past them, the symptom rarely looks like a kernel problem. It looks like random latency, dropped connections or a slow disk.

On a plain RHEL server you would write a file in `/etc/sysctl.d/`. OpenShift nodes run **Red Hat Enterprise Linux CoreOS** (RHCOS), managed by the Machine Config Operator. A change typed by hand on a node is invisible to the cluster and missing on the next node that joins. So the skill has two parts: knowing which knob to turn, and which OpenShift resource turns it.

---

## 2. Where Each Kernel Knob Lives

Every runtime parameter appears as a file under `/proc/sys`. The dots in a sysctl name are slashes in the path, so `vm.dirty_ratio` is `/proc/sys/vm/dirty_ratio`. The top level folder tells you what area a setting belongs to.

| Prefix | What it controls | Example setting | Shared by the whole node? |
|---|---|---|---|
| vm. | Memory, page cache and writeback | vm.dirty_ratio, vm.max_map_count | Yes |
| kernel. | Core kernel behaviour and limits | kernel.pid_max, kernel.shm_rmid_forced | Mostly; IPC ones are per IPC namespace |
| fs. | File system limits | fs.inotify.max_user_watches, fs.aio-max-nr | Yes |
| net.core. | Generic network stack | net.core.somaxconn, net.core.rmem_max | Some are per network namespace |
| net.ipv4. | TCP and IP behaviour | net.ipv4.tcp_keepalive_time | Most are per network namespace |

That last column decides the OpenShift resource. Each pod has its own network namespace, so a TCP setting changed on the node never reaches a pod's sockets. Memory settings are global, so a pod can never set them.

![Where a kernel setting lives. A black node asks: a kernel setting, where does it live? It branches into three. Whole node, such as vm.dirty_ratio and pid_max, in yellow, leads to a Tuned resource applied live by the Node Tuning Operator. One pod's network namespace, such as tcp_keepalive_time, in yellow, leads to the pod securityContext sysctls list. Boot command line, such as hugepages and isolcpus, leads to a MachineConfig with kernelArguments, which needs a reboot.](../images/openshift-kernel-tuning/1796028906391-486008439.png)

*Find where a setting lives first. The resource to use follows from that.*

---

## 3. Reading Kernel Settings on a Node

Read before changing. `oc debug node` starts a privileged pod on the node, and `chroot /host` gives you the node's own tools.

```bash
NODE=$(oc get nodes -l node-role.kubernetes.io/kafka -o name | head -1)
oc debug "$NODE" -- chroot /host sh -c 'sysctl vm.dirty_ratio vm.dirty_background_ratio vm.dirty_expire_centisecs; grep -E "^(MemTotal|Dirty|Writeback):" /proc/meminfo'
```

*Print the writeback settings, then total memory and how much dirty data is waiting to reach disk.*

On Kartik's cluster, at a moment when the bike icon was frozen, the output looked like this; your numbers will differ.

```plaintext
Starting pod/ip-10-0-61-17ap-south-1computeinternal-debug-7xk2p ...
To use host binaries, run `chroot /host`
vm.dirty_ratio = 30
vm.dirty_background_ratio = 10
vm.dirty_expire_centisecs = 3000
MemTotal:       263842420 kB
Dirty:          21934512 kB
Writeback:        412880 kB

Removing debug pod ...
```

- **vm.dirty_background_ratio = 10:** background flusher threads start writing when dirty data passes about 10% of available memory. On a 256 GB node that is roughly 24 GB.
- **vm.dirty_ratio = 30:** when dirty data passes about 30% of available memory, any process that writes is made to wait and help flush.
- **vm.dirty_expire_centisecs = 3000:** data older than 30 seconds is written out on the next flusher wake up, which happens every 5 seconds by default.
- **Dirty: 21934512 kB:** about 21 GB of Kafka data sat in memory, not yet on disk.

Why 30 and not the kernel default of 20? The default OpenShift TuneD profiles pull in `virtual-guest` on virtual machines and `throughput-performance` on bare metal, and those raise the dirty ratios for throughput. Good for batch jobs, painful for a latency sensitive broker.

---

## 4. Kartik's Writeback Storm

Kafka does not call fsync on every message. It writes into the page cache, lets the kernel flush and relies on replication for safety. That is fast, until 20 GB builds up and is pushed to an EBS gp3 volume provisioned for 500 MB a second. Kartik ran `vmstat 5 3` on the node through `oc debug` during a spike.

```plaintext
procs -----------memory---------- ---swap-- -----io---- -system-- ------cpu-----
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 5  0      0 8123456  4212 201345880   0    0   120  3410 18234 30121 14  4 81  1  0
 4 11      0 8109876  4212 201398112   0    0   310 498112 17012 28877 11  6 49 34  0
 3 14      0 8098340  4212 201402564   0    0   280 511904 16544 27991 10  6 46 38  0
```

The first line is an average since boot. In the next two, `bo` (KiB written out per second) jumps to about 500,000, the full speed of the volume. `b`, processes blocked on I/O, climbs to 14, and `wa`, CPU time waiting for I/O, reaches 38%. The disk was not slow on average. It was handed a huge batch all at once.

![The writeback storm in two rows. First row, left to right: Kafka writes into the page cache. Dirty pages pile up, not yet on disk, in yellow. The background limit is hit and flusher threads start. Second row, left to right: the disk is saturated with 24 GB to write. The hard limit is hit and writers are throttled, in yellow. In black, the latency spike, p99 jumps to 3.8 seconds.](../images/openshift-kernel-tuning/1796028909230-176483006.png)

*A large page cache with high dirty limits turns a steady write stream into bursts.*

The fix is not a faster disk. It is to start writing earlier and in smaller pieces, so the disk sees a steady stream instead of a flood.

---

## 5. Changing Node Settings With a Tuned Profile

The **Node Tuning Operator** (NTO) runs on every OpenShift cluster and manages TuneD on each node through the `tuned` daemonset in the `openshift-cluster-node-tuning-operator` namespace. You write a `Tuned` resource with a profile and a rule saying which nodes get it.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: kafka-writeback
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: kafka-writeback
      data: |
        [main]
        summary=Earlier and steadier page cache writeback for Kafka nodes
        include=openshift-node
        [sysctl]
        vm.dirty_background_ratio=2
        vm.dirty_ratio=10
        vm.dirty_expire_centisecs=1000
  recommend:
    - match:
        - label: node-role.kubernetes.io/kafka
      priority: 20
      profile: kafka-writeback
```

*A child profile that keeps every OpenShift default and lowers only the writeback thresholds on Kafka nodes.*

- **include=openshift-node:** inherits the default OpenShift node profile and its parents. Leave it out and platform tuning is silently lost.
- **vm.dirty_background_ratio=2:** background writeback starts at about 5 GB instead of 24 GB.
- **vm.dirty_ratio=10:** writers are throttled only if dirty data still reaches about 25 GB, which should now be rare.
- **vm.dirty_expire_centisecs=1000:** data older than 10 seconds is flushed, so bursts are smaller.
- **priority: 20:** lower numbers win; the default OpenShift profiles use 40.

> **Note**
> 
> The kernel also has `vm.dirty_bytes` and `vm.dirty_background_bytes`. Each pair works as one setting: writing the bytes version sets the ratio to 0 and the other way round. Kartik stayed with ratios so the values clearly override the parent profile's ratios.

```bash
oc apply -f kafka-writeback-tuned.yaml
oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator | grep -E 'NAME|kafka'
```

```plaintext
tuned.tuned.openshift.io/kafka-writeback created
NAME                                         TUNED             APPLIED   DEGRADED   AGE
ip-10-0-61-17.ap-south-1.compute.internal    kafka-writeback   True      False      61d
ip-10-0-74-203.ap-south-1.compute.internal   kafka-writeback   True      False      61d
ip-10-0-90-38.ap-south-1.compute.internal    kafka-writeback   True      False      61d
```

`APPLIED True` and `DEGRADED False` mean TuneD wrote the values, live, with no reboot or drain. `AGE` is the age of each node's Profile object, not of your change. If you see `DEGRADED True`, read the logs of the `tuned` pod on that node; a misspelled sysctl name is the usual cause.

---

## 6. Pod Level Sysctls for the 7 AM Resets

The tracking API kept a pool of connections to a MongoDB Atlas cluster through an AWS NAT gateway. A NAT gateway drops a connection after 350 idle seconds and answers the next packet with a reset. Overnight, pooled connections sat idle for hours, and Linux sends its first TCP keepalive probe only after 7200 seconds by default.

```bash
oc exec -n tracking deploy/tracking-api -- cat /proc/sys/net/ipv4/tcp_keepalive_time
```

```plaintext
7200
```

`tcp_keepalive_time` lives in the pod's network namespace, so a Tuned profile on the node would not change it. Since Kubernetes 1.29, which OpenShift 4.16 and later include, the keepalive settings are on the kubelet's **safe** sysctl list. Safe sysctls only affect the pod's own namespace, so they need no KubeletConfig change and no special SCC.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: tracking
spec:
  replicas: 8
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      securityContext:
        sysctls:
          - name: net.ipv4.tcp_keepalive_time
            value: "120"
          - name: net.ipv4.tcp_keepalive_intvl
            value: "30"
          - name: net.ipv4.tcp_keepalive_probes
            value: "4"
      containers:
        - name: api
          image: quay.io/example/tracking-api:2.7.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
```

*First probe after 120 idle seconds, then every 30 seconds, giving up after 4 missed probes.*

Two cautions. The sysctl only sets the timer; the application or its driver must turn on `SO_KEEPALIVE`. The MongoDB drivers do, and MongoDB's own guidance suggests a keepalive time of about 120 seconds. And settings such as `net.core.somaxconn` are namespaced but *unsafe*, so they also need `allowedUnsafeSysctls` in a KubeletConfig for the node pool and in the pod's SCC, or the pod is rejected.

---

## 7. Kartik's Fix, Step by Step

1. **Measure first:** `/proc/meminfo` showed 21 GB dirty and `vmstat` showed the volume saturated during each spike.
2. **Find where the knob lives:** the dirty settings are node wide, so they belong in a Tuned profile, not in the Kafka pods.
3. **Change one thing:** a Tuned profile on the Kafka nodes lowered the writeback limits and expiry time.
4. **Verify on the node:** `sysctl vm.dirty_background_ratio` read 2 on all three nodes, and `Dirty` in `/proc/meminfo` now stayed under 5 GB.
5. **Fix the pod setting separately:** the tracking API Deployment set three keepalive sysctls.
6. **Watch a full day:** Kafka p99 produce latency stayed between 12 and 22 milliseconds, and the 7 AM reset errors dropped to zero.

The bike icon stopped freezing. The ₹4.2 lakh a month upgrade was cancelled, because bigger nodes would have meant a larger page cache and even bigger bursts.

> 💡 **The lesson behind the fix**
> 
> Kernel defaults are choices someone made for an average machine. When a symptom does not match CPU or memory graphs, read the kernel's own counters, find which layer owns the setting, and change it through the resource that owns that layer. One measured change beats ten copied from a blog.

---

## 8. Common Myths

**✅ Pros**

- Reality: most sysctls from a Tuned profile apply live, with no drain or reboot.
- Reality: TCP settings such as keepalive live in each pod's network namespace and must be set in the pod.
- Reality: OpenShift already tunes nodes through its own profiles; your profile should include them.
- Reality: a higher number is not always better; large dirty limits caused Kartik's spikes.

**❌ Cons**

- Myth: every kernel change on OpenShift needs a node reboot.
- Myth: a sysctl set on the node applies to every pod running on it.
- Myth: RHCOS nodes run plain kernel defaults, so any change is an improvement.
- Myth: raising every limit is a safe way to tune a node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running sysctl -w inside oc debug | Lost after reboot and missing on new nodes | Write a Tuned profile with a match label |
| Leaving out include=openshift-node | Platform tuning is silently dropped on those nodes | Always include the parent profile |
| Setting a TCP setting in a Tuned profile | Pods keep their own default value | Set namespaced sysctls in the pod securityContext |
| Copying ten settings from a blog at once | No way to tell which one helped or hurt | Change one thing, measure, then decide |
| Setting a keepalive sysctl only | The app never sends probes | Make sure the driver enables SO_KEEPALIVE |

---

## 10. Interview Questions on This Topic

OpenShift performance interviews often move to kernel settings once CPU and memory are covered.

| Question | What a strong answer includes |
|---|---|
| How do you change a sysctl on a group of OpenShift nodes? | A Tuned resource with include=openshift-node, a node label match and a priority |
| Why can a pod not set vm.dirty_ratio? | Memory settings are global to the node, not per namespace |
| What are safe and unsafe sysctls? | Safe are namespaced and allowed by default; unsafe need a KubeletConfig and an SCC |
| How do you check a node's kernel values? | oc debug node, chroot /host, sysctl and /proc/meminfo |
| When does a kernel change need a reboot? | Kernel arguments and MachineConfig or KubeletConfig changes; Tuned sysctls do not |

#### A weak answer and a strong one

> If the node is slow we increase the sysctl values on the server and restart it.

> I start with evidence. On our Kafka nodes, /proc/meminfo showed 21 GB of dirty pages and vmstat showed the volume saturated during each spike. Dirty settings are node wide, so I lowered them live with a Tuned profile that includes openshift-node and matches the Kafka label. Keepalive is per network namespace, so it went into the pod securityContext as a safe sysctl. p99 fell from 3.8 seconds to about 20 milliseconds.

The strong answer measures before changing, places each setting at the right layer and gives a result with numbers.

---

## 11. Try This Today

Practise for free on OpenShift Local with a Red Hat developer account, and the kernel parts on any Linux VM.

- **Watch dirty pages:** on a Linux VM run `dd if=/dev/zero of=/var/tmp/big bs=1M count=2000` and, in a second terminal, `watch -n1 'grep -E "^(Dirty|Writeback):" /proc/meminfo'`. See the number rise and then drain, then delete `/var/tmp/big`.
- **Read the defaults:** on OpenShift Local run `oc get tuned default -n openshift-cluster-node-tuning-operator -o yaml` and find the `openshift-node` profile and its priority.
- **Apply a small profile:** label your node, apply a Tuned profile that sets `vm.dirty_background_ratio=5`, and confirm with `oc debug node` and `sysctl`.
- **Try a safe pod sysctl:** run a pod with `net.ipv4.tcp_keepalive_time` set to 120, read `/proc/sys/net/ipv4/tcp_keepalive_time` with `oc exec`, and compare with the node.

---

## 12. Key Takeaways

- Kernel parameters live under /proc/sys; the prefix tells you whether a setting is node wide or per namespace.
- Node wide sysctls go in a Tuned profile that includes openshift-node, applied live by the Node Tuning Operator.
- Namespaced settings such as TCP keepalive go in the pod securityContext; unsafe ones also need a KubeletConfig and an SCC.
- Boot time options go in MachineConfig kernelArguments and cost a rolling reboot.
- Measure first. Kartik fixed 3.8 second spikes and the 7 AM resets with four lines of tuning, not bigger nodes.
- Next up is **Huge pages**, which shows how OpenShift reserves large memory pages on nodes and hands them to pods that need them.
