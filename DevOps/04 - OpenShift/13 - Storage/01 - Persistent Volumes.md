# Persistent Volumes

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-persistent-volumes

Krishna was a platform engineer at a logistics company in Chennai that tracks about 2 lakh parcels a day. The shipment database, a PostgreSQL pod, ran on an OpenShift cluster on AWS with a 200 GiB EBS volume behind it. One Tuesday evening, a junior engineer cleaned up old projects and ran `oc delete project shipments-old`. Nobody had noticed that the live database had been deployed into that project during a rushed migration three months earlier.

The project vanished in about 90 seconds. With it went the PersistentVolumeClaim, then the PersistentVolume, and then the EBS volume itself, because the storage class used the `Delete` reclaim policy. The last backup was from 3 AM, so 15 hours of scan events were gone. Rebuilding them from courier partner files took the team two days. Krishna kept asking one question afterwards: why did deleting a project destroy a disk? The answer lives in how Persistent Volumes work.

![Map of this topic. A black header node, Persistent Volumes, points to six parts. What a PV is, a cluster storage object. Reclaim policy, Retain or Delete. Static and dynamic, who creates the PV. PV lifecycle, Available to Released. Inside a PV spec, size, modes and driver. Interview questions, what they really ask.](../images/openshift-persistent-volumes/1796025446457-137158501.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Persistent Volume Is

> 💡 **In one line**
> 
> A PersistentVolume (PV) is a cluster scoped OpenShift object that represents one real piece of storage, such as an EBS volume, an Azure disk or an NFS export, with a size, access modes and a reclaim policy, and it lives independently of any pod.

Containers lose their filesystem when they restart. A PV gives pods storage that survives restarts, rescheduling and even node failures. The PV does not hold data itself. It is a record that says *this disk exists, this big, reachable this way*, and the kubelet uses it to attach and mount the real storage.

PVs belong to the whole cluster, not to a project. That is why developers normally never create or even list them. A developer asks for storage with a **PersistentVolumeClaim** (PVC) in their project, and OpenShift finds or creates a matching PV.

> A PV is the disk. A PVC is the request for a disk. A pod only ever talks to the PVC.

---

## 2. Static and Dynamic Provisioning

There are two ways a PV comes into existence.

![How a PV is created and used, from top to bottom. Two white sources feed one yellow node. Static, where an admin writes PV YAML, and Dynamic, where a StorageClass and CSI driver create it. Both produce the PersistentVolume, cluster scoped and backed by a real disk. A grey node, backing storage such as EBS, Azure Disk, NFS or Ceph, points to the PV with a dotted line. The PV binds one to one with a PersistentVolumeClaim, a namespace level request. A black Pod node at the bottom mounts the claim.](../images/openshift-persistent-volumes/1796025447149-635688606.png)

*Static or dynamic, the result is the same kind of PV object, bound to exactly one claim.*

- **Static:** a cluster admin creates the disk or NFS export first, then writes a PV object that points to it. Common for existing NFS shares and for restoring an old disk.
- **Dynamic:** a PVC names a StorageClass, and the CSI driver creates the disk and the PV automatically. On OpenShift on AWS the default class is usually `gp3-csi`, on Azure `managed-csi`, and on vSphere `thin-csi`.

```bash
oc get storageclass
```

*Shows the classes this cluster can provision from, and which one is the default.*

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
```

This output is from an OpenShift 4 cluster on AWS; yours depends on the platform. Notice `Delete` in the reclaim column. Every dynamic PV from these classes inherits it, which is exactly what bit Krishna.

---

## 3. Inside a PV Spec

Here is a static PV for an existing NFS export that the reports team shares across many pods.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: reports-nfs-pv
spec:
  capacity:
    storage: 100Gi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  mountOptions:
    - nfsvers=4.1
  nfs:
    server: 10.20.4.15
    path: /exports/reports
```

*An empty storageClassName means only claims that also ask for no class can bind to it.*

- **capacity.storage:** the size this PV offers. A claim for 80Gi can bind to it, but it gets the full 100Gi PV.
- **volumeMode:** `Filesystem` (default) mounts a directory. `Block` hands the pod a raw device, used by some databases and VMs.
- **accessModes:** how many nodes or pods may mount it. More in the next section.
- **persistentVolumeReclaimPolicy:** what happens to the PV and disk when its claim is deleted.
- **storageClassName:** links the PV to a class. Claims bind only to PVs with the same class name.
- **Volume source:** the part that says where the storage is: `nfs` here, or `csi` with a driver and volume handle for cloud disks.

---

## 4. Access Modes Compared

| Mode | Short name | Meaning | Typical backends |
|---|---|---|---|
| ReadWriteOnce | RWO | Read write by pods on one node at a time | AWS EBS, Azure Disk, GCP PD, Ceph RBD |
| ReadWriteOncePod | RWOP | Read write by exactly one pod in the cluster | CSI block storage drivers |
| ReadOnlyMany | ROX | Read only by pods on many nodes | NFS, CephFS |
| ReadWriteMany | RWX | Read write by pods on many nodes | NFS, CephFS, AWS EFS, Azure Files |

Access modes describe what the storage can do. They do not lock files inside it. A frequent surprise: RWO allows two pods on the *same* node to write together. If a database must have exactly one writer, use `ReadWriteOncePod`.

---

## 5. Reclaim Policy: Retain or Delete

The reclaim policy decides what happens when the PVC bound to a PV is deleted.

| Policy | PV after claim deleted | Backing disk | Use it for |
|---|---|---|---|
| Delete | Removed automatically | Deleted by the CSI driver | Scratch data, caches, test projects |
| Retain | Stays, status Released | Kept with all data | Databases and anything costly to rebuild |
| Recycle | Deprecated | Not supported by CSI drivers | Do not use |

Dynamic PVs take their policy from the StorageClass. You can change it on a live PV at any time, which is the quickest protection you can add today:

```bash
oc patch pv pvc-6f1c2b9e-3d4a-4f7e-9c21-8a5b7d0e4c13 -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
oc get pv pvc-6f1c2b9e-3d4a-4f7e-9c21-8a5b7d0e4c13
```

*Switch one dynamic PV to Retain, then confirm.*

```plaintext
persistentvolume/pvc-6f1c2b9e-3d4a-4f7e-9c21-8a5b7d0e4c13 patched
NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                     STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-6f1c2b9e-3d4a-4f7e-9c21-8a5b7d0e4c13   200Gi      RWO            Retain           Bound    shipments/pgdata-pg-0     gp3-csi        <unset>                          94d
```

> **Note**
> 
> Retain is not a backup. It only stops OpenShift from deleting the disk. You still need snapshots or OADP backups, because a bad query or ransomware damages a retained disk just as easily.

---

## 6. The PV Lifecycle

![PV lifecycle in two rows. First row: Available, free with no claim, then Bound, where claimRef is set to a PVC, highlighted in yellow, then Released, after the PVC is deleted. From Released two outcomes in the second row: Retain, highlighted in yellow, where the PV and data are kept, and Delete, shown in black, where the PV and the disk are removed.](../images/openshift-persistent-volumes/1796025447879-951163703.png)

*Released is where the reclaim policy decides whether your data survives.*

- **Available:** the PV is free and can bind to a matching claim.
- **Bound:** the PV is tied to one PVC through `spec.claimRef`. One PV, one claim, always.
- **Released:** the claim is gone, but the PV still remembers it. It will not bind to a new claim by itself.
- **Failed:** automatic reclamation failed. Read the events with `oc describe pv`.

A Released PV with Retain still holds the data. To reuse it, remove the old claim reference so it becomes Available again:

```bash
oc patch pv orders-db-pv --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
oc get pv orders-db-pv -o jsonpath='{.status.phase}{"\n"}'
```

*Clear the stale claimRef, then check the phase.*

```plaintext
persistentvolume/orders-db-pv patched
Available
```

---

## 7. Krishna's Disk, Done Properly

After the incident Krishna rebuilt how the team handled database storage. The whole change took one afternoon.

1. **Find what is at risk:** list every PV with its claim and policy using custom columns.
2. **Protect live data now:** patch every database PV to `Retain`.
3. **Fix the default for the future:** create a `gp3-csi-retain` StorageClass with `reclaimPolicy: Retain` for stateful apps.
4. **Back it up:** add nightly CSI snapshots and OADP backups of the shipments project.
5. **Practise recovery:** restore a retained disk to a new PV in a test project every month.

```bash
oc get pv -o custom-columns=NAME:.metadata.name,CLAIM:.spec.claimRef.name,NS:.spec.claimRef.namespace,POLICY:.spec.persistentVolumeReclaimPolicy,SIZE:.spec.capacity.storage
```

*One line per PV, showing which claim and project own it and its policy.*

```plaintext
NAME                                       CLAIM                 NS          POLICY   SIZE
pvc-6f1c2b9e-3d4a-4f7e-9c21-8a5b7d0e4c13   pgdata-pg-0           shipments   Retain   200Gi
pvc-a83d51c0-7e2f-4b6d-8a19-2c4f9e6b1d07   redis-data-redis-0    shipments   Delete   10Gi
reports-nfs-pv                             reports-share         reports     Retain   100Gi
```

For the monthly drill, Krishna restores a retained EBS volume into a test project with a static PV that points to the existing volume ID:

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: orders-db-restored
spec:
  capacity:
    storage: 200Gi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: gp3-csi
  csi:
    driver: ebs.csi.aws.com
    volumeHandle: vol-0a1b2c3d4e5f67890
    fsType: ext4
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: topology.kubernetes.io/zone
              operator: In
              values:
                - ap-south-1a
```

*nodeAffinity keeps pods in the zone where the EBS volume lives, because EBS cannot attach across zones.*

> 💡 **What changed**
> 
> Deleting a project can still delete its claims. But the PV now outlives the claim, the disk stays in AWS, and a tested restore path turns a two day rebuild into a 20 minute rebind. Krishna moved the decision about data from an accident of defaults to a written policy.

---

## 8. Common Myths

**✅ Pros**

- Reality: the PV is only a record; the data lives on the backing disk or export.
- Reality: with Delete, removing the claim removes the disk too.
- Reality: RWO is per node, so two pods on one node can both write.
- Reality: PVs are cluster scoped; projects only hold claims.

**❌ Cons**

- Myth: deleting a PV object always wipes the data.
- Myth: deleting a PVC is safe because the PV is separate.
- Myth: RWO guarantees only one pod can ever write.
- Myth: each project has its own private list of PVs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping Delete on database PVs | Deleting a project destroys the disk | Patch to Retain or use a Retain class |
| Expecting a Released PV to rebind | New claim stays Pending forever | Remove the old claimRef first |
| Static PV with a class the claim does not use | Claim never binds to it | Match storageClassName on both |
| Asking for RWX on EBS | Claim stays Pending, the driver cannot do it | Use EFS, ODF CephFS or NFS for RWX |
| Treating Retain as a backup | Corruption is kept along with the data | Add snapshots and OADP backups |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| PV versus PVC? | PV is cluster scoped storage, PVC is a namespaced request, one to one binding |
| Static versus dynamic provisioning? | Admin made PV versus StorageClass and CSI driver creating disk and PV |
| What are the reclaim policies? | Delete and Retain, Recycle deprecated, dynamic PVs inherit from the class |
| What does Released mean? | Claim deleted, PV keeps claimRef, needs manual cleanup to reuse |
| RWO versus RWOP versus RWX? | One node, one pod, many nodes, and which backends support each |

#### A weak answer and a strong one

> A Persistent Volume is storage for pods so data is not lost when they restart.

> A PV is a cluster scoped object that represents one real disk or export, with capacity, access modes and a reclaim policy. Developers request storage with a namespaced PVC, and it binds one to one, either to an admin made PV or to one a CSI driver creates from a StorageClass. I always check the reclaim policy: dynamic classes default to Delete, so for databases I switch to Retain and still keep snapshots, because Retain is not a backup.

The strong answer covers scope, binding, provisioning and the reclaim trap, which is the part interviewers usually probe next.

---

## 11. Try This Today

Use OpenShift Local on your laptop, which gives you cluster admin rights and a working default storage class, or a kind cluster if you prefer plain Kubernetes.

- **Look:** run `oc get storageclass` and `oc get pv` and note each reclaim policy.
- **Create:** make a 1Gi PVC with `oc create` from a small YAML file and a pod that mounts it, then run `oc get pv` again to see the new dynamic PV.
- **Protect:** patch that PV to `Retain`, delete the pod and the PVC, and watch the PV move to `Released`.
- **Reuse:** remove its `claimRef` with the patch from section 6, confirm it shows `Available`, and bind a new PVC to it by name with `spec.volumeName`.

---

## 12. Key Takeaways

- A PV is a cluster scoped object that represents one real piece of storage and outlives pods.
- PVs are created statically by admins or dynamically by a StorageClass and CSI driver.
- Access modes RWO, RWOP, ROX and RWX describe what the backend allows, per node or per pod.
- Dynamic PVs usually inherit Delete; switch important ones to Retain and still keep backups.
- A Released PV keeps its data but needs its claimRef removed before it can bind again.
- Next up is **Persistent Volume Claims**, which shows how a project asks for storage, how a claim finds its PV and how pods mount it.
