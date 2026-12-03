# Design an Image Processing Pipeline

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-design-an-image-processing-pipeline

Tara ran infrastructure for a property listings startup in Gurugram. Owners listed flats by uploading 15 to 25 photos straight from their phones, each one 6 to 12 MB. For the first year the app showed those originals everywhere, even as small thumbnails in search results. A search page with 12 listings pulled down about 58 MB and took 14 seconds to load on a normal 4G connection. Half the visitors left before the photos appeared.

The team added a cron job on one t3.large instance that resized new photos with ImageMagick every 10 minutes. It worked on weekdays. On weekends, when owners uploaded around 40,000 photos a day, a single run took 50 minutes and the backlog never cleared. Some photos showed up sideways, the disk filled up twice, and one owner complained that a photo still carried the GPS location of their home.

Tara replaced the cron job with an event driven pipeline on S3, SQS and Lambda. This lesson builds it step by step.

![Map of this topic. At the top is Design an Image Processing Pipeline. Below it are six parts: direct uploads with presigned URLs to S3. Safety checks, moderation and EXIF. Events into a queue, S3 to SQS. Serving and storage with CloudFront and lifecycle rules. The resize worker, a Lambda container image. And interview questions about scale, loops and cost.](../images/aws-design-an-image-processing-pipeline/1796023971692-363210722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Processing Pipeline Is

> 💡 **In one line**
> 
> An image processing pipeline is a chain of managed services that takes every uploaded photo, checks it, fixes it and produces web ready versions automatically, within seconds, and scales from ten uploads to millions without anyone running a server.

Every pipeline of this kind answers the same four questions. Where does the original land? What tells the worker a new photo arrived? Where does the processing run? How are the results served to users? On AWS the usual answers are S3, an S3 event into SQS, Lambda, and CloudFront.

The big shift from the cron job is that work is triggered per photo, the moment it arrives, instead of in large batches on a timer. A busy Sunday simply means more Lambda invocations running in parallel.

---

## 2. The Architecture

![Architecture from top to bottom. The mobile app gets a presigned URL and uploads to the S3 uploads bucket, which keeps originals under the uploads prefix, highlighted in yellow. The bucket sends an event to the SQS queue photo-jobs, one message per photo. The queue feeds the resize Lambda, also yellow, which checks, rotates and resizes the photo. The Lambda writes WebP files in three widths to the S3 output bucket and records the status of each photo in a DynamoDB photos table. CloudFront, shown in black, serves the output bucket to listing pages.](../images/aws-design-an-image-processing-pipeline/1796023976021-337989791.png)

*Originals and processed images live in separate buckets, which also prevents the worker from triggering itself.*

- **Two buckets:** originals go to `homes-uploads`, results to `homes-media`. Writing results into the bucket that triggers the worker is how teams create infinite loops.
- **A queue in the middle:** SQS absorbs bursts, retries failures and holds work if Lambda is throttled.
- **A status table:** the app shows "processing" until DynamoDB says READY.

---

## 3. Step 1: Upload Straight to S3

Large files should never pass through your API servers. The API hands the app a short lived **presigned URL**, and the phone uploads directly to S3.

```python
import uuid

import boto3

s3 = boto3.client("s3", region_name="ap-south-1")


def upload_url(listing_id):
    key = f"uploads/{listing_id}/{uuid.uuid4().hex}.jpg"
    url = s3.generate_presigned_url(
        "put_object",
        Params={"Bucket": "homes-uploads", "Key": key, "ContentType": "image/jpeg"},
        ExpiresIn=300,
    )
    return {"key": key, "url": url}
```

*The URL works for 5 minutes and only for this one key and content type.*

Called for listing L88213, the function returns something like this; the signature and date will differ:

```plaintext
{'key': 'uploads/L88213/9f1c2a7be04d4c1e8a6b3d5f7e9a1c20.jpg',
 'url': 'https://homes-uploads.s3.ap-south-1.amazonaws.com/uploads/L88213/9f1c2a7be04d4c1e8a6b3d5f7e9a1c20.jpg?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=ASIA...%2F20261130%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20261130T101500Z&X-Amz-Expires=300&X-Amz-SignedHeaders=content-type%3Bhost&X-Amz-Signature=3b0c...'}
```

```bash
curl -X PUT -H "Content-Type: image/jpeg" --upload-file flat-hall.jpg "$UPLOAD_URL"
```

*This is what the app does under the hood. You can test the same URL from a terminal.*

> **Note**
> 
> A presigned PUT cannot limit file size. If you need a hard cap, generate a presigned POST with a content-length-range condition instead.

---

## 4. Step 2: Send S3 Events Into a Queue

S3 can notify Lambda directly, but putting SQS in between gives you batching, retries, a dead letter queue and a buffer during spikes. The notification filters on prefix and suffix so only original photos trigger work.

```json
{
  "QueueConfigurations": [
    {
      "Id": "new-photos",
      "QueueArn": "arn:aws:sqs:ap-south-1:111122223333:photo-jobs",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            { "Name": "prefix", "Value": "uploads/" },
            { "Name": "suffix", "Value": ".jpg" }
          ]
        }
      }
    }
  ]
}
```

*notification.json*

```bash
aws s3api put-bucket-notification-configuration \
  --bucket homes-uploads \
  --notification-configuration file://notification.json
```

*The queue's access policy must allow the s3.amazonaws.com service to send messages, scoped with an aws:SourceArn condition for this bucket, or this call fails validation.*

Two facts shape the worker code. S3 delivers events at least once, so the same photo can arrive twice. And object keys in the event are URL encoded, so a space arrives as a plus sign and must be decoded. S3 also sends a one time `s3:TestEvent` message when you save the configuration; the worker must skip it.

---

## 5. Step 3: The Resize Worker

Pillow is not part of the Lambda Python runtime, so Tara packaged the worker as a container image. Image size limits are far more generous than zip files, and the build is reproducible.

```dockerfile
FROM public.ecr.aws/lambda/python:3.12
COPY requirements.txt ${LAMBDA_TASK_ROOT}
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py ${LAMBDA_TASK_ROOT}
CMD ["app.handler"]
```

*requirements.txt pins pillow and boto3 to exact versions.*

```python
import json
import os
import urllib.parse

import boto3
from PIL import Image, ImageOps

s3 = boto3.client("s3")
rekognition = boto3.client("rekognition")
table = boto3.resource("dynamodb").Table(os.environ["PHOTOS_TABLE"])
OUTPUT_BUCKET = os.environ["OUTPUT_BUCKET"]
WIDTHS = (320, 800, 1600)


def set_status(listing_id, photo_id, status):
    table.update_item(
        Key={"listing_id": listing_id, "photo_id": photo_id},
        UpdateExpression="SET #s = :s",
        ExpressionAttributeNames={"#s": "status"},
        ExpressionAttributeValues={":s": status},
    )


def is_safe(bucket, key):
    resp = rekognition.detect_moderation_labels(
        Image={"S3Object": {"Bucket": bucket, "Name": key}}, MinConfidence=80
    )
    return not resp["ModerationLabels"]


def process(bucket, key):
    _, listing_id, filename = key.split("/", 2)
    photo_id = filename.rsplit(".", 1)[0]
    if not is_safe(bucket, key):
        set_status(listing_id, photo_id, "REJECTED")
        return
    local = f"/tmp/{photo_id}.jpg"
    s3.download_file(bucket, key, local)
    with Image.open(local) as original:
        photo = ImageOps.exif_transpose(original).convert("RGB")
    photo.info.pop("exif", None)
    for width in WIDTHS:
        resized = photo.copy()
        resized.thumbnail((width, width * 4))
        out = f"/tmp/{photo_id}-{width}.webp"
        resized.save(out, "WEBP", quality=80)
        s3.upload_file(
            out,
            OUTPUT_BUCKET,
            f"listings/{listing_id}/{photo_id}-{width}.webp",
            ExtraArgs={"ContentType": "image/webp", "CacheControl": "public, max-age=31536000, immutable"},
        )
        os.remove(out)
    os.remove(local)
    set_status(listing_id, photo_id, "READY")


def handler(event, context):
    failures = []
    for record in event["Records"]:
        try:
            body = json.loads(record["body"])
            for item in body.get("Records", []):
                bucket = item["s3"]["bucket"]["name"]
                key = urllib.parse.unquote_plus(item["s3"]["object"]["key"])
                process(bucket, key)
        except Exception:
            failures.append({"itemIdentifier": record["messageId"]})
    return {"batchItemFailures": failures}
```

*app.py. The test event has no Records list, so the loop simply skips it.*

- **exif_transpose:** applies the phone's rotation flag to the pixels, which fixes sideways photos.
- **Dropping EXIF:** the WebP files carry no camera metadata, so no GPS location leaks.
- **Idempotent by design:** the same key always produces the same output keys, so a duplicate event just overwrites identical files.
- **/tmp cleanup:** a warm Lambda reuses its /tmp, so files are removed after each photo.

```bash
aws lambda create-function \
  --function-name resize-photos \
  --package-type Image \
  --code ImageUri=111122223333.dkr.ecr.ap-south-1.amazonaws.com/resize-photos:1.0 \
  --role arn:aws:iam::111122223333:role/resize-photos-role \
  --memory-size 2048 --timeout 60 --ephemeral-storage Size=2048
```

*More memory also means more CPU for Lambda, so 2 GB resizes a 12 MB photo much faster than the 128 MB default.*

---

## 6. Step 4: Safety Checks and Status

A listings site cannot show unsafe images. Before resizing, the worker asks Amazon Rekognition for moderation labels on the original in S3.

![Decision flow for one photo, top to bottom. A new photo job arrives from the photo-jobs queue. Next is the moderation check with DetectModerationLabels, highlighted in yellow. If labels are found, the photo goes to the grey Rejected box, the status becomes REJECTED and the owner is told. If it is clean, it goes to fix and clean, which rotates the photo and strips EXIF. Then resize to three widths as WebP at quality 80, also yellow. Finally Ready, shown in black, with status READY in DynamoDB.](../images/aws-design-an-image-processing-pipeline/1796023978610-686950403.png)

*Unsafe photos stop early, so no public copy of them is ever created.*

```bash
aws rekognition detect-moderation-labels \
  --image '{"S3Object":{"Bucket":"homes-uploads","Name":"uploads/L88213/9f1c2a7be04d4c1e8a6b3d5f7e9a1c20.jpg"}}' \
  --min-confidence 80
```

*Run this by hand to see what the worker sees for a normal flat photo.*

```plaintext
{
    "ModerationLabels": [],
    "ModerationModelVersion": "7.0"
}
```

An empty list means no label scored 80 or higher. Tune the confidence on real data: too low and genuine photos of a bathroom get flagged, too high and bad uploads slip through. Borderline cases can go to a human review queue instead of an outright rejection.

---

## 7. Choosing Where the Work Runs

Lambda fits photos well, but not every media job is the same size.

| Option | Good fit | Limits to remember |
|---|---|---|
| Lambda | Photos and small files, seconds per item, spiky traffic | 15 minute timeout, up to 10,240 MB memory and /tmp |
| Step Functions plus Lambda | Multi step flows with branches, waits or human review | Pay per state transition on Standard workflows |
| ECS on Fargate workers | Long jobs such as video transcoding, steady heavy load | You scale tasks on queue depth yourself |
| AWS Batch | Large backfills, like reprocessing 20 million old photos | Built for queued batch jobs, not instant results |

For serving, CloudFront sits in front of `homes-media` with origin access control, so the bucket stays private and the long Cache-Control header lets edges keep files for a year. Originals are rarely read after processing, so a lifecycle rule moves them to a cheaper class:

```json
{
  "Rules": [
    {
      "ID": "originals-to-glacier-ir",
      "Status": "Enabled",
      "Filter": { "Prefix": "uploads/" },
      "Transitions": [{ "Days": 30, "StorageClass": "GLACIER_IR" }]
    }
  ]
}
```

*Applied with aws s3api put-bucket-lifecycle-configuration. Glacier Instant Retrieval still returns files in milliseconds if a photo ever needs reprocessing.*

---

## 8. Tara's Weekend, Replayed Properly

1. **Uploads moved to presigned URLs:** the API stopped streaming 12 MB files.
2. **Events flowed through SQS:** prefix and suffix filters, a DLQ after 3 failed receives.
3. **The worker became a Lambda image:** 2 GB memory, batch size 5, maximum concurrency 200.
4. **Safety came first:** moderation, rotation fix and EXIF removal on every photo.
5. **Pages used the right size:** 320 px for search cards, 800 px for listing pages, 1600 px for full screen.
6. **Backfill ran once:** 1.6 million old photos were pushed through the same queue over a night.

The next Sunday brought 46,000 uploads. Each photo was READY in about 4 to 6 seconds. The search page dropped from 58 MB to 1.9 MB and loaded in about 2 seconds on 4G. The t3.large was switched off, and the Lambda bill for the month came in lower than the instance had cost.

> 💡 **What changed**
> 
> Tara stopped processing photos in timed batches on one machine and started processing each photo as its own event. Scale, retries and cost then followed the real upload pattern instead of fighting it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: direct to S3 uploads with presigned URLs keep large files away from your servers.
- Reality: a queue between S3 and Lambda adds retries, a DLQ and burst control.
- Reality: Lambda handles photos well; long video jobs belong on Fargate or Batch.
- Reality: separate input and output buckets make recursive loops impossible by design.

**❌ Cons**

- Myth: uploads should always go through the API so it can check them.
- Myth: S3 triggering Lambda directly is always enough.
- Myth: every media job fits inside a Lambda function.
- Myth: a prefix filter alone is a safe way to avoid loops.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing outputs to the triggering bucket and prefix | Each output triggers the worker again, an infinite loop and a large bill | Use a separate output bucket |
| Using the raw key from the event | Keys with spaces or special characters fail with NoSuchKey | Decode with unquote_plus |
| Ignoring the EXIF orientation flag | Phone photos appear sideways | Apply exif_transpose before resizing |
| Serving originals as thumbnails | Pages weigh tens of MB | Generate fixed widths and use the smallest that fits |
| Default 128 MB memory | Resizes are slow and time out | Give the function 1 to 2 GB and measure |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Design a pipeline that resizes user uploads | Presigned upload, S3 event to SQS, Lambda worker, output bucket, CloudFront, status table |
| Why put SQS between S3 and Lambda? | Retries, DLQ, batching and a buffer during throttling or spikes |
| How do you avoid a recursive trigger? | Separate output bucket, or strict prefix filters, plus alarms on invocations |
| How do you handle duplicate events? | Deterministic output keys and idempotent status updates |
| When would you not use Lambda? | Long or heavy jobs like video, where Fargate or Batch fits better |

#### A weak answer and a strong one

> I would trigger a Lambda from S3 that resizes the image and saves it back to the bucket.

> Phones upload to an uploads bucket through presigned URLs. An S3 event goes to SQS with a DLQ, and a Lambda container image with Pillow checks moderation, fixes rotation, strips EXIF and writes WebP in three widths to a separate media bucket behind CloudFront. Output keys are deterministic so duplicate events are harmless, and DynamoDB tracks status for the app. For video I would switch the worker to Fargate.

The weak answer creates a recursive loop by saving back to the same bucket. The strong one avoids it and covers safety, duplicates and serving.

---

## 11. Try This Today

Build a mini version in the AWS Free Tier in under an hour.

- **Create:** two S3 buckets, an SQS queue with a DLQ, and the S3 to SQS notification with a `uploads/` prefix.
- **Deploy:** a Python Lambda with a public Pillow layer or the Dockerfile above, wired to the queue with batch size 5.
- **Test:** upload three phone photos, one with a space in its name, and confirm three WebP widths appear in the output bucket.
- **Clean up:** delete the buckets, queue and function so nothing keeps costing money.

---

## 12. Key Takeaways

- Let clients upload straight to S3 with short lived presigned URLs.
- Put SQS between S3 events and the worker for retries, a DLQ and burst control.
- Write results to a separate bucket so the worker can never trigger itself.
- Fix rotation, strip EXIF and run moderation before anything becomes public.
- Serve fixed widths through CloudFront and move rarely read originals to a cheaper storage class.
- Next up is **Deploy a Microservices Application**, which takes several services from one crowded server to their own containers on ECS behind a load balancer.
