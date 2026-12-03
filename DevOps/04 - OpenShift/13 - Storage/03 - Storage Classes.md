# Storage Classes

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-storage-classes

Shaurya ran the OpenShift platform for a payments company in Pune. Every month on the 1st, the ledger team ran a reconciliation job against a 500 GiB PostgreSQL database that held about 90 million transactions. On the old VMs the job finished in 45 minutes. After the move to OpenShift on AWS, the first month end run took six hours, and the finance team sent a settlement file to the partner bank half a day late.

Nothing was wrong with PostgreSQL or the node. The claim had simply used the default class, so the data sat on a gp3 disk with the baseline 3,000 IOPS and 125 MiB/s. CloudWatch showed the volume pinned at exactly 3,000 IOPS for the whole night. A second shock followed in the post mortem: that class had reclaim policy `Delete`, so one wrong `oc delete pvc` would have wiped the ledger. Both problems lived in one small object Shaurya had never looked at: the StorageClass.

![Map of this topic. A black header node says Storage Classes and points to a dashed box of six parts. A menu of storage, one class per kind of disk, in yellow. Writing your own, gp3 with more IOPS, in yellow. Key fields, the driver, reclaim policy and binding mode. The default class, one and only one. Classes on OpenShift, AWS, Azure and ODF. And Shaurya's month end, from 45 minutes to 6 hours, in grey.](../images/openshift-storage-classes/1796025027926-857339334.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Storage Class Is

> 💡 **In one line**
> 
> A StorageClass is a cluster wide template that tells OpenShift which provisioner creates volumes, with which parameters, reclaim policy, binding mode and expansion rule, so that a claim only has to name the class to get the right kind of storage.

In the last topic, a PersistentVolumeClaim asked for a size, an access mode and a class. The class is where the real decisions live. Think of it as a menu card in a restaurant kitchen. The developer orders "gp3-db, 500 GiB". The kitchen, which is the CSI driver, already knows what that dish means: disk type, speed, encryption key, file system and what happens to the disk when the order is cancelled.

StorageClasses are cluster scoped and usually created by cluster admins. Developers can list them but normally cannot create them, which keeps cost and data safety in the platform team's hands.

---

## 2. Looking at the Classes You Already Have

```bash
oc get storageclass
oc get storageclass gp3-csi -o yaml
```

On an OpenShift 4.18 cluster installed on AWS the list looks like this; ages and extra classes will differ.

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
```

The important part of the YAML for `gp3-csi`, trimmed of managed fields, is below.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-csi
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*The class OpenShift creates for the AWS EBS CSI driver. The annotation makes it the default.*

Other platforms ship their own classes. You will meet these names in real clusters:

| Platform | Typical class | Provisioner | Good for |
|---|---|---|---|
| AWS | gp3-csi | ebs.csi.aws.com | General RWO block storage |
| Azure | managed-csi | disk.csi.azure.com | RWO Azure managed disks |
| Google Cloud | standard-csi | pd.csi.storage.gke.io | RWO persistent disks |
| VMware vSphere | thin-csi | csi.vsphere.vmware.com | RWO virtual disks on datastores |
| OpenShift Data Foundation | ocs-storagecluster-ceph-rbd | openshift-storage.rbd.csi.ceph.com | Fast RWO block, snapshots |
| OpenShift Data Foundation | ocs-storagecluster-cephfs | openshift-storage.cephfs.csi.ceph.com | Shared RWX file storage |

---

## 3. The Fields That Matter

- **provisioner:** the CSI driver that creates volumes, such as `ebs.csi.aws.com`. A claim can only get what this driver can build.
- **parameters:** driver specific settings passed straight to the driver. For EBS that means `type`, `iops`, `throughput`, `encrypted`, `kmsKeyId` and the file system type. Values are always strings, so numbers go in quotes.
- **reclaimPolicy:** `Delete` (the default) removes the cloud disk when the claim is deleted. `Retain` keeps the PV and the disk so an admin can recover the data.
- **volumeBindingMode:** `Immediate` creates the volume as soon as the claim exists. `WaitForFirstConsumer` waits until a pod is scheduled, so a zonal disk is created in the pod's zone.
- **allowVolumeExpansion:** when `true`, claims of this class can be grown by raising their request.
- **mountOptions and allowedTopologies:** optional extras: mount flags for file systems like NFS, and a list of zones where volumes may be created.

> **Note**
> 
> Once a StorageClass is created, its provisioner, parameters and reclaim policy cannot be edited. To change them you create a new class, or delete and recreate the old one. Existing PVs keep the settings they were born with either way.

---

## 4. How a Class Turns a Claim Into a Disk

![Flow in two rows, read left to right. Top row: a PVC names gp3-db. The class gp3-db holds the driver and parameters, in yellow. The EBS CSI driver reads them. Bottom row: AWS CreateVolume runs with gp3 and 6000 IOPS. A PV is created and keeps the Retain policy from the class. The result, in black, is a fast, safe disk for the database.](../images/openshift-storage-classes/1796025028936-293061071.png)

*The claim only names the class. Everything about the disk comes from the class.*

The CSI external provisioner sees a claim that points to its driver, calls the driver's CreateVolume with the class parameters, and creates a PV that records the volume handle and the reclaim policy. From then on the PV is independent of the class. Changing or deleting the class later does not touch it.

---

## 5. Writing a Class for the Database

Shaurya wrote a dedicated class for databases. gp3 lets you buy IOPS and throughput separately from size, so a 500 GiB disk can have 6,000 IOPS without paying for io2.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-db
  labels:
    team: platform
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  iops: "6000"
  throughput: "250"
  encrypted: "true"
  kmsKeyId: arn:aws:kms:ap-south-1:111122223333:key/0b6c3e2a-7d41-4c8e-9f15-2a9d8e3b4c71
  csi.storage.k8s.io/fstype: xfs
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*A database class: double the baseline IOPS and throughput, a customer managed KMS key, XFS, and Retain so the disk survives a deleted claim.*

```bash
oc apply -f gp3-db.yaml
oc get storageclass gp3-db
```

```plaintext
storageclass.storage.k8s.io/gp3-db created
NAME     PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp3-db   ebs.csi.aws.com   Retain          WaitForFirstConsumer   true                   4s
```

The claim for the ledger database now names the class explicitly:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ledger-pg-data
  namespace: ledger-prod
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 500Gi
  storageClassName: gp3-db
```

A short note on the KMS key: the EBS CSI driver's IAM role must be allowed to use it, otherwise provisioning fails with an access denied error in the claim's events. Check that with your cloud team before the class goes live.

---

## 6. The Default Class

A claim with no `storageClassName` gets the class annotated `storageclass.kubernetes.io/is-default-class: "true"`. There should be exactly one. If two classes carry the annotation, current Kubernetes picks the most recently created one, and OpenShift raises a `MultipleDefaultStorageClasses` alert. Either way it is confusing, so fix it.

```bash
oc patch storageclass gp2-csi --type=merge \
  -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
```

On OpenShift, the CSI driver operator owns its default class. If your edits to `gp3-csi` keep coming back, the `ClusterCSIDriver` object for that driver has a `storageClassState` field: `Managed`, `Unmanaged` or `Removed`. Set it to Unmanaged only when the platform team really wants to own that class.

This small read only script shows the default class and how many claims use each class across the cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Default classes:"
oc get storageclass -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{"\n"}{end}'

echo "Claims per class:"
oc get pvc -A -o jsonpath='{range .items[*]}{.spec.storageClassName}{"\n"}{end}' \
  | sort | uniq -c | sort -rn
```

*Run with cluster reader access. Claims that print an empty class name were bound statically.*

```plaintext
Default classes:
gp3-csi
Claims per class:
    148 gp3-csi
     12 ocs-storagecluster-cephfs
      3 gp3-db
```

---

## 7. Shaurya's Month End, Fixed

![Decision flow for choosing a class. A black node asks which class for this app. Next, a question: do many pods on many nodes write the same files? If yes, use a shared file class, CephFS or EFS with RWX, in yellow. If no, the next question: is it a database or heavy I/O needing steady IOPS? If yes, use a tuned block class, gp3-db with Retain, in yellow. If no, the default class gp3-csi is fine.](../images/openshift-storage-classes/1796025033774-586488488.png)

*Most apps need the default. Databases and shared files need a deliberate choice.*

1. **Measure:** CloudWatch showed the volume flat at 3,000 IOPS, the gp3 baseline, during the whole job.
2. **Create the class:** apply `gp3-db` with 6,000 IOPS, 250 MiB/s, KMS encryption and Retain.
3. **Move the data:** create a new 500 GiB claim on gp3-db, restore a fresh `pg_dump` into it in a quiet window, and switch the StatefulSet to the new claim.
4. **Protect the old disk:** patch the old PV to `persistentVolumeReclaimPolicy: Retain` before deleting its claim, keep it for a week, then remove it.
5. **Write the rule down:** databases use gp3-db, shared files use CephFS, everything else uses the default.

> 💡 **What changed**
> 
> The next month end run finished in 41 minutes, and the ledger disk now survives a deleted claim. Shaurya did not touch PostgreSQL, the node size or the application. The fix was a ten line StorageClass that described the disk the workload actually needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: the class decides disk type, speed, encryption and what happens on delete.
- Reality: class settings are fixed at creation; you make a new class to change them.
- Reality: existing PVs keep their own reclaim policy even if the class changes.
- Reality: one default class is right; two defaults cause surprises and an alert.

**❌ Cons**

- Myth: the class is just a label and every disk is the same underneath.
- Myth: you can edit the iops parameter on a live class and all disks speed up.
- Myth: deleting a StorageClass deletes all the volumes made from it.
- Myth: marking several classes as default gives developers more choice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting databases on the default class | Baseline IOPS throttles heavy jobs | Create a tuned class and name it in the claim |
| Using Delete for critical data | A deleted claim also deletes the disk | Use Retain for databases, plus snapshots |
| Writing iops: 6000 without quotes | Apply fails, parameters must be strings | Quote every parameter value |
| Immediate binding with zonal disks | Disk lands in a zone the pod cannot reach | Use WaitForFirstConsumer |
| Two default classes | Claims land on the wrong storage | Keep exactly one default annotation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a StorageClass? | Cluster wide template: provisioner, parameters, reclaim policy, binding mode, expansion |
| Immediate vs WaitForFirstConsumer? | When the volume is created, and why zonal disks need to wait for scheduling |
| How do you make a class the default? | The is-default-class annotation, only one default, operator managed classes on OpenShift |
| Can you change a class's parameters? | No, they are immutable; create a new class and migrate |
| How would you speed up a slow database volume? | Measure IOPS, a class with higher gp3 IOPS or a faster backend, migrate data |

#### A weak answer and a strong one

> A StorageClass is used to create storage automatically in Kubernetes.

> A StorageClass is a cluster scoped template. It names a CSI provisioner and passes it parameters, and it sets the reclaim policy, binding mode and whether claims can grow. On AWS we kept gp3-csi as the default and added a gp3-db class with 6,000 IOPS, KMS encryption and Retain, because our month end job was capped at the 3,000 IOPS baseline. Since class parameters are immutable, we migrated the database to a new claim instead of editing the class.

The strong answer names the fields, shows when to deviate from the default and proves it with numbers from real work.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 15 minutes:

- **List:** run `oc get storageclass` and find the default class, its provisioner and its binding mode.
- **Inspect:** run `oc get storageclass <name> -o yaml` and write down every parameter and what it does.
- **Compare:** create two 1Gi claims, one with no class and one naming a different class if your cluster has one, then compare the PVs with `oc get pv`.
- **Practise offline:** write the gp3-db class from this lesson in a file and check it with `oc apply --dry-run=client -f gp3-db.yaml`.

---

## 12. Key Takeaways

- A StorageClass is a cluster wide template; a claim only names it.
- The provisioner and parameters decide the disk type, speed and encryption; values must be strings.
- reclaimPolicy decides whether deleting a claim deletes the disk; use Retain for critical data.
- WaitForFirstConsumer keeps zonal disks in the same zone as the pod.
- Keep exactly one default class, and remember class settings are immutable once created.
- Next up is **Dynamic provisioning**, which follows a claim step by step as the CSI driver builds a brand new volume on demand.
