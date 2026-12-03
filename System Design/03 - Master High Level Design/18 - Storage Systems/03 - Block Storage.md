# Block Storage

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/block-storage

## 1. Introduction

Every piece of data an application writes eventually has to land on physical media: spinning disks, solid state drives, or some networked equivalent of both. Block storage is the layer that makes that physical media usable by presenting it as a simple, uniform address space of fixed size chunks called blocks.

If you have ever attached a virtual disk to a cloud server, formatted it with ext4 or NTFS, and mounted it as a folder, you have used block storage directly, even if the cloud provider never used that phrase in its console.

> Block storage exposes raw, fixed size chunks of data addressed by block number, and lets the operating system decide what to do with them.

This topic walks through what block storage actually is, how it differs from file storage and object storage, the real systems that implement it in production, the performance metrics that matter when sizing a volume, and a worked example of a database server that depends entirely on a well provisioned block volume for its data directory.

---

## 2. Core Concept

At the lowest level, a storage device is just a very long array of fixed size slots. Each slot is called a block, commonly 512 bytes or 4 kilobytes in size, and each block has a number. To read or write data, you tell the device which block number you want and it returns or accepts exactly that many bytes.

Block storage takes that raw array of numbered blocks and presents it to a computer as a virtual disk, sometimes called a volume. The operating system sees this volume the same way it would see a physical hard drive plugged into the machine. It has no concept of files, folders, or object metadata at this layer. It only understands block numbers and byte offsets within a block.

---

### 2.1 Why this abstraction matters

Because a block device knows nothing about files, it can be extremely fast and predictable. There is no parsing of file names, no metadata lookups, no key indexing. The interface is just: give me block number N, or write these bytes to block number N. Everything else, including the idea of a file system, a database page, or a directory tree, is built on top of this layer by software running on the operating system.

![An application talking to the operating system, which talks to a block device driver, which talks to an attached block volume](../images/block-storage/1785396030427-984810315.png)

> **Key idea**
> 
> Block storage has no idea what a file is. It only knows block numbers. Files, directories, and databases are concepts invented by the layers built on top of it.

---

## 3. Key Properties of Block Storage

- Fixed size blocks, typically 512 bytes or 4 kilobytes, are the smallest unit of read or write.
- Each block is addressed by a numeric offset, not a name or a key.
- The volume is presented to the operating system as a raw device, such as slash dev slash xvdf on Linux.
- No built in concept of files, directories, or metadata exists at this layer.
- Low latency and high IOPS are the primary design goals, since databases and file systems depend on fast random access.
- A block volume is usually attached to exactly one compute instance at a time, unlike a shared network file system.

---

### 3.1 Fixed size blocks

Block size is a fundamental tuning parameter. A smaller block size, such as 512 bytes, wastes less space when storing many tiny records but adds overhead when reading large sequential files, because more blocks and more addressing operations are needed. A larger block size, such as 4 kilobytes or even 64 kilobytes for some workloads, is efficient for sequential throughput but can waste space when storing many small files, a phenomenon called internal fragmentation.

---

### 3.2 Single writer model

Most block storage systems assume that a volume is attached to one compute instance for read and write access at a time. This keeps the consistency model simple: the operating system on that one instance is the only entity issuing block reads and writes, so there is no need for distributed locking at the block layer itself. Some providers offer multi attach modes for clustered file systems, but that is the exception, not the default.

---

## 4. Block Storage vs File Storage vs Object Storage

These three storage models are often confused because all three end up storing the same bytes on the same physical disks underneath. What differs is the interface exposed to the application, and that difference determines what each model is good at.

---

### 4.1 Block storage

Block storage exposes numbered blocks. The client, usually an operating system kernel, reads and writes fixed size chunks directly. There is no naming scheme built in. A database engine or file system driver is responsible for organizing those blocks into something meaningful.

---

### 4.2 File storage

