# Persistent volume backup

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-persistent-volume-backup

Samar ran the platform team at a logistics startup in Hyderabad. Delivery riders photographed every parcel at the door, and those proof of delivery photos, about 18 lakh of them and 300 GB in total, lived on one persistent volume in an on premises OpenShift cluster backed by OpenShift Data Foundation. Next to it sat an 80 Gi MySQL volume with every order. The team felt safe because ODF took a snapshot of both volumes every night.

Then a storage node lost a disk, and during the replacement a technician wiped the wrong disk on a second node. The Ceph pool could not recover. The nightly snapshots lived in that same pool, so they vanished with it. The newest copy anywhere was a nine day old rsync on a NAS. Nine days of photos were gone, and when customers disputed cash on delivery orders worth ₹14 lakh, the company had no pictures to prove the parcels had arrived. Samar learned the hard way that a snapshot is not a backup.

![Map of this topic. At the top is persistent volume backup. Below it are six parts: why PVs need it, because objects are not data. Three methods, snapshot, data move and Kopia. CSI snapshots, how to take and restore them. Off site copies through data movement. Consistent data with hooks and dumps. And interview questions, what they really ask.](../images/openshift-persistent-volume-backup/1796029615705-497015263.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Persistent Volume Backup Means

> 💡 **In one line**
> 
> Persistent volume backup is copying the data inside a PVC to a place that survives the loss of the cluster and its storage system, in a state that an application can actually start from.

A PersistentVolumeClaim is only a request. The bytes live on a PersistentVolume, which is backed by real storage: a Ceph RBD image in ODF, an EBS volume on AWS, an Azure Disk, or an NFS export. Backing up the PVC YAML saves the request, not the photos. That is why the previous topic, application backup, is only half the job. This topic is the other half: the data.

A real volume backup has to answer three questions. Where does the copy live? Is it consistent enough to use? And how long does a restore take? Samar's old setup failed the first question completely.

> If the copy dies with the storage system, it was never a backup.

---

## 2. Three Ways to Back Up Volume Data

On OpenShift you have three main methods, plus one extra layer for databases. Most teams combine them.

| Method | How it works | Survives storage loss? | Best for |
|---|---|---|---|
| CSI snapshot | The storage driver records the volume at one moment | No, it lives in the same storage | Fast rollback before a risky change |
| Snapshot data movement | A snapshot is taken, then Kopia copies it to object storage | Yes | Most production volumes on CSI storage |
| File system backup | The node agent reads files from the mounted volume with Kopia | Yes | Storage without snapshot support, such as many NFS setups |
| Native database dump | mysqldump or pg_dump writes a logical copy | Yes, if the dump leaves the cluster | Databases you must restore cleanly |

![Decision flow from top to bottom. It starts with a PVC to protect, in black. The first question, in yellow, is whether it is a database such as MySQL, PostgreSQL or MongoDB. If yes, add a native dump with mysqldump in a hook, then continue. If no, go straight to the second yellow question: are CSI snapshots supported, checked through a VolumeSnapshotClass. If yes, use snapshot plus data move, which is fast and off site. If no, use file system backup with Kopia through the node agent. Both paths end at a copy in object storage outside the storage system, shown in black.](../images/openshift-persistent-volume-backup/1796029617192-505782897.png)

*Every path ends in the same place: a copy outside the storage system.*

---

## 3. CSI Snapshots: Taking One and Restoring From It

A CSI snapshot needs a VolumeSnapshotClass that matches the storage driver. ODF creates default classes, but their deletion policy is Delete. Samar added a class with `Retain`, so deleting the VolumeSnapshot object does not destroy the snapshot underneath, and with the label Velero looks for when it picks a class.

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshotClass
metadata:
  name: rbd-retain-velero
  labels:
    velero.io/csi-volumesnapshot-class: "true"
driver: openshift-storage.rbd.csi.ceph.com
deletionPolicy: Retain
parameters:
  clusterID: openshift-storage
  csi.storage.k8s.io/snapshotter-secret-name: rook-csi-rbd-provisioner
  csi.storage.k8s.io/snapshotter-secret-namespace: openshift-storage
```

*Retain keeps the storage snapshot even if the Kubernetes object is deleted. The label tells Velero to use this class for the rbd driver.*

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: pod-photos-1204
  namespace: delivery
spec:
  volumeSnapshotClassName: rbd-retain-velero
  source:
    persistentVolumeClaimName: pod-photos
```

*A manual snapshot of the photos volume, useful before a risky migration.*

```bash
oc apply -f snapshot.yaml
oc get volumesnapshot -n delivery
```

On an ODF cluster the output looks like this; names and times will differ.

```plaintext
NAME              READYTOUSE   SOURCEPVC    SOURCESNAPSHOTCONTENT   RESTORESIZE   SNAPSHOTCLASS       SNAPSHOTCONTENT                                    CREATIONTIME   AGE
pod-photos-1204   true         pod-photos                           300Gi         rbd-retain-velero   snapcontent-4b1f7c2e-91d3-4e0a-a8f6-2c7d0b5e9a11   6s             8s
```

To restore, you never write into the old PVC. You create a new PVC whose `dataSource` points at the snapshot, then point the application at it.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pod-photos-restored
  namespace: delivery
spec:
  storageClassName: ocs-storagecluster-ceph-rbd
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 300Gi
  dataSource:
    name: pod-photos-1204
    kind: VolumeSnapshot
    apiGroup: snapshot.storage.k8s.io
```

*The new PVC must be at least as large as RESTORESIZE and use a StorageClass with the same driver.*

> **Note**
> 
> A snapshot is perfect for "undo the last hour". It is useless when the Ceph pool, the EBS region or the whole cluster is gone, because the snapshot lives there too.

---

## 4. Getting the Data Off the Storage System

Snapshot data movement fixes the weakness of plain snapshots. With OADP installed (the next topic covers the setup), a Backup with `snapshotMoveData: true` takes a CSI snapshot, then copies its contents to object storage.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: delivery-volumes
  namespace: openshift-adp
spec:
  includedNamespaces:
    - delivery
  snapshotMoveData: true
  ttl: 336h0m0s
```

*Backs up the delivery project, moves snapshot data to the bucket and keeps it for 14 days.*

![Data movement in two rows. First row: a VolumeSnapshot taken on Ceph in seconds, highlighted in yellow, becomes a temporary PVC made from the snapshot, which a data mover pod mounts. Second row: the Kopia upload of deduplicated chunks, in yellow, goes to object storage in a second data centre, shown in black.](../images/openshift-persistent-volume-backup/1796029618858-311199271.png)

*The application keeps running. Only the temporary copy is read.*

The app is never paused for the copy, because the data mover reads a temporary PVC cloned from the snapshot. Kopia splits data into chunks and skips chunks the bucket already holds, so after the first full upload each nightly run sends far less. Samar pointed the bucket at object storage in the company's second data centre in Bengaluru, about 500 km away from the Ceph cluster.

```bash
oc get datauploads -n openshift-adp
```

```plaintext
NAME                     STATUS      STARTED   BYTES DONE     TOTAL BYTES    STORAGE LOCATION   AGE   NODE
delivery-volumes-7tq2m   Completed   48m       301989888000   301989888000   dpa-prod-1         48m   worker-2
delivery-volumes-hx9v4   Completed   11m       52613349376    52613349376    dpa-prod-1         11m   worker-3
```

---

## 5. File System Backup With Kopia

Some volumes have no snapshot support, for example a plain NFS export. For those, the node agent DaemonSet reads files straight from the mounted volume on the node, under `/var/lib/kubelet/pods`, and uploads them with Kopia. You opt volumes in with a pod annotation that names the volume, not the PVC.

```yaml
spec:
  template:
    metadata:
      annotations:
        backup.velero.io/backup-volumes: uploads
        backup.velero.io/backup-volumes-excludes: cache
```

*Back up the volume called uploads in this pod, skip the volume called cache.*

- **Opt in per pod:** `backup.velero.io/backup-volumes` lists the pod volume names to copy.
- **Opt in for everything:** set `defaultVolumesToFsBackup: true` on the Backup, then exclude volumes you do not want.
- **The catch:** files are read while the app keeps writing, so the copy is not from a single moment. Hooks in the next section fix that.
- **Not supported:** hostPath volumes. Keep app data on PVCs.

---

## 6. Crash Consistent Is Not Application Consistent

A snapshot taken while MySQL is writing is **crash consistent**: the disk looks as if the power was pulled. InnoDB usually recovers from that, but "usually" is not good enough for orders. An **application consistent** copy is one the app itself agrees is clean. Velero backup hooks run a command inside the pod just before the volume is copied.

```yaml
spec:
  template:
    metadata:
      annotations:
        pre.hook.backup.velero.io/container: mysql
        pre.hook.backup.velero.io/command: '["/bin/bash", "-c", "mysqldump --single-transaction --all-databases -uroot -p\"$MYSQL_ROOT_PASSWORD\" > /var/lib/mysql/backup-dump.sql"]'
        pre.hook.backup.velero.io/timeout: 10m
```

*Pod template annotations on the MySQL StatefulSet. The PVC is mounted at /var/lib/mysql, so the dump lands on it and is captured with the volume.*

`--single-transaction` gives a consistent InnoDB dump without locking tables, so orders keep flowing. Now the backup holds both the raw data files and a clean SQL dump. If the raw files need a long crash recovery, Samar can restore from the dump instead.

> 💡 **Pick the right copy for the job**
> 
> Snapshots give speed, data movement gives distance, and a native dump gives correctness. A production database deserves all three; a folder of photos needs only the first two.

---

## 7. Samar's Incident, Replayed Properly

Two months later Samar ran a planned drill that pretended the Ceph pool was lost again.

1. **Confirm the copies exist:** last night's backup shows Completed, with two DataUploads totalling about 355 GB.
2. **Use a clean target:** restore into a new project, `delivery-drill`, on a second cluster that has never seen the old Ceph pool.
3. **Watch the data return:** DataDownloads pull the photos and the MySQL volume from the Bengaluru bucket into fresh PVCs.
4. **Check the database:** MySQL starts, and a count of yesterday's orders matches the report from the reporting replica.
5. **Check the photos:** 50 random proof of delivery images open correctly, including ones uploaded at 11:50 PM.
6. **Write down the numbers:** 52 minutes to a working system and at most one day of data at risk, against nine days lost in the real incident.

---

## 8. Common Myths

**✅ Pros**

- Reality: a snapshot lives in the same storage system and dies with it; copy it elsewhere.
- Reality: backing up the PVC YAML restores an empty volume, not your data.
- Reality: crash consistent copies may need long recovery; hooks or dumps make them clean.
- Reality: Kopia uploads only new chunks after the first run, so nightly backups stay small.

**❌ Cons**

- Myth: nightly storage snapshots are a complete backup.
- Myth: exporting every object in the namespace also saves the data.
- Myth: a database volume snapshot is always safe to start from.
- Myth: copying 300 GB off site every night will choke the network.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying only on CSI snapshots | Storage loss takes the snapshots with it | Enable data movement or file system backup to object storage |
| VolumeSnapshotClass with deletionPolicy Delete | Deleting the object silently removes the real snapshot | Use Retain for classes you depend on |
| Annotating the PVC name instead of the pod volume name | File system backup skips the volume | Use the volume name from the pod spec |
| Snapshotting a busy database with no hook | Restore needs crash recovery or fails | Add a dump hook or freeze writes first |
| Never testing a restore | Missing permissions or sizes appear during a real outage | Restore into a drill project every month |

---

## 10. Interview Questions on This Topic

Storage and backup questions are common for OpenShift and SRE roles, especially where clusters run on premises with ODF.

| Question | What a strong answer includes |
|---|---|
| Is a snapshot a backup? | Not alone; it shares the fate of the storage system unless copied out |
| How do you restore from a VolumeSnapshot? | New PVC with dataSource kind VolumeSnapshot, same driver, size at least restoreSize |
| What if the storage has no CSI snapshots? | File system backup through the node agent with Kopia |
| Crash vs application consistent? | Power cut state versus a state the app confirms clean; hooks and dumps |
| How do you size backup windows? | First full copy, then deduplicated increments; measure with real restore drills |

#### A weak answer and a strong one

> We take snapshots of our PVs every night, so we are covered.

> Snapshots alone are not enough, because they live in the same Ceph pool. We take CSI snapshots with a Retain class, then use data movement so Kopia copies them to object storage in another data centre. For MySQL a pre backup hook runs mysqldump with single transaction, so we have a clean logical copy too. Our last drill restored 355 GB into a second cluster in 52 minutes.

The strong answer names the failure mode, the fix, the consistency plan and a measured restore.

---

## 11. Try This Today

You can practise snapshots and restores for free on a laptop.

- **Get a cluster:** OpenShift Local, or kind with the CSI hostpath driver, which supports snapshots for testing.
- **Create data:** start a pod with a 1Gi PVC and write a few files with `dd if=/dev/urandom of=/data/f1 bs=1M count=50`.
- **Snapshot it:** create a VolumeSnapshot and wait until READYTOUSE is true.
- **Break it:** delete the files, then create a new PVC with `dataSource` pointing at the snapshot and mount it in a new pod.
- **Compare:** run `sha256sum /data/f1` before and after, and confirm the hashes match.

---

## 12. Key Takeaways

- Backing up objects is not backing up data; PV backup copies the bytes inside the volume.
- CSI snapshots are fast but live in the same storage system, so they are not a backup on their own.
- Snapshot data movement and file system backup with Kopia put the copy in object storage, outside the cluster.
- Databases need application consistent copies through hooks or native dumps.
- Restore by creating a new PVC from a snapshot or a backup, and prove it with regular drills.
- Next up is **OADP**, which installs and configures the operator that runs these backups on OpenShift.
