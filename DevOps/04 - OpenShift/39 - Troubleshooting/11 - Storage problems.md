# Storage problems

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-storage-problems

Aadhya is an SRE at a diagnostics lab chain in Chennai. Its report platform runs on an OpenShift 4.18 cluster on AWS in the Mumbai region, ap-south-1, with workers spread over three availability zones. Every evening about 1,800 patients get their blood test reports by SMS link, and those reports live in a PostgreSQL StatefulSet and a reports service that writes PDFs to a 20 GiB volume.

During a Saturday evening upgrade, one worker hung while draining and went *NotReady*. The PostgreSQL pod on it hung in *Terminating*. Aadhya force deleted it, a new pod came up on another node in the same zone, and it sat in *ContainerCreating*. Then the reports service started failing with *No space left on device*. Two more force deletes changed nothing, and Aadhya briefly considered deleting the PVC and restoring from backup. Reports went out 70 minutes late and the support line took 240 calls.

Both problems had a clear message waiting in the events. Storage failures look scary because data is involved, but they follow one lifecycle, and every stage leaves evidence. This lesson walks through that lifecycle and the exact checks for each stage.

![Map of this topic. A black header node reads Storage problems and points to six parts. The volume lifecycle, claim, provision, attach and mount. Attach and mount errors, Multi-Attach and zones. First checks, PVC, events and StorageClass. Full disks and permissions, expand and fsGroup. Pending claims, no class and no capacity. Interview questions, what they really ask.](../images/openshift-storage-problems/1796028929670-858542662.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Storage Problem Really Is

> 💡 **In one line**
> 
> A storage problem is a failure at one stage of a volume's journey, from a PersistentVolumeClaim being bound, to a disk being attached to the right node, to the kubelet mounting it, to the application being able to write to it.

Apps ask for storage with a **PersistentVolumeClaim** (PVC). A **StorageClass** tells OpenShift which **CSI driver** creates the real disk, such as `ebs.csi.aws.com` for Amazon EBS, `disk.csi.azure.com` for Azure Disk, or OpenShift Data Foundation for Ceph backed storage. The driver creates a **PersistentVolume** (PV), binds it to the claim, and then attaches and mounts it wherever the pod runs.

The symptom tells you the stage. A PVC stuck in *Pending* is a claim problem. A pod stuck in *Pending* or *ContainerCreating* with volume events is a node side problem. A pod that runs but logs *No space left on device* or *Permission denied* is a problem inside the volume.

---

## 2. The Volume Lifecycle, Stage by Stage

![Volume lifecycle in two rows. First row: PVC created with size, mode and class. Then pod scheduled, so the zone is now known. Then a yellow node, CSI provisions the disk and PV, then Bound. Second row: a yellow node, attached to the node through a VolumeAttachment. Then mounted by the kubelet with fsGroup. Then a black node, pod Running, the app writes.](../images/openshift-storage-problems/1796028931964-446672452.png)

*Six stages. Each one has its own status field or event to check.*

- **Claim:** the PVC asks for a size, an access mode such as `ReadWriteOnce` and a class.
- **Binding:** with `WaitForFirstConsumer`, the default for cloud block storage on OpenShift, nothing is created until a pod using the claim is scheduled. That way the disk lands in the pod's zone.
- **Provisioning:** the CSI controller creates the disk and a PV, and the PVC becomes *Bound*.
- **Attach:** the disk is attached to the node. You can see this as a `VolumeAttachment` object.
- **Mount:** the kubelet formats the disk if it is new, mounts it, and applies the pod's fsGroup.
- **Use:** the app writes. Space and permissions now matter.

---

## 3. First Checks: Claim, Events and StorageClass

![Triage decision. A black node, storage issue reported, find the stuck stage first, leads to a yellow node: where is it stuck, using oc get pvc and pod. If the PVC is Pending, check the claim side: class, provisioner and quota. If the pod is not starting, check the node side: zone, attach and mount. If writes fail, check inside the pod: full disk and permissions.](../images/openshift-storage-problems/1796028933380-8770307.png)

*Three places a storage issue can live. Find the stage before changing anything.*

```bash
oc get pvc -n lab
oc get storageclass
```

*Status of every claim in the namespace, then the classes the cluster offers.*

On Aadhya's cluster the output looked like this; names, sizes and ages will differ on yours.

```plaintext
NAME                       STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-lab-results-db-0      Bound    pvc-5c1e9a42-7d1b-4f0e-9a51-2b8f6c3d9e10   100Gi      RWO            gp3-csi        <unset>                 214d
reports-data               Bound    pvc-a83f2c11-0b6e-4d27-8e3a-91c4d7f2b6a5   20Gi       RWO            gp3-csi        <unset>                 214d
scratch-cache              Pending                                                                        fast-ssd       <unset>                 3h

NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   402d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   402d
```

Already one bug is visible: `scratch-cache` asks for a class called `fast-ssd` that does not exist, so it will stay Pending forever. The events always say why.

```bash
oc describe pvc scratch-cache -n lab | tail -n 4
```

```plaintext
Events:
  Type     Reason              Age                  From                         Message
  ----     ------              ----                 ----                         -------
  Warning  ProvisioningFailed  2m (x42 over 3h)     persistentvolume-controller  storageclass.storage.k8s.io "fast-ssd" not found
```

| Event or status | Stage | Usual cause |
|---|---|---|
| WaitForFirstConsumer on a Pending PVC | Binding | Normal; no pod uses the claim yet |
| ProvisioningFailed | Provisioning | Wrong class, cloud quota, driver or credential issue |
| volume node affinity conflict | Scheduling | Disk lives in a zone with no schedulable node |
| Multi-Attach error | Attach | RWO disk still attached to another node |
| FailedMount, timed out waiting | Mount | Attach never finished or the node driver is unhealthy |
| No space left on device | Use | Volume is full |

---

## 4. Pending Claims

A Pending PVC is either waiting on purpose or failing. With `WaitForFirstConsumer` the event says *waiting for first consumer to be created before binding*; create the pod and it binds. Anything else needs a fix.

- **No class at all:** *no persistent volumes available for this claim and no storage class is set* means there is no default class. Set `storageClassName` or mark a default.
- **Class does not exist:** a typo or a class from another cluster, like `fast-ssd` above.
- **Access mode not supported:** EBS and Azure Disk volumes are `ReadWriteOnce`. A `ReadWriteMany` claim needs a file class such as EFS, Azure Files or CephFS from OpenShift Data Foundation.
- **Quota:** a ResourceQuota on `requests.storage` or the number of PVCs rejects the claim at creation time with a clear *exceeded quota* message.

When the class looks right but provisioning still fails, check the driver itself: `oc get clusteroperator storage` and `oc get pods -n openshift-cluster-csi-drivers`, then the controller logs.

---

## 5. Attach and Mount Errors

This is where Aadhya's database was stuck. The pod events said exactly what was wrong.

```bash
oc describe pod lab-results-db-0 -n lab | tail -n 3
oc get volumeattachment | grep pvc-5c1e9a42
```

*Pod events first, then which node currently holds the disk.*

```plaintext
  Warning  FailedAttachVolume  7m   attachdetach-controller  Multi-Attach error for volume "pvc-5c1e9a42-7d1b-4f0e-9a51-2b8f6c3d9e10" Volume is already exclusively attached to one node and can't be attached to another
  Warning  FailedMount         48s  kubelet                  Unable to attach or mount volumes: unmounted volumes=[data], unattached volumes=[], failed to process volumes=[]: timed out waiting for the condition
csi-1b7d4e0f9a2c58e3d6b4a7f01c9e2d5b8a3f6c0e4d7b1a9f2c5e8d3b6a0f4c7e   ebs.csi.aws.com   pvc-5c1e9a42-7d1b-4f0e-9a51-2b8f6c3d9e10   ip-10-0-48-213.ap-south-1.compute.internal   true       214d
```

An EBS volume can attach to one node at a time. The hung node still held it, and because the node was not responding, Kubernetes could not confirm the disk was unmounted. Force deleting the pod does not help; it only removes the pod object. The safe fix is to make sure the old node is really off, then tell Kubernetes so.

```bash
oc get node ip-10-0-48-213.ap-south-1.compute.internal
oc adm taint node ip-10-0-48-213.ap-south-1.compute.internal node.kubernetes.io/out-of-service=nodeshutdown:NoExecute
```

*Only after confirming the instance is stopped. The out-of-service taint lets the cluster detach volumes from a node that is truly down.*

The other common node side failure is a zone mismatch. A pod stays Pending with *3 node(s) had volume node affinity conflict* because the disk lives in `ap-south-1a` and no schedulable worker is left in that zone. Block disks never move between zones on their own, so the fix is capacity in that zone, for example by scaling the MachineSet for `ap-south-1a`, not deleting the claim.

---

## 6. Full Volumes and Permission Errors

The reports service had a simpler problem. The volume was full.

```bash
oc exec -n lab deploy/reports -- df -h /var/reports
oc patch pvc reports-data -n lab --type merge -p '{"spec":{"resources":{"requests":{"storage":"50Gi"}}}}'
oc get pvc reports-data -n lab
```

*Confirm it is full, then expand the claim. This works only when the class has `allowVolumeExpansion: true`.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme2n1     20G   20G     0 100% /var/reports
persistentvolumeclaim/reports-data patched
NAME           STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
reports-data   Bound    pvc-a83f2c11-0b6e-4d27-8e3a-91c4d7f2b6a5   50Gi       RWO            gp3-csi        <unset>                 214d
```

EBS CSI expands the disk and the file system online, so the pod keeps running. Claims can only grow, never shrink. OpenShift monitoring already ships the `KubePersistentVolumeFillingUp` alert based on kubelet volume stats, so a full volume should never be a surprise.

Permission errors are the other inside the pod problem. OpenShift's `restricted-v2` SCC runs pods with a random UID and sets an **fsGroup** from the namespace range. Block volumes get their group ownership changed on mount, so writes work. Some NFS exports ignore that ownership change, so a random UID gets *Permission denied*. Fix the export permissions or use a supported file class rather than running the pod as root. On very large volumes, recursive ownership changes slow pod start; `fsGroupChangePolicy: OnRootMismatch` in the pod security context avoids redoing them.

---

## 7. Aadhya's Saturday, Replayed Properly

Here is the same evening done calmly, with a StorageClass built for databases and a small check script.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-db
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: reports-data
  namespace: lab
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-db
  resources:
    requests:
      storage: 50Gi

```

*A database class that keeps disks on delete (Retain), binds in the pod's zone and can grow, plus a larger claim for reports.*

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: pvc-check.sh <namespace> <pvc>}"
pvc="${2:?usage: pvc-check.sh <namespace> <pvc>}"