File storage exposes a hierarchy of directories and files, addressed by path, such as slash data slash reports slash 2026 slash june.csv. A network file system like NFS or a managed service like Amazon EFS handles the mapping from file paths to underlying blocks, and multiple clients can typically mount the same file share concurrently.

---

### 4.3 Object storage

Object storage exposes a flat namespace of keys mapped to opaque blobs of data plus metadata, accessed over HTTP style APIs rather than a local device or mount point. Amazon S3 and Google Cloud Storage are the best known examples. There is no notion of in place modification of part of an object. Updating an object usually means replacing the whole object.

![Three addressing models side by side: block number, file path, and object key with metadata](../images/block-storage/1785285143571-952613985.png)

| Dimension | Block Storage | File Storage | Object Storage |
|---|---|---|---|
| Addressing unit | Block number | File path in a hierarchy | Flat object key |
| Typical access | Local device, low level reads and writes | Mounted share, POSIX style file operations | HTTP API, GET and PUT |
| Concurrent access | Usually one instance at a time | Many clients concurrently | Many clients concurrently |
| Latency | Lowest, sub millisecond possible | Low, but higher than local block | Higher, tens to hundreds of milliseconds |
| Best fit | Databases, boot volumes, file systems | Shared home directories, content pipelines | Backups, media, logs, static assets |
| Partial update | Yes, any block can be rewritten | Yes, POSIX write at offset | No, typically whole object replace |

> **Common misconception**
> 
> People sometimes say object storage is slower because it is worse engineering. It is not worse, it is optimized for a different problem: massive scale and durability for whole objects, not low latency partial updates.

---

## 5. How a File System Sits on Top of Raw Blocks

When you format a block volume with a file system such as ext4, XFS, or NTFS, you are installing a translation layer. The file system driver decides how to lay out directory entries, file metadata called inodes, and the actual file content across the pool of numbered blocks it was given.

From the perspective of the raw block device, nothing has changed. It is still just answering read block N and write block N requests. The intelligence about what a directory is, what a file name maps to, and which blocks belong to which file lives entirely in the file system driver running on the operating system.

![A file system layer sitting above a raw block device, mapping directories and files onto numbered blocks](../images/block-storage/1785285145409-801661984.png)

---

### 5.1 Databases can skip the file system

Some database engines, and certain specialized workloads, open a block device directly, bypassing a general purpose file system entirely. This is called raw device access. It lets the database engine control block layout precisely, avoiding double buffering between the file system cache and the database own cache. Most managed databases do not do this because it sacrifices portability and operational simplicity, but it remains an option for the most latency sensitive systems.

---

### 5.2 Databases more commonly use a file system

In practice, most relational and NoSQL engines, including PostgreSQL, MySQL, and MongoDB, run on top of a conventional file system such as ext4 or XFS, which itself sits on a block volume. The database engine still manages its own internal page layout and write ahead log, but it lets the file system handle block allocation and free space tracking.

---

## 6. Real World Block Storage Systems

Block storage is not a theoretical abstraction. Every major cloud provider offers a managed block storage product, and enterprises have run dedicated block storage hardware for decades before the cloud existed.

---

### 6.1 Amazon Elastic Block Store

Amazon EBS provides network attached block volumes that can be attached to EC2 instances. Volumes come in several types, including general purpose SSD, provisioned IOPS SSD for the most demanding workloads, and cheaper throughput optimized HDD for large sequential access patterns. EBS volumes persist independently of the instance lifecycle and can be detached from one instance and reattached to another.

---

### 6.2 Google Persistent Disk

Google Persistent Disk offers a similar model for Compute Engine virtual machines, with standard, balanced, SSD, and extreme performance tiers. Persistent Disk also supports regional replication, where the same volume is synchronously replicated across two zones for higher availability.

---

### 6.3 Azure Managed Disks

Azure Managed Disks provide the equivalent capability for Azure virtual machines, with standard HDD, standard SSD, premium SSD, and ultra disk tiers. Managed Disks integrate with Azure snapshot and disk encryption features directly.

