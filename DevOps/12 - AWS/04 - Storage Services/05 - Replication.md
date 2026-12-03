# Replication

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-replication

Yuvan was the only cloud engineer at a diagnostics lab chain in Pune. Every blood test, scan and biopsy report ended up as a PDF in one S3 bucket in the Mumbai Region: about 1.4 crore files and 6.2 TB. A new hospital partner signed a contract with one hard clause. There had to be a second copy of every report in a different AWS Region, the copy could never be more than 15 minutes behind, and patient data could not leave India.

The existing answer was a cron job on a small EC2 instance that ran `aws s3 sync` to a bucket in Hyderabad at 1 AM. Just listing and comparing 1.4 crore objects took about five and a half hours. During the first disaster recovery drill, the auditor picked 200 random reports from the last week and 31 of them were missing in Hyderabad. On a bad day the copy was nearly 24 hours old, and the instance plus all those LIST calls cost about ₹9,000 a month. The auditor gave Yuvan 30 days.

S3 already had a feature built for exactly this. This lesson follows Yuvan from that failed drill to a copy that trails Mumbai by seconds.

![Map of this topic. A black header node, S3 Replication, points to six parts. Live copies, cross Region and same Region replication. How a copy happens, with the rule, the role and versions. Setting it up with the CLI, JSON and Terraform. Old objects, copied with Batch Replication. Yuvan's DR drill, from 24 hours behind to seconds. And interview questions, what they really ask.](../images/aws-replication/1796032802649-859297049.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What S3 Replication Is

> 💡 **In one line**
> 
> S3 Replication is a bucket level rule that automatically and asynchronously copies new objects, with their metadata, tags and version IDs, from a source bucket to one or more destination buckets in the same Region or a different one, in the same AWS account or another.

You do not run anything. Once a rule is in place, S3 watches the source bucket and copies each new object version on its own. Most objects arrive in the destination within seconds. There is no fixed promise on timing unless you turn on **Replication Time Control**, which is covered below.

Two things are true for every replication setup. **Versioning must be enabled on both buckets**, because S3 replicates object versions, not file names. And S3 needs an **IAM role** it can assume to read from the source and write to the destination.

---

## 2. Cross Region or Same Region

There are two flavours of live replication. They use the same rule format; only the destination Region differs.

|  | Cross Region Replication (CRR) | Same Region Replication (SRR) |
|---|---|---|
| Destination | A bucket in another Region, for example ap-south-1 to ap-south-2 | A bucket in the same Region |
| Main reasons | Disaster recovery, a second Region copy for compliance, lower latency for distant users | Collecting logs from many buckets, a separate copy for an analytics team, a copy in a locked backup account |
| Extra cost | Inter Region data transfer per GB, plus storage and requests | Storage and requests only, no inter Region transfer |
| Data residency | Pick the Region carefully; Mumbai to Hyderabad keeps data in India | Data never leaves the Region |

Either type can send copies to a bucket owned by a different AWS account. Many teams replicate production data into a separate backup account, so someone who breaks into the production account still cannot touch the copies.

---

## 3. How a Copy Actually Happens

Here is the path of a single report from upload to its copy in Hyderabad.

![Flow of one object from top to bottom. The app uploads a report to reports/2026/11/r-881.pdf. It lands in the source bucket in Mumbai, which has versioning on. The replication rule, highlighted in yellow, matches the prefix reports/. S3 assumes the IAM role, which reads the object version. The object is written to the destination bucket in Hyderabad with the same version ID, also highlighted. Finally the status is updated: COMPLETED on the source object and REPLICA on the copy.](../images/aws-replication/1796032803367-961994875.png)

*Replication works on versions. The copy keeps the same key, version ID and metadata.*

- **Rule:** lives on the source bucket. It has an ID, a status, a priority and a filter on prefix or tags, so you can replicate only `reports/` and skip `tmp/`.
- **Role:** an IAM role trusted by `s3.amazonaws.com`. Without the right permissions, objects quietly end up as FAILED.
- **Status:** every source object gets a replication status of PENDING, COMPLETED or FAILED. The copy in the destination shows REPLICA.
- **Storage class:** the copy can land in a cheaper class such as STANDARD_IA or GLACIER_IR, since it is rarely read.

---

## 4. Setting It Up With the CLI

Yuvan set up the real thing in a test account first. Here are the steps in order.

1. Enable the Hyderabad Region (ap-south-2) under Account settings, since it is an opt in Region.
2. Turn on versioning for the source and destination buckets.
3. Create the IAM role with a trust policy for S3 and a permissions policy.
4. Write the replication configuration and apply it to the source bucket.
5. Upload a test object and check its replication status on both sides.

```bash
aws s3api put-bucket-versioning --bucket medilab-reports-mum \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-versioning --bucket medilab-reports-hyd --region ap-south-2 \
  --versioning-configuration Status=Enabled
aws iam create-role --role-name s3-crr-lab-reports \
  --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name s3-crr-lab-reports \
  --policy-name crr-access --policy-document file://crr-policy.json
```

*Versioning on both buckets, then the role. trust.json allows the s3.amazonaws.com service principal to call sts:AssumeRole.*

#### The role's permissions

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetReplicationConfiguration", "s3:ListBucket"],
      "Resource": "arn:aws:s3:::medilab-reports-mum"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObjectVersionForReplication",
        "s3:GetObjectVersionAcl",
        "s3:GetObjectVersionTagging"
      ],
      "Resource": "arn:aws:s3:::medilab-reports-mum/*"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:ReplicateObject", "s3:ReplicateDelete", "s3:ReplicateTags"],
      "Resource": "arn:aws:s3:::medilab-reports-hyd/*"
    }
  ]
}
```

*crr-policy.json: read the rule and object versions on the source, write replicas, delete markers and tags on the destination.*

#### The replication rule

```json
{
  "Role": "arn:aws:iam::111122223333:role/s3-crr-lab-reports",
  "Rules": [
    {
      "ID": "reports-to-hyderabad",
      "Priority": 1,
      "Status": "Enabled",
      "Filter": { "Prefix": "reports/" },
      "DeleteMarkerReplication": { "Status": "Enabled" },
      "Destination": {
        "Bucket": "arn:aws:s3:::medilab-reports-hyd",
        "StorageClass": "STANDARD_IA",
        "ReplicationTime": { "Status": "Enabled", "Time": { "Minutes": 15 } },
        "Metrics": { "Status": "Enabled", "EventThreshold": { "Minutes": 15 } }
      }
    }
  ]
}
```

*replication.json. ReplicationTime turns on Replication Time Control, and it needs Metrics enabled alongside it.*

```bash
aws s3api put-bucket-replication --bucket medilab-reports-mum \
  --replication-configuration file://replication.json