echo "== Claim =="
oc get pvc "$pvc" -n "$ns" -o wide

pv=$(oc get pvc "$pvc" -n "$ns" -o jsonpath='{.spec.volumeName}')
sc=$(oc get pvc "$pvc" -n "$ns" -o jsonpath='{.spec.storageClassName}')

echo "== StorageClass $sc =="
oc get storageclass "$sc"

echo "== Claim events =="
oc get events -n "$ns" --field-selector "involvedObject.name=$pvc" --sort-by=.lastTimestamp | tail -n 5

if [ -n "$pv" ]; then
  echo "== Volume $pv =="
  oc get pv "$pv"
  echo "== Attachments =="
  oc get volumeattachment | grep -E "NAME|$pv" || echo "not attached anywhere"
fi

echo "== Pods using the claim =="
oc describe pvc "$pvc" -n "$ns" | grep -A3 "Used By"

echo "== Storage operator =="
oc get clusteroperator storage

```

*pvc-check.sh: claim, class, events, volume, attachments, users and the storage operator in one run.*

1. **Run** `./pvc-check.sh lab data-lab-results-db-0` and see the volume attached to the NotReady node.
2. **Confirm the node is down** in the AWS console and stop the instance if it is half alive.
3. **Apply the out-of-service taint** so the disk detaches; the database pod starts within two minutes.
4. **Expand** `reports-data` to 50 GiB online; the PDF jobs resume without a restart.
5. **Keep one spare worker per zone** by setting each zone's MachineSet to at least two replicas.
6. **Route** `KubePersistentVolumeFillingUp` to the on call channel so the next full disk is a ticket, not an outage.

> 💡 **What changed**
> 
> Aadhya never touched the data. Every fix worked on the layer that was actually stuck: the attachment, the claim size, the zone capacity. The next upgrade finished with all 1,800 reports sent on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Pending PVC with WaitForFirstConsumer is normal until a pod uses it.
- Reality: force deleting a pod does not detach its disk from a dead node.
- Reality: PVCs can be expanded online when the class allows it.
- Reality: block disks are tied to one zone, so pods must run in that zone.

**❌ Cons**

- Myth: every Pending PVC is broken and needs to be recreated.
- Myth: oc delete pod --force fixes any Multi-Attach error.
- Myth: a full volume means migrating data to a new, bigger PVC.
- Myth: OpenShift will move a disk to whatever zone the pod lands in.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting the PVC to fix a stuck pod | With Delete reclaim policy the data is gone | Fix the stuck stage; use Retain for databases |
| Force deleting pods for Multi-Attach | Nothing changes; the disk is still attached | Confirm the node is down and use the out-of-service taint |
| Asking for ReadWriteMany on EBS | The claim never binds | Use a file class such as EFS or CephFS |
| Running containers as root for NFS writes | Breaks the SCC model and security reviews | Fix export permissions or the storage class |
| No alert on volume usage | First warning is an app crash | Route KubePersistentVolumeFillingUp to on call |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A PVC is Pending. What do you check? | Binding mode, class name, access mode, quota, then provisioner events |
| What causes a Multi-Attach error? | RWO disk still attached to another node, often a dead or hung node |
| Why use WaitForFirstConsumer? | The disk is created in the zone where the pod is scheduled |
| How do you grow a full volume? | allowVolumeExpansion on the class, patch the PVC request, online resize |
| What is the risk of the Delete reclaim policy? | Deleting the PVC deletes the cloud disk and its data |

#### A weak answer and a strong one

> I would delete the pod and the PVC and recreate them, and if that does not work, restore from backup.

> First I find the stuck stage with oc get pvc and the pod events. A Multi-Attach error means an RWO disk is still attached elsewhere, so I check oc get volumeattachment, confirm the old node is really down, and use the out-of-service taint. I never delete a claim with a Delete reclaim policy during an incident, because that deletes the data. Last quarter that approach brought our PostgreSQL pod back in two minutes.

---

## 11. Try This Today

Use OpenShift Local on a laptop or the free Developer Sandbox if it is available to you. Both give you a default StorageClass to play with.

- **Create a claim:** with a class name that does not exist and read the `ProvisioningFailed` event.
- **Fix it:** by removing `storageClassName` so the default class is used, then start a pod that mounts it.
- **Fill it:** with `dd if=/dev/zero of=/data/big bs=1M count=900` on a 1 GiB claim and watch `df -h`.
- **Grow it:** by patching the request, if your class allows expansion, and check the new size inside the pod.

---

## 12. Key Takeaways

- Every storage issue sits at one stage: claim, provision, attach, mount or use.
- Events on the PVC and the pod name the stage and usually the cause.
- Multi-Attach errors need the old node confirmed down, not repeated force deletes.
- Block disks live in one zone; keep schedulable capacity in every zone you use.
- Expand claims online and alert on usage long before they fill.
- Next up is **Deployment failures**, which covers rollouts that stall, exceed their progress deadline or need a safe rollback.
