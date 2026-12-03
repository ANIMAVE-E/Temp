# EBS

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ebs

Vanya was the DevOps engineer at a handicrafts marketplace in Jaipur that sold block print bedsheets and blue pottery across India. The whole order system ran on PostgreSQL on a single EC2 instance in Mumbai, with the database files on a 500 GiB gp2 EBS volume. On normal days it felt fast. Then came the Diwali sale, with traffic six times higher than usual.

For the first hour everything held. Then checkout latency climbed from 200 ms to more than 4 seconds, and about 1,200 carts were abandoned before midnight. CPU was only at 35%. It took Vanya until 1 AM to find the real cause in CloudWatch: the volume's `BurstBalance` metric had fallen to zero. A 500 GiB gp2 volume gets a baseline of 1,500 IOPS and can burst to 3,000 only while its credit bucket lasts. The sale had drained the bucket in about an hour. To make things worse, the same volume was 91% full.

Vanya fixed both problems the next day without stopping the database. This lesson shows how.

![Map of this topic. A black header node, EBS, points to six parts in a dashed box. Volume types: gp3, io2, st1 and sc1. Resize online: Elastic Volumes. Attach and mount: create, lsblk and fstab. Vanya's sale night: gp2 credits ran out. Snapshots: backups, copies and DLM. And interview questions: what they really ask.](../images/aws-ebs/1796033807010-761125794.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EBS Is

> 💡 **In one line**
> 
> Amazon Elastic Block Store (EBS) gives EC2 instances network attached block storage volumes that behave like raw disks, live in one Availability Zone, survive instance stops and terminations if you choose, and can be resized, retuned and backed up with snapshots.

A **block** device is a disk the operating system formats with its own file system, such as ext4 or XFS. That is the key difference from S3, which stores whole objects over HTTP, and from EFS, which is a shared network file system. To Linux an EBS volume looks like any other disk, so databases, boot drives and anything that expects a real disk can use it.

Each volume lives in exactly one Availability Zone and is replicated inside that zone to protect against a single hardware failure. It can only attach to instances in the same zone. Most volume types attach to one instance at a time; io1 and io2 support **Multi Attach** for clustered software that knows how to share a disk safely.

---

## 2. Volume Types and When to Use Each

| Type | Media | Performance model | Use it for |
|---|---|---|---|
| gp3 | SSD | 3,000 IOPS and 125 MiB/s included at any size; buy more IOPS and throughput separately | The default for boot disks, web apps and most databases |
| gp2 | SSD | 3 IOPS per GiB, small volumes burst to 3,000 on credits | Older setups; move them to gp3 |
| io2 Block Express | SSD | Provisioned IOPS up to 256,000 per volume, sub millisecond latency, 99.999% durability | Large production databases that need steady high IOPS |
| io1 | SSD | Provisioned IOPS, older generation | Existing workloads; prefer io2 for new ones |
| st1 | HDD | Throughput focused, up to 500 MiB/s | Big sequential reads: logs, Kafka, data processing |
| sc1 | HDD | Lowest cost, up to 250 MiB/s | Cold data read rarely |

HDD types cannot be boot volumes. For gp3 the price per GB is roughly 20% lower than gp2, and performance does not depend on size, which is why it is the right default. Also remember the instance itself has an EBS bandwidth limit. A small instance type can cap a volume below what you paid for, so check the instance's EBS throughput in the EC2 docs.

---

## 3. How EBS Fits With EC2

![EBS architecture. Top row: an EC2 instance in ap-south-1a connects over the network to an EBS volume that is replicated inside the Availability Zone, highlighted in yellow. The volume points with create-snapshot to a snapshot, incremental and stored in S3, shown in black. From the snapshot, create-volume leads to a new volume in ap-south-1b, and copy-snapshot leads to a copied snapshot in ap-south-2 Hyderabad.](../images/aws-ebs/1796033815189-696347865.png)

*A volume is tied to one AZ. Snapshots are how data moves to another AZ or Region.*

- **Network attached:** the volume is not inside the server. It reaches the instance over the AWS network, which is why it survives a stop and start.
- **Zonal:** a volume in ap-south-1a cannot attach to an instance in ap-south-1b. To move it, take a snapshot and create a new volume from it in the other zone.
- **Snapshots:** point in time copies stored in S3 that AWS manages for you. After the first full one, each snapshot stores only the blocks that changed.
- **DeleteOnTermination:** true by default for the root volume and false for volumes you attach later. Check it before you terminate anything important.

---

## 4. Creating, Attaching and Mounting a Volume

Vanya added a separate volume for nightly sales reports so they would never fill the database disk. These commands use AWS CLI v2; the outputs are from Vanya's account and your IDs will differ.

```bash
aws ec2 create-volume --availability-zone ap-south-1a --volume-type gp3 --size 100 \
  --iops 4000 --throughput 200 --encrypted \
  --tag-specifications 'ResourceType=volume,Tags=[{Key=Name,Value=reports-data}]'
```

*Create a 100 GiB encrypted gp3 volume in the same AZ as the instance, with 4,000 IOPS and 200 MiB/s.*

```plaintext
{
    "AvailabilityZone": "ap-south-1a",
    "CreateTime": "2026-11-30T06:12:44+00:00",
    "Encrypted": true,
    "KmsKeyId": "arn:aws:kms:ap-south-1:123456789012:key/6f1c2b9e-4d3a-4e8f-9a51-0c7d2e8b1f44",
    "Size": 100,
    "SnapshotId": "",
    "State": "creating",
    "VolumeId": "vol-0c4e8a91d27f3b615",
    "Iops": 4000,
    "Tags": [{ "Key": "Name", "Value": "reports-data" }],
    "VolumeType": "gp3",
    "MultiAttachEnabled": false,
    "Throughput": 200
}
```

```bash
aws ec2 attach-volume --volume-id vol-0c4e8a91d27f3b615 --instance-id i-0a7d93c4e5b21f086 --device /dev/sdf
```

On Nitro based instances the device appears as an NVMe disk, not as `/dev/sdf`. Log in to the instance and check with `lsblk`. This output is from Ubuntu 24.04.

```bash
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
```

```plaintext
NAME          SIZE TYPE MOUNTPOINTS
nvme0n1        30G disk
├─nvme0n1p1    29G part /
├─nvme0n1p14    4M part
├─nvme0n1p15  106M part /boot/efi
└─nvme0n1p16  913M part /boot
nvme1n1       500G disk /var/lib/postgresql
nvme2n1       100G disk
```

```bash
sudo mkfs -t xfs /dev/nvme2n1
sudo mkdir -p /reports
sudo mount /dev/nvme2n1 /reports
sudo blkid /dev/nvme2n1
```

*Format the new disk with XFS, mount it and read its UUID. Never run mkfs on a disk that already holds data.*

```plaintext
/dev/nvme2n1: UUID="2b8f6d1e-93a4-4c57-b0e2-7f19a6c3d845" BLOCK_SIZE="4096" TYPE="xfs"
```

```plaintext
UUID=2b8f6d1e-93a4-4c57-b0e2-7f19a6c3d845  /reports  xfs  defaults,nofail  0  2
```

*The line added to /etc/fstab. Use the UUID because NVMe device names can change between boots, and nofail lets the instance boot even if the volume is missing.*

---

## 5. Resizing and Retuning Without Downtime

**Elastic Volumes** let you change size, type, IOPS and throughput while the volume stays attached and in use. This is the command Vanya ran on the database volume the morning after the sale.

```bash
aws ec2 modify-volume --volume-id vol-0f2d7b3a95c1e8044 --volume-type gp3 --size 750 --iops 6000 --throughput 250
```

```plaintext
{
    "VolumeModification": {
        "VolumeId": "vol-0f2d7b3a95c1e8044",
        "ModificationState": "modifying",
        "TargetSize": 750,
        "TargetIops": 6000,
        "TargetVolumeType": "gp3",
        "TargetThroughput": 250,
        "TargetMultiAttachEnabled": false,
        "OriginalSize": 500,
        "OriginalIops": 1500,
        "OriginalVolumeType": "gp2",
        "OriginalMultiAttachEnabled": false,
        "Progress": 0,
        "StartTime": "2026-11-30T05:02:17+00:00"
    }
}
```

![Elastic Volumes flow in two rows. Top row: modify-volume with a new size, type and IOPS, then the modifying state where the volume stays attached, then the optimizing state where the new size is usable now, highlighted in yellow. Bottom row: grow the file system with growpart and xfs_growfs, highlighted in yellow, then completed with full new performance, shown in black.](../images/aws-ebs/1796033816704-937455251.png)

*The volume grows first. The file system only sees the space after you grow it.*

Track progress with `aws ec2 describe-volumes-modifications --volume-ids vol-0f2d7b3a95c1e8044`. Once the state is *optimizing*, the extra space exists but Linux has not claimed it yet. Vanya's data volume was formatted as a whole disk with no partition, so one command was enough.

```bash
sudo xfs_growfs -d /var/lib/postgresql
df -h /var/lib/postgresql
```

*For a root volume with partitions, first run `sudo growpart /dev/nvme0n1 1`, then `xfs_growfs` for XFS or `resize2fs` for ext4.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    750G  456G  295G  61% /var/lib/postgresql
```

> **Note**
> 
> Volumes can grow but never shrink. AWS also limits how often you can modify the same volume, so plan the size, type, IOPS and throughput in one change instead of several small ones.

---

## 6. Snapshots and Automated Backups

```bash
aws ec2 create-snapshot --volume-id vol-0f2d7b3a95c1e8044 --description "pg-data before gp3 change" \
  --tag-specifications 'ResourceType=snapshot,Tags=[{Key=app,Value=orders-db}]'
```

*Take a snapshot before any risky change. The volume stays usable while the snapshot completes.*

Snapshots are crash consistent, like pulling the power cable. PostgreSQL recovers from that using its write ahead log, but for strict consistency many teams also run proper database backups. To avoid doing this by hand, use **Amazon Data Lifecycle Manager** (DLM) with a policy that targets volumes by tag.

```json
{
  "PolicyType": "EBS_SNAPSHOT_MANAGEMENT",
  "ResourceTypes": ["VOLUME"],
  "TargetTags": [{ "Key": "backup", "Value": "daily" }],
  "Schedules": [
    {
      "Name": "daily-keep-7",
      "CopyTags": true,
      "CreateRule": { "Interval": 24, "IntervalUnit": "HOURS", "Times": ["20:30"] },
      "RetainRule": { "Count": 7 }
    }
  ]
}
```

*dlm-policy.json: snapshot every volume tagged backup=daily at 20:30 UTC, which is 2 AM IST, and keep the last 7.*

```bash
aws dlm create-lifecycle-policy --description "orders-db daily" --state ENABLED \
  --execution-role-arn arn:aws:iam::123456789012:role/AWSDataLifecycleManagerDefaultRole \
  --policy-details file://dlm-policy.json
```

- **Cross Region copy:** `aws ec2 copy-snapshot` copies a snapshot to another Region, for example Hyderabad, for disaster recovery.
- **Lazy loading:** a volume created from a snapshot fetches blocks from S3 on first read, so early reads are slow. Fast Snapshot Restore removes that delay for a price.
- **Recycle Bin:** a retention rule keeps deleted snapshots recoverable for a set number of days.
- **Encryption by default:** `aws ec2 enable-ebs-encryption-by-default` makes every new volume in that Region encrypted with KMS.

---

## 7. Vanya's Volume, Fixed Properly

1. **Confirm the cause:** CloudWatch showed `BurstBalance` at 0 and `VolumeQueueLength` rising while CPU stayed low.
2. **Snapshot first:** `create-snapshot` on the database volume before touching it.
3. **Retune online:** `modify-volume` to gp3 with 750 GiB, 6,000 IOPS and 250 MiB/s, with PostgreSQL still running.
4. **Claim the space:** `xfs_growfs` once the state reached optimizing; usage dropped from 91% to 61%.
5. **Split the workload:** reports moved to their own gp3 volume mounted at `/reports`.
6. **Automate backups and alarms:** a DLM policy for nightly snapshots and a CloudWatch alarm on disk usage above 80%.

> 💡 **Why gp3 fixed it**
> 
> gp2 ties performance to size and lends extra IOPS on credit. A sale drains the credit exactly when you need it most. gp3 gives a fixed number of IOPS all day, every day, so there is no cliff to fall off.

The new setup costs roughly ₹2,500 more a month, much less than one lost hour of the sale. During the New Year sale a month later, checkout latency stayed under 250 ms the whole night.

---

## 8. Common Myths

**✅ Pros**

- Reality: EBS is network attached, so data survives a stop and start; instance store is the one that is wiped.
- Reality: gp3 performance is set separately from size, so you do not buy extra GB just to get IOPS.
- Reality: a volume lives in one AZ; snapshots carry data to other zones and Regions.
- Reality: Elastic Volumes change size and type while the volume is in use.

**❌ Cons**

- Myth: stopping an instance deletes its EBS data.
- Myth: the only way to get more IOPS is a bigger volume.
- Myth: an EBS volume can attach to any instance in the Region.
- Myth: resizing a disk needs downtime and a migration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Staying on gp2 for busy databases | Burst credits run out under load | Move to gp3 and set IOPS explicitly |
| Growing the volume but not the file system | df still shows the old size | Run growpart if partitioned, then xfs_growfs or resize2fs |
| Using /dev/sdf in fstab | Device names change and boot fails | Mount by UUID with the nofail option |
| No snapshot before changes | One bad command loses data | Snapshot first, automate with DLM |
| Ignoring the instance EBS limit | Paid IOPS never reach the app | Check instance EBS bandwidth before tuning the volume |
| Leaving unattached volumes around | You pay for storage nobody uses | Review available volumes and delete after a final snapshot |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| gp2 vs gp3? | gp2 IOPS scale with size and burst on credits; gp3 has 3,000 IOPS and 125 MiB/s baseline, tuned separately, and costs less per GB |
| EBS vs instance store? | EBS is network attached and persistent; instance store is local, very fast and lost on stop or hardware failure |
| How do you move a volume to another AZ? | Snapshot, then create a volume from it in the new AZ |
| How do you grow a disk with no downtime? | modify-volume, wait for optimizing, growpart, then xfs_growfs or resize2fs |
| How do you back up EBS? | Incremental snapshots in S3, DLM or AWS Backup policies, cross Region copies |

#### A weak answer and a strong one

> EBS is the hard disk of EC2. If it gets slow you can make it bigger.

> EBS gives EC2 zonal, network attached block volumes. For most workloads I pick gp3 because IOPS and throughput are set separately from size. On a sale night I once saw a gp2 volume's BurstBalance hit zero and latency jump to 4 seconds, so I moved it to gp3 with 6,000 IOPS using modify-volume while the database stayed online, then ran xfs_growfs. Backups are DLM snapshots with a copy to a second Region.

---

## 11. Try This Today

A 2 GiB volume for an hour costs a few paise, and free tier allowances or credits on a newer account cover the instance, so this lab costs little or nothing if you clean up the same day.

- **Launch:** a free tier eligible Ubuntu instance and note its AZ.
- **Create and attach:** a 2 GiB gp3 volume in the same AZ, then find it with `lsblk`.
- **Format and mount:** it with XFS at `/data`, add a UUID line with `nofail` to `/etc/fstab`, and reboot to prove it mounts.
- **Grow it:** to 3 GiB with `modify-volume`, run `xfs_growfs` and check `df -h`.
- **Snapshot:** the volume, then create a new volume from that snapshot in a different AZ.
- **Clean up:** terminate the instance and delete both volumes and the snapshot.

---

## 12. Key Takeaways

- EBS volumes are network attached block disks that live in one Availability Zone.
- gp3 is the default choice: baseline IOPS and throughput are included and tuned separately from size.
- gp2 bursts on credits, and BurstBalance at zero explains many mystery slowdowns.
- Elastic Volumes resize and retune online; always grow the file system afterwards.
- Snapshots are incremental, stored in S3, and are how data moves across AZs and Regions.
- Next up is **EFS**, which shows how many instances and containers can share one network file system at the same time.
