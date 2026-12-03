# Storage Best Practices

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-storage-best-practices

Om worked as the DevOps engineer at a healthtech company in Indore that stored lab reports and X-ray images for about 400 diagnostic centres. Storage had never been anyone's priority. Then the CTO shared a chart in the Monday meeting: the AWS storage bill had crossed ₹6 lakh a month and was growing about 12% every month. The ask was simple and scary: cut it in half without losing a single patient report.

Om started digging and found three things. About 210 TB sat in S3 Standard, but access logs showed that reports were almost never opened after the first month. Around 12 TB of EBS volumes were sitting unattached, left behind by servers deleted over two years, many still on older `gp2`. And the week before, a cleanup script with a wrong prefix had deleted 9,000 report PDFs from a bucket with versioning switched off. Restoring them from a partner centre's copies took two days of apologetic phone calls.

![Map of this topic. A black header node, Storage Best Practices, points to six parts in a dashed box. Right service, choosing between S3, EBS, EFS and FSx. S3 classes and lifecycle rules. Protect data with versioning and encryption. EBS and snapshots with gp3 and AWS Backup. See what you store with Storage Lens and tags. And interview questions, what they really ask.](../images/aws-storage-best-practices/1796024414569-261331519.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Storage Best Practices Mean on AWS

> 💡 **In one line**
> 
> AWS storage best practices mean putting each kind of data on the right service and storage class, moving it to cheaper tiers automatically as it ages, protecting it from deletion and exposure, and regularly finding and removing storage nobody uses.

Storage is quiet. A server that is too small complains loudly, but a forgotten volume or a bucket full of old files just keeps billing every month. Data also grows on its own: logs, backups, uploads and snapshots pile up even when traffic is flat. That makes storage the part of an AWS bill that most often grows without anyone deciding it should.

---

## 2. Pick the Right Service First

| Service | What it is | Good for | Not for |
|---|---|---|---|
| Amazon S3 | Object storage over HTTPS | Uploads, reports, images, backups, data lakes, static sites | A disk you mount and edit in place |
| Amazon EBS | Block disk for one EC2 instance in one AZ | Boot volumes, databases you run yourself | Sharing between many servers |
| Amazon EFS | Managed NFS shared file system | Shared files across many instances or pods | Cheap long term archives |
| Amazon FSx | Managed Windows, Lustre, NetApp ONTAP and OpenZFS file systems | Windows shares, HPC, lift and shift apps | Simple object storage |
| Instance store | Local disk physically on the host | Caches and scratch space | Anything you cannot lose |

A common waste is using the wrong one: report PDFs kept on a 2 TB EBS volume behind a single server, or shared files copied to every instance instead of one EFS mount. For EFS, turn on lifecycle management so files nobody reads move to the Infrequent Access and Archive classes automatically.

---

## 3. S3 Storage Classes and Lifecycle Rules

| Storage class | Best for | Minimum storage duration | Retrieval |
|---|---|---|---|
| S3 Standard | Data read often | None | Milliseconds |
| S3 Intelligent-Tiering | Unknown or changing access patterns | None, small monitoring fee per object | Milliseconds for the default tiers |
| S3 Standard-IA | Read a few times a month | 30 days | Milliseconds, per GB retrieval fee |
| S3 Glacier Instant Retrieval | Read a few times a year, needs instant access | 90 days | Milliseconds, higher retrieval fee |
| S3 Glacier Flexible Retrieval | Backups and archives | 90 days | Minutes to hours |
| S3 Glacier Deep Archive | Compliance archives kept for years | 180 days | Usually within 12 to 48 hours |

Om's lab reports had a clear pattern: read heavily in the first month, rarely for a year, almost never after that, and kept for seven years under the company's retention policy. That is exactly what a **lifecycle rule** is for.

![Lifecycle of a lab report in two rows. Top row: S3 Standard at day 0, read often, moves to Standard-IA at day 30, then to Glacier Instant Retrieval at day 90 with millisecond reads, shown in yellow. Second row: S3 Glacier Deep Archive at day 365, where a restore takes hours, shown in yellow, and finally the object expires after 7 years, shown in black.](../images/aws-storage-best-practices/1796024417289-182849410.png)

*The same object gets cheaper to store as it gets older, with no code changes.*

```json
{
  "Rules": [
    {
      "ID": "reports-tiering",
      "Filter": { "Prefix": "reports/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "STANDARD_IA" },
        { "Days": 90, "StorageClass": "GLACIER_IR" },
        { "Days": 365, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 2555 },
      "NoncurrentVersionExpiration": { "NoncurrentDays": 30 }
    },
    {
      "ID": "abort-incomplete-uploads",
      "Filter": {},
      "Status": "Enabled",
      "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 7 }
    }
  ]
}
```

*lifecycle.json. 2555 days is seven years. The second rule cleans up parts of failed multipart uploads, which are billed but never show up in normal listings.*

```bash
aws s3api put-bucket-lifecycle-configuration \
  --bucket lab-reports-prod \
  --lifecycle-configuration file://lifecycle.json
aws s3api get-bucket-lifecycle-configuration \
  --bucket lab-reports-prod --query 'Rules[].[ID,Status]' --output text
```

```plaintext
reports-tiering	Enabled
abort-incomplete-uploads	Enabled
```

> **Note**
> 
> Each lifecycle transition is a per object request with a cost. By default S3 lifecycle rules no longer move objects smaller than 128 KB, because for tiny files the transition costs more than it saves. Millions of small files are better combined into larger archives first.

---

## 4. Protect Data from Deletion and Exposure

Lifecycle rules save money. Versioning is what would have saved Om's 9,000 reports. With **S3 Versioning** on, a delete does not remove the object. S3 adds a *delete marker* on top, and the old version stays underneath until you or a lifecycle rule removes it.

```bash
aws s3api put-bucket-versioning --bucket lab-reports-prod \
  --versioning-configuration Status=Enabled
```

*Once enabled, versioning can only be suspended, never fully turned off. That is a feature, not a bug.*

![Recovering from an accidental delete with versioning, in two rows. Top row: a script deletes the prefix reports/2026/11/. Versioning is on, shown in yellow, so S3 adds delete markers. The objects are hidden but the old versions are kept. Second row: remove the markers by deleting them by version ID, shown in yellow, and the reports are back with nothing lost, shown in black.](../images/aws-storage-best-practices/1796024418018-710680824.png)

*With versioning, a delete is reversible until the old versions expire.*

Here is how one deleted report comes back. The output is from Om's practice run on a test bucket; your version IDs will differ.

```bash
aws s3api list-object-versions --bucket lab-reports-prod \
  --prefix reports/2026/11/LR-58213.pdf \
  --query 'DeleteMarkers[].[VersionId,IsLatest]' --output text
aws s3api delete-object --bucket lab-reports-prod \
  --key reports/2026/11/LR-58213.pdf \
  --version-id 3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY
```

*Deleting the delete marker itself makes the previous version current again.*

```plaintext
3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY	True
{
    "DeleteMarker": true,
    "VersionId": "3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY"
}
```

- **Stronger protection:** S3 Object Lock in compliance mode stops anyone, even root, from deleting a version before its retention date. Use it for records you are required to keep.
- **Copies elsewhere:** S3 Replication or AWS Backup can keep a copy in another region or another account, so one compromised account cannot wipe everything.
- **Exposure:** keep Block Public Access on, use SSE-KMS with S3 Bucket Keys turned on to cut KMS request costs, and deny plain HTTP with a bucket policy.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyInsecureTransport",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::lab-reports-prod",
        "arn:aws:s3:::lab-reports-prod/*"
      ],
      "Condition": { "Bool": { "aws:SecureTransport": "false" } }
    }
  ]
}
```

*A bucket policy that rejects any request not made over TLS.*

---

## 5. EBS Volumes and Snapshots

- **Use gp3:** gp3 costs about 20% less per GB than gp2 and gives a baseline of 3,000 IOPS and 125 MB/s at any size. On gp2, a 200 GB volume gets only 600 baseline IOPS.
- **Change type in place:** Elastic Volumes lets you switch gp2 to gp3 or grow a volume while the instance keeps running.
- **Clean up:** a volume in the *available* state is attached to nothing but still billed every hour.
- **Automate snapshots:** use AWS Backup or Data Lifecycle Manager with a retention period, so old snapshots expire instead of piling up.

```bash
aws ec2 describe-volumes --filters Name=status,Values=available \
  --query 'Volumes[].[VolumeId,Size,VolumeType,CreateTime]' --output text
