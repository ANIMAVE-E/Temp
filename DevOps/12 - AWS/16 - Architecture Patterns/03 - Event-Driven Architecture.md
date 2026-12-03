# Event-Driven Architecture

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-event-driven-architecture

Harsh was the DevOps engineer at a B2B platform in Ahmedabad where about 14,000 pharmacies ordered medicines from distributors. When a pharmacy pressed Place Order, the order service called five other services one after another: inventory, GST invoice, SMS, loyalty points and analytics. Checkout took 4.8 seconds at p99, and everyone had simply accepted it.

Then, on the first morning of a big discount week, the SMS vendor's API slowed to 9 seconds per call. Checkout had a 10 second timeout. For 35 minutes almost every order failed, even though payment, stock and invoices were all working. About 2,300 orders worth roughly ₹4 crore had to be placed again by phone. A text message nobody urgently needed had stopped the business. Harsh was asked one question in the review: "Why does checkout wait for an SMS?"

![Map of this topic. A black header node reads Event-Driven Architecture and points to six parts in a dashed box. Events, not calls, producers and consumers, in yellow. Safe consumers, idempotency, DLQs and redrive, in yellow. AWS building blocks, EventBridge, SNS and SQS, in white. Routing with rules, event patterns and Terraform, in white. Harsh's checkout, from 4.8 seconds to 620 milliseconds, in white. Interview questions, what they really ask, in grey.](../images/aws-event-driven-architecture/1796034108866-700144355.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Event-Driven Architecture Is

> 💡 **In one line**
> 
> Event-driven architecture is a design where a service announces that something happened, as an event, and every other service that cares reacts to it on its own, so the producer never calls or waits for its consumers.

Three roles make it work:

- **Producer:** the service where something happened. The order service publishes `OrderPlaced` and moves on.
- **Router:** the middle piece that receives events and delivers them, such as an EventBridge event bus or an SNS topic. Queues like SQS hold events until a consumer is ready.
- **Consumer:** any service that reacts: the invoice service, the SMS sender, the loyalty service.

An **event** is a fact in the past tense: `OrderPlaced`, `PaymentCaptured`, `StockLow`. A **command** is a request: `SendSms`. Events do not care who listens. That is where the loose coupling comes from.

---

## 2. Request Driven vs Event Driven

|  | Request driven (direct calls) | Event driven |
|---|---|---|
| Who knows whom | Caller knows every service it calls | Producer knows only the bus |
| Slow consumer | Slows down or breaks the caller | Its queue grows; others carry on |
| Adding a new reaction | Change and redeploy the caller | Add a rule and a new consumer |
| Consistency | Immediate, or a clear error | Eventual; consumers catch up |
| Debugging | One call stack to follow | Needs correlation IDs and tracing |
| Good for | Answers the user needs now | Side effects that can happen a bit later |

Event driven is not always better. Payment must succeed before an order exists, so Harsh kept it as a direct call. Invoices, SMS, loyalty points and analytics are side effects. They can happen two seconds later without anyone noticing.

---

## 3. The AWS Building Blocks

| Service | What it does | Use it when |
|---|---|---|
| Amazon EventBridge | Event bus with rules that filter on event content, archive and replay | Many event types routed to many targets |
| Amazon SNS | Pub/sub topic that pushes each message to all subscribers | Simple fan out, also SMS, email and mobile push |
| Amazon SQS | Queue that buffers messages until a consumer pulls them | Protect a consumer from bursts, retries, DLQs |
| Kinesis Data Streams or Amazon MSK | Ordered, replayable streams of records | High volume streams, several readers, replay by position |
| AWS Step Functions | Workflow engine that runs steps in order | A central flow with clear steps (orchestration) |
| EventBridge Pipes | Point to point link from a source to a target with filtering | Connect one source, like a DynamoDB stream, to one target |

The most common production shape is **bus or topic, then a queue per consumer**. The bus decides who gets an event. Each queue gives one consumer its own buffer, its own retries and its own dead letter queue.

---

## 4. Designing and Publishing an Event

This is what Harsh's `OrderPlaced` event looks like when it reaches a target. EventBridge adds the envelope; your service supplies `source`, `detail-type` and `detail`.

```json
{
  "version": "0",
  "id": "6f1d2c7e-3b0a-4f53-9d1e-2a7c5b8e4f10",
  "detail-type": "OrderPlaced",
  "source": "app.orders",
  "account": "111122223333",
  "time": "2026-11-28T09:41:07Z",
  "region": "ap-south-1",
  "resources": [],
  "detail": {
    "orderId": "ORD-2026-884213",
    "pharmacyId": "PH-AMD-0412",
    "totalAmount": 18450.0,
    "items": 23,
    "schemaVersion": 2
  }
}
```

*Keep events small and factual. A `schemaVersion` field lets consumers handle old and new shapes during a change.*

The order service publishes with the SDK. The CLI call is the same request and is handy for testing:

```bash
aws events put-events --entries file://entries.json
```

*entries.json holds a list with EventBusName, Source, DetailType and Detail, where Detail is the JSON above as a string.*

```plaintext
{
    "FailedEntryCount": 0,
    "Entries": [
        {
            "EventId": "6f1d2c7e-3b0a-4f53-9d1e-2a7c5b8e4f10"
        }
    ]
}
```

> **Note**
> 
> `put-events` can partly fail and still return success. Always check `FailedEntryCount` in code. Also think about the dual write problem: if the order is saved but the publish fails, the event is lost. The transactional outbox pattern, or a DynamoDB stream connected through EventBridge Pipes, solves this.

---

## 5. Routing Events With Rules

An EventBridge **rule** has an event pattern and up to five targets. Patterns match on any field, including values inside `detail`. This rule sends only orders of ₹1 lakh or more to a manual review queue:

```json
{
  "source": ["app.orders"],
  "detail-type": ["OrderPlaced"],
  "detail": {
    "totalAmount": [{ "numeric": [">=", 100000] }]
  }
}
```

*pattern.json. You can check a pattern against a sample event with `aws events test-event-pattern` before you deploy it.*

![Architecture from top to bottom. The order service saves the order and publishes OrderPlaced to the EventBridge orders-bus, in yellow, where rules match each event. The bus sends copies to three queues side by side: the invoice queue, where a Lambda writes the GST invoice; the notify queue, for the SMS and WhatsApp sender; and the loyalty queue, which adds reward points. All three lead to the black final node: each consumer works at its own pace and checkout never waits.](../images/aws-event-driven-architecture/1796034110009-629891941.png)

*One event, many independent reactions. A slow SMS vendor now only slows the notify queue.*

#### The invoice path as Terraform

```hcl
resource "aws_cloudwatch_event_bus" "orders" {
  name = "orders-bus"
}

resource "aws_cloudwatch_event_rule" "order_placed_invoice" {
  name           = "order-placed-to-invoice"
  event_bus_name = aws_cloudwatch_event_bus.orders.name
  event_pattern = jsonencode({
    source        = ["app.orders"]
    "detail-type" = ["OrderPlaced"]
  })
}

resource "aws_sqs_queue" "invoice_dlq" {
  name                      = "invoice-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "invoice" {
  name                       = "invoice-queue"
  visibility_timeout_seconds = 180
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.invoice_dlq.arn
    maxReceiveCount     = 5
  })
}

resource "aws_sqs_queue_policy" "invoice" {
  queue_url = aws_sqs_queue.invoice.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.invoice.arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_cloudwatch_event_rule.order_placed_invoice.arn } }
    }]
  })
}

resource "aws_cloudwatch_event_target" "invoice" {
  rule           = aws_cloudwatch_event_rule.order_placed_invoice.name
  event_bus_name = aws_cloudwatch_event_bus.orders.name
  target_id      = "invoice-queue"
  arn            = aws_sqs_queue.invoice.arn

  retry_policy {
    maximum_event_age_in_seconds = 3600
    maximum_retry_attempts       = 20
  }
}

resource "aws_lambda_event_source_mapping" "invoice" {
  event_source_arn        = aws_sqs_queue.invoice.arn
  function_name           = "invoice-generator"
  batch_size              = 10
  function_response_types = ["ReportBatchItemFailures"]
}
```

*Bus, rule, queue with a DLQ after 5 failed receives, a queue policy so only this rule can send, the target and the Lambda trigger. The 180 second visibility timeout is six times the function's 30 second timeout, as AWS recommends.*

---

## 6. Consumers That Survive Duplicates

EventBridge, SNS and SQS standard queues deliver **at least once**. Now and then a consumer gets the same event twice. SQS standard queues also do not promise order; use SQS FIFO or SNS FIFO with a message group ID when order truly matters. So every consumer must be **idempotent**: processing an event twice gives the same result as once.

```python
import json
import os
from decimal import Decimal

import boto3
from botocore.exceptions import ClientError

invoices = boto3.resource("dynamodb").Table(os.environ["INVOICES_TABLE"])


def save_invoice(order):
    try:
        invoices.put_item(
            Item={
                "orderId": order["orderId"],
                "pharmacyId": order["pharmacyId"],
                "amount": order["totalAmount"],
                "status": "CREATED",
            },
            ConditionExpression="attribute_not_exists(orderId)",
        )
    except ClientError as err:
        if err.response["Error"]["Code"] != "ConditionalCheckFailedException":
            raise


def handler(event, context):
    failures = []
    for record in event["Records"]:
        try:
            envelope = json.loads(record["body"], parse_float=Decimal)
            save_invoice(envelope["detail"])
        except Exception:
            failures.append({"itemIdentifier": record["messageId"]})
    return {"batchItemFailures": failures}
```

*The conditional write makes a duplicate harmless. Returning `batchItemFailures` retries only the failed messages, not the whole batch of 10.*

---

## 7. When Consumers Fail: DLQs and Redrive

Failures will happen. A tax API goes down, a bad event arrives, a deploy has a bug. The queue keeps the event safe while you fix things.

![Life of a failing message in two rows. First row, left to right: a message in the queue, OrderPlaced for invoice. The Lambda fails because the tax service is down. The message becomes visible again after the visibility timeout, in yellow. Second row: on the 5th failure it is moved to invoice-dlq, in yellow. Then the black final node: an alarm fires, the team fixes the problem and redrives, and no order is lost.](../images/aws-event-driven-architecture/1796034111046-141063596.png)

*Retries absorb short failures. The DLQ catches the rest instead of losing them.*

Harsh added a CloudWatch alarm on each DLQ's `ApproximateNumberOfMessagesVisible` metric, above zero for 5 minutes. When it fires, check the DLQ, fix the cause, then move the messages back:

```bash
aws sqs get-queue-attributes \
  --queue-url https://sqs.ap-south-1.amazonaws.com/111122223333/invoice-dlq \
  --attribute-names ApproximateNumberOfMessages

aws sqs start-message-move-task \
  --source-arn arn:aws:sqs:ap-south-1:111122223333:invoice-dlq
```

*With no destination given, the move task sends messages back to the queues they originally came from.*

After a 20 minute outage of the tax API, the output looked like this; your numbers will differ:

```plaintext
{
    "Attributes": {
        "ApproximateNumberOfMessages": "214"
    }
}
{
    "TaskHandle": "eyJ0YXNrSWQiOiJiMmQ0ZjZhOC0xYzNlLTRhNWItOGQ3Zi0wZTEyMzQ1Njc4OWEifQ=="
}
```

> 💡 **Design for the bad day**
> 
> Ask of every consumer: what happens if it is down for an hour? With a queue, a DLQ, an alarm and idempotent code, the answer is "it catches up later". Without them, the answer is lost orders.

---

## 8. Harsh's Checkout, Rebuilt

1. **Split the calls:** kept payment and stock reservation as direct calls, because the order cannot exist without them.
2. **Publish one event:** the order service saves the order and publishes `OrderPlaced` to `orders-bus`, using an outbox table so no event is lost.
3. **One queue per consumer:** invoice, notify, loyalty and analytics each got a rule, an SQS queue and a DLQ.
4. **Make consumers idempotent:** conditional writes keyed by `orderId`.
5. **Add visibility:** DLQ alarms, queue age alarms and a correlation ID in every event and log line.
6. **Ship it as code:** the Terraform above became a module reused for every new consumer.

Checkout p99 fell from 4.8 seconds to 620 milliseconds. Two months later the SMS vendor had a 41 minute outage. The notify queue grew to about 11,000 messages, drained within 6 minutes of recovery, and not a single order failed. When the data team wanted a fraud check, they added a new rule and consumer without changing the order service at all.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: events are for side effects; answers the user needs now still use direct calls.
- Reality: delivery is at least once, so duplicates will arrive and code must handle them.
- Reality: a queue plus a DLQ means a broken consumer delays work but loses nothing.
- Reality: with correlation IDs and tracing, event flows are easy to follow.

**❌ Cons**

- Myth: everything should become an event.
- Myth: each event is delivered exactly once.
- Myth: if a consumer is down, its events are lost.
- Myth: event-driven systems are impossible to debug.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Targeting Lambda directly from the bus for critical work | Long outages use up the async retries and events are dropped | Put an SQS queue with a DLQ in between |
| Non idempotent consumers | Duplicate events create two invoices or double points | Use conditional writes or a processed events table |
| Ignoring FailedEntryCount | Some events silently never get published | Check it and retry failed entries |
| Visibility timeout shorter than processing time | Messages are processed twice in parallel | Set it to about six times the function timeout |
| Huge events with full records | Hits size limits, leaks data to every consumer | Send IDs and key facts; consumers fetch details |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Event vs command? | Event is a past fact with no expected reply; command asks one service to act |
| EventBridge, SNS or SQS? | Content routing vs simple fan out vs buffering; often bus or topic plus a queue per consumer |
| How do you handle duplicate events? | At least once delivery, idempotent consumers, conditional writes, FIFO when order matters |
| What happens when a consumer fails? | Retries, visibility timeout, maxReceiveCount, DLQ, alarm, redrive |
| Choreography vs orchestration? | Services react to events vs Step Functions running a central flow |

#### A weak answer and a strong one

> Event-driven architecture means services talk using events, which makes them decoupled and scalable.

> The producer publishes a past tense fact like OrderPlaced to EventBridge and moves on. Rules route it to an SQS queue per consumer, each with a DLQ and an alarm. Delivery is at least once, so consumers are idempotent. I keep anything the user needs immediately, like payment, as a direct call. After we moved SMS and invoices to events, checkout p99 dropped from 4.8 s to 620 ms and an SMS outage no longer failed orders.

The strong answer names real services, handles duplicates and failures, says where events do not fit, and ends with a measured result.

---

## 11. Try This Today

Everything here fits in the AWS free tier or credits.

- **Create a bus and queue:** an EventBridge custom bus called `lab-bus` and an SQS queue `lab-queue` with a DLQ.
- **Add a rule:** matching `source` `lab.orders` with the queue as target, and allow the rule in the queue policy.
- **Publish:** with `aws events put-events` and check `FailedEntryCount`.
- **Read it:** with `aws sqs receive-message --queue-url URL` and look at the EventBridge envelope.
- **Break it:** receive the same message 5 times without deleting it, then watch it land in the DLQ and redrive it.

---

## 12. Key Takeaways

- Producers publish past tense facts and never wait for consumers.
- A bus or topic plus one SQS queue and DLQ per consumer is the most common AWS shape.
- Delivery is at least once, so every consumer must be idempotent.
- Retries, DLQs, alarms and redrive turn failures into delays instead of lost data.
- Keep work the user needs right now synchronous; move side effects to events.
- Next up is **Serverless Architecture**, which builds on these events with Lambda, API Gateway and managed services so there are no servers to run at all.
