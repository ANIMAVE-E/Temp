# Message Batching

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/message-batching

A smart electricity meter company in Udupi collects readings from 4 lakh homes across coastal Karnataka. Each meter sends a reading every 15 minutes. At the top of each quarter hour about 4 lakh messages arrive within a few seconds.

The ingestion service sent every reading to Kafka as its own request and waited for each reply. A worker on the other side inserted every reading into the database as its own row in its own transaction. At peak the producers could push only about 4,000 messages a second and the backlog took two minutes to clear. The database spent most of its time on transaction overhead and not on storing data. Network bills were high because each tiny message carried full headers.

The team turned on **batching** at both ends. Producers now gather readings for up to 20 ms or until 500 are ready and send them in one compressed request. Workers read 200 readings at a time and write them with one insert statement. Throughput rose more than 30 times. The quarter hour burst now clears in about 3 seconds and the network bill fell by about 70 percent.

![Meter readings arrive one by one into a producer buffer that fills to 500 or waits 20 ms and then sends one compressed request with 500 readings to the broker](../images/message-batching/overview.png)

*Batching groups many small messages into one request*

This topic explains **message batching**. You will learn why sending many small messages is slow and how batching fixes it. You will also learn the settings that control batch size and wait time and how compression multiplies the benefit. Finally you will see how to batch on the consumer side and how to handle errors inside a batch.

---

## 1. Why Small Messages Are Slow

Every request has a fixed cost no matter how small the payload is.

| Fixed Cost | What It Involves |
|---|---|
| Network round trip | Time for the request to travel and the reply to return |
| Protocol headers | Bytes added to every request |
| System calls | Kernel work to send and receive |
| Broker work | Checking and writing and replicating each request |
| Database transaction | Locking and logging and committing |

A 100 byte reading might travel with several hundred bytes of overhead. If the round trip takes 2 ms and the producer waits for each reply then it can send at most about 500 messages a second per connection. Most of the time is spent waiting and not working.

> 💡 **Think of a Delivery Van**
> 
> A courier could send a van to deliver each parcel on its own. The van would drive across town carrying one small box and come back empty. Fuel and driver time would be wasted on every trip.
> 
> Instead the courier waits a little and fills the van with 200 parcels for the same area. Each parcel arrives a bit later but the company delivers far more per day at far lower cost.
> 
> **Batching is filling the van. You trade a small wait for a large gain in throughput.**

---

## 2. How Batching Works

A batching producer keeps a small buffer in memory. Messages are added to the buffer as they arrive. The buffer is sent when one of two things happens.

- **Size limit reached:** the batch holds enough messages or bytes.
- **Time limit reached:** a short wait has passed since the first message entered the buffer.

The time limit is essential. Without it a quiet period would leave a half full batch waiting forever. With it no message waits longer than the limit.

### 2.1 Throughput and Latency

![A bar chart where throughput is about 4 thousand messages per second with batch size 1 and rises to 30 thousand at 10 and 95 thousand at 100 and 140 thousand at 500 and 150 thousand at 2000](../images/message-batching/tradeoff.png)

*Throughput rises sharply with batch size and then levels off*

Throughput grows quickly at first because fixed costs are shared across more messages. Beyond a point the gain levels off because payload size starts to dominate. Latency rises with the wait time. A good setting sits near the knee of the curve where most of the throughput gain is captured with only a small extra delay.

---

## 3. Producer Settings in Kafka

Kafka producers always batch. A few settings control the behaviour.

| Setting | Meaning | Typical Value |
|---|---|---|
| batch.size | Maximum bytes in one batch per partition | 16 KB default and 64 KB to 1 MB for high volume |
| linger.ms | How long to wait for more messages | 5 to 50 ms |
| compression.type | Compress whole batches | lz4 or zstd |
| buffer.memory | Total memory for all waiting batches | 32 MB default |
| max.in.flight.requests.per.connection | Batches sent before waiting for replies | 5 with idempotence |

Kafka changed the default linger.ms from 0 to 5 ms in version 4.0 because a small wait improves throughput a lot. Batches are per partition so a topic with many partitions needs more traffic to fill each batch. Sending many requests without waiting for each reply is called **pipelining**. It also hides network delay. The **Kafka for System Design** topic explains producers further.

---