```

*Lists unattached volumes. Om found 61 of them in ap-south-1; three are shown.*

```plaintext
vol-0a1b2c3d4e5f60718	500	gp2	2024-06-11T09:42:17.000Z
vol-0b2c3d4e5f6071829	200	gp2	2025-01-23T14:05:51.000Z
vol-0c3d4e5f607182930	1000	gp3	2025-08-02T06:18:33.000Z
```

```bash
aws ec2 modify-volume --volume-id vol-0d4c3b2a19f8e7d6c --volume-type gp3
```

```plaintext
{
    "VolumeModification": {
        "VolumeId": "vol-0d4c3b2a19f8e7d6c",
        "ModificationState": "modifying",
        "TargetSize": 200,
        "TargetIops": 3000,
        "TargetVolumeType": "gp3",
        "TargetThroughput": 125,
        "OriginalSize": 200,
        "OriginalIops": 600,
        "OriginalVolumeType": "gp2",
        "Progress": 0,
        "StartTime": "2026-11-30T05:12:44.000Z"
    }
}
```

For backups, Om used one AWS Backup plan that picks up every resource tagged `backup=true`, so new servers are covered the moment they are tagged.

```hcl
resource "aws_backup_vault" "main" {
  name = "prod-vault"
}

resource "aws_backup_plan" "daily" {
  name = "prod-daily"

  rule {
    rule_name         = "daily-35-days"
    target_vault_name = aws_backup_vault.main.name
    schedule          = "cron(0 20 * * ? *)"

    lifecycle {
      delete_after = 35
    }
  }
}