---

### 6.4 SAN systems

Long before public clouds existed, enterprises built Storage Area Networks, commonly called SAN systems, using protocols like Fibre Channel or iSCSI to present block devices from a shared storage array to many physical servers over a dedicated network. A SAN is conceptually the on premises ancestor of services like EBS and Persistent Disk: physical disks, virtualized into block volumes, exposed over a network to any host that needs one.

> **Terminology note**
> 
> iSCSI is a protocol for carrying block storage commands over ordinary IP networks. It let organizations build SAN like block storage without dedicated Fibre Channel hardware, and it is one of the direct ancestors of how cloud block storage is delivered today.

---

## 7. Performance Metrics: IOPS, Throughput, and Latency

Sizing a block volume correctly requires understanding three related but distinct metrics. Getting these wrong is one of the most common causes of a database that mysteriously feels slow despite having plenty of CPU and memory headroom.

---

### 7.1 IOPS

IOPS stands for input output operations per second. It measures how many individual read or write operations a volume can service every second, regardless of how much data each operation touches. Random access workloads, such as an index lookup in a database, are usually IOPS bound rather than throughput bound, because each operation touches a small, scattered block.

---

### 7.2 Throughput

Throughput measures the total volume of data moved per second, usually expressed in megabytes per second. Sequential workloads, such as streaming a large log file or performing a full table scan, are usually throughput bound, since each operation reads a large contiguous run of blocks.

---

### 7.3 Latency

Latency measures how long a single operation takes to complete, from request to response. Even a volume with high IOPS capacity can feel slow if individual operation latency is high, because many real workloads, including transactional databases, are latency sensitive: they cannot issue the next operation until the previous one completes.

> IOPS tells you how many operations you can do per second, throughput tells you how much data moves per second, and latency tells you how long you wait for any single one of them.

---

### 7.4 Working through a sizing example

Suppose a database needs to support a peak of 2000 queries per second, and each query performs an average of 4 random block reads against a volume using a 16 kilobyte block size. The math below shows how to translate that into an IOPS and throughput requirement.

**text**

```text
Peak queries per second        = 2000
Average random reads per query = 4
Block size                     = 16 KB

Required read IOPS = 2000 x 4
                    = 8000 IOPS

Required throughput = Required IOPS x Block size
                     = 8000 x 16 KB
                     = 128000 KB per second
                     = about 125 MB per second

If the provisioned volume only guarantees 5000 IOPS, this workload
will be IOPS bound long before it becomes throughput bound, and
queries will queue up waiting for available IOPS capacity.
```

> **Sizing tip**
> 
> Always size a volume against both IOPS and throughput ceilings, then check which limit you hit first for your actual access pattern. Random heavy workloads usually hit the IOPS ceiling first, sequential heavy workloads usually hit the throughput ceiling first.

---

## 8. Snapshotting and Volume Cloning

A snapshot is a point in time, incremental copy of everything currently stored on a volume. Cloud block storage systems typically implement snapshots as copy on write: the first snapshot captures every used block, and every subsequent snapshot only needs to store the blocks that changed since the previous snapshot.

---

### 8.1 Why snapshots matter

- Backups: a scheduled snapshot lets you restore a volume to an earlier state after data corruption or accidental deletion.
- Disaster recovery: snapshots can often be copied to another region, so a full outage in one region does not destroy the only copy of the data.
- Cloning environments: a snapshot can be used to create a brand new volume with identical contents, useful for spinning up a staging database from production data.
- Scaling reads: some teams snapshot a primary database volume and attach the clone to a read replica instance to offload reporting queries.

![A live volume captured as a snapshot at a point in time, stored durably, and later used to create a new cloned volume](../images/block-storage/1785396030198-385537986.png)

---

### 8.2 Snapshots are not instant magic

