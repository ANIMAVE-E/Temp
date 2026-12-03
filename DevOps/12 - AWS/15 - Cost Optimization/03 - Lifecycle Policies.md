# Lifecycle Policies

*AWS › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lifecycle-policies

Yuvan was the DevOps engineer at an online test prep company in Hyderabad with about 9 lakh students. Everything the platform produced went into one S3 bucket: application and load balancer logs, nightly database dumps, and webcam recordings from proctored mock exams. In September the finance team flagged that S3 storage alone was costing about ₹5.3 lakh a month, and it grew by roughly 9 TB every month.

Yuvan pulled the numbers. The bucket held 240 TB, all of it in S3 Standard. About 150 TB was logs, and almost nobody opened a log older than two weeks. The nightly dump was written to the same key every night in a versioned bucket, so 31 TB of old dump versions sat silently underneath it. Another 1.4 TB was leftover parts from upload jobs that had crashed halfway. Nobody had done anything wrong. Nobody had told the data when to move or when to leave.

![Map of this topic. A black header node reads Lifecycle Policies and points to six parts in a dashed box. Anatomy of a rule, filter, transition and expire, in yellow. Versioned buckets, old versions and delete markers, in yellow. Storage classes, from Standard down to Deep Archive, in white. Beyond S3, EBS snapshots, ECR and logs, in white. Yuvan's bucket, from 5.3 to 2.1 lakh, in white. Interview questions, what they really ask, in grey.](../images/aws-lifecycle-policies/1796033610031-476093392.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Lifecycle Policy Actually Is

> 💡 **In one line**
> 
> A lifecycle policy is a set of rules attached to a bucket (or a snapshot set, image repository or log group) that automatically moves data to a cheaper storage class or deletes it once it reaches a certain age, so nobody has to clean up by hand.

Data has a life. A log line is precious for a week, useful for a month and almost never read after that. A lifecycle policy writes that knowledge down once, and AWS applies it to every object, every day.

In S3, a lifecycle configuration is one JSON (or XML) document per bucket with up to 1,000 rules. Each rule can do two kinds of things:

- **Transition actions:** move objects to a cheaper storage class after a number of days, for example Standard to Standard-IA after 30 days.
- **Expiration actions:** delete objects after a number of days, clean up old versions, remove leftover delete markers and abort multipart uploads that never finished.

---

## 2. The Storage Classes a Rule Can Move Data To

Lifecycle rules only move data downward, towards cheaper storage with slower or costlier reads. They never move an object back to Standard.

| Storage class | Name in rules | Minimum billed days | How fast you get data | Good for |
|---|---|---|---|---|
| S3 Standard | STANDARD | None | Milliseconds | Hot data read every day |
| S3 Intelligent-Tiering | INTELLIGENT_TIERING | None, small monitoring fee per object | Milliseconds for the default tiers | Access patterns you cannot predict |
| S3 Standard-IA | STANDARD_IA | 30 | Milliseconds, per GB retrieval fee | Data read a few times a month |
| S3 One Zone-IA | ONEZONE_IA | 30 | Milliseconds, stored in one AZ only | Copies you can recreate |
| S3 Glacier Instant Retrieval | GLACIER_IR | 90 | Milliseconds, higher retrieval fee | Data read about once a quarter |
| S3 Glacier Flexible Retrieval | GLACIER | 90 | Restore first, minutes to hours | Backups you rarely restore |
| S3 Glacier Deep Archive | DEEP_ARCHIVE | 180 | Restore first, up to 12 hours (48 for bulk) | Compliance archives kept for years |

Minimum billed days matter. Move an object to Glacier Instant Retrieval, delete it after 20 days, and you still pay for 90.

---

## 3. Anatomy of a Lifecycle Rule

- **ID:** a name such as `app-logs-tiering`. It shows up in object headers.
- **Filter:** which objects the rule applies to: a `Prefix`, one or more `Tag` values, `ObjectSizeGreaterThan` or `ObjectSizeLessThan`, or several of these inside `And`. An empty filter means the whole bucket.
- **Status:** `Enabled` or `Disabled`.
- **Transitions:** a list of `Days` and `StorageClass` pairs, counted from when the object was created.
- **Expiration:** `Days` or a fixed `Date` to delete current objects, or `ExpiredObjectDeleteMarker` to tidy up delete markers.
- **Noncurrent version actions:** `NoncurrentVersionTransitions` and `NoncurrentVersionExpiration`, which act on old versions in a versioned bucket.
- **AbortIncompleteMultipartUpload:** removes the parts of uploads that started but never completed, after `DaysAfterInitiation` days.

Here is how one log object travels through Yuvan's main rule. S3 counts days from the object's creation time and rounds up to the next midnight UTC.

![Timeline of one log object in two rows. First row, left to right: Day 0 in S3 Standard, a new log that is read often. Day 30 in Standard-IA, read only during debugging. Day 90 in Glacier Instant Retrieval, highlighted in yellow, used for audits and still instant. Second row: Day 400 Expiration, highlighted in yellow, where the rule deletes the object. Then a black final node: the storage bill stops, with no human involved.](../images/aws-lifecycle-policies/1796033611628-443709204.png)

*One rule, three storage classes and a clean exit. S3 does every step on its own.*

---

## 4. Writing and Applying Yuvan's Policy

Yuvan wrote three rules, one per kind of data, plus a cleanup rule for the versioned bucket.

```json
{
  "Rules": [
    {
      "ID": "app-logs-tiering",
      "Filter": { "Prefix": "app-logs/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "STANDARD_IA" },
        { "Days": 90, "StorageClass": "GLACIER_IR" }
      ],
      "Expiration": { "Days": 400 },
      "NoncurrentVersionExpiration": { "NoncurrentDays": 1 }
    },
    {
      "ID": "db-dumps-old-versions",
      "Filter": { "Prefix": "db-dumps/" },
      "Status": "Enabled",
      "NoncurrentVersionExpiration": {
        "NoncurrentDays": 30,
        "NewerNoncurrentVersions": 7
      }
    },
    {
      "ID": "proctoring-archive",
      "Filter": { "Prefix": "proctoring/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 730 },
      "NoncurrentVersionExpiration": { "NoncurrentDays": 1 }
    },
    {
      "ID": "bucket-cleanup",
      "Filter": {},
      "Status": "Enabled",
      "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 7 },
      "Expiration": { "ExpiredObjectDeleteMarker": true }
    }
  ]
}
```

*lifecycle.json. Logs step down twice and leave after 400 days, dumps keep the last week of old versions, exam videos go straight to Deep Archive, and broken uploads vanish after 7 days.*

Exam videos jump straight to Deep Archive because late disputes are rare and can wait 12 hours. Apply the file and read it back:

```bash
aws s3api put-bucket-lifecycle-configuration \
  --bucket tp-data-store \
  --lifecycle-configuration file://lifecycle.json

aws s3api get-bucket-lifecycle-configuration \
  --bucket tp-data-store \
  --query 'Rules[].[ID,Status]' --output text
```

*`put` prints nothing on success. `get` with a query lists each rule and its status.*

```plaintext
app-logs-tiering	Enabled
db-dumps-old-versions	Enabled
proctoring-archive	Enabled
bucket-cleanup	Enabled
```

> **Note**
> 
> `put-bucket-lifecycle-configuration` replaces the whole configuration. If the bucket already had rules and your file only contains the new one, the old rules are gone. Always `get` first, edit, then `put` the full set.

#### The same rules as Terraform

In a real team this belongs in code. The AWS provider has a separate lifecycle resource. Two of the four rules are shown:

```hcl
resource "aws_s3_bucket_lifecycle_configuration" "data" {
  bucket     = aws_s3_bucket.data.id
  depends_on = [aws_s3_bucket_versioning.data]

  rule {
    id     = "app-logs-tiering"
    status = "Enabled"

    filter {
      prefix = "app-logs/"
    }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    expiration {
      days = 400
    }

    noncurrent_version_expiration {
      noncurrent_days = 1
    }
  }

  rule {
    id     = "bucket-cleanup"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    expiration {
      expired_object_delete_marker = true
    }
  }
}
```

*`depends_on` makes Terraform enable versioning before it writes rules that mention noncurrent versions.*

---

## 5. Versioned Buckets: Old Versions and Delete Markers

Every overwrite in a versioned bucket keeps the old copy as a **noncurrent version**, and you pay for each one. That is how Yuvan's 2 TB of dumps became 33 TB.

![Flow of a versioned object from top to bottom. A nightly PUT to db-dumps/latest.sql.gz creates two things: a new current version, which restores use, and yesterday's copy, which becomes noncurrent and is highlighted in yellow. The noncurrent copy goes to the rule, which waits until it has been noncurrent 30 days and 7 newer versions exist. Then the black final node: the old version is deleted permanently and the space is freed.](../images/aws-lifecycle-policies/1796033613200-273310816.png)

*Each night creates one more noncurrent version. The rule keeps a safe history and removes the rest.*

Three behaviours surprise people in versioned buckets:

- **Expiration does not delete data:** on a versioned bucket, `Expiration` with `Days` only adds a delete marker on top. The real bytes become a noncurrent version, so you also need `NoncurrentVersionExpiration`, as in Yuvan's log rule.
- **NewerNoncurrentVersions keeps a history:** with 30 days and 7, a version is removed only when it has been noncurrent for 30 days and at least 7 newer noncurrent versions exist.
- **Delete markers pile up:** once every version under a marker is gone, the marker stays. `ExpiredObjectDeleteMarker` removes it. It cannot share a rule with `Expiration` `Days`, so it lives in the cleanup rule.

---

## 6. The Fine Print That Costs Money

- **Minimum durations:** Standard-IA and One Zone-IA bill at least 30 days, Glacier Instant and Flexible Retrieval 90, and Deep Archive 180. Lifecycle also refuses to move an object to Standard-IA or One Zone-IA before it is 30 days old.
- **Small objects:** since September 2024, S3 by default does not transition objects smaller than 128 KB, because moving them saves less than the request costs.
- **Transition requests:** every object moved is a billed request, charged per 1,000 objects. Millions of tiny logs can cost more to move than they save in a year.
- **Glacier overhead:** objects in Glacier Flexible Retrieval and Deep Archive carry about 40 KB of extra billed metadata each. Bundle small files first.
- **Timing:** rules run in the background and actions can lag by a day or more. For expiration, billing stops at the expiry date even if the delete happens later.

> 💡 **Ask before you write a rule**
> 
> Who reads this data, how often, and how long is it legally needed? The answers give you the transition days and the expiration day. A lifecycle rule written without those answers is just a guess with a date on it.

---

## 7. Lifecycle Beyond S3

The same idea exists for other things that quietly pile up on an AWS bill: EBS snapshots (Amazon Data Lifecycle Manager), ECR images (ECR lifecycle policies) and CloudWatch Logs, whose log groups default to Never expire. Yuvan found all three during the cleanup.

#### EBS snapshots with Data Lifecycle Manager

```json
{
  "PolicyType": "EBS_SNAPSHOT_MANAGEMENT",
  "ResourceTypes": ["VOLUME"],
  "TargetTags": [{ "Key": "backup", "Value": "daily" }],
  "Schedules": [
    {
      "Name": "daily-7",
      "CreateRule": { "Interval": 24, "IntervalUnit": "HOURS", "Times": ["21:30"] },
      "RetainRule": { "Count": 7 },
      "CopyTags": true
    }
  ]
}
```

*dlm.json. Times are in UTC, so 21:30 is 3:00 AM IST. Only the 7 newest snapshots per volume are kept.*

```bash
aws dlm create-default-role --resource-type snapshot
aws dlm create-lifecycle-policy \
  --description "Daily snapshots kept 7 days" \
  --state ENABLED \
  --execution-role-arn arn:aws:iam::111122223333:role/AWSDataLifecycleManagerDefaultRole \
  --policy-details file://dlm.json
```

*The first command creates the IAM role Data Lifecycle Manager uses. The second returns the new policy ID.*

```plaintext
{
    "PolicyId": "policy-0c41e7a9b2d36f581"
}
```

#### ECR images and CloudWatch Logs

```bash
aws ecr put-lifecycle-policy \
  --repository-name exam-api \
  --lifecycle-policy-text file://ecr-policy.json

aws logs put-retention-policy \
  --log-group-name /aws/lambda/result-mailer \
  --retention-in-days 30
```

*The ECR policy file holds rules such as "expire untagged images older than 7 days". The second command stops one log group from growing forever.*

---

## 8. Yuvan's Rollout, Done Properly

Yuvan rolled it out over two weeks:

1. **Measure:** used S3 Storage Lens to find large, rarely read prefixes.
2. **Agree on retention:** compliance confirmed logs for 400 days and exam videos for two years.
3. **Start with cleanup:** applied `bucket-cleanup` and `db-dumps-old-versions` first, since they only remove waste.
4. **Add tiering:** a week later added the log and proctoring rules, after checking object sizes.
5. **Verify:** used `head-object` to confirm storage class and expiry date.
6. **Put it in code:** moved the rules into the Terraform module for every new bucket.

```bash
aws s3api head-object --bucket tp-data-store --key app-logs/2026/08/01/api-1.log.gz
```

*Run in late November 2026 on a log written on 1 August. Your values will differ.*

```plaintext
{
    "AcceptRanges": "bytes",
    "Expiration": "expiry-date=\"Mon, 06 Sep 2027 00:00:00 GMT\", rule-id=\"app-logs-tiering\"",
    "LastModified": "2026-08-01T00:05:12+00:00",
    "ContentLength": 48213977,
    "ETag": "\"5f1c9a0be2d74c1a8d3e6b7f0a912c44\"",
    "ContentType": "application/gzip",
    "ServerSideEncryption": "AES256",
    "Metadata": {},
    "StorageClass": "GLACIER_IR"
}
```

The object is 121 days old, so it is in Glacier Instant Retrieval, and the `Expiration` header names its expiry day and rule. Two months later the bucket was 207 TB instead of 260, most of it in cheaper classes, and the monthly storage line had dropped from ₹5.3 lakh to about ₹2.1 lakh. There was a one time charge of about ₹40,000 for transition requests, paid back within the first two weeks.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: on a versioned bucket, Expiration only adds a delete marker; old versions need their own rule.
- Reality: moving tiny objects can cost more in requests than it ever saves.
- Reality: lifecycle only moves data down; getting it back to Standard means a copy or restore.
- Reality: a rule written once keeps saving money every month without anyone touching it.

**❌ Cons**

- Myth: setting Expiration on a versioned bucket deletes the data.
- Myth: moving everything to Glacier always saves money.
- Myth: lifecycle will move data back to Standard when people start reading it.
- Myth: cleaning old data is a yearly manual task.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting one new rule with put-bucket-lifecycle-configuration | All existing rules are silently replaced | Get the current config, edit it, put the full set |
| Archiving data that is deleted soon after | Minimum duration charges exceed the savings | Check minimum billed days before choosing a class |
| Forgetting noncurrent versions | Bucket keeps growing although objects look deleted | Add NoncurrentVersionExpiration to every versioned bucket |
| No AbortIncompleteMultipartUpload rule | Failed upload parts are billed forever and stay invisible in the console | Add a whole bucket rule with 7 days |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What can an S3 lifecycle rule do? | Transition between classes, expire objects, handle noncurrent versions, delete markers and incomplete uploads |
| Why might a lifecycle rule increase cost? | Minimum billed days, per object transition charges, small object overhead |
| Deleted data but the bucket did not shrink. Why? | Versioning keeps noncurrent versions; add NoncurrentVersionExpiration |
| Lifecycle or Intelligent-Tiering? | Lifecycle for predictable age based access, Intelligent-Tiering for unpredictable access |
| How do you manage EBS snapshot sprawl? | Data Lifecycle Manager policy on tagged volumes with a retain count |

#### A weak answer and a strong one

> I would set a lifecycle policy to move old data to Glacier to save money.

> First I find out how each prefix is used, with Storage Lens and access logs, and agree retention with compliance. Then I write age based rules: logs to Standard-IA at 30 days, Glacier Instant Retrieval at 90, expire at 400. On versioned buckets I add NoncurrentVersionExpiration and an AbortIncompleteMultipartUpload rule. I check minimum durations and object sizes so transitions do not cost more than they save, and I keep the rules in Terraform.

The strong answer starts with how the data is used, names real actions and their traps, and ends with code.

---

## 11. Try This Today

This costs nothing or a few paise on a free tier or credits account.

- **Create a test bucket:** with versioning on, in ap-south-1, and upload a few files under a `lab/` prefix.
- **Write a rule:** with filter prefix `lab/`, `Expiration` of 1 day, `NoncurrentVersionExpiration` of 1 day and an abort rule of 1 day.
- **Apply and inspect:** with `put-bucket-lifecycle-configuration`, then run `head-object` on a file and read the `Expiration` header.
- **Overwrite a file:** and list versions with `aws s3api list-object-versions --bucket NAME --prefix lab/`. Check again in two days to see what S3 removed.

---

## 12. Key Takeaways

- A lifecycle policy moves data to cheaper storage or deletes it by age, automatically and forever.
- Rules have a filter, transitions, expiration, noncurrent version actions and multipart cleanup.
- Minimum billed days, the 128 KB default and per object transition charges decide whether a rule really saves money.
- On versioned buckets you must expire noncurrent versions, or deleted data keeps costing you.
- The same idea covers EBS snapshots with Data Lifecycle Manager, ECR images and CloudWatch Logs retention.
- Next up is **S3 Cost Optimization**, which looks at every other S3 cost lever: picking classes at upload, Intelligent-Tiering, request and transfer charges, and Storage Lens.
