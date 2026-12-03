# S3 Event Notifications

*AWS › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-s3-event-notifications

Kashvi was a cloud engineer at an insurance startup in Gurugram. New customers uploaded their Aadhaar and PAN as PDFs from the app, straight into an S3 bucket. A cron job on a small EC2 instance woke up every 5 minutes, listed the whole bucket, worked out which files were new and sent them for checking. With about 30 lakh documents in the bucket, each run made around 3,000 LIST calls.

The numbers looked bad from every side. A customer could wait up to 10 minutes after uploading before anything happened, and the product team found 18% of people closed the app in that gap. The LIST calls alone cost about ₹11,000 a month, and twice the cron job crashed during a big upload day and nobody noticed for hours. The bucket already knew the exact moment each file arrived. Nobody was listening.

Kashvi replaced the cron job with S3 Event Notifications in one sprint. This lesson walks through exactly how.

![Map of this topic. A black header node, S3 Event Notifications, points to six parts. Events, not polling, reacting on upload. Types and destinations, the four places events can go. Wiring it up with policies and the CLI. Reading the event, with keys, sizes and test events. Kashvi's KYC pipeline, from 10 minutes to seconds. And interview questions, what they really ask.](../images/aws-s3-event-notifications/1796023617217-4969060.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What S3 Event Notifications Are

> 💡 **In one line**
> 
> S3 Event Notifications let a bucket send a message to a Lambda function, an SQS queue, an SNS topic or Amazon EventBridge whenever something happens to an object, such as an upload, a delete or a restore, so your code reacts to changes instead of polling for them.

Without events, the only way to know a file arrived is to keep asking S3. Polling is slow because you only see changes at the next run, and it is wasteful because most runs find nothing. With events, S3 tells you. A notification usually arrives within seconds, though AWS documents that it can occasionally take a minute or longer.

Notifications are configured on the bucket itself, there is no extra charge for S3 to send them, and you pay only for whatever the destination does with the message.

---

## 2. Event Types and Destinations

You choose which events matter and where they go. These are the ones you will use most.

| Event type | Fires when | Typical use |
|---|---|---|
| s3:ObjectCreated:* | Put, Post, Copy or a completed multipart upload | Process uploads, thumbnails, virus scans |
| s3:ObjectRemoved:* | An object is deleted or a delete marker is created | Clean up search indexes or database rows |
| s3:ObjectRestore:Completed | A Glacier restore finishes | Tell the user an archived file is ready |
| s3:LifecycleExpiration:* | A lifecycle rule expires an object | Audit what lifecycle rules removed |
| s3:Replication:* | Replication fails or misses its time threshold | Alert on cross Region copy problems |

- **Lambda:** S3 invokes the function asynchronously. Simple and quick, and Lambda retries twice on errors.
- **SQS standard queue:** buffers events so a slow or broken consumer does not lose them. FIFO queues are not supported as a direct destination.
- **SNS standard topic:** fans one event out to several subscribers, such as email and two queues.
- **EventBridge:** sends every event from the bucket to the default event bus, where rules filter and route them.

---

## 3. How an Upload Becomes an Event

![Flow from top to bottom. An upload to the key incoming/aadhaar.pdf lands in the S3 bucket kyc-docs-prod. The filter match step checks the event type ObjectCreated and the prefix and suffix, highlighted in yellow. A matching event goes to the SQS queue kyc-uploads, which buffers events. A Lambda function, highlighted in yellow, reads the key and checks the document. The result is written to a separate bucket, shown in black.](../images/aws-s3-event-notifications/1796023618135-564403166.png)

*Kashvi's pipeline: S3 filters, SQS buffers, Lambda processes, and results go somewhere else.*

Filters work on the object key only: a **prefix** such as `incoming/` and a **suffix** such as `.pdf`. Wildcards are not supported. Inside one bucket configuration, two rules for the same event type cannot have overlapping prefixes and suffixes, because S3 would not know which rule wins. For richer filters, such as object size or several destinations for the same event, use EventBridge.

---

## 4. Wiring It Up From the Command Line

Two things must exist before S3 will send anything: permission on the destination and the notification configuration on the bucket. First, the SQS queue needs an access policy that lets S3 send messages, but only from this bucket and this account.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowS3ToSend",
      "Effect": "Allow",
      "Principal": {"Service": "s3.amazonaws.com"},
      "Action": "sqs:SendMessage",
      "Resource": "arn:aws:sqs:ap-south-1:123456789012:kyc-uploads",
      "Condition": {
        "ArnLike": {"aws:SourceArn": "arn:aws:s3:::kyc-docs-prod"},
        "StringEquals": {"aws:SourceAccount": "123456789012"}
      }
    }
  ]
}
```

*The access policy on the kyc-uploads queue. For a Lambda destination you would run aws lambda add-permission with principal s3.amazonaws.com instead.*

Next, the bucket configuration. Kashvi also turned on EventBridge delivery in the same file, for reasons we will see in section 6.

```json
{
  "QueueConfigurations": [
    {
      "Id": "kyc-pdf-uploads",
      "QueueArn": "arn:aws:sqs:ap-south-1:123456789012:kyc-uploads",
      "Events": ["s3:ObjectCreated:*"],
      "Filter": {
        "Key": {
          "FilterRules": [
            {"Name": "prefix", "Value": "incoming/"},
            {"Name": "suffix", "Value": ".pdf"}
          ]
        }
      }
    }
  ],
  "EventBridgeConfiguration": {}
}
```

*notification.json*

```bash
aws s3api put-bucket-notification-configuration \
  --bucket kyc-docs-prod \
  --notification-configuration file://notification.json

