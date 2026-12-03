# Volume cloning

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-volume-cloning

Anvi was the platform engineer at an online exam company in Pune. Before every big release, the QA team wanted six test environments, each with a full copy of the production like Postgres database: 400 GB of question banks, student attempts and results. The database ran on OpenShift with its data on a PersistentVolumeClaim called `pg-data`, backed by OpenShift Data Foundation.

Anvi's old method was a `pg_dump` from the staging database and a `pg_restore` into each new environment. One restore took about 95 minutes, so six of them ate most of a working day. QA testers sat idle, and twice a restore failed at 80% because a node ran out of ephemeral storage. The release manager asked a simple question: if the storage is already on a cluster, why are we copying it row by row through a database client?

The answer was a feature Anvi had never used: **volume cloning**. By the end of this lesson the same six copies take under five minutes, and you will know exactly why.

![Map of this topic. A black header node says Volume cloning and points to six parts in a dashed box. What a clone is, a PVC from a PVC. Clone vs snapshot, which one to use. The dataSource field, one block in a PVC. Rules and limits, namespace, size and class. How it copies, copy on write. And interview questions, what they really ask.](../images/openshift-volume-cloning/1796024527499-184097858.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Volume Cloning Is

> 💡 **In one line**
> 
> Volume cloning creates a brand new PersistentVolumeClaim whose starting data is an exact copy of an existing PVC in the same namespace, done by the storage backend through its CSI driver instead of by copying files through a pod.

You ask for a clone the same way you ask for any new volume: you write a PVC. The only difference is a `dataSource` block that names an existing PVC. The CSI driver sees it and tells the storage system to duplicate the source volume. Once the clone exists, it is a normal, independent volume. Writes to the clone never touch the source, and writes to the source never show up in the clone.

Cloning has been generally available in Kubernetes since version 1.18, so every supported OpenShift 4 release has it. What decides whether it works on your cluster is the CSI driver. OpenShift Data Foundation (Ceph RBD and CephFS) supports it, and so do many cloud and vendor CSI drivers. Check your driver's documentation before you depend on it. The old in tree volume plugins never did.

> A clone is not a backup. It is a fast way to start a new volume from the current state of an old one.

---

## 2. Writing a Clone PVC

Here is the clone Anvi wrote for the first QA environment. Everything above `dataSource` is a normal PVC.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pg-data-qa1
  namespace: exams-qa
  labels:
    app: postgres
    cloned-from: pg-data
spec:
  storageClassName: ocs-storagecluster-ceph-rbd
  accessModes:
    - ReadWriteOnce
  volumeMode: Filesystem
  resources:
    requests:
      storage: 400Gi
  dataSource:
    kind: PersistentVolumeClaim
    name: pg-data
```

*A clone of `pg-data`. The `dataSource` block is what turns a normal PVC into a clone.*

- **dataSource.kind:** `PersistentVolumeClaim` means clone this PVC. There is no `apiGroup` because PVCs live in the core group.
- **dataSource.name:** the source PVC. There is no namespace field, because the source must be in the same namespace as the clone.
- **storageClassName:** keep it the same as the source. Upstream Kubernetes allows a different class, but the driver usually has to create the clone on the same backend pool, so a different class often fails.
- **resources.requests.storage:** must be equal to or larger than the source size. Smaller is rejected.
- **volumeMode:** must match the source. A Filesystem PVC cannot be cloned into a Block PVC.

Apply it and watch it bind. The outputs below are from an OpenShift 4.18 cluster with ODF; your names and ages will differ.

```bash
oc apply -f pg-data-qa1.yaml
oc get pvc -n exams-qa
```

```plaintext
persistentvolumeclaim/pg-data-qa1 created
NAME          STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS                  VOLUMEATTRIBUTESCLASS   AGE
pg-data       Bound    pvc-5d1c2f8e-8a41-4b6f-9e0d-3f2a7c9b1e44   400Gi      RWO            ocs-storagecluster-ceph-rbd   <unset>                 41d
pg-data-qa1   Bound    pvc-a83e0c71-2d5b-4f19-8c6e-91b4d07f2a3c   400Gi      RWO            ocs-storagecluster-ceph-rbd   <unset>                 12s
```

Twelve seconds for 400 GB. That speed is the whole point, and the next section explains where it comes from.

---

## 3. What Happens Under the Hood

No pod copies any bytes. The work moves through the CSI sidecars and into the storage system itself.

![Clone flow in two rows. Top row: oc apply with a PVC that has a dataSource, then the external provisioner reads the source PVC, then CSI CreateVolume is called with a content source, highlighted in yellow. Bottom row: the Ceph RBD clone, a copy on write image, highlighted in yellow, then the new PV is bound and a pod mounts the copy, shown in black.](../images/openshift-volume-cloning/1796024528572-37130358.png)

*The provisioner passes the source volume to the driver, and the backend makes the copy.*

1. The **external provisioner** sidecar of the CSI driver sees a new PVC with a `dataSource`.
2. It checks the source PVC: same namespace, bound, same driver, and the requested size is not smaller.
3. It calls the driver's `CreateVolume` with a *volume content source* that points at the source volume ID.
4. The driver asks the backend to clone. On Ceph RBD this is a copy on write clone, so only metadata is written at first.
5. A new PV is created and bound to the clone PVC. From now on it behaves like any other volume.

Copy on write explains the 12 seconds. The clone shares data blocks with its parent until one side changes a block. Only then does Ceph store a separate copy of that block. Six QA clones of a 400 GB volume use almost no extra space on day one, and grow only as tests write data.

> **Note**
> 
> Each backend does this its own way. Some cloud disks do a full background copy, so the clone binds quickly but reads can be slower until the copy finishes. Always test clone time and performance on your own storage class.

---

## 4. Clone, Snapshot Restore or Backup?

Cloning has two close cousins, and picking the wrong one is a common mistake.

![Decision diagram. A black node asks: need a copy of a volume? A yellow decision asks: same namespace and same backend? If yes and the copy is needed now, use a PVC clone with dataSource kind PVC. If yes and many copies of one moment are needed, take a snapshot then restore with dataSource kind VolumeSnapshot. If no, for another cluster or namespace, use a backup and restore tool such as OADP or a dump, shown in grey.](../images/openshift-volume-cloning/1796024529612-486932915.png)

*Clones copy now, snapshots freeze a moment, backups leave the cluster.*

|  | PVC clone | Snapshot then restore | Backup tool (OADP, dump) |
|---|---|---|---|
| dataSource kind | PersistentVolumeClaim | VolumeSnapshot | None, data is restored by the tool |
| Point in time | The moment the clone is created | The moment the snapshot is taken | The moment the backup ran |
| Extra objects | None | VolumeSnapshot and VolumeSnapshotContent | Backup CRs and object storage |
| Cross namespace | No | No, restore in the same namespace | Yes |
| Survives cluster loss | No | No, usually on the same storage | Yes, if stored off cluster |
| Best for | One quick copy right now | Several identical copies of one moment | Disaster recovery and migration |

For the comparison, here is the snapshot route. Anvi later used it for the nightly refresh, because all six environments needed data from the same moment.

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: pg-data-nightly
  namespace: exams-qa
spec:
  volumeSnapshotClassName: ocs-storagecluster-rbdplugin-snapclass
  source:
    persistentVolumeClaimName: pg-data
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pg-data-qa2
  namespace: exams-qa
spec:
  storageClassName: ocs-storagecluster-ceph-rbd
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 400Gi
  dataSource:
    apiGroup: snapshot.storage.k8s.io
    kind: VolumeSnapshot
    name: pg-data-nightly
```

*Take a snapshot of `pg-data`, then create a new PVC from it. Note the `apiGroup` line, which a PVC clone does not need.*

---

## 5. Clone Safely: Consistency Matters

A clone of a running database is **crash consistent**. It looks like the disk of a server that lost power at that instant. Postgres will replay its write ahead log and usually start fine, but anything the app held only in memory is gone. For a test copy that is often acceptable. For anything you plan to trust, make the source quiet first.

1. Run `CHECKPOINT;` in Postgres so dirty pages reach the disk, or scale the app down with `oc scale deployment/exam-api --replicas=0`.
2. For the strongest copy, stop the database: `oc scale statefulset/postgres --replicas=0`.
3. Create the clone PVC.
4. Wait for it to be `Bound`, then scale the source back up.
5. Point the test environment at the clone and run a quick row count check.

> 💡 **The quiet minute**
> 
> Cloning is fast, so stopping the source is cheap. Anvi stops the staging database for about a minute, takes all six clones, and starts it again. Clean data for the price of one coffee break.

---

## 6. Automating Six Clones

Anvi wrapped the clone in a short script. It reads the real size of the source, creates one clone per QA environment, and waits until all of them are bound.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="exams-qa"
SOURCE="pg-data"
SC="ocs-storagecluster-ceph-rbd"
SIZE="$(oc get pvc "$SOURCE" -n "$NS" -o jsonpath='{.status.capacity.storage}')"

for env in qa1 qa2 qa3 qa4 qa5 qa6; do
  oc apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ${SOURCE}-${env}
  namespace: ${NS}
spec:
  storageClassName: ${SC}
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: ${SIZE}
  dataSource:
    kind: PersistentVolumeClaim
    name: ${SOURCE}
EOF
done

oc wait pvc -n "$NS" --for=jsonpath='{.status.phase}'=Bound --timeout=180s \
  "${SOURCE}"-qa1 "${SOURCE}"-qa2 "${SOURCE}"-qa3 "${SOURCE}"-qa4 "${SOURCE}"-qa5 "${SOURCE}"-qa6
```

*Creates six clones of `pg-data` and waits up to 180 seconds for each to bind. Passes `shellcheck` cleanly.*

```plaintext
persistentvolumeclaim/pg-data-qa1 created
persistentvolumeclaim/pg-data-qa2 created
persistentvolumeclaim/pg-data-qa3 created
persistentvolumeclaim/pg-data-qa4 created
persistentvolumeclaim/pg-data-qa5 created
persistentvolumeclaim/pg-data-qa6 created
persistentvolumeclaim/pg-data-qa1 condition met
persistentvolumeclaim/pg-data-qa2 condition met
persistentvolumeclaim/pg-data-qa3 condition met
persistentvolumeclaim/pg-data-qa4 condition met
persistentvolumeclaim/pg-data-qa5 condition met
persistentvolumeclaim/pg-data-qa6 condition met
```

One detail: the ODF RBD storage class uses `volumeBindingMode: Immediate`, so clones bind without a pod. A class with `WaitForFirstConsumer` keeps the clone `Pending` until a pod uses it, and the `oc wait` above would time out. Check with `oc get storageclass` first.

---

## 7. Rules, Limits and How to Debug a Stuck Clone

| Rule | What happens if you break it |
|---|---|
| Source and clone in the same namespace | There is no namespace field, so the source is simply not found |
| Requested size at least the source size | Provisioning fails with an error about the requested size |
| Same volumeMode | Provisioning fails, Filesystem cannot become Block |
| Driver supports cloning | The PVC stays Pending and events mention the data source |
| Source PVC is Bound | The provisioner waits and retries |

When a clone stays `Pending`, the events tell you why:

```bash
oc describe pvc pg-data-qa1 -n exams-qa | tail -6
oc get events -n exams-qa --field-selector involvedObject.name=pg-data-qa1
```

On a healthy ODF cluster, the events end with a line like this one:

```plaintext
  Normal  Provisioning           20s  openshift-storage.rbd.csi.ceph.com_csi-rbdplugin-provisioner-7c9d8b6f5-x2kqp  External provisioner is provisioning volume for claim "exams-qa/pg-data-qa1"
  Normal  ProvisioningSucceeded  14s  openshift-storage.rbd.csi.ceph.com_csi-rbdplugin-provisioner-7c9d8b6f5-x2kqp  Successfully provisioned volume pvc-a83e0c71-2d5b-4f19-8c6e-91b4d07f2a3c
```

Need a copy in another namespace? Plain PVC clones cannot do it. Cross namespace data sources exist upstream only behind an alpha feature gate, so do not plan on them. Use a backup tool such as the OADP operator, or, for virtual machines, OpenShift Virtualization DataVolumes, which support cross namespace cloning when the right RBAC is granted.

---

## 8. Common Myths

**✅ Pros**

- Reality: on copy on write storage a clone uses almost no space until data changes.
- Reality: after creation the clone is independent; deleting the source does not delete the clone data.
- Reality: a clone of a running database is only crash consistent, so quiesce it for trusted copies.
- Reality: a clone lives on the same storage, so it is not a backup.

**❌ Cons**

- Myth: cloning a 400 GB volume needs 400 GB free right away.
- Myth: a clone is a live link, so changes in the source appear in it.
- Myth: cloning a running database always gives a perfect copy.
- Myth: keeping a clone means the data is backed up.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Asking for a smaller size than the source | The clone never provisions | Read the source size with oc get pvc and request at least that |
| Trying to clone across namespaces | The source is not found | Clone in the same namespace, or use OADP |
| Using a different storage class | The driver cannot clone across backends | Keep the source storage class |
| Cloning a busy database without care | Recent writes may be missing or need recovery | Checkpoint or scale down first |
| Leaving old clones around | Copy on write space grows quietly | Label clones and delete them after the test cycle |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you clone a PVC in OpenShift? | A new PVC with dataSource kind PersistentVolumeClaim, same namespace, size at least the source |
| Clone vs snapshot restore? | Clone copies now in one step; snapshot freezes a moment that can be restored many times |
| Why is cloning so fast on ODF? | Ceph RBD makes copy on write clones, so only metadata is written at first |
| Is a clone a backup? | No, it lives on the same storage and is lost with it; use OADP for backups |
| How do you clone a live database safely? | Checkpoint or stop writes, clone, then resume, and verify the data |

#### A weak answer and a strong one

> You can copy the files from one PVC to another with a pod that mounts both.

> I create a new PVC with a dataSource pointing at the source PVC in the same namespace, same storage class and at least the same size. The CSI driver asks the backend to clone it, and on ODF that is a copy on write RBD clone that binds in seconds. For a database I checkpoint or scale down first. At my last job this cut our QA data refresh from about 95 minutes per environment to under a minute.

The second answer names the field, the rules and the mechanism, mentions consistency and ends with a real result.

---

## 11. Try This Today

You can practise cloning for free on a single machine.

- **Get a cluster:** install kind or minikube on your laptop. Both are free.
- **Add a cloning driver:** the default local path storage cannot clone, so install the CSI hostpath driver from the kubernetes-csi project, which supports clones and snapshots.
- **Make a source:** create a 1 GiB PVC, mount it in a busybox pod and write a file with `echo hello > /data/hello.txt`.
- **Clone it:** write a second PVC with `dataSource` pointing at the first, mount it in another pod, and `cat` the file.
- **Prove independence:** change the file in the clone and confirm the source still says hello.

---

## 12. Key Takeaways

Anvi's release day now starts with one script and six bound PVCs in under five minutes, instead of most of a day of restores. QA testers start testing before their first chai.

- A clone is a new PVC with `dataSource` kind `PersistentVolumeClaim` that points at an existing PVC.
- Source and clone share a namespace and volume mode, and the clone must be at least as large.
- The CSI driver and backend do the copy, and on Ceph RBD it is copy on write and very fast.
- Clones are crash consistent, so quiesce databases for copies you need to trust.
- Clones and snapshots are not backups; use OADP or another tool for disaster recovery.
- Next up is **Storage troubleshooting**, which shows how to find out why a PVC is stuck, a mount fails or a pod cannot write to its volume.
