# SNS

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sns

Harsh was a platform engineer at a quick commerce grocery startup in Hyderabad. When a customer placed an order, the order service called four other services one after another over HTTP: inventory to reserve stock, loyalty to add points, notifications to send an SMS, and analytics to record the sale. Each call took around 80 ms, so checkout felt quick, and nobody worried about the chain.

One Saturday evening the loyalty service slowed down after a bad database migration and started answering in 8 seconds. Because the order service waited for every call in turn, checkout p99 jumped to 9 seconds. Customers kept tapping Pay, gave up and went to a rival app. In one hour about 3,100 carts were abandoned, roughly ₹24 lakh of orders. Loyalty points are nice to have. They should never be able to stop someone from buying milk. Harsh was asked to make sure one slow service could never block checkout again, and the answer was Amazon SNS.

![Map of this topic. A black header node says SNS and points to a dashed group of six parts. Publish and subscribe, one event, many readers. Filter policies, each queue gets its share. Topics and protocols, SQS, Lambda, HTTP and email. Retries and DLQs, Harsh's checkout fix. Fan out with SQS, the pattern teams use. And interview questions, what they really ask, in grey.](../images/aws-sns/1796033912620-513530451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SNS Is

> 💡 **In one line**
> 
> Amazon Simple Notification Service (SNS) is a managed publish and subscribe service: a publisher sends a message to a topic once, and SNS pushes a copy to every subscriber of that topic, such as SQS queues, Lambda functions, HTTPS endpoints, email addresses or phones.

The key word is **push**. SQS holds messages until a consumer pulls them. SNS does not store messages for later; it delivers each one to all current subscribers straight away and retries if a delivery fails. The publisher does not know or care how many subscribers exist. Add a fifth service tomorrow and the order service code does not change.

|  | SNS | SQS | EventBridge |
|---|---|---|---|
| Model | Publish and subscribe, push | Queue, consumers pull | Event bus with rules, push |
| One message reaches | Every matching subscriber | One consumer | Every matching rule target |
| Stores messages | No, delivers and retries | Yes, up to 14 days | Optional archive and replay |
| Filtering | Filter policy per subscription | None, the consumer decides | Rich rules on any event field |
| Typical use | Fan out, alerts, SMS and email | Buffering work, retries | Events from AWS services and SaaS apps |

---

## 2. Topics, Subscriptions and Protocols

You work with two objects. A **topic** is a named channel with an ARN, such as `arn:aws:sns:ap-south-1:123456789012:order-events`. A **subscription** connects one endpoint to that topic using a protocol.

| Protocol | Delivers to | Confirmation needed |
|---|---|---|
| sqs | An SQS queue | No, when the queue is in the same account |
| lambda | A Lambda function, invoked asynchronously | No, when the function is in the same account |
| http, https | Your own web endpoint | Yes, the endpoint must confirm the subscription |
| email, email-json | An inbox, plain text or JSON | Yes, someone clicks the link in the email |
| sms | A phone number as a text message | No, but SMS sending has its own setup and costs |
| firehose | An Amazon Data Firehose stream | No |

Like SQS, topics come in two types. **Standard topics** give very high throughput with at least once delivery and best effort order. **FIFO topics** keep strict order per message group and deduplicate, their names end in `.fifo`, and they deliver only to SQS queues. Use FIFO topics when each subscriber must see events for one account or order in exactly the sequence they happened.

> **Note**
> 
> Sending SMS to Indian numbers also needs DLT registration under TRAI rules, with a registered sender ID and approved templates. Plan for that paperwork before you promise SMS alerts.

---

## 3. Fan Out: SNS in Front of SQS

The most common production pattern is **fan out**: one SNS topic with an SQS queue per consuming service. SNS copies each event to every queue, and each service reads its own queue at its own pace.

![Fan out flow from top to bottom. The order service publishes OrderPlaced once to the SNS topic named order-events, highlighted in yellow. The topic sends a copy to three SQS queues side by side: inventory-orders, loyalty-orders and notify-orders. All three queues lead to a black node: each service reads its queue at its own pace.](../images/aws-sns/1796033913689-119401159.png)

*One publish, three independent copies. A slow consumer only grows its own backlog.*

Why not let SNS push straight to each service? Because a queue adds a buffer. If the loyalty service is slow or down for an hour, its messages simply wait in `loyalty-orders` while inventory and notifications carry on. Nothing is lost and nothing upstream slows down.

The queue must allow the topic to write to it. This queue access policy lets only the `order-events` topic send messages, nothing else.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowOrderEventsTopic",
      "Effect": "Allow",
      "Principal": {"Service": "sns.amazonaws.com"},
      "Action": "sqs:SendMessage",
      "Resource": "arn:aws:sqs:ap-south-1:123456789012:loyalty-orders",
      "Condition": {
        "ArnEquals": {"aws:SourceArn": "arn:aws:sns:ap-south-1:123456789012:order-events"}
      }
    }
  ]
}
```

*Queue policy: the SNS service may call SendMessage, but only on behalf of this one topic.*

---

## 4. Hands On With the AWS CLI

These commands use AWS CLI v2 in the Mumbai region and assume the `loyalty-orders` queue and its policy already exist.

```bash
export AWS_REGION=ap-south-1
T=arn:aws:sns:ap-south-1:123456789012:order-events

