# Kubelet

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-kubelet

Aadhya was an SRE at a health insurance claims company in Chennai. The company ran OpenShift 4.17 on VMware with six worker nodes, each with a 120 GB disk. Every night at 1 AM, a batch of 12 `claims-etl` pods read the day's claims, built reports for 40 partner hospitals and had them ready by 6 AM.

One Thursday the reports were 2 hours and 40 minutes late. When Aadhya logged in, 47 pods across two workers showed as `Evicted`, and not only the ETL pods. The claims API and a notification service on the same nodes had been thrown out too. Three hospitals invoked the late report clause in their contracts, about ₹1.2 lakh in penalties. Nobody had deleted anything. The scheduler had not moved anything. The pods were removed by a process most of the team had never heard of: the kubelet on each node.

![Map of this topic. A black header node reads Kubelet and points to six parts. The node agent, one per node. Running a pod, watch, CRI-O and probes. Reaching it, oc debug and node-logs. Pressure and eviction, disk, memory and PIDs. KubeletConfig, tuning through the Machine Config Operator. Interview questions, what they really ask.](../images/openshift-kubelet/1796033015872-660523852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Kubelet Actually Is

> 💡 **In one line**
> 
> The kubelet is the agent that runs on every node, takes the pods assigned to that node, asks the container runtime to start them, keeps checking their health, and reports the node's and the pods' status back to the API server.

The scheduler decides *which* node a pod goes to. The controller manager decides *how many* pods should exist. Neither of them starts a single container. That work happens on the node itself, and the kubelet is the only Kubernetes component that does it.

On OpenShift, every node runs Red Hat Enterprise Linux CoreOS (RHCOS), and the kubelet runs as a normal systemd service called `kubelet.service`, not as a pod. That matters. If the kubelet stops, the node cannot report itself and cannot be fixed with `oc` commands that depend on the kubelet, such as `oc logs` and `oc exec`.

> The control plane makes decisions. The kubelet is where those decisions turn into running processes.

---

## 2. How the Kubelet Runs a Pod

The kubelet watches the API server for pods whose `spec.nodeName` matches its own node. When one appears, it works through a fixed sequence.

![How the kubelet runs a pod, in two rows. First row: the API server has a pod bound to the node. The kubelet sees it, in yellow, through a watch on its node. CRI-O pulls the image and creates the containers. Second row: volumes and probes, the kubelet mounts volumes and checks health. Final black node: status reported, Running and Ready.](../images/openshift-kubelet/1796033016814-144859038.png)

*The kubelet does not run containers itself. It instructs CRI-O through the Container Runtime Interface.*

- **Admit:** check the pod fits on this node, for example enough allocatable CPU and memory and no conflicting host ports.
- **Prepare:** create the pod's cgroup, mount volumes such as ConfigMaps, Secrets and PVCs, and set up the pod network through CRI-O and the network plugin.
- **Start:** ask CRI-O over the CRI socket `/var/run/crio/crio.sock` to pull images and start init containers, then the main containers.
- **Watch:** run startup, liveness and readiness probes, restart containers that fail according to `restartPolicy`.
- **Report:** write pod status and the node's conditions back to the API server, and renew the node's heartbeat Lease in `kube-node-lease` every 10 seconds.

Probes are a kubelet job. When a liveness probe fails and a container restarts, it is the kubelet on that node that killed and restarted it, not the control plane.

---

## 3. Reaching the Kubelet on an RHCOS Node

RHCOS nodes are not meant for SSH in daily work. The supported way in is a debug pod. On an OpenShift 4.17 cluster the output looks like this; your names and IPs will differ.

```bash
oc debug node/worker-2
```

*This starts a privileged pod on that node with the host file system mounted at /host.*

```plaintext
Starting pod/worker-2-debug-k8x2p ...
To use host binaries, run `chroot /host`
Pod IP: 10.10.4.22
If you don't see a command prompt, try pressing enter.
sh-5.1#
```

```bash
chroot /host
systemctl status kubelet --no-pager | head -3
```

*Inside the debug shell, switch to the host and check the service.*

```plaintext
● kubelet.service - Kubernetes Kubelet
     Loaded: loaded (/etc/systemd/system/kubelet.service; enabled; preset: disabled)
     Active: active (running) since Mon 2026-11-02 09:14:31 UTC; 3 weeks 6 days ago
```

You can also read kubelet logs without entering the node at all. `oc adm node-logs` reads the journal through the API server.

```bash
oc adm node-logs worker-2 -u kubelet --since=-2h | grep -i 'eviction manager' | tail -3
```

```plaintext
Nov 26 01:42:10 worker-2 kubenswrapper[2154]: I1126 01:42:10.512887    2154 eviction_manager.go:366] "Eviction manager: attempting to reclaim" resourceName="ephemeral-storage"
Nov 26 01:42:11 worker-2 kubenswrapper[2154]: I1126 01:42:11.904221    2154 eviction_manager.go:377] "Eviction manager: must evict pod(s) to reclaim" resourceName="ephemeral-storage"
Nov 26 01:42:11 worker-2 kubenswrapper[2154]: I1126 01:42:11.904512    2154 eviction_manager.go:395] "Eviction manager: pods ranked for eviction" pods=["reports/claims-etl-7f6d9c8b5-x2kqp","claims/claims-api-5d8b7f9c6-9hv4n"]
```

On OpenShift the kubelet process appears as `kubenswrapper` in the journal because it is started through a small wrapper. The messages are the normal kubelet ones.

---

## 4. Files and Ports Worth Knowing

| Item | Where or what | Why you care |
|---|---|---|
| Kubelet config | /etc/kubernetes/kubelet.conf | The live settings, written by the Machine Config Operator |
| Kubelet kubeconfig | /var/lib/kubelet/kubeconfig | How the kubelet authenticates to the API server |
| Static pod manifests | /etc/kubernetes/manifests | Control plane pods the kubelet runs without the scheduler |
| Data directory | /var/lib/kubelet | Pod volumes and emptyDir data live here |
| CRI socket | /var/run/crio/crio.sock | Where the kubelet talks to CRI-O |
| Kubelet API | TCP 10250, TLS | Used by oc logs, oc exec and metrics scraping |
| Health check | 127.0.0.1:10248/healthz | Local check that the kubelet process is alive |

> **Note**
> 
> Never edit /etc/kubernetes/kubelet.conf by hand on OpenShift. The Machine Config Operator sees the drift, marks the node degraded and expects you to fix it through a KubeletConfig.

---

## 5. Node Pressure and Eviction

This is the part that hit Aadhya. The kubelet constantly measures free memory, free disk on the node file system and the image file system, and free process IDs. When one of them drops below a **hard eviction threshold**, the kubelet protects the node by removing pods. The defaults are `memory.available<100Mi`, `nodefs.available<10%`, `nodefs.inodesFree<5%` and `imagefs.available<15%`.

![Node pressure eviction in two rows. First row: the disk fills up from emptyDir scratch files. It goes below threshold, nodefs under 10 percent, in yellow. The DiskPressure condition and taint are set. Second row: the kubelet reclaims first with image and pod garbage collection. It ranks pods by usage over request, in yellow. Final black node: evict, the pod is marked Failed.](../images/openshift-kubelet/1796033017661-856370489.png)

*The kubelet tries to free space itself before it removes any pod.*

Pods are ranked by how far their usage exceeds their request. A pod with no ephemeral storage request that writes 32 GiB of scratch data is the first candidate. But if reclaiming that pod is not enough, other pods on the node go too. That is how the claims API got evicted along with the ETL job.

```bash
oc get node worker-2 -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

```plaintext
MemoryPressure	False	KubeletHasSufficientMemory
DiskPressure	True	KubeletHasDiskPressure
PIDPressure	False	KubeletHasSufficientPID
Ready	True	KubeletReady
```

```bash
oc get events -n reports --field-selector reason=Evicted -o custom-columns=POD:.involvedObject.name,MESSAGE:.message --no-headers | head -1
```

```plaintext
claims-etl-7f6d9c8b5-x2kqp   The node was low on resource: ephemeral-storage. Threshold quantity: 12884901888, available: 11534336Ki. Container etl was using 33554432Ki, request is 0, has larger consumption of ephemeral-storage.
```

That one message tells you everything: which resource, the threshold (10% of a 120 GiB disk), what was left, and which container used how much with no request at all.

---

## 6. Tuning the Kubelet with KubeletConfig

On OpenShift you change kubelet settings with a `KubeletConfig` custom resource. The Machine Config Operator turns it into a MachineConfig and rolls it out to every node in the selected pool, draining and rebooting them one at a time.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-image-gc
spec:
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
  kubeletConfig:
    imageGCHighThresholdPercent: 75
    imageGCLowThresholdPercent: 65
    systemReserved:
      cpu: 1000m
      memory: 2Gi
```

*Start image garbage collection earlier and reserve more room for system daemons on worker nodes.*

Image garbage collection normally starts when the image disk passes 85% and cleans down to 80%. Lowering it to 75 and 65 means unused images are removed long before the 10% eviction threshold is close. `systemReserved` keeps CPU and memory aside for the operating system, CRI-O and the kubelet itself, so a busy node does not starve them.

```bash
oc apply -f worker-image-gc.yaml
oc get kubeletconfig worker-image-gc
oc get machineconfigpool worker
```

```plaintext
kubeletconfig.machineconfiguration.openshift.io/worker-image-gc created
NAME              AGE
worker-image-gc   4s
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-3b9f6c2d8e1a47f05c6b2a9d4e7f1c03   False     True       False      6              1                   1                     0                      412d
```

Plan this for a quiet window. Six workers rebooting one by one can take 30 to 60 minutes, and pods without enough replicas will feel each drain.

---

## 7. Aadhya's Night Shift, Replayed Properly

Aadhya fixed the problem in the workload first and tuned the kubelet second.

1. **Read the evidence:** the Evicted events and the kubelet journal named ephemeral storage and the claims-etl container.
2. **Move scratch data off the node:** give each ETL pod a 50 GiB PVC for temporary files instead of an emptyDir.
3. **Declare what remains:** add ephemeral storage requests and limits, so the kubelet evicts only a pod that breaks its own limit.
4. **Start image GC earlier:** apply the KubeletConfig from section 6 during the Sunday window.
5. **Alert before pressure:** add an alert when node disk free drops below 20%.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: claims-etl
  namespace: reports
spec:
  parallelism: 12
  completions: 12
  template:
    spec:
      restartPolicy: OnFailure
      containers:
        - name: etl
          image: image-registry.openshift-image-registry.svc:5000/reports/claims-etl:3.2.1
          env:
            - name: TMPDIR
              value: /scratch
          resources:
            requests:
              cpu: "1"
              memory: 2Gi
              ephemeral-storage: 2Gi
            limits:
              memory: 2Gi
              ephemeral-storage: 4Gi
          volumeMounts:
            - name: scratch
              mountPath: /scratch
      volumes:
        - name: scratch
          ephemeral:
            volumeClaimTemplate:
              spec:
                accessModes:
                  - ReadWriteOnce
                resources:
                  requests:
                    storage: 50Gi
```

*A generic ephemeral volume gives each pod its own PVC that is deleted with the pod, so scratch data no longer touches the node disk.*

The next run used 12 PVCs of 50 GiB each, node disk usage stayed under 40%, and the reports were ready at 4:10 AM. Two weeks later a buggy build wrote past 4 GiB of local logs. The kubelet evicted only that one ETL pod, the Job retried it, and the claims API never noticed.

> 💡 **What changed**
> 
> The kubelet's rules stayed the same. Aadhya stopped letting one workload use the node's disk without declaring it, so when the kubelet had to choose, it chose the right pod, and most nights it never had to choose at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: the kubelet runs as a systemd service on every RHCOS node, including control plane nodes.
- Reality: node pressure eviction is decided locally by the kubelet, not by the scheduler or controller manager.
- Reality: the kubelet asks CRI-O to run containers; it does not create them itself.
- Reality: on OpenShift kubelet settings change through KubeletConfig and the Machine Config Operator.

**❌ Cons**

- Myth: the kubelet is a pod you can see in some openshift namespace.
- Myth: the control plane decides which pods to evict when a disk fills.
- Myth: the kubelet is the container runtime.
- Myth: you tune the kubelet by editing its config file on each node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ephemeral storage requests or limits | One pod fills the disk and neighbours get evicted | Set requests and limits, move big scratch data to a PVC |
| Editing kubelet.conf on a node | MCO marks the node degraded and the change is lost | Create a KubeletConfig for the pool |
| Applying KubeletConfig at peak hours | Every node in the pool drains and reboots | Apply in a maintenance window and watch the pool |
| Debugging with oc exec on a NotReady node | It fails because it needs the kubelet | Use oc adm node-logs or the cloud or VM console |
| Ignoring pending CSRs after a long node shutdown | The kubelet cannot renew certificates and stays NotReady | Check oc get csr and approve valid node requests |

---

## 10. Interview Questions on This Topic

Kubelet questions check whether you know what happens on the node after the control plane has done its part.

| Question | What a strong answer includes |
|---|---|
| What does the kubelet do? | Watches pods bound to its node, drives CRI-O, mounts volumes, runs probes, reports status and heartbeats |
| How does the kubelet run on OpenShift? | systemd service on RHCOS, config written by the Machine Config Operator |
| Why would pods show Evicted? | Node pressure: memory, disk or PIDs below hard thresholds; ranking by usage over request |
| How do you change kubelet settings? | KubeletConfig with a machineConfigPoolSelector, rolled out with node drains and reboots |
| Node is NotReady. Where do you look? | Heartbeat Lease, kubelet journal through node-logs, CRI-O status, pending CSRs |

#### A weak answer and a strong one

> The kubelet is the thing on the node that runs pods.

> The kubelet is the node agent. It watches the API server for pods bound to its node, asks CRI-O over the CRI socket to pull images and start containers, mounts volumes, runs probes and reports status plus a heartbeat Lease. On OpenShift it is a systemd service on RHCOS, tuned only through KubeletConfig. We once had 47 pods evicted for disk pressure because an ETL job wrote scratch data with no ephemeral storage request, so we moved scratch to generic ephemeral volumes and set limits.

The strong answer walks through the real sequence, mentions OpenShift specifics and ends with an incident the candidate understood well enough to fix.

---

## 11. Try This Today

Use Red Hat OpenShift Local, which is free with a Red Hat account and runs a single node cluster on your laptop. It needs about 9 GB of RAM for the VM.

- **Get in:** run `crc start`, log in as kubeadmin, then `oc get nodes` to find the node name.
- **Visit the kubelet:** run `oc debug node/NODE`, then `chroot /host` and `systemctl status kubelet`.
- **Read its logs:** run `oc adm node-logs NODE -u kubelet --since=-10m` and find a probe or image pull line.
- **Watch a limit work:** create a pod with an `ephemeral-storage` limit of 100Mi that writes 200 MB with `dd` to its own file system, then read the Evicted event.

---

## 12. Key Takeaways

- The kubelet is the agent on every node that turns pods bound to that node into running containers.
- On OpenShift it is a systemd service on RHCOS and reaches CRI-O through /var/run/crio/crio.sock.
- It runs probes, mounts volumes, reports status and renews the node heartbeat Lease.
- Node pressure eviction is a local kubelet decision, ranked by usage over request, so requests and limits matter.
- Change kubelet settings with KubeletConfig and expect the pool to drain and reboot.
- Next up is **CRI-O**, which covers the container runtime the kubelet talks to on every OpenShift node.
