# Cloud storage

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-storage

Charvi was the only platform engineer at an edtech company in Pune. The company ran its learning app on ROSA, Red Hat OpenShift Service on AWS, in the Mumbai region `ap-south-1`, with worker nodes spread across three availability zones. A new feature was going live on a Sunday at 7 PM: teachers could upload recorded classes, and an upload service with 6 replicas would write the videos to a shared folder before a worker turned them into lessons.

The developers wrote one PersistentVolumeClaim of 500 GB using the default StorageClass and pointed all 6 pods at it. At 7:05 PM, one pod was running and five were stuck. Two showed *Multi-Attach error*, and three could not even be scheduled because of a *volume node affinity conflict*. By 9 PM, 2,300 teachers had seen a spinning upload button, and support had 140 angry tickets. The cluster was fine. The storage choice was wrong, because a cloud disk is not a shared folder. This topic is about picking the right kind of cloud storage for OpenShift, and wiring it in properly.

![Map of this topic. A black header node labelled Cloud storage points to six parts. What it means, CSI drivers to cloud disks. Block, file, object, one of each per cloud. Default StorageClasses, gp3-csi and managed-csi. Shared files, EFS, Azure Files and Filestore. Charvi's launch night, gp3, EFS and S3. And interview questions, what they really ask.](../images/openshift-cloud-storage/1796028125107-659182515.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Storage Means on OpenShift

> 💡 **In one line**
> 
> Cloud storage on OpenShift means your PersistentVolumeClaims are fulfilled by the cloud provider's own disks, file shares and buckets, through CSI drivers that OpenShift installs and manages, so a YAML request turns into a real EBS volume, Azure Disk or Persistent Disk within seconds.

On bare metal, someone has to give OpenShift a storage system. On AWS, Azure and Google Cloud, the cloud already has one. The installer and the **Cluster Storage Operator** set up a **CSI driver** (Container Storage Interface) for the cloud's block disks, create a default StorageClass, and keep the driver updated with the cluster. Managed services like ROSA, ARO and OpenShift Dedicated work the same way.

Your job is not to install disks. Your job is to know which kind of storage each workload needs, which StorageClass gives it, and what the cloud does underneath when a pod moves, a zone fails or a volume fills up.

---

## 2. Block, File and Object: One of Each per Cloud

Every big cloud offers the same three kinds of storage. Only the names change.

| Kind | AWS | Azure | Google Cloud | Access mode on OpenShift |
|---|---|---|---|---|
| Block (one node) | Amazon EBS | Azure Disk | Persistent Disk, Hyperdisk | ReadWriteOnce |
| File (many nodes) | Amazon EFS | Azure Files | Filestore | ReadWriteMany |
| Object (HTTP API) | Amazon S3 | Azure Blob Storage | Cloud Storage | Not a PVC; apps use an SDK |

Block storage is a raw disk attached to one node at a time. It is fast and cheap per GB, and it belongs to one availability zone. File storage is a managed NFS or SMB share that many nodes in many zones can mount together. Object storage is not mounted at all; apps read and write whole objects over HTTPS.

![Decision diagram. A black node asks what does the data need. Three white branches follow: one pod writes fast, such as a database, queue or cache; many pods share files, such as uploads, reports and configs; big blobs over HTTP, such as videos, backups and images. Each leads to a yellow answer: block storage with EBS, Azure Disk or Persistent Disk; file storage with EFS, Azure Files or Filestore; object storage with S3, Blob or Cloud Storage.](../images/openshift-cloud-storage/1796028126917-528461664.png)

*Ask how the data is used before you write the PVC.*

---

## 3. How a PVC Becomes a Cloud Disk

When a pod asks for storage, a short chain of components does the work. Knowing the chain tells you where to look when a PVC sits in Pending.

![Flow in two rows. Top row: a PVC is created for 100Gi ReadWriteOnce, it names the gp3-csi StorageClass whose provisioner is ebs.csi.aws.com, and the CSI controller, highlighted in yellow, calls the cloud API. Bottom row: the cloud disk is created in the pod's zone, also yellow, it is attached to the node and shows up as /dev/nvme1n1, and finally the pod mounts it at /var/lib/pgsql/data, shown in black.](../images/openshift-cloud-storage/1796028126087-567090719.png)

*The CSI controller talks to the cloud; the node plugin formats and mounts the disk.*

1. **PVC:** the app asks for a size, an access mode and optionally a StorageClass.
2. **StorageClass:** names the provisioner, for example `ebs.csi.aws.com`, plus disk type and encryption settings.
3. **Wait for the pod:** default cloud classes use `WaitForFirstConsumer`, so nothing is created until the scheduler picks a node.
4. **CSI controller:** calls the cloud API to create the disk in that node's zone and attach it.
5. **CSI node plugin:** on the node, formats the device with xfs or ext4 the first time and mounts it into the pod.

---

## 4. Default StorageClasses on AWS, Azure and Google Cloud

Start every new cluster by looking at what you already have. On a ROSA cluster running OpenShift 4.18 the output looks like this; your ages will differ.

```bash
oc get storageclass
oc get clustercsidriver
```

*The first command lists StorageClasses. The second lists CSI drivers managed by the Cluster Storage Operator.*

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   41d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   41d
NAME              AGE
ebs.csi.aws.com   41d
```

| Cloud | Usual default class | Provisioner | Snapshot class |
|---|---|---|---|
| AWS (ROSA, self managed) | gp3-csi | ebs.csi.aws.com | csi-aws-vsc |
| Azure (ARO, self managed) | managed-csi | disk.csi.azure.com | csi-azuredisk-vsc |
| Google Cloud (OSD, self managed) | standard-csi | pd.csi.storage.gke.io | csi-gce-pd-vsc |

Azure clusters usually also have `azurefile-csi` for shared files, and Google Cloud clusters have `ssd-csi` for faster Persistent Disk. Class names can change between versions, so always trust `oc get storageclass` over a blog post.

#### A faster gp3 class for databases

A gp3 volume gives a baseline of 3,000 IOPS and 125 MiB/s whatever its size. You can buy more without buying more GB by setting parameters in your own class.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-db
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  iops: "6000"
  throughput: "250"
  encrypted: "true"
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*Parameter values are strings, so numbers need quotes. Without `kmsKeyId`, encryption uses the account's default EBS key.*

---

## 5. Shared Files with EFS, Azure Files and Filestore

Block disks are ReadWriteOnce. Six pods across three zones can never share one EBS volume. When pods truly need the same folder, use the cloud's file service.

- **AWS:** install the **AWS EFS CSI Driver Operator** from OperatorHub, create a ClusterCSIDriver for `efs.csi.aws.com`, then a StorageClass that points at your EFS file system. On STS clusters such as ROSA, the driver also needs an IAM role.
- **Azure:** the `azurefile-csi` class (provisioner `file.csi.azure.com`) gives ReadWriteMany shares backed by an Azure storage account.
- **Google Cloud:** install the **GCP Filestore CSI Driver Operator**. Filestore instances have a large minimum size, so plan the cost first.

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
  basePath: /dynamic
reclaimPolicy: Delete
volumeBindingMode: Immediate
```

*With `efs-ap`, each PVC gets its own EFS access point and directory under `/dynamic` on one shared file system.*

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: upload-scratch
  namespace: learning
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: efs-sc
  resources:
    requests:
      storage: 50Gi
```

*EFS does not enforce the requested size; you pay for what you store. The number is still required.*

> **Note**
> 
> EFS is reached over NFS on TCP port 2049. The EFS mount targets need a security group that allows 2049 from the worker nodes, with one mount target in each zone your workers use. A missing rule shows up as pods stuck in ContainerCreating with a mount timeout.

---

## 6. Zones, Snapshots and Growing a Volume

An EBS volume lives in one zone. Once a PV is created in `ap-south-1a`, it carries node affinity for that zone, and any pod using it can only run on nodes in 1a. If 1a has no spare capacity, the pod stays Pending. That is the *volume node affinity conflict* Charvi saw. Spread a StatefulSet across zones with one volume per replica, not one volume shared by all.

#### Take a snapshot before risky changes

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: postgres-before-upgrade
  namespace: learning
spec:
  volumeSnapshotClassName: csi-aws-vsc
  source:
    persistentVolumeClaimName: postgres-data
```

*On AWS this becomes an EBS snapshot. A new PVC can restore from it using `dataSource`.*

#### Grow a volume without downtime

```bash
oc patch pvc postgres-data -n learning --type merge -p '{"spec":{"resources":{"requests":{"storage":"200Gi"}}}}'
oc get pvc postgres-data -n learning
```

*Works because the class has `allowVolumeExpansion: true`. Volumes can grow but never shrink.*

```plaintext
persistentvolumeclaim/postgres-data patched
NAME            STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
postgres-data   Bound    pvc-7d2e91c4-5b3a-4f0e-9c1d-2a8b6e4f1c03   200Gi      RWO            gp3-db         63d
```

AWS allows one modification per EBS volume roughly every six hours, so a second resize the same afternoon will wait. Size with some headroom instead of growing in tiny steps.

---

## 7. Object Storage and the Image Registry

OpenShift already uses object storage on cloud installs. On AWS, the installer creates an S3 bucket for the internal image registry. On Azure it uses a Blob container, and on Google Cloud a Cloud Storage bucket.

```bash
oc get configs.imageregistry.operator.openshift.io cluster -o jsonpath='{.spec.storage}{"\n"}'
```

*Shows where the internal registry keeps image layers.*

```plaintext
{"managementState":"Managed","s3":{"bucket":"rosa-prod-x7k2p-image-registry-ap-south-1-qwhcmbtpeorksfyv","encrypt":true,"region":"ap-south-1","virtualHostedStyle":false}}
```

For your own apps, large files such as videos, PDFs and backups belong in object storage, not in a PVC. Buckets have no zone limit, no fixed size and no attach step. The app talks to S3 with an SDK, and on STS clusters it gets short lived AWS credentials through its service account instead of stored keys. If you run OpenShift Data Foundation, an `ObjectBucketClaim` gives apps an S3 compatible bucket in the same YAML style as a PVC.

---

## 8. Charvi's Launch, Replayed Properly

On Monday morning Charvi split the one big PVC into three storage choices, each matched to how the data was used.

1. **Videos go to S3:** the upload service streams each file straight to a bucket using a pre signed URL, so 500 GB of video never touches a PVC.
2. **Shared scratch on EFS:** the 6 upload pods and the worker share a 50Gi `efs-sc` claim for thumbnails and partial chunks.
3. **Database on gp3:** the lessons PostgreSQL keeps its own `gp3-db` volume with 6,000 IOPS.
4. **Safety:** a nightly VolumeSnapshot of the database volume, and an S3 lifecycle rule that moves raw uploads to a cheaper storage class after 30 days.
5. **Cleanup:** `oc get pv | grep Released` found 23 old volumes left from a Retain class, worth about ₹31,000 a month, which Charvi deleted after checking each owner.

> 💡 **What changed**
> 
> The cluster, the code and the cloud account were the same. What changed was matching each kind of data to the right kind of storage: one writer gets block, many writers get file, and big blobs go to object storage.

The relaunch on Wednesday handled 3,400 uploads in the first hour with all 6 pods running, spread across all three zones.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: block disks are ReadWriteOnce and stay in one zone; shared access needs file storage.
- Reality: the default class suits general use, but databases often need tuned IOPS.
- Reality: with a Delete policy, deleting the PVC deletes the cloud disk and its data.
- Reality: large media belongs in object storage, which has no size or zone limit.

**❌ Cons**

- Myth: any cloud volume can be mounted by any number of pods.
- Myth: the default StorageClass is always the right choice.
- Myth: deleting a PVC leaves the cloud disk safely in place.
- Myth: a big PVC is the easiest place for user uploads.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one EBS PVC across replicas | Multi-Attach errors and Pending pods | Use EFS or Azure Files for shared data |
| Using Immediate binding for block disks | Disk lands in a zone with no room for the pod | Keep WaitForFirstConsumer for block classes |
| Retain policy with no cleanup | Released volumes keep billing every month | Review Released PVs and delete with care |
| No snapshot before an upgrade | A bad migration has no quick way back | Take a VolumeSnapshot first |
| Forgetting port 2049 for EFS | Mounts time out, pods stuck in ContainerCreating | Allow NFS from worker security groups |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a PVC get a cloud disk? | StorageClass, CSI controller, cloud API, attach, node plugin mount |
| Why WaitForFirstConsumer? | Block disks are zonal, so create the disk where the pod lands |
| How do you give 6 pods one folder on ROSA? | EFS CSI Driver Operator, ReadWriteMany, security group on 2049 |
| Where does the image registry store data on AWS? | An S3 bucket created by the installer |
| How do you back up a PV? | VolumeSnapshot with the cloud snapshot class, restore with dataSource |

#### A weak answer and a strong one

> I would create a bigger PVC and mount it in all the pods so they can share the files.

> Block volumes like EBS are ReadWriteOnce and zonal, so six replicas across three zones cannot share one. I would use EFS through the EFS CSI Driver Operator with a ReadWriteMany claim for shared files, keep the database on its own gp3 volume, and send large media straight to S3. I did exactly this when an upload launch failed with Multi-Attach errors.

The strong answer explains why the first idea fails, picks a storage type per workload and ties it to a real incident.

---

## 11. Try This Today

You can practise most of this for free, without a cloud cluster.

- **Local cluster:** install OpenShift Local (CRC) or use the free Developer Sandbox, and run `oc get storageclass` to see what storage it offers.
- **Claim and grow:** create a 1Gi PVC and a pod that writes to it, then patch the claim to 2Gi if the class allows expansion.
- **Watch binding:** note whether the class uses `Immediate` or `WaitForFirstConsumer`, and watch the PVC status before and after the pod starts.
- **Read the registry:** on any cloud cluster you can access, run the image registry storage command from section 7 and find the bucket in the console.

---

## 12. Key Takeaways

- OpenShift on AWS, Azure and Google Cloud gets block storage through CSI drivers managed by the Cluster Storage Operator.
- gp3-csi, managed-csi and standard-csi are the usual defaults; check `oc get storageclass` on your cluster.
- Block disks are ReadWriteOnce and zonal; shared folders need EFS, Azure Files or Filestore.
- Large files and backups belong in S3, Blob or Cloud Storage, accessed by the app with an SDK.
- Snapshots, expansion and reclaim policies decide how safe and how costly your volumes are.
- Next up is **Cloud networking**, which explains how VPCs, subnets and private links shape the way an OpenShift cluster on the cloud talks to the world.