aws s3 cp aadhaar-front.pdf s3://kyc-docs-prod/incoming/cust-88213/aadhaar-front.pdf

aws sqs receive-message \
  --queue-url https://sqs.ap-south-1.amazonaws.com/123456789012/kyc-uploads \
  --max-number-of-messages 1 \
  --query 'Messages[0].Body' \
  --output text
```

*Apply the configuration, upload a test file, then peek at the queue.*

A successful put prints nothing. The message body is the S3 event. Here it is shortened to the fields you will actually use; your IDs and times will differ.

```plaintext
{"Records":[{"eventVersion":"2.1","eventSource":"aws:s3","awsRegion":"ap-south-1",
"eventTime":"2026-11-30T07:41:12.384Z","eventName":"ObjectCreated:Put",
"s3":{"bucket":{"name":"kyc-docs-prod","arn":"arn:aws:s3:::kyc-docs-prod"},
"object":{"key":"incoming/cust-88213/aadhaar-front.pdf","size":284113,
"eTag":"9b2cf535f27731c974343645a3985328","sequencer":"0067A1C2D3E4F5A6B7"}}}]}
```

> **Note**
> 
> `put-bucket-notification-configuration` replaces the whole configuration. It does not add to it. If someone else already set up a Lambda trigger on the bucket and you put only your queue rule, their trigger silently disappears. Always run `get-bucket-notification-configuration` first and merge.

---

## 5. Reading the Event in Lambda

Kashvi connected the queue to a Lambda function with an event source mapping, so Lambda polls SQS and receives messages in batches.

```bash
aws lambda create-event-source-mapping \
  --function-name kyc-check \
  --event-source-arn arn:aws:sqs:ap-south-1:123456789012:kyc-uploads \
  --batch-size 10 \
  --function-response-types ReportBatchItemFailures
```

The function has to handle three details that catch almost everyone: the S3 event is wrapped inside the SQS message body, object keys arrive URL encoded so a space becomes `+`, and S3 sends an `s3:TestEvent` message with no `Records` when you first save the configuration.

```python
import json
import urllib.parse

import boto3

s3 = boto3.client("s3")


