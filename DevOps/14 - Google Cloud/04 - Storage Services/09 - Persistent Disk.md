# Persistent Disk

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-persistent-disk

Parth managed infrastructure for a home decor ecommerce company in Jaipur. The main PostgreSQL database ran on a single Compute Engine VM in `asia-south1`, with its data on a 500 GB `pd-standard` disk that someone had picked three years earlier because it was the cheapest option in the dropdown.

On the first evening of the Diwali sale, orders jumped from 40 a minute to 600 a minute. Checkout latency went from 120 ms to 2.8 seconds, and the payment page started timing out. CPU on the database VM sat at 25%, yet the app was crawling. Parth ran `iostat` and saw the data disk at 100% utilisation with requests waiting 150 ms each. To make it worse, the disk was 92% full, and nobody could remember when the last backup had been taken.

Parth survived the night by pausing a reporting job. The next morning the CTO asked for a proper fix before the weekend peak. That meant understanding what a Persistent Disk really is, why its speed depends on its size and type, and how to change it without losing a single order.

![Map of this topic. A black header node reads Persistent Disk and points to six parts. Top row: network block storage, disks that outlive VMs, in yellow; disk types, standard, balanced, SSD and Hyperdisk; and attach, format, mount, from gcloud to fstab. Bottom row: resize and snapshots, grow online and back up daily, in yellow; Parth's slow checkout, a Diwali sale incident; and interview questions, what they really ask, in grey.](../images/gcp-persistent-disk/1796026906506-74094095.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Persistent Disk Is

> 💡 **In one line**
> 
> Persistent Disk is Compute Engine's network attached block storage: a durable virtual disk that lives independently of any VM, is replicated within its zone (or across two zones for regional disks), and can be resized, snapshotted and moved between VMs.

To the operating system it looks like an ordinary disk, `/dev/sdb` or an NVMe device, which you format with ext4 or XFS. Underneath, the data is spread across many physical drives in Google's storage system and reaches the VM over the network. That design is what makes the useful tricks possible.

- **It outlives the VM:** delete a VM with auto delete turned off and the disk stays, ready to attach elsewhere.
- **It is redundant:** data is stored redundantly inside the zone, so a single failed drive is invisible to you.
- **It can grow online:** you can increase the size while the VM is running. You can never shrink it.
- **It is zonal by default:** a zonal disk can only attach to VMs in the same zone. Regional disks replicate synchronously to a second zone.

Compare that with **Local SSD**, which is physically attached to the host. It is much faster, but its data is lost when the VM is stopped or deleted, so it suits scratch space and caches, not a database's only copy.

---

## 2. How a Persistent Disk Fits Into Your Setup

![Architecture in two rows. First row: a VM in asia-south1-a connects over the network, because the disk is off the host, to the Persistent Disk, which is replicated in the zone and highlighted in yellow. Second row: a schedule runs daily and keeps 7 snapshots, producing snapshots that are incremental, shown in black.](../images/gcp-persistent-disk/1796026907449-543287353.png)

*The disk lives in the zone, separate from the VM. Snapshots live outside the zone.*

Because the disk is reached over the network, its performance has limits on two sides. The disk itself has an IOPS and throughput limit that depends on its type and size. The VM also has a per instance limit that depends on its machine type and vCPU count. You get whichever is lower.

Snapshots are the backup layer. A snapshot is an incremental, crash consistent copy of a disk stored in Cloud Storage, by default in a multi region near the disk. The first snapshot copies everything; later ones only store changed blocks. A snapshot can restore a disk in a different zone or even a different region, which is how you survive losing a whole zone with zonal disks.

---

## 3. Disk Types and Hyperdisk

Picking the type is the most important decision, and it was Parth's real mistake. For the classic Persistent Disk types, performance grows with disk size. The figures below are the commonly quoted per GB rates; always check current limits for your machine type.

| Type | Backed by | Rough performance | Good for |
|---|---|---|---|
| pd-standard | HDD | About 0.75 read IOPS per GB | Cold data, large sequential reads, cheap logs |
| pd-balanced | SSD | About 6 IOPS per GB, with a baseline | Boot disks and most general workloads |
| pd-ssd | SSD | About 30 IOPS per GB | Databases with heavy random reads and writes |
| pd-extreme | SSD | Provisioned IOPS | Very high end databases on large VMs |
| Hyperdisk Balanced | SSD | IOPS and throughput set separately from size | Newer machine series and tuned workloads |

Do the maths for Parth's disk: 500 GB of pd-standard gives roughly 375 read IOPS. A busy checkout database needs thousands. The same 500 GB as pd-ssd would allow about 15,000 IOPS, before the VM's own limit applies.

**Hyperdisk** is the newer generation of block storage. Instead of buying size to get speed, you provision IOPS and throughput directly and can change them later. Newer machine series such as C4 and N4 support only Hyperdisk, so check which disk types your machine series supports before you plan.

> **Note**
> 
> Regional Persistent Disk (pd-balanced or pd-ssd) and Hyperdisk Balanced High Availability replicate writes synchronously to a second zone. They cost about twice as much and add a little write latency, but a zone outage no longer means restoring from last night's snapshot.

---

## 4. Create, Attach, Format and Mount a Disk

Creating a disk and attaching it are separate steps. The `--device-name` controls the stable path the VM sees.

```bash
gcloud compute disks create pg-data \
  --size=500GB --type=pd-ssd --zone=asia-south1-a

gcloud compute instances attach-disk db-1 \
  --disk=pg-data --device-name=pg-data --zone=asia-south1-a
```

Inside the VM, check that the new disk is visible. On a Debian 12 VM of the N2 series the output looks like this; your sizes will differ. Newer series such as C3 and N4 show NVMe names like `nvme0n2` instead.

```bash
lsblk
ls -l /dev/disk/by-id/ | grep google-pg-data
```

```plaintext
NAME    MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
sda       8:0    0    20G  0 disk
├─sda1    8:1    0  19.9G  0 part /
├─sda14   8:14   0     3M  0 part
└─sda15   8:15   0   124M  0 part /boot/efi
sdb       8:16   0   500G  0 disk
lrwxrwxrwx 1 root root  9 Nov 30 06:41 google-pg-data -> ../../sdb
```

Always use the `/dev/disk/by-id/google-DEVICE_NAME` path. Names like `sdb` can change between boots. This script follows Google's recommended format options and mounts the disk by UUID:

```bash
#!/usr/bin/env bash
set -euo pipefail
DEV="/dev/disk/by-id/google-pg-data"
MNT="/mnt/pgdata"

sudo mkfs.ext4 -m 0 -E lazy_itable_init=0,lazy_journal_init=0,discard "$DEV"
sudo mkdir -p "$MNT"
sudo mount -o discard,defaults "$DEV" "$MNT"
UUID=$(sudo blkid -s UUID -o value "$DEV")
echo "UUID=${UUID} ${MNT} ext4 discard,defaults,nofail 0 2" | sudo tee -a /etc/fstab
df -h "$MNT"
```

*Run this only on a new, empty disk. mkfs erases everything on the device.*

- **-m 0:** reserves no blocks for root, since this is a data disk.
- **lazy_itable_init=0:** initialises everything now, so the disk does not do slow background work later.
- **discard:** tells the storage layer about deleted blocks.
- **nofail:** lets the VM still boot if the disk is ever detached, instead of hanging at startup.

---

## 5. Resizing a Disk Without Downtime

Parth's disk was 92% full during a sale. Resizing a Persistent Disk is an online operation, in two parts: grow the disk in Google Cloud, then grow the file system inside the VM.

```bash
gcloud compute disks resize pg-data --size=1000GB --zone=asia-south1-a --quiet
```

```bash
sudo resize2fs /dev/disk/by-id/google-pg-data
df -h /mnt/pgdata
```

*For XFS use `sudo xfs_growfs /mnt/pgdata` instead. If the disk has a partition, run `growpart` on it first.*

On Debian 12 the output looks like this:

```plaintext
resize2fs 1.47.0 (5-Feb-2023)
Filesystem at /dev/sdb is mounted on /mnt/pgdata; on-line resizing required
old_desc_blocks = 63, new_desc_blocks = 125
The filesystem on /dev/sdb is now 262144000 (4k) blocks long.

Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb        984G  460G  525G  47% /mnt/pgdata
```

![Resize flow from top to bottom. The data disk is 92% full at 500 GB while the database is still running. gcloud compute disks resize grows it from 500 GB to 1000 GB, highlighted in yellow. The kernel sees a bigger device with no reboot and no detach. resize2fs grows ext4 online while mounted, highlighted in yellow. df shows the new space and the database never stopped, shown in black.](../images/gcp-persistent-disk/1796026908120-862840446.png)

*Two commands, no downtime. Remember that a disk can grow but never shrink.*

---

## 6. Snapshots and Snapshot Schedules

A one off snapshot before any risky change is a habit worth building:

```bash
gcloud compute snapshots create pg-data-pre-sale \
  --source-disk=pg-data --source-disk-zone=asia-south1-a
```

For daily backups, create a snapshot schedule and attach it to the disk. Start times are in UTC and must be on the hour, so 21:00 UTC is 2:30 AM in India.

```bash
gcloud compute resource-policies create snapshot-schedule daily-7 \
  --region=asia-south1 --daily-schedule --start-time=21:00 \
  --max-retention-days=7 --on-source-disk-delete=keep-auto-snapshots

gcloud compute disks add-resource-policies pg-data \
  --resource-policies=daily-7 --zone=asia-south1-a
```

The same setup in Terraform keeps it in code review, along with the new SSD disk Parth moved to:

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

resource "google_compute_resource_policy" "daily_7" {
  name   = "daily-7"
  region = "asia-south1"

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "21:00"
      }
    }
    retention_policy {
      max_retention_days    = 7
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
  }
}

