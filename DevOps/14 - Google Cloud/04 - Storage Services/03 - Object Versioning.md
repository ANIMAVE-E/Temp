# Object Versioning

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-object-versioning

Kian was a platform engineer at a payments company in Bengaluru that scored about 1.2 million transactions a day for fraud. The fraud model was retrained every Friday morning, and the training pipeline wrote the result to one fixed path in Cloud Storage: `gs://rk-ml-artifacts/models/fraud/latest/model.joblib`. The scoring service on GKE reloaded that file every 15 minutes. Simple, and it had worked for a year.

Then one Friday a data source failed quietly, the model trained on half the usual data, and the pipeline overwrote the good model with a bad one at 7:43 AM. By 9 AM the fraud catch rate had dropped from 94% to 61%. Everyone agreed the fix was to put last week's model back, and then everyone realised there was no last week's model. The overwrite had replaced it. Retraining took six hours, and the company refunded about ₹6.8 lakh in fraud that slipped through. In the postmortem Kian wrote one action item: turn on Object Versioning, and learn it properly.

![Map of this topic. At the top is Object Versioning. Below it are six parts: live and noncurrent, how versions stack up. Turning it on, with gcloud and Terraform. Restoring a version, using generation numbers. Lifecycle limits, to keep history affordable. Versioning versus soft delete, which protects what. And interview questions, what they really ask.](../images/gcp-object-versioning/1796026840557-558561606.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Object Versioning Actually Is

> 💡 **In one line**
> 
> Object Versioning is a bucket setting that keeps the previous copy of an object as a noncurrent version whenever it is overwritten or deleted, so you can read or restore any earlier generation later.

Without versioning, writing to an existing key replaces the old bytes. With versioning on, the old object is not thrown away. It stays in the bucket as a **noncurrent version**, and the new upload becomes the **live version**. Normal reads, listings and your application see only the live version, so turning versioning on changes nothing for the app.

Every write to an object gets a **generation number**, a large integer that Cloud Storage assigns and that increases with each write. The generation is how you point at one exact copy, in the form `gs://bucket/key#generation`.

> Versioning turns "we overwrote it" from a disaster into a one line copy command.

---

## 2. Live Versions, Noncurrent Versions and Deletes

Think of one key as a stack of copies. The newest copy is live; the rest are noncurrent, each with its own generation.

![One object key, models/fraud/latest/model.joblib, shown in black, with three versions under it. The live version, generation ending 207764 from 27 November, is shown in yellow. Two noncurrent versions follow: generation ending 530917 from 20 November and generation ending 418202 from 13 November. Normal reads always get the live version. Reads with a hash and generation number get an exact old copy.](../images/gcp-object-versioning/1796026841439-547813649.png)

*Normal reads see only the live version. Older versions are reached by generation number.*

- **Overwrite:** the upload becomes live and the previous live copy becomes noncurrent.
- **Delete without a generation:** the live copy becomes noncurrent and the key now has no live version. The app sees a 404, but the bytes are still there.
- **Delete with a generation:** `gcloud storage rm gs://bucket/key#generation` removes that one version. Only soft delete can bring it back, and only within its retention window.
- **Delete everything:** `gcloud storage rm --all-versions` removes the live and every noncurrent version of the matched objects.

Each noncurrent version is a full copy, billed like any other object in its storage class. Versioning a 180 MB model that changes weekly adds about 9.4 GB a year. Versioning a 2 GB file rewritten every hour adds about 48 GB a day. Section 5 shows how to keep that under control.

---

## 3. Turning Versioning On

Versioning is off by default. Turning it on only affects writes from that moment, so do it before you need it. The outputs below are from Cloud Shell; your names and timestamps will differ.

```bash
gcloud storage buckets update gs://rk-ml-artifacts --versioning
gcloud storage buckets describe gs://rk-ml-artifacts --format="value(versioning_enabled)"
```

*`--versioning` turns it on and `--no-versioning` turns it off. Turning it off keeps existing noncurrent versions.*

```plaintext
Updating gs://rk-ml-artifacts/...
  Completed 1
True
```

In Terraform, the setting is one small block on the bucket. Section 5 adds the lifecycle rules that belong with it.

```hcl
resource "google_storage_bucket" "ml_artifacts" {
  name                        = "rk-ml-artifacts"
  location                    = "ASIA-SOUTH1"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }
}
```

---

## 4. Listing and Restoring an Old Version

#### See every version of a key

```bash
gcloud storage ls --all-versions --long gs://rk-ml-artifacts/models/fraud/latest/model.joblib
```

*`--all-versions` (short form `-a`) adds noncurrent versions and prints the generation after the # sign.*

```plaintext
 188743680  2026-11-13T02:12:47Z  gs://rk-ml-artifacts/models/fraud/latest/model.joblib#1794535967418202  metageneration=1
 189204480  2026-11-20T02:14:09Z  gs://rk-ml-artifacts/models/fraud/latest/model.joblib#1795140849530917  metageneration=1
  94371840  2026-11-27T02:13:31Z  gs://rk-ml-artifacts/models/fraud/latest/model.joblib#1795745611207764  metageneration=1
TOTAL: 3 objects, 472320000 bytes (450.44MiB)
```

Look at the sizes. The live version from 27 November is half the size of the others, which is exactly the clue that the model trained on half the data. Times are in UTC, so 02:13 is 7:43 AM in India.

#### Restore by copying the old generation over the key

```bash
gcloud storage cp \
  gs://rk-ml-artifacts/models/fraud/latest/model.joblib#1795140849530917 \
  gs://rk-ml-artifacts/models/fraud/latest/model.joblib
```

*Copying inside the bucket is a server side copy, so 180 MB moves in seconds without touching your machine.*

The restore is itself a new write. The good bytes become a new live version with a new generation, and the bad model becomes noncurrent. Nothing is lost, which also keeps the bad model for the postmortem.

#### A small restore script for on call

```bash
#!/usr/bin/env bash
set -euo pipefail

obj="${1:?usage: restore-previous.sh gs://bucket/path/object}"

mapfile -t versions < <(gcloud storage ls --all-versions "$obj" | sort -t '#' -k2,2n)

if (( ${#versions[@]} < 2 )); then
  echo "No older version of $obj to restore" >&2
  exit 1
fi

previous="${versions[-2]}"
echo "Restoring $previous"
gcloud storage cp "$previous" "$obj"
gcloud storage ls --all-versions "$obj"
```

*Sorts versions by generation and copies the second newest over the key. It assumes the key still has a live version, which is true after a bad overwrite.*

> **Note**
> 
> If the key was deleted rather than overwritten, there is no live version. In that case the newest noncurrent version is the one to copy back, not the second newest.

---

## 5. Keeping History Affordable With Lifecycle Rules

Versioning without limits keeps every copy forever. The fix is a lifecycle rule that deletes noncurrent versions you no longer need. Kian wanted the last 5 models always, and older ones only for 30 days.

```hcl
resource "google_storage_bucket" "ml_artifacts" {
  name                        = "rk-ml-artifacts"
  location                    = "ASIA-SOUTH1"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      with_state                 = "ARCHIVED"
      num_newer_versions         = 5
      days_since_noncurrent_time = 30
    }
    action {
      type = "Delete"
    }
  }
}
```

*In Terraform, `ARCHIVED` means noncurrent. It is not the Archive storage class.*

All conditions inside one rule must be true together. So a noncurrent version is deleted only when it has at least 5 newer versions *and* has been noncurrent for 30 days. If the pipeline stops for two months, the last good models are still there. Two separate rules would behave very differently, because Cloud Storage deletes an object when *any* rule matches.

> 💡 **Pick the limit from your rollback window**
> 
> Ask how far back you would ever roll back, and how many bad writes could happen before someone notices. Keep enough versions to cover both, and let lifecycle delete the rest.

---

## 6. Versioning, Soft Delete and Retention Compared

Cloud Storage has three features that sound similar. They protect against different things, and they work well together.

| Feature | What it protects | How long | How you get data back |
|---|---|---|---|
| Object Versioning | Overwrites and deletes, kept as readable noncurrent versions | Until lifecycle rules or you delete them | Read or copy key#generation |
| Soft delete | Deleted and overwritten objects, hidden from normal reads | 7 days by default, up to 90 days | gcloud storage restore |
| Bucket retention policy and holds | Stops deletes and overwrites for a fixed time | The retention period you set, can be locked | Nothing to restore, the delete simply fails |

Soft delete is a short safety net that is on by default. Versioning is long term history you control and can read at any time without a restore step. Retention policies are for compliance, when the rule is that nobody may delete a record for, say, seven years.

---

## 7. Kian's Rollback, Done Properly

Three weeks after versioning went on, a schema change upstream broke training again. This time the story was very different.

![Rollback flow in two rows. First row: a bad model is written as a new live generation, shown in grey. An alert fires because the fraud catch rate drops. The on call engineer lists versions with ls all versions. Second row: copy the old generation over the live key, shown in yellow. The good model is live again in under a minute, shown in black.](../images/gcp-object-versioning/1796026842163-233112719.png)

*With versioning, the rollback is a list and a copy, not a six hour retrain.*

1. **The alert:** a Cloud Monitoring alert on the fraud catch rate fired 20 minutes after the bad model went live.
2. **The check:** `gcloud storage ls --all-versions --long` showed the new model at half the usual size.
3. **The rollback:** the on call engineer ran the restore script, which copied the previous generation back as live.
4. **The reload:** the scoring pods picked up the restored model on their next 15 minute refresh, and Kian forced it sooner with `kubectl rollout restart deployment/fraud-scorer`.
5. **The guard:** the pipeline now uploads with a generation precondition so two jobs can never silently overwrite each other.

```bash
gcloud storage cp model.joblib gs://rk-ml-artifacts/models/fraud/latest/model.joblib \
  --if-generation-match=1795748662881045
```

*The upload succeeds only if the live generation is still the one the pipeline read at the start. Otherwise it fails with HTTP 412 and nothing is overwritten.*

Total impact this time: 20 minutes of weaker scoring and no measurable fraud loss, compared with six hours and ₹6.8 lakh the first time.

---

## 8. Common Myths

**✅ Pros**

- Reality: the app keeps reading the live version, so turning versioning on needs no code change.
- Reality: a delete without a generation only hides the live copy; the bytes stay as a noncurrent version.
- Reality: every noncurrent version is billed as a full object, so lifecycle rules are part of the setup.
- Reality: versioning only protects writes made after it was turned on.

**❌ Cons**

- Myth: versioning changes the object paths the application uses.
- Myth: in a versioned bucket, gcloud storage rm destroys the data.
- Myth: old versions are stored as cheap diffs and cost almost nothing.
- Myth: turning versioning on today recovers a file overwritten yesterday.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Versioning with no lifecycle rule | Storage bill grows with every overwrite, forever | Add a noncurrent delete rule on day one |
| Two separate rules for count and age | Old versions are deleted sooner than intended | Put both conditions in one rule when you mean AND |
| Restoring by downloading and re uploading | Slow and easy to pick the wrong file | Copy key#generation inside the bucket |
| Using rm --all-versions in a hurry | Every version is gone, with only the soft delete window left | Remove only the live version or a single generation |
| Versioning a file rewritten every minute | Thousands of noncurrent copies a day | Write new keys per run, or keep only a few versions |

---

## 10. Interview Questions on This Topic

Versioning questions usually appear as a recovery scenario: someone overwrote or deleted something important, what do you do?

| Question | What a strong answer includes |
|---|---|
| What happens on overwrite in a versioned bucket? | New upload becomes live, old one becomes noncurrent with its own generation |
| How do you restore a previous version? | ls --all-versions, then cp key#generation over the key, server side |
| How do you stop versioning costs growing? | Lifecycle rule on noncurrent versions with numNewerVersions and daysSinceNoncurrentTime |
| Versioning vs soft delete? | Readable long term history versus a short hidden safety net with restore |
| How do you prevent two writers overwriting each other? | Generation preconditions such as if-generation-match |

#### A weak answer and a strong one

> Versioning keeps backups of files, so you can get them back if they are deleted.

> With versioning on, every overwrite or delete keeps the old copy as a noncurrent version with its own generation. To roll back I list versions with ls --all-versions and copy the right generation over the key, which is a server side copy. I always pair it with a lifecycle rule that keeps the last few noncurrent versions for a set number of days. That is how we rolled back a bad ML model in under a minute instead of retraining for six hours.

The strong answer explains the mechanism, the exact recovery steps, the cost control and a real result.

---

## 11. Try This Today

This uses a few tiny text files in the Always Free region us-central1, so it costs effectively nothing.

- **Create and enable:** make a bucket with `gcloud storage buckets create gs://YOURNAME-versions-lab --location=us-central1`, then turn on versioning.
- **Write three times:** upload `note.txt` three times, changing its text each time.
- **List:** run `gcloud storage ls --all-versions --long` on the key and note the generations.
- **Roll back:** copy the oldest generation over the key and read it with `gcloud storage cat`.
- **Delete and recover:** delete the key, confirm a normal `ls` shows nothing, then find it again with `--all-versions`.
- **Clean up:** run `gcloud storage rm --recursive --all-versions gs://YOURNAME-versions-lab`.

---

## 12. Key Takeaways

- Versioning keeps the old copy as a noncurrent version whenever an object is overwritten or deleted.
- Each copy has a generation number, and key#generation reads or restores that exact copy.
- Restoring is a server side copy of the old generation over the key, which creates a new live version.
- Noncurrent versions are full copies, so pair versioning with lifecycle rules from day one.
- Soft delete is a short safety net, versioning is history you control, and retention policies block deletes.
- Next up is **Lifecycle Management**, which shows how to write rules that move, expire and clean up objects automatically.
