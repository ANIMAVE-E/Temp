# Block storage

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-block-storage

Arnav ran the platform team at a lending startup in Bengaluru. The loan ledger was a PostgreSQL database on OpenShift 4.16 on AWS, and someone had put its data on a shared NFS export from an old file server because that was what the first PVC example used. With 40,000 loan applications a day, it mostly worked.

Then month end arrived. The interest calculation batch, which used to take 50 minutes, ran for 3 hours and 10 minutes. The p99 query latency on the customer app jumped from 20 ms to 180 ms, and the collections team in Hyderabad could not load borrower pages. The CPU on the database pod sat at 30%. The database was not thinking hard; it was waiting for its disk. Arnav needed to understand what kind of storage a database actually wants, and the answer is block storage.

![Map of this topic. A black header node labelled Block storage points to six parts. What block storage is, a raw disk for one node. Block vs file vs object, pick by access pattern. Options on OpenShift, EBS, ODF RBD and LVMS. Speed and zones, IOPS, latency and topology. Arnav's slow database, the NFS to gp3 move. And interview questions, what they really ask.](../images/openshift-block-storage/1796024768591-140977534.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Block Storage Actually Is

> 💡 **In one line**
> 
> Block storage gives a node a raw disk made of fixed size blocks, which the node formats with its own filesystem (or hands to the app as a raw device), so only one node normally uses it at a time and it gives the lowest latency for databases and other heavy writers.

When you plug a new SSD into a laptop, the operating system sees an empty device. It has no folders, just numbered blocks. You format it with a filesystem like ext4 or xfs and then you see files. Cloud block storage works the same way, except the disk arrives over the network: Amazon EBS, Azure Disk, Google Persistent Disk, a VMware virtual disk or a Ceph RBD image.

Because the node itself owns the filesystem, two nodes cannot safely mount the same block volume read write with a normal filesystem. That is why block volumes in OpenShift are almost always `ReadWriteOnce`: one node at a time. In return you get fast, consistent small reads and writes, which is exactly what databases, message queues and search indexes need.

> Block storage is a disk. File storage is a shared folder. Object storage is a bucket you talk to over HTTP.

---

## 2. Block vs File vs Object

The next two topics cover file and object storage in depth. For now, this table shows where block fits.

| Point | Block | File | Object |
|---|---|---|---|
| What the pod sees | A disk or a mounted folder backed by it | A shared folder over NFS or CephFS | Nothing mounted; the app calls an S3 API |
| Usual access mode | ReadWriteOnce | ReadWriteMany | Not a PVC at all, mostly |
| Latency | Lowest, often under a millisecond to a few | Higher, network file protocol in the path | Highest, every call is an HTTP request |
| Best for | Databases, Kafka, Elasticsearch, etcd | Shared uploads, CMS content, legacy apps | Backups, images, logs, data lakes |
| OpenShift examples | gp3-csi, ocs-storagecluster-ceph-rbd, lvms-vg1 | EFS CSI, ocs-storagecluster-cephfs | S3, ODF Multicloud Object Gateway |

---

## 3. How a Block Volume Reaches a Pod

![Path of a block volume from top to bottom. The backend volume, such as an EBS disk, a Ceph RBD image or a SAN LUN, shown in black, is attached and becomes a device on the node, /dev/nvme1n1, highlighted in yellow. From the device the flow splits into two paths. Filesystem mode formats it with xfs or ext4 and mounts it, so the pod sees a folder such as /var/lib/pgsql/data. Block mode adds no filesystem, so the pod sees a device such as /dev/xvda through volumeDevices.](../images/openshift-block-storage/1796024769305-454460304.png)

*The same attached disk can reach a pod as a folder or as a raw device.*

The CSI driver creates the disk, attaches it to the node, and the node sees a new device. On AWS Nitro instances, EBS volumes appear as NVMe devices like `/dev/nvme1n1`. From there OpenShift has two options set by the PVC's `volumeMode`:

- **Filesystem (the default):** the node plugin formats the device on first use and mounts it. The pod gets a normal directory. This is what PostgreSQL, MySQL and MongoDB images expect.
- **Block:** the device is passed into the container untouched. The app writes to it directly. Some databases, storage software and virtual machines in OpenShift Virtualization use this to skip a filesystem layer.

---

## 4. Block Storage Options on OpenShift

| Option | CSI provisioner | Where it fits |
|---|---|---|
| Amazon EBS (gp3, io2) | ebs.csi.aws.com | OpenShift and ROSA on AWS; gp3-csi is the default class |
| Azure Disk | disk.csi.azure.com | OpenShift and ARO on Azure |
| Google Persistent Disk | pd.csi.storage.gke.io | OpenShift on Google Cloud |
| vSphere virtual disks | csi.vsphere.vmware.com | On premises VMware clusters |
| OpenShift Data Foundation RBD | openshift-storage.rbd.csi.ceph.com | Ceph based block storage inside the cluster |
| LVM Storage (LVMS) | topolvm.io | Local disks on single node and edge clusters |

On an OpenShift 4.16 cluster on AWS, the storage classes look like this. Your ages will differ.

```bash
oc get storageclass
```

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   301d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   301d
```

---

## 5. Filesystem Mode and Raw Block Mode

#### A normal database volume

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ledger-data
  namespace: lending
spec:
  accessModes:
    - ReadWriteOncePod
  volumeMode: Filesystem
  storageClassName: gp3-db
  resources:
    requests:
      storage: 200Gi
```

*`ReadWriteOncePod` goes one step further than ReadWriteOnce: only a single pod in the whole cluster may use the volume, which protects a database from two copies starting at once.*

#### A raw block volume

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: raw-disk
  namespace: lending
spec:
  accessModes:
    - ReadWriteOnce
  volumeMode: Block
  storageClassName: gp3-csi
  resources:
    requests:
      storage: 50Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: raw-test
  namespace: lending
spec:
  containers:
    - name: tools
      image: registry.access.redhat.com/ubi9/ubi:latest
      command: ["sleep", "infinity"]
      volumeDevices:
        - name: disk
          devicePath: /dev/xvda
  volumes:
    - name: disk
      persistentVolumeClaim:
        claimName: raw-disk
```

*With `volumeMode: Block` the pod uses `volumeDevices` and a `devicePath` instead of `volumeMounts` and a `mountPath`.*

> **Note**
> 
> Check the device permissions inside the container before you rely on Block mode. Depending on the driver and the SCC, the app user may not be able to open the device without extra setup. Use Block mode only when the software is built for it.

---

## 6. Speed and Zones: The Two Things That Bite

#### IOPS, throughput and latency

A block volume has three numbers that matter. **IOPS** is how many read or write operations per second it can do. **Throughput** is how many megabytes per second it can move. **Latency** is how long one operation takes. Databases doing many small random writes care most about IOPS and latency. On AWS, gp3 starts at a baseline of 3,000 IOPS and 125 MiB/s whatever the size, and you can pay for more. io2 is for workloads that need very high IOPS and steady latency.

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
  csi.storage.k8s.io/fstype: xfs
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*A database class: double the baseline IOPS, xfs as the filesystem, and Retain so deleting the PVC never deletes the ledger disk.*

#### Block volumes live in one zone

An EBS disk exists in a single availability zone and can only attach to an instance in that same zone. The CSI driver records this as node affinity on the PV. `WaitForFirstConsumer` makes OpenShift schedule the pod first and then create the disk in that pod's zone.

![Zone flow for a block volume in two rows. Top row: the pod is scheduled first onto a node in ap-south-1a. Then the disk is created there because of WaitForFirstConsumer, highlighted in yellow. The PV is pinned to that zone with node affinity for ap-south-1a, also yellow. Bottom row: when the pod restarts later, only nodes in ap-south-1a qualify. It runs again only if a node in ap-south-1a has room, shown in black.](../images/openshift-block-storage/1796024769922-313001394.png)

*Once created, a block volume ties its pod to one zone for life.*

If every 1a node is full or drained, the pod stays Pending with an event like this:

```plaintext
Warning  FailedScheduling  0/6 nodes are available: 2 Insufficient memory, 4 node(s) had volume node affinity conflict.
```

The fix is capacity in that zone, for example a MachineSet per zone with enough room, not a different StorageClass.

---

## 7. Arnav's Database, Replayed Properly

Here is how Arnav moved the ledger off NFS in one planned window on a Sunday morning.

1. **Measure first:** run `fio` in a test pod on the NFS PVC and on a gp3 PVC to get real numbers, not opinions.
2. **Create the class:** apply the `gp3-db` StorageClass above with 6,000 IOPS, xfs and Retain.
3. **Create the new volume:** a 200 GiB `ReadWriteOncePod` PVC using that class.
4. **Copy the data:** take a `pg_dump` of the ledger and restore it into a new PostgreSQL pod on the gp3 volume, then compare row counts.
5. **Switch over:** point the app's Service at the new pod, keep the NFS copy read only for a week.
6. **Plan growth:** the class allows expansion, so the disk can grow online later with one patch.

```bash
fio --name=randrw --filename=/data/fio.test --size=2G --rw=randrw --bs=4k --iodepth=32 --ioengine=libaio --direct=1 --runtime=60 --time_based --group_reporting
```

*4 KiB random reads and writes with direct I/O, close to what a busy database does.*

```plaintext
randrw: (groupid=0, jobs=1): err= 0: pid=58: Sun Nov 29 06:12:41 2026
  read: IOPS=2998, BW=11.7MiB/s (12.3MB/s)(703MiB/60008msec)
    clat (usec): min=612, max=14311, avg=5302.25, stdev=811.40
  write: IOPS=3001, BW=11.7MiB/s (12.3MB/s)(704MiB/60008msec)
    clat (usec): min=698, max=15127, avg=5361.63, stdev=830.18
```

That output is from the gp3 volume with 6,000 provisioned IOPS, split evenly between reads and writes. With 32 requests in flight, each one took about 5 ms because the test was pushing the volume right up to its 6,000 IOPS limit. The NFS export managed about 900 IOPS with latency above 35 ms in the same test. Later, when the ledger crossed 180 GiB, growing it took one command:

```bash
oc patch pvc ledger-data -n lending -p '{"spec":{"resources":{"requests":{"storage":"300Gi"}}}}'
oc get pvc ledger-data -n lending
```

```plaintext
NAME          STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
ledger-data   Bound    pvc-2c9e41d7-8a3b-4f5e-b6c1-7d0e9f8a2b34   300Gi      RWOP           gp3-db         41d
```

> 💡 **What changed**
> 
> The database code did not change at all. Giving PostgreSQL a disk of its own instead of a shared network folder brought the month end batch back to 46 minutes and p99 latency back under 20 ms. Choosing the right kind of storage was the fix.

---

## 8. Common Myths

**✅ Pros**

- Reality: block volumes are ReadWriteOnce for a reason; a normal filesystem cannot be shared safely.
- Reality: on gp3, IOPS and throughput are set separately, so a small disk can still be fast.
- Reality: pods using a block volume are tied to the zone where the disk was created.
- Reality: most apps want Filesystem mode; raw Block mode is for software built for it.

**❌ Cons**

- Myth: you can mount one EBS volume on three pods on three nodes to share data.
- Myth: you must buy a huge disk to get good performance.
- Myth: a StatefulSet pod can move to any node in any zone after a restart.
- Myth: raw Block mode is always faster, so every database should use it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting a database on NFS | High latency and locking problems under load | Use a block class such as gp3-csi or ODF RBD |
| Using Immediate binding on a zonal disk | Disk is created in a zone with no room for the pod | Use WaitForFirstConsumer |
| Leaving reclaimPolicy as Delete for critical data | Deleting the PVC deletes the disk and the data | Use Retain for important databases and take snapshots |
| Requesting ReadWriteMany on a block class | PVC stays Pending because the driver cannot offer it | Use file storage for shared access |
| Only one zone has spare capacity | Pods stay Pending with volume node affinity conflict | Keep capacity in every zone that holds volumes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is block storage? | Raw device, node owns the filesystem, usually ReadWriteOnce, lowest latency |
| When would you choose block over file? | Databases and heavy writers vs shared content across pods |
| Filesystem vs Block volumeMode? | Formatted and mounted vs raw device through volumeDevices |
| Why does WaitForFirstConsumer matter? | Zonal disks must be created where the pod is scheduled |
| How do you size a gp3 volume? | Capacity, IOPS and throughput set separately; measure with fio |

#### A weak answer and a strong one

> Block storage is fast storage, so we use it for databases.

> Block storage hands a node a raw disk, so the node owns the filesystem and the volume is usually ReadWriteOnce. On OpenShift on AWS that means EBS through the CSI driver, with WaitForFirstConsumer so the disk lands in the pod's zone. I moved a PostgreSQL ledger from NFS to a gp3 class with 6,000 IOPS and Retain, measured with fio first, and the month end batch went from over three hours to 46 minutes.

The strong answer explains the mechanism, names the zone catch and backs it up with numbers from real work.

---

## 11. Try This Today

You can try this for free in about 30 minutes on OpenShift Local or the Developer Sandbox for Red Hat OpenShift.

- **Create a PVC:** apply a 1 GiB ReadWriteOnce PVC with the default StorageClass and check `oc get pvc`.
- **Mount it:** run a UBI pod that mounts it at `/data`, then `oc exec` into it and run `df -h /data`.
- **Test speed:** install fio in a test pod if your image allows it, or write a 500 MB file with `dd if=/dev/zero of=/data/t bs=1M count=500 oflag=direct` and note the speed.
- **Try ReadWriteMany:** request RWX on the same class and read the PVC events to see why it fails or what it falls back to.

---

## 12. Key Takeaways

- Block storage gives a node a raw disk; the node formats it, so it is usually ReadWriteOnce.
- It has the lowest latency and suits databases, queues and search indexes.
- volumeMode Filesystem mounts a folder; volumeMode Block passes the raw device to the pod.
- IOPS, throughput and latency decide speed; on gp3 they are set apart from size.
- Zonal disks tie pods to one zone, so use WaitForFirstConsumer and keep capacity in every zone.
- Next up is **File storage**, which covers shared ReadWriteMany volumes like EFS and CephFS for apps that need the same files on many pods.
