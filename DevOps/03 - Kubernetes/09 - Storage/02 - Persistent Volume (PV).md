# Persistent Volume (PV)

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-persistent-volume-pv

Charvi was a DevOps engineer at an edtech startup in Pune that ran mock tests for engineering entrance exams. The results service used PostgreSQL, and to save time a teammate had run it as a single Pod on their EKS cluster in Mumbai, with the data folder mounted through `hostPath` at `/data/pg` on whichever node the Pod landed on. It worked for five months, so nobody looked at it again.

Then on a Sunday night Charvi upgraded the node group. The old nodes were drained and terminated, and the PostgreSQL Pod came up on a fresh node with an empty `/data/pg`. PostgreSQL happily created a brand new, empty database. The last backup had run at 1 AM, so nine hours of answers from 18,000 students were gone, and the support team handled 340 angry emails on Monday. The Pod was fine. The node was fine. The data had simply lived in the wrong place.

The fix was not a smarter backup script. Charvi needed storage that lives outside any node and outside any Pod, which in Kubernetes is exactly what a **PersistentVolume** gives you.

![Map of this topic. At the top is a black header node, Persistent Volume (PV), pointing to a dashed box with six parts: what a PV is, storage that outlives Pods. Your first PV, EBS and NFS YAML. Why Pods lose data, emptyDir and hostPath. Reclaim and lifecycle, Retain, Delete and Released. Access modes, RWO, ROX, RWX and RWOP. And interview questions, what they really ask.](../images/kubernetes-persistent-volume-pv/1796028691134-746445300.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Persistent Volume Actually Is

> 💡 **In one line**
> 
> A PersistentVolume (PV) is a cluster wide Kubernetes object that represents one real piece of storage, such as an EBS volume or an NFS share, with a fixed size, access modes and a reclaim policy, and whose life is independent of any Pod that uses it.

Think of a PV as a record in the cluster that says: "there is a 50 GiB disk here, it can be mounted read write by one node, and when nobody needs it any more, keep it". The object only describes storage that lives somewhere else, in the cloud, on a storage array or on an NFS server.

Two details matter from day one. A PV is **cluster scoped**, so it does not belong to any namespace. And a Pod never mounts a PV directly. A Pod mounts a **PersistentVolumeClaim** (PVC), the claim binds to a PV, and the binding is one to one. A PV can be created by hand, which is called static provisioning, or created automatically by a StorageClass, which is called dynamic provisioning.

---

## 2. Why Pod Storage Is Not Enough

Before PVs, it helps to see exactly where Charvi's data went. Kubernetes has several volume types, and they behave very differently when a Pod moves.

| Volume type | Where the data lives | What happens when the Pod moves or dies |
|---|---|---|
| Container filesystem | Inside the container's writable layer | Gone on every container restart |
| emptyDir | On the node, tied to the Pod | Survives container restarts, deleted with the Pod |
| hostPath | A folder on one specific node | Stays on that node; a Pod on another node sees nothing |
| PersistentVolume | External storage: EBS, Azure Disk, NFS, Ceph | Detaches and reattaches wherever the Pod runs |

Charvi's teammate used `hostPath`, which looks persistent because it survives restarts on the same node. When the node was replaced, the folder disappeared with the instance. `hostPath` is meant for system agents such as log collectors, not application data.

---

## 3. Where the PV Sits: Admin, Claim and Pod

Kubernetes splits storage into two roles on purpose. The person who knows the storage creates the PV. The person who builds the app only asks for storage through a PVC.

![Two rows. Top row from left to right: cluster admin writes the PV manifest, then the PV object, 50Gi, RWO, Retain, highlighted in yellow, which points to the real storage, an EBS volume in ap-south-1a, shown in black. Bottom row from left to right: developer writes a PVC, then the PVC asking for 50Gi RWO, then the Pod that mounts the claim. An arrow from the PV down to the PVC shows the one to one binding.](../images/kubernetes-persistent-volume-pv/1796028691929-133339878.png)

*The admin side describes storage, the developer side asks for it, and binding joins the two.*

- **PersistentVolume:** the supply. Size, access modes, reclaim policy and where the storage really is.
- **PersistentVolumeClaim:** the demand. A namespaced request for a size and access mode.
- **Binding:** the PV controller in kube-controller-manager matches a claim to a suitable PV and records it in the PV's `spec.claimRef`.
- **Pod:** lists the claim under `volumes`, and the kubelet with the storage driver attaches and mounts the disk on the node.

---

## 4. Writing Your First PV

Charvi created a 50 GiB gp3 EBS volume in `ap-south-1a` and then described it to Kubernetes. The cluster already had the Amazon EBS CSI driver installed as an EKS add on, so the PV uses the `csi` source.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pg-results-pv
  labels:
    app: pg-results
spec:
  capacity:
    storage: 50Gi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual-ebs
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

*A static PV for an existing EBS volume. The volumeHandle is the EBS volume ID.*

- **capacity.storage:** the size the PV advertises. Kubernetes uses it for matching claims; it does not resize the disk.
- **volumeMode:** `Filesystem` (the default) formats and mounts the disk; `Block` hands the raw device to the Pod.
- **accessModes:** how the volume may be mounted. EBS only supports single node modes.
- **persistentVolumeReclaimPolicy:** what happens to the disk after the claim is deleted. `Retain` keeps it.
- **storageClassName:** a label for matching. A claim must ask for the same class to bind.
- **csi:** the driver name, the volume ID and the filesystem type to create on first mount.
- **nodeAffinity:** EBS volumes live in one availability zone, so this tells the scheduler to place Pods only on nodes in `ap-south-1a`.

```bash
kubectl apply -f pg-results-pv.yaml
kubectl get pv pg-results-pv
```

On a recent EKS cluster the output looks like this; your age column will differ.

```plaintext
persistentvolume/pg-results-pv created
NAME            CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS      CLAIM   STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pg-results-pv   50Gi       RWO            Retain           Available           manual-ebs     <unset>                          6s
```

#### An NFS PV for shared files

The same startup kept generated PDF report cards on an NFS server so several Pods could write them at once. NFS supports many writers, so this PV uses `ReadWriteMany`.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: reports-nfs-pv
spec:
  capacity:
    storage: 200Gi
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual-nfs
  mountOptions:
    - nfsvers=4.1
  nfs:
    server: 10.0.5.20
    path: /exports/reports
```

*A static NFS PV. Every node that runs a Pod using it needs the NFS client installed.*

---

## 5. Access Modes and What Each Backend Supports

Access modes are about nodes, not Pods. `ReadWriteOnce` means one node can mount the volume read write, and several Pods on that same node can still share it. Only `ReadWriteOncePod`, stable since Kubernetes 1.29 and supported only by CSI volumes, restricts it to a single Pod.

| Mode | Short form | Meaning | Typical backends |
|---|---|---|---|
| ReadWriteOnce | RWO | Read write by one node | AWS EBS, Azure Disk, GCP Persistent Disk |
| ReadOnlyMany | ROX | Read only by many nodes | NFS, CephFS, some cloud disks in read only mode |
| ReadWriteMany | RWX | Read write by many nodes | NFS, Amazon EFS, Azure Files, CephFS |
| ReadWriteOncePod | RWOP | Read write by exactly one Pod | CSI drivers such as the EBS CSI driver |

A PV can list several modes, but a volume is mounted with only one mode at a time. Asking for RWX on an EBS backed PV will never work, because the disk itself can attach to only one instance (EBS Multi Attach exists only for io1 and io2 block devices and needs a cluster aware filesystem).

---

## 6. Reclaim Policy and the PV Lifecycle

A PV moves through a small set of phases, and `kubectl get pv` shows the current one in the STATUS column.

![A top to bottom flow. Available, created with no claim yet, leads to Bound, highlighted in yellow, where claimRef points to a PVC. Bound leads to Released, the PVC was deleted but the data is kept. From Released two arrows branch out: Retain, shown in black, where an admin checks and reuses the volume, and Delete, shown in grey, where the PV and the disk are removed.](../images/kubernetes-persistent-volume-pv/1796028692684-377325652.png)

*What happens after Released depends entirely on the reclaim policy.*

- **Retain:** the PV becomes Released and the disk with all its data stays. It is not offered to a new claim until an admin acts.
- **Delete:** the PV object and the underlying disk are both deleted. This is the default for dynamically provisioned volumes.
- **Recycle:** deprecated. It used to wipe the files with `rm -rf`; use dynamic provisioning instead.

A Released PV still carries the old `claimRef`, which is why a new claim does not bind to it. After checking the data, an admin can make it Available again by removing that field, or change the policy on any PV with a patch.

```bash
kubectl patch pv pg-results-pv --type json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl patch pv reports-nfs-pv -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
```

```plaintext
persistentvolume/pg-results-pv patched
persistentvolume/reports-nfs-pv patched
```

> 💡 **Why Retain for databases**
> 
> With Delete, one careless `kubectl delete pvc` or a deleted namespace also deletes the cloud disk, and there is no undo. With Retain, the same mistake leaves a Released PV and an untouched disk you can bind again in minutes. The cost is that someone must clean up old volumes by hand.

> **Note**
> 
> A PV in use is protected by the `kubernetes.io/pv-protection` finalizer. If you delete it while it is bound, it waits in Terminating until the claim is gone, so a running database does not lose its disk mid write.

---

## 7. Charvi's Fix, Step by Step

After restoring the 1 AM backup, Charvi moved PostgreSQL onto a real PV the same week.

1. **Create the disk:** a 50 GiB gp3 EBS volume in `ap-south-1a`, encrypted, tagged with the team and service name.
2. **Describe it:** apply the `pg-results-pv` manifest with `Retain` and zone node affinity.
3. **Claim it:** create a PVC in the `results` namespace that names the same class and the PV directly.
4. **Mount it:** point the PostgreSQL Pod's `persistentVolumeClaim.claimName` at `pg-results-pvc`.
5. **Prove it:** drain the node on purpose and watch the Pod start on another node in the same zone with all its rows.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pg-results-pvc
  namespace: results
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: manual-ebs
  volumeName: pg-results-pv
  resources:
    requests:
      storage: 50Gi
```

*The claim that binds to Charvi's PV. The next topic covers claims in full.*

```bash
kubectl describe pv pg-results-pv | head -12
```

Right after the claim binds, the top of the describe output looks like this.

```plaintext
Name:            pg-results-pv
Labels:          app=pg-results
Annotations:     pv.kubernetes.io/bound-by-controller: yes
Finalizers:      [kubernetes.io/pv-protection]
StorageClass:    manual-ebs
Status:          Bound
Claim:           results/pg-results-pvc
Reclaim Policy:  Retain
Access Modes:    RWO
VolumeMode:      Filesystem
Capacity:        50Gi
Node Affinity:
```

During the next node group upgrade a month later, the PostgreSQL Pod moved twice. Each time the EBS volume detached from the old node and attached to the new one in about a minute, and not a single test result was lost.

---

## 8. Common Myths

**✅ Pros**

- Reality: the PV object only points to storage; the data lives on the disk or share it names.
- Reality: access modes are about nodes, so several Pods on one node can share an RWO volume.
- Reality: with Retain the disk survives a deleted claim and can be bound again.
- Reality: a PV is cluster scoped, while the claim that uses it is namespaced.

**❌ Cons**

- Myth: Kubernetes stores the data inside the PV object in etcd.
- Myth: ReadWriteOnce means only one Pod can ever use the volume.
- Myth: deleting a PVC always destroys the data.
- Myth: every namespace has its own set of PVs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using hostPath for app data | Data stays behind when the Pod moves nodes | Use a PV backed by network storage |
| Leaving Delete on a database PV | Deleting the claim deletes the cloud disk | Patch critical PVs to Retain |
| Forgetting nodeAffinity on zonal disks | Pod is scheduled in a zone where the disk cannot attach | Pin the PV to the disk's zone |
| Mismatched storageClassName | The claim stays Pending forever | Use the same class name on PV and PVC |
| Expecting a Released PV to rebind | New claim waits while the old claimRef blocks it | Check the data, then remove spec.claimRef |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a PV and how is it different from a volume in a Pod spec? | Cluster scoped object, independent life, points to external storage |
| PV versus PVC? | Supply versus demand, admin versus developer, one to one binding |
| Explain the access modes. | RWO, ROX, RWX, RWOP, node based, backend support |
| What do Retain and Delete do? | Released phase, disk kept or removed, Recycle deprecated |
| Why is a PV stuck in Released? | Old claimRef, remove it after checking the data |

#### A weak answer and a strong one

> A PV is a volume in Kubernetes that stores data so it is not lost.

> A PV is a cluster scoped object that represents real storage, such as an EBS volume or an NFS export, with a size, access modes and a reclaim policy. Pods never use it directly; a namespaced PVC binds to it one to one. For databases I set Retain, because then deleting the claim leaves the disk intact. We once lost data to hostPath during a node upgrade, and moving to an EBS backed PV with zone affinity fixed it.

The strong answer covers the object, the binding, a policy choice with a reason and a real incident.

---

## 11. Try This Today

You can practise PVs for free on your laptop with kind or minikube in about 15 minutes.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: lab-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: lab
  hostPath:
    path: /tmp/lab-pv
    type: DirectoryOrCreate
```

*A hostPath PV is fine for a single node lab, never for production.*

- **Create a cluster:** `kind create cluster --name storage-lab`.
- **Apply the PV:** save the YAML above as `lab-pv.yaml`, run `kubectl apply -f lab-pv.yaml` and check that it shows *Available*.
- **Bind it:** create a PVC with `storageClassName: lab` and 1Gi, then watch the PV turn *Bound*.
- **Release it:** delete the PVC and confirm the PV becomes *Released*, then remove its claimRef and watch it return to *Available*.

---

## 12. Key Takeaways

- A PV is a cluster scoped object that describes real storage outside any node or Pod.
- Pods use PVs only through PVCs, and each PV binds to exactly one claim.
- Access modes are per node; check what your backend really supports.
- Retain keeps the disk after the claim is gone; Delete removes it; Recycle is deprecated.
- Zonal disks like EBS need node affinity so Pods land where the disk can attach.
- Next up is **Persistent Volume Claim (PVC)**, which shows how apps request storage, how binding is decided and how to debug a claim stuck in Pending.
