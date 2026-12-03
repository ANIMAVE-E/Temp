# Queue-Based Architecture

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-queue-based-architecture

Kartik ran the platform team at a direct to consumer home appliance brand in Chennai. Every order went through one checkout API on ECS. Before it replied to the customer, that API did three things in a row: saved the order, called a GST e-invoice provider to generate the invoice, and booked a courier pickup. On a normal day the invoice call took about 400 ms and nobody noticed it.

Then the Diwali sale started at 8 PM. Orders jumped to about 18,000 an hour, and the e-invoice provider, swamped by every other seller in the country, slowed to 9 seconds per call and then started timing out. Every checkout request now waited on it. The API's worker threads filled up, the load balancer began returning 504 errors, and customers who had already paid saw a failure page. In 50 minutes about 2,300 orders failed or were placed twice, worth roughly ₹38 lakh, and the support team spent the next three days on refunds and apology calls.

The invoice provider being slow was not Kartik's fault. Letting a slow partner decide whether a customer could check out was. The fix was to stop doing slow work inside the request and put a queue in the middle.

![Map of this topic. A black header node, Queue-Based Architecture, points to six parts. What a queue changes, accept now and process later. Message lifecycle, visibility timeout and DLQ. Picking a queue, standard, FIFO and others. Building it on AWS with Terraform, the CLI and a worker. Scaling consumers using backlog per worker. And interview questions, what they really ask.](../images/aws-queue-based-architecture/1796034292397-707738084.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Queue-Based Architecture Actually Is

> 💡 **In one line**
> 
> Queue-based architecture puts a durable message queue between the part of a system that receives work and the part that does it, so producers can accept requests instantly while consumers process them at their own safe pace, retry failures and absorb spikes.

- **Producer:** the code that sends a message, here the checkout API saying: make an invoice for order ORD-88213.
- **Queue:** a durable buffer that stores messages until someone processes them. On AWS this is usually Amazon SQS.
- **Consumer:** a worker that receives messages, does the job and deletes each message when done.
- **Load leveling:** a burst of 18,000 orders becomes a longer queue, not a crashed service. Workers drain it at a steady rate.
- **Decoupling:** the checkout API no longer needs the invoice provider to be up. It only needs the queue to be up.

---

## 2. How Work Flows Through the Queue

![Queue flow. From top to bottom: the checkout API saves the order and sends a message to the invoice-jobs queue, an SQS standard queue in yellow. The queue feeds the invoice workers on ECS Fargate using long polling, also yellow, which call the GST e-invoice API, a black node allowed at most 50 calls a second. Beside the workers, the queue moves messages to invoice-jobs-dlq, a grey node kept for 14 days, after 5 failed receives.](../images/aws-queue-based-architecture/1796034293089-952003153.png)

*The customer only waits for the order to be saved and one message to be sent. Everything slow happens behind the queue.*

1. The checkout API saves the order in its database and sends one small message to `invoice-jobs`. It replies to the customer in about 120 ms.
2. Workers on ECS Fargate keep a long poll open on the queue and receive up to 10 messages per call.
3. Each worker calls the e-invoice provider, saves the invoice number and deletes the message.
4. If a worker crashes or the call fails, the message is not deleted. It comes back after the visibility timeout and is tried again.
5. After 5 failed receives, SQS moves the message to the dead letter queue, where an alarm tells the team to look.

Here is the life of one message. The **visibility timeout** is the key idea: a received message is hidden, not removed, until the consumer deletes it.

![Message lifecycle from top to bottom. A message is sent and is visible in the queue. A worker receives it and it becomes hidden for 180 seconds, shown in yellow. On success the worker deletes it and it is gone for good, shown in black. On crash or timeout it becomes visible again and its receive count goes up. With fewer than 5 tries it goes back to a worker; once 5 tries are used it is moved to the DLQ, shown in grey, and an alarm fires.](../images/aws-queue-based-architecture/1796034293724-822446415.png)

*SQS never loses a message because a worker died. It only removes a message when a worker says it is done.*

---

## 3. Picking the Right Queue

| Option | Delivery and order | Use it for |
|---|---|---|
| SQS standard queue | At least once, best effort order, very high throughput | Most background jobs: invoices, emails, image resizing |
| SQS FIFO queue | Ordered per message group, deduplication in a 5 minute window | Steps that must run in order per order or account |
| Amazon SNS | Push to many subscribers, no storage for later | Fan out one event to several queues |
| Amazon EventBridge | Rules route events to targets | Routing events between services and SaaS apps |
| Amazon Kinesis Data Streams | Ordered per shard, replayable for days | High volume streams read by several consumers |
| Amazon MQ | Managed ActiveMQ or RabbitMQ | Moving existing apps that already speak AMQP or JMS |

FIFO queue names must end in `.fifo`, and their dead letter queue must be FIFO too. Kartik chose a standard queue: invoices for different orders do not depend on each other, so strict ordering would only cost throughput.

> **Note**
> 
> A standard queue can deliver the same message twice. Every consumer must be idempotent: processing a message a second time must not create a second invoice. Kartik's worker checks whether the order already has an invoice number before calling the provider.

---

## 4. Building the Queue with Terraform

```hcl
resource "aws_sqs_queue" "invoice_dlq" {
  name                      = "invoice-jobs-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "invoice_jobs" {
  name                       = "invoice-jobs"
  visibility_timeout_seconds = 180
  receive_wait_time_seconds  = 20
  message_retention_seconds  = 345600

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.invoice_dlq.arn
    maxReceiveCount     = 5
  })
}

resource "aws_cloudwatch_metric_alarm" "invoice_dlq_not_empty" {
  alarm_name          = "invoice-jobs-dlq-not-empty"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  dimensions          = { QueueName = aws_sqs_queue.invoice_dlq.name }
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
}

resource "aws_cloudwatch_metric_alarm" "invoice_backlog_old" {
  alarm_name          = "invoice-jobs-oldest-over-10-min"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateAgeOfOldestMessage"
  dimensions          = { QueueName = aws_sqs_queue.invoice_jobs.name }
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 3
  threshold           = 600
  comparison_operator = "GreaterThanThreshold"
}
```

*sqs.tf: the queue, its dead letter queue and two alarms.*

- **visibility_timeout_seconds = 180:** longer than the slowest normal job, so a message is not handed to a second worker while the first is still working. The maximum is 12 hours.
- **receive_wait_time_seconds = 20:** turns on long polling by default. Workers wait up to 20 seconds for messages instead of hammering empty receives.
- **message_retention_seconds:** 4 days on the main queue, which is also the default, and 14 days, the maximum, on the DLQ. For standard queues a message's age counts from when it was first sent, so the DLQ must keep messages longer than the source.
- **redrive_policy:** after 5 receives without a delete, SQS moves the message to the DLQ.
- **The two alarms:** one fires when anything lands in the DLQ, one when the oldest message waits more than 10 minutes.

The team ran `terraform fmt` and `terraform plan` in CI before every apply, as with any other change.

---

## 5. Producer and Consumer in Practice

#### Sending a message

```bash
aws sqs send-message \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/invoice-jobs \
  --message-body '{"order_id":"ORD-88213","amount_paise":149900}'
```

*The checkout service does the same thing with the SDK. This is handy for testing.*

```plaintext
{
    "MD5OfMessageBody": "3b9f2c41d0a87e65f1c4b2a90d7e6c18",
    "MessageId": "a4e1c7b2-58d3-4f0e-9b61-2c7d8e3f9a05"
}
```

#### The worker

```python
import json
import os

import boto3

from invoices import already_invoiced, create_einvoice

sqs = boto3.client("sqs")
QUEUE_URL = os.environ["QUEUE_URL"]


def handle(msg):
    order = json.loads(msg["Body"])
    if not already_invoiced(order["order_id"]):
        create_einvoice(order)
    sqs.delete_message(QueueUrl=QUEUE_URL, ReceiptHandle=msg["ReceiptHandle"])


def main():
    while True:
        resp = sqs.receive_message(
            QueueUrl=QUEUE_URL,
            MaxNumberOfMessages=10,
            WaitTimeSeconds=20,
        )
        for msg in resp.get("Messages", []):
            try:
                handle(msg)
            except Exception as err:
                print(f"message {msg['MessageId']} failed, will retry: {err}")


if __name__ == "__main__":
    main()
```

*worker.py on ECS Fargate. A message is deleted only after the invoice exists.*

- **WaitTimeSeconds=20:** long polling. An idle worker makes about 3 receive calls a minute instead of hundreds.
- **MaxNumberOfMessages=10:** the most SQS returns in one receive call.
- **No delete on failure:** the exception is logged and the message simply reappears after 180 seconds for another try.

#### Watching the backlog

```bash
aws sqs get-queue-attributes \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/invoice-jobs \
  --attribute-names ApproximateNumberOfMessages ApproximateNumberOfMessagesNotVisible
```

During the next sale, at 8:15 PM, the command printed this; your numbers will differ.

```plaintext
{
    "Attributes": {
        "ApproximateNumberOfMessages": "8412",
        "ApproximateNumberOfMessagesNotVisible": "240"
    }
}
```

8,412 messages were waiting and 240 were in flight, which matches 24 workers holding 10 messages each. These numbers are approximate by design, so use them for trends and scaling, not exact counts.

---

## 6. Scaling Consumers on Backlog

The number of workers should follow the queue, not CPU. The useful metric is **backlog per worker**: messages waiting divided by running tasks.

- **Acceptable backlog per worker:** how long you can wait divided by time per message. Each invoice took about 0.5 seconds and Kartik wanted every invoice within 60 seconds, so 60 / 0.5 = 120 messages per worker.
- **Scale out:** when backlog per worker goes above 120, ECS Service Auto Scaling adds tasks.
- **Cap it:** the provider allowed 50 calls a second. Each worker made about 2 a second, so the service had a maximum of 25 tasks. Without a cap, scaling would just move the overload onto the partner.

If the consumer is a Lambda function instead, the SQS event source mapping scales pollers for you, and its **maximum concurrency** setting does the same capping job.

> 💡 **The queue is a shock absorber**
> 
> A queue does not make work go away. It changes the question from can we handle the peak right now to can we finish the backlog before anyone minds. That second question is far easier to answer, and to pay for.

---

## 7. Kartik's Next Sale, Replayed Properly

1. **Checkout stays fast:** the API saves the order, sends one message and replies. p99 latency stayed at 140 ms all evening.
2. **The provider slows down again:** at 8:10 PM e-invoice calls hit 7 seconds. Workers simply took longer and the backlog grew to about 8,400.
3. **Scaling stops at the cap:** tasks rose from 4 to 25 and stayed there, so the provider never saw more than 50 calls a second from Kartik's account.
4. **The backlog drains:** by 9:40 PM the queue was empty. The oldest message alarm fired once and cleared on its own.
5. **Failures are visible:** 31 messages landed in the DLQ because of a GSTIN format bug. The team fixed the data and used the console's DLQ redrive to send them back to the main queue.

No checkout failed because of invoices that night, and no order was invoiced twice. The sale did 26,000 orders in its peak hour.

---

## 8. Common Myths

**✅ Pros**

- Reality: SQS standard queues deliver at least once, so consumers must handle duplicates.
- Reality: a queue hides slowness from users but you still need alarms on age and the DLQ.
- Reality: a standard queue keeps a rough order only; use FIFO when order matters.
- Reality: long polling with a 20 second wait keeps idle polling cheap.

**❌ Cons**

- Myth: SQS delivers every message exactly once.
- Myth: once work is in a queue, you can stop monitoring it.
- Myth: messages always come out in the order they went in.
- Myth: polling a queue all day is expensive.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Visibility timeout shorter than the job | Two workers process the same message at once | Set it above the slowest normal run time |
| Deleting the message before the work is done | A crash loses the job for good | Delete only after the work succeeds |
| No dead letter queue | A poison message retries until it expires | Add a redrive policy and alarm on the DLQ |
| Putting large files in messages | Hits the message size limit and costs more | Store the file in S3 and send its key |
| Scaling workers without a cap | The downstream service gets flooded instead | Set a maximum based on the partner's rate limit |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why put a queue between services? | Decoupling, load leveling, retries, faster responses |
| What is a visibility timeout? | Received messages are hidden, not deleted, and reappear if not deleted in time |
| Standard versus FIFO? | At least once and best effort order versus ordered groups with deduplication |
| How do you handle poison messages? | Redrive policy with maxReceiveCount, DLQ alarm, fix and redrive |
| How do you scale consumers? | Backlog per worker, capped by downstream limits |

#### A weak answer and a strong one

> We use SQS so that messages are stored and processed later. It is reliable and scales automatically.

> A queue lets the producer accept work instantly while consumers process it at a safe rate. On SQS a received message is hidden for the visibility timeout and only removed when the worker deletes it, so crashes cause retries, not loss. Because delivery is at least once, our workers are idempotent. We add a DLQ with maxReceiveCount 5, alarm on it and on the oldest message age, and scale workers on backlog per task with a cap that matches our partner's rate limit.

The strong answer explains the mechanism, names the failure modes and shows how the design protects both users and downstream systems.

---

## 11. Try This Today

Practise the full message lifecycle in about 20 minutes. SQS includes 1 million requests a month in the AWS free tier.

- **Create:** a queue and a DLQ with the Terraform above, or with `aws sqs create-queue` in a sandbox account.
- **Send:** five messages with `aws sqs send-message`, then check `get-queue-attributes`.
- **Receive without deleting:** run `aws sqs receive-message --queue-url <url> --wait-time-seconds 20` again and again and watch the same message return after the visibility timeout.
- **Watch the DLQ:** after 5 receives the message moves to the DLQ. Send it back with the redrive option in the SQS console.
- **Clean up:** run `terraform destroy` or delete both queues.

---

## 12. Key Takeaways

- A queue lets producers accept work instantly and consumers process it at a safe pace.
- SQS hides a received message for the visibility timeout and removes it only on delete.
- Standard queues deliver at least once, so every consumer must be idempotent.
- Every queue needs a DLQ, a redrive policy and alarms on DLQ depth and oldest message age.
- Scale workers on backlog per worker and cap them at what the downstream can take.
- Next up is **Multi-Region Architecture**, which runs your application in more than one AWS Region so a whole Region outage does not take you down.