Even though the snapshot operation itself usually completes quickly from the API caller point of view, the underlying data transfer to durable snapshot storage can continue in the background. A newly created volume from a snapshot may show slightly higher latency on its first access to each block, because that block might still need to be fetched lazily from snapshot storage before it can be served. Most providers document this as a warm up effect for restored volumes.

> 🧪 **Restoring after a bad deployment**
> 
> A team pushes a schema migration that silently corrupts a column across millions of rows. Instead of trying to hand repair the data, they provision a new volume from last night automated snapshot, attach it to a fresh instance, verify the data is intact, and promote it to primary. The whole recovery takes twenty minutes because the snapshot already existed, compared to the hours it would take to restore from a full logical backup.

---

## 9. Attaching and Detaching Volumes to Compute Instances

One of the defining features of cloud block storage, compared to a disk physically screwed into a server, is that a volume can be detached from one compute instance and reattached to another, entirely through an API call, usually within seconds.

---

### 9.1 Typical attach and detach flow

1. Create a volume of a chosen size and performance tier in the same availability zone as the target compute instance.
2. Attach the volume to the instance, which exposes it as a new raw device, such as slash dev slash xvdf.
3. Format the device with a file system if it is new, or simply mount it if it already contains a file system from a previous attachment.
4. Mount the device at a directory path where the application expects to find its data.
5. When needed, unmount the file system cleanly, detach the volume through the API, and attach it to a different instance if required.

![A block volume attached to compute instance A, then detached and reattached to compute instance B](../images/block-storage/1785396030198-611451981.png)

**bash**

```bash
# format a newly attached, empty block volume with a file system
sudo mkfs -t ext4 /dev/xvdf

# create a mount point and mount the volume
sudo mkdir -p /data
sudo mount /dev/xvdf /data

# persist the mount across reboots by adding it to fstab
echo "/dev/xvdf /data ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab

# to move the volume to another instance later, unmount first
sudo umount /data
```

> **Operational caution**
> 
> Detaching a volume while the file system is still mounted and actively being written to can corrupt data. Always stop the application, flush writes, and unmount cleanly before detaching.

---

### 9.2 Availability zone constraint

Most cloud block volumes can only be attached to a compute instance in the same availability zone where the volume lives. Moving a volume to an instance in a different zone typically requires taking a snapshot and creating a new volume from that snapshot in the target zone, which is why cross zone failover plans for stateful services need to account for this extra step.

---

## 10. Worked Example: A Database Server on an Attached SSD Block Volume

Consider a mid sized application backed by a PostgreSQL database running on a single cloud virtual machine. The team provisions a dedicated provisioned IOPS SSD block volume, separate from the boot volume, and mounts it at slash var slash lib slash postgresql for the database data directory.

---

### 10.1 Why a separate volume for data

Keeping the database data directory on its own volume, distinct from the operating system boot volume, means the two workloads do not compete for the same IOPS budget. It also means the data volume can be snapshotted, resized, or migrated to a new instance independently of the operating system image.

![Client requests hitting a database engine that stores data on an attached SSD backed block volume, with nightly snapshots](../images/block-storage/1785396030199-814732943.png)

---

### 10.2 Sizing the volume

The team expects a peak of 3000 write transactions per second, each touching roughly 3 pages of 8 kilobytes in PostgreSQL default page size. That works out to roughly 9000 write IOPS at peak, so they provision a volume rated for at least 10000 IOPS to leave headroom, along with enough throughput capacity to cover checkpoint flushes and vacuum operations that generate large sequential writes.

---

### 10.3 Operational routine

- A nightly automated snapshot captures the volume for disaster recovery.
- Weekly, the team spins up a temporary instance from the latest snapshot to validate that backups are actually restorable, not just present.
- Monitoring tracks IOPS utilization and queue depth on the volume, alerting the team before the volume becomes a bottleneck as traffic grows.
- When the database outgrows the current volume, the team resizes the volume in place, which most providers support without downtime, followed by a file system level resize.