aws sns create-topic --name order-events

aws sns subscribe --topic-arn "$T" \
  --protocol sqs \
  --notification-endpoint arn:aws:sqs:ap-south-1:123456789012:loyalty-orders \
  --attributes RawMessageDelivery=true \
  --return-subscription-arn

aws sns subscribe --topic-arn "$T" \
  --protocol email \
  --notification-endpoint oncall@example.com
```

*RawMessageDelivery=true sends only your message body to the queue, without the SNS JSON envelope around it.*

In a test account the output looks like this; ARNs and IDs will differ. The email subscription stays pending until someone clicks the confirmation link.

```plaintext
{
    "TopicArn": "arn:aws:sns:ap-south-1:123456789012:order-events"
}
{
    "SubscriptionArn": "arn:aws:sns:ap-south-1:123456789012:order-events:9b3e1f2a-6c4d-4f8e-a1b2-3c4d5e6f7a8b"
}
{
    "SubscriptionArn": "pending confirmation"
}
```

#### Check subscriptions and publish an event

```bash
aws sns list-subscriptions-by-topic --topic-arn "$T"

aws sns publish --topic-arn "$T" \
  --message file://order.json \
  --message-attributes file://order-attrs.json
```

*order.json holds the event body. order-attrs.json holds message attributes that filter policies can match.*

```json
{
  "eventType": {"DataType": "String", "StringValue": "OrderPlaced"},
  "orderValue": {"DataType": "Number", "StringValue": "2450"}
}
```

*order-attrs.json: attribute values are always sent as strings, with DataType telling SNS how to compare them.*

```plaintext
{
    "Subscriptions": [
        {
            "SubscriptionArn": "arn:aws:sns:ap-south-1:123456789012:order-events:9b3e1f2a-6c4d-4f8e-a1b2-3c4d5e6f7a8b",
            "Owner": "123456789012",
            "Protocol": "sqs",
            "Endpoint": "arn:aws:sqs:ap-south-1:123456789012:loyalty-orders",
            "TopicArn": "arn:aws:sns:ap-south-1:123456789012:order-events"
        },
        {
            "SubscriptionArn": "PendingConfirmation",
            "Owner": "123456789012",
            "Protocol": "email",
            "Endpoint": "oncall@example.com",
            "TopicArn": "arn:aws:sns:ap-south-1:123456789012:order-events"
        }
    ]
}
{
    "MessageId": "c2f81d0e-5a47-5b93-8e1c-4f6a0b9d2e73"
}
```

---

## 5. Filter Policies: Each Subscriber Gets Its Share

Without filtering, every subscriber receives every message and throws away what it does not need. A **filter policy** on a subscription tells SNS which messages that subscriber wants. By default it matches message attributes; set `FilterPolicyScope` to `MessageBody` to match fields inside a JSON body instead.

```json
{
  "eventType": ["OrderPlaced"],
  "orderValue": [{"numeric": [">=", 2000]}]
}
```

*sms-filter.json: the SMS team only texts customers about placed orders of ₹2,000 or more.*

```bash
aws sns set-subscription-attributes \
  --subscription-arn arn:aws:sns:ap-south-1:123456789012:order-events:4d7a2c91-8b3e-4f6a-9c15-7e2b0d6a3f48 \
  --attribute-name FilterPolicy \
  --attribute-value file://sms-filter.json
