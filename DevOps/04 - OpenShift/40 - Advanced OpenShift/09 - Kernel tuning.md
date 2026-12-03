# Kernel tuning

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kernel-tuning-2

Samar was a platform engineer at a discount stock broker in Mumbai. Its trading app streamed live prices over websockets, served by a gateway running on six dedicated OpenShift worker nodes. Every weekday at 9:15 AM, when the market opened, about 3.2 lakh traders connected within 90 seconds. For two weeks, roughly 4% of them saw a spinning wheel and then *Connection failed*. Support logged 1,900 complaints, and a few customers missed their opening trades.

CPU on the gateway nodes peaked at 41%. Memory was fine. The pods never restarted. The first suggestion in the war room was to double the nodes, about ₹6 lakh a month more. Samar had a different suspicion: the limits that were being hit were not CPU or memory at all, but small numbers inside the Linux kernel that nobody had looked at since the cluster was installed.

![Map of this topic. A black header node reads Kernel tuning on OpenShift and points to six parts in a dashed box. Where a setting lives, node, pod or boot. Pod sysctls, safe, unsafe and namespaced. Finding the bottleneck, dmesg and nstat. Samar's 9:15 AM rush, 4% of logins failing. Tuned profiles, Node Tuning Operator. Interview questions, what they really ask.](../images/openshift-kernel-tuning-2/1796028455451-651986118.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kernel Tuning Means on OpenShift

> 💡 **In one line**
> 
> Kernel tuning on OpenShift means changing kernel parameters such as sysctls and boot arguments through cluster resources (Tuned profiles, MachineConfigs, KubeletConfigs and pod security contexts), so the change is applied the same way on every matching node and survives reboots and upgrades.

On a single RHEL server you would edit `/etc/sysctl.d/` and run `sysctl -p`. On OpenShift that is the wrong move. The nodes run RHCOS, which the Machine Config Operator manages, and a change made by hand over `oc debug` is invisible to the cluster, missing on new nodes and easy to lose.

There is a second, less obvious catch. Many network sysctls, such as `net.core.somaxconn`, belong to a **network namespace**. Every pod has its own network namespace. So setting that value on the node does nothing for the pod's sockets. Knowing which setting lives where is most of the skill in this topic.

---

## 2. Where a Kernel Setting Lives

| Tool | What it changes | Applied how | Typical examples |
|---|---|---|---|
| Tuned resource (Node Tuning Operator) | Node wide sysctls, some sysfs and CPU settings | Live by TuneD, no reboot for sysctls | nf_conntrack_max, vm.max_map_count, netdev_max_backlog |
| MachineConfig kernelArguments | Kernel command line | Rolling reboot of the pool | transparent_hugepage=never, hugepages |
| Pod securityContext.sysctls | Namespaced sysctls for one pod | At pod start | somaxconn, tcp_max_syn_backlog, ip_local_port_range |
| KubeletConfig allowedUnsafeSysctls | Which unsafe pod sysctls the kubelet accepts | Rolling reboot of the pool | Allowing somaxconn on gateway nodes |

![Decision flow for a kernel setting. In black, a kernel setting to change. Yellow question: is it needed at boot, on the kernel command line? If yes, use a MachineConfig with kernelArguments, which reboots nodes. If no, yellow question: is it per network namespace, for example somaxconn? If yes, use pod sysctls with a KubeletConfig plus an SCC. If no, use a Tuned profile applied live by the Node Tuning Operator.](../images/openshift-kernel-tuning-2/1796028456275-337242710.png)

*Ask two questions and you know which resource to write.*

Kubernetes splits pod sysctls into two groups. **Safe** sysctls, such as `net.ipv4.ip_local_port_range` and `net.ipv4.tcp_syncookies`, only affect the pod's own namespace and are allowed by default. **Unsafe** ones, such as `net.core.somaxconn`, are still namespaced but are not on the safe list, so the kubelet refuses them unless you allow them per node pool.

---

## 3. Finding the Real Bottleneck

Samar started on a gateway node right after 9:15 AM. The outputs below are from an OpenShift 4.20 node; your numbers will differ.

```bash
oc debug node/gateway-1 -- chroot /host sh -c 'dmesg -T | grep conntrack | tail -2; sysctl net.netfilter.nf_conntrack_max net.netfilter.nf_conntrack_count'
```

*Kernel messages about connection tracking, then the table limit and current use.*

```plaintext
Starting pod/gateway-1-debug-k8w2q ...
To use host binaries, run `chroot /host`
[Mon Nov 23 09:15:41 2026] nf_conntrack: nf_conntrack: table full, dropping packet
[Mon Nov 23 09:15:41 2026] nf_conntrack: nf_conntrack: table full, dropping packet
net.netfilter.nf_conntrack_max = 262144
net.netfilter.nf_conntrack_count = 262144

Removing debug pod ...
```

The **connection tracking table** on the node was full. OVN Kubernetes and the firewall rules track every connection, and when the table is full the kernel simply drops new packets. That is a host setting, because conntrack is shared by the whole node.

The second problem was inside the gateway pods. To read a pod's network counters, enter its network namespace from the node.

```bash
oc debug node/gateway-1
chroot /host
CID=$(crictl ps --name gateway -q | head -1)
PID=$(crictl inspect --output go-template --template '{{.info.pid}}' "$CID")
nsenter -t "$PID" -n nstat -az TcpExtListenOverflows TcpExtListenDrops
nsenter -t "$PID" -n sysctl net.core.somaxconn
```

*Find the gateway container, get its process ID, then read counters and settings inside that pod's network namespace.*

```plaintext
#kernel
TcpExtListenOverflows           18342              0.0
TcpExtListenDrops               18342              0.0
net.core.somaxconn = 4096
```

Over 18,000 connections had been dropped because the listen queue was full. The pod's `somaxconn` was the default 4096, no matter what the node said, because each network namespace keeps its own value.

---

## 4. Host Settings With the Node Tuning Operator

The **Node Tuning Operator** (NTO) ships with every OpenShift cluster and runs TuneD on each node through the `tuned` daemonset. You describe a profile in a `Tuned` resource and say which nodes should get it.

```yaml
apiVersion: tuned.openshift.io/v1
kind: Tuned
metadata:
  name: gateway-network
  namespace: openshift-cluster-node-tuning-operator
spec:
  profile:
    - name: gateway-network
      data: |
        [main]
        summary=More connection tracking room for websocket gateway nodes
        include=openshift-node
        [sysctl]
        net.netfilter.nf_conntrack_max=1048576
        net.core.netdev_max_backlog=16384
  recommend:
    - match:
        - label: node-role.kubernetes.io/gateway
      priority: 20
      profile: gateway-network
```

*include=openshift-node keeps all the defaults OpenShift already applies, and adds two settings on top.*

- **include=openshift-node:** inherits the default OpenShift profile. Without it you would silently drop settings the platform relies on.
- **[sysctl]:** the kernel parameters, written as they would be in sysctl.d.
- **match:** applies the profile to nodes carrying the `node-role.kubernetes.io/gateway` label.
- **priority: 20:** lower numbers win. The default OpenShift profiles use 40, so this one takes precedence on gateway nodes.

![How a Tuned profile reaches a node, in two rows. First row, left to right: the Tuned resource, in yellow, holds a profile plus a match rule. The Node Tuning Operator picks a profile per node. A Profile object exists for each node. Second row, left to right: TuneD on the node runs in the tuned daemonset pod. The sysctl is written, in yellow, with no reboot needed. In black, APPLIED True is visible in oc get.](../images/openshift-kernel-tuning-2/1796028456948-757133030.png)

*Tuned profiles change sysctls live. Only bootloader settings need a reboot.*

```bash
oc apply -f gateway-network-tuned.yaml
oc get profiles.tuned.openshift.io -n openshift-cluster-node-tuning-operator | grep -E 'NAME|gateway'
```

```plaintext
tuned.tuned.openshift.io/gateway-network created
NAME        TUNED             APPLIED   DEGRADED   AGE
gateway-1   gateway-network   True      False      34d
gateway-2   gateway-network   True      False      34d
gateway-3   gateway-network   True      False      34d
gateway-4   gateway-network   True      False      34d
gateway-5   gateway-network   True      False      34d
gateway-6   gateway-network   True      False      34d
```

The `AGE` column is the age of each node's Profile object, not of the change. `APPLIED True` and `DEGRADED False` are what matter. If a profile shows `DEGRADED True`, read the logs of the `tuned` pod on that node; a typo in a sysctl name is the usual reason.

---

## 5. Allowing Unsafe Pod Sysctls on One Pool

The gateway nodes already had their own MachineConfigPool called `gateway`. Samar labelled it and created a `KubeletConfig` that allows exactly two unsafe sysctls on that pool only.

```bash
oc label machineconfigpool gateway custom-kubelet=gateway-sysctls
```

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: gateway-sysctls
spec:
  machineConfigPoolSelector:
    matchLabels:
      custom-kubelet: gateway-sysctls
  kubeletConfig:
    allowedUnsafeSysctls:
      - net.core.somaxconn
      - net.ipv4.tcp_max_syn_backlog
```

*Only these two names are accepted, and only on nodes in the gateway pool.*

```bash
oc get machineconfigpool gateway
```

```plaintext
NAME      CONFIG                                              UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
gateway   rendered-gateway-6b1f4e0c2d9a7b3e5f8c1a2d4e6b8c0f   False     True       False      6              2                   2                     0                      34d
```

> **Note**
> 
> A KubeletConfig change rolls through the pool one node at a time, draining and rebooting each. Samar did this on a Saturday, after the gateway had a PodDisruptionBudget so at least five of six nodes were always serving.

---

## 6. Letting One Workload Use Them

Allowing a sysctl on the kubelet is only half of it. The pod's SCC must also list it, and `restricted-v2` does not. Samar copied `restricted-v2` and added a single field, `allowedUnsafeSysctls`.

```yaml
apiVersion: security.openshift.io/v1
kind: SecurityContextConstraints
metadata:
  name: gateway-sysctls
allowHostDirVolumePlugin: false
allowHostIPC: false
allowHostNetwork: false
allowHostPID: false
allowHostPorts: false
allowPrivilegeEscalation: false
allowPrivilegedContainer: false
allowedCapabilities:
  - NET_BIND_SERVICE
allowedUnsafeSysctls:
  - net.core.somaxconn
  - net.ipv4.tcp_max_syn_backlog
readOnlyRootFilesystem: false
requiredDropCapabilities:
  - ALL
runAsUser:
  type: MustRunAsRange
seLinuxContext:
  type: MustRunAs
fsGroup:
  type: MustRunAs
supplementalGroups:
  type: RunAsAny
seccompProfiles:
  - runtime/default
priority: null
users: []
groups: []
volumes:
  - configMap
  - csi
  - downwardAPI
  - emptyDir
  - ephemeral
  - persistentVolumeClaim
  - projected
  - secret
```

*Identical to restricted-v2 except for allowedUnsafeSysctls.*

```bash
oc adm policy add-scc-to-user gateway-sysctls -z ws-gateway -n trading
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:openshift:scc:gateway-sysctls added: "ws-gateway"
```

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ws-gateway
  namespace: trading
spec:
  replicas: 12
  selector:
    matchLabels:
      app: ws-gateway
  template:
    metadata:
      labels:
        app: ws-gateway
      annotations:
        openshift.io/required-scc: gateway-sysctls
    spec:
      serviceAccountName: ws-gateway
      nodeSelector:
        node-role.kubernetes.io/gateway: ""
      securityContext:
        sysctls:
          - name: net.core.somaxconn
            value: "16384"
          - name: net.ipv4.tcp_max_syn_backlog
            value: "16384"
          - name: net.ipv4.ip_local_port_range
            value: "1024 65000"
      containers:
        - name: gateway
          image: quay.io/example/ws-gateway:3.4.1
          ports:
            - containerPort: 8443
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
```

*ip_local_port_range is on the safe list, so it needs no special permission. The other two are unsafe and allowed only through the KubeletConfig and the SCC.*

If you forget the KubeletConfig, the pod is rejected at the node with status `SysctlForbidden`. If you forget the SCC, the pod is never created and the ReplicaSet shows a `FailedCreate` event that names the sysctl. Also check the application. The gateway was written in Go, which reads `somaxconn` when it opens the listener, so it picked up 16384 on its own. An nginx container would also need `backlog=16384` on its `listen` line.

---

## 7. Boot Time Settings: Kernel Arguments

Some settings can only be passed on the kernel command line. For those, use a MachineConfig with `kernelArguments`. The Machine Config Operator adds the argument and reboots each node in the pool.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-gateway-kargs
  labels:
    machineconfiguration.openshift.io/role: gateway
spec:
  kernelArguments:
    - transparent_hugepage=never
```

*A Redis cache on the same gateway pool asked for transparent huge pages to be off from boot.*

```bash
oc debug node/gateway-1 -- chroot /host sh -c "tr ' ' '\n' < /proc/cmdline | grep -E '^(transparent_hugepage|systemd.unified_cgroup_hierarchy)='"
```

*Split the kernel command line into one argument per line and pick out two of them.*

```plaintext
Starting pod/gateway-1-debug-r4m9x ...
To use host binaries, run `chroot /host`
systemd.unified_cgroup_hierarchy=1
transparent_hugepage=never

Removing debug pod ...
```

Because every kernel argument change means a full reboot of the pool, batch them and schedule the rollout. Tuned can also set boot arguments through a `[bootloader]` section, but most teams keep boot arguments in MachineConfigs so they are easy to find.

---

## 8. Samar's Fix, Step by Step

1. **Measure before changing:** `dmesg` showed conntrack drops on the node and `nstat` showed 18,342 listen overflows in the pod.
2. **Fix the node:** a Tuned profile raised `nf_conntrack_max` to 1,048,576 on gateway nodes only, applied live.
3. **Allow the pod settings:** a KubeletConfig on the `gateway` pool allowed `somaxconn` and `tcp_max_syn_backlog`.
4. **Scope the permission:** a copy of `restricted-v2` with `allowedUnsafeSysctls`, granted only to the `ws-gateway` service account.
5. **Set them in the pod:** the Deployment raised the listen queue to 16384 and widened the local port range.
6. **Verify at the next open:** on Monday at 9:15 AM, `nf_conntrack_count` peaked at 611,402 and `TcpExtListenOverflows` stayed at 0.

Failed connections fell from 4% to 0.02%, support tickets about the opening bell dropped to almost none, and nobody had to pay ₹6 lakh a month for six more nodes that would have hit the same limits.

> 💡 **Why more nodes would not have helped**
> 
> Each new node would have started with the same 262,144 conntrack entries and each new pod with the same 4096 listen queue. Scaling copies limits along with capacity. Measuring the kernel counters showed that the limit was a number, not hardware.

---

## 9. Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: network namespaced sysctls like somaxconn must be set in the pod, not on the node.
- Reality: Tuned changes sysctls live; only boot arguments and KubeletConfig changes reboot nodes.
- Reality: unsafe pod sysctls can be allowed for one pool and one service account only.
- Reality: kernel counters such as nstat and conntrack count show limits that CPU graphs never show.

**❌ Cons**

- Myth: a sysctl set on the node applies to every pod on it.
- Myth: every kernel change on OpenShift needs a reboot.
- Myth: unsafe sysctls mean you must use the privileged SCC.
- Myth: if CPU and memory are fine, the node is fine.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running sysctl -w over oc debug | Lost on reboot and missing on new nodes | Write a Tuned profile with a match rule |
| Leaving out include=openshift-node | Default OpenShift tuning is silently dropped | Always include the parent profile |
| Setting somaxconn in a Tuned profile | Pods keep 4096 in their own namespace | Set it in pod securityContext.sysctls |
| Allowing unsafe sysctls on the worker pool | Every app on every worker can use them | Use a dedicated pool and a scoped SCC |
| Rolling KubeletConfig on a weekday | Pool nodes reboot during market hours | Add a PodDisruptionBudget and schedule it |

---

## 10. Interview Questions on This Topic

Performance and SRE interviews for OpenShift roles often turn to sysctls once CPU and memory answers are out of the way.

| Question | What a strong answer includes |
|---|---|
| How do you change a sysctl on OpenShift nodes? | Tuned resource with include=openshift-node, a match label and a priority |
| Why did setting somaxconn on the node not help the pod? | It is per network namespace; each pod has its own value |
| Safe versus unsafe sysctls? | Safe are namespaced and allowed by default; unsafe need KubeletConfig and SCC |
| How do you add a kernel boot argument? | MachineConfig kernelArguments, rolling reboot, check /proc/cmdline |
| How did you prove a kernel limit was the cause? | dmesg conntrack messages, nstat ListenOverflows inside the pod namespace |

#### A weak answer and a strong one

> We SSH into the nodes and increase the sysctl values in sysctl.conf when there are connection problems.

> First I measure. At market open we saw conntrack table full in dmesg and 18,000 listen overflows from nstat inside the pod namespace. Conntrack is node wide, so I raised it with a Tuned profile matched to the gateway nodes. somaxconn is per network namespace, so I allowed it with a KubeletConfig on the gateway pool and a copy of restricted-v2 with allowedUnsafeSysctls, then set it in the pod. Failures went from 4% to 0.02% without adding nodes.

The strong answer measures first, puts each setting in the right place and keeps permissions narrow.

---

## 11. Try This Today

All of this works on OpenShift Local, free with a Red Hat developer account, or partly on any Linux laptop or VM.

- **See namespaces in action:** on a Linux VM run `sudo ip netns add lab`, then compare `sysctl net.core.somaxconn` with `sudo ip netns exec lab sysctl net.core.somaxconn`. Change it in one and watch the other stay the same.
- **Read the default profile:** on OpenShift Local run `oc get tuned default -n openshift-cluster-node-tuning-operator -o yaml` and find the priority of `openshift-node`.
- **Apply a small Tuned profile:** label your node, apply a profile that sets `vm.max_map_count=262144`, and confirm with `oc debug node` and `sysctl vm.max_map_count`.
- **Try a safe pod sysctl:** run a pod with `net.ipv4.ip_local_port_range` in its security context, then read it with `oc exec` and `cat /proc/sys/net/ipv4/ip_local_port_range`.

---

## 12. Key Takeaways

- Change kernel settings through cluster resources, never by hand on a node.
- Tuned profiles from the Node Tuning Operator set node wide sysctls live; always include openshift-node.
- Network namespaced sysctls such as somaxconn belong in the pod; unsafe ones need a KubeletConfig and an SCC that list them.
- Boot arguments go in MachineConfig kernelArguments and cost a rolling reboot.
- Measure with dmesg and nstat first. Samar cut failed logins from 4% to 0.02% without one extra node.
- Next up is **GPU workloads**, which shows how OpenShift finds, shares and schedules expensive GPU cards for AI and ML jobs.
