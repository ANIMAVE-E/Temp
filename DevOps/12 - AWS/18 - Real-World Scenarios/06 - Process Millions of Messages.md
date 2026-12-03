# Process Millions of Messages

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-process-millions-of-messages

Yuvan was the platform engineer at a payments app in Pune. Every UPI payment, refund and cashback created an event, and every event became an SMS or push alert for the customer. On a normal day that was about 9 million messages. A Python worker on two EC2 instances pulled them from an SQS queue, one message per call, with 20 threads each. It managed roughly 160 messages a second, and the evening peaks drained away overnight, so nobody worried.

Then came the Diwali sale. Traffic hit 31 million messages in a day, with a peak near 2,900 messages a second at 8 PM. By 9 PM the queue held 4.2 million messages and the oldest one was 3 hours and 10 minutes old. Customers paid at a shop counter and got the "payment received" alert after they had reached home. The support team logged 1,800 tickets that night. Worse, a few hundred malformed messages kept failing and coming back, because the queue had no dead letter queue.

Yuvan did not need a new technology. The design had simply never been sized for real volume.

![Map of this topic. At the top is Process Millions of Messages. Below it are six parts: throughput maths, where workers equal rate times time. Failures and DLQs, retries without blocking. Pick the right pipe, SQS, SNS, Kinesis or MSK. Watch the backlog, using the age of the oldest message. Batch everything, on producers and consumers. And interview questions about scale and duplicates.](../images/aws-process-millions-of-messages/1796023759738-620444469.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Processing Millions of Messages Really Means

> 💡 **In one line**
> 
> Processing millions of messages means designing producers, a queue or stream, and a fleet of consumers so that the rate you finish work always matches or beats the rate new work arrives, while failures and duplicates are handled without losing data.

Millions sounds huge, but convert it to a per second rate first. 31 million messages in a day is about 360 messages a second on average. Real traffic is never flat, though. Yuvan's peak was eight times the average, so the system had to handle about 2,900 messages a second for an hour.

The next number is how long one message takes to process. Each alert needed a call to the SMS gateway, about 120 milliseconds. Little's law gives the concurrency you need:

```plaintext
workers needed = arrival rate x processing time
               = 2,900 messages per second x 0.12 seconds
               = 348 messages being processed at the same time
```

*The old setup had 40 threads in total. It was never going to keep up with the sale peak.*

---

## 2. Pick the Right Pipe

AWS has several services that move messages, and they are not interchangeable.

| Service | Best for | Ordering and delivery | Scaling notes |
|---|---|---|---|
| SQS standard queue | Independent tasks, each done once by any worker | Best effort order, at least once delivery | Very high throughput with no capacity to plan |
| SQS FIFO queue | Tasks that must run in order per customer or account | Strict order per message group, deduplication window of 5 minutes | Lower limits than standard; high throughput mode raises them |
| SNS plus SQS (fan out) | One event that several teams must each process | Each subscribed queue gets its own copy | Each queue and its consumers scale on their own |
| Kinesis Data Streams | Ordered event streams that several readers replay | Ordered per shard, records kept 24 hours by default, up to 365 days | Each shard takes up to 1 MB or 1,000 records a second of writes; on demand mode adds shards for you |
| Amazon MSK | Teams already built on Apache Kafka | Ordered per partition, long retention | You plan brokers and partitions, or use MSK Serverless |

Yuvan's alerts were independent tasks. The order of two alerts for different customers did not matter, and a rare duplicate SMS was acceptable if the code guarded against it. That points to an **SQS standard queue**. The analytics team also wanted every transaction event, so an **SNS topic** in front fans the same event out to a second queue.

---

## 3. The Architecture That Keeps Up

![Architecture from top to bottom. The payments API publishes transaction events to an SNS topic called txn-events. The topic delivers a copy to the SQS alerts queue, a standard queue with long polling, highlighted in yellow, and another copy to the SQS ledger queue for the analytics team. The alerts queue feeds Lambda consumers that process batches of 100, also yellow. A dotted line from the alerts queue goes to a grey dead letter queue called alerts-dlq after 5 failed receives. The Lambda consumers call the SMS and push gateway, shown in black, and the customer gets the alert.](../images/aws-process-millions-of-messages/1796023762804-16938986.png)

*Producers, queue and consumers are separate, so each part scales and fails on its own.*

- **Producers never wait for consumers:** the payments API publishes and returns. A slow SMS gateway cannot slow down payments.
- **Each consumer group has its own queue:** if analytics falls behind, alerts are not affected.
- **Consumers scale on backlog:** Lambda adds pollers and concurrent invocations when the queue grows, up to a limit you set.
- **Failures leave the main path:** a message that fails five times moves to the dead letter queue instead of looping forever.

---

## 4. Batch on the Producer Side

SQS and SNS bill per request, and every API call has network overhead. Sending one message per call at 2,900 messages a second means 2,900 calls a second. `SendMessageBatch` and SNS `PublishBatch` accept up to 10 messages per call, so the same load needs about 290 calls.

```bash
aws sqs send-message-batch \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/alerts \
  --entries file://batch.json
```

*Each entry in batch.json has an Id that is unique inside the batch and a MessageBody.*

```json
[
  { "Id": "1", "MessageBody": "{\"txn_id\":\"TXN884120\",\"amount\":450}" },
  { "Id": "2", "MessageBody": "{\"txn_id\":\"TXN884121\",\"amount\":1200}" }
]
```

*batch.json with two entries. A real producer fills up to 10.*

The response lists what succeeded and what failed. The output below is the shape the AWS CLI returns; the IDs will differ.

```plaintext
{
    "Successful": [
        { "Id": "1", "MessageId": "5fea7756-0ea4-451a-a703-a558b933e274", "MD5OfMessageBody": "0e024d309850c78cba5eabbeff7cae71" },
        { "Id": "2", "MessageId": "7a3d1c2e-91b4-4f6e-8d2a-3b5c6e7f8a90", "MD5OfMessageBody": "4d6c2b1a9e8f7a6b5c4d3e2f1a0b9c8d" }
    ]
}
```

> **Note**
> 
> A batch call can succeed overall while some entries fail. Always check the Failed list in the response and retry only those entries.

---

## 5. Consume in Batches With Lambda

Lambda reads SQS through an **event source mapping**. Lambda runs the pollers, invokes your function with a batch, and deletes the messages when it succeeds.

```bash
aws lambda create-event-source-mapping \
  --function-name send-alerts \
  --event-source-arn arn:aws:sqs:ap-south-1:111122223333:alerts \
  --batch-size 100 \
  --maximum-batching-window-in-seconds 2 \
  --function-response-types ReportBatchItemFailures \
  --scaling-config MaximumConcurrency=400
```

- **--batch-size 100:** up to 100 messages per invocation. Standard queues allow up to 10,000 when a batching window is set.
- **--maximum-batching-window-in-seconds 2:** wait up to 2 seconds to fill a batch. Bigger batches at quiet times, small delay.
- **ReportBatchItemFailures:** the function returns only the failed message IDs, so one bad message does not force all 100 to be retried.
- **MaximumConcurrency=400:** a ceiling, so a backlog cannot exhaust the account's Lambda concurrency or flood the SMS gateway.

Here is the handler. Because SQS standard delivers at least once, it claims each transaction ID in a DynamoDB table before sending, so a duplicate delivery never sends a second SMS.

```python
import json
import os
import time
import urllib.request

import boto3
from botocore.exceptions import ClientError

table = boto3.resource("dynamodb").Table(os.environ["DEDUP_TABLE"])
GATEWAY_URL = os.environ["GATEWAY_URL"]


def claim(txn_id):
    try:
        table.put_item(
            Item={"txn_id": txn_id, "expires_at": int(time.time()) + 86400},
            ConditionExpression="attribute_not_exists(txn_id)",
        )
        return True
    except ClientError as err:
        if err.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return False
        raise


def send_alert(txn):
    req = urllib.request.Request(
        GATEWAY_URL,
        data=json.dumps(txn).encode(),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=5) as resp:
        if resp.status >= 300:
            raise RuntimeError(f"gateway returned {resp.status}")


def handler(event, context):
    failures = []
    for record in event["Records"]:
        try:
            txn = json.loads(record["body"])
            if not claim(txn["txn_id"]):
                continue
            try:
                send_alert(txn)
            except Exception:
                table.delete_item(Key={"txn_id": txn["txn_id"]})
                raise
        except Exception:
            failures.append({"itemIdentifier": record["messageId"]})
    return {"batchItemFailures": failures}
```

*send_alerts.py. The expires_at attribute is used as the DynamoDB TTL, so old claims clean themselves up after a day.*

On ECS or EC2 consumers, call `ReceiveMessage` with `MaxNumberOfMessages` 10 and `WaitTimeSeconds` 20, delete with `DeleteMessageBatch`, and scale tasks on backlog.

---

## 6. Handle Failures Without Blocking the Queue

When a consumer receives a message, SQS hides it for the **visibility timeout**. If the consumer deletes it in time, it is gone. If not, it becomes visible again and its receive count goes up. A **redrive policy** moves it to a dead letter queue once the count crosses a limit.

![Life of one SQS message from top to bottom. Message sent, visible in the queue. Consumer receives it, and it is hidden for 180 seconds, highlighted in yellow. From there it goes one of two ways. Success, shown in black: DeleteMessage removes it. Failure or timeout: it becomes visible again and the receive count goes up by 1, with a dotted retry line back to the receive step. When the count reaches 5 it is moved to the grey dead letter queue and kept for investigation.](../images/aws-process-millions-of-messages/1796023765617-388858195.png)

*Every failed attempt makes the message visible again until the redrive policy moves it out.*

```bash
aws sqs set-queue-attributes \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/alerts \
  --attributes file://alerts-attributes.json
```

```json
{
  "VisibilityTimeout": "180",
  "RedrivePolicy": "{\"deadLetterTargetArn\":\"arn:aws:sqs:ap-south-1:111122223333:alerts-dlq\",\"maxReceiveCount\":\"5\"}"
}
```

*alerts-attributes.json. The Lambda timeout is 30 seconds, and AWS recommends a visibility timeout of at least six times the function timeout.*

Two details matter at scale. First, give the DLQ the maximum retention of 14 days, because a standard queue message keeps its original enqueue time when it moves, so it can expire sooner than you expect. Second, once the bug is fixed, move the messages back with a redrive task instead of a hand written script:

```bash
aws sqs set-queue-attributes \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/alerts-dlq \
  --attributes MessageRetentionPeriod=1209600

aws sqs start-message-move-task \
  --source-arn arn:aws:sqs:ap-south-1:111122223333:alerts-dlq
```

*Without a destination ARN, the move task sends messages back to the queue they came from.*

---

## 7. Watch the Backlog, Not Just the Errors

At this volume, errors are not the first sign of trouble. A growing backlog is. Two SQS metrics tell you whether you are keeping up:

- **ApproximateNumberOfMessagesVisible:** how many messages are waiting. Steady growth means you are falling behind.
- **ApproximateAgeOfOldestMessage:** how late your slowest customer is. This is the number customers actually feel.

```bash
aws sqs get-queue-attributes \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/alerts \
  --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible
```

On the bad Diwali night it returned roughly this: millions waiting, only a few hundred in flight.

```plaintext
{
    "Attributes": {
        "ApproximateNumberOfMessages": "4213877",
        "ApproximateNumberOfMessagesNotVisible": "812"
    }
}
```

Yuvan added an alarm that pages the on call engineer when the oldest message is older than 5 minutes for 3 minutes in a row:

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name alerts-queue-lagging \
  --namespace AWS/SQS \
  --metric-name ApproximateAgeOfOldestMessage \
  --dimensions Name=QueueName,Value=alerts \
  --statistic Maximum --period 60 --evaluation-periods 3 \
  --threshold 300 --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:ap-south-1:111122223333:oncall-page
```

Also alarm on any message in the DLQ, and watch Lambda `Throttles`, which mean the account concurrency limit was hit.

---

## 8. Yuvan's Next Sale, Replayed Properly

Before the Republic Day sale, Yuvan rebuilt the pipeline in four working days.

1. **Did the maths:** planned for 3,500 messages a second at peak, which needs about 420 in flight at 120 milliseconds each.
2. **Batched the producer:** the payments API switched to SNS `PublishBatch` with 10 events per call.
3. **Moved consumers to Lambda:** batch size 100, 2 second window, partial batch responses, maximum concurrency 450.
4. **Made processing idempotent:** DynamoDB claims on `txn_id` with a one day TTL.
5. **Added a DLQ:** `maxReceiveCount` of 5, 14 day retention, and an alarm on its depth.
6. **Load tested:** replayed 5 million recorded events from the last sale into a staging queue and watched the oldest message age.

On sale day the peak reached 3,100 messages a second. The backlog never went above 40,000 messages, and the oldest message was never older than 22 seconds. 211 malformed events landed in the DLQ, got fixed the next morning and were redriven in four minutes. Support tickets about late alerts: zero.

> 💡 **What changed**
> 
> The queue service was the same SQS that failed before. What changed was the design around it: batching on both sides, concurrency sized from real numbers, idempotent consumers, a dead letter queue and alarms on message age.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: SQS standard queues scale to very high throughput; the consumers are usually the bottleneck.
- Reality: at least once delivery means duplicates will happen at this volume, so idempotency is required.
- Reality: a DLQ isolates bad messages so the good ones keep flowing.
- Reality: Kinesis fits ordered, replayable streams; independent tasks are simpler on SQS.

**❌ Cons**

- Myth: millions of messages need Kafka or a big cluster to plan.
- Myth: duplicates are so rare you can ignore them.
- Myth: retrying failed messages forever is the safest choice.
- Myth: Kinesis is always the better choice at high volume.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Receiving one message per call with short polling | Huge request bills and many empty responses | Receive 10 at a time with WaitTimeSeconds of 20 |
| Visibility timeout shorter than processing time | Messages reappear and get processed twice | Set it to at least six times the Lambda timeout |
| No dead letter queue | Poison messages loop until retention ends | Add a redrive policy with maxReceiveCount around 5 |
| Failing the whole batch for one bad message | 99 good messages get retried with it | Use ReportBatchItemFailures |
| No concurrency ceiling | Consumers flood the database or gateway downstream | Set MaximumConcurrency to what downstream can take |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you process 50 million messages a day? | Convert to a peak per second rate, size concurrency, SQS or Kinesis choice, batching, DLQ, backlog alarms |
| SQS or Kinesis? | Independent tasks versus ordered replayable streams with several readers |
| How do you handle duplicates? | At least once delivery, idempotency key in DynamoDB with a conditional write, or FIFO deduplication |
| One message keeps failing. What happens? | Visibility timeout, receive count, redrive to a DLQ, partial batch responses |
| How do you know consumers are keeping up? | ApproximateAgeOfOldestMessage and queue depth trends, not only error counts |

#### A weak answer and a strong one

> I would put the messages in SQS and use Lambda because it scales automatically.

> First I turn millions per day into a peak rate, say 3,000 a second, and multiply by processing time to get the concurrency I need. For independent tasks I use an SQS standard queue, batch sends of 10, and a Lambda event source mapping with batches of 100, partial batch failures and a concurrency cap that protects downstream. Consumers are idempotent because delivery is at least once. A DLQ catches poison messages, and I alarm on the age of the oldest message. That took our sale day backlog from 4 million to under 40,000.

---

## 11. Try This Today

Build a small version in about 30 minutes inside the AWS Free Tier. SQS and Lambda each include one million requests a month for free. Use AWS CloudShell so nothing is installed on your laptop.

- **Create two queues:** `alerts-lab` and `alerts-lab-dlq`, then attach a redrive policy with `maxReceiveCount` of 3.
- **Send a batch:** use `aws sqs send-message-batch` with 10 entries, one of them with a body that is not valid JSON.
- **Add a consumer:** a Python Lambda that parses JSON and returns `batchItemFailures`, wired with an event source mapping and batch size 10.
- **Watch it:** after a few minutes, check that nine messages are gone and the bad one sits in the DLQ. Then delete the mapping and queues.

---

## 12. Key Takeaways

- Turn millions per day into a peak rate, then use rate times processing time to size concurrency.
- Use SQS standard for independent tasks, SNS plus SQS for fan out, and Kinesis or MSK for ordered replayable streams.
- Batch on both sides: 10 messages per send call and large batches with partial failures on the consumer.
- Delivery is at least once, so make consumers idempotent with a key like the transaction ID.
- A dead letter queue and an alarm on the age of the oldest message keep failures and lag visible.
- Next up is **Design an Image Processing Pipeline**, which applies the same queue and worker ideas to resizing and checking millions of user uploaded photos.