```

*Prints nothing on success. Filter changes can take a few minutes to apply everywhere.*

![Filtering flow from top to bottom. A publish of OrderCancelled with value 2450 reaches the SNS topic, in yellow, which checks each filter policy. Three results side by side: refund-orders wants OrderCancelled, so it is delivered, shown in black. sms-alerts wants OrderPlaced, so it is skipped, shown in grey. analytics-orders has no filter, so it is delivered.](../images/aws-sns/1796033915142-543290983.png)

*SNS evaluates every subscription's filter and only delivers where it matches.*

Policies support exact strings, numeric ranges, `prefix`, `anything-but` and `exists`. Values in one list are ORed, and different keys are ANDed. A subscription with no filter policy receives everything.

---

## 6. Retries, Dead Letter Queues and Terraform

SNS retries failed deliveries, but how hard depends on the endpoint. For AWS managed endpoints like SQS and Lambda it keeps retrying for days. For HTTP and HTTPS endpoints the default policy is much shorter, around 50 attempts over about 6 hours, and you can tune it with a delivery policy. When retries run out, the message is dropped unless the subscription has a **redrive policy** pointing to an SQS dead letter queue.

```bash
aws sns set-subscription-attributes \
  --subscription-arn arn:aws:sns:ap-south-1:123456789012:order-events:9b3e1f2a-6c4d-4f8e-a1b2-3c4d5e6f7a8b \
  --attribute-name RedrivePolicy \
  --attribute-value '{"deadLetterTargetArn":"arn:aws:sqs:ap-south-1:123456789012:order-events-dlq"}'
```

*Undeliverable messages for this subscription land in order-events-dlq instead of vanishing.*

Harsh's team keeps all of this in Terraform, so the topic, queue, policy and subscription are reviewed together.

```hcl
resource "aws_sns_topic" "order_events" {
  name = "order-events"
}

resource "aws_sqs_queue" "loyalty_orders" {
  name                       = "loyalty-orders"
  visibility_timeout_seconds = 60
}

data "aws_iam_policy_document" "allow_sns" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.loyalty_orders.arn]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.order_events.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "loyalty_orders" {
  queue_url = aws_sqs_queue.loyalty_orders.id
  policy    = data.aws_iam_policy_document.allow_sns.json
}

