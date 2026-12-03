# RabbitMQ vs SQS vs SNS vs Pulsar

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/message-brokers-compared

A steel spare parts distributor in Bokaro supplies factories across Jharkhand and Odisha. Its order system had grown to a dozen services. The team needed a message broker and each engineer had a favourite. One wanted Kafka because big companies use it. One wanted RabbitMQ because she had used it before. Another said SQS because the company was already on AWS.

They picked Kafka for everything. Three months later they had a 3 broker cluster that one engineer spent half his week tuning. Most of their workloads were simple background jobs such as sending invoices and resizing product photos. Kafka could not delay a retry by 10 minutes without extra tools. It could not give an urgent order priority over a bulk order. The team of six had chosen a tool built for a very different problem.

They stepped back and matched each need to a broker. Background jobs moved to SQS with almost no work to run. Order events that several services needed went through SNS into separate SQS queues. The warehouse routing that depended on city and product type moved to RabbitMQ. Kafka stayed only for the analytics stream where replay mattered. Operating effort fell sharply and each part of the system got the features it needed.

![Four brokers where RabbitMQ is a smart broker with rich routing that you host and Amazon SQS is a simple fully managed pull based queue and Amazon SNS pushes to many subscribers through topics without storage and Apache Pulsar combines log and queue with tiered storage and many tenants](../images/message-brokers-compared/overview.png)

*Four brokers built for different jobs*

This topic compares **RabbitMQ** and **Amazon SQS** and **Amazon SNS** and **Apache Pulsar** and also places Kafka among them. You will learn how each one works and what it is good at. You will also learn the questions that decide which to pick. Finally you will see common combinations used in real systems.

---

## 1. Two Families of Brokers

Most brokers fall into one of two families. Knowing which family a tool belongs to explains most of its behaviour.

| Family | How It Works | Examples |
|---|---|---|
| Queue | A message goes to one consumer and is deleted once acknowledged | RabbitMQ and SQS |
| Log | Messages stay for a time and many readers keep their own position | Kafka and Pulsar |
| Push notification | A message is pushed to all subscribers at once and not stored | SNS |

> 💡 **Think of a Courier Desk and a Notice Board**
> 
> A courier desk takes parcels and hands each one to one delivery person. Once delivered the parcel is gone from the desk. That is a queue.
> 
> A notice board in a housing society keeps notices pinned for weeks. Every resident reads it when they like and nobody removes a notice by reading it. That is a log.
> 
> A loudspeaker announcement reaches everyone present at that moment and is not repeated for those who missed it. That is push notification like SNS.

---

## 2. RabbitMQ

RabbitMQ is an open source broker built on the AMQP protocol. It acts as a **smart broker** that routes messages using rules so that consumers stay simple.

### 2.1 How Routing Works

Producers never send to a queue directly. They send to an **exchange**. The exchange uses **bindings** to copy the message into matching queues. Consumers read from queues.

![The order service sends to a topic exchange named orders which routes order.created messages to the invoices queue and Mumbai orders to the Mumbai warehouse queue and cancelled orders to the refunds queue](../images/message-brokers-compared/rabbit.png)

*An exchange routes each message to queues by pattern*

| Exchange Type | Routing Rule |
|---|---|
| Direct | Exact match on a routing key |
| Topic | Pattern match such as order dot star dot mumbai |
| Fanout | Copy to every bound queue |
| Headers | Match on message header values |

### 2.2 Strengths and Limits

| Strengths | Limits |
|---|---|
| Flexible routing with exchanges | You run and scale the cluster yourself unless managed |
| Priority queues and per message TTL | Messages are gone once acknowledged so no replay |
| Delayed delivery through a plugin | Throughput is lower than Kafka at very large scale |
| Low latency for small messages | Long queues of unread messages hurt performance |
| Many protocols such as AMQP and MQTT and STOMP | Clustering needs care to avoid split brain |

Quorum queues based on Raft are now the recommended type for durability. RabbitMQ Streams added a log style data structure in version 3.9 for teams that want replay without another system.

---

## 3. Amazon SQS

SQS is a fully managed queue on AWS. There are no servers to run and no capacity to plan. You create a queue and start sending messages.

### 3.1 Standard and FIFO

| Queue Type | Ordering | Delivery | Throughput |
|---|---|---|---|
| Standard | Best effort | At least once with rare duplicates | Nearly unlimited |
| FIFO | Strict within a message group | Exactly once processing within 5 minutes | 300 per second or 3,000 with batching and higher with high throughput mode |

### 3.2 Key Behaviours

