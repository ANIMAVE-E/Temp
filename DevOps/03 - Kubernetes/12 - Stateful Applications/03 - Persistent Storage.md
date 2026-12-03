# Persistent Storage

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-persistent-storage

Saanvi was the only SRE at an edtech startup in Pune that ran mock tests for engineering entrance exams. Every night around 40,000 students wrote tests, and every answer landed in a PostgreSQL database running as a StatefulSet called `pg` on Amazon EKS. The YAML had been copied from a demo chart months earlier, and nobody had looked at the volume section. It used `emptyDir`.

One Saturday Saanvi upgraded the EKS node group. The old nodes drained one by one, `pg-0` moved to a fresh node, and the 23 GB data directory vanished with the old node. The last `pg_dump` was from 6 AM. Restoring it took 2 hours and 10 minutes, and roughly 11,000 students lost the tests they had written that day. The company gave free retests worth about ₹4 lakh in vouchers. The StatefulSet had done everything it promised: same name, same identity, same order. What it never had was a disk that belonged to it.

![Map of this topic. A black header node, Persistent Storage, points to a dashed box with six parts. PV, PVC and StorageClass, the three storage objects. volumeClaimTemplates, one disk per replica. Dynamic provisioning with WaitForFirstConsumer. Pods die, data stays, covering retention and reclaim. Zones and failures, the Multi-Attach error and node affinity. Interview questions, what they really ask.](../images/kubernetes-persistent-storage/1796028765812-255307203.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Persistent Storage Means for a StatefulSet

> 💡 **In one line**
> 
> Persistent storage in a StatefulSet means every replica gets its own PersistentVolumeClaim, created from a template and named after the pod, so `pg-1` gets the same disk back every time it restarts, moves to another node or is scaled away and brought back.

A container's own filesystem is thrown away when the container is replaced. An `emptyDir` volume lives a little longer, but it is tied to the pod on that node, and it is deleted when the pod leaves the node. Neither is safe for a database.

A StatefulSet fixes this with **volumeClaimTemplates**. For each ordinal it creates a claim called `<template name>-<statefulset name>-<ordinal>`. The pod and its claim are matched by name, not by luck. Delete `pg-1` and the replacement pod, also called `pg-1`, mounts `data-pg-1` again.

---

## 2. The Three Storage Objects: PV, PVC and StorageClass

Kubernetes splits storage into three objects so that app teams ask for storage and the platform decides how to provide it.

| Object | Who usually creates it | What it describes | Scope |
|---|---|---|---|
| PersistentVolume (PV) | A CSI driver, through dynamic provisioning | A real disk: size, access mode, where it lives, reclaim policy | Cluster wide |
| PersistentVolumeClaim (PVC) | You, or the StatefulSet controller from a template | A request: I need 50Gi, ReadWriteOnce, from this class | Namespace |
| StorageClass | The platform team | How to make disks: driver, disk type, binding mode, expansion | Cluster wide |

A PVC and a PV are bound one to one. Once bound, the PV records the claim in its `claimRef`, and no other claim can take that disk.

- **ReadWriteOnce (RWO):** the volume can be mounted read write by one node. This is what block disks like Amazon EBS, Azure Disk and Google Persistent Disk give you, and what databases want.
- **ReadWriteOncePod (RWOP):** only one pod in the whole cluster can use it. Stricter than RWO and supported by CSI drivers.
- **ReadWriteMany (RWX):** many nodes read and write at once. Needs a shared filesystem like Amazon EFS, Azure Files or Filestore.

---

## 3. volumeClaimTemplates: One Disk Per Replica

Here is the storage part of the StatefulSet Saanvi wrote after the incident. Replication between the three PostgreSQL pods is handled by startup scripts that are left out, so we can focus on storage.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: pg
spec:
  serviceName: pg
  replicas: 3
  selector:
    matchLabels:
      app: pg
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain
    whenScaled: Retain
  template:
    metadata:
      labels:
        app: pg
    spec:
      containers:
        - name: postgres
          image: postgres:17
          ports:
            - containerPort: 5432
          env:
            - name: PGDATA
              value: /var/lib/postgresql/data/pgdata
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: pg-secret
                  key: password
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        storageClassName: gp3-retain
        resources:
          requests:
            storage: 50Gi
```

*statefulset-pg.yaml. The volumeMount name `data` matches the template name, which is how the pod finds its claim.*

- **volumeClaimTemplates:** a list of PVC specs. The controller stamps out one PVC per template per replica.
- **metadata.name: data:** becomes the first part of every claim name, so you get `data-pg-0`, `data-pg-1` and `data-pg-2`.
- **storageClassName:** which StorageClass makes the disk. Leave it out and the cluster default class is used, which may not be what you want.
- **PGDATA:** points at a subfolder, because the root of a fresh ext4 disk has a `lost+found` folder and initdb refuses a non empty directory.
- **persistentVolumeClaimRetentionPolicy:** what happens to the claims when the StatefulSet is deleted or scaled down. Covered in section 5.

![One StatefulSet, three disks. A black node, StatefulSet pg with volumeClaimTemplates named data, points to three white pods: pg-0 mounts data-pg-0, pg-1 mounts data-pg-1, pg-2 mounts data-pg-2. Each pod points to its own yellow claim, PVC data-pg-0, data-pg-1 and data-pg-2, each 50Gi ReadWriteOnce. Each claim points to its own white PV on EBS, in ap-south-1a, ap-south-1b and ap-south-1c.](../images/kubernetes-persistent-storage/1796028766591-149954947.png)

*Every replica owns a claim with a predictable name, and every claim owns one real disk.*

---

## 4. How a Disk Gets Created: Dynamic Provisioning

Nobody creates the 50 GiB EBS volumes by hand. The StorageClass tells the EBS CSI driver how to make them on demand.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-retain
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Retain
allowVolumeExpansion: true
volumeBindingMode: WaitForFirstConsumer
```

*storageclass-gp3-retain.yaml*

- **provisioner:** the CSI driver that talks to the cloud. `ebs.csi.aws.com` on EKS, `disk.csi.azure.com` on AKS, `pd.csi.storage.gke.io` on GKE.
- **reclaimPolicy: Retain:** when a claim is deleted, the PV and the real disk stay. The default for dynamic classes is `Delete`, which removes the cloud disk too.
- **allowVolumeExpansion:** lets you grow a claim later by editing its size.
- **volumeBindingMode: WaitForFirstConsumer:** do not create the disk until a pod using the claim is scheduled. Without it, a disk can be created in ap-south-1a while the pod lands in ap-south-1c, and the pod can never start.

![Dynamic provisioning in two rows. Top row: Pod pg-1 is created and PVC data-pg-1 is Pending. The scheduler picks a node in ap-south-1b, highlighted yellow. The CSI provisioner creates an EBS volume in ap-south-1b, also yellow. Bottom row: the PV is created and the PVC becomes Bound. The kubelet attaches and mounts the disk. Postgres starts with its own data, shown as the black final step.](../images/kubernetes-persistent-storage/1796028767249-737619144.png)

*With WaitForFirstConsumer the scheduler decides the zone first, and the disk is created to match.*

After applying both files on an EKS 1.33 cluster in Mumbai, the claims look like this. Your volume IDs and ages will differ.

```bash
kubectl apply -f storageclass-gp3-retain.yaml -f statefulset-pg.yaml
kubectl get pvc
```

```plaintext
NAME        STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-pg-0   Bound    pvc-3f1a9c2e-7b44-4d1e-9a51-0c6e2b8d4f10   50Gi       RWO            gp3-retain     <unset>                 4m12s
data-pg-1   Bound    pvc-8b20e4d7-1c9a-4f63-b2e8-5d7a0f9c3e21   50Gi       RWO            gp3-retain     <unset>                 3m31s
data-pg-2   Bound    pvc-c6d93a10-52fb-4e7c-8a14-9e2b7f6d1a05   50Gi       RWO            gp3-retain     <unset>                 2m48s
```

---

## 5. What Happens When Pods Die, Move or Scale Down

This is the part Saanvi needed most. With a claim template, the data outlives every normal pod event.

| Event | What happens to the pod | What happens to data-pg-1 |
|---|---|---|
| kubectl delete pod pg-1 | Recreated with the same name | Mounted again, data intact |
| Node drained for an upgrade | Rescheduled to another node in the same zone | Detached and reattached, data intact |
| Scale from 3 to 2 replicas | pg-2 removed | data-pg-2 kept with whenScaled: Retain |
| Scale back to 3 | pg-2 created again | Old data-pg-2 reused, not a fresh disk |
| kubectl delete statefulset pg | All pods removed | Claims kept with whenDeleted: Retain |
| kubectl delete pvc data-pg-1 | Claim waits in Terminating while pg-1 uses it | Disk kept or deleted by the PV reclaimPolicy |

The `persistentVolumeClaimRetentionPolicy` field is stable since Kubernetes 1.32. Both fields default to `Retain`. Setting `whenScaled: Delete` makes sense for caches you can rebuild, never for a primary database.

Two different policies are easy to mix up. The StatefulSet retention policy decides whether the *claim* is deleted. The PV `reclaimPolicy` decides whether the *real disk* is deleted after its claim goes away. Saanvi set both to Retain, so a mistaken delete leaves a `Released` PV with the EBS volume still in the account.

```bash
kubectl delete statefulset pg
kubectl get pvc
kubectl get pv -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,CLAIM:.spec.claimRef.name,POLICY:.spec.persistentVolumeReclaimPolicy
```

*Delete the StatefulSet, then check that claims and volumes survived.*

```plaintext
statefulset.apps "pg" deleted
NAME        STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-pg-0   Bound    pvc-3f1a9c2e-7b44-4d1e-9a51-0c6e2b8d4f10   50Gi       RWO            gp3-retain     <unset>                 3d2h
data-pg-1   Bound    pvc-8b20e4d7-1c9a-4f63-b2e8-5d7a0f9c3e21   50Gi       RWO            gp3-retain     <unset>                 3d2h
data-pg-2   Bound    pvc-c6d93a10-52fb-4e7c-8a14-9e2b7f6d1a05   50Gi       RWO            gp3-retain     <unset>                 3d2h
NAME                                       STATUS   CLAIM       POLICY
pvc-3f1a9c2e-7b44-4d1e-9a51-0c6e2b8d4f10   Bound    data-pg-0   Retain
pvc-8b20e4d7-1c9a-4f63-b2e8-5d7a0f9c3e21   Bound    data-pg-1   Retain
pvc-c6d93a10-52fb-4e7c-8a14-9e2b7f6d1a05   Bound    data-pg-2   Retain
```

Apply the same StatefulSet again and the new pods pick up the old claims by name. That is how you recreate a StatefulSet to change an immutable field without losing data.

---

## 6. Zones, Node Failures and the Multi-Attach Error

Block disks are zonal. An EBS volume created in ap-south-1b can only attach to an instance in ap-south-1b, so the PV carries node affinity for that zone. The scheduler will only place `pg-1` on a node in that zone.

If the node group has no capacity left in that zone, the pod stays Pending with an event like this one, seen with `kubectl describe pod pg-1`:

```plaintext
Warning  FailedScheduling  12s  default-scheduler  0/6 nodes are available: 2 Insufficient cpu, 4 node(s) had volume node affinity conflict. preemption: 0/6 nodes are available: 2 No preemption victims found for incoming pod, 4 Preemption is not helpful for scheduling.
```

The other classic message appears when a node dies suddenly. The disk is still attached to the dead node, so the new pod cannot attach it:

```plaintext
Warning  FailedAttachVolume  2m  attachdetach-controller  Multi-Attach error for volume "pvc-8b20e4d7-1c9a-4f63-b2e8-5d7a0f9c3e21" Volume is already exclusively attached to one node and can't be attached to another
```

> 💡 **Why Kubernetes waits**
> 
> For a StatefulSet, Kubernetes would rather keep pg-1 down than risk two copies of pg-1 writing to one disk. If a node is truly gone, confirm it is shut down, then add the `node.kubernetes.io/out-of-service=nodeshutdown:NoExecute` taint to that node. Kubernetes then force deletes its pods and detaches the volumes, and pg-1 comes back on a healthy node with the same data.

---

## 7. Growing a Disk and Taking Snapshots

#### Expanding a claim

With `allowVolumeExpansion: true`, grow a claim by raising its request. Shrinking is not supported. The `volumeClaimTemplates` section of an existing StatefulSet cannot be edited, so change each claim directly, and update the template later with the orphan trick from section 5 so new replicas match.

```bash
kubectl patch pvc data-pg-0 -p '{"spec":{"resources":{"requests":{"storage":"100Gi"}}}}'
kubectl get pvc data-pg-0 -o jsonpath='{.status.capacity.storage}{"\n"}'
```

```plaintext
persistentvolumeclaim/data-pg-0 patched
100Gi
```

On EKS the EBS volume and the ext4 filesystem are both grown online, usually within a minute or two. EBS allows one size change per volume roughly every six hours, so grow generously.

#### Snapshots

A VolumeSnapshot asks the CSI driver for a point in time copy. It needs the snapshot CRDs, the snapshot controller and a VolumeSnapshotClass, which EKS can install as add ons.

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: data-pg-0-nightly
spec:
  volumeSnapshotClassName: ebs-snapclass
  source:
    persistentVolumeClaimName: data-pg-0
```

*snapshot.yaml*

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pg-restore
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: gp3-retain
  resources:
    requests:
      storage: 50Gi
  dataSource:
    name: data-pg-0-nightly
    kind: VolumeSnapshot
    apiGroup: snapshot.storage.k8s.io
```

*restore-pvc.yaml. A new claim filled from the snapshot.*

> **Note**
> 
> A disk snapshot of a running database is crash consistent, like pulling the power cable. PostgreSQL recovers from that, but logical dumps or WAL archiving are still your real backup. Snapshots make restores fast, not correct.

---

## 8. Saanvi's Database, Rebuilt Properly

Saanvi moved the live data onto proper storage during a 30 minute maintenance window on a Sunday morning.

1. **Create the class:** apply `gp3-retain` with WaitForFirstConsumer, Retain and expansion turned on.
2. **Take a fresh dump:** run `pg_dump` from `pg-0` and copy it to S3.
3. **Swap the volume:** delete the old StatefulSet, then apply the new one with `volumeClaimTemplates` and the retention policy.
4. **Restore:** load the dump into the new `pg-0` and let the replicas sync.
5. **Prove it:** run `kubectl delete pod pg-0` and check that row counts match after it returns.
6. **Protect it:** schedule nightly VolumeSnapshots and keep WAL archiving to S3.

Two months later the cluster moved to a new node group again. All three pods drained and came back on new nodes in about four minutes, each with its own disk. Not one test answer was lost, and the students writing tests that night never noticed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: volumeClaimTemplates give each replica its own claim, matched by name, so the data follows the identity.
- Reality: deleting a StatefulSet keeps its claims by default, and a Retain reclaim policy keeps the real disk too.
- Reality: block disks are zonal, so a pod can only move to nodes in its disk's zone.
- Reality: snapshots speed up restores but are not a replacement for database aware backups.

**❌ Cons**

- Myth: a StatefulSet keeps data safe on its own, whatever volume you use.
- Myth: deleting a StatefulSet deletes its data immediately.
- Myth: a persistent volume lets a pod run on any node in the cluster.
- Myth: nightly disk snapshots mean you never need pg_dump or WAL archives.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using emptyDir for database data | Data is wiped when the pod leaves the node | Use volumeClaimTemplates with a real StorageClass |
| Immediate binding with zonal disks | Disk and pod end up in different zones, pod stays Pending | Use volumeBindingMode: WaitForFirstConsumer |
| Default reclaimPolicy Delete for production data | Deleting a claim also deletes the cloud disk | Use a Retain class for anything you cannot rebuild |
| Mounting at the disk root for PostgreSQL | initdb fails because of lost+found | Set PGDATA to a subfolder of the mount |
| Trying to edit volumeClaimTemplates in place | The API rejects the update | Patch each PVC, then recreate the StatefulSet with --cascade=orphan |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a StatefulSet give each pod its own storage? | volumeClaimTemplates, claim name template-sts-ordinal, rebound by name on restart |
| PV vs PVC vs StorageClass? | Real disk vs request vs recipe for making disks, plus who creates each |
| Why WaitForFirstConsumer? | Zonal disks, the scheduler picks the zone first, avoids affinity conflicts |
| What happens to claims when you scale down? | Kept by default, whenScaled controls it, the same claim is reused on scale up |
| A pod is stuck with a Multi-Attach error. What now? | Old node still holds the disk, confirm it is down, out-of-service taint, never two writers |

#### A weak answer and a strong one

> StatefulSets have persistent storage, so the data is saved even if the pod restarts.

> Each replica gets its own PVC from volumeClaimTemplates, named like data-pg-1, and the replacement pod with the same name mounts the same claim. I use a StorageClass with WaitForFirstConsumer so EBS disks are created in the zone the pod lands in, and Retain so a deleted claim never deletes the disk. Claims also survive scale down and StatefulSet deletion by default. After we lost a day of data to emptyDir, I also added nightly VolumeSnapshots alongside WAL archiving.

---

## 11. Try This Today

You can do this on a laptop for free with kind, which ships a default StorageClass called `standard` backed by local disk.

- **Create a cluster:** `kind create cluster --name storage-lab`, then `kubectl get storageclass`.
- **Deploy:** apply the StatefulSet from section 3 with `storageClassName: standard`, `storage: 1Gi` and a `pg-secret` created with `kubectl create secret generic pg-secret --from-literal=password=lab123`.
- **Write data:** `kubectl exec pg-0 -- psql -U postgres -c "create table t(x int); insert into t values (42);"`
- **Break it:** `kubectl delete pod pg-0`, wait for it to return, and select from `t` again. The row is still there.
- **Scale:** scale to 1 and back to 3 with `kubectl scale statefulset pg --replicas=1`, and watch `kubectl get pvc` keep all three claims.
- **Clean up:** `kind delete cluster --name storage-lab`.

---

## 12. Key Takeaways

- volumeClaimTemplates give every replica its own PVC named template-statefulset-ordinal, and the pod always gets that same claim back.
- A PVC asks for storage, a PV is the real disk, and a StorageClass describes how disks are made.
- Use WaitForFirstConsumer for zonal block disks, and Retain for data you cannot rebuild.
- Claims survive pod restarts, scale down and StatefulSet deletion unless you change the retention policy.
- Multi-Attach errors protect you from two writers; fix the dead node instead of forcing the disk.
- Next up is **Ordered Deployment**, which shows how a StatefulSet starts its pods one at a time and why readiness decides when the next one begins.