```

*This command prints nothing on success. Use get-bucket-replication to read the rule back.*

**Replication Time Control** (RTC) is the piece that answered the contract. With RTC, AWS commits that 99.99% of new objects replicate within 15 minutes, backed by a service level agreement, and you pay a small extra charge per GB replicated. Without RTC most objects still copy in seconds, but there is no promise.

#### The same rule in Terraform

```hcl
resource "aws_s3_bucket_replication_configuration" "reports" {
  depends_on = [aws_s3_bucket_versioning.source]

  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.source.id

  rule {
    id       = "reports-to-hyderabad"
    priority = 1
    status   = "Enabled"

    filter {
      prefix = "reports/"
    }

    delete_marker_replication {
      status = "Enabled"
    }

    destination {
      bucket        = aws_s3_bucket.destination.arn
      storage_class = "STANDARD_IA"

      replication_time {
        status = "Enabled"
        time {
          minutes = 15
        }
      }

      metrics {
        status = "Enabled"
        event_threshold {
          minutes = 15
        }
      }
    }
  }
}
```

*depends_on makes Terraform turn on versioning before it writes the rule, otherwise S3 rejects it.*

---

## 5. Checking That It Works

Yuvan uploaded one report and asked S3 for its status on both sides.

```bash
aws s3 cp r-881.pdf s3://medilab-reports-mum/reports/2026/11/r-881.pdf
aws s3api head-object --bucket medilab-reports-mum \
  --key reports/2026/11/r-881.pdf --query ReplicationStatus --output text
aws s3api head-object --bucket medilab-reports-hyd --region ap-south-2 \
  --key reports/2026/11/r-881.pdf --query ReplicationStatus --output text
