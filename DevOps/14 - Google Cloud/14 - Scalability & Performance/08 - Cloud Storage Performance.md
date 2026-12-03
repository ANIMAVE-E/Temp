# Cloud Storage Performance

*Google Cloud › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-storage-performance

Tejas ran the ML platform at an agritech startup in Hyderabad. Every evening, drones flying over farms in Telangana sent back about 3.2 million crop photos, each around 400 KB, roughly 1.2 TB in total. A shell loop on a Compute Engine VM uploaded them one by one to Cloud Storage, and at 6 AM a training job on two GPU VMs read them back to retrain the crop disease model.

The upload took 11 hours, so training started late almost every day. When it did start, the GPUs sat at about 30% utilisation, waiting on image reads. And during the busiest hour the upload logs filled with `429 Too Many Requests` and occasional 503 errors. The finance team noticed that half of a ₹4 lakh monthly GPU bill was paying for machines that were mostly waiting. Then Tejas found one more surprise: the bucket had been created in the `US` multi region years ago, while every VM ran in Mumbai.

![Map of this topic. A black header node, Cloud Storage Performance, points to a dashed group of six parts. Location first, bucket near compute. Fast reads, with the Cloud Storage FUSE cache and Anywhere Cache. Parallel uploads, with gcloud storage and chunks. Tejas's night job, fixed properly. Request rates, covering names, ramp up and retries. Interview questions, what they really ask.](../images/gcp-cloud-storage-performance/1796027317285-482324593.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Storage Performance Depends On

> 💡 **In one line**
> 
> Cloud Storage performance is how much data and how many requests per second you can push to and pull from a bucket, and it depends mostly on where the bucket lives, how many requests you run in parallel, how big your objects are and how you name them.

A single object download over one connection is limited by that connection. Cloud Storage itself is built to serve huge throughput, but only to clients that ask for it in parallel. So most performance problems are client problems: one file at a time, tiny objects, a bucket far away, or names that all land in the same place.

| Factor | Bad pattern | Good pattern |
|---|---|---|
| Location | Bucket in US, VMs in asia-south1 | Bucket in the same region as compute |
| Parallelism | One file, one stream, one at a time | Many processes and threads, sliced and composite transfers |
| Object size | Millions of 400 KB files | Shards of 100 MB to 1 GB |
| Naming | Timestamp or counter at the start | Spread prefixes, sequence later in the name |
| Errors | Give up on 429 or 503 | Retry with exponential backoff and jitter |
| Repeated reads | Every epoch reads the bucket again | FUSE file cache or Anywhere Cache |

---

## 2. Location: The Cheapest Speed Up

Every request to a bucket in another continent pays a round trip of 200 ms or more from Mumbai, and data leaving the region costs network egress. For compute heavy work like training, keep the bucket in the same region as the VMs. A regional bucket in `asia-south1` next to VMs in `asia-south1` has low latency and no cross region transfer charge.

```bash
gcloud storage buckets describe gs://agri-frames \
  --format="value(location,location_type,default_storage_class)"

gcloud storage buckets create gs://agri-frames-mum \
  --location=asia-south1 \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access
```

*First check where the old bucket lives, then create a regional bucket next to the compute.*

On Tejas's project the describe command printed this:

```plaintext
US	multi-region	STANDARD
```

Use Standard storage for data that is read every day. Nearline, Coldline and Archive are cheaper to store but charge for retrieval and have minimum storage durations, which hurts hot training data.

---

## 3. Fast Uploads with gcloud storage

The old `gsutil` tool is legacy. `gcloud storage` is its replacement and runs transfers in parallel by default, using several processes and threads. Tejas replaced the per file loop with one command.

```bash
gcloud config set storage/parallel_composite_upload_enabled True
gcloud config set storage/process_count 16
gcloud config set storage/thread_count 8

gcloud storage cp -r /data/shards gs://agri-frames-mum/2026-11-12/
```

*Parallel composite uploads split big files into parts that upload at the same time and are joined in the bucket.*

On a 16 vCPU VM in `asia-south1` the end of the run looked like this; your speed will depend on machine size and network.

```plaintext
Copying file:///data/shards/shard-004998.tar to gs://agri-frames-mum/2026-11-12/shard-004998.tar
Copying file:///data/shards/shard-004999.tar to gs://agri-frames-mum/2026-11-12/shard-004999.tar
  Completed files 5000/5000 | 1.2TiB/1.2TiB | 512.4MiB/s

Average throughput: 498.7MiB/s
```

- **Parallel composite uploads:** files above the threshold (150 MiB by default) are split into components. The final object has a CRC32C checksum but no MD5 hash, so clients that only check MD5 need care.
- **Storage class:** avoid composite uploads into Nearline, Coldline or Archive buckets, because deleting the temporary components can trigger early deletion charges.
- **Sliced downloads:** `gcloud storage cp` also downloads large objects in parallel slices automatically.
- **Very large one off moves:** for many terabytes from another cloud or on premises, Storage Transfer Service runs the copy for you.

---

## 4. Small Files Are Slow Files

Every object costs at least one request, with its own latency and metadata work. 3.2 million 400 KB files means 3.2 million requests, and no tuning makes that as fast as a few thousand large objects. Tejas changed the drone ingest step to pack images into tar shards of about 256 MB, a pattern that WebDataset and similar loaders read directly.

```bash
#!/bin/bash
set -euo pipefail

src="/data/raw/2026-11-12"
out="/data/shards"
mkdir -p "$out"
cd "$src"

find . -name '*.jpg' -print0 | sort -z > /tmp/files.list
split -t '\0' -l 640 -d -a 6 /tmp/files.list /tmp/batch-

for batch in /tmp/batch-*; do
  name="shard-${batch##*-}.tar"
  tar --null -cf "$out/$name" -T "$batch"
done

find "$out" -name '*.tar' | wc -l
```

*640 images of about 400 KB make one shard of roughly 256 MB.*

```plaintext
5000
```

Fewer, bigger objects cut the request count by about 600 times, and each request now moves a useful amount of data.

---

## 5. Request Rates, Naming and Retries

A bucket starts with an initial capacity of roughly 1,000 object writes and 5,000 object reads per second, and Cloud Storage raises it automatically as traffic grows. It does this by splitting the object name space into key ranges served by different servers. Google's guidance is to ramp up gradually, roughly doubling the request rate every 20 minutes, rather than jumping from zero to peak.

Names matter because ranges are split by name. If every new object starts with a timestamp, all writes go to the end of the same range, and that one range becomes a hot spot.

![Why names matter. An upload job in black sends 3,000 writes per second. On the left, sequential names such as 2026-11-12T23-59-01.jpg all land on one hot key range, shown in grey, which returns 429 and 503 errors. On the right, spread names such as a7/field07/img-88213.jpg land on many key ranges, shown in yellow, so the load spreads across servers.](../images/gcp-cloud-storage-performance/1796027319064-774880613.png)

*Put the variety at the start of the name, not the end.*

When you do get a 429 or 503, the right answer is to retry with exponential backoff and jitter. The Python client retries these by default for safe operations, and `transfer_manager` runs many uploads in parallel.

```python
import hashlib
from pathlib import Path

from google.cloud import storage
from google.cloud.storage import transfer_manager

client = storage.Client()
bucket = client.bucket("agri-frames-mum")
src = Path("/data/shards")
files = sorted(p.name for p in src.glob("*.tar"))


def spread(name):
    return hashlib.md5(name.encode()).hexdigest()[:2] + "/" + name


results = transfer_manager.upload_many(
    [(str(src / f), bucket.blob(spread(f))) for f in files],
    max_workers=32,
    worker_type=transfer_manager.PROCESS,
)
failed = [f for f, r in zip(files, results) if isinstance(r, Exception)]
print(f"uploaded {len(files) - len(failed)}, failed {len(failed)}")
```

*A two character hash prefix spreads writes across key ranges. Failed uploads come back as exceptions to retry.*

> **Note**
> 
> Buckets with hierarchical namespace enabled get higher initial request rate limits and real folders. They suit analytics and AI workloads with many objects under deep paths, and the setting must be chosen when you create the bucket.

---

## 6. Fast Reads for Training and Analytics

Training reads the same data every epoch. Reading it from the bucket each time wastes time and requests. Two caches help, and they stack.

![Read path for training, top to bottom. A GPU training VM in asia-south1-a, in black, reads through Cloud Storage FUSE with a file cache on local SSD, in yellow. On a cache miss the read goes to Anywhere Cache, an SSD cache in the same zone. On another cache miss it goes to the bucket in asia-south1, which holds 256 MB shards.](../images/gcp-cloud-storage-performance/1796027320420-195813603.png)

*Most reads after the first epoch never leave the VM.*

#### Cloud Storage FUSE with a file cache

Cloud Storage FUSE mounts a bucket as a folder. With the file cache on a local SSD, the first epoch fills the cache and later epochs read locally.

```yaml
cache-dir: /mnt/localssd/gcsfuse-cache
implicit-dirs: true
file-cache:
  max-size-mb: -1
  cache-file-for-range-read: true
  enable-parallel-downloads: true
metadata-cache:
  ttl-secs: 3600
  stat-cache-max-size-mb: 1024
  type-cache-max-size-mb: 128
```

*Saved as /etc/gcsfuse.yaml. A max size of -1 lets the cache use the whole local SSD.*

```bash
gcsfuse --config-file=/etc/gcsfuse.yaml agri-frames-mum /mnt/frames
ls /mnt/frames | head -3
```

```plaintext
00
01
02
```

#### Anywhere Cache

Anywhere Cache is a managed SSD read cache for a bucket, placed in the zone where your compute runs. Several VMs in that zone share it, and cache hits come back faster than reads from the bucket itself.

```bash
gcloud storage buckets anywhere-caches create gs://agri-frames-mum asia-south1-a \
  --ttl=7d

gcloud storage buckets anywhere-caches list gs://agri-frames-mum
```

*The cache can take some time to be created. A TTL of 7 days keeps a week of shards warm.*

> 💡 **Why caching changes the bill too**
> 
> A GPU that waits on storage still costs money every hour. Making reads local does not just speed up training; it turns idle GPU hours back into useful work.

---

## 7. Tejas's Night Job, Replayed Properly

1. **Move the data home:** a new regional bucket in `asia-south1`, with Storage Transfer Service copying the old training sets once.
2. **Shard at the source:** 3.2 million photos become 5,000 tar files of about 256 MB.
3. **Upload in parallel:** `gcloud storage cp` with 16 processes and composite uploads, finishing in about 45 minutes instead of 11 hours.
4. **Spread the names:** a two character hash prefix, so no single key range gets hot.
5. **Cache the reads:** FUSE file cache on local SSD plus Anywhere Cache in the training zone.
6. **Watch it:** a Cloud Monitoring chart of request count by response code, with an alert when 429s pass 1% of requests.

A week later training started at 1:30 AM, GPU utilisation sat around 85%, and the upload logs had no 429 errors at all. Because the jobs finished in less than half the time, the GPU bill dropped by about ₹1.7 lakh a month.

---

## 8. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Cloud Storage scales to very high throughput, but only for clients that work in parallel.
- Reality: a multi region bucket far from your compute is slower and costs egress.
- Reality: a few 429s during a ramp up are normal; retry with backoff and grow traffic gradually.
- Reality: folders in a flat namespace bucket are only name prefixes, and names decide how load spreads.

**❌ Cons**

- Myth: a single slow download means Cloud Storage is slow.
- Myth: multi region is always the fastest choice.
- Myth: any 429 error means the bucket is broken.
- Myth: object names are just labels and do not affect speed.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uploading files one by one in a loop | Hours of round trips for small objects | Use gcloud storage cp with parallelism, or shard first |
| Timestamp at the start of every name | One hot key range returns 429 and 503 | Hash prefix first, timestamp later |
| Composite uploads into Coldline | Early deletion charges on temporary parts | Use composite uploads only into Standard |
| No retries in custom code | Jobs fail on short, normal errors | Exponential backoff with jitter |
| Reading training data from the bucket every epoch | GPUs wait on the network | FUSE file cache or Anywhere Cache |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you speed up a large upload to GCS? | Same region, gcloud storage parallelism, composite uploads, fewer bigger objects |
| Why do sequential object names cause errors? | Key ranges split by name; sequential writes hit one range |
| What do you do about 429 errors? | Exponential backoff with jitter, gradual ramp up, spread names |
| How would you feed GPUs from Cloud Storage? | Shards, FUSE file cache on local SSD, Anywhere Cache, same zone |
| Any downside of parallel composite uploads? | No MD5 on the final object, avoid in cold storage classes |

#### A weak answer and a strong one

> If uploads are slow I would increase the VM size so it has more bandwidth to the bucket.

> I would first check the bucket location against the compute region, then look at object sizes and the request pattern. In one project we moved a US bucket to asia-south1, packed 3.2 million small images into 256 MB shards, used gcloud storage with parallel composite uploads, and added a hash prefix to the names. Upload time went from 11 hours to under an hour, and a FUSE file cache took GPU utilisation from 30% to about 85%.

The strong answer works through location, object size, parallelism and naming in order, and backs it with numbers.

---

## 10. Try This Today

This fits in the Cloud Storage free tier and a small free tier VM, as long as you delete the data afterwards.

- **Create:** a regional bucket in the region nearest to you with `gcloud storage buckets create`.
- **Generate:** 2,000 small files with `for i in $(seq 1 2000); do head -c 50000 /dev/urandom > f$i.bin; done`.
- **Compare:** time a loop that uploads files one at a time against one `gcloud storage cp -r` of the folder.
- **Shard:** tar the same files into 10 archives, upload again and compare the time.
- **Clean up:** run `gcloud storage rm -r gs://YOUR_BUCKET` when you are done.

---

## 11. Key Takeaways

- Keep the bucket in the same region as the compute that reads and writes it.
- Use gcloud storage, which transfers in parallel, and turn on composite uploads for big files into Standard buckets.
- Pack millions of small files into shards of 100 MB to 1 GB.
- Spread object names, ramp traffic up gradually and retry 429 and 503 with backoff.
- For repeated reads, use the Cloud Storage FUSE file cache and Anywhere Cache close to the compute.
- Next up is **Cost Management & Billing Reports**, which shows how to see exactly where your Google Cloud money goes and who is spending it.
