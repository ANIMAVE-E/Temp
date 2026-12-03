# Glacier

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-glacier

Samar ran the cloud side of a diagnostic lab chain in Hyderabad with 46 collection centres. Every MRI, CT and X ray scan went into one S3 bucket in the Mumbai Region as DICOM files. The lab's policy was to keep every scan for ten years. After four years the bucket held 180 TB, all of it in S3 Standard, and the monthly AWS bill for that one bucket had crossed ₹3.7 lakh. The finance head asked a simple question in a review: how many of these files does anyone actually open?

Samar checked the S3 server access logs. More than 95% of reads were for scans less than 30 days old. Scans older than a year were opened maybe twenty times a month, usually when a patient came back for a follow up. Samar's first fix was a lifecycle rule that pushed everything older than 30 days straight into Glacier Deep Archive. The next week a radiologist needed a two month old scan for a returning patient, the restore took eleven hours, and the patient went home without a report. Samar had saved money and broken the service at the same time.

![Map of this topic. A black header node, Glacier, points to six parts in a dashed box. Three classes: Instant, Flexible and Deep. Restoring objects: tiers and waits. Lifecycle rules: let data age automatically. Samar's scan archive: cheaper and still fast. Cost traps: minimums and tiny files. And interview questions: what they really ask.](../images/aws-glacier/1796033360275-359170045.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Glacier Is

> 💡 **In one line**
> 
> Glacier is the family of Amazon S3 storage classes built for archives, data you must keep for months or years but rarely read, where you pay far less per GB in return for minimum storage periods and, for two of the classes, a restore step before you can read an object.

Glacier started in 2012 as a separate service with its own **vaults**, archive IDs and a slow job based API. Today the normal way to use it is through S3 itself. You keep the same bucket, the same keys and the same IAM policies, and you only change the **storage class** of an object. AWS treats the old vault API as legacy and points all new archive work to the S3 Glacier storage classes, so that is what this lesson covers.

The key idea is a trade. S3 Standard gives instant reads at the highest storage price. Each Glacier class lowers the price and adds a condition: a minimum number of days you are billed for, a higher charge per GB read, or a wait of minutes to hours before the data is readable.

---

## 2. The Three Glacier Storage Classes

|  | Glacier Instant Retrieval | Glacier Flexible Retrieval | Glacier Deep Archive |
|---|---|---|---|
| API name | GLACIER_IR | GLACIER | DEEP_ARCHIVE |
| First byte | Milliseconds, no restore | Minutes to hours after a restore | Hours after a restore |
| Minimum storage billed | 90 days | 90 days | 180 days |
| Small object rule | Billed as at least 128 KB | 40 KB extra metadata per object | 40 KB extra metadata per object |
| Storage price, us-east-1 approx. | $0.004 per GB month | $0.0036 per GB month | $0.00099 per GB month |
| Good for | Old data that must open instantly | Backups read a few times a year | Compliance archives, last resort copies |

For comparison, S3 Standard in us-east-1 is about $0.023 per GB month, and Mumbai prices are slightly higher across the board. Always check the S3 pricing page for your Region before you promise savings to anyone.

Notice that Instant Retrieval behaves like normal S3 for reads. A GET works straight away, you just pay more per GB read than Standard. Flexible Retrieval and Deep Archive are different: a GET fails until you restore the object.

---

## 3. How Retrieval Works

For Flexible Retrieval and Deep Archive you ask S3 to **restore** an object. S3 runs a job in the background and then makes a temporary readable copy for the number of days you asked for. The original stays in its archive class the whole time.

| Retrieval tier | Flexible Retrieval | Deep Archive | When to use it |
|---|---|---|---|
| Expedited | Usually 1 to 5 minutes | Not available | Urgent single files |
| Standard | Usually 3 to 5 hours | Within 12 hours | Normal restores, the default |
| Bulk | Usually 5 to 12 hours | Within 48 hours | Large batches where cost matters more than time |

![Restore flow in two rows. Top row: the app calls restore-object, the restore job runs in the background, highlighted in yellow, and the app waits from minutes to 48 hours. Bottom row: a temporary copy becomes readable for N days, highlighted in yellow, an event fires when the restore is completed, and finally the app downloads the object with a normal GET, shown in black.](../images/aws-glacier/1796033369914-140779450.png)

*A restore never moves the original. It creates a temporary readable copy next to it.*

You pay for the restore request, for every GB retrieved at that tier's rate, and for the temporary copy at S3 Standard rates while it exists. Bulk retrieval from Flexible Retrieval is free per GB today, which makes it the cheap choice for large planned restores.

---

## 4. Sending Data to Glacier With Lifecycle Rules

You can upload directly into a Glacier class, which is common for backups that are never read soon after writing.

```bash
aws s3 cp db-backup-2026-11-30.tar.gz s3://lab-db-backups/daily/ --storage-class DEEP_ARCHIVE
```

*Upload straight into Deep Archive. Other accepted values include GLACIER_IR and GLACIER.*

For data that is hot at first and cold later, a **lifecycle rule** is the right tool. It moves objects between classes based on age, and can delete them at the end of the retention period.

![Lifecycle ladder from top to bottom. Day 0, S3 Standard: new scans, read often. After 30 days the object moves to Glacier Instant Retrieval: millisecond reads, cheaper, highlighted in yellow. After 365 days it moves to Glacier Deep Archive: cheapest, 12 to 48 hour restore, highlighted in yellow. After 3650 days the object expires and is deleted by the rule, shown in black.](../images/aws-glacier/1796033368384-872696421.png)

*One lifecycle rule moves each scan down the ladder as it ages.*

```json
{
  "Rules": [
    {
      "ID": "scans-archive-ladder",
      "Filter": { "Prefix": "scans/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 30, "StorageClass": "GLACIER_IR" },
        { "Days": 365, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 3650 },
      "NoncurrentVersionExpiration": { "NoncurrentDays": 30 },
      "AbortIncompleteMultipartUpload": { "DaysAfterInitiation": 7 }
    }
  ]
}
```

*lifecycle.json: Standard for 30 days, Instant Retrieval until one year, Deep Archive until ten years, then delete. Old versions and stuck multipart uploads are cleaned up too.*

```bash
aws s3api put-bucket-lifecycle-configuration --bucket lab-scans-hyd --lifecycle-configuration file://lifecycle.json
```

*Apply the rule. It replaces any lifecycle configuration the bucket already had, so keep all rules in one file.*

```plaintext
{
    "TransitionDefaultMinimumObjectSize": "all_storage_classes_128K"
}
```

That output matters. By default S3 lifecycle does not transition objects smaller than 128 KB, because moving tiny objects costs more than it saves. Transitions run in the background, usually within a day or two of an object becoming eligible, so do not expect the bill to drop the same evening.

---

## 5. Restoring an Object Step by Step

Try to read an archived object without restoring it and S3 refuses. The commands below were run with AWS CLI v2 against a Deep Archive object; your names and dates will differ.

```bash
aws s3api get-object --bucket lab-scans-hyd --key scans/2024/07/HYD-88412.dcm scan.dcm
```

```plaintext
An error occurred (InvalidObjectState) when calling the GetObject operation: The operation is not valid for the object's storage class
```

#### Start the restore

```bash
aws s3api restore-object --bucket lab-scans-hyd --key scans/2024/07/HYD-88412.dcm \
  --restore-request '{"Days":3,"GlacierJobParameters":{"Tier":"Standard"}}'
```

*Days is how long the temporary copy stays readable. Tier picks the speed and price. The command prints nothing when the request is accepted.*

#### Check progress

```bash
aws s3api head-object --bucket lab-scans-hyd --key scans/2024/07/HYD-88412.dcm --query '{Class:StorageClass,Restore:Restore}'
```

```plaintext
{
    "Class": "DEEP_ARCHIVE",
    "Restore": "ongoing-request=\"true\""
}
```

A few hours later the same command shows the restore is finished and when the temporary copy expires.

```plaintext
{
    "Class": "DEEP_ARCHIVE",
    "Restore": "ongoing-request=\"false\", expiry-date=\"Thu, 03 Dec 2026 00:00:00 GMT\""
}
```

Now the `get-object` command works. The storage class still says DEEP_ARCHIVE because the original never moved. If you want the object back in Standard permanently, copy it over itself with a new storage class while the restored copy is available.

#### Restore many files in Python

```python
import boto3

s3 = boto3.client("s3", region_name="ap-south-1")
bucket = "lab-scans-hyd"
prefix = "scans/2024/07/patient-55120/"

paginator = s3.get_paginator("list_objects_v2")
for page in paginator.paginate(Bucket=bucket, Prefix=prefix):
    for obj in page.get("Contents", []):
        if obj["StorageClass"] not in ("GLACIER", "DEEP_ARCHIVE"):
            continue
        s3.restore_object(
            Bucket=bucket,
            Key=obj["Key"],
            RestoreRequest={"Days": 2, "GlacierJobParameters": {"Tier": "Bulk"}},
        )
        print("restore requested", obj["Key"])

```

*restore_patient.py: requests a Bulk restore for every archived file of one patient. For millions of objects, use S3 Batch Operations with a manifest instead of a loop.*

---

## 6. Cost Traps to Know Before You Archive

| Charge | How it works | Example |
|---|---|---|
| Minimum storage duration | Delete or move an object early and you still pay for the full minimum | A Deep Archive file deleted on day 20 is billed for 180 days |
| Transition requests | Every object moved by lifecycle is a billed request | 50 million small thumbnails can cost more to move than they save |
| Per object overhead | Flexible and Deep Archive add 40 KB of billed metadata per object | A 10 KB file is billed like 50 KB |
| Retrieval per GB | Each tier has its own price per GB restored or read | Restoring 5 TB with Expedited is far costlier than Bulk |
| Temporary copy | Restored copies are billed at Standard rates | Restoring 2 TB for 30 days adds a month of Standard storage |

> 💡 **Archive big things, not many small things**
> 
> Glacier pays off for large files kept a long time. If your data is millions of tiny files, bundle them into tar or zip archives of a few hundred MB first, then archive the bundles. Fewer objects means fewer transition requests, less metadata overhead and simpler restores.

---

## 7. Samar's Archive, Fixed Properly

After the eleven hour wait, Samar went back to the access logs and designed the archive around how doctors really used scans.

1. **Measure first:** S3 Storage Lens and the access logs showed reads by object age. Almost all reads were under 30 days, a steady trickle came from scans up to a year old, and older reads were rare and planned.
2. **Pick a class per age:** Standard for 30 days, Glacier Instant Retrieval until one year so follow up visits still open instantly, Deep Archive after that.
3. **Write one lifecycle rule:** the JSON from section 4, applied with `put-bucket-lifecycle-configuration`, with expiry at ten years.
4. **Handle old requests in the app:** when a doctor asks for a Deep Archive scan, the portal calls `restore-object` with the Standard tier and shows "ready within 12 hours".
5. **Notify, do not poll:** an S3 event notification for `s3:ObjectRestore:Completed` triggers a Lambda function that sends the doctor a link.
6. **Watch the bill:** Cost Explorer filtered by usage type showed the storage line fall over the next six weeks as transitions finished.

The monthly cost for the bucket fell from about ₹3.7 lakh to roughly ₹75,000. More importantly, no patient waited again for a follow up scan, because anything under a year old still opened in milliseconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: Glacier Instant Retrieval reads in milliseconds with no restore step at all.
- Reality: Glacier is used through normal S3 buckets, keys and IAM policies today.
- Reality: archived data has the same eleven nines durability design as S3 Standard.
- Reality: small or short lived objects can cost more in Glacier once minimums and request fees are counted.

**❌ Cons**

- Myth: every Glacier read means waiting hours.
- Myth: Glacier is a separate service with vaults you must learn first.
- Myth: cheaper storage means AWS takes less care of the data.
- Myth: moving everything to Deep Archive always saves money.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sending recent data straight to Deep Archive | Users wait up to 12 hours for files they still need | Use Instant Retrieval for data that is old but still read |
| Archiving millions of tiny files | Transition requests and metadata overhead eat the savings | Bundle files into large archives first |
| Deleting archived data early | Minimum duration charges still apply | Match the rule's expiry to the real retention period |
| Polling head-object in a tight loop | Wasted requests and noisy scripts | Use the ObjectRestore:Completed event |
| Using Expedited for big restores | A large and avoidable retrieval bill | Use Bulk for planned batch restores |
| Forgetting restore Days | The temporary copy expires before the job reads it | Set Days to cover the full processing window |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the Glacier storage classes and when you use each | Instant for rare but urgent reads, Flexible for backups, Deep Archive for compliance; minimums of 90, 90 and 180 days |
| How do you read an object in Deep Archive? | restore-object with Standard or Bulk tier, wait up to 12 or 48 hours, temporary copy, original stays archived |
| How do objects get into Glacier? | Direct upload with a storage class, or lifecycle transitions by age, plus expiration |
| Why might archiving increase cost? | Minimum duration, transition requests, 40 KB overhead, retrieval fees |
| How do you restore a million objects? | S3 Batch Operations with a manifest, Bulk tier, event notifications |

#### A weak answer and a strong one

> Glacier is cheap storage for old data, but it takes a few hours to get files back.

> Glacier is three S3 storage classes. Instant Retrieval reads in milliseconds and suits data that is old but still opened. Flexible Retrieval and Deep Archive need a restore-object call first, which creates a temporary copy after minutes to 48 hours depending on tier. I usually move data with a lifecycle rule, for example Standard for 30 days, Instant Retrieval for a year, then Deep Archive, and I check the 128 KB transition limit and minimum durations before promising savings.

The strong answer shows the candidate knows Glacier is not one thing, knows the restore mechanics and has thought about the cost traps.

---

## 11. Try This Today

This exercise costs a few paise if you use tiny files and delete them; Glacier classes are not part of the free tier, so keep the files small.

- **Create a bucket:** `aws s3 mb s3://glacier-lab-yourname-2026 --region ap-south-1`.
- **Upload into each class:** upload three small text files with `--storage-class GLACIER_IR`, `GLACIER` and `DEEP_ARCHIVE`.
- **Try reading them:** run `get-object` on each and note which one fails with InvalidObjectState.
- **Restore one:** call `restore-object` on the GLACIER file with the Expedited tier, then check `head-object` every few minutes.
- **Add a lifecycle rule:** apply a rule that moves a `logs/` prefix to GLACIER_IR after 30 days and read back the output.
- **Clean up:** delete the objects and the bucket; the Deep Archive file is billed for 180 days anyway, which is why it should be tiny.

---

## 12. Key Takeaways

- Glacier is three S3 storage classes: Instant Retrieval, Flexible Retrieval and Deep Archive.
- Instant Retrieval reads in milliseconds; the other two need restore-object and a wait of minutes to 48 hours.
- A restore creates a temporary readable copy and the original stays archived.
- Lifecycle rules move data down the ladder by age and expire it at the end of retention.
- Minimum durations, transition requests, per object overhead and retrieval fees decide whether archiving really saves money.
- Next up is **EBS**, which covers the block storage volumes that sit under your EC2 instances, from gp3 and io2 to snapshots and resizing.
