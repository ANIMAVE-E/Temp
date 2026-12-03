# EventBridge

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-eventbridge

Neel was a backend engineer at a direct to consumer fashion brand in Pune. The order service did everything in one request: save the order, reduce stock in the inventory service, send a confirmation email through a third party provider, add loyalty points and push a row to analytics. Five calls, one after another, before the customer saw "Order placed".

On the first night of the Diwali sale, the email provider started answering in 8 seconds instead of 200 ms. The checkout API had a 10 second timeout, so orders that had already been paid for began to fail. In 40 minutes about 2,300 checkouts errored, the support team got hundreds of "money deducted, no order" messages, and roughly ₹38 lakh of sales hung in the balance. The email was the least important step, yet it took down the most important one.

The fix Neel shipped the next week was not a faster email provider. It was to stop the order service from knowing about email at all. This lesson is about the tool that made that possible: Amazon EventBridge.

![Map of this topic. A black header node, Amazon EventBridge, points to six parts. What EventBridge is, a router for events. The order flow, built from the CLI. Core pieces, buses, rules and targets. Scheduler and AWS events, for cron jobs and EC2 alerts. Event patterns, to match the right events. And interview questions, what they really ask.](../images/aws-eventbridge/1796023297632-568847102.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EventBridge Actually Is

> 💡 **In one line**
> 
> Amazon EventBridge is a serverless event router: producers publish small JSON records of things that happened, and rules match those records and deliver them to targets such as Lambda, SQS, Step Functions or HTTP APIs, without the producer knowing who is listening.

Before EventBridge, the order service *called* every downstream system. After it, the order service *announces* one fact, "order ORD-55120 was placed", and moves on. Inventory, email, loyalty and analytics each subscribe to that fact on their own. If email is slow, only email is slow.

EventBridge grew out of CloudWatch Events, which is why Terraform resources are still called `aws_cloudwatch_event_rule` and the CLI namespace is `aws events`. Today the family has three parts you will hear about:

- **Event buses:** the classic router: events in, rules match, targets get them.
- **EventBridge Scheduler:** a separate service for cron, rate and one time schedules, with time zones.
- **EventBridge Pipes:** point to point connections from a source like SQS, Kinesis or DynamoDB Streams to one target, with optional filtering and enrichment.

---

## 2. Events, Buses, Rules and Targets

- **Event:** a JSON record of something that already happened. Every event has the same envelope: `source`, `detail-type`, `time`, `region`, `account` and a free form `detail` object.
- **Event bus:** receives events. Every account has a `default` bus where AWS services send their events. You create **custom buses** for your own apps, and **partner buses** receive events from SaaS providers.
- **Rule:** an event pattern plus up to five targets. A bus can have many rules, and one event can match many rules at once.
- **Target:** where a matched event goes: Lambda, SQS, SNS, Step Functions, Kinesis, ECS tasks, another event bus, or any HTTPS endpoint through API destinations.

Here is the event Neel's order service publishes, as a consumer receives it. Only `detail` is Neel's own data; EventBridge fills in the rest.

```json
{
  "version": "0",
  "id": "7f4c2b1e-9a3d-4e8f-b6c5-2d1a0e9f8c7b",
  "detail-type": "OrderPlaced",
  "source": "app.orders",
  "account": "123456789012",
  "time": "2026-11-28T14:32:10Z",
  "region": "ap-south-1",
  "resources": [],
  "detail": {
    "orderId": "ORD-55120",
    "amount": 12499,
    "payment": { "method": "upi" },
    "city": "Pune"
  }
}
```

*Sources starting with aws. are reserved for AWS services, so your own apps use names like app.orders.*

---

## 3. How an Event Flows

![Fan out on a custom event bus. At the top the order service calls PutEvents with an OrderPlaced event. It lands on orders-bus, a custom event bus highlighted in yellow. Three rules sit below the bus: a rule for inventory matching every OrderPlaced, a rule for email matching every OrderPlaced, and a fraud check rule matching only orders with amount 10000 or more. Each rule points to a black target: an SQS queue for inventory workers, a Lambda that sends the confirmation email, and a Step Functions fraud review workflow.](../images/aws-eventbridge/1796023298427-911280054.png)

*One event, three independent reactions. The order service knows about none of them.*

The order service calls `PutEvents` and gets a response in tens of milliseconds. From there EventBridge evaluates every rule on the bus, and for each match delivers the event to each target **asynchronously**. The producer never waits for consumers. Notice the inventory rule sends to an SQS queue rather than straight to a worker: the queue absorbs bursts during a sale, and workers drain it at their own pace.

| Need | Best fit | Why |
|---|---|---|
| Route events by content to many different consumers | EventBridge | Content based rules, many target types, AWS service events built in |
| Very high throughput fan out to subscribers | SNS | Simple pub sub with lower latency and huge fan out |
| Buffer work so one consumer can process it later | SQS | Durable queue, consumers pull at their own speed |
| Connect one stream or queue to one target | EventBridge Pipes | Source, filter, enrich, target, no glue code |
| Run something every night at 2 AM IST | EventBridge Scheduler | Cron with time zones, one time schedules, retries |

---

## 4. Writing Event Patterns

A rule's **event pattern** is JSON that looks like the event it matches. Each field lists allowed values, and an event matches when every field in the pattern matches. Fields you leave out are ignored. This pattern sends only big UPI or card orders to the fraud check.

```json
{
  "source": ["app.orders"],
  "detail-type": ["OrderPlaced"],
  "detail": {
    "amount": [{ "numeric": [">=", 10000] }],
    "payment": { "method": ["upi", "card"] }
  }
}
```

*Values in an array are OR. Separate fields are AND. Saved as fraud-pattern.json.*

Always test a pattern before you attach targets to it. `test-event-pattern` checks the match through the EventBridge API without publishing anything. Here `order-event.json` is the sample event from section 2.

```bash
aws events test-event-pattern \
  --event-pattern file://fraud-pattern.json \
  --event file://order-event.json
```

```plaintext
{
    "Result": true
}
```

| Operator | Pattern example | Matches |
|---|---|---|
| Exact values | `"city": ["Pune", "Mumbai"]` | city is Pune or Mumbai |
| prefix | `"orderId": [{ "prefix": "ORD-" }]` | IDs starting with ORD- |
| anything-but | `"status": [{ "anything-but": "TEST" }]` | every status except TEST |
| numeric | `"amount": [{ "numeric": [">", 0, "<=", 5000] }]` | amounts above 0 and up to 5000 |
| exists | `"coupon": [{ "exists": true }]` | events that carry a coupon field |
| wildcard | `"sku": [{ "wildcard": "KURTA-*" }]` | any SKU starting with KURTA- |

---

## 5. Building Neel's Order Flow

These are the commands Neel ran in the Mumbai region. Account IDs and names are examples; the outputs are what the AWS CLI returns.

#### Create the bus and a rule

```bash
aws events create-event-bus --name orders-bus

aws events put-rule \
  --name order-placed-to-email \
  --event-bus-name orders-bus \
  --event-pattern '{"source":["app.orders"],"detail-type":["OrderPlaced"]}'
```

*put-rule creates the rule in the ENABLED state by default.*

```plaintext
{
    "EventBusArn": "arn:aws:events:ap-south-1:123456789012:event-bus/orders-bus"
}
{
    "RuleArn": "arn:aws:events:ap-south-1:123456789012:rule/orders-bus/order-placed-to-email"
}
```

#### Allow EventBridge to call the Lambda, then attach it

```bash
aws lambda add-permission \
  --function-name send-order-email \
  --statement-id eventbridge-order-email \
  --action lambda:InvokeFunction \
  --principal events.amazonaws.com \
  --source-arn arn:aws:events:ap-south-1:123456789012:rule/orders-bus/order-placed-to-email

aws events put-targets \
  --rule order-placed-to-email \
  --event-bus-name orders-bus \
  --targets 'Id=email-lambda,Arn=arn:aws:lambda:ap-south-1:123456789012:function:send-order-email'
```

*Without add-permission the rule matches but every invocation fails. The console adds this permission for you; the CLI does not.*

```plaintext
{
    "FailedEntryCount": 0,
    "FailedEntries": []
}
```

#### Publish an event from the order service

```bash
aws events put-events --entries file://entries.json
```

*entries.json holds one entry with Source app.orders, DetailType OrderPlaced, EventBusName orders-bus and Detail as a JSON string. In code, the SDK's PutEvents call takes the same fields.*

```plaintext
{
    "FailedEntryCount": 0,
    "Entries": [
        {
            "EventId": "7f4c2b1e-9a3d-4e8f-b6c5-2d1a0e9f8c7b"
        }
    ]
}
```

> **Note**
> 
> PutEvents can partly succeed. Always check FailedEntryCount in your code and retry the failed entries, otherwise some orders silently never reach any consumer.

#### Retries and a dead letter queue in Terraform

In production Neel's team keeps this in Terraform. The target gets a retry policy and an SQS dead letter queue, so a broken email Lambda never loses an event.

```hcl
resource "aws_cloudwatch_event_bus" "orders" {
  name = "orders-bus"
}

resource "aws_cloudwatch_event_rule" "order_placed_email" {
  name           = "order-placed-to-email"
  event_bus_name = aws_cloudwatch_event_bus.orders.name
  event_pattern = jsonencode({
    source        = ["app.orders"]
    "detail-type" = ["OrderPlaced"]
  })
}

resource "aws_cloudwatch_event_target" "email" {
  rule           = aws_cloudwatch_event_rule.order_placed_email.name
  event_bus_name = aws_cloudwatch_event_bus.orders.name
  target_id      = "email-lambda"
  arn            = var.email_lambda_arn

  retry_policy {
    maximum_event_age_in_seconds = 3600
    maximum_retry_attempts       = 20
  }

  dead_letter_config {
    arn = var.email_dlq_arn
  }
}
```

*Retry for up to an hour or 20 attempts, then park the event in the DLQ. The DLQ's queue policy must allow events.amazonaws.com to send messages.*

![Delivery and retry flow from top to bottom. Rule matched, the event is ready for a target. Deliver to target, such as Lambda, SQS or an API. A yellow decision, delivered? If yes, a black node: done, the target processes the event. If no, retry with backoff, for up to 24 hours and 185 attempts by default. After retries run out the event goes to a grey dead letter queue on SQS, where you inspect it and redrive it.](../images/aws-eventbridge/1796023299326-608165131.png)

*By default EventBridge retries for 24 hours. Without a DLQ, an event that still fails after that is dropped.*

---

## 6. AWS Service Events and EventBridge Scheduler

The `default` bus already receives events from many AWS services, and those events cost nothing to receive. One of the most useful in DevOps is the EC2 state change. This rule on the default bus alerts the on call channel whenever a production instance stops or terminates.

```json
{
  "source": ["aws.ec2"],
  "detail-type": ["EC2 Instance State-change Notification"],
  "detail": {
    "state": ["stopped", "terminated"]
  }
}
```

*Point this rule at an SNS topic for alerts, or at a Lambda that opens a ticket.*

For timed jobs, use **EventBridge Scheduler** instead of a cron line on a single EC2 box. Neel's team had a nightly sales report on one t3.small; when that instance died, nobody got reports for three days. A schedule has no server to die.

```bash
aws scheduler create-schedule \
  --name nightly-sales-report \
  --schedule-expression 'cron(30 1 * * ? *)' \
  --schedule-expression-timezone Asia/Kolkata \
  --flexible-time-window Mode=OFF \
  --target '{"Arn":"arn:aws:lambda:ap-south-1:123456789012:function:sales-report","RoleArn":"arn:aws:iam::123456789012:role/scheduler-invoke-report"}'
```

*Runs at 1:30 AM India time every day. Scheduler calls the target with the IAM role you pass, so that role must be allowed to invoke the function.*

```plaintext
{
    "ScheduleArn": "arn:aws:scheduler:ap-south-1:123456789012:schedule/default/nightly-sales-report"
}
```

| Item | Rough price | Note |
|---|---|---|
| AWS service events on the default bus | Free | EC2, S3, Health and many more |
| Custom events you publish | About $1 per million | Each 64 KB chunk counts as one event |
| Scheduler invocations | First 14 million a month free | About $1 per million after that |
| Archive and replay | Charged per GB stored and replayed | Useful for reprocessing after a bug fix |

Prices change, so check the EventBridge pricing page. At Neel's volume of about 3 lakh orders a month, the whole event layer cost less than a cup of chai.

---

## 7. Neel's Sale, Replayed Properly

At the next big sale the email provider slowed down again. This time customers did not notice.

1. **Checkout stays fast:** the order service saves the order and calls PutEvents, which returns in about 30 ms. Checkout responds in under a second.
2. **Inventory and loyalty carry on:** their rules deliver to their own SQS queues and Lambdas, unaffected by email.
3. **Email falls behind:** the email Lambda times out on the slow provider, and EventBridge retries with backoff.
4. **Nothing is lost:** 214 events that failed for over an hour land in the email DLQ, and a CloudWatch alarm on the DLQ depth pages Neel.
5. **Redrive:** once the provider recovers, Neel redrives the DLQ and every customer gets the confirmation, just late.
6. **Add a consumer without a release:** the marketing team adds a new rule for a WhatsApp message on orders above ₹10,000, with zero changes to the order service.

> 💡 **What changed**
> 
> The services stayed the same. The dependency went away: the order service publishes a fact and stops caring who reacts. A slow consumer now delays only itself, and retries plus a dead letter queue turn a lost order into a late email.

---

## 8. Common Myths

**✅ Pros**

- Reality: delivery to targets is asynchronous, so the producer is never blocked by consumers.
- Reality: EventBridge retries for up to 24 hours and can park failures in an SQS DLQ.
- Reality: EventBridge and SQS work best together, a rule feeding a queue.
- Reality: Scheduler handles cron with time zones and needs no server at all.

**❌ Cons**

- Myth: EventBridge is just a synchronous API call with extra steps.
- Myth: if a target is down, the event is lost straight away.
- Myth: you must pick either EventBridge or SQS, never both.
- Myth: scheduled jobs still need a cron server somewhere.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping lambda add-permission | Rule matches but every invocation fails | Grant events.amazonaws.com invoke rights on the function |
| Ignoring FailedEntryCount from PutEvents | Some events never get published | Check it and retry failed entries |
| No DLQ on important targets | Events vanish after 24 hours of failures | Add an SQS DLQ and alarm on its depth |
| Using source names that start with aws. | PutEvents rejects the entry | Use your own prefix such as app.orders |
| Consumers that are not idempotent | A retried event creates duplicate emails or points | Deduplicate on the event id or order ID |

---

## 10. Interview Questions on This Topic

EventBridge comes up whenever an interviewer asks about decoupling services or event driven design on AWS.

| Question | What a strong answer includes |
|---|---|
| What is EventBridge? | Serverless event router: buses, rules with patterns, up to five targets per rule |
| EventBridge vs SNS vs SQS? | Content routing vs simple fan out vs durable buffering, and using them together |
| What happens if a target fails? | Retries with backoff for up to 24 hours and 185 attempts, then DLQ if configured |
| How do you run a nightly job serverlessly? | EventBridge Scheduler with cron, time zone and an IAM role for the target |
| How do you react to EC2 or Health events? | Rule on the default bus matching source aws.ec2 or aws.health |

#### A weak answer and a strong one

> EventBridge is like a message queue that sends messages between services.

> EventBridge is a serverless event router. Producers call PutEvents on a bus, rules match events by content, and each rule delivers asynchronously to up to five targets with retries and an optional DLQ. In my last project the order service called email synchronously and a slow provider broke checkout during a sale. We moved to an OrderPlaced event with separate rules for inventory, email and fraud, so a slow email only delayed email.

The strong answer explains the routing model, mentions failure handling and ties it to a real problem it solved, which is exactly what interviewers probe next.

---

## 11. Try This Today

All of this fits in the AWS free tier and takes about 30 minutes.

- **Create a bus:** run `aws events create-event-bus --name lab-bus`.
- **Create a target:** make a Python Lambda that just prints the incoming event, then add the invoke permission for events.amazonaws.com.
- **Add a rule:** match `source` `lab.orders` and an `amount` of 1000 or more, and attach the Lambda.
- **Test the pattern:** use `test-event-pattern` with one matching and one non matching sample event.
- **Publish:** send both events with `put-events` and confirm in CloudWatch Logs that only the big order reached the Lambda.
- **Clean up:** delete the targets, the rule and the bus so nothing keeps running.

---

## 12. Key Takeaways

- EventBridge lets producers announce facts while rules route them to consumers, so services stop depending on each other.
- Every event shares one envelope; your data goes in detail, and patterns match on any field.
- A rule can have up to five targets, delivery is asynchronous, and failures retry for up to 24 hours before a DLQ.
- Lambda targets need an invoke permission for events.amazonaws.com, and PutEvents results must be checked.
- AWS service events arrive free on the default bus, and Scheduler replaces cron servers with time zone aware schedules.
- Next up is **Health Dashboard**, which shows how AWS tells you about outages and scheduled changes that affect your own resources.
