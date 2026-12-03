# SQS

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sqs

Esha was a backend engineer at a concert ticketing startup in Pune. Big shows opened at 12 noon and the whole city tried to book at once. The booking API did everything in one request: save the booking, generate a PDF ticket, and send it by email over SMTP. Each PDF and email took about 3.5 seconds. On a normal day nobody noticed.

Then came the drop for a sold out December show. In the first 15 minutes 22,000 people tried to book. The API servers were all busy waiting on PDF rendering and the mail server, p99 latency went from 400 ms to 28 seconds, and about 1,900 requests timed out at the load balancer even though many of those fans had already paid. The support inbox filled with 1,400 angry emails by evening. In the post mortem, the CTO drew one box between the API and the email code and wrote a single word in it: **queue**. Esha volunteered to build it on Amazon SQS.

![Map of this topic. A black header node says SQS and points to a dashed group of six parts. Why queues help, decouple fast and slow work. Dead letter queues, park the poison messages. Standard vs FIFO, order, duplicates and speed. Workers and Terraform, Esha's sale day fix. Message lifecycle, send, receive, delete. And interview questions, what they really ask, in grey.](../images/aws-sqs/1796033653615-30859642.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SQS Is and Why Queues Help

> 💡 **In one line**
> 
> Amazon Simple Queue Service (SQS) is a fully managed message queue: one part of your system drops a message in, another part picks it up later and processes it, so the two never have to be up, fast or scaled at the same time.

A queue sits between a **producer** (the code that has work to hand off) and a **consumer** (the code that does the work). The producer only has to put a small message on the queue, which takes a few milliseconds. The consumer pulls messages whenever it is ready. If the consumer is slow, crashed or being deployed, messages simply wait.

SQS has no servers to manage and no size to choose. You pay per request, and the first 1 million requests every month are free.

![Flow from top to bottom: fans book tickets, 22,000 bookings in 15 minutes. The booking API saves the booking and replies fast. It sends a message to the SQS queue named ticket-jobs, highlighted in yellow, which holds the backlog. A worker fleet pulls 10 messages at a time. The final step, in black, is the PDF ticket and email sent within minutes. A dotted arrow from the queue goes to a grey dead letter queue that holds messages which failed 5 times.](../images/aws-sqs/1796033654282-472996406.png)

*The API only does the fast part. The slow part moves behind the queue.*

This is the pattern Esha needed: the API sends one message and replies in under 200 ms, and workers make PDFs and emails at their own pace.

---

## 2. Standard Queues and FIFO Queues

When you create a queue you pick one of two types, and you cannot change it later.

|  | Standard queue | FIFO queue |
|---|---|---|
| Ordering | Best effort, messages can arrive out of order | Strict order within each message group |
| Delivery | At least once, a message can arrive twice | Exactly once processing within a 5 minute deduplication window |
| Throughput | Nearly unlimited | 300 messages per second per API action, 3,000 with batching, far more in high throughput mode |
| Name | Any valid name, such as ticket-jobs | Must end in .fifo, such as seat-holds.fifo |
| Extra fields when sending | None | MessageGroupId, and a MessageDeduplicationId unless content based deduplication is on |
| Good for | Emails, image resizing, background jobs | Payments, seat holds, ledger updates per account |

Esha used a Standard queue for ticket emails, where a rare duplicate is harmless. For seat holds, where a HOLD must never be processed after its RELEASE, the team later added a FIFO queue with the show ID as the message group, so each show gets its own ordered lane.

> **Note**
> 
> Standard queues can deliver a message more than once. Make every consumer idempotent: processing the same message twice must leave the system in the same state as processing it once.

---

## 3. The Message Lifecycle and the Visibility Timeout

The single most important idea in SQS is that receiving a message does not remove it. A worker has to delete it explicitly after the work succeeds.

![Lifecycle. Top row from left to right: SendMessage, message stored safely. ReceiveMessage, a worker gets it. Visibility timeout in yellow, hidden for 60 seconds. Two paths lead below: work succeeds and DeleteMessage removes it, in black, or the worker crashes and the message reappears and is retried.](../images/aws-sqs/1796033654907-157666365.png)

*A received message is only hidden, never removed, until the worker deletes it.*

- **Send:** the producer calls SendMessage and SQS stores the message across several Availability Zones.
- **Receive:** a consumer calls ReceiveMessage and gets up to 10 messages, each with a `ReceiptHandle`.
- **Visibility timeout:** while a worker is busy, SQS hides the message from other consumers. The default is 30 seconds and the maximum is 12 hours.
- **Delete:** after success the worker calls DeleteMessage with the receipt handle. Only now is the message gone.
- **Retry:** if the worker crashes or never deletes, the timeout expires, the message becomes visible again and another worker picks it up.

Other settings you will tune: **long polling** (`ReceiveMessageWaitTimeSeconds` up to 20 seconds, so an empty queue does not burn requests), **message retention** (1 minute to 14 days, default 4 days), **delay** (hold new messages back for up to 15 minutes) and the **maximum message size**. For bigger payloads, store the file in S3 and send only its key.

---

## 4. Hands On With the AWS CLI

These commands use AWS CLI v2 in the Mumbai region.

```json
{
  "VisibilityTimeout": "60",
  "ReceiveMessageWaitTimeSeconds": "20",
  "MessageRetentionPeriod": "345600",
  "SqsManagedSseEnabled": "true",
  "RedrivePolicy": "{\"deadLetterTargetArn\":\"arn:aws:sqs:ap-south-1:123456789012:ticket-jobs-dlq\",\"maxReceiveCount\":\"5\"}"
}
```

*ticket-jobs-attrs.json. All attribute values are strings, even numbers.*

```bash
export AWS_REGION=ap-south-1

aws sqs create-queue --queue-name ticket-jobs-dlq \
  --attributes MessageRetentionPeriod=1209600

aws sqs create-queue --queue-name ticket-jobs \
  --attributes file://ticket-jobs-attrs.json
```

*The DLQ keeps messages for the full 14 days.*

```plaintext
{
    "QueueUrl": "https://sqs.ap-south-1.amazonaws.com/123456789012/ticket-jobs-dlq"
}
{
    "QueueUrl": "https://sqs.ap-south-1.amazonaws.com/123456789012/ticket-jobs"
}
```

#### Send, receive and delete

```bash
Q=https://sqs.ap-south-1.amazonaws.com/123456789012/ticket-jobs

aws sqs send-message --queue-url "$Q" \
  --message-body '{"bookingId":"BK-55102","email":"fan@example.com","seats":2}'

aws sqs receive-message --queue-url "$Q" \
  --max-number-of-messages 10 \
  --wait-time-seconds 20 \
  --message-system-attribute-names ApproximateReceiveCount
```

*ReceiveMessage waits up to 20 seconds for messages to arrive.*

The output below is what a test queue in a sandbox account returns; IDs and receipt handles will differ for you, and real receipt handles are much longer.

```plaintext
{
    "MD5OfMessageBody": "1d5ebbc145bbd2e7dcadeab70c020079",
    "MessageId": "6f1c2a9e-4b7d-4c1e-9a55-2d8e0b3f7a11"
}
{
    "Messages": [
        {
            "MessageId": "6f1c2a9e-4b7d-4c1e-9a55-2d8e0b3f7a11",
            "ReceiptHandle": "AQEBzW1xk9Q=",
            "MD5OfBody": "1d5ebbc145bbd2e7dcadeab70c020079",
            "Body": "{\"bookingId\":\"BK-55102\",\"email\":\"fan@example.com\",\"seats\":2}",
            "Attributes": {
                "ApproximateReceiveCount": "1"
            }
        }
    ]
}
```

```bash
aws sqs delete-message --queue-url "$Q" --receipt-handle "AQEBzW1xk9Q="

aws sqs get-queue-attributes --queue-url "$Q" \
  --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible
```

*delete-message prints nothing on success. The attributes show the backlog: messages waiting and messages currently being worked on.*

```plaintext
{
    "Attributes": {
        "ApproximateNumberOfMessages": "18240",
        "ApproximateNumberOfMessagesNotVisible": "120"
    }
}
```

#### A FIFO queue for seat holds

```bash
aws sqs create-queue --queue-name seat-holds.fifo \
  --attributes FifoQueue=true,ContentBasedDeduplication=false

aws sqs send-message \
  --queue-url https://sqs.ap-south-1.amazonaws.com/123456789012/seat-holds.fifo \
  --message-body '{"bookingId":"BK-55102","action":"HOLD"}' \
  --message-group-id show-PUN-1207 \
  --message-deduplication-id BK-55102-HOLD
```

*Messages with the same group ID are delivered in order. Sending the same deduplication ID again within 5 minutes is accepted but not delivered twice.*

---

## 5. Dead Letter Queues and Redrive

Some messages can never succeed. An email address is malformed, or a bug crashes the worker on one input. Without protection such a **poison message** comes back after every visibility timeout, forever, wasting workers and hiding real failures.

A **dead letter queue** (DLQ) is a normal queue that the main queue points to through its `RedrivePolicy`. Every time a message is received, SQS increases its `ApproximateReceiveCount`. When that count goes past `maxReceiveCount` (5 in Esha's setup), SQS moves the message to the DLQ instead of offering it again. The DLQ must be the same type as the source: a FIFO queue needs a FIFO DLQ.

Once the bug is fixed, you move the messages back with a redrive task. Without a destination, SQS sends each message back to the queue it originally came from.

```bash
aws sqs start-message-move-task \
  --source-arn arn:aws:sqs:ap-south-1:123456789012:ticket-jobs-dlq \
  --max-number-of-messages-per-second 50
```

*Moves DLQ messages back to their source queue at 50 per second so the workers are not flooded.*

```plaintext
{
    "TaskHandle": "eyJ0YXNrSWQiOiI4YjJmMWM0ZSJ9"
}
```

Always alarm when the DLQ's `ApproximateNumberOfMessagesVisible` reaches 1. A DLQ nobody watches is a slower way to lose messages.

---

## 6. A Worker in Python and the Queue in Terraform

Esha's first worker was a small Python loop with boto3, run as a container on ECS.

```python
import json
import boto3

QUEUE_URL = "https://sqs.ap-south-1.amazonaws.com/123456789012/ticket-jobs"
sqs = boto3.client("sqs", region_name="ap-south-1")


def make_ticket(job):
    print(f"PDF and email sent for {job['bookingId']}")


while True:
    resp = sqs.receive_message(
        QueueUrl=QUEUE_URL,
        MaxNumberOfMessages=10,
        WaitTimeSeconds=20,
    )
    for msg in resp.get("Messages", []):
        job = json.loads(msg["Body"])
        make_ticket(job)
        sqs.delete_message(QueueUrl=QUEUE_URL, ReceiptHandle=msg["ReceiptHandle"])
```

*worker.py: long poll, process, delete. If make_ticket raises an error, the delete never runs and the message comes back after 60 seconds.*

Notice there is no try and except around the work. A crash means no delete, so SQS retries for free, and after 5 failures the message lands in the DLQ. The visibility timeout (60 seconds) is set well above the usual processing time (3.5 seconds) so a slow PDF does not get handed to a second worker while the first is still busy.

You can also skip the loop entirely and let **AWS Lambda** poll the queue through an event source mapping. Lambda scales pollers with the backlog and deletes messages when the function succeeds. Turn on `ReportBatchItemFailures` so one bad message does not force the whole batch to retry.

#### The same queues as code

```hcl
resource "aws_sqs_queue" "ticket_jobs_dlq" {
  name                      = "ticket-jobs-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "ticket_jobs" {
  name                       = "ticket-jobs"
  visibility_timeout_seconds = 60
  receive_wait_time_seconds  = 20
  message_retention_seconds  = 345600
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.ticket_jobs_dlq.arn
    maxReceiveCount     = 5
  })
}
```

*queues.tf: the same settings, reviewed in a pull request.*

---

## 7. Esha's Ticket Drop, Replayed Properly

Six weeks later another big show opened at 12 noon. This time Esha had a plan on the wall.

1. **Split the request:** the booking API saves the booking in the database and sends one SQS message with the booking ID. Nothing slow happens inside the request.
2. **Set the timeouts:** visibility timeout 60 seconds, long polling 20 seconds, retention 4 days.
3. **Add the safety net:** a DLQ with `maxReceiveCount` 5 and an alarm when it holds even one message.
4. **Make workers idempotent:** skip any booking that already has a ticket PDF in S3.
5. **Scale on the backlog:** ECS service auto scaling tracks `ApproximateNumberOfMessagesVisible` per task and runs 2 to 12 worker tasks.
6. **Watch the age:** a CloudWatch alarm fires if `ApproximateAgeOfOldestMessage` goes above 15 minutes.

At 12:15 PM the queue held 18,240 messages, a number that would have meant 18,240 timeouts a few weeks earlier. The booking API answered in about 180 ms the whole time. Workers scaled to 12 tasks and drained the backlog in roughly 11 minutes, and every fan got a ticket email. Fourteen messages with malformed email addresses landed in the DLQ; support fixed them and Esha redrove them that evening.

> 💡 **What changed**
> 
> The servers were the same size and the PDF code was the same. What changed was that the slow work no longer had to finish while a fan was waiting. A queue turns a spike that breaks your API into a backlog that your workers can clear at their own pace.

---

## 8. Common Myths

**✅ Pros**

- Reality: a received message is only hidden; the consumer must delete it after success.
- Reality: Standard queues can deliver duplicates, so consumers must be idempotent.
- Reality: SQS is pull based; consumers poll it, or Lambda polls it for you.
- Reality: a queue adds a little latency but protects the user facing path from slow work.

**❌ Cons**

- Myth: once a worker receives a message it is gone from the queue.
- Myth: every message is delivered exactly once on any queue type.
- Myth: SQS pushes messages to your servers like a webhook.
- Myth: queues make the whole system slower, so avoid them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Visibility timeout shorter than processing time | A second worker gets the same message while the first is still busy | Set it to several times your normal processing time |
| Forgetting to delete after success | Every message is processed again and again | Delete only after the work fully succeeds |
| Short polling with WaitTimeSeconds 0 | Thousands of empty responses and a bigger bill | Use long polling with 20 seconds |
| No dead letter queue | Poison messages loop forever and hide real failures | Add a DLQ with maxReceiveCount and an alarm |
| Putting large files in the message | Sends fail once the body passes the size limit | Store the file in S3 and send its key |

---

## 10. Interview Questions on This Topic

SQS comes up in AWS and system design rounds, often after a question about traffic spikes.

| Question | What a strong answer includes |
|---|---|
| What is SQS and why use it? | Managed queue, decouples producers and consumers, absorbs spikes, retries for free |
| Standard vs FIFO? | At least once and best effort order versus ordered groups and deduplication, throughput limits, .fifo name |
| What is the visibility timeout? | Hides a received message, default 30 seconds, must exceed processing time, message returns if not deleted |
| How do you handle poison messages? | DLQ through RedrivePolicy and maxReceiveCount, alarm on it, redrive after the fix |
| How do you scale consumers? | Scale on backlog per worker or use Lambda event source mapping, watch age of oldest message |

#### A weak answer and a strong one

> SQS is a queue service from AWS. You put messages in it and take them out. It is used for microservices.

> SQS is a managed queue that decouples a producer from a consumer. A received message is hidden for the visibility timeout and only removed when the consumer deletes it, so crashes turn into automatic retries. Standard queues are at least once, so consumers must be idempotent; FIFO gives ordering per message group. I always add a DLQ with an alarm. On a ticket drop we moved PDF and email work behind a queue, and the API stayed under 200 ms while workers drained 18,000 messages.

The strong answer explains the mechanism and ends with a real result in numbers.

---

## 11. Try This Today

Everything below fits inside the always free 1 million SQS requests a month.

- **Create:** a queue `lab-jobs` and a DLQ `lab-jobs-dlq` with `maxReceiveCount` set to 2.
- **Send:** five messages with `aws sqs send-message`, then check `ApproximateNumberOfMessages`.
- **Receive without deleting:** run `receive-message` three times a minute apart and watch the message move to the DLQ.
- **Redrive:** run `start-message-move-task` on the DLQ and confirm the messages are back in `lab-jobs`.
- **Clean up:** delete both queues with `aws sqs delete-queue`.

---

## 12. Key Takeaways

- SQS is a managed queue that lets fast and slow parts of a system work at their own pace.
- A received message is hidden for the visibility timeout and only disappears when the consumer deletes it.
- Standard queues are at least once with best effort order; FIFO queues give ordered groups and deduplication with lower throughput.
- Long polling, a dead letter queue with an alarm and idempotent consumers are the baseline for every production queue.
- Scale workers on backlog and watch the age of the oldest message.
- Next up is **SNS**, which shows how to push one event to many subscribers at once, including several SQS queues.
