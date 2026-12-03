# Service Bus

*Azure › Microservices Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-service-bus

Aarav ran the platform team of three at an online grocery company in Hyderabad. The checkout flow was simple on paper. When a customer paid, the Order API on AKS made three HTTP calls one after another: reduce stock in the inventory service, send an SMS through a vendor, and record the order for the analytics team. Each call took about 300 milliseconds, and nobody worried about it.

Then came the Sunday mega sale. At 9:40 AM, with orders arriving at 11,000 an hour, the SMS vendor started answering in 18 seconds instead of 300 milliseconds. The Order API waited politely on every call. Its 200 worker threads filled up within a minute, checkout began timing out, and in 25 minutes 1,140 paid orders failed. Support later estimated ₹6.8 lakh of baskets were abandoned, all because a text message was slow.

In the post incident review the CTO asked a fair question: why does a slow SMS stop people from buying vegetables? Aarav's answer was that the services were too tightly joined. The fix needed a buffer in the middle that could hold work safely until each service was ready. On Azure that buffer is **Azure Service Bus**.

![Map of this topic. At the top is a black header node, Service Bus, pointing to six parts. The one line idea, a managed broker. Queues and topics, one reader or many. Picking a tier, Basic to Premium. Peek lock and DLQ, safe retries. CLI and Python, build, send and receive. And interview questions, what they really ask.](../images/azure-service-bus/1796034548267-882016860.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Service Bus Actually Is

> 💡 **In one line**
> 
> Azure Service Bus is a fully managed enterprise message broker that stores messages durably in queues and topics, so a sender can hand off work and move on while receivers process it at their own pace, with retries, ordering and a dead letter queue built in.

Everything lives inside a **namespace**, a container with its own address such as `sb-freshcart-prod-cin.servicebus.windows.net`. Inside the namespace you create **queues** and **topics**. Senders and receivers talk to it over AMQP 1.0 on port 5671, or over AMQP on WebSockets and HTTPS on port 443 when a firewall blocks 5671.

The key promise is decoupling. The sender does not need the receiver to be up, fast or even deployed yet. If the SMS service is slow, messages wait in Service Bus. Delivery is *at least once*, so receivers must be ready for the occasional repeat, which the earlier Idempotency topic covered.

---

## 2. Queues, Topics and Subscriptions

A **queue** is point to point. Many senders can write to it, and each message is processed by exactly one receiver, even if ten copies of the receiver are running. That is how you spread a backlog of work across pods.

A **topic** is publish and subscribe. The sender writes once, and every **subscription** on that topic gets its own copy. Each subscription behaves like a private queue for one consuming service. This is what Aarav needed: one order event, three independent readers.

![Topic fan out. The Order API on AKS publishes once to the topic order-events, highlighted in yellow, which keeps a copy per subscription. Three subscriptions sit below it side by side: inventory, read by the stock service; sms, with the filter status equals paid; and analytics, read by the reporting job.](../images/azure-service-bus/1796034548942-187156701.png)

*One publish, three copies. A slow SMS reader no longer slows the other two.*

| Entity | Pattern | Typical use |
|---|---|---|
| Queue | One message, one receiver | Background jobs, order processing, work spread across pods |
| Topic | One message, a copy per subscription | Order paid events read by several services |
| Subscription | Private queue under a topic, with rules | Each consuming service gets its own |
| Rule (filter) | SQL or correlation filter on message properties | SMS service only wants paid orders |

Every new subscription starts with a rule called `$Default` that accepts everything. To filter, add your own rule and then remove the default one.

```bash
az servicebus topic subscription rule create \
  --resource-group rg-freshcart-prod \
  --namespace-name sb-freshcart-prod-cin \
  --topic-name order-events \
  --subscription-name sms \
  --name only-paid \
  --filter-sql-expression "status = 'paid'"

az servicebus topic subscription rule delete \
  --resource-group rg-freshcart-prod \
  --namespace-name sb-freshcart-prod-cin \
  --topic-name order-events \
  --subscription-name sms \
  --name "\$Default"
```

*Only messages whose application property `status` equals `paid` now reach the sms subscription.*

---

## 3. Picking a Tier

| Feature | Basic | Standard | Premium |
|---|---|---|---|
| Queues | Yes | Yes | Yes |
| Topics and subscriptions | No | Yes | Yes |
| Sessions, transactions, duplicate detection | No | Yes | Yes |
| Maximum message size | 256 KB | 256 KB | Up to 100 MB |
| Capacity | Shared, pay per operation | Shared, base charge plus operations | Dedicated messaging units |
| Private endpoints and VNet isolation | No | No | Yes |

Standard is the common starting point for a growing product. Premium makes sense when you need predictable latency under heavy load, private networking for a regulated workload such as a bank, or large messages. Basic is fine for a learning lab but cannot hold topics.

> **Note**
> 
> Service Bus is not the only Azure messaging service. Storage Queues are a cheaper, simpler queue without topics or sessions. Event Hubs is built for high volume streams like clickstream and telemetry. Event Grid pushes small notifications that something happened. Service Bus is the choice when each message is a business command or order that must not be lost.

---

## 4. Building It With the Azure CLI

Aarav created the namespace, the topic and three subscriptions with one script, kept in the infra repo so every environment is built the same way.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG=rg-freshcart-prod
NS=sb-freshcart-prod-cin
LOC=centralindia

az group create --name "$RG" --location "$LOC"

az servicebus namespace create \
  --resource-group "$RG" \
  --name "$NS" \
  --location "$LOC" \
  --sku Standard

az servicebus topic create \
  --resource-group "$RG" \
  --namespace-name "$NS" \
  --name order-events \
  --enable-duplicate-detection true \
  --duplicate-detection-history-time-window PT10M

for SUB in inventory sms analytics; do
  az servicebus topic subscription create \
    --resource-group "$RG" \
    --namespace-name "$NS" \
    --topic-name order-events \
    --name "$SUB" \
    --max-delivery-count 5 \
    --lock-duration PT1M \
    --enable-dead-lettering-on-message-expiration true
done
```

*Duplicate detection must be switched on when the topic is created; it cannot be added later. Durations use ISO 8601 format, so PT1M is one minute.*

A quick check that the namespace came up on the right tier. In Cloud Shell the output looks like this:

```bash
az servicebus namespace show \
  --resource-group rg-freshcart-prod \
  --name sb-freshcart-prod-cin \
  --query "{endpoint:serviceBusEndpoint, name:name, sku:sku.name}"
```

```plaintext
{
  "endpoint": "https://sb-freshcart-prod-cin.servicebus.windows.net:443/",
  "name": "sb-freshcart-prod-cin",
  "sku": "Standard"
}
```

Avoid connection strings with the `RootManageSharedAccessKey` in application config. Give each service a managed identity and only the role it needs: **Azure Service Bus Data Sender**, **Azure Service Bus Data Receiver** or, for admin tooling, **Azure Service Bus Data Owner**.

```bash
NS_ID=$(az servicebus namespace show \
  --resource-group rg-freshcart-prod \
  --name sb-freshcart-prod-cin \
  --query id --output tsv)

az role assignment create \
  --assignee "$SMS_IDENTITY_PRINCIPAL_ID" \
  --role "Azure Service Bus Data Receiver" \
  --scope "$NS_ID/topics/order-events/subscriptions/sms"
```

*The SMS service can now read only its own subscription. It cannot send, and it cannot read inventory messages.*

---

## 5. Sending and Receiving in Python

The Order API publishes one message per paid order using the `azure-servicebus` and `azure-identity` packages.

```python
import json

from azure.identity import DefaultAzureCredential
from azure.servicebus import ServiceBusClient, ServiceBusMessage

NAMESPACE = "sb-freshcart-prod-cin.servicebus.windows.net"


def publish_order(order):
    message = ServiceBusMessage(
        json.dumps(order),
        message_id=f"order-{order['orderId']}",
        subject="order.paid",
        application_properties={"status": order["status"]},
    )
    with ServiceBusClient(NAMESPACE, DefaultAzureCredential()) as client:
        with client.get_topic_sender(topic_name="order-events") as sender:
            sender.send_messages(message)


publish_order({"orderId": 884213, "status": "paid", "phone": "+9198XXXXXX21", "amount": 1249})
```

*message_id comes from the order, so a resend within 10 minutes is dropped by duplicate detection. The status property is what the SQL filter reads.*

The SMS service reads its subscription in the default **peek lock** mode. It settles every message explicitly: complete on success, abandon on a temporary failure, dead letter when retrying can never help.

```python
import json

from azure.identity import DefaultAzureCredential
from azure.servicebus import ServiceBusClient

NAMESPACE = "sb-freshcart-prod-cin.servicebus.windows.net"


def send_sms(order):
    print(f"sms sent for order {order['orderId']}")


with ServiceBusClient(NAMESPACE, DefaultAzureCredential()) as client:
    receiver = client.get_subscription_receiver(
        topic_name="order-events", subscription_name="sms", max_wait_time=30
    )
    with receiver:
        for msg in receiver:
            try:
                order = json.loads(b"".join(msg.body))
            except json.JSONDecodeError:
                receiver.dead_letter_message(msg, reason="BadJson", error_description="body is not JSON")
                continue
            try:
                send_sms(order)
                receiver.complete_message(msg)
            except Exception:
                receiver.abandon_message(msg)
```

*A body that is not JSON will never parse, so it goes straight to the dead letter queue instead of wasting five retries.*

---

## 6. Peek Lock, Retries and the Dead Letter Queue

In peek lock mode the receiver gets a copy of the message and a lock, one minute by default and five minutes at most. Other receivers cannot see the message while it is locked. What happens next decides its fate.

![Peek lock lifecycle from top to bottom. The receiver gets a message, locked for 1 minute. A yellow decision asks processed OK. If yes, complete, and the message is removed, shown in black. If no, abandon or the lock expires, and the delivery count goes up by 1. A second yellow decision asks whether the count reached the maximum. If no, the message goes back on the queue and is delivered again. If yes, it moves to the dead letter queue with reason MaxDeliveryCountExceeded, shown in grey.](../images/azure-service-bus/1796034549552-104160884.png)

*A message leaves only when it is completed or dead lettered. Nothing is silently lost.*

- **Receive and delete:** the other mode. The message is removed the moment it is handed out, so a crash loses it. Use it only for data you can afford to drop.
- **Max delivery count:** 10 by default. Aarav set 5, so a poison message stops retrying after five tries.
- **Dead letter queue:** a sub queue every queue and subscription gets for free, at a path like `order-events/Subscriptions/sms/$deadletterqueue`. Messages stay there until someone reads them.
- **Sessions:** group messages by a `session_id`, such as an order id, so they are processed in order by one receiver at a time. Enable them when you create the queue or subscription.
- **Scheduled messages:** set a future enqueue time, useful for a payment reminder in 30 minutes.

Watch the counts. On the Sunday of the next sale this is what the sms subscription showed at the peak; your numbers will differ:

```bash
az servicebus topic subscription show \
  --resource-group rg-freshcart-prod \
  --namespace-name sb-freshcart-prod-cin \
  --topic-name order-events \
  --name sms \
  --query countDetails
```

```plaintext
{
  "activeMessageCount": 14218,
  "deadLetterMessageCount": 3,
  "scheduledMessageCount": 0,
  "transferDeadLetterMessageCount": 0,
  "transferMessageCount": 0
}
```

To see why the three messages failed, peek the dead letter queue without removing anything. Service Bus Explorer in the Azure portal does the same in a browser.

```python
from azure.identity import DefaultAzureCredential
from azure.servicebus import ServiceBusClient, ServiceBusSubQueue

NAMESPACE = "sb-freshcart-prod-cin.servicebus.windows.net"

with ServiceBusClient(NAMESPACE, DefaultAzureCredential()) as client:
    dlq = client.get_subscription_receiver(
        topic_name="order-events",
        subscription_name="sms",
        sub_queue=ServiceBusSubQueue.DEAD_LETTER,
    )
    with dlq:
        for msg in dlq.peek_messages(max_message_count=5):
            print(msg.message_id, msg.delivery_count, msg.dead_letter_reason)
```

```plaintext
order-884102 5 MaxDeliveryCountExceeded
order-884119 5 MaxDeliveryCountExceeded
order-884377 1 BadJson
```

---

## 7. Aarav's Sale Day, Replayed Properly

Three weeks later the company ran the next sale. The rollout had followed a careful order:

1. **Create the plumbing:** namespace on Standard in Central India, topic `order-events`, three subscriptions with max delivery count 5.
2. **Lock down access:** a managed identity per service with Sender or Receiver roles, no shared keys in config.
3. **Publish, do not call:** the Order API sends one message and returns to the customer in under 400 milliseconds.
4. **Make readers safe:** each consumer completes, abandons or dead letters explicitly, and skips repeat order ids.
5. **Alert on the right numbers:** Azure Monitor alerts when active messages stay above 20,000 for 15 minutes, or when any dead letter count goes above zero.
6. **Scale readers on backlog:** KEDA on AKS adds SMS pods when the subscription backlog grows.

At 10:05 AM the SMS vendor slowed down again. This time the backlog in the sms subscription climbed to 14,218 messages while checkout kept working. When the vendor recovered, KEDA had six SMS pods running, and the backlog was gone in 12 minutes. Failed orders that morning: zero.

> 💡 **What changed**
> 
> The SMS vendor was exactly as slow as before. What changed was that the Order API no longer waited for it. Service Bus absorbed the delay, kept every message safe, and let each service recover on its own schedule.

---

## 8. Common Myths

**✅ Pros**

- Reality: delivery is at least once, so consumers must handle a repeat safely.
- Reality: ordering is guaranteed only within a session, not across a whole busy queue with many readers.
- Reality: a dead letter queue is never emptied for you; someone has to read and fix it.
- Reality: Standard tier is cheap enough for most startups and Premium is only for specific needs.

**❌ Cons**

- Myth: Service Bus delivers every message exactly once.
- Myth: a queue always keeps messages in strict order.
- Myth: failed messages are retried forever until they succeed.
- Myth: only big enterprises can afford a message broker.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using receive and delete for orders | A pod crash in the middle loses the order for good | Use peek lock and complete after the work is done |
| Never watching the dead letter queue | Thousands of failed messages pile up unnoticed for weeks | Alert when dead letter count is above zero |
| Root connection string in app settings | Any leak gives full control of the namespace | Managed identity with Sender or Receiver roles |
| Work longer than the lock duration | Lock expires, another pod processes the same message | Shorten the work, raise lock duration or renew the lock |
| Expecting to enable sessions later | Session and duplicate detection settings are fixed at creation | Decide them up front, or create a new entity |

---

## 10. Interview Questions on This Topic

Service Bus questions come up in Azure DevOps and backend interviews, usually around decoupling and failure handling.

| Question | What a strong answer includes |
|---|---|
| Queue versus topic? | Queue has one receiver per message; topic gives each subscription a copy, with filters |
| Peek lock versus receive and delete? | Lock, then complete, abandon or dead letter; delete mode can lose messages |
| What is the dead letter queue? | Sub queue for messages past max delivery count, expired or rejected, with a reason |
| How do you keep order? | Sessions with a session id, processed by one receiver at a time |
| Service Bus or Event Grid? | Service Bus holds business messages to be pulled; Event Grid pushes event notifications |

#### A weak answer and a strong one

> Service Bus is a queue in Azure. You put messages in and take them out.

> Service Bus is a managed broker with queues for one receiver and topics with subscriptions for fan out. I use peek lock so a message is removed only after the consumer completes it; after the max delivery count it goes to the dead letter queue, which we alert on. In my last project a slow SMS vendor used to break checkout. Moving to a topic with three subscriptions let the backlog absorb a 14,000 message spike with zero failed orders.

The strong answer names the moving parts, explains failure handling and ends with a real result.

---

## 11. Try This Today

A small lab costs close to nothing on Standard tier if you delete it the same day. An Azure free account works.

- **Create:** run the setup script above in Azure Cloud Shell with your own namespace name, which must be unique across Azure.
- **Send:** assign yourself the Azure Service Bus Data Owner role on the namespace, run `az login` locally, install `azure-servicebus azure-identity` and run the sender twice with the same order id. Check that only one message arrived.
- **Break it:** make `send_sms` raise an error, run the receiver, and watch the delivery count climb until the message lands in the dead letter queue.
- **Inspect:** open Service Bus Explorer in the portal and read the dead letter reason.
- **Clean up:** `az group delete --name rg-freshcart-prod --yes` when you are done.

---

## 12. Key Takeaways

- Service Bus is a managed message broker that decouples senders from slow or failing receivers.
- Queues give each message to one receiver; topics give every subscription its own copy, with SQL or correlation filters.
- Peek lock plus explicit complete, abandon or dead letter keeps messages safe through crashes.
- Watch active and dead letter counts, and give every service a managed identity with the smallest role.
- Standard covers most needs; Premium adds dedicated capacity, private networking and large messages.
- Next up is **Event Grid**, which pushes lightweight event notifications to many handlers instead of holding business messages in a queue.