```

*The first head-object reads the source object, the second reads the copy in Hyderabad.*

```plaintext
upload: ./r-881.pdf to s3://medilab-reports-mum/reports/2026/11/r-881.pdf
COMPLETED
REPLICA
```

Run the first check within a second or two of the upload and you will often see PENDING instead. That is normal. FAILED is the one to worry about, and the usual cause is a missing permission in the role or a KMS key the role cannot use.

For the whole bucket, the metrics turned on by the rule land in CloudWatch under the `AWS/S3` namespace: `ReplicationLatency`, `BytesPendingReplication`, `OperationsPendingReplication` and `OperationsFailedReplication`. Yuvan put an alarm on latency above 600 seconds and on any failed operation.

```bash
aws cloudwatch get-metric-statistics --namespace AWS/S3 \
  --metric-name ReplicationLatency --statistics Maximum --period 3600 \
  --start-time 2026-11-30T09:00:00Z --end-time 2026-11-30T10:00:00Z \
  --dimensions Name=SourceBucket,Value=medilab-reports-mum \
  Name=DestinationBucket,Value=medilab-reports-hyd Name=RuleId,Value=reports-to-hyderabad
```

```plaintext
{
    "Label": "ReplicationLatency",
    "Datapoints": [
        {
            "Timestamp": "2026-11-30T09:00:00+00:00",
            "Maximum": 41.0,
            "Unit": "Seconds"
        }
    ]
}
```

---

## 6. What Replicates and What Does Not

This table is where most replication surprises come from. Read it twice.

| Situation | Replicated? | Why it matters |
|---|---|---|
| New objects after the rule is saved | Yes | This is the normal live path |
| Objects that existed before the rule | No | Use S3 Batch Replication to copy them |
| A plain DELETE that adds a delete marker | Only if DeleteMarkerReplication is enabled | Choose this on purpose for each rule |
| Deleting a specific version ID | Never | Protects the copy from a malicious or accidental permanent delete |
| Lifecycle expirations and transitions | No | Set lifecycle rules on the destination separately |
| Objects that are themselves replicas | No, not by live replication | A to B to C does not chain; Batch Replication can copy replicas |
| Objects encrypted with SSE-KMS | Only when you opt in | Enable SseKmsEncryptedObjects and give a destination key |

> **Note**
> 
> Never replicating version deletes is a safety feature. If someone runs a script that permanently deletes versions in Mumbai, the Hyderabad copy keeps them. Pair this with Object Lock on the destination and the copy becomes very hard to destroy.

---

## 7. Copying Old Objects and Fixing Yuvan's Drill

A new rule only covers objects uploaded after it is saved. Yuvan's 1.4 crore older reports needed **S3 Batch Replication**, a Batch Operations job that pushes existing objects through the same rule and role.

![Two rows. First row from left to right: old objects uploaded before the rule. A manifest, highlighted, picks objects whose replication status is NONE or FAILED. A batch job, highlighted, runs the S3ReplicateObject operation. Second row: the same rule copies each object to Hyderabad. A report lists failed tasks only. The final outcome is a full copy of old and new objects.](../images/aws-replication/1796032804055-463276309.png)

*Batch Replication reuses your live rule. It only decides which existing objects to send through it.*

```bash
aws s3control create-job --account-id 111122223333 --region ap-south-1 \
  --operation '{"S3ReplicateObject":{}}' \
  --manifest-generator '{"S3JobManifestGenerator":{"ExpectedBucketOwner":"111122223333","SourceBucket":"arn:aws:s3:::medilab-reports-mum","EnableManifestOutput":false,"Filter":{"EligibleForReplication":true,"ObjectReplicationStatuses":["NONE","FAILED"]}}}' \
  --report '{"Bucket":"arn:aws:s3:::medilab-batch-reports","Prefix":"crr-backfill","Format":"Report_CSV_20180820","Enabled":true,"ReportScope":"FailedTasksOnly"}' \
  --priority 10 --role-arn arn:aws:iam::111122223333:role/s3-batch-replication \
  --no-confirmation-required
