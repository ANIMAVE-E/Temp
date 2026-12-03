# Backup Strategies

*Google Cloud › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-backup-strategies

Trisha was a platform engineer at a logistics software company in Pune. Their route planning product told about 2,400 delivery riders which orders to pick up next. Everything ran on Google Cloud in Mumbai, `asia-south1`: a Cloud SQL for PostgreSQL database called `orders-db`, a bucket with 2.1 TB of proof of delivery photos, and a Compute Engine VM whose 500 GB data disk held the route engine's map tiles and learned travel times. When anyone asked about backups, the answer was always the same: "Cloud SQL takes them automatically."

One Sunday night an OS upgrade on the route engine VM went wrong while resizing a partition, and the data disk came back corrupted. There were no snapshots of that disk. None. The team spent 19 hours rebuilding travel time data from raw GPS logs, Monday morning dispatch ran on stale routes, about 1,200 deliveries went late and the company paid ₹4.5 lakh in SLA penalties to two retail clients. In the review, the CTO asked Trisha a simple question: "What else do we not have a copy of?" The honest answer was that nobody knew. This lesson is the strategy Trisha wrote that week.

![Map of this topic. At the top is Backup Strategies. Below it are six parts: what a strategy is, covering data, copies, places and tests. The 3-2-1 rule on GCP, covering copies, regions and projects. Disk snapshots, covering schedules and restores. Databases and buckets, covering PITR, versioning and soft delete. Trisha's restore drill, 500 GB back in 11 minutes. And interview questions, what they really ask.](../images/gcp-backup-strategies/1796027170444-615577054.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backup Strategy Really Is

> 💡 **In one line**
> 
> A backup strategy is a written plan that says which data you copy, how often, where the copies live, how long you keep them, who can delete them and how you prove that a restore actually works.

Turning on a backup checkbox is not a strategy. A strategy starts with an **inventory**: every place your company keeps data that it cannot easily recreate. For Trisha that list had five entries, and only one of them had any protection.

| Data | Where it lives | Protection before the incident |
|---|---|---|
| Orders and riders | Cloud SQL orders-db | Daily automated backups, 7 kept |
| Delivery photos | Cloud Storage bucket | Default 7 day soft delete only |
| Route engine data | 500 GB persistent disk | Nothing |
| Infrastructure | Terraform state bucket | Nothing |
| Secrets | Secret Manager | Old versions kept, never reviewed |

For each entry the strategy then answers four questions: how much data can we afford to lose (that is the RPO, covered later in this module), how fast must it come back, what disaster are we protecting against, and how will we know the backup is healthy.

---

## 2. The 3-2-1 Rule, Translated to Google Cloud

The classic rule says: keep **3** copies of data, on **2** different kinds of storage, with **1** copy somewhere else. In the cloud, "different storage" and "somewhere else" mean different regions and, more importantly, different control. A copy that the same admin account can delete in one click is not really a separate copy.

![Top row from left to right: production, meaning the disk, Cloud SQL and the bucket, in black. Layer 1, undo, using object versions and point in time recovery. Layer 2, copies, with snapshots stored in Delhi, in yellow. An arrow goes down to the second row: Layer 3, a Backup and DR vault with locked retention, in yellow, then a restore drill that is monthly and timed, in black.](../images/gcp-backup-strategies/1796027171261-171507566.png)

*Each layer covers a failure the layer above cannot. The drill proves all of them work.*

- **Layer 1, quick undo:** protects against everyday mistakes: an overwritten file, a bad `UPDATE`, a deleted object. Fast, but it lives next to production.
- **Layer 2, scheduled copies:** protects against a broken disk, a corrupted database or a zone going down. Store them in a second region.
- **Layer 3, locked vault:** protects against the scary cases: a compromised admin account, ransomware or a script that deletes backups too. Nobody, including your own owners, can delete these early.

---

## 3. Persistent Disk Snapshots and Schedules

A **snapshot** is a point in time copy of a persistent disk or Hyperdisk volume, stored in Cloud Storage infrastructure managed by Google. Snapshots are *incremental*: the first one copies all used blocks, and each later one stores only the blocks that changed. Snapshots are global resources, so you can create a new disk from one in any zone or region.

Never take snapshots by hand. Attach a **snapshot schedule**, which is a resource policy, to every disk that matters.

```bash
gcloud compute resource-policies create snapshot-schedule orders-data-4h \
  --region=asia-south1 \
  --hourly-schedule=4 \
  --start-time=00:00 \
  --max-retention-days=14 \
  --on-source-disk-delete=keep-auto-snapshots \
  --storage-location=asia-south2

gcloud compute disks add-resource-policies orders-data \
  --resource-policies=orders-data-4h \
  --zone=asia-south1-b
```

*A snapshot every 4 hours starting at 00:00 UTC, kept for 14 days, stored in Delhi, and kept even if someone deletes the disk.*

- **--hourly-schedule=4:** one snapshot every 4 hours. Use `--daily-schedule` or `--weekly-schedule` for slower changing data.
- **--start-time:** always in UTC, on the hour. 00:00 UTC is 5:30 AM IST.
- **--on-source-disk-delete=keep-auto-snapshots:** if the disk is deleted by mistake, its snapshots survive. It is the default, but write it explicitly so nobody switches it to `apply-retention-policy` without noticing.
- **--storage-location=asia-south2:** keeps the copies in another region, so a Mumbai problem does not take the backups with it.

```bash
gcloud compute snapshots list \
  --filter="sourceDisk~orders-data$" \
  --sort-by=~creationTimestamp \
  --limit=3 \
  --format="table(name,creationTimestamp.date('%Y-%m-%d %H:%M'),diskSizeGb,storageBytes)"
```

A day after attaching the schedule, the output looks like this; your names and sizes will differ.

```plaintext
NAME                                               CREATION_TIMESTAMP  DISK_SIZE_GB  STORAGE_BYTES
orders-data-asia-south1-b-20261120080012-7kq2m9xa  2026-11-20 08:00    500           2040109465
orders-data-asia-south1-b-20261120040009-p3d8w1ne  2026-11-20 04:00    500           2147483648
orders-data-asia-south1-b-20261120000011-x5c7h4tb  2026-11-20 00:00    500           1932735283
```

Each snapshot reports the full 500 GB disk size but stores only about 2 GB, because only the changed blocks are new.

![Top row from left to right: snapshot at 00:00, the first copy of 318 GB. Snapshot at 04:00 with 2 GB of changed blocks. Snapshot at 08:00 with 1.9 GB of changed blocks, in yellow. An arrow goes down to the second row: restore, creating a new disk from any snapshot, in yellow, then disk ready in any zone or region, in black.](../images/gcp-backup-strategies/1796027172066-639809976.png)

*Incremental snapshots keep storage small, yet every snapshot can restore a full disk on its own.*

> **Note**
> 
> Instant snapshots and machine images are different tools. Instant snapshots sit in the same zone as the disk and are great for a quick rollback before a risky change, but they are not off site backups. Machine images capture a whole VM, its config and all its disks, which helps when you need to rebuild a server exactly.

---

## 4. Writing the Schedule in Terraform

Trisha did not want backups to depend on someone remembering a command. The same policy goes into Terraform, so every new disk gets reviewed with its backup in the same pull request.

```hcl
resource "google_compute_resource_policy" "orders_data_4h" {
  name   = "orders-data-4h"
  region = "asia-south1"

  snapshot_schedule_policy {
    schedule {
      hourly_schedule {
        hours_in_cycle = 4
        start_time     = "00:00"
      }
    }

    retention_policy {
      max_retention_days    = 14
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }

    snapshot_properties {
      storage_locations = ["asia-south2"]
      labels = {
        app    = "route-planner"
        backup = "scheduled"
      }
    }
  }
}

resource "google_compute_disk_resource_policy_attachment" "orders_data" {
  name = google_compute_resource_policy.orders_data_4h.name
  disk = "orders-data"
  zone = "asia-south1-b"
}
```

*The policy and its attachment.*

---

## 5. Cloud SQL and Cloud Storage Backups

#### Cloud SQL: more retention and point in time recovery

Automated backups are only half the story. With **point in time recovery** (PITR), Cloud SQL also keeps transaction logs, so you can restore to any second inside the log window, not just to last night.

```bash
gcloud sql instances patch orders-db \
  --backup-start-time=20:30 \
  --retained-backups-count=30 \
  --enable-point-in-time-recovery \
  --retained-transaction-log-days=7
```

*Backups start at 20:30 UTC (2 AM IST), 30 are kept, and 7 days of logs allow restores to any second in that week.*

#### Cloud Storage: versioning plus soft delete

New buckets get a 7 day soft delete policy by default, which lets you restore deleted objects. **Object versioning** also keeps old versions when a file is overwritten. Trisha turned on both and capped old versions with a lifecycle rule so storage costs stayed predictable.

```json
{
  "lifecycle": {
    "rule": [
      {
        "action": { "type": "Delete" },
        "condition": { "isLive": false, "daysSinceNoncurrentTime": 30 }
      }
    ]
  }
}
```

*lifecycle.json: delete old (noncurrent) versions 30 days after they were replaced. Live objects are never touched.*

```bash
gcloud storage buckets update gs://pune-pod-photos \
  --versioning \
  --soft-delete-duration=30d \
  --lifecycle-file=lifecycle.json
```

---

## 6. Backup Vaults: Protection From Your Own Admins

Every copy so far lives in the same project as production. If an attacker gets a project owner's credentials, they can delete the snapshots, the bucket and the Cloud SQL instance in a few minutes. Layer 3 exists for that case.

**Google Cloud Backup and DR** can store backups of Compute Engine VMs, disks and Cloud SQL instances in a **backup vault**. A vault lives in Google managed storage outside your project, and you set a **minimum enforced retention** on it. Until that period ends, nobody can delete the backup, not even the person who created the vault. You describe what to protect with a **backup plan**: how often, how long and which vault.

> 💡 **The question to ask**
> 
> For every backup, ask: if the most powerful account in this project were stolen tonight, would this copy survive? If the answer is no, that copy protects you from accidents but not from attacks.

| Tool | Protects | Best for | Survives project compromise? |
|---|---|---|---|
| Snapshot schedules | Persistent Disk, Hyperdisk | Frequent disk copies, cheap | No, unless copied elsewhere |
| Cloud SQL backups and PITR | Cloud SQL databases | Restoring to any second | No |
| Versioning and soft delete | Cloud Storage objects | Undoing overwrites and deletes | No |
| Backup for GKE | GKE workloads and volumes | Restoring namespaces or clusters | No |
| Backup and DR with a vault | VMs, disks, Cloud SQL and more | Locked, long term copies | Yes, retention is enforced |

---

## 7. Trisha's Strategy, Replayed Properly

Trisha added a small check that runs every hour from a Linux job runner and fails loudly when the newest snapshot is too old.

```bash
#!/usr/bin/env bash
set -euo pipefail

DISK="orders-data"
MAX_AGE_HOURS=5

latest=$(gcloud compute snapshots list \
  --filter="sourceDisk~${DISK}\$" \
  --sort-by=~creationTimestamp \
  --limit=1 \
  --format="value(creationTimestamp)")

if [[ -z "${latest}" ]]; then
  echo "CRITICAL: no snapshot found for ${DISK}"
  exit 2
fi

age_hours=$(( ( $(date +%s) - $(date -d "${latest}" +%s) ) / 3600 ))

if (( age_hours > MAX_AGE_HOURS )); then
  echo "CRITICAL: newest snapshot of ${DISK} is ${age_hours}h old"
  exit 2
fi

echo "OK: newest snapshot of ${DISK} is ${age_hours}h old (${latest})"
```

*check-backups.sh. It uses GNU date, so run it on Linux or Cloud Shell, not on a Mac.*

```plaintext
OK: newest snapshot of orders-data is 2h old (2026-11-20T08:00:12.345-08:00)
```

Then came the part that matters most: the first restore drill. Restores always go to a *new* disk or instance, never over production.

```bash
gcloud compute disks create orders-data-drill \
  --source-snapshot=orders-data-asia-south1-b-20261120080012-7kq2m9xa \
  --zone=asia-south1-c \
  --type=pd-balanced

gcloud sql instances clone orders-db orders-db-drill \
  --point-in-time="2026-11-20T09:15:00.000Z"
```

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/routeplan-prod/zones/asia-south1-c/disks/orders-data-drill].
NAME               ZONE           SIZE_GB  TYPE         STATUS
orders-data-drill  asia-south1-c  500      pd-balanced  READY
```

The whole plan, in the order Trisha rolled it out:

1. **Inventory:** list every data store and an owner for each.
2. **Schedule:** attach snapshot schedules to every stateful disk, through Terraform.
3. **Deepen:** enable Cloud SQL PITR with 30 backups, and bucket versioning with 30 day soft delete.
4. **Separate:** store snapshots in asia-south2 and send weekly backups to a Backup and DR vault with 30 day enforced retention.
5. **Watch:** alert when the newest backup is older than the schedule allows.
6. **Prove:** run a timed restore drill every month and write down the result.

The first drill brought the 500 GB route engine disk back in a different zone in 11 minutes, and the Cloud SQL clone was ready in 26. A month later a bad deploy wiped half the map tiles, and the team restored them from a 4 hour old snapshot before the morning dispatch even started.

---

## 8. Common Myths

**✅ Pros**

- Reality: automated backups are one layer; disks, buckets and state files need their own.
- Reality: a backup is only proven when you restore it and the app works.
- Reality: copies in the same project fall with the project; use a vault or a separate project.
- Reality: incremental snapshots make frequent copies cheap, often a few GB each.

**❌ Cons**

- Myth: Cloud SQL backs up automatically, so we are covered.
- Myth: if the backup job shows success, the backup works.
- Myth: snapshots in our project are safe from attackers.
- Myth: frequent backups will blow up the cloud bill.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only backing up the database | Disks and buckets are lost with no copy | Inventory every data store first |
| apply-retention-policy on critical disks | Snapshots of a deleted disk expire on schedule | Use keep-auto-snapshots |
| Backups in the same region only | A regional problem hits data and copies | Store snapshots in a second region |
| Never testing a restore | Missing data found during a real outage | Monthly timed restore drill |
| Restoring over production | One mistake destroys the only good copy | Restore to a new disk or instance |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you back up a GCP workload? | Inventory, snapshots, Cloud SQL PITR, bucket versioning, vault, drills |
| How do GCP snapshots work? | Incremental, global, schedules as resource policies, storage location |
| What is the 3-2-1 rule in the cloud? | Multiple copies, second region, separate control or project |
| How do you protect backups from ransomware? | Backup vault with enforced retention, separate access, alerts |
| How do you know backups work? | Freshness alerts plus regular timed restores into new resources |

#### A weak answer and a strong one

> We enable automated backups on Cloud SQL and take snapshots of the VMs, so the data is safe.

> I start with an inventory of every data store and agree on how much loss each can take. Disks get snapshot schedules through Terraform, stored in a second region and kept if the disk is deleted. Cloud SQL gets PITR, buckets get versioning and soft delete, and critical systems go to a Backup and DR vault with enforced retention so a stolen admin account cannot wipe them. An alert fires if a backup is late, and we run a timed restore drill every month. Our last one brought a 500 GB disk back in 11 minutes.

---

## 11. Try This Today

This fits in the Compute Engine free tier, which includes one e2-micro VM and 5 GB-month of snapshot storage in us-central1, us-west1 and us-east1.

- **Create:** an e2-micro VM in us-central1 with a 10 GB standard boot disk, then write a file with `echo hello | sudo tee /var/tmp/proof.txt`.
- **Schedule:** create a daily snapshot schedule with `--max-retention-days=3` and `keep-auto-snapshots`, and attach it to the boot disk.
- **Snapshot now:** run `gcloud compute snapshots create` on the disk so you do not wait a day.
- **Restore:** create a new disk from the snapshot, attach it to the VM, mount it and check that `proof.txt` is there.
- **Clean up:** delete the extra disk, the snapshots and the schedule so nothing keeps costing money.

---

## 12. Key Takeaways

- A backup strategy covers every data store: what, how often, where, how long, who can delete and how it is tested.
- Use layers: quick undo, scheduled copies in a second region, and a locked vault that survives a stolen admin account.
- Snapshot schedules are incremental, cheap and should always keep snapshots when the disk is deleted.
- Cloud SQL needs PITR and longer retention; buckets need versioning and soft delete.
- A backup counts only after a timed restore into a new resource has worked.
- Next up is **Disaster Recovery Strategies**, which shows how backups, replicas and standby regions combine into a plan for losing a whole region.
