# Worker nodes

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-worker-nodes-2

Charvi ran the OpenShift platform for an edtech company in Pune that published board exam results for coaching students across Maharashtra. The cluster lived on AWS in the Mumbai region: three control plane nodes and three worker nodes, each an m5.2xlarge with 8 vCPU and 32 GiB of memory. On a normal day the workers sat at about 40% CPU and nobody thought about them.

On results day, at 9:52 AM, the backend team scaled the results API from 12 pods to 40. Only 18 started. The other 22 sat in *Pending*, and about 1.8 lakh students were refreshing the page every few seconds. A developer suggested removing the taint from the control plane nodes so pods could land there. Charvi said no, scaled the worker MachineSet instead, and then watched the clock for six long minutes while new machines booted. The page was slow until 10:21 AM.

Later that week Charvi wrote down everything the team had not understood about worker nodes: what really runs on them, why 8 vCPU never means 8 vCPU for your pods, and how new workers join the cluster. This lesson follows that list.

![Map of this topic. A black header node reads Worker nodes and points to six parts in a dashed box. Top row: what a worker is, where your pods run, and allocatable resources, KubeletConfig and reserves, both in yellow. Middle row: what runs on it, kubelet, CRI-O and MCD, and scale and drain, Charvi's results day. Bottom row: how it joins, MachineSet to Ready node, and interview questions in grey, what they really ask.](../images/openshift-worker-nodes-2/1796029787768-166321771.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Worker Node Is

> 💡 **In one line**
> 
> A worker node, also called a compute node, is a machine in an OpenShift cluster whose job is to run your application pods, managed by the kubelet and CRI-O and kept in shape by the worker MachineConfigPool.

Every OpenShift 4 cluster splits its machines into roles. Control plane nodes run the API server, etcd and the controllers. Worker nodes run your Deployments, StatefulSets, Jobs and builds. Infrastructure nodes are a special kind of worker covered in the next topic.

OpenShift marks a worker with the label `node-role.kubernetes.io/worker=""`. That label is what the default scheduler setup, the worker MachineConfigPool and most node selectors key on. Workers usually run **Red Hat Enterprise Linux CoreOS** (RHCOS), an immutable OS that the cluster itself updates. You do not SSH in and run `dnf update` on them.

|  | Worker node | Infrastructure node | Control plane node |
|---|---|---|---|
| Main job | Run application pods | Run router, registry, monitoring | Run API server, etcd, controllers |
| Role label | node-role.kubernetes.io/worker | node-role.kubernetes.io/infra | node-role.kubernetes.io/master and control-plane |
| Default taint | None | Usually infra NoSchedule, added by you | node-role.kubernetes.io/master:NoSchedule |
| MachineConfigPool | worker | worker, or a custom infra pool | master |
| Typical count | 2 to hundreds | 3, one per zone | 3 |

---

## 2. What Actually Runs on a Worker

A worker is not an empty box waiting for your pods. Before a single application container starts, OpenShift already runs a set of system services and node level pods on it.

![Stack of a worker node from top to bottom: your application pods such as results-api, workers and cron jobs. Below them, node agents that run as pods, such as ovnkube-node, tuned and dns. Below that, the kubelet and CRI-O in yellow, which start and watch containers. Then the Machine Config Daemon, which applies the worker pool config. At the bottom, in black, RHCOS on a VM, an immutable OS on a cloud instance.](../images/openshift-worker-nodes-2/1796029799455-106680587.png)

*Your pods sit on top of a stack the cluster manages for you.*

- **kubelet:** a systemd service that talks to the API server, receives pod specs and reports node status every few seconds.
- **CRI-O:** the container runtime OpenShift uses. The kubelet asks CRI-O to pull images and start containers.
- **Machine Config Daemon:** a DaemonSet pod in `openshift-machine-config-operator` that writes files, systemd units and kernel arguments from the rendered worker config and reboots the node when needed.
- **ovnkube-node:** part of OVN-Kubernetes, the default network plugin, which wires pod networking and Services on the node.
- **Other DaemonSets:** DNS, the node tuning daemon, node-exporter for monitoring, multus for extra networks and the image registry node CA.

All of these take CPU and memory from the node.

---

## 3. How a New Worker Joins the Cluster

On installer provisioned clusters on AWS, Azure, GCP, vSphere and similar platforms, workers come from the Machine API. You never create a VM by hand.

![Join flow in two rows. Top row from left: MachineSet with replicas raised to 4, then Machine, where the cloud VM is created, then Ignition in yellow, which fetches config from the Machine Config Server. Bottom row: CSRs approved in yellow, so the kubelet gets its certificates, then Node Ready in black, joined to the worker pool.](../images/openshift-worker-nodes-2/1796029801002-289089856.png)

*From a replica count to a Ready node, usually in 5 to 10 minutes on a public cloud.*

1. You raise `replicas` on a worker MachineSet in `openshift-machine-api`.
2. The Machine API creates a Machine object, and the cloud provider creates the VM from the RHCOS image.
3. At first boot, Ignition pulls the worker config from the Machine Config Server on port 22623.
4. The kubelet starts and sends a certificate signing request. The cluster machine approver checks it against the Machine and approves it.
5. A second CSR for the kubelet serving certificate is approved, the node turns *Ready* and joins the worker MachineConfigPool.

> **Note**
> 
> On user provisioned clusters with no Machine API, nobody approves those CSRs for you. If a new node never shows up, run `oc get csr` and approve the pending ones with `oc adm certificate approve` after checking they belong to your new machine.

---

## 4. Looking at Workers With oc

These commands need a cluster admin login. The outputs below are from an OpenShift 4.20 cluster on AWS in ap-south-1; your names and versions will differ.

```bash
oc get nodes -l node-role.kubernetes.io/worker
```

*The label selector lists only worker nodes.*

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION
ip-10-0-21-144.ap-south-1.compute.internal   Ready    worker   41d   v1.33.5
ip-10-0-52-87.ap-south-1.compute.internal    Ready    worker   41d   v1.33.5
ip-10-0-77-203.ap-south-1.compute.internal   Ready    worker   41d   v1.33.5
```

```bash
oc get machinesets -n openshift-machine-api
```

*Each MachineSet usually maps to one availability zone.*

```plaintext
NAME                                  DESIRED   CURRENT   READY   AVAILABLE   AGE
edu-prod-7xk2p-worker-ap-south-1a     1         1         1       1           41d
edu-prod-7xk2p-worker-ap-south-1b     1         1         1       1           41d
edu-prod-7xk2p-worker-ap-south-1c     1         1         1       1           41d
```

```bash
oc get mcp worker
```

*The worker MachineConfigPool shows whether every worker has the latest config.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker   rendered-worker-3b1f0c9d8e2a47c6b5f1e0a9d4c7b2e1   True      False      False      3              3                   3                     0                      41d
```

#### Getting a shell on a worker

```bash
oc debug node/ip-10-0-21-144.ap-south-1.compute.internal
chroot /host
systemctl is-active kubelet crio
```

*oc debug starts a privileged pod on the node. chroot /host gives you the host file system and tools.*

```plaintext
active
active
```

Prefer `oc debug node` over SSH. It needs no keys and the API server logs it.

---

## 5. Capacity, Allocatable and Reserved Resources

This is the part that hurt Charvi on results day. Look at what one m5.2xlarge worker really offers the scheduler.

```bash
oc describe node ip-10-0-21-144.ap-south-1.compute.internal | grep -A 6 -E '^(Capacity|Allocatable):'
```

```plaintext
Capacity:
  cpu:                8
  ephemeral-storage:  125238252Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             32408712Ki
  pods:               250
Allocatable:
  cpu:                7500m
  ephemeral-storage:  114345831649
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             31257736Ki
  pods:               250
```

**Capacity** is the machine. **Allocatable** is what pods can request after the kubelet keeps some back for the OS and system services, here 500m CPU and 1 GiB of memory, plus a 100 MiB memory eviction threshold. Then the DaemonSets from section 2 take their requests out of that. The scheduler places pods by *requests*, not by live usage, so a node at 40% CPU can still be full.

Each results API pod requested 1 CPU. Each worker had roughly 6.5 CPU left after system pods, so it could fit 6 of these pods. Three workers meant 18 pods, and the team asked for 40. The scheduler was doing exactly its job.

#### Tuning reserves with a KubeletConfig

On large nodes the fixed default reserve can be too small, and the node runs out of memory under pressure. OpenShift can size the reserve automatically from the node's resources.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: KubeletConfig
metadata:
  name: worker-auto-reserved
spec:
  autoSizingReserved: true
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
  kubeletConfig:
    maxPods: 250
```

*autoSizingReserved lets OpenShift calculate system reserves per node. maxPods 250 is the default, written out here so the team can see it.*

Applying a KubeletConfig makes the Machine Config Operator render a new worker config and roll it out one node at a time, with a drain and reboot for each. Apply it on a quiet day, never at 9:52 AM on results day.

---

## 6. Custom Worker Pools for Special Hardware

Sometimes some workers need different settings: GPU nodes for a recommendation model, or high memory nodes for a cache. You give them an extra role label and their own MachineConfigPool that still inherits all the normal worker configs.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: worker-highmem
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values:
          - worker
          - worker-highmem
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/worker-highmem: ""
```

*The pool picks up every worker MachineConfig plus any labelled worker-highmem, and owns nodes that carry the worker-highmem role label.*

```bash
oc label node ip-10-0-77-203.ap-south-1.compute.internal node-role.kubernetes.io/worker-highmem=""
oc get mcp worker-highmem
```

*Once labelled, the node moves from the worker pool to the new pool.*

```plaintext
NAME             CONFIG                                                     UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
worker-highmem   rendered-worker-highmem-9c2e7a1b4d6f80e35a7c1b9d2f4e6a80   True      False      False      1              1                   1                     0                      3m
```

For nodes created by a MachineSet, put the label in the MachineSet template under `spec.template.spec.metadata.labels` so every new machine gets it automatically. A label added by hand is lost when the machine is replaced.

---

## 7. Charvi's Results Day, Done Properly

For the next results day, three weeks later, Charvi turned the lessons into a plan. Capacity was added the evening before, and maintenance used drain instead of luck.

1. **Do the maths:** 40 pods at 1 CPU each plus room for other services needs about 45 CPU of requests. At about 6.5 per worker, that is 7 workers.
2. **Scale ahead:** raise each zone's MachineSet the night before, not when traffic arrives.
3. **Wait for Ready:** check that every new node is *Ready* and the worker pool shows all machines updated.
4. **Pre-pull the image:** scale the Deployment to 40 at 9 PM so images are cached and pods are warm.
5. **Scale back down:** after the peak, lower the replicas. The Machine API drains a node before deleting its machine.

```bash
oc scale machineset edu-prod-7xk2p-worker-ap-south-1a -n openshift-machine-api --replicas=3
oc scale machineset edu-prod-7xk2p-worker-ap-south-1b -n openshift-machine-api --replicas=2
oc scale machineset edu-prod-7xk2p-worker-ap-south-1c -n openshift-machine-api --replicas=2
oc get machines -n openshift-machine-api -l machine.openshift.io/cluster-api-machine-role=worker
```

*Seven workers spread over three zones.*

```plaintext
NAME                                        PHASE         TYPE         REGION       ZONE          AGE
edu-prod-7xk2p-worker-ap-south-1a-4kq8d     Running       m5.2xlarge   ap-south-1   ap-south-1a   41d
edu-prod-7xk2p-worker-ap-south-1a-r7m2x     Running       m5.2xlarge   ap-south-1   ap-south-1a   6m
edu-prod-7xk2p-worker-ap-south-1a-z9t5c     Provisioned   m5.2xlarge   ap-south-1   ap-south-1a   6m
edu-prod-7xk2p-worker-ap-south-1b-h3w6n     Running       m5.2xlarge   ap-south-1   ap-south-1b   41d
edu-prod-7xk2p-worker-ap-south-1b-p8v1k     Running       m5.2xlarge   ap-south-1   ap-south-1b   6m
edu-prod-7xk2p-worker-ap-south-1c-b5j7q     Running       m5.2xlarge   ap-south-1   ap-south-1c   41d
edu-prod-7xk2p-worker-ap-south-1c-x2d4f     Running       m5.2xlarge   ap-south-1   ap-south-1c   6m
```

#### Taking one worker out for maintenance

```bash
oc adm cordon ip-10-0-52-87.ap-south-1.compute.internal
oc adm drain ip-10-0-52-87.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data --timeout=300s
oc adm uncordon ip-10-0-52-87.ap-south-1.compute.internal
```

*Cordon stops new pods, drain evicts running ones while respecting PodDisruptionBudgets, uncordon puts the node back in service.*

```plaintext
node/ip-10-0-52-87.ap-south-1.compute.internal cordoned
node/ip-10-0-52-87.ap-south-1.compute.internal already cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-dns/dns-default-8wq4m, openshift-machine-config-operator/machine-config-daemon-l6zt2, openshift-ovn-kubernetes/ovnkube-node-jx7hp
evicting pod results/results-api-6f8d9c7b5-qk2lm
evicting pod results/results-api-6f8d9c7b5-w9ntr
pod/results-api-6f8d9c7b5-qk2lm evicted
pod/results-api-6f8d9c7b5-w9ntr evicted
node/ip-10-0-52-87.ap-south-1.compute.internal drained
node/ip-10-0-52-87.ap-south-1.compute.internal uncordoned
```

On the second results day all 40 pods were Running by 9:05 PM the night before. At 10 AM the API answered in about 180 milliseconds, and the only alert of the morning was a reminder to scale back down.

> 💡 **Why not just use the control plane nodes?**
> 
> Control plane nodes hold etcd and the API server. If a busy application starves them of CPU or memory, every oc command, every controller and every deployment in the cluster slows down or fails. Extra capacity for apps should always come from workers.

---

## 8. Common Myths

**✅ Pros**

- Reality: pods get allocatable resources, which is capacity minus system reserves and eviction thresholds.
- Reality: the scheduler uses pod requests, so a node with low live usage can still refuse new pods.
- Reality: RHCOS workers are updated by the Machine Config Operator, not by hand.
- Reality: on installer provisioned clusters, MachineSets create and replace workers for you.

**❌ Cons**

- Myth: an 8 vCPU worker gives your pods all 8 vCPU.
- Myth: if CPU usage is at 40%, there is room for more pods.
- Myth: you patch workers by SSH and dnf like any RHEL server.
- Myth: adding a worker means building a VM and joining it by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing the control plane taint to fit more pods | Apps compete with etcd and the API server | Scale worker MachineSets |
| Labelling nodes by hand on MachineSet machines | Labels vanish when a machine is replaced | Put labels in the MachineSet template |
| Changing files on a node over SSH | The MCD marks the node degraded or overwrites it | Ship changes as MachineConfig or KubeletConfig |
| Scaling up when traffic arrives | New workers take 5 to 10 minutes to be Ready | Scale ahead of known peaks |
| Draining without PodDisruptionBudgets | All replicas of an app can be evicted at once | Define PDBs for important apps |
| Ignoring pending CSRs on UPI clusters | New nodes never appear in oc get nodes | Check oc get csr and approve valid ones |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What runs on an OpenShift worker? | kubelet and CRI-O on RHCOS, MCD, OVN-Kubernetes and other DaemonSets, then app pods |
| Capacity vs allocatable? | System reserves and eviction thresholds; scheduler works on requests |
| How do you add a worker? | Scale a MachineSet; Machine, Ignition from MCS, CSR approval, Ready |
| A new node never appears. Why? | Pending CSRs on UPI, Ignition failing to reach port 22623, cloud quota |
| How do you patch a worker safely? | Cordon, drain with PDBs, MachineConfig rollout, uncordon |

#### A weak answer and a strong one

> Worker nodes are the servers where pods run. If we need more, we add more servers.

> Workers are RHCOS machines labelled node-role.kubernetes.io/worker, managed by the worker MachineConfigPool. The kubelet and CRI-O run the pods, and DaemonSets like ovnkube-node take a share of resources, so allocatable is less than capacity. On IPI clusters I add workers by scaling a MachineSet; the new machine pulls Ignition from the Machine Config Server, its CSRs get approved and it turns Ready. Before a known traffic peak I scale up the evening before, because a new node takes several minutes.

The strong answer names the pieces, explains why resources shrink, and shows a habit learned from real operations.

---

## 11. Try This Today

Explore a worker node for free on your laptop in about 45 minutes with **Red Hat OpenShift Local**, which needs a free Red Hat developer account for the pull secret.

- **Set up:** download OpenShift Local, then run `crc setup` and `crc start` and paste your pull secret when asked.
- **Log in:** run `eval $(crc oc-env)` and log in as kubeadmin with the command `crc start` prints.
- **Inspect:** run `oc get nodes --show-labels`. The single node carries both the master and worker roles, which is why it can run your pods.
- **Compare:** run `oc describe node` and write down capacity, allocatable and the Allocated resources section.
- **Look inside:** run `oc debug node/<name>`, then `chroot /host` and `systemctl status kubelet crio`.

---

## 12. Key Takeaways

- Worker nodes run your application pods and carry the node-role.kubernetes.io/worker label.
- Each worker runs RHCOS, the kubelet, CRI-O, the Machine Config Daemon and several node level DaemonSets.
- Allocatable is less than capacity, and the scheduler places pods by requests, not live usage.
- New workers come from MachineSets: Machine, Ignition, CSR approval, then Ready.
- Change workers with MachineConfig and KubeletConfig, maintain them with cordon and drain, and scale before known peaks.
- Next up is **Infrastructure nodes**, which moves the router, registry and monitoring off your workers onto their own dedicated machines.