resource "google_compute_disk" "pg_data" {
  name     = "pg-data-ssd"
  type     = "pd-ssd"
  zone     = "asia-south1-a"
  size     = 1000
  snapshot = "pg-data-cutover"
}

resource "google_compute_disk_resource_policy_attachment" "pg_data_daily" {
  name = google_compute_resource_policy.daily_7.name
  disk = google_compute_disk.pg_data.name
  zone = "asia-south1-a"
}
```

---

## 7. Parth's Fix, Step by Step

1. **Resize first:** grow the pd-standard disk to 1000 GB and run resize2fs, which ends the disk full risk in five minutes.
2. **Snapshot:** take `pg-data-pre-sale` right away so every later step has a way back.
3. **Cut over in a short window:** stop PostgreSQL and take a final snapshot, `pg-data-cutover`.
4. **Create the new disk:** `gcloud compute disks create pg-data-ssd --type=pd-ssd --size=1000GB --source-snapshot=pg-data-cutover --zone=asia-south1-a`.
5. **Swap disks:** detach the old disk, attach pg-data-ssd with `--device-name=pg-data` and start PostgreSQL. The file system UUID is copied with the snapshot, so fstab needs no change.
6. **Add the schedule:** attach the daily-7 snapshot policy to the new disk through Terraform.
7. **Verify:** watch `iostat -x 5` during the next peak and keep the old disk for a week before deleting it.

The maintenance window took 14 minutes at 3 AM on Thursday. During the weekend peak of 750 orders a minute, `iostat` showed the new disk at about 35% utilisation with waits under 2 ms, and checkout latency stayed near 140 ms. The extra disk cost a few thousand rupees a month, far less than one evening of lost Diwali orders.

> 💡 **What changed**
> 
> PostgreSQL, the VM and the app code were exactly the same. Parth changed only the disk type and size to match the workload, and added the snapshots that should have existed from day one. Persistent Disk made each step a command rather than a migration project.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a VM keeps its disks when auto delete is turned off.
- Reality: a bigger pd-ssd or pd-balanced disk is also a faster disk.
- Reality: you can grow a disk while it is mounted and in use.
- Reality: zonal disks are redundant, but a zone outage still needs snapshots or regional disks.

**❌ Cons**

- Myth: a disk always dies with its VM.
- Myth: disk size and disk speed are unrelated.
- Myth: resizing a disk needs the VM to be stopped.
- Myth: Persistent Disk replication means you never need backups.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Databases on pd-standard | Hundreds of IOPS, slow queries under load | Use pd-ssd, pd-balanced or Hyperdisk |
| Resizing the disk but not the file system | df still shows the old size | Run resize2fs or xfs_growfs afterwards |
| Mounting by /dev/sdb in fstab | Wrong disk or failed boot after changes | Mount by UUID with nofail |
| Over sizing to shrink later | Disks can never shrink, you pay forever | Start smaller and grow when needed |
| No snapshot schedule | One bad delete loses everything | Attach a daily schedule to every data disk |
| Leaving auto delete on for data disks | Deleting the VM deletes the data | Turn auto delete off for important disks |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Persistent Disk vs Local SSD? | Network attached and durable vs physically attached, faster and ephemeral |
| How do you make a disk faster? | Change type or grow size, check VM limits, or provision Hyperdisk IOPS |
| How do you resize with no downtime? | gcloud disks resize, then resize2fs or xfs_growfs, never shrink |
| How do you protect against a zone outage? | Regional disks, or snapshots restored in another zone |
| Zonal vs regional disk? | One zone vs synchronous replication across two zones, cost and latency |

#### A weak answer and a strong one

> Persistent Disk is the hard disk of a Google Cloud VM, and you can take backups of it.

> Persistent Disk is network attached block storage that lives independently of the VM, replicated inside its zone or across two zones for regional disks. Performance depends on type and size, capped by the VM's limits, and Hyperdisk lets you provision IOPS directly. I once moved a checkout database from 500 GB pd-standard to 1 TB pd-ssd using a snapshot and a 14 minute window, and added daily snapshot schedules.

The strong answer explains the model, the performance rules and a real change made safely.

---

## 11. Try This Today

About 20 minutes, inside the free tier if you use an e2-micro VM in us-central1 and a small disk, and delete everything after.

- **Create a VM:** `gcloud compute instances create lab-vm --zone=us-central1-a --machine-type=e2-micro`.
- **Add a disk:** create a 10 GB pd-balanced disk named `lab-data`, attach it with `--device-name=lab-data`, then format and mount it with the script from section 4.
- **Grow it:** resize it to 20 GB and run `resize2fs` while it is mounted, and watch `df -h` change.
- **Snapshot it:** create a snapshot, write a test file, then restore the snapshot to a new disk and see the file is missing.
- **Clean up:** delete the VM, disks and snapshots so nothing keeps billing.

---

## 12. Key Takeaways

- Persistent Disk is durable, network attached block storage that lives independently of the VM.
- Speed depends on disk type and size, and the VM's own limits cap it; Hyperdisk provisions IOPS directly.
- Disks grow online in two steps, resize the disk then the file system, and they never shrink.
- Mount by UUID with nofail and use the google device name path inside the VM.
- Snapshot schedules and regional disks are what protect data, not zonal replication alone.
- Next up is **Filestore**, which gives many VMs and GKE pods one shared NFS file system instead of one disk per VM.
