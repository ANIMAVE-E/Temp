# Access Modes

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-access-modes

Aadhya was the site reliability engineer at an edtech company in Hyderabad. Every year on board exam result day, students upload scanned mark sheets to apply for rechecking. The upload API ran as a single pod on Amazon EKS, saving files to a 200 GiB EBS volume mounted at `/srv/uploads`. It had worked fine for two years.

This year traffic hit 9,000 requests a minute by 10:15 AM. Aadhya ran `kubectl scale deployment upload-api --replicas=4` and waited for relief. It never came. Three new pods sat in ContainerCreating for 25 minutes, the one old pod kept timing out, and about 18,000 uploads failed before lunch. The events all said the same thing: *Multi-Attach error*. The volume was ReadWriteOnce, and Aadhya learned that day what that word "once" really means.

![Map of this topic. A black header node reads Access Modes and points to six parts. The four modes, RWO, ROX, RWX and RWOP. Multi-Attach error, why pods get stuck. Node versus pod, what once really means. Shared storage, RWX with EFS. Storage support, which disk allows what. Interview questions, what they really ask.](../images/kubernetes-access-modes/1796028906127-446694139.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Access Modes Are

> 💡 **In one line**
> 
> An access mode is the part of a PersistentVolume or PersistentVolumeClaim that says how the volume may be mounted: by one node, by many nodes, read only or read write, or by exactly one pod.

Every PVC lists one or more access modes in `spec.accessModes`. Kubernetes uses them in two places. First, to **match** a claim with a volume that supports those modes. Second, to **decide where pods can run**, because a disk that only one node can attach puts limits on scheduling.

The modes describe what the storage backend can physically do. A block disk like EBS is plugged into one virtual machine at a time, a bit like a USB drive. A network file system like EFS is more like a shared folder on the office network that many machines can open together. Access modes simply write that difference down in YAML.

---

## 2. The Four Modes and What Once Really Means

| Mode | Short form | Who can mount it | Typical use |
|---|---|---|---|
| ReadWriteOnce | RWO | Read write by pods on a single node | Databases, most block disks |
| ReadOnlyMany | ROX | Read only by pods on many nodes | Shared reference data, models |
| ReadWriteMany | RWX | Read write by pods on many nodes | Shared uploads, CMS media, legacy apps |
| ReadWriteOncePod | RWOP | Read write by a single pod in the whole cluster | Databases that must never have two writers |

The big surprise for beginners is that **ReadWriteOnce is per node, not per pod**. If two pods using the same RWO claim land on the same node, both can mount it and both can write. That can corrupt a database that expects to be the only writer. **ReadWriteOncePod**, stable since Kubernetes 1.29 and supported only for CSI volumes, closes that gap by allowing just one pod across the entire cluster.

> **Note**
> 
> A volume is mounted with only one access mode at a time, even if its PV lists several. A PV offering both RWO and ROX is used either way, never both at once.

---

## 3. How Kubernetes Uses Access Modes

Access modes are mostly a *matching and scheduling* rule, not a lock on the files. A claim binds only to a PV whose modes include every mode the claim asks for. With dynamic provisioning, the CSI driver must support the requested mode or provisioning fails.

Once a volume is mounted, Kubernetes does not stop writes on a ROX volume by itself. If you want a truly read only mount, set `readOnly: true` in the pod spec. Picking a mode is a design decision, and this flow is how Aadhya now makes it.

![Decision flow for picking an access mode, top to bottom. First yellow question: many nodes must write? If yes, ReadWriteMany, for example EFS, Azure Files or NFS. If no, the next question: many nodes only read? If yes, ReadOnlyMany for shared read only data. If no, the last question: exactly one pod allowed? If yes, ReadWriteOncePod, one pod in the cluster. If no, ReadWriteOnce, one node at a time. All four answers are black boxes.](../images/kubernetes-access-modes/1796028907705-166686766.png)

*Start from who needs to write, not from which disk you already have.*

---

## 4. Which Storage Supports Which Mode

Your choice of access mode is limited by the storage behind the StorageClass. This is the reference table to keep handy; check your driver's documentation for edge cases such as shared or multi attach disks.

| Storage (CSI driver) | Modes you will normally use | Notes |
|---|---|---|
| Amazon EBS (ebs.csi.aws.com) | RWO, RWOP | Zonal block disk, one node at a time |
| Amazon EFS (efs.csi.aws.com) | RWX, ROX, RWO | Regional NFS, many nodes and zones |
| Azure Disk (disk.csi.azure.com) | RWO, RWOP | Block disk, one node at a time |
| Azure Files (file.csi.azure.com) | RWX, ROX, RWO | SMB or NFS file shares |
| GCP Persistent Disk (pd.csi.storage.gke.io) | RWO, ROX, RWOP | ROX means many nodes mount read only |
| GCP Filestore (filestore.csi.storage.gke.io) | RWX, ROX, RWO | Managed NFS |
| OpenShift Data Foundation CephFS | RWX, RWO | Shared file system for many pods |
| local path or hostPath | RWO | Tied to one node's disk |

---

## 5. The Multi-Attach Error, Step by Step

Here is exactly what went wrong on result day. The new pods were scheduled to other nodes, because the first node had no spare CPU. An EBS volume can be attached to only one EC2 instance, so the attach request from the second node was refused.

![Multi-Attach failure in two rows. Top row: Pod 1 on node A in ap-south-2a, then the EBS volume attached to node A only, then a yellow box saying the mode is RWO, one node only. Bottom row: Pod 2 on node B wants the same volume, then a yellow box saying the attach is refused by the attach detach controller, then a black result box saying Multi-Attach error, the pod stuck in ContainerCreating.](../images/kubernetes-access-modes/1796028909771-437124158.png)

*RWO block storage plus pods on different nodes ends in a Multi-Attach error.*

```bash
kubectl get pods -n media -o wide
kubectl describe pod upload-api-7c9d8b6f5-qm2vz -n media | sed -n '/Events/,$p'
```

On the EKS cluster in the Hyderabad region (ap-south-2) the output looked like this; pod names and ages will differ.

```plaintext
NAME                          READY   STATUS              RESTARTS   AGE   IP            NODE
upload-api-7c9d8b6f5-8hk4d    1/1     Running             0          41d   10.0.12.37    ip-10-0-12-90.ap-south-2.compute.internal
upload-api-7c9d8b6f5-qm2vz    0/1     ContainerCreating   0          24m   <none>        ip-10-0-14-11.ap-south-2.compute.internal
upload-api-7c9d8b6f5-t9xrc    0/1     ContainerCreating   0          24m   <none>        ip-10-0-14-11.ap-south-2.compute.internal
upload-api-7c9d8b6f5-wd6pl    0/1     ContainerCreating   0          24m   <none>        ip-10-0-15-58.ap-south-2.compute.internal

Events:
  Type     Reason              Age   From                     Message
  ----     ------              ----  ----                     -------
  Normal   Scheduled           24m   default-scheduler        Successfully assigned media/upload-api-7c9d8b6f5-qm2vz to ip-10-0-14-11.ap-south-2.compute.internal
  Warning  FailedAttachVolume  24m   attachdetach-controller  Multi-Attach error for volume "pvc-9b2e4c1d-77a0-4f6e-b1c3-5e8d2a6f0c44" Volume is already used by pod(s) upload-api-7c9d8b6f5-8hk4d
  Warning  FailedMount         2m    kubelet                  Unable to attach or mount volumes: unmounted volumes=[uploads], unattached volumes=[uploads]: timed out waiting for the condition
```

The same trap catches rolling updates. With a RWO volume and the default RollingUpdate strategy, the new pod can be scheduled to another node while the old pod still holds the disk. Use `strategy: Recreate` for single replica Deployments with RWO storage, or a StatefulSet.

---

## 6. Hands On: Shared Uploads with ReadWriteMany

Files that many replicas must write need storage that supports RWX. On AWS that means Amazon EFS through the EFS CSI driver. This is the manifest Aadhya applied after the incident.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: efs-shared
provisioner: efs.csi.aws.com
parameters:
  provisioningMode: efs-ap
  fileSystemId: fs-0123456789abcdef0
  directoryPerms: "700"
reclaimPolicy: Delete
volumeBindingMode: Immediate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads-shared
  namespace: media
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: efs-shared
  resources:
    requests:
      storage: 100Gi
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: upload-api
  namespace: media
spec:
  replicas: 4
  selector:
    matchLabels:
      app: upload-api
  template:
    metadata:
      labels:
        app: upload-api
    spec:
      containers:
        - name: api
          image: ghcr.io/example/upload-api:2.3.1
          volumeMounts:
            - name: uploads
              mountPath: /srv/uploads
      volumes:
        - name: uploads
          persistentVolumeClaim:
            claimName: uploads-shared
```

*upload-shared.yaml. Each PVC gets its own EFS access point. EFS does not enforce the 100Gi size, but the field is required.*

- **provisioningMode: efs-ap:** the driver creates an EFS access point per PVC inside an existing file system.
- **fileSystemId:** the EFS file system you created once, with mount targets in every zone your nodes use.
- **accessModes: ReadWriteMany:** lets all four replicas on any node mount and write at the same time.

```bash
kubectl apply -f upload-shared.yaml
kubectl get pvc uploads-shared -n media
kubectl get pods -n media -l app=upload-api -o wide
```

```plaintext
storageclass.storage.k8s.io/efs-shared created
persistentvolumeclaim/uploads-shared created
deployment.apps/upload-api configured

NAME             STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
uploads-shared   Bound    pvc-3d8a51f0-2c4b-4e9a-8f17-6b0e9c2d7a15   100Gi      RWX            efs-shared     <unset>                 9s

NAME                          READY   STATUS    RESTARTS   AGE   IP            NODE
upload-api-5f6c9d8b7-2lqzm    1/1     Running   0          38s   10.0.12.41    ip-10-0-12-90.ap-south-2.compute.internal
upload-api-5f6c9d8b7-8vnwp    1/1     Running   0          38s   10.0.14.23    ip-10-0-14-11.ap-south-2.compute.internal
upload-api-5f6c9d8b7-kc7tj    1/1     Running   0          38s   10.0.14.29    ip-10-0-14-11.ap-south-2.compute.internal
upload-api-5f6c9d8b7-x4hdr    1/1     Running   0          38s   10.0.15.62    ip-10-0-15-58.ap-south-2.compute.internal
```

> **Note**
> 
> RWX file storage is slower per operation than a local block disk. For user uploads, object storage such as Amazon S3 is often the better long term home; RWX is the quick, safe fix when the app expects a folder.

---

## 7. Locking a Database with RWOP and Read Only Mounts

#### One writer, guaranteed

The results database had the opposite risk. Two Postgres pods on the same node could both mount its RWO disk. Aadhya switched its claim to RWOP.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: results-db
  namespace: exams
spec:
  accessModes:
    - ReadWriteOncePod
  storageClassName: gp3
  resources:
    requests:
      storage: 50Gi
```

*results-db-pvc.yaml. Access modes on an existing PVC cannot be edited, so this means a new claim and a data copy.*

If a second pod tries to use this claim, the scheduler refuses to place it. The event on the second pod reads like this on Kubernetes 1.31:

```plaintext
Warning  FailedScheduling  6s  default-scheduler  0/3 nodes are available: 3 node has pod using PersistentVolumeClaim with the same name and ReadWriteOncePod access mode. preemption: 0/3 nodes are available: 3 No preemption victims found for incoming pod.
```

#### Read only, for real

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: report-reader
  namespace: media
spec:
  containers:
    - name: reader
      image: busybox:1.36
      command: ["sh", "-c", "ls /data && sleep 3600"]
      volumeMounts:
        - name: archive
          mountPath: /data
          readOnly: true
  volumes:
    - name: archive
      persistentVolumeClaim:
        claimName: question-bank
        readOnly: true
```

*readOnly: true is what actually stops writes. The ROX mode alone only describes the volume.*

---

## 8. Aadhya's Result Day, Fixed Properly

Before the next result season, Aadhya ran through a short plan with the team.

1. **List every claim and its mode:** `kubectl get pvc -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name,MODES:.spec.accessModes,CLASS:.spec.storageClassName`.
2. **Ask who writes:** mark each workload as one writer, many readers or many writers.
3. **Move shared folders to RWX:** install the EFS CSI driver and move uploads to the efs-shared class.
4. **Protect databases with RWOP:** recreate database claims as ReadWriteOncePod and copy data in a maintenance window.
5. **Fix rollout strategy:** set `Recreate` on any remaining single replica Deployment with RWO storage.
6. **Load test:** scale upload-api to 12 replicas on a Saturday and watch every pod reach Running.

> 💡 **What changed**
> 
> Aadhya stopped treating a volume as "a disk" and started asking who writes to it and from where. The storage itself was never broken. The mode simply did not match how the app was being scaled.

On the next result day traffic peaked at 11,000 requests a minute. The upload API scaled from 4 to 12 pods across three nodes in under two minutes, and not a single Multi-Attach error appeared.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RWO is per node, so two pods on one node can both write.
- Reality: access modes mostly guide binding and scheduling; readOnly: true is what blocks writes.
- Reality: RWX needs storage built for sharing, such as EFS, Azure Files, Filestore or NFS.
- Reality: access modes on an existing PVC are immutable; plan for a new claim.

**❌ Cons**

- Myth: ReadWriteOnce means exactly one pod.
- Myth: a ROX volume can never be written to, whatever you do.
- Myth: any disk becomes shareable if you write ReadWriteMany in the PVC.
- Myth: you can edit the access mode of a live claim later.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling a Deployment that uses a RWO block disk | New pods on other nodes hit Multi-Attach errors | Use RWX storage, object storage or a StatefulSet with one claim per pod |
| Asking EBS for ReadWriteMany | Provisioning fails and the PVC stays Pending | Use EFS for shared access |
| RollingUpdate with a single RWO volume | New pod waits for the old one to release the disk | Use strategy Recreate |
| Trusting RWO to protect a database | Two pods on one node write together | Use ReadWriteOncePod |
| Relying on ROX to block writes | The app still writes if mounted read write | Set readOnly: true in the pod |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain the four access modes | RWO per node, ROX many readers, RWX many writers, RWOP one pod, short forms |
| Can two pods share a RWO volume? | Yes if on the same node; no across nodes; RWOP blocks both |
| What causes a Multi-Attach error? | RWO block disk already attached to another node, often after scaling or a rolling update |
| How would you share files between replicas on AWS? | EFS CSI with RWX, or better, object storage like S3 |
| Do access modes enforce read only? | No, they guide binding; set readOnly true in the pod spec |

#### A weak answer and a strong one

> ReadWriteOnce means only one pod can use the volume, and ReadWriteMany means many pods can use it.

> RWO means one node can mount the volume read write, so pods on the same node can share it but a pod on another node gets a Multi-Attach error. RWX needs shared storage like EFS, ROX is many nodes reading, and RWOP, stable since 1.29 for CSI volumes, allows exactly one pod in the cluster. I use RWOP for databases and RWX or S3 for shared uploads.

The strong answer fixes the per node detail that interviewers look for and ties each mode to a real storage choice.

---

## 11. Try This Today

This takes about 15 minutes on a free kind cluster on your laptop.

- **Create a cluster:** run `kind create cluster --name modes-lab`.
- **Prove RWO is per node:** create a 1Gi RWO PVC and a Deployment with 2 replicas that mounts it. Both pods run on the single node and both can write to the same file.
- **Watch RWX fail:** create a PVC with `ReadWriteMany` on the default `standard` class, then run `kubectl describe pvc` and read the ProvisioningFailed event from the local path provisioner.
- **Try readOnly:** mount the RWO claim in a third pod with `readOnly: true` and confirm that `touch /data/x` fails with a read only file system error.
- **Clean up:** run `kind delete cluster --name modes-lab`.

---

## 12. Key Takeaways

- Access modes say how a volume may be mounted: RWO, ROX, RWX or RWOP.
- ReadWriteOnce is per node, not per pod; ReadWriteOncePod is the true single writer mode.
- Block disks like EBS and Azure Disk are RWO; shared writes need file storage such as EFS or Azure Files.
- Multi-Attach errors come from RWO disks requested on a second node, often after scaling or rolling updates.
- Access modes guide binding and scheduling; readOnly: true is what actually blocks writes.
- Next up is **Reclaim Policies**, which explains what happens to the disk and its data when a PVC is deleted.
