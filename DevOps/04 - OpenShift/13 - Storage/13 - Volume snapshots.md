# Volume snapshots

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-volume-snapshots

Ishaan looked after the OpenShift platform at a health insurance company in Pune. The claims database, a PostgreSQL instance with a 200 GB volume on OpenShift Data Foundation, processed about 40,000 claims a day. One Saturday at 11 PM the application team ran a schema migration. A script that was supposed to rename a column dropped it instead, along with three years of approval notes.

The only copy was the nightly `pg_dump` in an S3 compatible bucket. Downloading it, restoring it and rebuilding indexes took 3 hours and 20 minutes. Hospitals waiting for cashless approvals called the helpline all night, and the changes made between the 2 AM dump and the broken migration were gone for good. On Monday the CTO asked Ishaan one question: why did a ten minute migration need a three hour safety net? The answer turned out to be two small YAML files that the cluster already supported.

![Map of this topic. A black header node says Volume snapshots and points to a dashed box of six parts. Point in time copy, taken by the CSI driver, in yellow. Restore to a new PVC, where dataSource does the work, in yellow. Three API objects, class, snapshot and content. Consistent snapshots, quiesce before you click. Taking one, with YAML, oc and readyToUse. And Ishaan's migration, from 3 hours down to minutes, in grey.](../images/openshift-volume-snapshots/1796024529425-610354059.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Volume Snapshot Is

> 💡 **In one line**
> 
> A volume snapshot is a point in time copy of a persistent volume, created by the storage system through its CSI driver and requested with a VolumeSnapshot object, which you can later restore into a brand new PersistentVolumeClaim.

Snapshots in OpenShift are not done by OpenShift itself. The cluster only records your request. The real work happens inside the storage backend: Ceph in OpenShift Data Foundation, Amazon EBS on AWS, Azure Disk on Azure, Persistent Disk on Google Cloud, or a storage array from vendors like NetApp and Dell. Most of these use copy on write, so a snapshot of a 200 GB volume is created in seconds and only grows as the original data changes.

OpenShift ships the CSI Snapshot Controller Operator by default, which installs the snapshot APIs and the common snapshot controller. What you still need is a CSI driver that supports snapshots and at least one `VolumeSnapshotClass` for it. Older in tree volume plugins and plain `hostPath` storage cannot be snapshotted this way.

> A snapshot lives where your data lives. That is what makes it fast, and also what stops it from being a full backup.

---

## 2. The Three Snapshot Objects

Snapshots follow the same pattern as storage classes, PVCs and PVs. One object describes how, one is your request, and one is the real thing on the storage.

![How snapshot objects connect, top to bottom. A VolumeSnapshotClass with driver and deletionPolicy, and a source PVC named claims-db-data of 200Gi, both feed into a VolumeSnapshot, your request in a namespace, shown in yellow. The VolumeSnapshot goes to the snapshot controller and CSI sidecar, which creates a VolumeSnapshotContent, cluster scoped with the real handle, in yellow. That points to the snapshot on storage, Ceph RBD or EBS, in black.](../images/openshift-volume-snapshots/1796024530221-217078229.png)

*You create the VolumeSnapshot. The controller and the driver create everything below it.*

| Object | Scope | Who creates it | Think of it as |
|---|---|---|---|
| VolumeSnapshotClass | Cluster | Admin or the storage operator | The StorageClass of snapshots |
| VolumeSnapshot | Namespace | Developer or a pipeline | The PVC of snapshots, your request |
| VolumeSnapshotContent | Cluster | The snapshot controller, usually | The PV of snapshots, the real handle |

The `deletionPolicy` on the class decides what happens on the storage when someone deletes the VolumeSnapshot. With `Delete` the real snapshot is removed too. With `Retain` the VolumeSnapshotContent and the storage snapshot stay behind, which is useful for snapshots you must keep for audits.

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshotClass
metadata:
  name: rbd-retain
  annotations:
    snapshot.storage.kubernetes.io/is-default-class: "false"
driver: openshift-storage.rbd.csi.ceph.com
deletionPolicy: Retain
parameters:
  clusterID: openshift-storage
  csi.storage.k8s.io/snapshotter-secret-name: rook-csi-rbd-provisioner
  csi.storage.k8s.io/snapshotter-secret-namespace: openshift-storage
```

*A second snapshot class for ODF block volumes that keeps the storage snapshot even if the VolumeSnapshot is deleted. The secret names match what ODF creates by default.*

---

## 3. Taking a Snapshot

First check which snapshot classes exist. On an OpenShift 4.17 cluster with ODF the output looks like this; on OpenShift on AWS you would see `csi-aws-vsc` with the `ebs.csi.aws.com` driver instead.

```bash
oc get volumesnapshotclass
```

```plaintext
NAME                                        DRIVER                                  DELETIONPOLICY   AGE
ocs-storagecluster-cephfsplugin-snapclass   openshift-storage.cephfs.csi.ceph.com   Delete           211d
ocs-storagecluster-rbdplugin-snapclass      openshift-storage.rbd.csi.ceph.com      Delete           211d
```

The class driver must match the provisioner of the PVC's storage class. A PVC on `ocs-storagecluster-ceph-rbd` needs the RBD snapshot class; a CephFS PVC needs the CephFS one. Now the snapshot itself:

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: claims-db-pre-mig-0412
  namespace: claims-prod
  labels:
    app: claims-db
    reason: pre-migration
spec:
  volumeSnapshotClassName: ocs-storagecluster-rbdplugin-snapclass
  source:
    persistentVolumeClaimName: claims-db-data
```

*Snapshot request for the claims database volume. If you leave out volumeSnapshotClassName, the class marked as default for that driver is used.*

```bash
oc apply -f claims-db-snapshot.yaml
oc -n claims-prod get volumesnapshot claims-db-pre-mig-0412
```

```plaintext
volumesnapshot.snapshot.storage.k8s.io/claims-db-pre-mig-0412 created
NAME                     READYTOUSE   SOURCEPVC        SOURCESNAPSHOTCONTENT   RESTORESIZE   SNAPSHOTCLASS                            SNAPSHOTCONTENT                                    CREATIONTIME   AGE
claims-db-pre-mig-0412   true         claims-db-data                           200Gi         ocs-storagecluster-rbdplugin-snapclass   snapcontent-5f0c2a8e-8d41-4c7a-b1e2-9a3f6d27c410   12s            14s
```

- **READYTOUSE:** true means the storage finished the snapshot and you can restore from it. Never start a risky change while it is false.
- **RESTORESIZE:** the minimum size of any PVC restored from this snapshot.
- **SNAPSHOTCONTENT:** the cluster scoped object that holds the real snapshot handle from Ceph.

The same is available in the web console under **Storage** and **VolumeSnapshots**, or from the action menu of a PVC with **Create snapshot**. If something goes wrong, `oc describe volumesnapshot` shows events such as a missing class or a driver error.

---

## 4. Restoring From a Snapshot

You never restore over an existing PVC. Kubernetes creates a new PVC whose `dataSource` points to the snapshot, and the CSI driver builds a fresh volume from it. Then you point the application at the new claim.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: claims-db-data-restored
  namespace: claims-prod
spec:
  storageClassName: ocs-storagecluster-ceph-rbd
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 200Gi
  dataSource:
    apiGroup: snapshot.storage.k8s.io
    kind: VolumeSnapshot
    name: claims-db-pre-mig-0412
```

*The restored PVC must be in the same namespace as the snapshot and at least as large as RESTORESIZE.*

![Restore flow in two rows. First row: the snapshot with readyToUse true, in yellow, leads to a new PVC whose dataSource is the snapshot, which leads to the CSI driver building a new volume. Second row: the PVC is Bound with data as at snapshot time, then the app mounts it and the service is back online, in black.](../images/openshift-volume-snapshots/1796024530891-441907627.png)

*Restore always means a new volume. The original PVC is left untouched until you decide to delete it.*

```bash
oc apply -f claims-db-restore.yaml
oc -n claims-prod get pvc claims-db-data-restored
```

```plaintext
persistentvolumeclaim/claims-db-data-restored created
NAME                      STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS                  VOLUMEATTRIBUTESCLASS   AGE
claims-db-data-restored   Bound    pvc-0b7d91e3-62aa-4c1f-9e58-37c1d4a8f2b6   200Gi      RWO            ocs-storagecluster-ceph-rbd   <unset>                 9s
```

For a Deployment you change the `claimName` in the volume. For a StatefulSet the PVC names come from `volumeClaimTemplates`, so teams usually scale it to zero, delete the broken PVC, and create the restored PVC with the exact original name, such as `data-claims-db-0`, before scaling back up. If the storage class uses `WaitForFirstConsumer`, the PVC stays Pending until a pod uses it, which is normal.

---

## 5. Crash Consistent Versus Application Consistent

A CSI snapshot captures the blocks on disk at one instant. That is **crash consistent**: the same state you would get if someone pulled the power cable. Data still sitting in the application's memory is not in it.

PostgreSQL and MySQL are built to recover from a crash using their write ahead logs, so a crash consistent snapshot usually starts fine, as long as the data and the logs are on the same volume. For a clean, guaranteed point before a risky change, stop writes first. The simplest way is a short planned pause:

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="claims-prod"
sts="claims-db"
pvc="claims-db-data"
snap="${sts}-pre-mig-$(date +%m%d%H%M)"

oc -n "$ns" scale statefulset "$sts" --replicas=0
oc -n "$ns" wait --for=delete pod -l app="$sts" --timeout=180s

oc apply -f - <<EOF
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: ${snap}
  namespace: ${ns}
spec:
  volumeSnapshotClassName: ocs-storagecluster-rbdplugin-snapclass
  source:
    persistentVolumeClaimName: ${pvc}
EOF

oc -n "$ns" wait --for=jsonpath='{.status.readyToUse}'=true \
  "volumesnapshot/${snap}" --timeout=600s

oc -n "$ns" scale statefulset "$sts" --replicas=1
echo "snapshot ${snap} is ready"
```

*Pre migration snapshot script. It stops the database, takes the snapshot, waits until the storage confirms it, and starts the database again.*

On the ODF cluster this whole pause took Ishaan about 70 seconds. When downtime is not allowed at all, the usual options are a database level command such as PostgreSQL's `CHECKPOINT` just before the snapshot, or a backup tool like OADP with pre and post hooks that run commands inside the pod.

> **Note**
> 
> If a database spreads data and logs across two PVCs, two separate snapshots are not taken at the same instant. Stop writes first, or keep everything one database needs on one volume.

---

## 6. Snapshot, Backup or Clone?

Snapshots are often confused with backups and with clones, which you will meet next. The difference matters when something really breaks.

|  | Volume snapshot | Volume clone | Backup with OADP |
|---|---|---|---|
| What it creates | A point in time copy on the same storage | A new PVC copied from a live PVC | Copy of resources and data in object storage |
| Speed | Seconds, copy on write | Seconds to minutes | Minutes to hours, depends on size |
| Survives loss of the storage cluster | No | No | Yes, if the bucket is elsewhere |
| Typical use | Before upgrades and migrations | Test copies of real data | Disaster recovery and long retention |
| Kubernetes object | VolumeSnapshot | PVC with dataSource kind PersistentVolumeClaim | Backup and Restore custom resources |

OADP, the OpenShift API for Data Protection, can use CSI snapshots internally and then move the data to object storage with its data mover. That combination gives you fast snapshots and a real off cluster copy.

---

## 7. Ishaan's Migration, Replayed Properly

Two weeks later the same team had another migration. This time Ishaan had added one step to the change checklist.

1. **Check the class:** `oc get volumesnapshotclass` confirms the RBD class matches the claims database storage class.
2. **Pause and snapshot:** the script above scales the database to zero, snapshots the 200 GB volume and waits for `readyToUse`.
3. **Migrate:** the team runs the migration at 11 PM as planned.
4. **Something breaks again:** a backfill job overwrites a status column for 6,000 rows.
5. **Restore:** scale the StatefulSet to zero, delete `data-claims-db-0`, create it again from the snapshot with the same name.
6. **Verify and clean up:** scale up, run the row count checks, then delete the snapshot after 7 days.

The restore took 6 minutes in total, most of it PostgreSQL starting up. Nothing written before the pause was lost, and no one had to download 200 GB from a bucket.

> 💡 **What changed**
> 
> The storage was the same Ceph cluster and the database was the same PostgreSQL. The difference was one VolumeSnapshot taken at the right moment, with writes stopped, and a restore plan the team had already tested on staging.

---

## 8. Common Myths

**✅ Pros**

- Reality: a snapshot stays on the same storage system, so it is a fast undo button, not disaster recovery.
- Reality: copy on write snapshots are created in seconds and start almost empty.
- Reality: restore creates a new PVC; the original stays until you remove it.
- Reality: OpenShift installs the snapshot controller by default; you only need a supporting CSI driver and class.

**❌ Cons**

- Myth: a snapshot is a full backup, so we can skip OADP.
- Myth: snapshotting a 200 GB volume copies 200 GB and takes ages.
- Myth: restoring a snapshot rewrites the existing PVC in place.
- Myth: snapshots need a separate add on installed into every cluster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting the change before readyToUse is true | The snapshot may not exist yet when you need it | Use oc wait on the readyToUse field |
| Using a class with the wrong driver | The snapshot stays not ready with a driver error | Match the class driver to the PVC provisioner |
| Treating snapshots as backups | Losing the storage cluster loses the snapshots too | Copy data off cluster with OADP |
| Restoring into a smaller PVC | The PVC fails to provision | Request at least the RESTORESIZE value |
| Never deleting old snapshots | Ceph or cloud snapshot usage and bills keep growing | Delete after a set period and cap the count with a ResourceQuota |
| Snapshotting a busy database live | Restored data may need recovery or miss recent writes | Pause writes or use pre and post hooks |

A quota such as `count/volumesnapshots.snapshot.storage.k8s.io: "20"` in a namespace ResourceQuota stops a forgotten cron job from creating thousands of snapshots.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What objects make up a CSI snapshot? | VolumeSnapshotClass, VolumeSnapshot, VolumeSnapshotContent and how they map to StorageClass, PVC and PV |
| How do you restore a snapshot? | New PVC with dataSource kind VolumeSnapshot, same namespace, size at least restoreSize |
| Is a snapshot a backup? | No, it shares the storage system; use OADP or another tool to copy data off cluster |
| What does deletionPolicy do? | Delete removes the storage snapshot with the object, Retain keeps it |
| How do you get a consistent database snapshot? | Pause writes, flush, or use hooks, and keep data and logs on one volume |

#### A weak answer and a strong one

> You take a snapshot of the PVC and if something goes wrong you restore it back.

> I create a VolumeSnapshot against the PVC with a class whose driver matches the storage, and wait for readyToUse. To restore, I create a new PVC in the same namespace with dataSource pointing to the snapshot and move the app to it. Snapshots stay on the same storage, so I treat them as a quick undo and use OADP for real backups. Before a database migration I pause writes so the snapshot is clean.

The strong answer names the real objects, explains restore correctly and shows the candidate knows where snapshots stop being enough.

---

## 11. Try This Today

You can practise the full snapshot and restore cycle for free on your laptop with minikube, which ships a CSI hostpath driver that supports snapshots. The YAML is the same as on OpenShift; only the class names change.

- **Start:** `minikube start`, then `minikube addons enable volumesnapshots` and `minikube addons enable csi-hostpath-driver`.
- **Create data:** make a PVC on the `csi-hostpath-sc` storage class, mount it in a busybox pod and write a file with today's date.
- **Snapshot:** create a VolumeSnapshot with `volumeSnapshotClassName: csi-hostpath-snapclass` and wait for READYTOUSE to show true.
- **Break and restore:** delete the file, restore a new PVC from the snapshot, mount it in a second pod and check that the file is back.

---

## 12. Key Takeaways

- A volume snapshot is a point in time copy made by the storage backend through its CSI driver.
- VolumeSnapshotClass, VolumeSnapshot and VolumeSnapshotContent mirror StorageClass, PVC and PV.
- Restore always creates a new PVC with a dataSource, in the same namespace, at least restoreSize in capacity.
- Snapshots are crash consistent by default; pause writes or use hooks for databases.
- Snapshots share the storage system, so pair them with off cluster backups such as OADP.
- Next up is **Volume cloning**, which copies a live PVC straight into a new one without taking a snapshot first.
