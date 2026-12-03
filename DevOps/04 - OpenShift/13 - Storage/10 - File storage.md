# File storage

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-file-storage

Ira was the only DevOps engineer at an edtech company in Noida that ran online exams for coaching institutes. The course service let teachers upload question papers and students upload answer sheets as PDFs. It ran as a single pod on OpenShift 4.16 on AWS with a 100 GiB gp3 volume mounted at `/uploads`, and for a year that was fine.

Then came board exam week, with 60,000 students expected over five days. Ira scaled the Deployment from 1 to 6 replicas the night before. Two new pods started on the same node as the old one. The other three sat in `ContainerCreating` with a Multi-Attach error, because a ReadWriteOnce disk can only be attached to one node. To get something working, a colleague switched the volume to `emptyDir`. By 10 AM teachers were calling: 1,400 answer sheets uploaded to one pod could not be opened from the others, and a pod restart wiped 300 of them. What the service needed was one folder that every pod on every node could see. That is file storage.

![Map of this topic. A black header node labelled File storage points to six parts. What file storage is, one folder for many pods. How pods share it, NFS mounts on each node. EFS on OpenShift, the operator, the class and an RWX PVC. Permissions, UIDs and access points. Ira's exam week, six pods and one folder. And interview questions, what they really ask.](../images/openshift-file-storage/1796025020038-96897927.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What File Storage Actually Is

> 💡 **In one line**
> 
> File storage is a shared filesystem served over the network, usually with NFS or a similar protocol, that many pods on many nodes can mount and read and write at the same time, which OpenShift exposes as ReadWriteMany (RWX) volumes.

With block storage, a node gets a raw disk and builds its own filesystem on it. With file storage, the filesystem already lives on a server, and nodes only mount a folder from it. The server keeps track of files, directories, permissions and locks, so it can safely accept writes from many clients at once.

You have probably used file storage without thinking about it: a shared drive at office, a NAS at home, or a Windows file share. In OpenShift the common choices are Amazon EFS, Azure Files, Google Cloud Filestore, CephFS from OpenShift Data Foundation, and plain NFS servers in a data centre.

> If two pods on two different nodes must see the same file at the same moment, you need file storage.

---

## 2. How Shared Files Reach Many Pods

![How file storage is shared, top to bottom. At the top, in black, is the shared file system, such as EFS, CephFS or an NFS server. It feeds two worker nodes, highlighted in yellow, each holding an NFS mount over port 2049. Worker node 1 serves pods on node 1 that see /uploads. Worker node 2 serves pods on node 2 that see the same /uploads.](../images/openshift-file-storage/1796025021035-283920562.png)

*Each node mounts the same remote folder, and every pod on it sees the same files.*

When a pod with an RWX PVC lands on a node, the CSI node plugin mounts the remote share on that node, then bind mounts it into the pod, the same stage and publish steps you saw in the CSI topic. There is no attach step and no single owner node. A second node simply mounts the same share. NFS uses TCP port **2049**, so the network path from every worker to the file server must allow it.

| Point | Block storage | File storage |
|---|---|---|
| Who owns the filesystem | The node that attached the disk | The file server |
| Access modes | ReadWriteOnce, ReadWriteOncePod | ReadWriteMany, ReadOnlyMany, ReadWriteOnce |
| Zones | Pinned to one zone | EFS and CephFS can serve every zone |
| Latency | Lowest | Higher, every operation crosses the network |
| Good for | Databases, queues | Uploads, shared content, build caches, ML datasets |

---

## 3. File Storage Options on OpenShift

| Option | CSI provisioner | How you get it |
|---|---|---|
| Amazon EFS | efs.csi.aws.com | AWS EFS CSI Driver Operator from OperatorHub |
| Azure Files | file.csi.azure.com | Installed by default on OpenShift on Azure and ARO |
| Google Cloud Filestore | filestore.csi.storage.gke.io | GCP Filestore CSI Driver Operator from OperatorHub |
| OpenShift Data Foundation CephFS | openshift-storage.cephfs.csi.ceph.com | ODF operator; class ocs-storagecluster-cephfs |
| Existing NFS server | No provisioner needed | Static PersistentVolumes that point at the export |

A static NFS PV is the oldest and simplest pattern, common in data centres that already run a NetApp or Linux NFS server. An administrator creates the PV by hand, and a PVC with a matching size and access mode binds to it.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: exam-uploads-nfs
spec:
  capacity:
    storage: 500Gi
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  mountOptions:
    - nfsvers=4.1
    - hard
  nfs:
    server: 10.20.0.15
    path: /exports/exam-uploads
```

*`hard` makes clients retry instead of returning errors when the server is briefly unreachable, which protects data during a short network blip.*

---

## 4. Setting Up EFS on OpenShift

Ira's cluster ran on AWS, so EFS was the natural choice. These are the steps, in order.

1. **Create the file system:** make an EFS file system in the same VPC, with a mount target in every availability zone the workers use.
2. **Open the network:** allow inbound TCP 2049 on the mount target security group from the worker node security group.
3. **Install the operator:** install the AWS EFS CSI Driver Operator from OperatorHub into `openshift-cluster-csi-drivers`. On clusters that use AWS STS, give it an IAM role as the OpenShift docs describe.
4. **Turn on the driver:** create the ClusterCSIDriver shown below.
5. **Create a StorageClass:** point it at the file system ID with access point provisioning.
6. **Use it:** create an RWX PVC and mount it in the Deployment.

```yaml
apiVersion: operator.openshift.io/v1
kind: ClusterCSIDriver
metadata:
  name: efs.csi.aws.com
spec:
  managementState: Managed
---
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: efs-sc
provisioner: efs.csi.aws.com
parameters:
  provisioningMode: efs-ap
  fileSystemId: fs-0a1b2c3d4e5f67890
  directoryPerms: "700"
  gidRangeStart: "1000"
  gidRangeEnd: "2000"
  basePath: /dynamic_provisioning
reclaimPolicy: Delete
volumeBindingMode: Immediate
```

*`efs-ap` creates one EFS access point per PVC under `basePath`, each with its own directory and a GID from the range.*

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: course-uploads
  namespace: exams
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: efs-sc
  resources:
    requests:
      storage: 100Gi
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: course-service
  namespace: exams
spec:
  replicas: 6
  selector:
    matchLabels:
      app: course-service
  template:
    metadata:
      labels:
        app: course-service
    spec:
      containers:
        - name: app
          image: quay.io/example/course-service:2.4.1
          volumeMounts:
            - name: uploads
              mountPath: /uploads
      volumes:
        - name: uploads
          persistentVolumeClaim:
            claimName: course-uploads
```

*EFS grows on its own, so the 100Gi request is required by Kubernetes but does not limit the file system.*

```bash
oc get pvc course-uploads -n exams
oc get pods -n exams -o wide -l app=course-service
```

```plaintext
NAME             STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
course-uploads   Bound    pvc-5e8a1c3f-27d4-4b9e-8f61-0c2d3a4b5e6f   100Gi      RWX            efs-sc         4m

NAME                              READY   STATUS    RESTARTS   AGE   NODE
course-service-7c9d8b6f5d-2kxzq   1/1     Running   0          3m    ip-10-0-14-77.ap-south-1.compute.internal
course-service-7c9d8b6f5d-8vtnm   1/1     Running   0          3m    ip-10-0-45-12.ap-south-1.compute.internal
course-service-7c9d8b6f5d-c4hjw   1/1     Running   0          3m    ip-10-0-61-24.ap-south-1.compute.internal
course-service-7c9d8b6f5d-hq2ld   1/1     Running   0          3m    ip-10-0-14-77.ap-south-1.compute.internal
course-service-7c9d8b6f5d-p9wrf   1/1     Running   0          3m    ip-10-0-45-12.ap-south-1.compute.internal
course-service-7c9d8b6f5d-x5mbs   1/1     Running   0          3m    ip-10-0-61-24.ap-south-1.compute.internal
```

This is from an OpenShift 4.16 cluster on AWS; names and ages will differ. All six pods run on three nodes in three zones, all reading and writing the same folder.

---

## 5. Permissions: The Part That Bites

OpenShift runs containers with a random high UID from the namespace's range, such as 1000680000, under the restricted-v2 SCC. A shared NFS folder owned by root with mode 755 will refuse that user's writes with `Permission denied`. This is the most common reason a file storage setup works in a quick test as root and fails in OpenShift.

- **EFS access points:** each access point forces every file operation to run as a fixed POSIX user and group. With `efs-ap` the pod's random UID does not matter, because EFS treats it as the access point's identity.
- **Plain NFS exports:** give the export directory a group and write permission for that group, then have pods run with that GID as a supplemental group. Under restricted-v2 the GID must fall inside the namespace's supplemental group range, or you need an SCC that allows it.
- **Root squash:** most NFS servers map remote root to an unprivileged user, so even a root container cannot change ownership on the share. That is a safety feature; plan permissions on the server side.

```bash
oc exec deploy/course-service -n exams -- sh -c 'id; df -h /uploads; ls -ln /uploads | head -3'
```

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
Filesystem      Size  Used Avail Use% Mounted on
127.0.0.1:/     8.0E   12G  8.0E   1% /uploads
total 8
drwxr-xr-x. 2 1001 1001 6144 Nov 29 09:12 answer-sheets
drwxr-xr-x. 2 1001 1001 6144 Nov 29 09:12 question-papers
```

The pod runs as a random UID, yet the files belong to UID and GID 1001, the identity the access point assigned. The mount source shows `127.0.0.1` because the EFS driver encrypts traffic in transit through a local TLS tunnel, and the size shows 8.0E because EFS has no fixed size.

---

## 6. When File Storage Is the Wrong Choice

Shared access has a cost. Every open, write and lock crosses the network to the file server, and the server has to keep many clients consistent. That is fine for documents, images and build artefacts. It is painful for a database doing thousands of tiny writes a second, and some databases warn against running on NFS at all.

![Decision flow for choosing file storage, top to bottom. The first question, in yellow, asks whether many pods need the same files. If no, choose block storage, ReadWriteOnce with the lowest latency. If yes, a second yellow question asks whether the work is mostly small random writes, like a database. If yes, rethink the design and use a real database or an object store, shown in grey. If no, choose file storage, ReadWriteMany with EFS or CephFS, shown in black.](../images/openshift-file-storage/1796025021913-662413594.png)

*Use file storage for sharing, not as a faster disk.*

> **Note**
> 
> EFS also has throughput modes. Elastic throughput scales with demand and is the usual choice for spiky workloads like exam week; check the AWS console for the current modes and pricing before you choose.

---

## 7. Ira's Exam Week, Replayed Properly

With the EFS class in place, the night before the next exam looked very different. Ira created the RWX PVC, copied the existing 12 GB of PDFs from the old gp3 volume using a one off pod that mounted both claims, switched the Deployment to the new claim and scaled to six replicas. All six pods started on three nodes in under two minutes.

> 💡 **What changed**
> 
> The app code did not change. Replacing a single node disk and a throwaway emptyDir with one shared folder meant any pod could serve any upload. Across five exam days the service handled 2.1 lakh uploads with zero missing files, and a pod restart no longer meant lost work.

---

## 8. Common Myths

**✅ Pros**

- Reality: file storage is for sharing; for raw speed a block volume usually wins.
- Reality: on EFS the PVC size is a required placeholder and does not cap the file system.
- Reality: permissions must work for OpenShift's random UIDs, not for root.
- Reality: emptyDir lives and dies with the pod, so it can never hold shared uploads.

**❌ Cons**

- Myth: RWX volumes are just faster disks you can share.
- Myth: a 100Gi PVC on EFS stops at 100 GiB.
- Myth: if it works as root in a test pod, it will work in production.
- Myth: emptyDir is fine for uploads as long as the pod is healthy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling a Deployment on an RWO volume | Pods on other nodes hit Multi-Attach and never start | Use an RWX class for shared files |
| Forgetting port 2049 in the security group | Mounts time out and pods hang in ContainerCreating | Allow TCP 2049 from the worker nodes to the mount targets |
| Missing an EFS mount target in one zone | Pods in that zone cannot mount | Create a mount target in every zone with workers |
| Root owned NFS export with mode 755 | Permission denied for the random UID | Use access points or a shared group with write permission |
| Running a busy database on NFS | High latency and locking trouble under load | Put databases on block storage |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is file storage and when do you use it? | Shared filesystem over NFS, RWX, many pods on many nodes |
| RWO vs RWX? | One node vs many nodes, block vs file, why databases prefer RWO |
| How do you give OpenShift pods shared storage on AWS? | EFS CSI Driver Operator, ClusterCSIDriver, efs-ap StorageClass, port 2049 |
| Why does a pod get Permission denied on an NFS share? | Random UID under restricted-v2, root squash, access points or group permissions |
| Is emptyDir shared storage? | No, it is per pod and deleted with the pod |

#### A weak answer and a strong one

> For shared storage we use NFS with ReadWriteMany.

> File storage is a network filesystem many nodes mount at once, so it backs RWX volumes. On OpenShift on AWS I install the AWS EFS CSI Driver Operator, create a ClusterCSIDriver and an efs-ap StorageClass, and open TCP 2049 from the workers. Access points also solve the random UID permission problem. During an exam week I moved an upload service from an RWO volume to EFS and scaled it to six pods across three zones with no lost files.

The strong answer covers the mechanism, the OpenShift setup, the permission catch and a real result.

---

## 11. Try This Today

Try shared storage for free on OpenShift Local, whose hostpath class works on a single node, or with an NFS server on any Linux VM.

- **Set up NFS:** on an Ubuntu VM run `sudo apt install nfs-kernel-server`, export a folder in `/etc/exports` and run `sudo exportfs -ra`.
- **Create a static PV:** adapt the NFS PV above with your VM's IP and path, then create an RWX PVC that binds to it.
- **Share it:** run a Deployment with three replicas mounting the PVC, write a file from one pod with `oc exec` and read it from another.
- **Break it on purpose:** set the export folder to root owned 755 and watch the write fail, then fix it with a group and supplemental GID.

---

## 12. Key Takeaways

- File storage is a shared filesystem on a server that many nodes mount at once, giving RWX volumes.
- On OpenShift the main options are EFS, Azure Files, Filestore, ODF CephFS and static NFS PVs.
- EFS needs the operator, a ClusterCSIDriver, an efs-ap StorageClass, mount targets in every zone and port 2049.
- Permissions must work for OpenShift's random UIDs; access points and shared groups solve it.
- Use file storage for shared content, not for busy databases.
- Next up is **Object storage**, which covers S3 style buckets for backups, media and logs that apps reach over HTTP instead of a mount.
