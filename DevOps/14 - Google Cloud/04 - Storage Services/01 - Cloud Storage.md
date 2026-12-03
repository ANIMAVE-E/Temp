# Cloud Storage

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-storage

Samar was the only DevOps engineer at an edtech startup in Pune with about 40,000 students. Students uploaded assignment PDFs, and the upload handler simply wrote each file to the local persistent disk of whichever VM served the request. There were four VMs, each with a 200 GB disk, and a cron job ran `rsync` every night so that every VM had a copy of every file. It worked when the company had 3,000 students. It did not work in exam week.

On the last day of submissions one VM's disk hit 100% at 11:40 PM. For the next 20 minutes about 1,800 uploads failed with a vague error, and the support inbox filled up with screenshots and panic. A week later the autoscaler deleted a VM that still held 312 uploads the nightly sync had not copied yet. Those files were simply gone. The founder asked Samar one question: why are we storing files on servers at all? This lesson is the answer Samar built.

![Map of this topic. At the top is Cloud Storage. Below it are six parts: buckets and objects, the whole data model. Location types, region, dual region and multi region. gcloud storage, create, copy and list. Access control, IAM and signed URLs. Terraform bucket, safe defaults in code. And interview questions, what they really ask.](../images/gcp-cloud-storage/1796026482632-603986250.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Storage Actually Is

> 💡 **In one line**
> 
> Cloud Storage is Google Cloud's managed object storage service: you put files (objects) into named containers (buckets) over an HTTPS API, and Google keeps them durable, replicated and available without you managing any disk.

A persistent disk belongs to one VM in one zone. A Cloud Storage bucket belongs to nobody in particular. Any VM, Cloud Run service, GKE pod, laptop or browser with the right permission can read and write it over HTTPS. There is no capacity to plan and no disk to resize. You pay for the gigabytes you store, the operations you make and the data that leaves Google's network.

Google designs Cloud Storage for **99.999999999% annual durability**, the famous eleven nines. Every object is stored redundantly before the upload is acknowledged. Cloud Storage is also **strongly consistent**: once an upload succeeds, the very next read or list from anywhere in the world sees the new object. You do not have to code around stale reads.

> If a file is not tied to one machine's running process, it probably belongs in a bucket, not on a disk.

---

## 2. Buckets, Objects and the Flat Namespace

The whole data model has only two things in it.

- **Bucket:** a container with a globally unique name across all of Google Cloud, 3 to 63 characters, lowercase letters, digits, dashes, underscores and dots. The location is fixed at creation and cannot be changed later.
- **Object:** a file plus its metadata, stored under a key such as `2026/cs101/u4812/a3.pdf`. One object can be up to 5 TiB.
- **Generation:** a number Cloud Storage assigns every time an object is written. It identifies one exact write of that key.
- **Metadata:** fixed fields like `Content-Type` and `Cache-Control`, plus your own custom key value pairs.

![The Cloud Storage data model from top to bottom: a project called pp-learning-prod, shown in black, contains a bucket called pp-assignments-prod, shown in yellow. The bucket has bucket settings for location, storage class and IAM, and it holds an object with the key 2026/cs101/u4812/a3.pdf. That object has two parts: the object data, the bytes, up to 5 TiB, and the object metadata, such as content type and generation number.](../images/gcp-cloud-storage/1796026483283-560793798.png)

*A bucket holds objects. Folders are only a naming convention inside the key.*

Notice there is no real folder in that picture. In a standard bucket, the slashes are just characters in the key, and the console and CLI show them as folders for convenience. Listing a "folder" is really listing every key with that prefix. Buckets created with **hierarchical namespace** turned on do get real folders with fast renames, which helps analytics jobs, but most application buckets use the default flat model.

Objects are also immutable. You cannot edit the middle of a PDF in place. Any change uploads a whole new object under the same key, with a new generation number.

---

## 3. Location Types: Where Your Data Lives

When you create a bucket you choose where the data is stored. This decides latency, availability and price, and you cannot change it afterwards without copying every object to a new bucket.

| Location type | Example | What it protects against | Good for |
|---|---|---|---|
| Region | asia-south1 (Mumbai) | Loss of a zone, data spread across zones in one region | App data used by compute in the same region |
| Dual region | Predefined pairs such as ASIA1 or EUR4, or two regions you pick | Loss of a whole region | Business critical data that must survive a regional outage |
| Multi region | ASIA, EU, US | Loss of a region, data spread over a large area | Content served to users across a continent |

For Samar's assignments, the app runs in Mumbai and the students are in India, so a regional bucket in `asia-south1` is the sensible default. Reading from a bucket in the same region as your VMs is fast and does not add cross region network charges.

> **Note**
> 
> Location type and storage class are two different settings. Location decides where copies live. Storage class (Standard, Nearline, Coldline, Archive) decides the price of storing versus reading. The next topic covers storage classes.

---

## 4. Working With Buckets From the Command Line

The current CLI is `gcloud storage`, part of the Google Cloud CLI. The older `gsutil` still exists, but Google recommends `gcloud storage` for new scripts, and it is usually faster for large transfers. The outputs below are from a Cloud Shell session; your names, dates and sizes will differ.

#### Create a bucket with safe defaults

```bash
gcloud storage buckets create gs://pp-assignments-prod \
  --project=pp-learning-prod \
  --location=asia-south1 \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access \
  --public-access-prevention
```

*`--uniform-bucket-level-access` turns off per object ACLs so IAM is the only access system. `--public-access-prevention` blocks anyone from making the data public.*

```plaintext
Creating gs://pp-assignments-prod/...
```

#### Upload, sync and list

```bash
gcloud storage cp a3.pdf gs://pp-assignments-prod/2026/cs101/u4812/a3.pdf
gcloud storage rsync ./old-uploads gs://pp-assignments-prod/legacy --recursive
gcloud storage ls -l gs://pp-assignments-prod/2026/cs101/u4812/
```

*`cp` copies one file, `rsync` copies only what is new or changed, and `ls -l` shows size and time for each object.*

```plaintext
Copying file://a3.pdf to gs://pp-assignments-prod/2026/cs101/u4812/a3.pdf
  Completed files 1/1 | 2.3MiB/2.3MiB

   2411724  2026-11-28T09:12:44Z  gs://pp-assignments-prod/2026/cs101/u4812/a3.pdf
TOTAL: 1 objects, 2411724 bytes (2.3MiB)
```

#### Check what a bucket really looks like

```bash
gcloud storage buckets describe gs://pp-assignments-prod
gcloud storage du gs://pp-assignments-prod --summarize --readable-sizes
```

```plaintext
creation_time: 2026-11-28T09:10:02+0000
default_storage_class: STANDARD
location: ASIA-SOUTH1
location_type: region
name: pp-assignments-prod
public_access_prevention: enforced
soft_delete_policy:
  effectiveTime: '2026-11-28T09:10:02.531000+00:00'
  retentionDurationSeconds: '604800'
storage_url: gs://pp-assignments-prod/
uniform_bucket_level_access: true

1.21TiB      gs://pp-assignments-prod
```

The output is trimmed to the useful fields. The `soft_delete_policy` of 604800 seconds means deleted objects stay recoverable for 7 days, which is the default on new buckets. That alone would have saved Samar's 312 lost files.

---

## 5. Access Control: IAM, Uniform Access and Signed URLs

With uniform bucket level access, permissions are plain IAM roles granted on the project or the bucket. The three roles you use most are below.

| Role | What it allows | Typical holder |
|---|---|---|
| roles/storage.objectViewer | Read and list objects | A reporting job, a CDN backend |
| roles/storage.objectCreator | Create objects, but not read or delete them | A log shipper or backup agent |
| roles/storage.objectAdmin | Full control of objects, not bucket settings | The app's own service account |

```bash
gcloud storage buckets add-iam-policy-binding gs://pp-assignments-prod \
  --member=serviceAccount:upload-api@pp-learning-prod.iam.gserviceaccount.com \
  --role=roles/storage.objectAdmin
```

*Grant the app's service account object access on this one bucket, not the whole project.*

Students should never get IAM roles. Instead, the app hands out **signed URLs**: a normal HTTPS link with a cryptographic signature that allows one method, on one object, until it expires. V4 signed URLs can last at most 7 days, and for uploads 15 minutes is plenty.

![Upload flow in two rows. First row: the student browser asks to upload a3.pdf, the app API checks the login and picks the object key, then the API creates a signed URL for a PUT request, valid for 15 minutes, shown in yellow. Second row: the browser sends the bytes straight into Cloud Storage, shown in yellow, and then the upload is saved and the API stores the object key in its database, shown in black.](../images/gcp-cloud-storage/1796026484067-944129573.png)

*The file never passes through the app server, so a full VM disk can no longer break uploads.*

```python
from datetime import timedelta

from google.cloud import storage

client = storage.Client()
bucket = client.bucket("pp-assignments-prod")


def upload_url(student_id: str, course: str, name: str) -> str:
    blob = bucket.blob(f"2026/{course}/{student_id}/{name}")
    return blob.generate_signed_url(
        version="v4",
        expiration=timedelta(minutes=15),
        method="PUT",
        content_type="application/pdf",
    )
```

*The API returns this URL. The browser then sends the PDF with a PUT request and the same Content-Type header.*

On Cloud Run or GKE there is no key file, so the client library signs through the IAM Credentials API using the service account's identity. That account needs the `roles/iam.serviceAccountTokenCreator` role on itself. For a quick test from your own terminal, `gcloud storage sign-url gs://pp-assignments-prod/2026/cs101/u4812/a3.pdf --duration=15m --impersonate-service-account=upload-api@pp-learning-prod.iam.gserviceaccount.com` produces the same kind of link.

---

## 6. Defining the Bucket in Terraform

Clicking in the console is fine for learning. For production, the bucket and its safety settings belong in code so nobody can quietly turn them off.

```hcl
resource "google_storage_bucket" "assignments" {
  name                        = "pp-assignments-prod"
  project                     = "pp-learning-prod"
  location                    = "ASIA-SOUTH1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  soft_delete_policy {
    retention_duration_seconds = 1209600
  }

  cors {
    origin          = ["https://app.example.in"]
    method          = ["PUT", "GET"]
    response_header = ["Content-Type"]
    max_age_seconds = 3600
  }
}

resource "google_storage_bucket_iam_member" "api" {
  bucket = google_storage_bucket.assignments.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:upload-api@pp-learning-prod.iam.gserviceaccount.com"
}
```

*`force_destroy = false` stops terraform destroy from deleting a bucket that still has objects. The CORS block lets the browser PUT directly to the bucket.*

Samar raised soft delete to 14 days here, because exam disputes sometimes surface a week after the deadline. The CORS rule matters for signed URL uploads: without it the browser blocks the cross origin PUT before a single byte is sent.

---

## 7. Samar's Uploads, Rebuilt Properly

Here is how Samar moved the platform off local disks in one sprint, without downtime.

1. **Create the bucket in Terraform** in `asia-south1` with uniform access, public access prevention, soft delete and CORS.
2. **Copy the history:** `gcloud storage rsync` from each VM's upload folder into `legacy/`, which moved 1.2 TB in one evening.
3. **Switch writes:** the API returns a 15 minute signed URL, and the browser uploads directly to the bucket.
4. **Switch reads:** teachers get short lived signed GET URLs, so the bucket never needs to be public.
5. **Delete the sync job** and shrink the VM disks back to 20 GB, since they now hold only the OS and app.
6. **Watch it:** a Cloud Monitoring alert fires if the API's signed URL error rate rises above 1%.

> 💡 **What changed**
> 
> The VMs became disposable. The autoscaler can delete any of them at any moment and no file is lost, because no file ever lived there. In the next exam week the platform took 52,000 uploads in the final two hours with zero failed submissions.

---

## 8. Common Myths

**✅ Pros**

- Reality: buckets are private by default, and public access prevention makes accidental exposure much harder.
- Reality: Cloud Storage is strongly consistent, so a read right after a successful write returns the new object.
- Reality: folders in a standard bucket are only key prefixes; the console draws them for convenience.
- Reality: soft delete keeps deleted objects recoverable for 7 days by default on new buckets.

**❌ Cons**

- Myth: anything in a bucket is on the public internet.
- Myth: object storage is eventually consistent, so you must retry reads.
- Myth: a bucket is a disk you mount with real directories.
- Myth: a deleted object is gone the instant you delete it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting allUsers objectViewer to share one file | Every object in the bucket becomes public | Use a signed URL with a short expiry |
| Streaming uploads through the app server | App memory, disk and bandwidth become the bottleneck | Let clients upload with signed URLs |
| Putting the bucket in a different region from the compute | Higher latency and cross region network charges | Keep the bucket in the same region as the app |
| Naming buckets with the company name only | Global names collide or leak internal details | Use a project prefix and environment, like pp-assignments-prod |
| Downloading service account keys to sign URLs | A leaked JSON key gives long lived access | Sign through the IAM Credentials API with the attached identity |

---

## 10. Interview Questions on This Topic

Cloud Storage questions come up in almost every GCP interview, often as part of a design question about file uploads.

| Question | What a strong answer includes |
|---|---|
| Block storage vs object storage? | Persistent disk attaches to a VM in a zone; buckets are accessed over HTTPS by many clients |
| How do you let users upload large files securely? | V4 signed URL for PUT, short expiry, CORS, uniform access, no public bucket |
| What does uniform bucket level access do? | Disables object ACLs so IAM alone controls access, easier to audit |
| Regional vs dual region vs multi region? | Scope of replication, what failure each survives, latency and cost trade offs |
| Someone deleted production files. What now? | Restore from soft delete or older versions, then add retention and least privilege IAM |

#### A weak answer and a strong one

> Cloud Storage is like Google Drive for servers. You make a bucket public and upload files there.

> Cloud Storage is managed object storage with eleven nines durability and strong consistency. I keep buckets private with uniform bucket level access and public access prevention, and clients upload with 15 minute V4 signed URLs so files skip the app servers. On my last project that removed local disks from our VMs and let the autoscaler delete instances without losing a single upload.

The strong answer names the safety settings, explains the upload pattern and ends with a real result, which gives the interviewer good follow up material.

---

## 11. Try This Today

This exercise stays inside the Cloud Storage Always Free tier, which covers 5 GB months of Standard storage in us-central1, us-east1 and us-west1. Use Cloud Shell so you need nothing installed.

- **Create:** `gcloud storage buckets create gs://YOURNAME-lab-123 --location=us-central1 --uniform-bucket-level-access --public-access-prevention`.
- **Upload and list:** copy any small file in with `gcloud storage cp`, then run `gcloud storage ls -l` on the bucket.
- **Inspect:** run `gcloud storage buckets describe` and find the soft delete retention and the location type.
- **Share safely:** create a 10 minute signed URL with `gcloud storage sign-url` and open it in a private browser window.
- **Clean up:** delete the bucket with `gcloud storage rm --recursive gs://YOURNAME-lab-123`.

---

## 12. Key Takeaways

- Cloud Storage keeps objects in globally named buckets over HTTPS, with eleven nines durability and strong consistency.
- Folders are only key prefixes in a standard bucket, and objects are replaced, never edited in place.
- Bucket location (region, dual region, multi region) is fixed at creation, so choose it with your compute in mind.
- Uniform bucket level access, public access prevention and soft delete are the safe defaults for every bucket.
- Signed URLs let users upload and download directly without making anything public.
- Next up is **Storage Classes**, which explains Standard, Nearline, Coldline and Archive and how to pick the cheapest class for each kind of data.
