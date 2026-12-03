# Storage Classes

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-storage-classes

Ahana ran the cloud platform for a logistics company in Gurugram that delivered about 90,000 parcels a day. Every delivery agent took a proof of delivery photo, and every photo went into one Cloud Storage bucket in `asia-south1`. Four years later the bucket held 140 TB, all in the Standard class, and it cost about ₹2.7 lakh every month. The finance team noticed that nobody looked at a photo after the first two weeks, except when a customer raised a dispute.

Ahana's first fix was quick and wrong. Ahana switched the default class of the database backup bucket to Archive, because Archive is the cheapest. That bucket received a 300 GB dump every night and a cron job deleted dumps after 14 days. The next bill showed early deletion charges that wiped out the saving and more, because every Archive object is billed for at least 365 days. The CFO asked for a plan that actually saved money. This lesson walks through the plan Ahana wrote.

![Map of this topic. At the top is Storage Classes. Below it are six parts: four classes, from Standard to Archive. Hidden costs, minimum storage days and retrieval fees. gcloud commands, to set and change a class. Autoclass, where Google moves objects for you. Terraform setup, with class and rules in code. And interview questions, what they really ask.](../images/gcp-storage-classes/1796026673698-959656834.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Storage Class Actually Is

> 💡 **In one line**
> 
> A storage class is a pricing and availability setting on every Cloud Storage object that trades a lower monthly price per GB for a minimum storage duration and a fee each time you read the data back.

Cloud Storage has four classes: **Standard**, **Nearline**, **Coldline** and **Archive**. The important thing to understand is what does *not* change between them. Every class uses the same API, the same `gs://` paths, the same IAM and the same eleven nines durability. Every class returns the first byte in milliseconds. There is no separate restore job and no waiting hours for Archive data, which surprises people who have used tape or other providers' deep archive tiers.

What does change is the bill. Colder classes cost less to store, more to read, and they have a minimum number of days you pay for, even if you delete the object sooner. The availability SLA is also a little lower for the colder classes.

The class belongs to each object. A bucket has a *default* storage class, which is simply the class new uploads get when the uploader does not ask for one.

---

## 2. The Four Classes Side by Side

The prices below are approximate us-central1 list prices per GB per month at the time of writing. Mumbai prices are a little higher. Always check the current Cloud Storage pricing page before you build a business case.

| Class | Storage price | Retrieval fee | Minimum duration | Typical data |
|---|---|---|---|---|
| Standard | About $0.020 | None | None | Live app files, images served to users, data being processed |
| Nearline | About $0.010 | About $0.01 per GB read | 30 days | Data read about once a month, recent backups |
| Coldline | About $0.004 | About $0.02 per GB read | 90 days | Disaster recovery copies, data read a few times a year |
| Archive | About $0.0012 | About $0.05 per GB read | 365 days | Compliance records and old logs you hope never to read |

Archive storage is roughly sixteen times cheaper than Standard to keep, but it is the most expensive to read and the least forgiving to delete early. Picking a class is really about predicting how often data will be read and how long it will live.

![Decision tree for choosing a storage class. Start in black: is the data read more than once a month? If yes, choose Standard, shown in yellow, with no minimum and no retrieval fee. If no, ask: is it read at least once a quarter? If yes, choose Nearline, with a 30 day minimum. If no, ask: is it read at least once a year? If yes, choose Coldline, with a 90 day minimum. If no, choose Archive, shown in grey, with a 365 day minimum.](../images/gcp-storage-classes/1796026679989-429998481.png)

*Start from how often the data is read, then check that it will live longer than the class minimum.*

---

## 3. The Hidden Costs: Minimum Duration and Retrieval

Two charges catch almost every team that moves to colder classes without doing the maths.

- **Early deletion:** if you delete, overwrite or move an object before its class minimum, you are charged as if it had stayed for the full minimum. A Nearline object deleted on day 10 is billed for 30 days.
- **Retrieval:** every GB you read from Nearline, Coldline or Archive has a per GB fee on top of normal operation and network charges.
- **Operations:** write and read operations also cost more in the colder classes, which matters for millions of small files.

Here is the maths behind Ahana's mistake. Each nightly backup was 300 GB and lived 14 days. In Archive, every dump was billed for 365 days instead of 14. At about $0.0012 per GB month, that is roughly 300 x 0.0012 x 12, about $4.30 per dump, versus about $2.80 for 14 days in Standard. Thirty dumps a month turned a small saving into a loss before a single restore test.

> **Note**
> 
> Rule of thumb: if data lives fewer days than a class minimum, that class is the wrong choice, no matter how cheap the per GB price looks.

---

## 4. Setting and Changing Classes With gcloud

The outputs below are from Cloud Shell in a project with a bucket called `lx-pod-photos`; your names and dates will differ.

#### Choose a class at upload time

```bash
gcloud storage cp db-2026-11-28.sql.gz gs://lx-db-backups/daily/ --storage-class=NEARLINE
```

*The flag overrides the bucket default for this upload only.*

#### Change the default for future uploads

```bash
gcloud storage buckets update gs://lx-dr-copies --default-storage-class=COLDLINE
```

*Existing objects keep their old class. Only new uploads use the new default.*

#### Change the class of existing objects

```bash
gcloud storage objects update "gs://lx-pod-photos/2023/**" --storage-class=COLDLINE
gcloud storage objects describe gs://lx-pod-photos/2023/01/04/AWB55120931.jpg --format="yaml(name,size,storage_class,storage_class_update_time)"
```

*Changing the class rewrites each object, so it counts as operations and can trigger early deletion fees on the old class.*

```plaintext
name: 2023/01/04/AWB55120931.jpg
size: 418204
storage_class: COLDLINE
storage_class_update_time: '2026-11-28T10:41:17+0000'
```

Rewriting billions of objects by hand is slow and costly. In practice teams let **lifecycle rules** or **Autoclass** move objects, which avoids the rewrite operation charges. Lifecycle rules get their own topic soon, so this lesson focuses on Autoclass.

---

## 5. Autoclass: Let Google Move Objects for You

Autoclass is a bucket setting that watches how each object is accessed and moves it between classes automatically. It is the right choice when you genuinely do not know the access pattern, which is common for user generated content like Ahana's photos.

![Autoclass flow in three rows. First row: a new upload, a photo, lands in the bucket and starts in Standard, shown in yellow, while it is being read. Second row: it moves to Nearline after 30 days unread, then to Coldline after 90 days unread. Third row: it moves to Archive after 365 days unread, and at the end, in black, any read moves it back to Standard.](../images/gcp-storage-classes/1796026682762-243088680.png)

*With the terminal class set to Archive, an unread object steps down over a year, and one read brings it back to Standard.*

```bash
gcloud storage buckets update gs://lx-pod-photos --enable-autoclass --autoclass-terminal-storage-class=ARCHIVE
gcloud storage buckets describe gs://lx-pod-photos --format="yaml(autoclass)"
```

```plaintext
autoclass:
  enabled: true
  terminalStorageClass: ARCHIVE
  terminalStorageClassUpdateTime: '2026-11-28T10:52:09.112000+00:00'
  toggleTime: '2026-11-28T10:52:09.112000+00:00'
```

- **No early deletion or retrieval fees:** objects managed by Autoclass are not charged these, which removes the biggest risk of colder classes.
- **Management fee:** there is a small monthly fee per 1,000 objects that Autoclass manages.
- **Small objects:** objects smaller than 128 KiB stay in Standard and are not charged the management fee.
- **Terminal class:** the default terminal class is Nearline. Set it to Archive only if old data is truly cold.

> 💡 **When to choose which**
> 
> If you know the pattern, such as backups kept 90 days or logs kept 7 years, write lifecycle rules. If you do not know it, such as photos where any one might be disputed, turn on Autoclass and let real access decide.

---

## 6. Storage Classes in Terraform

Ahana put both buckets in Terraform so the next quick fix could not quietly change a class in the console.

```hcl
resource "google_storage_bucket" "pod_photos" {
  name                        = "lx-pod-photos"
  location                    = "ASIA-SOUTH1"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  autoclass {
    enabled                = true
    terminal_storage_class = "ARCHIVE"
  }
}

resource "google_storage_bucket" "db_backups" {
  name                        = "lx-db-backups"
  location                    = "ASIA-SOUTH1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  lifecycle_rule {
    condition {
      age = 14
    }
    action {
      type = "Delete"
    }
  }
}
```

*Photos use Autoclass. Backups that live only 14 days stay in Standard and are deleted by a lifecycle rule.*

Notice that the backup bucket stays in Standard. With a 14 day life, Standard is the cheapest class for that data, even though its per GB price is the highest.

---

## 7. Ahana's Bill, Fixed Properly

1. **Measure first:** Ahana turned on Data Access audit logs for the bucket for two weeks and checked which prefixes were actually read. Only the last 30 days of photos and disputed orders were.
2. **Undo the mistake:** the backup bucket went back to Standard, with a 14 day delete rule instead of a cron job.
3. **Turn on Autoclass** for the photo bucket with Archive as the terminal class.
4. **Check object sizes:** photos averaged about 400 KB, comfortably above the 128 KiB cut off, so Autoclass could move them.
5. **Put it in Terraform** and require a pull request for any bucket change.
6. **Watch the trend:** a monthly Cloud Billing report grouped by SKU shows the shift from Standard to colder classes.

After the first year the photo bucket held about 20 TB in Standard and Nearline and the rest in Coldline and Archive. The monthly storage bill fell from about ₹2.7 lakh to under ₹95,000, and disputed photos still opened in the support tool in under a second.

---

## 8. Common Myths

**✅ Pros**

- Reality: all four classes return data in milliseconds through the same API.
- Reality: the cheapest class depends on how long data lives and how often it is read.
- Reality: each object has its own class; the bucket only sets a default for new uploads.
- Reality: Autoclass has no early deletion or retrieval fees, only a small management fee.

**❌ Cons**

- Myth: Archive data needs a restore job that takes hours.
- Myth: Archive is always the cheapest choice.
- Myth: changing a bucket's default class moves every existing object.
- Myth: Autoclass is risky because of surprise retrieval fees.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Archive for short lived backups | Early deletion fees for the full 365 days | Match class minimum to how long data lives |
| Coldline for data read daily by a job | Retrieval fees grow larger than the storage saving | Keep hot data in Standard |
| Changing the default and expecting old objects to move | Nothing changes for existing data | Use lifecycle rules, Autoclass or a rewrite |
| Millions of tiny files in cold classes | Operation costs dominate the bill | Bundle small files or keep them in Standard |
| Guessing without data | Savings plan does not match reality | Check access logs or usage before choosing |

---

## 10. Interview Questions on This Topic

Storage classes come up in GCP associate and professional level interviews, usually inside a cost optimisation question.

| Question | What a strong answer includes |
|---|---|
| Name the four classes and their minimums | Standard none, Nearline 30, Coldline 90, Archive 365 days |
| Is Archive data slow to read? | No, milliseconds, same API; the cost is retrieval fees, not latency |
| What is an early deletion charge? | Billed for the full minimum if deleted or rewritten sooner |
| When would you use Autoclass? | Unknown or changing access patterns; no retrieval or early deletion fees; management fee |
| Cut a 140 TB Standard bill. How? | Measure access, lifecycle rules for known patterns, Autoclass for unknown, watch billing by class |

#### A weak answer and a strong one

> I would move everything to Archive because it is the cheapest storage class.

> I would first check how often each prefix is read and how long it lives. Backups that live 14 days stay in Standard with a delete rule, because colder classes charge minimum durations. User photos with unpredictable access go on Autoclass with Archive as the terminal class, which avoids retrieval and early deletion fees. On a 140 TB photo bucket that cut our monthly storage bill by about two thirds.

The strong answer shows the candidate knows the hidden charges, uses different tools for different data and gives a measurable result.

---

## 11. Try This Today

This exercise uses tiny files, so the cost is effectively zero. Use Cloud Shell and a bucket in us-central1.

- **Create:** `gcloud storage buckets create gs://YOURNAME-classes-lab --location=us-central1 --uniform-bucket-level-access`.
- **Upload in two classes:** upload one text file normally and one with `--storage-class=COLDLINE`.
- **Compare:** run `gcloud storage ls -L` on the bucket and find the storage class line for each object.
- **Turn on Autoclass:** run the update command from section 5 and describe the bucket to confirm.
- **Clean up:** delete the bucket the same day with `gcloud storage rm --recursive`. Tiny Coldline objects cost almost nothing even with the 90 day minimum.

---

## 12. Key Takeaways

- Standard, Nearline, Coldline and Archive share one API, the same durability and millisecond reads.
- Colder classes trade a lower storage price for retrieval fees and minimum durations of 30, 90 and 365 days.
- Storage class belongs to each object; the bucket default only applies to new uploads.
- Autoclass moves objects by real access and has no retrieval or early deletion fees.
- Short lived data is usually cheapest in Standard, whatever the per GB price says.
- Next up is **Object Versioning**, which shows how to keep older copies of objects so an overwrite or delete can be undone.
