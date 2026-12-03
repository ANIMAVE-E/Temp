# VM disks

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-disks

Samar was a DevOps engineer at an e-commerce company in Hyderabad. The order history service ran PostgreSQL 15 on a RHEL 9 VM sitting on an old KVM host in a colo rack, and the rack contract ended in six weeks. The plan was to move the VM onto the company's OpenShift cluster with OpenShift Virtualization. The VM had a 120 GB root disk image in qcow2 format and about 46 GB of order data.

The first trial went badly. Samar booted a test copy from a `containerDisk` because a blog post used one, loaded three hours of test data, then restarted the VM. Every row was gone. A week later, during a weekend sale, the data disk on the trial VM hit 96% at 2 AM and checkout history queries started failing. Samar had to learn what a VM disk on OpenShift really is, where its bytes live, and how to import, add and grow one safely.

![Map of this topic. At the top is VM disks. Below it are six parts: disks and volumes, two lists joined by one name. Volume types such as PVC, DataVolume and more. Importing images with CDI and virtctl upload. Storage choices, ReadWriteMany, Block and storage profiles. Adding and growing disks with blank disks and expansion. And interview questions, what they really ask.](../images/openshift-vm-disks/1796028477355-680927670.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VM Disk Is on OpenShift

> 💡 **In one line**
> 
> A VM disk on OpenShift Virtualization is a pair of entries in the VM spec, a `disks` entry that says how the guest sees the device and a `volumes` entry with the same name that says where the bytes come from, which for real data is almost always a PersistentVolumeClaim.

This split is the key idea. The **disk** side is hardware as the guest sees it: a disk, a CD-ROM or a LUN, on a virtio, SATA or SCSI bus, with a boot order and an optional serial number. The **volume** side is storage as Kubernetes sees it: a PVC, a DataVolume, a container image or a cloud-init blob.

![Flow from top to bottom: a disks entry named datadisk on the virtio bus is matched by name, highlighted in yellow, to a volumes entry named datadisk that comes from a DataVolume. That volume is the PVC orders-data, 50Gi on Ceph RBD, and the guest, shown in black, sees it as /dev/vdb mounted at /data.](../images/openshift-vm-disks/1796028478268-384782924.png)

*The name joins the two halves. If the names do not match, the API rejects the VM.*

> Disks are what the guest sees. Volumes are where the data lives.

---

## 2. Volume Types and When to Use Them

These are the volume sources you will meet most often.

| Volume type | Where the bytes live | Survives a restart? | Use it for |
|---|---|---|---|
| dataVolume | A PVC that CDI creates and fills | Yes | Root and data disks for real VMs |
| persistentVolumeClaim | An existing PVC you made yourself | Yes | Disks imported or restored earlier |
| containerDisk | A container image pulled to the node | No, writes are lost | Throwaway test VMs and demos |
| cloudInitNoCloud | Generated small disk with user data | Regenerated each boot | First boot setup |
| emptyDisk | Temporary file on the node | No | Scratch space |
| configMap, secret | Kubernetes objects shown as a disk | Read only copy | Passing config files into the guest |

That table explains Samar's lost data. A `containerDisk` such as `quay.io/containerdisks/fedora:41` boots from a read only image layer with writes kept on the node. When the VMI goes away, so do the writes. It is great for a quick lab and wrong for anything you care about.

> **Note**
> 
> A DataVolume is not a different kind of storage. It is a CDI object that creates a normal PVC and fills it from a source. After that, the VM just uses the PVC.

---

## 3. Importing a Disk Image With CDI

The **Containerized Data Importer** (CDI) is installed with OpenShift Virtualization. It fills PVCs from an http URL, a container registry, another PVC (a clone), a snapshot, an upload from your laptop, or a blank source. qcow2 and raw images are both accepted, compressed with gzip or xz if you like, and CDI writes them to the PVC as raw.

![Flow from top to bottom: a DataVolume with an http source and 150Gi size. The CDI controller, highlighted in yellow, creates the PVC. An importer pod downloads the qcow2 image. The image is converted to raw, also yellow, and written onto the PVC. Finally, in black, the PVC is ready with phase Succeeded and the VM can boot.](../images/openshift-vm-disks/1796028478902-940388350.png)

*CDI does the slow work in a pod, so a large import never blocks the VM spec or your terminal.*

```yaml
apiVersion: cdi.kubevirt.io/v1beta1
kind: DataVolume
metadata:
  name: orders-root
  namespace: orders
spec:
  source:
    http:
      url: https://images.internal.example.in/orders/orders-root.qcow2
  storage:
    storageClassName: ocs-storagecluster-ceph-rbd-virtualization
    accessModes:
      - ReadWriteMany
    volumeMode: Block
    resources:
      requests:
        storage: 150Gi
```

*orders-root-dv.yaml: import the old root disk from an internal web server into a 150Gi Block, ReadWriteMany PVC.*

```bash
oc apply -f orders-root-dv.yaml
oc get dv -n orders -w
```

*Watch the import. On a cluster with OpenShift Data Foundation it looks like this; times depend on your network and image size.*

```plaintext
datavolume.cdi.kubevirt.io/orders-root created
NAME          PHASE              PROGRESS   RESTARTS   AGE
orders-root   ImportScheduled    N/A        0          4s
orders-root   ImportInProgress   12.40%     0          1m
orders-root   ImportInProgress   63.85%     0          9m
orders-root   Succeeded          100.0%     0          16m
```

#### Uploading from your laptop

If the image is on a laptop or a bastion host and not on any web server, `virtctl image-upload` creates the DataVolume and streams the file through the CDI upload proxy Route.

```bash
virtctl image-upload dv orders-root -n orders \
  --size=150Gi --image-path=./orders-root.qcow2 \
  --storage-class=ocs-storagecluster-ceph-rbd-virtualization
```

*Add `--insecure` only if the cluster uses self signed certificates on its Routes.*

```plaintext
PVC orders/orders-root not found
DataVolume orders/orders-root created
Waiting for PVC orders-root upload pod to be ready...
Pod now ready
Uploading data to https://cdi-uploadproxy-openshift-cnv.apps.ocp.example.in

 120.00 GiB / 120.00 GiB [===============================================] 100.00% 18m42s

Uploading data completed successfully, waiting for processing to complete, you can hit ctrl-c without interrupting the progress
Processing completed successfully
Uploading ./orders-root.qcow2 completed successfully
```

---

## 4. Storage Choices That Matter for VMs

Three settings on the PVC decide what your VM can and cannot do later.

- **Access mode:** `ReadWriteMany` (RWX) lets two nodes attach the disk at the same time, which live migration needs. `ReadWriteOnce` (RWO) pins the VM to one node during drains.
- **Volume mode:** `Block` hands the guest a raw block device with no file system layer in between, which is usually the best choice for VMs on Ceph RBD. `Filesystem` stores a `disk.img` file on a mounted volume.
- **Storage class:** with OpenShift Data Foundation, recent versions create a class meant for VMs named `ocs-storagecluster-ceph-rbd-virtualization`. Other vendors ship their own.

When a DataVolume uses the `storage` field instead of `pvc`, CDI fills in missing access modes and volume mode from the **StorageProfile** for that storage class. You can check what CDI will pick:

```bash
oc get storageprofile ocs-storagecluster-ceph-rbd-virtualization -o jsonpath='{.status.claimPropertySets}{"\n"}'
```

```plaintext
[{"accessModes":["ReadWriteMany"],"volumeMode":"Block"},{"accessModes":["ReadWriteOnce"],"volumeMode":"Block"},{"accessModes":["ReadWriteOnce"],"volumeMode":"Filesystem"}]
```

The first entry is the default, so a DataVolume on this class with no access mode becomes RWX Block, exactly what a migratable VM needs.

---

## 5. Bus Types and How the Guest Sees Disks

| Setting | Options | What it means in practice |
|---|---|---|
| Device type | disk, cdrom, lun | lun passes SCSI commands through for clustered apps |
| Bus | virtio, sata, scsi | virtio is fastest; Linux shows it as /dev/vda, /dev/vdb |
| bootOrder | 1, 2, 3... | Which disk the firmware tries first |
| serial | Short text like ORDERSDATA01 | Shows up under /dev/disk/by-id so the guest can identify the disk |

RHEL, Fedora and other modern Linux guests include virtio drivers. Windows does not, so Windows installs either use SATA at first or attach the VirtIO drivers from the `virtio-win` image that OpenShift Virtualization provides, then switch to virtio.

---

## 6. Adding a Data Disk

Samar kept the order data on its own disk, separate from the root disk, so it could be grown, snapshotted and moved on its own schedule. Here is the final VM.

```yaml
apiVersion: kubevirt.io/v1
kind: VirtualMachine
metadata:
  name: orders-db
  namespace: orders
spec:
  runStrategy: Always
  dataVolumeTemplates:
    - metadata:
        name: orders-data
      spec:
        source:
          blank: {}
        storage:
          storageClassName: ocs-storagecluster-ceph-rbd-virtualization
          resources:
            requests:
              storage: 50Gi
  template:
    metadata:
      labels:
        app: orders-db
    spec:
      evictionStrategy: LiveMigrate
      domain:
        cpu:
          cores: 4
        memory:
          guest: 16Gi
        devices:
          disks:
            - name: rootdisk
              bootOrder: 1
              disk:
                bus: virtio
            - name: datadisk
              serial: ORDERSDATA01
              disk:
                bus: virtio
          interfaces:
            - name: default
              masquerade: {}
      networks:
        - name: default
          pod: {}
      volumes:
        - name: rootdisk
          persistentVolumeClaim:
            claimName: orders-root
        - name: datadisk
          dataVolume:
            name: orders-data
```

*orders-db-vm.yaml: the imported root PVC plus a new blank 50Gi data disk created by dataVolumeTemplates.*

- **dataVolumeTemplates with blank:** CDI creates an empty 50Gi PVC owned by the VM. Deleting the VM deletes this disk too.
- **persistentVolumeClaim for the root:** the imported `orders-root` PVC is used directly and is not owned by the VM.
- **serial ORDERSDATA01:** lets the guest mount by a stable ID instead of guessing the device order.

Inside the guest, after formatting the new disk with XFS and adding it to `/etc/fstab` by its by-id path, `lsblk` shows both disks. This output is from the RHEL 9 guest:

```bash
lsblk
ls -l /dev/disk/by-id/ | grep ORDERS
```

```plaintext
NAME          MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
vda           252:0    0  150G  0 disk
├─vda1        252:1    0    1G  0 part /boot
└─vda2        252:2    0  149G  0 part
  └─rhel-root 253:0    0  149G  0 lvm  /
vdb           252:16   0   50G  0 disk /data
lrwxrwxrwx. 1 root root 9 Nov 30 10:12 virtio-ORDERSDATA01 -> ../../vdb
```

For a VM that cannot restart, `virtctl addvolume orders-db --volume-name=orders-extra --persist` hot plugs an existing PVC or DataVolume into the running guest, and `--persist` also writes it into the VM spec so it stays after the next restart.

---

## 7. Growing a Disk at 2 AM

This is the incident that taught Samar the most. The data disk was 96% full during a sale. Growing it is two steps: grow the PVC, then grow the file system inside the guest. The storage class must have `allowVolumeExpansion: true`, which the ODF classes do.

```bash
oc patch pvc orders-data -n orders --type merge \
  -p '{"spec":{"resources":{"requests":{"storage":"100Gi"}}}}'
oc get pvc orders-data -n orders
```

*Ask for 100Gi. Sizes can only go up, never down.*

```plaintext
persistentvolumeclaim/orders-data patched
NAME          STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS                                 AGE
orders-data   Bound    pvc-5b1f2c8e-7d4a-4e1b-9c2f-0a6e3d9b8f17   100Gi      RWX            ocs-storagecluster-ceph-rbd-virtualization   41d
```

On recent OpenShift Virtualization versions the running guest sees the larger disk without a reboot. On older ones, restart the VM so the new size is picked up. Then, inside the guest:

```bash
sudo xfs_growfs /data
df -h /data
```

*The disk was formatted as a whole with no partition, so only the file system needs growing. With a partition, run `growpart` first.*

```plaintext
meta-data=/dev/vdb               isize=512    agcount=4, agsize=3276800 blks
...
data blocks changed from 13107200 to 26214400
Filesystem      Size  Used Avail Use% Mounted on
/dev/vdb        100G   48G   53G  48% /data
```

The whole fix took about four minutes with no restart and no lost orders.

---

## 8. Samar's Migration, Replayed Properly

1. **Pick the storage first:** check the StorageProfile and use an RWX Block class so the VM can live migrate.
2. **Import the root disk:** a DataVolume with an http source, or `virtctl image-upload` from the bastion.
3. **Separate the data:** a blank 50Gi data disk with a serial number, mounted at `/data` by its by-id path.
4. **Never use containerDisk for real data:** keep it for labs only.
5. **Alert early:** alert at 80% disk use inside the guest so growth happens in office hours, not at 2 AM.
6. **Grow online:** patch the PVC, then run `xfs_growfs` in the guest.

The real cutover took one Sunday morning, two weeks before the rack contract ended. The order history VM has since moved between nodes during three cluster upgrades without anyone noticing.

> 💡 **What changed**
> 
> Samar stopped thinking of a VM disk as a file on a host and started thinking of it as a PVC with an access mode, a volume mode and a size, attached to the guest through a disk entry. Every later decision followed from that.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a containerDisk loses all writes when the VMI goes away.
- Reality: CDI accepts qcow2 and stores it as raw, so you do not convert by hand.
- Reality: a PVC can be grown while the VM runs on supporting storage.
- Reality: Windows guests need VirtIO drivers before a virtio disk works.

**❌ Cons**

- Myth: a containerDisk is a persistent disk stored in a registry.
- Myth: you must convert qcow2 to raw before importing.
- Myth: growing a VM disk always needs downtime.
- Myth: every guest OS understands virtio disks out of the box.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using containerDisk for real data | All writes vanish on restart | Use a DataVolume or PVC |
| RWO storage for production VMs | Live migration fails and drains hang | Use an RWX storage class |
| Mismatched names in disks and volumes | The VM is rejected by the API | Use the exact same name in both lists |
| Growing the PVC but not the file system | df still shows the old size | Run xfs_growfs or resize2fs in the guest |
| Mounting by /dev/vdb in fstab | Device order changes and the guest fails to boot | Mount by serial under /dev/disk/by-id or by UUID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Disks versus volumes in a VM spec? | Disk is the guest device and bus; volume is the source; joined by name |
| What is a DataVolume? | A CDI object that creates a PVC and fills it from http, registry, clone, upload or blank |
| containerDisk versus DataVolume? | containerDisk is ephemeral from an image; DataVolume gives a persistent PVC |
| What storage does live migration need? | ReadWriteMany, usually Block mode on Ceph RBD or similar |
| How do you grow a VM disk? | Expand the PVC, then grow the partition and file system in the guest |

#### A weak answer and a strong one

> You attach a PVC to the VM and the VM uses it as a disk.

> Each disk is a pair: a disks entry for the guest device and bus, and a volumes entry with the same name for the source. For real data I use DataVolumes, so CDI imports qcow2 from http or an upload into an RWX Block PVC that supports live migration. containerDisks are for labs because writes are lost. When our order data disk hit 96% during a sale, I patched the PVC to 100Gi and ran xfs_growfs in the guest with no downtime.

The strong answer shows the mechanism, a storage decision with its reason and a real incident with its fix.

---

## 11. Try This Today

- **Get a cluster:** use any OpenShift lab with OpenShift Virtualization, or upstream KubeVirt and CDI on a kind cluster on a Linux machine with KVM.
- **Boot an ephemeral VM:** use a `containerDisk` with `quay.io/containerdisks/fedora:41`, create a file, restart, and see it vanish.
- **Make it persistent:** create a blank 5Gi DataVolume, attach it as a second disk, format and mount it, restart and confirm the file survives.
- **Grow it:** patch the PVC to 8Gi and grow the file system from inside the guest.

---

## 12. Key Takeaways

- Every VM disk is a disks entry plus a volumes entry with the same name.
- DataVolumes use CDI to create and fill PVCs from http, registry, clone, upload or blank sources.
- containerDisks are ephemeral; never keep real data on one.
- RWX Block storage is the usual choice so VMs can live migrate; StorageProfiles fill in the defaults.
- Grow disks by expanding the PVC, then the file system inside the guest, and mount by a stable ID.
- Next up is **VM networking**, which explains how a VM gets its IP, how the pod network and masquerade work, and when to attach VMs to other networks.
