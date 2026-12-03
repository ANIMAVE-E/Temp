# S3 Performance

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-s3-performance

Amaira was a data engineer at an edtech company in Hyderabad. Every night the studio team uploaded the day's lecture recordings, about 600 GB, to an S3 bucket in the Mumbai Region, and a nightly analytics job read the day's student events from another bucket. Both were supposed to finish by 7 AM, when 2 lakh students opened the app.

For three weeks, neither did. The video upload, a plain `aws s3 cp` loop, took nine hours. The analytics job read 45 million tiny JSON files from one folder and kept failing with `SlowDown` errors, three nights out of seven. Students saw yesterday's lectures missing, and the product team asked whether S3 was simply too slow and should be replaced. Amaira suspected the problem was not S3 but the way they were using it.

![Map of this topic. A black header node named S3 Performance points to six parts. Prefixes, request rates that add up, in yellow. Acceleration, for long distance uploads. Slow Down errors, 503s and retries. Hidden limits, KMS, small files and network. Multipart and ranges, parallel big transfers, in yellow. Interview questions, what they really ask, in grey.](../images/aws-s3-performance/1796023780795-116897030.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What S3 Performance Really Means

> 💡 **In one line**
> 
> S3 performance is getting high throughput and low latency from Amazon S3 by spreading requests across prefixes, splitting big objects into parallel parts, retrying throttled requests and removing bottlenecks outside S3 such as KMS calls, tiny files and the network path.

S3 is not one disk. It is a huge distributed service, and its speed for you depends on three things.

- **Request rate:** how many requests per second hit one part of your key space.
- **Throughput per connection:** a single connection carries only so much data, so big transfers need many connections in parallel.
- **Latency:** the time to the first byte, which depends on distance and on the storage class.

Almost every slow S3 workload breaks one of these. The good news is that each has a clear fix.

---

## 2. Request Rates and Prefixes

A **prefix** is the part of a key before the object name, like `events/dt=2026-11-28/hr=14/`. S3 supports at least **3,500 PUT, COPY, POST or DELETE** and **5,500 GET or HEAD** requests per second per partitioned prefix, and there is no limit on the number of prefixes in a bucket. Spread requests across ten prefixes and you can reach ten times the rate.

![An analytics job with hundreds of parallel readers sends GET requests to three prefixes, hr=00, hr=01 and hr=02, each shown in yellow with 5,500 GET requests per second. The three arrows join into a black outcome node: combined, 16,500 GET requests per second.](../images/aws-s3-performance/1796023789150-458388516.png)

*Request limits apply per prefix, so spreading work across prefixes multiplies throughput.*

```plaintext
Before: every event under one prefix
s3://learnly-events/raw/0a4f9c.json
s3://learnly-events/raw/0a4f9d.json

After: partitioned by date and hour
s3://learnly-events/events/dt=2026-11-28/hr=00/part-0001.parquet
s3://learnly-events/events/dt=2026-11-28/hr=01/part-0001.parquet
```

*The new layout gives the job many prefixes to read in parallel, and Athena or Spark can skip partitions it does not need.*

> **Note**
> 
> You may still read old advice about adding random hash characters to the start of keys. That has not been needed since 2018, when S3 raised its request limits. Use prefixes that make sense for your data, such as dates, and S3 scales them as traffic grows.

---

## 3. 503 Slow Down: What It Means and How to Handle It

When requests to a prefix rise faster than S3 can scale it, S3 returns `503 Slow Down`. It is a request to back off, not an outage. On Amaira's job the error looked like this, from the Python reader's logs:

```plaintext
botocore.exceptions.ClientError: An error occurred (SlowDown) when calling the GetObject operation (reached max retries: 4): Please reduce your request rate.
```

The fix has two parts: retry with exponential backoff, and spread the load. AWS SDKs and the CLI retry for you, and the *adaptive* retry mode also slows the client down when it sees throttling.

```bash
aws configure set default.retry_mode adaptive
aws configure set default.max_attempts 10
```

*Writes the retry settings to ~/.aws/config for the CLI and for SDKs that read the shared config.*

To see 503s on a dashboard, turn on S3 request metrics for the bucket. They are paid CloudWatch metrics, and after a few minutes you get `5xxErrors`, `FirstByteLatency` and `TotalRequestLatency`.

```bash
aws s3api put-bucket-metrics-configuration \
  --bucket learnly-events \
  --id EntireBucket \
  --metrics-configuration Id=EntireBucket
```

---

## 4. Multipart Uploads and Byte Range Reads

One connection to S3 has limited throughput. To move a 300 MB lecture fast, you split it into parts and send many parts at once. That is a **multipart upload**. AWS recommends it for objects over 100 MB, and it is required above 5 GB. Parts are 5 MiB to 5 GiB, up to 10,000 parts per object.

![Multipart upload flow. First row: CreateMultipartUpload returns an UploadId, then UploadPart runs in parallel with 16 parts at a time, shown in yellow, and a failed part is retried on its own. Second row: CompleteMultipartUpload sends the list of part ETags, and S3 assembles one object, lecture-412.mp4, the final outcome in black.](../images/aws-s3-performance/1796023783234-983177768.png)

*Parts upload in parallel and a failed part is retried alone, so one network blip does not restart the whole file.*

The CLI does multipart automatically above a threshold. Its defaults are 10 concurrent requests and 8 MB parts. On a fast office link, raising them helps a lot.

```bash
aws configure set default.s3.max_concurrent_requests 20
aws configure set default.s3.multipart_threshold 64MB
aws configure set default.s3.multipart_chunksize 16MB

aws s3 cp ./lecture-412.mp4 s3://learnly-lecture-videos/raw/2026/11/28/lecture-412.mp4
```

```plaintext
upload: ./lecture-412.mp4 to s3://learnly-lecture-videos/raw/2026/11/28/lecture-412.mp4
```

In Python, boto3 gives you the same control through `TransferConfig`.

```python
import boto3
from boto3.s3.transfer import TransferConfig

MB = 1024 * 1024

config = TransferConfig(
    multipart_threshold=64 * MB,
    multipart_chunksize=64 * MB,
    max_concurrency=16,
    use_threads=True,
)

s3 = boto3.client("s3", region_name="ap-south-1")
s3.upload_file(
    "lecture-412.mp4",
    "learnly-lecture-videos",
    "raw/2026/11/28/lecture-412.mp4",
    Config=config,
)
```

*Files over 64 MB go up in 64 MB parts, 16 at a time.*

#### Byte range reads

Downloads work the same way in reverse. A GET with a `Range` header fetches only part of an object, so many ranges can be fetched in parallel, or a video player can read just the next few seconds.

```bash
aws s3api get-object \
  --bucket learnly-lecture-videos \
  --key raw/2026/11/28/lecture-412.mp4 \
  --range bytes=0-8388607 \
  part-0.bin
```

```plaintext
{
    "AcceptRanges": "bytes",
    "LastModified": "2026-11-28T21:14:03+00:00",
    "ContentLength": 8388608,
    "ETag": "\"9b2cf535f27731c974343645a3985328-38\"",
    "ContentRange": "bytes 0-8388607/314572800",
    "ContentType": "video/mp4",
    "ServerSideEncryption": "AES256",
    "Metadata": {}
}
```

This is typical AWS CLI output; your ETag and dates will differ. `ContentRange` shows the first 8 MiB of a 300 MiB object, and the `-38` at the end of the ETag tells you this object was uploaded in 38 parts.

---

## 5. Transfer Acceleration and CloudFront

Distance adds latency to every round trip. A partner studio in Singapore uploading to Mumbai over the public internet will be slower than the Hyderabad office. **S3 Transfer Acceleration** sends uploads to the nearest CloudFront edge location, then carries them over the AWS network to the bucket's Region.

```bash
aws s3api put-bucket-accelerate-configuration \
  --bucket learnly-lecture-videos \
  --accelerate-configuration Status=Enabled

aws s3 cp ./lecture-412.mp4 s3://learnly-lecture-videos/raw/2026/11/28/lecture-412.mp4 \
  --endpoint-url https://s3-accelerate.amazonaws.com
```

*Turns acceleration on, then uploads through the accelerate endpoint. Bucket names with dots cannot use it.*

Acceleration costs extra per GB and helps most over long distances; for uploads within the same country it may give little gain. For *downloads* that many users repeat, such as course thumbnails, put **Amazon CloudFront** in front of the bucket instead, so popular objects are served from edge caches and S3 sees far fewer GETs.

---

## 6. Hidden Bottlenecks Outside S3

Sometimes S3 is fast and something around it is slow.

- **KMS calls:** with SSE-KMS, each upload and download can call AWS KMS, and KMS has its own request quotas per Region. An **S3 Bucket Key** cuts those calls sharply.
- **Tiny files:** reading 45 million 2 KB files means 45 million requests. Combining them into a few thousand Parquet files of 128 MB or so needs far fewer requests.
- **Network path:** run compute in the same Region as the bucket, and use a free **S3 gateway VPC endpoint** so traffic from private subnets skips the NAT gateway.
- **Latency sensitive reads:** **S3 Express One Zone** stores data in directory buckets in a single Availability Zone with single digit millisecond latency, for workloads like ML training that make many small reads.

```json
{
  "Rules": [
    {
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "aws:kms",
        "KMSMasterKeyID": "alias/learnly-s3"
      },
      "BucketKeyEnabled": true
    }
  ]
}
```

*encryption.json, applied with aws s3api put-bucket-encryption --bucket learnly-events --server-side-encryption-configuration file://encryption.json*

| Problem you see | Likely cause | Fix |
|---|---|---|
| 503 Slow Down errors | Too many requests on one prefix | Adaptive retries, more prefixes |
| Big uploads take hours | Single stream or low concurrency | Multipart with more parallel parts |
| Far away users upload slowly | Long internet path | Transfer Acceleration |
| Same files downloaded again and again | Every user hits S3 | CloudFront in front of the bucket |
| KMS ThrottlingException | One KMS call per object | Enable an S3 Bucket Key |
| Job slow despite low data volume | Millions of tiny files | Compact into larger Parquet files |

---

## 7. Amaira's Night, Fixed Properly

Amaira did not replace S3. Over one week the team changed how they used it.

1. **Measure:** request metrics showed thousands of `5xxErrors` on the events bucket between 1 AM and 2 AM.
2. **Re partition:** new events land under `events/dt=.../hr=.../` instead of one flat folder.
3. **Compact:** an hourly job merges small JSON files into Parquet, turning 45 million objects a day into about 2,000.
4. **Retry well:** readers use adaptive retry mode with 10 attempts.
5. **Parallel uploads:** the studio script uses 64 MB parts and 16 threads.
6. **Clean up:** a lifecycle rule aborts incomplete multipart uploads after 7 days.

The 600 GB upload now finishes in 1 hour 50 minutes, and the analytics job runs in 40 minutes instead of failing. The `5xxErrors` graph has been flat for a month, and the lectures are ready well before 7 AM.

> 💡 **What changed**
> 
> S3 was never the bottleneck. One flat prefix, millions of tiny files and single stream uploads were. Once the work was spread across prefixes, parts and connections, S3 scaled the way it is designed to.

---

## 8. Common Myths

**✅ Pros**

- Reality: request limits apply per prefix, and a bucket can have any number of prefixes.
- Reality: random key prefixes are no longer needed; meaningful prefixes like dates work well.
- Reality: a 503 Slow Down means back off and retry; S3 is scaling, not down.
- Reality: S3 has had strong read after write consistency since December 2020.

**❌ Cons**

- Myth: a whole bucket is capped at 3,500 writes per second.
- Myth: you must add random hashes to the start of every key.
- Myth: a 503 means S3 is having an outage.
- Myth: a GET right after a PUT may return the old object.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uploading big files in one PUT | Slow, and a failure restarts the whole file | Multipart with parallel parts |
| Writing everything under one prefix | 503 Slow Down at peak | Partition keys by date or another natural key |
| Storing millions of tiny objects | Request overhead dominates the job | Compact into larger files |
| Never cleaning failed multipart uploads | Hidden parts keep costing storage | Lifecycle rule AbortIncompleteMultipartUpload |
| Reading S3 from another Region | Higher latency and transfer charges | Run compute in the bucket's Region |
| Using SSE-KMS without a Bucket Key | KMS throttling on busy buckets | Enable BucketKeyEnabled |

```json
{
  "Rules": [
    {
      "ID": "abort-stale-multipart",
      "Status": "Enabled",
      "Filter": {},
      "AbortIncompleteMultipartUpload": {
        "DaysAfterInitiation": 7
      }
    }
  ]
}
```

*lifecycle.json, applied with aws s3api put-bucket-lifecycle-configuration --bucket learnly-lecture-videos --lifecycle-configuration file://lifecycle.json*

---

## 10. Interview Questions on This Topic

Expect S3 performance questions in AWS, data engineering and system design rounds.

| Question | What a strong answer includes |
|---|---|
| What are S3 request limits? | 3,500 writes and 5,500 reads per second per prefix, no prefix limit |
| How do you handle 503 Slow Down? | Exponential backoff, adaptive retries, spread keys across prefixes |
| How do you upload a 50 GB file fast? | Multipart, parallel parts, tuned part size, retry failed parts only |
| When would you use Transfer Acceleration? | Long distance uploads; CloudFront for repeated downloads |
| Why is a job slow on small data? | Too many tiny objects; compact files and check KMS throttling |

#### A weak answer and a strong one

> If S3 is slow I would contact AWS support to increase the bucket limit or move to a faster storage service.

> S3 limits are per prefix, about 3,500 writes and 5,500 reads per second each, so first I check request metrics for 5xxErrors and look at the key layout. In my last project one flat prefix and 45 million tiny files caused Slow Down errors. We partitioned by date and hour, compacted to Parquet, used adaptive retries and multipart uploads, and the job went from failing to 40 minutes.

The strong answer knows the real limits, starts from metrics and shows a fix that worked.

---

## 11. Try This Today

This takes about 20 minutes and stays within or close to the S3 free tier if you delete the files afterwards.

- **Make a test file:** `mkfile 200m big.bin` on a Mac, or `fallocate -l 200M big.bin` on Linux.
- **Upload with defaults:** run `time aws s3 cp big.bin s3://YOUR-BUCKET/test/big.bin` and note the time.
- **Tune and repeat:** set `max_concurrent_requests` to 20 and `multipart_chunksize` to 16MB, upload again and compare.
- **Check the parts:** run `aws s3api head-object` on the key and count the parts from the ETag suffix.
- **Fetch a range:** download only the first 1 MiB with `--range bytes=0-1048575`.
- **Clean up:** delete the object and the bucket.

---

## 12. Key Takeaways

- S3 supports at least 3,500 writes and 5,500 reads per second per prefix, and you can have as many prefixes as you need.
- A 503 Slow Down means back off: use adaptive retries and spread keys across prefixes.
- Multipart uploads and byte range GETs turn one slow stream into many fast parallel ones.
- Transfer Acceleration helps long distance uploads; CloudFront helps repeated downloads.
- Look outside S3 too: KMS calls, millions of tiny files and the network path are common bottlenecks.
- Next up is **Cost Explorer**, which shows where your AWS bill actually goes and how to spot the services and teams driving it.