```

*The batch role needs permission to read the source, run the replication and write the report. The console offers the same job when you create a rule.*

```plaintext
{
    "JobId": "7c3e9a51-2f4b-4d8e-9a61-0b5d2c8f4e17"
}
```

The job ran over a weekend. On Monday, `OperationsFailedReplication` was zero and the completion report was empty. Yuvan switched off the old EC2 sync instance, which removed the ₹9,000 monthly bill, and the replication charges for new reports were far smaller.

At the next drill the auditor again picked 200 random reports. All 200 were in Hyderabad, with the same version IDs as Mumbai. The highest `ReplicationLatency` that week was 41 seconds, against a contract limit of 15 minutes.

> 💡 **What changed**
> 
> Yuvan stopped copying files and started describing the copy. A rule, a role and versioning replaced a nightly job that guessed what was new. S3 now copies every version as it arrives, and CloudWatch says out loud when it falls behind.

---

## 8. Common Myths

**✅ Pros**

- Reality: replication is not a backup by itself; deletes can follow if delete markers replicate, so pair it with versioning and Object Lock.
- Reality: turning on a rule copies only new objects; old ones need Batch Replication.
- Reality: replication is asynchronous; most objects take seconds, and RTC gives a 15 minute SLA.
- Reality: Same Region Replication has real uses, such as a locked copy in a separate backup account.

**❌ Cons**

- Myth: once replication is on, nothing can ever be lost.
- Myth: enabling a rule copies everything already in the bucket.
- Myth: the copy is written at the same instant as the original.
- Myth: replicating inside one Region is pointless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting versioning on the destination | S3 refuses to save the rule | Enable versioning on both buckets first |
| Expecting old objects to copy | The copy has only new files | Run a Batch Replication job once |
| Missing KMS permissions | Encrypted objects show FAILED | Opt in to SSE-KMS objects and allow the role on both keys |
| No alarm on replication metrics | Failures pile up silently for weeks | Alarm on OperationsFailedReplication and latency |
| Assuming lifecycle rules carry over | The destination grows forever | Add lifecycle rules to the destination bucket |
| Cross account copy with source ownership | Destination owner cannot read replicas | Set Owner to Destination or use bucket owner enforced |

---

## 10. Interview Questions on This Topic

Replication comes up in AWS interviews as soon as disaster recovery or compliance is mentioned.

| Question | What a strong answer includes |
|---|---|
| What are the prerequisites for S3 replication? | Versioning on both buckets, an IAM role S3 can assume, and permissions on the destination for cross account |
| CRR vs SRR? | Different Region vs same Region, DR and residency vs aggregation or account isolation, transfer cost |
| Are existing objects replicated? | No, only new ones; use S3 Batch Replication for the rest |
| Are deletes replicated? | Delete markers only if enabled; version deletes never |
| How do you guarantee replication time? | Replication Time Control, 99.99% within 15 minutes, with metrics and alarms |

#### A weak answer and a strong one

> S3 replication copies a bucket to another Region so you have a backup.

> Replication copies new object versions asynchronously to another bucket, in another Region with CRR or the same Region with SRR. It needs versioning on both sides and an IAM role. Existing objects need Batch Replication, version deletes never replicate, and for a hard RPO I would add Replication Time Control and alarm on OperationsFailedReplication. I used that to move a lab chain's report copy from 24 hours behind to under a minute.

The strong answer covers the prerequisites, the two gaps people forget and how to prove the copy is healthy, and ends with a real result.

---

## 11. Try This Today

This takes about 25 minutes and costs well under a rupee with a few tiny files. Delete everything afterwards.

- **Create:** two buckets in ap-south-1 with versioning on. Same Region keeps it free of transfer charges.
- **Replicate:** in the console, open the source bucket, go to Management, create a replication rule for the prefix `test/` and let it create a new IAM role.
- **Check:** upload a small text file under `test/`, then run `head-object` on both buckets and watch PENDING become COMPLETED and REPLICA.
- **Experiment:** upload a file outside `test/`, delete a file with and without a version ID, and note what reaches the destination.

---

## 12. Key Takeaways

- S3 Replication copies new object versions automatically, across Regions with CRR or within one with SRR.
- Versioning on both buckets and an IAM role S3 can assume are always required.
- Existing objects are not copied by a rule; S3 Batch Replication handles them.
- Version deletes never replicate, delete markers only if you enable it, lifecycle actions not at all.
- Replication Time Control plus CloudWatch alarms turns replication into a promise you can prove to an auditor.
- Next up is **Object Lock**, which makes object versions impossible to delete or overwrite for a set time, the natural partner to a replicated copy.
