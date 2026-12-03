# Storage optimization

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-storage-optimization

Aadhya was a DevOps engineer at a logistics SaaS company in Hyderabad. The platform ran on Red Hat OpenShift Service on AWS (ROSA), and two stateful workloads mattered more than anything else. A PostgreSQL database held 40,000 delivery orders a day, and a document service stored proof of delivery photos uploaded by drivers from their phones.

Both were in trouble. Every night at 2 AM a route planning job read the day's orders and wrote optimised routes, and it had to finish before trucks left at 6 AM. It used to take 70 minutes. Now it took 3 hours 10 minutes, and on two mornings it missed the deadline, so 600 drivers waited in depots. Separately, whenever a node was upgraded, the document service pod took 17 minutes to start again, and drivers' uploads failed the whole time.

The database pod had spare CPU and memory. The document service had done nothing wrong. Both problems lived in the storage layer, and neither showed up as an error anywhere.

![Map of this topic. At the top is Storage optimization in a black box. Below it six parts in a dashed box: what sets disk speed, the class, the volume and the node. Measuring it with PromQL and fio. A tuned StorageClass with IOPS and throughput. Slow pod starts from fsGroup and SELinux. The right storage per job, block, file or scratch. And interview questions, what they really ask.](../images/openshift-storage-optimization/1796029228730-685731852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Storage Optimization Means on OpenShift

> 💡 **In one line**
> 
> Storage optimization on OpenShift means giving each workload the right kind of volume with enough IOPS and throughput, finding which limit it actually hits, and removing slow steps such as ownership changes that run every time a volume is mounted.

An OpenShift pod never talks to a disk directly. It asks for a **PersistentVolumeClaim**, a **StorageClass** decides what kind of volume a CSI driver creates, the volume is attached to a node, and the kubelet mounts it into the pod. Each of those steps has its own limits, and the slowest one sets the speed your app sees.

- **IOPS:** input and output operations per second. Databases doing small random reads and writes care most about this.
- **Throughput:** megabytes per second. Large sequential reads, backups and reports care most about this.
- **Latency:** how long a single operation takes. Network block storage is slower per operation than a local NVMe drive.

---

## 2. What Decides How Fast a Volume Is

![Chain from top to bottom. A yellow StorageClass sets type, IOPS and throughput. The white AWS EBS CSI driver creates the volume. The yellow EBS gp3 volume caps at 3000 IOPS by default. The white worker node has its own instance EBS bandwidth limit. At the bottom in black, the pod's I/O speed, where the lowest cap wins.](../images/openshift-storage-optimization/1796029229387-390872212.png)

*The pod gets the smallest of all these limits, not the biggest.*

On ROSA and other OpenShift clusters on AWS, the default StorageClass is `gp3-csi`. It creates gp3 EBS volumes with the gp3 baseline: 3,000 IOPS and 125 MiB/s, whatever the volume size. A 500 GiB database volume gets exactly the same speed as a 20 GiB one unless you ask for more.

| Storage option | Access | Good for | Watch out for |
|---|---|---|---|
| EBS gp3 (gp3-csi) | ReadWriteOnce block | Most databases and queues | Baseline 3,000 IOPS and 125 MiB/s unless raised |
| EBS io2 | ReadWriteOnce block | Databases needing high, steady IOPS | Costs much more per IOPS |
| Amazon EFS | ReadWriteMany file | Shared files across pods and zones | Slow for many small files and metadata |
| ODF Ceph RBD | ReadWriteOnce block | Databases on ODF clusters | Speed depends on the Ceph nodes and network |
| ODF CephFS | ReadWriteMany file | Shared content on ODF clusters | Metadata heavy apps need care |
| LVM Storage on local NVMe | ReadWriteOnce block | Lowest latency on bare metal or single node | Data lives on one node only |

---

## 3. Measuring Before Changing Anything

Aadhya opened **Observe, Metrics** in the OpenShift web console during the 2 AM job and ran this PromQL query for the database node's EBS device.

```plaintext
sum by (device) (
  rate(node_disk_reads_completed_total{instance="ip-10-0-142-37.ap-south-1.compute.internal"}[5m])
+ rate(node_disk_writes_completed_total{instance="ip-10-0-142-37.ap-south-1.compute.internal"}[5m])
)
```

*Total read and write operations per second for each disk on that node.*

The graph for the database volume was a flat line at about 3,000 for two hours. A flat line at a round number is almost always a cap, not the app's real demand. To be sure, Aadhya ran fio in a test pod with a fresh gp3-csi volume mounted at `/data`, with a mix close to the database's pattern.

```bash
fio --name=dbmix --directory=/data --rw=randrw --rwmixread=70 --bs=8k --size=4G --numjobs=4 --iodepth=32 --ioengine=libaio --direct=1 --runtime=60 --time_based --group_reporting
```

*8 KiB random reads and writes, 70% reads, bypassing the page cache with direct I/O.*

The summary lines from that run looked like this; your numbers will differ.

```plaintext
  read: IOPS=2093, BW=16.4MiB/s (17.1MB/s)(982MiB/60002msec)
  write: IOPS=899, BW=7194KiB/s (7366kB/s)(421MiB/60002msec)
```

2,093 plus 899 is 2,992. The volume was delivering exactly what it was provisioned for. The fix was the volume, not the database settings.

> **Note**
> 
> Never run fio write tests against a volume that holds real data. Use a new test PVC and delete it afterwards.

---

## 4. A StorageClass Tuned for the Workload

Aadhya created a separate class for databases instead of changing the default one that every team used.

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
allowVolumeExpansion: true
volumeBindingMode: WaitForFirstConsumer
```

- **iops and throughput:** provisioned performance for gp3, independent of size. AWS sets ratio limits between size, IOPS and throughput, so check them for very small volumes.
- **WaitForFirstConsumer:** creates the volume only after the pod is scheduled, so it lands in the same availability zone as the pod.
- **Retain:** keeps the EBS volume if someone deletes the PVC by mistake, which matters for a database.

StorageClass parameters only apply when a volume is created. For the existing database volume, Aadhya found its EBS volume ID and changed it in place with Elastic Volumes, which needs no downtime.

```bash
oc get pvc data-orders-db-0 -n orders -o jsonpath='{.spec.volumeName}{"\n"}'
oc get pv pvc-5b1e0c3a-8f2d-4a6e-9c71-2d4f8e0b6a13 -o jsonpath='{.spec.csi.volumeHandle}{"\n"}'
aws ec2 modify-volume --volume-id vol-0a3f9c2b7d41e6f58 --iops 6000 --throughput 250
```

```plaintext
pvc-5b1e0c3a-8f2d-4a6e-9c71-2d4f8e0b6a13
vol-0a3f9c2b7d41e6f58
```

The first two commands print the lines above, and the AWS CLI then returns a JSON description of the modification. The extra 3,000 IOPS and 125 MiB/s cost roughly ₹2,000 a month, a small price next to 600 waiting drivers. Also check the node: small EC2 instance types have their own EBS bandwidth limit, and a fast volume on a small node still hits that ceiling.

---

## 5. Why Some Pods Take Minutes to Start

The document service problem was different. The pod's events showed it scheduled quickly and then sat in `ContainerCreating` for 15 minutes. The kubelet log on the node explained why.

```bash
oc adm node-logs ip-10-0-151-88.ap-south-1.compute.internal -u kubelet | grep -i 'volume ownership'
```

```plaintext
Nov 21 03:12:44 ip-10-0-151-88 kubenswrapper[2318]: W1121 03:12:44.118302    2318 volume_linux.go:49] Setting volume ownership for /var/lib/kubelet/pods/4c1f8a2e-9d3b-4e57-a1c6-7b2e0f9d5a84/volumes/kubernetes.io~csi/pvc-91d2e7f4-3a6b-4c8e-b5d0-6f1a2c9e7b33/mount and fsGroup set. If the volume has a lot of files then setting volume ownership could be slow, see https://github.com/kubernetes/kubernetes/issues/69699
```

Under the `restricted-v2` SCC, OpenShift gives every pod an `fsGroup` from the namespace's range. By default the kubelet then walks the whole volume and changes group ownership and permissions on every file, on every mount. With 3.1 million photos, that walk alone took about 15 minutes.

![Pod start flow. Top row from left to right: the pod is scheduled and its volume attached, the kubelet mounts the filesystem, then a yellow decision asks whether the root owner already matches the fsGroup. If no, or if the policy is Always, a grey recursive chown runs over 3.1 million files and takes 15 minutes. If yes, with OnRootMismatch, the kubelet skips the walk and the container starts in seconds, shown in black.](../images/openshift-storage-optimization/1796029230113-62184663.png)

*OnRootMismatch checks only the top directory and skips the walk when it already matches.*

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: pod-docs
  namespace: pod-docs
spec:
  serviceName: pod-docs
  replicas: 1
  selector:
    matchLabels:
      app: pod-docs
  template:
    metadata:
      labels:
        app: pod-docs
    spec:
      securityContext:
        fsGroupChangePolicy: OnRootMismatch
      containers:
        - name: docs
          image: registry.example.in/logistics/pod-docs:2.8.4
          volumeMounts:
            - name: data
              mountPath: /var/lib/docs
            - name: scratch
              mountPath: /tmp/thumbs
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
              ephemeral-storage: 2Gi
            limits:
              memory: 2Gi
              ephemeral-storage: 4Gi
      volumes:
        - name: scratch
          emptyDir:
            sizeLimit: 3Gi
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        storageClassName: gp3-csi
        resources:
          requests:
            storage: 800Gi
```

*The SCC still assigns the fsGroup value. The pod only changes how the kubelet applies it.*

SELinux relabeling is the second slow step for huge volumes, because CRI-O can relabel every file on mount. OpenShift documents a supported way to skip it for volumes that are already labelled, using a RuntimeClass and the `io.kubernetes.cri-o.TrySkipVolumeSELinuxLabel` annotation. Follow that guide for your version if relabeling shows up in your start times.

---

## 6. The Right Storage for Each Job

Many storage problems come from asking one kind of volume to do every job. Aadhya sorted the platform's data by how it was used.

| Data | Where it should live | Why |
|---|---|---|
| Database files | Block volume with provisioned IOPS (gp3-db) | Small random I/O needs IOPS and low latency |
| Millions of photos and PDFs | Object storage such as Amazon S3 | No file count limit, no chown or relabel walks |
| Thumbnails and temp files | emptyDir with sizeLimit | Fast node disk, deleted with the pod |
| Files shared by many pods | EFS or CephFS (ReadWriteMany) | Shared access matters more than raw speed |
| Logs | stdout, collected by cluster logging | Keeps writes off persistent volumes |

The `ephemeral-storage` requests and limits in the StatefulSet matter too. Container writes, logs and emptyDir volumes all live on the node's own disk. Without limits, one pod filling that disk can push the node into *DiskPressure* and get other pods evicted.

---

## 7. Aadhya's Platform, Fixed Properly

1. **Measured first:** PromQL showed a flat line at 3,000 IOPS, and fio on a test volume confirmed the cap.
2. **Raised the database volume:** 6,000 IOPS and 250 MiB/s with `aws ec2 modify-volume`, no downtime.
3. **Added a database class:** `gp3-db` with Retain and WaitForFirstConsumer for future databases.
4. **Stopped the ownership walk:** `fsGroupChangePolicy: OnRootMismatch` on the document service.
5. **Moved new photos to S3:** the service now writes uploads to a bucket, and old photos are migrated in batches.
6. **Limited scratch space:** ephemeral storage requests, limits and an emptyDir sizeLimit for thumbnails.

The 2 AM route planning job dropped to 58 minutes, faster than ever before, and finished on time every morning that quarter. After the next node upgrade the document service pod was Running in 40 seconds instead of 17 minutes.

> 💡 **What changed**
> 
> PostgreSQL and the document service code stayed almost the same. Aadhya found the real limit in each case, a provisioned IOPS cap and a recursive ownership walk, and fixed that limit instead of adding CPU and memory that the pods never needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a gp3 volume's speed comes from its provisioned IOPS and throughput, not its size.
- Reality: a flat line at a round number in disk metrics usually means a cap, not real demand.
- Reality: ReadWriteMany file storage trades speed for sharing, especially with many small files.
- Reality: some EBS changes such as raising IOPS work in place on a running volume.

**❌ Cons**

- Myth: a bigger gp3 volume is automatically a faster one.
- Myth: if the database is slow, it needs more CPU and memory.
- Myth: shared file storage is a safe default for every workload.
- Myth: changing a volume's performance always means copying data to a new disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing StorageClass parameters and expecting old PVCs to speed up | Existing volumes keep their old settings | Modify the existing volume or migrate to a new PVC |
| Millions of small files on a block or EFS volume | Slow mounts, slow backups, metadata bottlenecks | Use object storage for large file collections |
| Leaving fsGroupChangePolicy at its default for huge volumes | Pods take many minutes to start after every move | Set OnRootMismatch |
| Running fio write tests on production volumes | Real data gets overwritten or the app slows down | Test on a fresh PVC and delete it |
| No ephemeral storage limits | One pod fills the node disk and others are evicted | Set ephemeral-storage requests, limits and emptyDir sizeLimit |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you find a storage bottleneck? | Disk IOPS and throughput metrics, flat lines at caps, fio on a test volume |
| What limits a gp3 volume's speed? | Provisioned IOPS and throughput, baseline 3,000 and 125 MiB/s, plus instance EBS bandwidth |
| Why does WaitForFirstConsumer matter? | Volume created in the pod's zone after scheduling |
| Why would a pod sit in ContainerCreating for minutes? | Recursive fsGroup ownership change or SELinux relabel on large volumes |
| Block, file or object storage for user uploads? | Object storage for large collections, block for databases, file only when sharing is needed |

#### A weak answer and a strong one

> If storage is slow on OpenShift I would increase the size of the volume or move to a faster storage class.

> I would first check disk metrics in Observe, Metrics. A flat line at 3,000 IOPS on a gp3 volume is the default cap, and fio on a test PVC confirms it. In one case we raised the volume to 6,000 IOPS and 250 MiB/s in place with modify-volume and the nightly job went from 3 hours 10 minutes to 58 minutes. For a pod stuck in ContainerCreating with millions of files, the kubelet log showed the fsGroup ownership walk, and OnRootMismatch cut start time from 17 minutes to 40 seconds.

The strong answer shows how the limit was found, fixes the right layer and gives measured results.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing on a laptop.

- **Measure a disk:** install fio on any Linux machine or VM and run the 8 KiB random mix from section 3 against a temporary folder, then try `--bs=1M --rw=read` and compare IOPS with throughput.
- **See the ownership cost:** create 200,000 small files with `mkdir -p t && (cd t && seq -f 'f%g' 200000 | xargs touch)`, then time `sudo chgrp -R 1000 t`. That is the walk the kubelet does on every mount.
- **Explore classes:** in the free Developer Sandbox run `oc get storageclass` and note which class is the default and its volumeBindingMode.
- **Validate the YAML:** check the StorageClass and StatefulSet from this lesson with `kubeconform -strict -ignore-missing-schemas`.

---

## 12. Key Takeaways

- A pod's disk speed is the lowest of the volume's provisioned limits and the node's own bandwidth.
- gp3 volumes start at 3,000 IOPS and 125 MiB/s whatever their size; raise them in the StorageClass or in place.
- Measure with PromQL and fio on a test volume before changing anything.
- fsGroupChangePolicy: OnRootMismatch stops slow recursive ownership changes on large volumes.
- Use block for databases, object storage for large file collections and emptyDir with limits for scratch.
- Next up is **Pod troubleshooting**, which walks through reading pod status, events and logs to find out why a pod will not start or keeps restarting.
