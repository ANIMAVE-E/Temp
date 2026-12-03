# Archive & Coldline Storage

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-archive-coldline-storage

Vanya was the only DevOps engineer at a lending startup in Gurugram that gave small business loans across North India. Every loan created a folder of scanned KYC documents, bank statements, signed agreements and audit logs, and the compliance team wanted all of it kept for eight years. Five years in, the bucket held 180 TB, all in the Standard storage class in `asia-south1`.

The storage line on the bill had crept up to about ₹3.5 lakh a month, and the finance head asked Vanya a simple question: how often does anyone actually open a loan file older than a year? Vanya checked the access logs. The answer was almost never. A handful of audits each year, a few legal cases, and that was it. The company was paying premium rent for files that sat untouched.

A teammate had tried a quick fix six months earlier by putting daily 200 GB database exports into Coldline and deleting them after a week. The bill went up instead of down, and nobody understood why. Vanya decided to learn the cold storage classes properly before touching 180 TB of regulated data.

![Map of this topic. A black header node reads Archive and Coldline Storage and points to six parts. Top row: the four storage classes, Standard to Archive, in yellow; minimum storage duration, 30, 90 and 365 days; and retrieval fees, the cost of reading. Bottom row: lifecycle and Autoclass, moving data automatically, in yellow; Vanya's storage bill, 180 TB of loan files; and interview questions, what they really ask, in grey.](../images/gcp-archive-coldline-storage/1796026711699-915292659.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Coldline and Archive Storage Are

> 💡 **In one line**
> 
> Coldline and Archive are Cloud Storage classes for data you rarely read: you pay much less per GB each month, but you pay a fee every time you read the data and you are billed for a minimum of 90 days (Coldline) or 365 days (Archive) even if you delete it sooner.

A **storage class** is a property of each object in a Cloud Storage bucket. It does not change where the data lives or how you reach it. The same bucket, the same `gs://` path, the same API and the same IAM rules apply. Only the pricing model changes.

This is the biggest difference from AWS. In Amazon S3, objects in the Glacier Flexible Retrieval and Glacier Deep Archive classes must be restored before you can read them, which takes minutes to hours. In Google Cloud, Coldline and Archive objects are readable in milliseconds, exactly like Standard. You just pay more for the read.

> Cold storage in Google Cloud is not slow storage. It is cheap to keep and expensive to touch.

---

## 2. The Four Storage Classes Side by Side

The prices below are approximate list prices for us-central1 at the time of writing, shown to compare the classes. Regions like asia-south1 cost somewhat more, so always check the current pricing page for your region.

| Class | Storage per GB per month | Retrieval per GB | Minimum duration | Typical use |
|---|---|---|---|---|
| Standard | about $0.020 | None | None | Live app data, websites, hot analytics |
| Nearline | about $0.010 | $0.01 | 30 days | Data read about once a month |
| Coldline | about $0.004 | $0.02 | 90 days | Backups and data read about once a quarter |
| Archive | about $0.0012 | $0.05 | 365 days | Compliance records and disaster recovery copies |

All four classes have the same 99.999999999% (eleven nines) annual durability. Availability is slightly lower for the colder classes, and operations like listing and writing cost more per request, so cold classes are a poor fit for millions of tiny files that are touched often.

---

## 3. Minimum Durations, Early Deletion and Retrieval Fees

This is what bit Vanya's teammate. Each cold class has a **minimum storage duration**. If you delete, overwrite or replace an object before that minimum, Google charges an **early deletion fee** equal to the storage cost of the remaining days.

- **Nearline:** 30 days. Delete on day 10 and you pay for 20 more days.
- **Coldline:** 90 days. Delete on day 7 and you pay for 83 more days.
- **Archive:** 365 days. Delete on day 30 and you pay for 335 more days.

The teammate's daily 200 GB exports lived 7 days in Coldline but were billed for 90. That is about 12 times the storage they actually used, so the cheaper rate never had a chance to help. For short lived data, Standard is cheaper even though its rate is higher.

> **Note**
> 
> Changing an object's storage class with a manual rewrite, for example `gcloud storage objects update --storage-class`, creates a new copy of the object. If the old copy was in a cold class and had not reached its minimum, the early deletion fee applies to it.

#### Retrieval fees: doing the maths

Every byte you read from a cold class costs a retrieval fee on top of normal operation and network charges. Here is Vanya's real scenario: an auditor asks for all 2019 loan files, which is 2 TB sitting in Archive.

```plaintext
Data read:            2 TB = 2,048 GB
Archive retrieval:    2,048 GB x $0.05 = $102.40
Same data in Standard retrieval: $0
Monthly storage saved on 2 TB by Archive vs Standard:
                      2,048 GB x ($0.020 - $0.0012) = about $38.50
```

*Rough calculation with us-central1 list prices. Egress charges are extra if the data leaves Google Cloud.*

One big audit costs about three months of savings on that 2 TB. If audits happen twice a year, Archive still wins clearly. If a nightly job scans the same files, Archive becomes far more expensive than Standard. The rule is simple: choose the class from how often the data is read, not from how old it is.

![Decision chart from top to bottom. First question, in yellow: is the data read more than once a month? If yes, use Standard, or Autoclass if unsure. If no, the next yellow question: will it be kept 90 days or more and read once a quarter or less? If no, use Nearline with a 30 day minimum. If yes, the last yellow question: will it be kept a year or more and read under once a year? If no, use Coldline with a 90 day minimum. If yes, use Archive with a 365 day minimum, shown in black.](../images/gcp-archive-coldline-storage/1796026714320-389326888.png)

*Pick the class from how often data is read and how long it is kept.*

---

## 4. Working With Storage Classes From the CLI

You can set a default class on a bucket, upload straight into a class, or change one object. These commands use `gcloud storage`, the current CLI for Cloud Storage.

```bash
gcloud storage buckets create gs://lendco-exports-cold \
  --location=asia-south1 \
  --default-storage-class=COLDLINE \
  --uniform-bucket-level-access
```

*New objects in this bucket land in Coldline unless the upload says otherwise.*

```bash
gcloud storage cp ./exports/2019-q1.tar.gz gs://lendco-loan-docs/exports/ --storage-class=ARCHIVE
gcloud storage objects update gs://lendco-loan-docs/exports/2018-q4.tar.gz --storage-class=ARCHIVE
gcloud storage ls -L gs://lendco-loan-docs/exports/2019-q1.tar.gz
```

*Upload into Archive, rewrite an existing object into Archive, then inspect the object.*

The `ls -L` output looks like this, trimmed to the useful lines; your times and sizes will differ.

```plaintext
gs://lendco-loan-docs/exports/2019-q1.tar.gz:
  Creation Time:               2026-11-30T06:12:44Z
  Update Time:                 2026-11-30T06:12:44Z
  Storage Class Update Time:   2026-11-30T06:12:44Z
  Storage Class:               ARCHIVE
  Content-Length:              8589934592
  Metageneration:              1
```

---

## 5. Lifecycle Rules: Let the Bucket Do the Work

Changing 180 TB by hand is not realistic. **Object Lifecycle Management** lets the bucket change classes and delete objects automatically based on conditions like age. Lifecycle can only move objects to a colder class, never back to a warmer one. Save this as `lifecycle.json`:

```json
{
  "rule": [
    {
      "action": {"type": "SetStorageClass", "storageClass": "COLDLINE"},
      "condition": {"age": 30, "matchesStorageClass": ["STANDARD"]}
    },
    {
      "action": {"type": "SetStorageClass", "storageClass": "ARCHIVE"},
      "condition": {"age": 365, "matchesStorageClass": ["COLDLINE"]}
    },
    {
      "action": {"type": "Delete"},
      "condition": {"age": 2922}
    }
  ]
}
```

*Coldline after 30 days, Archive after a year, delete after eight years (2922 days).*

```bash
gcloud storage buckets update gs://lendco-loan-docs --lifecycle-file=lifecycle.json
gcloud storage buckets describe gs://lendco-loan-docs --format="default(lifecycle_config)"
```

Lifecycle actions run asynchronously, so changes can take up to 24 hours to show after a rule is added. In Terraform the same policy lives on the bucket resource, which keeps it reviewed in pull requests:

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

resource "google_storage_bucket" "loan_docs" {
  name                        = "lendco-loan-docs"
  location                    = "ASIA-SOUTH1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  lifecycle_rule {
    condition {
      age                   = 30
      matches_storage_class = ["STANDARD"]
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  lifecycle_rule {
    condition {
      age                   = 365
      matches_storage_class = ["COLDLINE"]
    }
    action {
      type          = "SetStorageClass"
      storage_class = "ARCHIVE"
    }
  }

  lifecycle_rule {
    condition {
      age = 2922
    }
    action {
      type = "Delete"
    }
  }
}
```

![Timeline of one loan file in two rows. First row: day 0, upload in the Standard class. Day 30, a rule moves it to Coldline. Day 365, a rule moves it to Archive, highlighted in yellow. Second row: an audit request reads it in milliseconds. Day 2922, the Delete rule removes it, shown in black.](../images/gcp-archive-coldline-storage/1796026712878-182186327.png)

*One object's life under Vanya's lifecycle policy.*

---

## 6. Autoclass: When You Cannot Predict Access

Lifecycle rules assume you know the access pattern. When you do not, turn on **Autoclass**. It moves each object to colder classes as it goes unread and moves it back to Standard when it is read. With Autoclass there are no early deletion or retrieval fees; instead you pay a small monthly management fee per 1,000 objects.

```bash
gcloud storage buckets update gs://lendco-shared-reports \
  --enable-autoclass \
  --autoclass-terminal-storage-class=ARCHIVE
```

*The terminal class is Nearline by default. Setting ARCHIVE lets cold objects go all the way down.*

|  | Lifecycle rules | Autoclass |
|---|---|---|
| Access pattern | Known and predictable | Unknown or mixed |
| Moves data back to Standard | No | Yes, when an object is read |
| Retrieval and early deletion fees | Yes | No |
| Extra charge | None | Management fee per 1,000 objects |
| Can delete objects | Yes, with a Delete action | No, combine with lifecycle Delete rules |

---

## 7. Vanya's Plan, Step by Step

1. **Measure first:** turn on usage logs and confirm that files older than 30 days are read only during audits.
2. **Fix the exports:** keep the 7 day database exports in Standard, with a lifecycle Delete rule at age 7.
3. **Write the policy in Terraform:** Coldline at 30 days, Archive at 365 days, Delete at 2922 days.
4. **Protect the records:** add a retention policy so nobody can delete a loan file before compliance allows it.
5. **Apply and wait:** lifecycle actions take up to a day to start, then work through the existing objects.
6. **Budget for audits:** tell finance that each TB read from Archive costs roughly $50 in retrieval fees.

Two months later the loan bucket held about 20 TB in Standard, 30 TB in Coldline and 130 TB in Archive. The monthly storage line fell from about ₹3.5 lakh to about ₹85,000. The first audit after the change pulled 2 TB from Archive in a few minutes, with no restore step, for about ₹9,000 in retrieval fees.

> 💡 **What changed**
> 
> The data stayed in the same bucket, at the same paths, behind the same IAM rules, and the app code did not change. Vanya only matched each object's storage class to how often it was read, and let lifecycle rules apply that decision forever.

---

## 8. Common Myths

**✅ Pros**

- Reality: Archive objects are read in milliseconds with no restore step.
- Reality: short lived data is cheaper in Standard because of minimum durations.
- Reality: lifecycle rules only move data colder; use Autoclass to move it back automatically.
- Reality: durability is the same eleven nines in every class.

**❌ Cons**

- Myth: Archive works like a tape library and takes hours to restore.
- Myth: the coldest class is always the cheapest choice.
- Myth: lifecycle rules can promote objects back to Standard when they get busy.
- Myth: cheaper classes are less safe and may lose data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting short lived files in Coldline | Early deletion fees for the full 90 days | Use Standard with a Delete rule |
| Choosing class by age alone | Hot old data runs up retrieval fees | Choose by read frequency from access logs |
| Pointing analytics jobs at Archive | Every scan pays $0.05 per GB | Keep scanned data in Standard or BigQuery |
| Rewriting objects by hand to change class | Extra operations and possible early deletion fees | Use lifecycle rules or Autoclass |
| Millions of tiny files in cold classes | Operation costs outweigh storage savings | Bundle small files into archives first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Compare the four storage classes | Price per GB, retrieval fee, minimum duration, same API and durability |
| Is Archive like S3 Glacier? | No restore step in Google Cloud; reads are in milliseconds but cost more |
| What is early deletion? | Billing for the remaining minimum days when an object is removed early |
| Lifecycle rules vs Autoclass? | Known pattern vs unknown pattern, fees, moving back to Standard |
| How do you pick a class? | Read frequency and retention period from logs, with real cost maths |

#### A weak answer and a strong one

> Archive is the cheapest storage class, so we move all old data there to save money.

> I pick the class from read frequency and retention. Archive costs about a sixteenth of Standard per GB but charges $0.05 per GB to read and bills at least 365 days. Unlike S3 Glacier there is no restore step, reads are instant. For our loan records I used lifecycle rules in Terraform: Coldline at 30 days, Archive at a year, delete at eight years, and the storage bill dropped by about 75%.

The strong answer shows the trade off, corrects the Glacier assumption and backs the choice with numbers.

---

## 11. Try This Today

About 15 minutes in Cloud Shell, within the free tier if you use tiny files.

- **Create a bucket:** `gcloud storage buckets create gs://YOUR-NAME-cold-lab --location=us-central1`.
- **Upload twice:** copy the same small text file once normally and once with `--storage-class=ARCHIVE`, then compare them with `gcloud storage ls -L`.
- **Read it:** run `gcloud storage cat` on the Archive object and notice there is no restore wait.
- **Add a lifecycle rule:** apply the JSON from section 5 and check it with `buckets describe`.
- **Clean up:** delete the bucket. A few KB in Archive for a few days costs a fraction of a rupee even with the minimum duration.

---

## 12. Key Takeaways

- Nearline, Coldline and Archive trade a lower monthly price for retrieval fees and minimum durations of 30, 90 and 365 days.
- All classes share the same bucket, API, IAM and durability, and cold data is readable in milliseconds.
- Choose a class from how often data is read and how long it lives, then check the maths.
- Lifecycle rules move data colder and delete it on schedule; Autoclass handles unknown access patterns.
- Short lived files belong in Standard, even when they feel like backups.
- Next up is **Persistent Disk**, which covers the block storage that Compute Engine VMs boot from and keep their data on.