def handler(event, context):
    failures = []
    for message in event["Records"]:
        body = json.loads(message["body"])
        if "Records" not in body:
            continue
        try:
            for record in body["Records"]:
                bucket = record["s3"]["bucket"]["name"]
                key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])
                size = record["s3"]["object"]["size"]
                print(f"processing s3://{bucket}/{key} ({size} bytes)")
                s3.copy_object(
                    Bucket="kyc-checked-prod",
                    Key=key.replace("incoming/", "checked/", 1),
                    CopySource={"Bucket": bucket, "Key": key},
                )
        except Exception:
            failures.append({"itemIdentifier": message["messageId"]})
    return {"batchItemFailures": failures}
```

*The real function calls a document check service. Here it copies the file to a separate bucket to keep the example short.*

Returning `batchItemFailures` tells Lambda to retry only the failed messages, not the whole batch. In CloudWatch Logs one invocation looks like this; your IDs and timings will differ.

```plaintext
START RequestId: 4f1c2b9d-8e7a-4b5c-9d3e-2f10a1b2c3d4 Version: $LATEST
processing s3://kyc-docs-prod/incoming/cust-88213/aadhaar-front.pdf (284113 bytes)
END RequestId: 4f1c2b9d-8e7a-4b5c-9d3e-2f10a1b2c3d4
REPORT RequestId: 4f1c2b9d-8e7a-4b5c-9d3e-2f10a1b2c3d4 Duration: 412.35 ms Billed Duration: 413 ms Memory Size: 256 MB Max Memory Used: 88 MB
```

---

## 6. Direct Notifications or EventBridge

Both deliver the same facts about an object. They differ in how much routing you get.

|  | Direct S3 notification | Through EventBridge |
|---|---|---|
| Destinations | Lambda, SQS standard, SNS standard | Many targets, including Step Functions, SQS, Lambda and API destinations |
| Filtering | Key prefix and suffix only | Key, size, requester, reason and other event fields |
| Same event, several consumers | Not with overlapping filters; use SNS fan out | Yes, any number of rules can match |
| Archive and replay | No | Yes, with an event archive |
| Setup | One configuration per bucket | Turn it on once, then write rules |

Kashvi used SQS for the main KYC flow and EventBridge for a second consumer, the fraud team's Step Functions workflow, using a rule like this.

```json
{
  "source": ["aws.s3"],
  "detail-type": ["Object Created"],
  "detail": {
    "bucket": {"name": ["kyc-docs-prod"]},
    "object": {
      "key": [{"prefix": "incoming/"}],
      "size": [{"numeric": [">", 0]}]
    }
  }
}
```

*EventBridge event pattern: Object Created events under incoming/ with a size above zero.*

---

## 7. Delivery Is At Least Once

S3 promises that each event is delivered **at least once**. Rarely, the same event arrives twice, and events for different objects can arrive out of order. Your consumer must be safe to run twice on the same file.

![Reliable processing in two rows. First row: the S3 event, delivered at least once, goes into the SQS queue, which holds and retries messages, and then to Lambda in a batch of 10. Second row: a dedupe check with a conditional DynamoDB put, highlighted in yellow, then process once and skip duplicates, also yellow, and finally failures, which retry and then go to a dead letter queue, shown in black.](../images/aws-s3-event-notifications/1796023618758-899445470.png)

*Assume duplicates and make processing idempotent. Failed messages end up in a DLQ instead of vanishing.*

- **Idempotency:** record the bucket, key and `sequencer` with a conditional write in DynamoDB. If the write fails because the item exists, skip it.
- **Ordering:** for the same object key, a higher `sequencer` value means a later event. Across different keys there is no order.
- **Dead letter queue:** set a redrive policy on the queue, for example `maxReceiveCount` of 5, so a poison file does not block everything else.

> 💡 **The rule to remember**
> 
> Never write output back into the same prefix that triggers your function. A function that reads incoming/ and writes to incoming/ triggers itself again and again, and the bill grows every second until someone notices. Use a separate bucket or a different prefix.

---

## 8. Kashvi's KYC Pipeline, Rebuilt

1. **Queue first:** created the kyc-uploads queue with a DLQ and the S3 access policy.
2. **Configure the bucket:** one rule for ObjectCreated under `incoming/` ending in `.pdf`, merged with the existing configuration.
3. **Deploy the function:** the kyc-check Lambda with batch size 10 and partial batch failures.
4. **Backfill:** one last listing pushed the files from the cutover window into the queue, so nothing was missed.
5. **Switch off the cron job** and terminate its EC2 instance.

The difference showed up in the first week. Documents were checked within about 15 seconds of upload instead of up to 10 minutes, and the drop off at the KYC step fell from 18% to under 6%. The LIST bill of ₹11,000 a month disappeared. On a sale day with 40,000 uploads the queue absorbed the spike, Lambda scaled out, and the DLQ stayed empty.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: delivery is at least once, so duplicates can happen and code must be idempotent.
- Reality: events usually arrive in seconds, but AWS does not promise a fixed time.
- Reality: a put replaces the whole notification configuration on the bucket.
- Reality: direct filters only support key prefix and suffix; EventBridge filters on much more.

**❌ Cons**

- Myth: every event arrives exactly once and in order.
- Myth: notifications are instant and real time.
- Myth: adding a new rule keeps the rules that are already there.
- Myth: you can filter direct notifications on file size or wildcards.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing output to the trigger prefix | The function triggers itself in a loop | Write to another bucket or prefix |
| Using the raw key from the event | Keys with spaces or symbols fail with NoSuchKey | Decode with unquote_plus first |
| No permission on the destination | Saving the configuration fails to validate the destination | Add the queue policy or lambda add-permission first |
| Not skipping s3:TestEvent | The function crashes on the first message | Skip bodies without Records |
| Lambda directly, no queue, for heavy work | Failures after retries are lost | Put SQS with a DLQ in between |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which destinations are supported? | Lambda, SQS standard, SNS standard and EventBridge; no FIFO directly |
| Why put SQS between S3 and Lambda? | Buffering, retries, DLQ, batch control and partial failures |
| What delivery guarantee does S3 give? | At least once, possible duplicates, sequencer for per object order |
| When would you use EventBridge? | Several consumers, richer filters, more targets, archive and replay |
| How do you avoid a recursive loop? | Separate output bucket or prefix, and alarms on invocations |

#### A weak answer and a strong one

> S3 events trigger Lambda when a file is uploaded, so you do not need to poll.

> S3 can send ObjectCreated and other events to Lambda, SQS, SNS or EventBridge. For real workloads I put SQS with a DLQ in front of Lambda and make the handler idempotent, because delivery is at least once. In my last project this replaced a 5 minute polling cron job and cut KYC checks from 10 minutes to about 15 seconds.

---

## 11. Try This Today

Build an upload trigger in about 15 minutes. It stays well inside the AWS free tier.

- **Create a bucket:** such as `my-events-lab-2026` in ap-south-1. Bucket names are global, so add something unique.
- **Create a function:** a Python Lambda that prints the decoded key from `event["Records"]`.
- **Add the trigger:** in the function's console page, add an S3 trigger for All object create events with the prefix `uploads/`. The console adds the permission for you.
- **Test it:** upload a file with a space in its name and read the CloudWatch log. Then run the commands below and delete everything when done.

```bash
aws s3api get-bucket-notification-configuration --bucket my-events-lab-2026
aws s3 cp test.txt s3://my-events-lab-2026/uploads/test.txt
```

---

## 12. Key Takeaways

- S3 Event Notifications replace polling: the bucket tells Lambda, SQS, SNS or EventBridge when objects change.
- Direct filters are key prefix and suffix only; EventBridge adds richer filters and many consumers.
- A put replaces the whole configuration, so always read and merge first.
- Delivery is at least once and not ordered, so use SQS, a DLQ and idempotent handlers.
- Decode keys with unquote_plus, skip test events and never write back to the trigger prefix.
- Next up is **Serverless Best Practices**, which pulls API Gateway, S3 events and Lambda together into habits that keep serverless systems fast, cheap and safe.