## 4. Batching in Other Brokers

Most brokers offer some form of batching.

| Broker | Batching Feature | Limit |
|---|---|---|
| Amazon SQS | SendMessageBatch and DeleteMessageBatch | 10 messages and 256 KB per call |
| Amazon SNS | PublishBatch | 10 messages per call |
| Amazon Kinesis | PutRecords | 500 records and 5 MB per call |
| RabbitMQ | Publisher confirms in batches and prefetch on consumers | Set by the client |
| Google Pub/Sub | Client library batching by count and bytes and delay | Configurable |
| Pulsar | Producer batching by count and delay | Configurable |

SQS charges per request so batching 10 messages per call cuts the request bill by up to 90 percent. The same applies to deletes on the consumer side.

---

## 5. Compression

Compression works far better on batches than on single messages. Similar messages share many repeated words and field names. A batch of 500 JSON readings has the same keys 500 times so it shrinks a lot.

| Codec | Speed | Ratio | Good For |
|---|---|---|---|
| lz4 | Very fast | Moderate | Low latency producers |
| snappy | Very fast | Moderate | General use |
| zstd | Fast | High | Saving network and disk |
| gzip | Slow | High | Rare today |

In Kafka the producer compresses the batch and brokers usually store it compressed. Consumers decompress it. Network and disk savings appear at every step. Binary formats such as Avro or Protobuf shrink messages further before compression. The **Data Formats** topic compares them.

---

## 6. Consumer Side Batching

Consumers can also work in batches. This usually gives the biggest gain because databases and APIs handle bulk operations far better than single ones.

![The broker sends a batch of 200 readings to a worker which validates all 200 and finds 2 bad then inserts 198 rows into the database in one statement and acks the batch while sending the 2 bad readings to the DLQ](../images/message-batching/consumer.png)

*A consumer processes a batch with one bulk write*

### 6.1 Ways to Batch on the Consumer

- **Fetch many at once:** Kafka max.poll.records and SQS MaxNumberOfMessages up to 10.
- **Bulk writes:** one insert with many rows or COPY in PostgreSQL.
- **Bulk API calls:** send 100 SMS in one request where the provider allows.
- **Micro batching:** collect for a short window such as 1 second and then process.

A bulk insert of 200 rows can be 20 to 50 times faster than 200 separate inserts because the database writes its log and commits only once. Elasticsearch has a bulk API for the same reason.

---

## 7. Errors Inside a Batch

Batches raise a hard question. What if one message in the batch fails?

| Strategy | How It Works | Trade Off |
|---|---|---|
| All or nothing | Retry the whole batch if anything fails | Simple but one bad message blocks many |
| Split and retry | Halve the batch until the bad message is found | Isolates the bad message with a few extra calls |
| Partial success | Process good messages and send bad ones to a DLQ | Best throughput but needs per message tracking |
| Validate first | Check all messages before the bulk write | Catches bad data early |

SQS batch calls return success or failure for each message so a client can retry only the failures. Lambda with SQS supports reporting partial batch failures so only failed messages return to the queue. Kafka commits offsets for a whole range so a consumer must handle a bad record without skipping the good ones after it. Send it to a DLQ and move on. The **Dead Letter Queues** topic explains the approach.

### 7.1 Batches and Idempotency

A batch that fails halfway and is retried may write some rows twice. Bulk writes should therefore be safe to repeat. Use upserts keyed by message id or meter and timestamp so a second write replaces the first. For external APIs send an idempotency key per item. The **Idempotency** topic explains these techniques.

---

## 8. When Not to Batch

Batching is not free and sometimes the wait matters more than throughput.

- **Very low latency needs:** trading or game moves where every millisecond counts.
- **Very low volume:** a batch rarely fills so messages just wait for the time limit.
- **Strict per message ordering with retries:** partial failures complicate order.
- **Large single messages:** they already carry enough payload.

Even in these cases a tiny linger of 1 to 5 ms often helps without anyone noticing the delay.

---

## 9. Tuning Batching

A simple approach finds good values quickly.

1. Measure current throughput and latency at peak.
2. Raise the wait time in small steps such as 5 then 10 then 20 ms.
3. Raise the batch size so batches fill before the wait ends at peak.
4. Turn on compression and measure again.
5. Stop when latency approaches your limit or throughput stops rising.