- **Pull based:** consumers poll the queue. Long polling waits up to 20 seconds for a message to cut empty calls.
- **Visibility timeout:** a received message is hidden for a set time. If not deleted in time it reappears for another consumer.
- **Dead letter queue:** messages that fail too many times move to a separate queue.
- **Delay queues:** messages can wait up to 15 minutes before becoming visible.
- **Retention:** up to 14 days.
- **Message size:** up to 256 KB. Larger data goes to S3 using the **Claim Check Pattern**.

SQS is the easiest choice on AWS for background jobs and work queues. Its limits are no replay after deletion and no routing logic. The **Message Acknowledgments** topic explains the visibility timeout in more depth.

---

## 4. Amazon SNS

SNS is a managed publish and subscribe service. A publisher sends a message to a **topic** and SNS pushes a copy to every subscriber.

- **Subscribers:** SQS queues and Lambda functions and HTTP endpoints and email and SMS and mobile push.
- **No storage:** SNS delivers and retries but does not keep a history to replay.
- **Filter policies:** each subscription can receive only messages with certain attributes.
- **FIFO topics:** keep order when delivering to FIFO SQS queues.

### 4.1 The SNS and SQS Fan Out

SNS alone is risky for services because a subscriber that is down can miss messages after retries end. The common answer puts an SQS queue behind each subscriber. SNS pushes to the queues and each service pulls from its own queue at its own pace.

![The order service publishes to an SNS topic named order-placed which pushes copies to three SQS queues for invoices and warehouse and loyalty and each queue is read by its own workers](../images/message-brokers-compared/fanout.png)

*SNS copies each event into one durable queue per service*

This gives durable fan out with no servers to run. It is one of the most common patterns on AWS. The **Fan-Out and Fan-In** and **Publish-Subscribe** topics explore it further.

---

## 5. Apache Pulsar

Pulsar began at Yahoo and became an Apache project in 2018. It aims to combine the replayable log of Kafka with the flexible queues of RabbitMQ.

### 5.1 Architecture

- **Brokers are stateless:** they handle clients but do not store data.
- **BookKeeper stores data:** a separate layer called bookies holds message segments.
- **Tiered storage:** old segments move to S3 or similar automatically.
- **Multi tenancy:** tenants and namespaces with quotas are built in.
- **Geo replication:** topics can copy across regions with simple settings.

### 5.2 Subscription Types

| Type | Behaviour | Like |
|---|---|---|
| Exclusive | One consumer reads the subscription | A single reader |
| Failover | One active consumer with standbys | Hot standby |
| Shared | Messages spread across consumers with no order | A work queue |
| Key shared | Spread across consumers but each key stays on one | Kafka style ordering |

Separating compute and storage makes scaling brokers easy because no data must move. The cost is more moving parts to run. Pulsar has a smaller community and fewer managed offerings than Kafka. StreamNative offers a managed service.

---

## 6. Where Kafka Fits

Kafka is the most widely used log broker. The **Kafka for System Design** topic covers it in depth. In short it offers very high throughput and replay and a large ecosystem. It does not offer per message delays or priorities or rich routing.

---

## 7. Side by Side

The table compares the five systems on the points that most often decide a choice.

| Point | RabbitMQ | SQS | SNS | Kafka | Pulsar |
|---|---|---|---|---|---|
| Model | Queue with routing | Queue | Push pub sub | Log | Log and queue |
| Replay | Streams only | No | No | Yes | Yes |
| Ordering | Per queue | FIFO per group | FIFO topics | Per partition | Per partition or key |
| Routing | Rich | None | Filter policies | By key only | Basic |
| Delays | Plugin | Up to 15 minutes | No | No | Yes |
| Priorities | Yes | No | No | No | No |
| Typical scale | Tens of thousands per second per node | Scales on demand | Scales on demand | Millions per second per cluster | Millions per second per cluster |
| Operations | Self run or Amazon MQ | Fully managed | Fully managed | Self run or MSK or Confluent | Self run or StreamNative |
| Best for | Task routing | Simple work queues | Fan out and notifications | Event streams | Multi tenant streams |

---

## 8. Other Brokers Worth Knowing

Several other systems appear often in designs.

| Broker | Type | Notes |
|---|---|---|
| Google Pub/Sub | Managed pub sub with storage | Push or pull and replay by seeking to a time |
| Azure Service Bus | Managed queue and topics | Sessions for ordering and scheduled messages |
| NATS and NATS JetStream | Light messaging and streams | Very low latency and simple to run |
| Redis Streams | Log inside Redis | Good for small streams where Redis already exists |
| Amazon Kinesis | Managed log | Shards like partitions with up to 365 days retention |
| ActiveMQ | Classic JMS broker | Common in older Java systems |

Cloud native options remove most operations work. The trade off is lock in to one provider and limits set by that provider.

### 8.1 Cost Thinking

