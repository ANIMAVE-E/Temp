# Live migration

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-live-migration

Charvi was an SRE at a chain of diagnostic labs in Hyderabad. The company ran 64 virtual machines on six OpenShift worker nodes: the lab information system, the report portal patients used to download results, two PostgreSQL VMs and a few Windows servers for the machines that read blood samples. Every month the cluster took an OpenShift update, and every update drained and rebooted the nodes one by one.

Last month's update went badly. The drain of `worker-3` sat stuck for two hours. Seven VMs refused to move because their disks were on an old ReadWriteOnce StorageClass, and four VMs with no eviction strategy were simply shut down. One of them was the report portal. For 25 minutes on a Sunday morning, about 1,800 patients could not download their reports, and the support phone line lit up. The platform could move running VMs between nodes without anyone noticing. Charvi's cluster just was not set up to let it.

![Map of this topic. A black header node, Live migration, points to six parts in a dashed box. How it works, memory copied live. Node drains, eviction strategy decides. What blocks it, storage, NICs and devices. Tuning and networks, limits, policies and its own NIC. Running one, virtctl migrate and VMIM. And interview questions, what they really ask, in grey.](../images/openshift-live-migration/1796028612698-13119125.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Live Migration Is

> 💡 **In one line**
> 
> Live migration moves a running virtual machine from one OpenShift node to another, copying its memory and state while it keeps running, so users see at most a pause of a moment instead of a reboot.

A VM in OpenShift Virtualization is a QEMU process inside a `virt-launcher` pod. Pods cannot move; Kubernetes only deletes and recreates them. Live migration gets around this by starting a second virt-launcher pod on another node and handing the running VM over to it. The VM keeps its disks, its memory, its open connections and its guest IP address.

This is different from the previous topic, VM migration, which moves VMs from another platform into OpenShift. Live migration happens inside one cluster, between nodes, many times a month: during updates, hardware maintenance and rebalancing.

---

## 2. How It Works Under the Hood

KubeVirt uses the pre-copy method by default, the same idea that vMotion users will recognise.

![Live migration in two rows. Top row: migration requested by virtctl, a drain or a VMIM. Target pod scheduled, a new virt-launcher. Memory pre-copy, pages sent while the VM runs, in yellow. Bottom row: dirty pages resent until few remain. Short pause for the last pages and CPU state, in yellow. VM runs on the target and the source pod is removed, in black.](../images/openshift-live-migration/1796028613560-454517397.png)

*Most memory moves while the VM runs. Only the last small piece needs a pause.*

- **Request:** something creates a `VirtualMachineInstanceMigration` (VMIM): you with `virtctl migrate`, a node drain, or a cluster update.
- **Target:** the scheduler places a new virt-launcher pod on another node that fits the VM's CPU, memory and node selectors.
- **Pre-copy:** memory pages are sent over the network while the VM keeps running. Pages the guest changes in the meantime are marked dirty and sent again.
- **Switch over:** when few dirty pages remain, the VM pauses very briefly, the last pages and CPU state move, and the VM resumes on the target.
- **Clean up:** the source pod is deleted. Disks never moved, because both nodes could reach the same shared volume.

If the guest writes memory faster than the network can copy it, the migration never converges. That is where auto converge, post copy and bandwidth limits come in, covered in section 6.

---

## 3. What Makes a VM Live Migratable

Every running VMI carries a `LiveMigratable` condition. Check it before maintenance, not during it. On Charvi's cluster, one of the stuck VMs said this:

```bash
oc get vmi lab-reports-01 -n lab -o jsonpath='{.status.conditions[?(@.type=="LiveMigratable")]}'
```

```plaintext
{"lastProbeTime":null,"lastTransitionTime":null,"message":"cannot migrate VMI: PVC lab-reports-01-root is not shared, live migration requires that all PVCs must be shared (using ReadWriteMany access mode)","reason":"DisksNotLiveMigratable","status":"False","type":"LiveMigratable"}
```

| Blocker | Why it blocks | Fix |
|---|---|---|
| ReadWriteOnce disk | The target node cannot attach the disk while the source still uses it | RWX storage, such as the ODF virtualization class or RWX block on a SAN |
| Bridge binding on the pod network | The guest holds the pod IP, which changes on the new node | Masquerade on the pod network; bridge only on secondary networks |
| PCI passthrough or host devices | The device is physically tied to one node | Plan downtime, or check your release for supported device migration |
| CPU model the target cannot offer | The guest saw CPU features the target node lacks | Use a common CPU model across nodes instead of host passthrough |
| Not enough room on other nodes | The target pod stays Pending | Keep spare capacity of at least one node's worth of VMs |

---

## 4. Running and Watching a Migration

The quick way is `virtctl`. The outputs below are from Charvi's cluster after the storage fix; your node names will differ.

```bash
oc get vmi lab-db-01 -n lab
virtctl migrate lab-db-01 -n lab
oc get vmim -n lab -w
```

```plaintext
NAME        AGE   PHASE     IP            NODENAME                  READY
lab-db-01   9d    Running   10.129.2.31   worker-3.ocp.hlth.local   True
VM lab-db-01 was scheduled to migrate
NAME                        PHASE             VMI
kubevirt-migrate-vm-7x2kq   Scheduling        lab-db-01
kubevirt-migrate-vm-7x2kq   PreparingTarget   lab-db-01
kubevirt-migrate-vm-7x2kq   Running           lab-db-01
kubevirt-migrate-vm-7x2kq   Succeeded         lab-db-01
```

The same thing as YAML, which is handy in automation and GitOps:

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachineInstanceMigration
metadata:
  name: migrate-lab-db-01
  namespace: lab
spec:
  vmiName: lab-db-01
```

Afterwards, the VMI shows where it came from and where it went:

```bash
oc get vmi lab-db-01 -n lab -o jsonpath='{.status.migrationState.sourceNode}{" -> "}{.status.migrationState.targetNode}{"  completed="}{.status.migrationState.completed}{"\n"}'
oc get vmi lab-db-01 -n lab
```

```plaintext
worker-3.ocp.hlth.local -> worker-5.ocp.hlth.local  completed=true
NAME        AGE   PHASE     IP            NODENAME                  READY
lab-db-01   9d    Running   10.130.0.57   worker-5.ocp.hlth.local   True
```

Notice the pod IP changed from 10.129.2.31 to 10.130.0.57. That is expected: the new virt-launcher pod has a new pod IP. With masquerade the guest still sees 10.0.2.2, and Services find the new pod through labels, so clients never notice. If a migration hangs, `virtctl migrate-cancel lab-db-01 -n lab` stops it and the VM stays on the source node, and `oc describe vmim` plus the target virt-launcher logs usually explain why.

---

## 5. Eviction Strategy and Node Drains

You will rarely run `virtctl migrate` by hand. Most migrations happen because a node is drained, either by `oc adm drain` or by the Machine Config Operator during an OpenShift update. What happens to each VM then depends on its eviction strategy.

![Decision when a node drain starts, shown in black at the top. Next, in yellow, the eviction strategy on the VM or the cluster. If None, the VM is shut down and may restart elsewhere. If LiveMigrate, the next yellow box asks whether the VM is live migratable, using the LiveMigratable condition. If yes, it is live migrated with no restart for users, in black. If no, the drain is blocked until you act, in grey.](../images/openshift-live-migration/1796028614267-648408391.png)

*The eviction strategy decides whether a drain moves a VM or stops it.*

| evictionStrategy | On a drain | Use it for |
|---|---|---|
| LiveMigrate | Migrates the VM; a non migratable VM blocks the drain | Production VMs that must not restart |
| LiveMigrateIfPossible | Migrates if it can, otherwise shuts the VM down | VMs where a restart is acceptable |
| None | Shuts the VM down | Test VMs and VMs that cannot move |
| External | Blocks the drain and lets an external controller handle it | Special setups with their own tooling |

The cluster wide default lives in the HyperConverged resource, and on multi node clusters it is LiveMigrate. A value on the VM overrides it. Four of Charvi's VMs had been created long ago with `None` set explicitly. One patch per VM fixed that:

```bash
oc patch vm lab-reports-01 -n lab --type merge -p '{"spec":{"template":{"spec":{"evictionStrategy":"LiveMigrate"}}}}'
oc adm drain worker-3.ocp.hlth.local --ignore-daemonsets --delete-emptydir-data
```

*Depending on the release, the change applies live or after a restart; a `RestartRequired` condition on the VM tells you which. During the drain, KubeVirt protects each virt-launcher pod with a PodDisruptionBudget until its migration completes, so the eviction retries are expected.*

```plaintext
node/worker-3.ocp.hlth.local cordoned
evicting pod lab/virt-launcher-lab-db-01-kq7tn
error when evicting pods/"virt-launcher-lab-db-01-kq7tn" -n "lab" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
pod/virt-launcher-lab-db-01-kq7tn evicted
node/worker-3.ocp.hlth.local drained
```

---

## 6. Tuning Limits and a Dedicated Migration Network

By default, migration traffic shares the pod network with users. Copying 32 GiB of memory for six VMs at once can saturate a link and slow everything else. Charvi added a separate 25 GbE card, `ens5`, on each worker and created a NAD for it in the `openshift-cnv` namespace:

```yaml
apiVersion: k8s.cni.cncf.io/v1
kind: NetworkAttachmentDefinition
metadata:
  name: migration-net
  namespace: openshift-cnv
spec:
  config: |-
    {
      "cniVersion": "0.3.1",
      "name": "migration-net",
      "type": "macvlan",
      "master": "ens5",
      "mode": "bridge",
      "ipam": {
        "type": "whereabouts",
        "range": "10.200.5.0/24"
      }
    }
```

*Whereabouts hands each virt-handler a unique address in 10.200.5.0/24 on the migration card.*

Then the cluster settings, applied as a merge patch to the HyperConverged resource. These are the values Charvi chose; defaults differ between releases, so read yours first with `oc get hyperconverged kubevirt-hyperconverged -n openshift-cnv -o yaml`.

```yaml
spec:
  evictionStrategy: LiveMigrate
  liveMigrationConfig:
    network: migration-net
    parallelMigrationsPerCluster: 4
    parallelOutboundMigrationsPerNode: 2
    bandwidthPerMigration: 1Gi
    completionTimeoutPerGiB: 150
    progressTimeout: 150
    allowAutoConverge: false
    allowPostCopy: false
```

*Apply with `oc patch hyperconverged kubevirt-hyperconverged -n openshift-cnv --type merge --patch-file live-migration.yaml`. Always change these through HyperConverged, never by editing the KubeVirt resource directly.*

- **parallelMigrationsPerCluster and parallelOutboundMigrationsPerNode:** how many move at once in the cluster and out of one node.
- **bandwidthPerMigration:** bytes per second for each migration, so two migrations cannot eat the whole link.
- **completionTimeoutPerGiB and progressTimeout:** when to give up on a migration that is too slow or stuck, in seconds.
- **allowAutoConverge and allowPostCopy:** last resorts for busy VMs: throttle the guest CPU, or switch the VM to the target early and fetch remaining pages on demand.

One PostgreSQL VM wrote memory so fast that it timed out every time. Rather than loosen settings for all 64 VMs, Charvi used a cluster scoped `MigrationPolicy` that applies only to VMIs labelled as databases:

```yaml
apiVersion: migrations.kubevirt.io/v1alpha1
kind: MigrationPolicy
metadata:
  name: busy-database-vms
spec:
  selectors:
    virtualMachineInstanceSelector:
      workload-type: database
  allowAutoConverge: true
  allowPostCopy: false
  bandwidthPerMigration: 2Gi
  completionTimeoutPerGiB: 300
```

> **Note**
> 
> Post copy is fast to converge, but if the source or target node fails mid migration, the VM can be lost because its memory is split across two nodes. Most teams try auto converge first.

---

## 7. Charvi's Next Update Night

1. **Audit:** list every VMI whose LiveMigratable condition is False and note the reason.
2. **Fix storage:** move the seven RWO disks to the RWX ODF virtualization class during planned windows.
3. **Fix strategies:** patch the four VMs that had `None` and restart any that show `RestartRequired` in a quiet hour.
4. **Add the network and limits:** create `migration-net`, patch HyperConverged and add the database MigrationPolicy.
5. **Test:** drain one node on a weekday afternoon and watch `oc get vmim -A -w`.
6. **Update:** start the OpenShift update and let the Machine Config Operator drain node by node.

> 💡 **What changed**
> 
> The next update drained all six workers in about 80 minutes. All 64 VMs moved, none restarted, and the report portal stayed up the whole night. The VMs were the same. What changed was shared storage, the right eviction strategy and a network built for migration traffic.

---

## 8. Common Myths

**✅ Pros**

- Reality: disks stay on shared storage; only memory and device state move over the network.
- Reality: there is a very short pause at switch over, usually too short for users or TCP sessions to notice.
- Reality: a VM is migratable only when storage, NICs, devices and CPU model allow it.
- Reality: the pod IP changes, but the guest IP and Services keep working.

**❌ Cons**

- Myth: live migration copies the whole disk to the new node every time.
- Myth: live migration means zero pause of any kind.
- Myth: every VM in OpenShift can be live migrated.
- Myth: a changed pod IP after migration means clients will break.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using RWO StorageClasses for VM disks | Drains hang or VMs get shut down | Use RWX storage for every VM that must move |
| Checking migratability during the update | Surprises at 2 AM with nodes half drained | Audit LiveMigratable conditions a week before |
| Running migrations on the busy pod network | User traffic slows while memory is copied | Add a dedicated migration network |
| Turning on post copy for the whole cluster | A node failure mid migration can lose a VM | Use a MigrationPolicy for the few VMs that need it |
| Leaving no spare capacity | Target pods stay Pending and drains stall | Keep one node's worth of free CPU and memory |

---

## 10. Interview Questions on This Topic

Live migration questions test whether you have actually run day 2 operations on OpenShift Virtualization.

| Question | What a strong answer includes |
|---|---|
| How does live migration work? | Target virt-launcher, iterative pre-copy of memory, short pause, switch over |
| What stops a VM from migrating? | RWO disks, bridge on pod network, passthrough devices, CPU mismatch, capacity |
| What happens to VMs during an OpenShift update? | MCO drains nodes, eviction strategy LiveMigrate triggers VMIMs |
| A busy database never finishes migrating. Now what? | Dedicated network, bandwidth, MigrationPolicy with auto converge, post copy risks |
| Does the VM's IP change? | Pod IP changes, guest IP stays the same with masquerade, Services follow labels |

#### A weak answer and a strong one

> Live migration moves the VM to another node without downtime, like vMotion.

> KubeVirt starts a new virt-launcher pod on the target node, copies memory while the VM runs, resends dirty pages and pauses for a moment to move the last state. It needs RWX storage and masquerade on the pod network. During OpenShift updates the eviction strategy LiveMigrate turns each drain into migrations. I check the LiveMigratable condition before maintenance, run migrations on a dedicated network, and use a MigrationPolicy with auto converge for busy databases.

The strong answer explains the mechanism, the requirements and the operational habits. That is what separates someone who read about it from someone who has run it.

---

## 11. Try This Today

You can watch a real live migration for free on a laptop with upstream KubeVirt.

- **Two nodes:** start a two node cluster with `minikube start --nodes 2 --memory 6g` or a kind config with two workers.
- **Install KubeVirt:** follow the quickstart on kubevirt.io and turn on software emulation if nested virtualisation is not available.
- **Check first:** start the quickstart VM and read its `LiveMigratable` condition with the jsonpath command from section 3. If it says False, the reason is itself the lesson.
- **Migrate:** run `virtctl migrate`, watch `kubectl get vmim -w`, then compare the node name and pod IP before and after.

---

## 12. Key Takeaways

- Live migration moves a running VM between nodes by copying memory while it runs, then pausing briefly to switch over.
- It needs RWX storage, masquerade on the pod network, no passthrough devices and a CPU model the target supports.
- The LiveMigratable condition tells you in advance whether a VM can move.
- Eviction strategy LiveMigrate turns node drains and OpenShift updates into migrations instead of restarts.
- A dedicated migration network, sensible limits and MigrationPolicies keep busy VMs moving.
- Next up is **Virtual Machine Instances**, which looks closely at the running VMI object behind every VM and how it differs from the VirtualMachine definition.