resource "aws_sns_topic_subscription" "loyalty" {
  topic_arn            = aws_sns_topic.order_events.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.loyalty_orders.arn
  raw_message_delivery = true

  filter_policy = jsonencode({
    eventType = ["OrderPlaced", "OrderCancelled"]
  })
}
```

*sns.tf: topic, queue, queue policy and filtered subscription in one reviewable file.*

---

## 7. Harsh's Saturday, Replayed Properly

Harsh rolled out the change over two weeks, one consumer at a time.

1. **Create the topic:** `order-events`, with message attributes `eventType` and `orderValue` on every publish.
2. **Give each service a queue:** inventory, loyalty, notifications and analytics each get their own SQS queue and DLQ.
3. **Subscribe with filters:** notifications only receive OrderPlaced of ₹2,000 or more, refunds only OrderCancelled.
4. **Change checkout:** the order service saves the order, publishes one event and returns. It no longer calls anyone else.
5. **Make consumers idempotent:** loyalty skips an order ID it has already credited.
6. **Alarm on lag:** CloudWatch alarms on each queue's oldest message age and on every DLQ.

A month later the loyalty database had another bad evening and its consumer slowed to a crawl. This time checkout p99 stayed at 210 ms. The `loyalty-orders` backlog climbed to 4,800 messages, an alarm pinged the loyalty team, and once they fixed the migration the queue drained in 12 minutes. Every customer got their points, just a little late. No carts were lost.

> 💡 **What changed**
> 
> The services did the same work as before. What changed was who waits for whom. Checkout now waits only for one publish to SNS, and each downstream service owns its own queue, its own speed and its own failures.

---

## 8. Common Myths

**✅ Pros**

- Reality: SNS pushes and retries, but does not keep messages for later reading; put SQS behind it for that.
- Reality: standard topics are at least once, so subscribers must handle duplicates.
- Reality: filter policies let each subscriber receive only what it needs.
- Reality: SNS also powers service to service fan out, not just alerts.

**❌ Cons**

- Myth: SNS stores messages so a subscriber can read them when it comes back.
- Myth: every subscriber gets each message exactly once.
- Myth: every subscriber must receive every message on the topic.
- Myth: SNS is only for sending email and SMS alerts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Subscribing a queue without a queue policy | SNS cannot write, and messages never arrive | Allow sns.amazonaws.com with an aws:SourceArn condition |
| Forgetting raw message delivery | Consumers parse an SNS envelope they did not expect | Set RawMessageDelivery=true or parse the Message field |
| Pushing straight to a fragile HTTP service | Retries end and messages are dropped | Put an SQS queue in between, plus a subscription DLQ |
| Filtering in every consumer's code | Wasted deliveries and higher cost | Use filter policies on the subscription |
| Ignoring unconfirmed email subscriptions | Nobody gets the alert during an incident | Check list-subscriptions-by-topic for PendingConfirmation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| SNS vs SQS? | Push to many subscribers versus a queue one consumer pulls from; they are often used together |
| What is fan out? | One topic, one SQS queue per consumer, independent pace and failures |
| How do you send only some messages to a subscriber? | Filter policies on attributes or the message body |
| What happens when delivery fails? | Retries by endpoint type, then a subscription redrive policy to an SQS DLQ |
| When would you use a FIFO topic? | Strict order per group and deduplication, SQS subscribers only |

#### A weak answer and a strong one

> SNS is used to send notifications like emails and SMS. SQS is a queue.

> SNS is managed publish and subscribe: one publish, a copy to every subscriber. In production I use fan out, a topic with one SQS queue per service, so a slow consumer only grows its own backlog. Filter policies route by attributes, queues get a policy with an aws:SourceArn condition, and every subscription has a DLQ. That design kept our checkout at 210 ms when a downstream service slowed down.

---

## 11. Try This Today

This fits easily inside the AWS Free Tier, which includes 1 million SNS publishes a month.

- **Create:** a topic `lab-events` and two SQS queues, `lab-a` and `lab-b`, from the console.
- **Subscribe:** both queues to the topic; the console adds the queue policy for you. Add a filter policy on `lab-b` for `eventType` OrderCancelled.
- **Publish:** two messages from the console, one OrderPlaced and one OrderCancelled, each with an `eventType` attribute.
- **Check:** poll both queues. `lab-a` should hold two messages and `lab-b` only one.
- **Clean up:** delete the topic and both queues.

---

## 12. Key Takeaways

- SNS pushes one published message to every subscriber of a topic and does not store messages for later.
- Fan out with one SQS queue per consumer isolates slow or failing services from the publisher.
- Queues need an access policy that lets the topic send, limited with aws:SourceArn.
- Filter policies route messages by attributes or body; subscribers without one get everything.
- Add a redrive policy to each subscription so failed deliveries land in a DLQ instead of disappearing.
- Next up is **Amazon MQ**, which runs managed ActiveMQ and RabbitMQ brokers for apps that already speak JMS, AMQP or MQTT.
