# Lifecycle Rules

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lifecycle-rules

Aadhya joined a quick commerce startup in Gurugram as its second platform engineer. In the first week the CTO forwarded the AWS bill with one line: "Why is S3 ₹4.3 lakh?" Two buckets explained almost all of it. The logs bucket held 140 TB of application and CDN logs, all in S3 Standard, growing by about 6 TB a month. The backups bucket held a nightly 120 GB Postgres dump written to the same key, with versioning on, so 400 old copies were quietly sitting underneath.

There had been a fix once. A former engineer wrote a cron job on a small EC2 instance that moved old logs to Glacier every month. When that engineer left, the instance was stopped during a cost cleanup, and nobody noticed for seven months. Aadhya also found 3.4 TB of half finished multipart uploads from a backup tool that crashed every few weeks. Those parts never showed up in `aws s3 ls`, but they were billed every month.

Aadhya did not want another script that someone had to remember. S3 can do this work by itself, every day, with lifecycle rules.

![Map of this topic. A black header node, S3 Lifecycle Rules, points to six parts. Transitions, moving objects to cheaper classes. Expiration, deleting as data ages. Hidden storage, old versions and stuck uploads. Writing the rules with JSON, the CLI and Terraform. Aadhya's bill of ₹4.3 lakh a month. And interview questions, what they really ask.](../images/aws-lifecycle-rules/1796033973276-782607911.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Lifecycle Rules Are

> 💡 **In one line**
> 
> A lifecycle configuration is a set of rules on an S3 bucket that tells S3 to move objects to cheaper storage classes or delete them after a number of days, and S3 applies those rules automatically in the background every day.

Each rule has three parts: a **filter** that picks objects, a **status** of Enabled or Disabled, and one or more **actions**. A bucket can hold up to 1,000 rules. There is no server, no cron and no charge for the rules themselves; you pay only for the transition requests and the storage that results.

Days are counted from when the object was created, or from when it became noncurrent for the version actions. S3 rounds to the next midnight UTC and runs the work asynchronously, so an object may move a day or two after it becomes eligible. For expiration, billing stops once the object is eligible, even if the actual delete happens later.

---

## 2. The Actions You Can Use

| Action | What it does | Typical use |
|---|---|---|
| Transition | Moves current versions to another storage class after N days or on a date | Logs to Standard-IA at 30 days, Glacier at 90 |
| Expiration | Deletes current versions after N days; in a versioned bucket it adds a delete marker | Delete logs after the retention period |
| NoncurrentVersionTransition | Moves old versions to a cheaper class | Keep old backup versions in Standard-IA |
| NoncurrentVersionExpiration | Permanently deletes old versions after N days, optionally keeping the newest few | Stop versioned buckets from growing forever |
| ExpiredObjectDeleteMarker | Removes delete markers that have no versions left under them | Keep listings fast in versioned buckets |
| AbortIncompleteMultipartUpload | Deletes parts of uploads never completed after N days | Clean up crashed uploads, on every bucket |

Filters can match a `Prefix`, one or more object `Tag`s, an object size range with `ObjectSizeGreaterThan` and `ObjectSizeLessThan`, or a combination using `And`. An empty filter `{}` matches every object in the bucket.

---

## 3. Transitions Only Go Downhill

Lifecycle can only move objects to colder classes, never back up. A rule cannot move an object from Glacier back to Standard; for that you restore and copy it yourself.

![Life of one log file under Aadhya's rule, in two rows. First row: on day 0 it lands in Standard as a new log file. On day 30 it moves to Standard-IA because it is rarely read now. On day 90 it moves to Glacier Instant Retrieval, highlighted in yellow, for audit reads only. Second row: on day 365 it moves to Deep Archive, in grey, kept for compliance. On day 730 it expires and S3 deletes it, shown in black.](../images/aws-lifecycle-rules/1796033974027-114971700.png)

*One rule moves a log file down four steps and deletes it after two years, with no script.*

- **30 day rule for IA:** objects must be at least 30 days old before moving from Standard to Standard-IA or One Zone-IA.
- **Minimum durations still apply:** Glacier Instant Retrieval bills 90 days and Deep Archive bills 180, so plan the next step after those.
- **Small objects stay:** since September 2024, lifecycle by default does not transition objects smaller than 128 KB, because moving them usually costs more than it saves.
- **Requests cost money:** each transition is billed per 1,000 objects. Moving 50 crore tiny log lines one by one can cost more than a year of storing them.

---

## 4. Writing the Logs Rule

Aadhya's logs had a simple pattern: engineers read the last few days, the security team sometimes checked the last quarter, and the auditors needed two years. That became one rule plus a hygiene rule.

```json
{
  "Rules": [
    {
      "ID": "app-logs-tiering",
      "Status": "Enabled",
      "Filter": { "Prefix": "logs/" },
      "Transitions": [
        { "Days": 30, "StorageClass": "STANDARD_IA" },
        { "Days": 90, "StorageClass": "GLACIER_IR" },
        { "Days": 365, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 730 }
    },
    {
      "ID": "abort-stuck-uploads",
      "Status": "Enabled",
      "Filter": {},
      "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 7 }
    }
  ]
}
```

*logs-lifecycle.json: four steps for everything under logs/, and a cleanup of uploads left unfinished for 7 days.*

```bash
aws s3api put-bucket-lifecycle-configuration --bucket quickcart-logs-prod --lifecycle-configuration file://logs-lifecycle.json
aws s3api get-bucket-lifecycle-configuration --bucket quickcart-logs-prod --query 'Rules[].[ID,Status]' --output text
```

*Apply the rules with the AWS CLI v2, then list what is in place.*

```plaintext
{
    "TransitionDefaultMinimumObjectSize": "all_storage_classes_128K"
}
app-logs-tiering	Enabled
abort-stuck-uploads	Enabled
```

> **Note**
> 
> `put-bucket-lifecycle-configuration` replaces the whole configuration. If a bucket already has rules, get them first, add yours to the same file and put the full set back, or you will silently delete the old ones.

A day or two later, you can see what a rule plans for any object. S3 adds the expiry date and the rule ID to `head-object`.

```bash
aws s3api head-object --bucket quickcart-logs-prod --key logs/api/2026/03/10/api-0412.log.gz --query '{Class:StorageClass,Expiration:Expiration}'
```

```plaintext
{
    "Class": "GLACIER_IR",
    "Expiration": "expiry-date=\"Fri, 10 Mar 2028 00:00:00 GMT\", rule-id=\"app-logs-tiering\""
}
```

---

## 5. Taming a Versioned Backups Bucket

Versioning was right for the backups bucket; it protected the dumps from a bad overwrite. But without a lifecycle rule, every night added another 120 GB noncurrent version forever. The team only needed about a month of history.

![How old backup versions are cleaned up, in two rows. First row: the nightly backup PUT creates a new current version. Yesterday's dump becomes noncurrent. Once it has been noncurrent for 35 days and at least 5 newer noncurrent versions exist, highlighted in yellow, it qualifies. Second row: the version expires and is deleted for good, and the black final node shows the bucket staying flat with about 35 dumps kept.](../images/aws-lifecycle-rules/1796033974938-704396531.png)

*Noncurrent version rules turn a versioned bucket from ever growing into a fixed window.*

Aadhya manages this bucket with Terraform, using the separate lifecycle resource from AWS provider version 5.

```hcl
resource "aws_s3_bucket_lifecycle_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    id     = "old-backup-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days           = 35
      newer_noncurrent_versions = 5
    }

    expiration {
      expired_object_delete_marker = true
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
```

`newer_noncurrent_versions` is a safety net. Even if backups stop for two months, S3 keeps the 5 newest old versions instead of deleting everything older than 35 days.

To check how much is stuck in unfinished uploads before the rule cleans it, list them.

```bash
aws s3api list-multipart-uploads --bucket quickcart-db-backups --query 'Uploads[].[Key,Initiated]' --output text
```

```plaintext
postgres/orders.dump	2026-04-02T21:14:07+00:00
postgres/orders.dump	2026-06-19T21:13:52+00:00
postgres/orders.dump	2026-09-08T21:15:31+00:00
```

---

## 6. Aadhya's Rollout, Step by Step

1. **Read the access pattern:** S3 Storage Lens and CloudTrail data events showed which prefixes were read, and how old the data was.
2. **Agree on retention:** the security lead and the auditors signed off on two years for logs and 35 days of backups.
3. **Get the existing rules:** `get-bucket-lifecycle-configuration` on both buckets, so nothing old was overwritten by accident.
4. **Start with one prefix:** the rule ran on `logs/cdn/` for a week, and Aadhya checked `head-object` results and the bill.
5. **Widen it:** the full rules went in through Terraform with a pull request, so the change has a review and a history.
6. **Watch:** a weekly Cost Explorer view of S3 by usage type showed storage falling and the one time transition charge.

The first month had a spike from transition requests on 140 TB of old logs. From the second month the S3 line settled at about ₹82,000, down from ₹4.3 lakh, and the 3.4 TB of stuck uploads disappeared within a week. Nobody has to remember a cron job any more.

> 💡 **Why this lasts**
> 
> The rules live on the bucket, in Terraform, next to the data they manage. When an engineer leaves or a server is stopped, nothing changes. That is the real win over a script.

---

## 7. Common Myths

**✅ Pros**

- Reality: Expiration in a versioned bucket only adds a delete marker; you need NoncurrentVersionExpiration to free space.
- Reality: lifecycle runs asynchronously, usually within a day or two of eligibility, not at an exact time.
- Reality: transitions are billed per request, so millions of tiny objects can cost more to move than they save.
- Reality: lifecycle only moves objects to colder classes; going back needs a restore and copy.

**❌ Cons**

- Myth: an Expiration rule on a versioned bucket deletes the data.
- Myth: a rule for 30 days fires at exactly midnight on day 30.
- Myth: transitioning to a cheaper class is always free.
- Myth: a rule can move cold data back to Standard when it gets popular.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting a new config without reading the old one | Existing rules are silently removed | Get, merge and put back the full set, ideally in Terraform |
| Expiration only, on a versioned bucket | Delete markers pile up and storage does not fall | Add NoncurrentVersionExpiration and ExpiredObjectDeleteMarker |
| No AbortIncompleteMultipartUpload rule | Invisible parts are billed for years | Add a 7 day abort rule to every bucket |
| Moving data to Glacier then expiring it soon after | Minimum duration charges for 90 or 180 days | Expire after the class minimum, or skip that class |
| Rules with a typo in the prefix | Nothing happens and nobody notices | Check head-object for the rule ID after a day or two |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What can a lifecycle rule do? | Transition, expiration, noncurrent version actions, delete marker cleanup, abort incomplete uploads |
| How do you scope a rule? | Prefix, tags, object size, or And; empty filter for the whole bucket |
| Why is my versioned bucket still growing after an expiration rule? | Expiration adds delete markers; old versions need NoncurrentVersionExpiration |
| What limits apply to transitions? | Only to colder classes, 30 days before IA, 128 KB default minimum size, minimum durations, per request cost |
| How do you roll out lifecycle rules safely? | Read existing config, test one prefix, check head-object, manage in IaC, watch the bill |

#### A weak answer and a strong one

> Lifecycle rules move old data to Glacier automatically to save money.

> Lifecycle rules are per bucket rules with a filter and actions. I use transitions to step logs down from Standard to Standard-IA, Glacier Instant Retrieval and Deep Archive, and expiration to delete them at the end of retention. On versioned buckets I add NoncurrentVersionExpiration with a few newer versions kept, plus delete marker cleanup, and every bucket gets an abort rule for incomplete multipart uploads. I keep the rules in Terraform because a put replaces the whole config. That setup took an S3 bill from ₹4.3 lakh to about ₹82,000 a month.

The strong answer covers versioning, hidden storage and the replace behaviour, which are exactly the follow up questions an interviewer would ask.

---

## 10. Try This Today

This exercise costs nothing; the rule never gets the chance to move anything during the lab.

1. Create a bucket: `aws s3 mb s3://yourname-lifecycle-lab --region ap-south-1`.
2. Copy the logs JSON from section 4 into a file called `logs-lifecycle.json`.
3. Apply it with `put-bucket-lifecycle-configuration` and read it back with `get-bucket-lifecycle-configuration`.
4. Upload a file under `logs/`, wait a few minutes and run `head-object` on it to see the expiry date and rule ID.
5. Write a second rule in a new file, put only that file, and confirm the first rule is gone. Then fix it by putting both.
6. Run `aws s3api delete-bucket-lifecycle`, delete the object and remove the bucket.

---

## 11. Key Takeaways

- Lifecycle rules let S3 move and delete objects by age, every day, with no server or script.
- Transitions only go to colder classes and must respect the 30 day IA rule, minimum durations and the 128 KB default.
- In a versioned bucket, Expiration adds delete markers; NoncurrentVersionExpiration is what frees space.
- Add AbortIncompleteMultipartUpload to every bucket to stop paying for invisible upload parts.
- A put replaces the whole configuration, so keep rules in Terraform and merge before you change them.
- Next up is **Replication**, which copies objects automatically to another bucket in the same or a different Region.