resource "aws_backup_selection" "tagged" {
  name         = "backup-true"
  plan_id      = aws_backup_plan.daily.id
  iam_role_arn = "arn:aws:iam::111122223333:role/service-role/AWSBackupDefaultServiceRole"

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "backup"
    value = "true"
  }
}
```

*The schedule is in UTC, so 20:00 is 1:30 AM IST. Backups older than 35 days are deleted automatically.*

---

## 6. See What You Store

You cannot fix what you cannot see. **S3 Storage Lens** has a free default dashboard that shows total bytes, growth, storage class mix, noncurrent version bytes and incomplete multipart upload bytes for every bucket in the account. **S3 Inventory** gives a daily or weekly CSV or Parquet list of every object, which you can query with Athena. In Cost Explorer, group by usage type to see S3, EBS volume and snapshot costs separately, and tag every bucket and volume with an owner and environment so each rupee has a name next to it.

---

## 7. Om's Cleanup, Step by Step

1. **Measured:** used Storage Lens and Cost Explorer to rank buckets and volumes by cost.
2. **Protected first:** turned on versioning on every production bucket, with noncurrent versions expiring after 30 days.
3. **Tiered:** applied the lifecycle rule above to the reports and images prefixes.
4. **Cleaned EBS:** snapshotted the 61 unattached volumes, deleted them after a two week notice to the teams, and moved every gp2 volume to gp3.
5. **Automated backups:** one AWS Backup plan by tag, replacing a dozen hand written snapshot scripts.
6. **Tested recovery:** deleted a test prefix on purpose and brought it back from delete markers in four minutes.

> 💡 **The result**
> 
> After two months the storage bill fell from about ₹6 lakh to about ₹2.6 lakh a month. The bigger win was quieter: a wrong delete is now a four minute fix instead of two days of phone calls to partner centres.

---

## 8. Common Myths

**✅ Pros**

- Reality: S3 is cheap per GB, but hundreds of TB in the wrong class add up to lakhs every month.
- Reality: S3 is highly durable, but durability does not protect you from your own delete commands.
- Reality: Glacier Instant Retrieval reads in milliseconds; only Flexible Retrieval and Deep Archive are slow.
- Reality: snapshots are incremental, but old ones still cost money and must expire on a schedule.

**❌ Cons**

- Myth: S3 is so cheap that storage classes do not matter.
- Myth: S3 keeps 11 nines of durability, so backups and versioning are optional.
- Myth: anything in Glacier takes hours to read.
- Myth: snapshots are basically free, so keep all of them forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No versioning on important buckets | One wrong delete is permanent | Versioning plus noncurrent version expiry |
| Versioning with no lifecycle rule | Old versions pile up and double the bill | Expire noncurrent versions after a set number of days |
| Moving tiny files to Glacier classes | Transition and minimum size charges eat the savings | Tier large objects; bundle small ones first |
| Leaving unattached EBS volumes | Billed every month for nothing | Snapshot if needed, then delete |
| Staying on gp2 | Pay more for fewer baseline IOPS | Switch to gp3 in place |
| Never testing a restore | Backups fail on the day you need them | Run a restore drill every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you use S3, EBS or EFS? | Objects over HTTP, a block disk for one instance in one AZ, a shared NFS file system |
| How do you cut an S3 bill without deleting data? | Storage Lens, lifecycle transitions, Intelligent-Tiering, expire old versions and failed uploads |
| Someone deleted files from S3. Can you recover? | Yes if versioning was on: remove the delete markers; otherwise from replication or backup |
| Why gp3 over gp2? | Cheaper per GB, 3,000 IOPS baseline at any size, IOPS and throughput set separately |
| How do you manage backups across many servers? | AWS Backup plans by tag, retention rules, cross region copies, regular restore tests |

#### A weak answer and a strong one

> I would move old data to Glacier to save money and take regular backups.

> First I measure with Storage Lens and Cost Explorer. Then a lifecycle rule moves data to Standard-IA at 30 days, Glacier Instant Retrieval at 90 and Deep Archive at a year, while expiring noncurrent versions and incomplete uploads. Versioning protects against bad deletes, and AWS Backup by tag covers EBS. In my last project that took a storage bill from about ₹6 lakh to ₹2.6 lakh a month.

The strong answer measures before acting, names the exact classes and ends with a number.

---

## 11. Try This Today

A free tier friendly practice run in about 20 minutes.

- **Create:** a test bucket, enable versioning, and upload a few small files.
- **Delete:** one file with `aws s3 rm`, then list versions and remove its delete marker to bring it back.
- **Add a rule:** put the lifecycle JSON above on the bucket with a smaller expiry and read it back with `get-bucket-lifecycle-configuration`.
- **Audit EBS:** run the `describe-volumes` filter in your account and note any unattached volumes.
- **Clean up:** empty and delete the test bucket, including all versions.

---

## 12. Key Takeaways

- Put data on the right service first: S3 for objects, EBS for one instance's disk, EFS or FSx for shared files.
- Lifecycle rules move ageing S3 data to cheaper classes and expire it, with no code changes.
- Versioning turns a bad delete into a quick fix; pair it with noncurrent version expiry.
- Move gp2 to gp3, delete unattached volumes and let AWS Backup expire old snapshots.
- Storage Lens, Inventory and tags show where every rupee of storage goes.
- Next up is **Compute Best Practices**, which covers right sizing, Graviton, Spot and Savings Plans, and choosing between EC2, containers and Lambda.
