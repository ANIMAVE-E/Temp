# Nodes

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-nodes

Aadhya was an SRE at a video streaming company in Bengaluru. The playback service ran on an OpenShift 4.18 cluster on AWS with three control plane nodes and nine workers, each with 8 vCPUs and 32 GiB of memory. On the evening of a big India cricket match, traffic was four times a normal Sunday. At 9:14 PM an alert fired: 23 pods had been evicted from one worker, six of them `playback-api` replicas.

The evicted pods restarted on other workers, which were already busy, and viewers in two regions saw buffering for 18 minutes. Aadhya's first instinct was to SSH into the worker. There was no key on the laptop and the security group blocked port 22 anyway. Forty minutes went into trying to get a shell. The real cause, a debug sidecar writing logs into an emptyDir volume until the node's disk was 92% full, was found only the next morning.

Everything Aadhya needed was available through `oc` the whole time. This lesson shows how.

![Map of this topic. In the centre is Nodes. Around it are six parts: what a node is, a machine plus an API object. Node roles, control plane, worker and infra. Reading node health with conditions, allocatable and top. A shell without SSH using oc debug node. Taking a node out with cordon, drain and uncordon. And interview questions, what they really ask.](../images/openshift-nodes/1796033700498-844287642.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Node Is

> 💡 **In one line**
> 
> A node is a virtual or physical machine that runs pods, and in OpenShift every node runs Red Hat Enterprise Linux CoreOS with the kubelet and the CRI-O container runtime, and is represented in the API by a Node object that reports its health and capacity.

A node has two faces. One is the real machine: CPUs, memory, disk and a network card, usually an EC2 instance, an Azure VM or a bare metal server. The other is the **Node object** in the API, which the kubelet on that machine keeps updated with status, conditions and capacity. Most of your work as an engineer is reading and changing that object, not logging into the machine.

On clusters installed with installer provisioned infrastructure, each node also has a **Machine** object in `openshift-machine-api` that describes the cloud instance behind it. If a machine dies, OpenShift can create a replacement from its MachineSet.

---

## 2. Node Roles: Control Plane, Worker and Infra

Roles are labels such as `node-role.kubernetes.io/worker`. The output below is from Aadhya's cluster; your names, ages and versions will differ.

```bash
oc get nodes
```

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION
ip-10-0-14-201.ap-south-1.compute.internal   Ready    control-plane,master   182d   v1.31.6
ip-10-0-45-88.ap-south-1.compute.internal    Ready    control-plane,master   182d   v1.31.6
ip-10-0-77-150.ap-south-1.compute.internal   Ready    control-plane,master   182d   v1.31.6
ip-10-0-21-37.ap-south-1.compute.internal    Ready    worker                 64d    v1.31.6
ip-10-0-52-114.ap-south-1.compute.internal   Ready    worker                 64d    v1.31.6
ip-10-0-63-90.ap-south-1.compute.internal    Ready    worker                 64d    v1.31.6
```

| Role | What runs there | Typical count |
|---|---|---|
| Control plane | API server, etcd, controller manager, scheduler | Exactly 3 in a normal HA cluster |
| Worker | Your application pods | 2 or more, grows with load |
| Infra | Router, registry, monitoring, logging | Optional, usually 3, keeps platform pods off app workers |

Control plane nodes carry a `NoSchedule` taint, so normal app pods never land there. That protects etcd and the API server from a noisy app. Infra nodes are workers with an extra label and usually a taint, so only platform pods that tolerate it run there. Red Hat does not count properly configured infra nodes toward OpenShift subscription cores, which is one more reason teams create them.

---

## 3. Inside a Node

![Inside a node, in two rows. First row: the API server on the control plane, shown in black, talks to the kubelet, highlighted in yellow, which reports status and runs pods. It asks CRI-O to start containers. Second row: the containers are your pods on this node, and they run on RHCOS, the kernel and operating system managed by the Machine Config Operator.](../images/openshift-nodes/1796033702486-340354838.png)

*The kubelet is the node's agent. It is the only thing that talks to the API server for that node.*

- **kubelet:** watches the API for pods assigned to this node, starts them through CRI-O, runs probes and reports node conditions every few seconds.
- **CRI-O:** the container runtime OpenShift uses. You inspect it with `crictl`, not `docker`.
- **RHCOS:** an image based, mostly read only OS. The Machine Config Operator manages its files, kernel arguments and updates, so you do not edit nodes by hand.

```bash
oc get node ip-10-0-52-114.ap-south-1.compute.internal -o wide
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                                                KERNEL-VERSION                 CONTAINER-RUNTIME
ip-10-0-52-114.ap-south-1.compute.internal   Ready    worker   64d   v1.31.6   10.0.52.114   <none>        Red Hat Enterprise Linux CoreOS 418.94.202504080525-0   5.14.0-427.65.1.el9_4.x86_64   cri-o://1.31.7-3.rhaos4.18.el9
```

---

## 4. Reading Node Health

#### Conditions

The kubelet reports a few conditions. This jsonpath prints them one per line; the output is what Aadhya would have seen at 9:14 PM.

```bash
oc get node ip-10-0-52-114.ap-south-1.compute.internal \
  -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

```plaintext
MemoryPressure	False	KubeletHasSufficientMemory
DiskPressure	True	KubeletHasDiskPressure
PIDPressure	False	KubeletHasSufficientPID
Ready	True	KubeletReady
```

| Condition | True means | What the cluster does |
|---|---|---|
| Ready | kubelet is healthy and posting status | If Unknown or False, pods are evicted after about 5 minutes |
| DiskPressure | Free disk or inodes below the eviction threshold | Adds a disk-pressure taint and evicts pods |
| MemoryPressure | Available memory below the threshold, 100Mi by default | Evicts pods, lowest priority and biggest users first |
| PIDPressure | Too many processes on the node | Evicts pods and blocks new ones |

#### Capacity, allocatable and real usage

```bash
oc describe node ip-10-0-52-114.ap-south-1.compute.internal | grep -A 6 -E '^(Capacity|Allocatable):'
oc adm top nodes
```

*Capacity is the machine. Allocatable is what is left for pods after reserved resources and eviction buffers.*

```plaintext
Capacity:
  cpu:                8
  ephemeral-storage:  125238252Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             32301956Ki
  pods:               250
Allocatable:
  cpu:                7500m
  ephemeral-storage:  114345831219
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             31150980Ki
  pods:               250
NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-21-37.ap-south-1.compute.internal    5120m        68%    22841Mi         75%
ip-10-0-52-114.ap-south-1.compute.internal   1904m        25%    9312Mi          30%
ip-10-0-63-90.ap-south-1.compute.internal    5687m        75%    24410Mi         80%
```

A node that stops reporting is a different story. If the kubelet misses its heartbeats for about a minute, Ready turns *Unknown* and the node shows `NotReady`. Pods there get the `node.kubernetes.io/unreachable` taint and are evicted after their default 300 second toleration. On installer provisioned clusters a MachineHealthCheck can go further and replace the machine itself once it stays unhealthy for the time you set.

Read the output above carefully. The node had plenty of CPU and memory left. Disk was the problem, and only the conditions showed it. The scheduler places pods using requests against allocatable, while the kubelet evicts based on real usage. You need both views.

---

## 5. A Shell Without SSH: oc debug node

OpenShift gives cluster admins a shell on any node through the API. No key, no open port 22.

```bash
oc debug node/ip-10-0-52-114.ap-south-1.compute.internal
chroot /host
df -h /var
du -sh /var/lib/kubelet/pods/* | sort -h | tail -2
```

*oc debug starts a privileged pod on that node with the host filesystem at /host. chroot makes host tools like crictl and journalctl work.*

```plaintext
Starting pod/ip-10-0-52-114ap-south-1computeinternal-debug-7xk2p ...
To use host binaries, run `chroot /host`
Pod IP: 10.0.52.114
If you don't see a command prompt, try pressing enter.
sh-5.1# chroot /host
sh-5.1# df -h /var
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme0n1p4  120G  110G   10G  92% /var
sh-5.1# du -sh /var/lib/kubelet/pods/* | sort -h | tail -2
2.1G	/var/lib/kubelet/pods/0c6e1f4a-9b2d-4f5e-8a71-3d2c9e8b7a10
61G	/var/lib/kubelet/pods/8f3a2b1c-7d4e-4a6f-9b8c-1e2d3f4a5b6c
```

One pod directory held 61 GB. Matching the UID to a pod name points at the culprit.

```bash
oc get pods -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,UID:.metadata.uid | grep 8f3a2b1c
```

```plaintext
playback   playback-api-7c9d8f6b5-k2xqw   8f3a2b1c-7d4e-4a6f-9b8c-1e2d3f4a5b6c
```

To read the kubelet log without any shell at all, use `oc adm node-logs`. On OpenShift the kubelet process shows up as `kubenswrapper`.

```bash
oc adm node-logs ip-10-0-52-114.ap-south-1.compute.internal -u kubelet | grep -i 'attempting to reclaim' | tail -1
```

```plaintext
Nov 23 21:14:05.118402 ip-10-0-52-114 kubenswrapper[2291]: I1123 21:14:05.118402    2291 eviction_manager.go:369] "Eviction manager: attempting to reclaim" resourceName="ephemeral-storage"
```

> **Note**
> 
> RHCOS nodes do allow SSH as the `core` user if a key was set at install time, but Red Hat recommends `oc debug node`. A node someone has logged into over SSH gets the annotation `machineconfiguration.openshift.io/ssh=accessed`, a signal that it may have drifted from its managed config.

---

## 6. Taking a Node Out Safely

![Node maintenance flow in two rows. First row: cordon, so no new pods land. Drain, highlighted in yellow, so pods are evicted and rescheduled elsewhere. Maintenance: fix, reboot or replace. Second row: uncordon, highlighted in yellow, so the node is schedulable again, and the node is back in service where new pods can land.](../images/openshift-nodes/1796033706159-596081148.png)

*Cordon stops new work, drain moves existing work, uncordon brings the node back.*

```bash
oc adm cordon ip-10-0-52-114.ap-south-1.compute.internal
oc adm drain ip-10-0-52-114.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data --timeout=10m
oc adm uncordon ip-10-0-52-114.ap-south-1.compute.internal
```

*Drain respects PodDisruptionBudgets. --delete-emptydir-data is needed because emptyDir data is lost when a pod moves.*

```plaintext
node/ip-10-0-52-114.ap-south-1.compute.internal cordoned
node/ip-10-0-52-114.ap-south-1.compute.internal already cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-dns/dns-default-5m8qp, openshift-machine-config-operator/machine-config-daemon-x7k2d, openshift-monitoring/node-exporter-q4wz9
evicting pod playback/playback-api-7c9d8f6b5-k2xqw
evicting pod playback/playback-api-7c9d8f6b5-r8tmn
pod/playback-api-7c9d8f6b5-k2xqw evicted
pod/playback-api-7c9d8f6b5-r8tmn evicted
node/ip-10-0-52-114.ap-south-1.compute.internal drained
node/ip-10-0-52-114.ap-south-1.compute.internal uncordoned
```

---

## 7. Aadhya's Incident, Replayed Properly

1. **See the condition:** the jsonpath check shows DiskPressure True on one worker, while CPU and memory look fine.
2. **Stop more damage:** `oc adm cordon` the node so nothing new lands there.
3. **Find the culprit:** `oc debug node`, `df -h /var` and `du` show one pod using 61 GB.
4. **Fix the cause in Git:** set a `sizeLimit` on the emptyDir and turn the debug sidecar's log level down.
5. **Drain and return:** drain the node so the bad pod's data goes with it, check free space, then uncordon.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: playback-api
  namespace: playback
spec:
  replicas: 6
  selector:
    matchLabels:
      app: playback-api
  template:
    metadata:
      labels:
        app: playback-api
    spec:
      containers:
        - name: api
          image: registry.example.com/playback/api:4.12.0
          resources:
            requests:
              ephemeral-storage: 1Gi
            limits:
              ephemeral-storage: 4Gi
          volumeMounts:
            - name: scratch
              mountPath: /tmp/scratch
      volumes:
        - name: scratch
          emptyDir:
            sizeLimit: 2Gi
```

*With sizeLimit and an ephemeral-storage limit, the kubelet evicts only the pod that overuses disk, before the whole node is in trouble.*

Done this way, the whole incident takes about ten minutes. At the next match, one pod hit its 2 GiB limit and was restarted on its own. The node never reached DiskPressure and no viewer noticed.

> 💡 **What changed**
> 
> Aadhya stopped treating the node as a server to log into and started treating it as an API object to read. Conditions, allocatable, oc debug and drain answered every question without a key or an open port.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc debug node gives cluster admins a shell through the API, no SSH key needed.
- Reality: low CPU and memory do not mean a healthy node; check disk and PID conditions too.
- Reality: the scheduler uses requests against allocatable, not live usage.
- Reality: node changes belong in MachineConfigs, so they survive updates and replacements.

**❌ Cons**

- Myth: you must SSH into a node to debug it.
- Myth: if oc adm top looks fine, the node is fine.
- Myth: a node with idle CPU will always accept new pods.
- Myth: editing files on a node by hand is a normal fix.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting a node without draining | Pods die at once and PDBs are ignored | Cordon, drain, then reboot |
| Using docker commands on a node | Docker is not installed on RHCOS | Use crictl ps, crictl logs, crictl images |
| Watching only CPU and memory | Disk pressure evictions come as a surprise | Alert on node conditions and filesystem usage |
| emptyDir without sizeLimit | One pod can fill the node's disk | Set sizeLimit and ephemeral-storage limits |
| Forgetting to uncordon | The node sits idle and others overload | Check for SchedulingDisabled in oc get nodes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What runs on every OpenShift node? | RHCOS, kubelet, CRI-O, plus daemon set pods such as DNS and machine config daemon |
| Capacity vs allocatable? | Allocatable is capacity minus system reserved and eviction thresholds; scheduler uses it with requests |
| How do you get a shell on a node? | oc debug node, chroot /host, then crictl and journalctl; SSH only as a last resort |
| How do you patch a node safely? | Cordon, drain with ignore daemonsets, respect PDBs, uncordon |
| Pods evicted but CPU is low. Why? | DiskPressure or PIDPressure; check conditions, emptyDir and logs |

#### A weak answer and a strong one

> A node is a server where pods run. If it has a problem I SSH in and restart it.

> A node is a machine running RHCOS, the kubelet and CRI-O, plus a Node object the kubelet keeps updated. I read its conditions first, then capacity and allocatable, then get a shell with oc debug node. During a cricket match night we had evictions with low CPU; the node had DiskPressure from an emptyDir with no size limit. I cordoned it, found the pod with du, added sizeLimit in Git and drained the node.

The strong answer shows the order of checks and a real case where the obvious metric was misleading.

---

## 11. Try This Today

- **Get a cluster:** OpenShift Local with `crc start` gives you one node with admin rights, free.
- **Read the node:** run `oc get nodes -o wide`, the conditions jsonpath from this lesson and `oc describe node`, and note capacity versus allocatable.
- **Get inside:** run `oc debug node/<name>`, `chroot /host`, then `crictl ps` and `df -h /var`.
- **Read logs:** run `oc adm node-logs <name> -u kubelet | tail` and `-u crio`.

---

## 12. Key Takeaways

- A node is a machine running RHCOS, the kubelet and CRI-O, mirrored by a Node object in the API.
- Roles are labels; control plane nodes are tainted so app pods stay off them.
- Conditions show disk, memory and PID pressure that CPU graphs hide.
- oc debug node and oc adm node-logs replace SSH for almost every task.
- Cordon, drain and uncordon is the safe way to take a node out and bring it back.
- Next up is **Pods**, which looks at the smallest unit OpenShift schedules onto these nodes and how its containers share network and storage.