- **Managed queues** charge per request so small volumes cost almost nothing.
- **Self hosted clusters** cost servers and disks and engineer time even when idle.
- **Data transfer** between zones and regions can cost more than the broker itself.
- **Retention** multiplies disk use by days and by the replication factor.

---

## 9. How to Choose

Answer these questions in order.

1. **Do consumers need to replay history?** Yes points to Kafka or Pulsar.
2. **Does one event need to reach many services?** Use a log or SNS with SQS.
3. **Do you need routing by content or priorities or per message delays?** RabbitMQ fits.
4. **Is it a simple background job queue?** SQS or a managed RabbitMQ.
5. **How much can your team operate?** Small teams should prefer managed services.
6. **Which cloud are you on?** Native services such as SQS or Google Pub/Sub or Azure Service Bus reduce work.

| Use Case | Good Choice |
|---|---|
| Sending emails and resizing images | SQS |
| Order events to five services | SNS with SQS or Kafka |
| Clickstream analytics with replay | Kafka |
| Routing tasks by region and type | RabbitMQ |
| SaaS platform with many teams sharing a cluster | Pulsar |
| IoT devices over MQTT | RabbitMQ or a dedicated MQTT broker |

---

## 10. A Worked Example

Here is the Bokaro system after the change.

> 💡 **Dry Run**
> 
> - **Background jobs:** about 2 lakh invoice and image jobs a day move to SQS. Cost is about ₹700 a month.
> - **Retries:** failed jobs return after the visibility timeout and go to a dead letter queue after 5 tries.
> - **Order events:** about 30,000 orders a day go to one SNS topic and fan out to 4 SQS queues.
> - **Warehouse routing:** a RabbitMQ topic exchange sends orders to 9 warehouse queues by city and product type.
> - **Priority:** urgent breakdown orders use a priority queue and jump ahead of bulk orders.
> - **Analytics:** Kafka keeps 30 days of events for replay into reports.
> - **Operations:** Kafka tuning fell from about 20 hours a week to about 3.
> - **Trade off:** the team now understands four tools instead of one.

| Measure | Kafka for Everything | Matched Brokers |
|---|---|---|
| Weekly ops effort | About 20 hours | About 5 hours in total |
| Delayed retries | Custom code | Built in |
| Urgent order priority | Not possible | Priority queue |
| Replay for analytics | Yes | Yes |
| Tools to learn | One | Four |

---

## 11. Real World Examples

Many companies mix brokers.

| Company | Choice |
|---|---|
| Instagram | Used RabbitMQ with Celery for background tasks |
| Netflix | Uses Kafka for event pipelines and SQS for some workloads |
| Tencent and Yahoo Japan | Run Pulsar at large scale |
| Many AWS based startups | Use SNS with SQS for fan out |
| Bloomberg | Uses RabbitMQ and Kafka for different needs |

---

## 12. Common Mistakes

These mistakes come from picking a tool before the need.

- **Choosing by popularity:** a tool built for streams is heavy for small jobs.
- **SNS without queues behind it:** a down service loses messages.
- **Expecting replay from a queue:** once acknowledged the message is gone.
- **Long unread queues in RabbitMQ:** memory and disk pressure slow everything.
- **Ignoring SQS duplicates:** standard queues can deliver twice so consumers must handle repeats.
- **Self hosting with a tiny team:** operations eat time meant for the product.
- **Huge messages:** every broker has limits. Store payloads in object storage.

---

## 13. Questions Interviewers Ask

Broker choice questions appear in many designs.

- **What is the difference between a queue and a log?** A queue deletes after acknowledgement while a log keeps messages for many readers.
- **When would you choose RabbitMQ?** For rich routing and priorities and per message delays.
- **When would you choose SQS?** For simple managed work queues on AWS.
- **What does SNS do?** Pushes each message to all subscribers of a topic.
- **Why put SQS behind SNS?** So each subscriber has a durable queue and can process at its own pace.
- **What makes Pulsar different?** Stateless brokers with separate storage and built in multi tenancy.
- **When is Kafka the wrong choice?** Small task queues and delays and priorities.
- **How do you decide?** Replay needs and fan out and routing and team capacity.

> **Golden Rule**
> 
> Start from the need and not from the tool. Queues for work and logs for streams and push for fan out and pick the simplest one your team can run well.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Queue | One consumer and deleted after ack |
| Log | Kept for many readers with replay |
| RabbitMQ | Exchanges and routing and priorities |
| SQS | Managed queue with visibility timeout |
| SQS FIFO | Ordered per message group |
| SNS | Push to many and no storage |
| SNS plus SQS | Durable fan out |
| Kafka | High throughput log with replay |
| Pulsar | Stateless brokers and BookKeeper |
| Delays | SQS and RabbitMQ and Pulsar |
| Small team | Prefer managed services |
| Rule | Match the broker to the need |