Watch the average batch size actually sent. Kafka exposes batch-size-avg and records-per-request-avg. If batches are far below the limit the wait time is ending first and traffic is too low to fill them.

---

## 10. Memory and Backpressure

Batches live in memory until they are sent. If the broker slows down the buffer fills up.

- **Buffer limits:** Kafka blocks the send call when buffer.memory is full and fails after max.block.ms.
- **Choose a behaviour:** block the caller or drop low value messages or spill to local disk.
- **Watch buffer use:** a full buffer is an early sign that the broker or network is struggling.
- **Size per partition:** many partitions times batch size can use a lot of memory.

For meter readings blocking briefly is fine because devices retry. For a payment service losing a message is never acceptable so the producer must block or store locally. The **Backpressure Handling** topic covers these choices.

---

## 11. A Worked Example

Here is the Udupi system in numbers.

> 💡 **Dry Run**
> 
> - **Burst:** 4 lakh readings in a few seconds every 15 minutes.
> - **Before:** one request per reading at about 2 ms each gave about 4,000 messages a second. The burst took about 100 seconds.
> - **Producer batching:** linger 20 ms and batch size 256 KB. About 500 readings fit in each batch.
> - **Compression:** zstd shrinks each batch by about 5 times.
> - **New producer rate:** about 1.4 lakh messages a second so the burst clears in about 3 seconds.
> - **Network:** overhead and compression cut bytes sent by about 70 percent.
> - **Consumer:** fetch 200 at a time and insert with one statement.
> - **Database:** transactions fall from 4 lakh to 2,000 per burst and CPU drops from 90 to 25 percent.
> - **Latency cost:** each reading waits at most 20 ms longer which nobody notices.

| Measure | One by One | Batched |
|---|---|---|
| Producer throughput | About 4,000 per second | About 1.4 lakh per second |
| Burst clear time | About 100 seconds | About 3 seconds |
| Database transactions per burst | 4 lakh | 2,000 |
| Network bytes | Base | About 30 percent of base |
| Extra wait per reading | None | Up to 20 ms |

---

## 12. Real World Examples

Batching is used almost everywhere at scale.

| System | Use |
|---|---|
| Kafka | Producer batches with linger and compression |
| Elasticsearch | Bulk API for indexing many documents |
| AWS Lambda with SQS | Batches of up to 10,000 messages with partial failure reports |
| Spark Streaming | Micro batches of events every few seconds |
| TCP itself | Nagle's algorithm groups small packets |

---

## 13. Common Mistakes

These mistakes waste capacity or add delay.

- **Waiting for each reply:** the producer spends most time idle.
- **No time limit:** half full batches wait forever.
- **Huge wait times:** latency rises with little extra gain.
- **Too many partitions for the traffic:** batches never fill.
- **Single row inserts in consumers:** the database becomes the bottleneck.
- **All or nothing retries:** one bad message blocks a whole batch.
- **No compression:** network and disk costs stay high.
- **Ignoring broker limits:** SQS rejects batches over 10 messages.

---

## 14. Questions Interviewers Ask

Batching comes up in high throughput designs.

- **Why batch messages?** To share fixed costs per request across many messages.
- **What controls a batch?** A size limit and a time limit.
- **What is linger.ms in Kafka?** How long the producer waits to fill a batch.
- **What is the trade off?** Higher throughput for a small extra latency.
- **Why does compression help more on batches?** Similar messages share repeated content.
- **How do you batch on the consumer?** Fetch many and write with bulk operations.
- **What if one message in a batch fails?** Partial success with a DLQ or split and retry.
- **When should you not batch?** Very low latency needs or very low volume.

> **Golden Rule**
> 
> Fill the van before you drive. Batch with a small time limit and compress the batch and write in bulk at the far end.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Why | Fixed cost per request |
| Trigger | Size limit or time limit |
| Kafka | batch.size and linger.ms |
| Trade off | Throughput for a little latency |
| Compression | lz4 or zstd on whole batches |
| SQS | 10 messages per batch call |
| Consumers | Fetch many and bulk write |
| Bulk insert | 20 to 50 times faster |
| Errors | Partial success and DLQ |
| Pipelining | Many requests in flight |
| Tuning | Watch average batch size |
| Avoid | Very low latency or volume |
