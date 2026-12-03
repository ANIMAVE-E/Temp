# Storage Classes

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-storage-classes

Saanvi was the only cloud engineer at an edtech startup in Hyderabad that ran live classes for entrance exam students. Every class recording and every scanned mock test answer sheet went into one S3 bucket. In three years the bucket had grown to 85 TB, every byte of it in S3 Standard, and the storage line on the AWS bill had crossed ₹1.9 lakh a month.

The finance head asked for that number to be halved by the next quarter. Saanvi's first idea looked obvious: move everything older than 30 days to S3 Glacier Flexible Retrieval, the cheap archive class. Saanvi tried it on one course folder of 1,200 old lecture videos on a Friday evening. Within an hour support had 40 tickets from students who saw "video unavailable". Those objects now needed a restore of several hours before anyone could read them.

Saanvi restored and copied the folder back, and still paid 90 days of Glacier minimum charges for one evening. The lesson was clear: every storage class is a trade between price, read speed and how long you promise to keep the data.

![Map of this topic. A black header node, S3 Storage Classes, points to six parts. The classes, from hot to deep archive. The real bill, which is more than the price per GB. Intelligent-Tiering, with automatic tiers. Changing a class through upload, copy and restore. Saanvi's video bill of ₹1.9 lakh a month. And interview questions, what they really ask.](../images/aws-storage-classes/1796033513307-245628965.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Storage Class Is

> 💡 **In one line**
> 
> A storage class is a property set on every S3 object that decides how much you pay per GB each month, whether you pay to read it back, how fast you can read it, how many Availability Zones hold it and how long you are billed for it at minimum.

The storage class belongs to the **object**, not the bucket. If you do not set one during upload, the object goes into `STANDARD`. For general purpose buckets, every class except One Zone classes stores data across at least three Availability Zones and is designed for 99.999999999% (eleven nines) durability.

---

## 2. The Classes Side by Side

Here are the classes you will actually choose between. Prices are approximate US East (N. Virginia) list prices per GB per month and change over time; Mumbai (ap-south-1) is somewhat higher. Always check the S3 pricing page for your Region before you plan a migration.

| Class (API name) | Storage price | First byte | Minimum days | Best for |
|---|---|---|---|---|
| S3 Standard (STANDARD) | about $0.023 | Milliseconds | None | Data read often, new uploads, website assets |
| S3 Intelligent-Tiering (INTELLIGENT_TIERING) | $0.023 down to about $0.004 by tier | Milliseconds in the default tiers | None | Unknown or changing access patterns |
| S3 Standard-IA (STANDARD_IA) | about $0.0125 | Milliseconds | 30 | Backups and files read about once a month |
| S3 One Zone-IA (ONEZONE_IA) | about $0.01 | Milliseconds | 30 | Copies you can recreate, kept in one AZ |
| S3 Glacier Instant Retrieval (GLACIER_IR) | about $0.004 | Milliseconds | 90 | Archives read once a quarter that still need instant reads |
| S3 Glacier Flexible Retrieval (GLACIER) | about $0.0036 | Minutes to hours after a restore | 90 | Archives where a wait of hours is fine |
| S3 Glacier Deep Archive (DEEP_ARCHIVE) | about $0.00099 | Within 12 to 48 hours after a restore | 180 | Compliance data kept for years and almost never read |
| S3 Express One Zone (EXPRESS_ONEZONE) | Higher than Standard | Single digit milliseconds | None | Very hot data next to compute, in directory buckets |

---

## 3. How the Bill Really Works

Saanvi's Friday mistake came from looking only at the storage price. The bill has more parts.

- **Storage per GB month:** the number everyone quotes.
- **Request charges:** PUT, COPY and LIST cost more in the IA and Glacier classes, and lifecycle transitions are billed as requests.
- **Retrieval per GB:** none for Standard and Intelligent-Tiering; the IA and Glacier classes charge for every GB read back.
- **Minimum storage duration:** remove an object early and you still pay the rest: 30 days for IA, 90 for Glacier Instant and Flexible, 180 for Deep Archive.
- **Minimum billable size:** the IA classes and Glacier Instant Retrieval bill a 4 KB thumbnail as 128 KB.
- **Archive overhead:** each Glacier Flexible or Deep Archive object adds about 40 KB of billed metadata.

> **Note**
> 
> For millions of tiny files or data read often, the cheapest class per GB is often the most expensive choice.

---

## 4. Choosing a Class on Upload and Checking It

You set the class with one flag. The commands below use the AWS CLI v2. Bucket and file names are from Saanvi's setup; replace them with yours.

```bash
aws s3 cp class12-physics-l14.mp4 s3://acadly-media-prod/recordings/2026/11/ --storage-class INTELLIGENT_TIERING
aws s3 cp mock-test-118-scans.zip s3://acadly-media-prod/answer-sheets/2026/ --storage-class DEEP_ARCHIVE
```

*The high level `aws s3 cp` command takes `--storage-class` with the API name of the class.*

```plaintext
upload: ./class12-physics-l14.mp4 to s3://acadly-media-prod/recordings/2026/11/class12-physics-l14.mp4
upload: ./mock-test-118-scans.zip to s3://acadly-media-prod/answer-sheets/2026/mock-test-118-scans.zip
```

To see the class of objects already in a bucket, ask for the `StorageClass` field in a listing.

```bash
aws s3api list-objects-v2 --bucket acadly-media-prod --prefix recordings/2024/03/ --query 'Contents[].[Key,StorageClass,Size]' --output text | head -4
```

*The first four lines are shown below; a real prefix lists many more.*

```plaintext
recordings/2024/03/class11-chem-l02.mp4	STANDARD	1288490188
recordings/2024/03/class11-chem-l03.mp4	STANDARD	1310720512
recordings/2024/03/class11-math-l07.mp4	STANDARD	1197342105
recordings/2024/03/class11-math-l08.mp4	STANDARD	1241513984
```

Every object is still in STANDARD. You can also change the class of an object that is already stored by copying it onto itself. S3 writes a new copy in the new class, so the request and any minimum duration charges of the old class apply.

```bash
aws s3 cp s3://acadly-media-prod/recordings/2024/03/class11-chem-l02.mp4 s3://acadly-media-prod/recordings/2024/03/class11-chem-l02.mp4 --storage-class STANDARD_IA
aws s3api head-object --bucket acadly-media-prod --key recordings/2024/03/class11-chem-l02.mp4 --query '{Class:StorageClass,Size:ContentLength}'
```

*Copying an object onto itself is allowed when something changes, here the storage class. `head-object` confirms the result.*

```plaintext
copy: s3://acadly-media-prod/recordings/2024/03/class11-chem-l02.mp4 to s3://acadly-media-prod/recordings/2024/03/class11-chem-l02.mp4
{
    "Class": "STANDARD_IA",
    "Size": 1288490188
}
```

For terabytes, lifecycle rules do this on a schedule; they get their own topic in this module.

---

## 5. Intelligent-Tiering: Let S3 Watch the Reads

Saanvi did not know which old lectures students would revise. A chapter on thermodynamics might sit untouched for eight months and then get 3,000 views the week before an exam. That is exactly the case S3 Intelligent-Tiering is built for.

![How S3 Intelligent-Tiering moves an object, in two rows. First row: every new object starts in Frequent Access. After 30 days without a read it moves to Infrequent Access. After 90 days without a read it moves to Archive Instant Access, highlighted in yellow. Second row, in grey because they are optional: Archive Access after 90 days or more, and Deep Archive Access after 180 days or more, which you must opt in to. The final black node says any later read moves the object back to Frequent Access.](../images/aws-storage-classes/1796033514637-501749889.png)

*The first three tiers are automatic and read in milliseconds. The two grey archive tiers are opt in and need a restore.*

Intelligent-Tiering charges a small monitoring fee per object, about $0.0025 per 1,000 objects a month, and in return there are no retrieval fees in any tier and no minimum storage duration. Objects smaller than 128 KB are not monitored, are not charged the fee and always stay in the Frequent Access tier.

The two archive tiers are off by default. You turn them on per bucket, optionally for one prefix or tag. Saanvi enabled them only for recordings nobody had opened for a full year, and kept the app aware that those objects might need a restore.

```json
{
  "Id": "archive-old-recordings",
  "Status": "Enabled",
  "Filter": { "Prefix": "recordings/" },
  "Tierings": [
    { "Days": 365, "AccessTier": "ARCHIVE_ACCESS" },
    { "Days": 730, "AccessTier": "DEEP_ARCHIVE_ACCESS" }
  ]
}
```

*it-config.json: objects under recordings/ move to Archive Access after 365 days without a read and to Deep Archive Access after 730.*

```bash
aws s3api put-bucket-intelligent-tiering-configuration --bucket acadly-media-prod --id archive-old-recordings --intelligent-tiering-configuration file://it-config.json
aws s3api list-bucket-intelligent-tiering-configurations --bucket acadly-media-prod --query 'IntelligentTieringConfigurationList[].[Id,Status]' --output text
```

```plaintext
archive-old-recordings	Enabled
```

The same setting in Terraform, with the AWS provider version 5 or later:

```hcl
resource "aws_s3_bucket_intelligent_tiering_configuration" "old_recordings" {
  bucket = aws_s3_bucket.media.id
  name   = "archive-old-recordings"
  status = "Enabled"

  filter {
    prefix = "recordings/"
  }

  tiering {
    access_tier = "ARCHIVE_ACCESS"
    days        = 365
  }

  tiering {
    access_tier = "DEEP_ARCHIVE_ACCESS"
    days        = 730
  }
}
```

---

## 6. Reading From the Glacier Archive Classes

This is what broke Saanvi's Friday test. Objects in Glacier Flexible Retrieval and Glacier Deep Archive, and objects in the opt in Intelligent-Tiering archive tiers, cannot be read with a normal GET. You first ask S3 to restore a temporary readable copy.

![Reading an archived object, in two rows. First row: an object in Glacier with StorageClass GLACIER. A plain GET fails with 403 InvalidObjectState. You call restore-object with the Standard tier for 7 days, highlighted in yellow. Second row: wait 3 to 5 hours while the restore shows ongoing-request true. A temporary copy becomes readable for 7 days, highlighted in yellow. Finally, in black, the copy expires and the archived object stays where it was.](../images/aws-storage-classes/1796033515696-703251605.png)

*A restore creates a temporary copy. The object itself never leaves the archive class.*

```bash
aws s3api restore-object --bucket acadly-media-prod --key answer-sheets/2025/mock-test-071-scans.zip --restore-request '{"Days":7,"GlacierJobParameters":{"Tier":"Standard"}}'
aws s3api head-object --bucket acadly-media-prod --key answer-sheets/2025/mock-test-071-scans.zip --query '{Class:StorageClass,Restore:Restore}'
```

*Start a restore for 7 days, then check its progress. Run the second command again a few hours later.*

```plaintext
{
    "Class": "DEEP_ARCHIVE",
    "Restore": "ongoing-request=\"true\""
}
```

When the restore finishes, the same `head-object` call shows `ongoing-request="false"` with an `expiry-date`, and a normal download works until that date. The retrieval tier sets the wait:

| Retrieval tier | Glacier Flexible Retrieval | Glacier Deep Archive |
|---|---|---|
| Expedited | Usually 1 to 5 minutes | Not available |
| Standard | Usually 3 to 5 hours | Within 12 hours |
| Bulk | Usually 5 to 12 hours, free retrieval | Within 48 hours |

Glacier Instant Retrieval is different. It is an archive class by price, but reads work in milliseconds with a normal GET, just with a higher per GB retrieval fee. Had Saanvi picked it for that course folder, no student would have noticed.

---

## 7. Saanvi's Plan, Done Properly

After the failed test Saanvi turned on S3 Storage Class Analysis and waited a month to see real read patterns per prefix. Then the plan was easy.

1. **Measure first:** old recordings were read unpredictably; old answer sheets almost never.
2. **Live classes stay hot:** the last 60 days of recordings, about 12 TB, stay in S3 Standard
3. **Old recordings go to Intelligent-Tiering:** 48 TB of past lectures, with the opt in archive tiers only after a full year without a single view.
4. **Answer sheets go to Deep Archive:** 25 TB of scans kept for disputes and audits, where a 12 hour wait is fine.
5. **Small files stay put:** 2 crore thumbnails under 50 KB stay in Standard, away from the 128 KB minimum.
6. **Fix the app:** the player now checks for `InvalidObjectState` and shows a friendly "being restored" message.

Three months later the storage line was about ₹78,000 a month, a cut of nearly 60%, and support tickets about missing videos dropped to zero.

> 💡 **Why it worked this time**
> 
> Saanvi stopped asking which class is cheapest and started asking three questions for every prefix: how often is it read, how fast must a read be, and how long will it be kept. The class fell out of the answers.

---

## 8. Common Myths

**✅ Pros**

- Reality: the cheapest class per GB can cost more once retrieval, request and minimum duration charges are counted.
- Reality: Glacier Instant Retrieval reads in milliseconds; only Flexible Retrieval and Deep Archive need a restore.
- Reality: storage class is set per object, so one bucket can mix many classes.
- Reality: Standard, the IA classes and the Glacier classes are all designed for eleven nines durability; One Zone classes lose data if that AZ is destroyed.

**❌ Cons**

- Myth: always choose the class with the lowest price per GB.
- Myth: anything called Glacier takes hours to read.
- Myth: you have to create a separate bucket for each storage class.
- Myth: cheaper classes are less durable and lose data more often.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Archiving data the app still reads with GET | Users get 403 InvalidObjectState errors | Use Glacier Instant Retrieval or Intelligent-Tiering for data that must open instantly |
| Putting millions of tiny files in Standard-IA | Each object is billed as 128 KB | Keep small objects in Standard or bundle them into larger archives |
| Moving short lived data to Glacier | You pay 90 or 180 days even after deleting it | Archive only data you will keep past the minimum duration |
| Using One Zone-IA for the only copy | An AZ failure can lose the data | Use it only for data you can recreate or have elsewhere |
| Restoring with Expedited by habit | Retrieval costs far more than needed | Use Standard or Bulk unless the business truly needs minutes |

---

## 10. Interview Questions on This Topic

Storage classes usually come up as a scenario about an S3 bill that is too high.

| Question | What a strong answer includes |
|---|---|
| What S3 storage classes do you know? | Standard, Intelligent-Tiering, Standard-IA, One Zone-IA, the three Glacier classes, Express One Zone, with one use case each |
| Standard-IA vs Glacier Instant Retrieval? | Both read in milliseconds; Glacier IR stores cheaper but has a higher retrieval fee and a 90 day minimum against 30 |
| When would you use Intelligent-Tiering? | Unknown or changing access patterns, no retrieval fee, small monitoring fee, under 128 KB not monitored |
| How do you read an object in Deep Archive? | restore-object with Standard or Bulk tier, wait up to 12 or 48 hours, read the temporary copy before it expires |
| How would you cut a large S3 bill? | Measure access with Storage Class Analysis or Storage Lens, match classes per prefix, mind minimums and object size, automate with lifecycle rules |

#### A weak answer and a strong one

> I would move old data to Glacier because it is the cheapest storage class.

> I would first measure how each prefix is read, using Storage Class Analysis for a few weeks. Data read often stays in Standard, unpredictable data goes to Intelligent-Tiering, and data we keep for years and rarely read goes to Deep Archive if a 12 hour restore is fine, or Glacier Instant Retrieval if it must open instantly. I would check object sizes and minimum durations before moving anything. At my last job this took a media bucket from about ₹1.9 lakh to ₹78,000 a month.

The second answer shows a method, names the trade offs and ends with a real result.

---

## 11. Try This Today

This uses a few small files and costs a few paise at most.

- **Create a bucket:** `aws s3 mb s3://yourname-class-lab-2026 --region ap-south-1`.
- **Upload into three classes:** upload a small file with `--storage-class` set to STANDARD, STANDARD_IA and GLACIER.
- **Check them:** run the `list-objects-v2` query from section 4.
- **Try to read the archived one:** download the GLACIER object and read the InvalidObjectState error.
- **Restore it:** run `restore-object` with the Bulk tier for 1 day and download it the next morning.
- **Clean up:** delete the objects and the bucket.

---

## 12. Key Takeaways

- A storage class is set per object and trades storage price against retrieval speed, retrieval fees and minimum duration.
- Standard for hot data, Intelligent-Tiering for unknown patterns, IA for monthly reads, Glacier classes for archives.
- Glacier Instant Retrieval reads in milliseconds; Glacier Flexible Retrieval and Deep Archive need a restore of minutes to 48 hours.
- Minimum durations of 30, 90 and 180 days and the 128 KB minimum size can turn a cheap class into an expensive one.
- Measure access first, then choose a class per prefix, then automate the moves.
- Next up is **Versioning**, which shows how S3 keeps every version of an object so an accidental overwrite or delete can be undone.