> 🧪 **When the volume becomes the bottleneck**
> 
> Six months later, traffic triples. Query latency climbs even though CPU usage on the database instance stays under thirty percent. Monitoring shows the block volume is pinned at its provisioned IOPS ceiling. The fix is not a bigger instance, it is a bigger or faster volume, since the constraint lives at the storage layer, not the compute layer.

---

## 11. Trade-offs Versus Object Storage and File Storage

Choosing block storage is a choice about workload shape, not a universal best option. Every workload should be matched to the storage model that fits its access pattern.

| Pros | Cons |
|---|---|
| Lowest latency and highest IOPS available for a single attached instance, ideal for databases and transactional systems. | Usually attached to only one compute instance at a time, which limits it as a way to share data across many servers. |
| Full control over block layout lets a database or file system optimize its own on disk structures. | Does not scale automatically the way object storage does, a volume has a fixed provisioned size and performance tier that must be planned ahead of time. |
| Snapshotting gives fast, space efficient backup and cloning without exporting and reimporting data. | Costs more per gigabyte than object storage for the same amount of raw capacity, especially at the higher performance tiers. |
| Behaves like a normal local disk, so almost any existing software can use it without modification. | Tied to a specific availability zone, adding operational steps for cross zone or cross region recovery. |

---

### 11.1 When object storage is the better fit

Large binary assets such as images, videos, and log archives, along with anything accessed by many clients simultaneously without needing partial in place edits, are usually a better fit for object storage. It scales to essentially unlimited capacity without any provisioning step and costs far less per gigabyte.

---

### 11.2 When file storage is the better fit

Workloads that need a shared, POSIX style file system accessed concurrently by many compute instances, such as a rendering farm or a shared home directory for a team of engineers, are usually better served by a managed file storage product rather than trying to share a single block volume across instances.

---

### 11.3 When block storage is the better fit

Anything that needs the lowest possible latency, the highest IOPS, and fine grained control over on disk layout, most notably relational and NoSQL database engines, boot volumes for virtual machines, and specialized workloads like in memory databases that persist to disk, belongs on block storage.

---

## 12. Interview Angle

System design interviews frequently probe whether a candidate actually understands the storage layer underneath a database, rather than treating the database as a magic box. Being able to explain block storage clearly is a strong signal.

---

### 12.1 Questions you should be ready to answer

- Why does a database engine usually run on block storage rather than object storage.
- How would you size a block volume for a given queries per second and access pattern target, in terms of IOPS and throughput.
- What happens to latency immediately after restoring a volume from a snapshot, and why.
- Why can a single block volume typically not be shared across many compute instances the way a file share or an object store can.
- How would you migrate a stateful service data volume from one availability zone to another with minimal downtime.

> **Interviewer signal**
> 
> A strong candidate does not just say attach an SSD. They talk through IOPS versus throughput requirements, single attach limitations, snapshot based recovery, and the trade off against object storage for workloads that do not actually need block level performance.

---

## 13. Summary

Block storage is the foundation almost every database and file system is quietly built on top of. It exposes raw, fixed size, numbered blocks, and leaves everything above that, files, directories, tables, and indexes, to software running on the compute instance.

- Block storage addresses data by block number, file storage by path, and object storage by key.
- IOPS, throughput, and latency are the three metrics that determine whether a volume can keep up with a workload.
- Snapshots provide fast, incremental, point in time backup and cloning of a volume.
- Volumes typically attach to one compute instance at a time and live within a single availability zone.
- Real systems like Amazon EBS, Google Persistent Disk, Azure Managed Disks, and traditional SAN arrays all implement the same core block model.

> If a workload needs the lowest latency and highest random access performance a single machine can get from a disk, it almost always belongs on block storage.

---

Understanding block storage well makes every higher layer easier to reason about, since file systems, databases, and even some object storage implementations are themselves built as software running on top of ordinary block devices.
