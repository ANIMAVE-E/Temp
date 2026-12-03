# Message Acknowledgments

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/message-acknowledgments

A medicine delivery company in Bellary sends a WhatsApp receipt for every order through a queue. A worker takes a message and calls the WhatsApp API and moves on. The queue library was set to remove a message the moment a worker received it. That setting is called auto acknowledgement.

One night a deploy restarted all workers while about 3,000 messages were in progress. Those messages had already been removed from the queue. The workers died before sending the receipts. Three thousand customers never got one and nobody knew which ones until they called. The next week the team changed the setting so that workers confirmed each message only after sending. Then a slow WhatsApp API caused another problem. Workers took longer than the broker's timeout so the broker handed the same messages to other workers. Some customers received the same receipt four times.

The team finally understood acknowledgements properly. A worker now confirms a message only after the receipt is sent and saved. The broker's timeout is longer than the slowest normal call. Each send checks whether that order already got a receipt so a repeat does no harm. Messages that keep failing move to a DLQ for review. Receipts stopped going missing and duplicates almost disappeared.

![The broker delivers message 41 to send a receipt to a worker which saves receipt sent for order 9021 in the database and then acks message 41 so the broker removes it from the queue](../images/message-acknowledgments/overview.png)

*A worker acknowledges once the work is safely saved*

This topic explains **message acknowledgements**. You will learn what an ack does and how auto and manual acks differ. You will also learn about timeouts and redelivery and negative acks and dead letter queues. Finally you will see how acks work in RabbitMQ and SQS and Kafka and how to choose settings that avoid both loss and duplicates.

---

## 1. What Is an Acknowledgement?

An acknowledgement or **ack** is a signal from a consumer to the broker that says I have finished with this message. Until the broker receives it the message is still the broker's responsibility. If the consumer dies the broker can give the message to another consumer.

The ack is the moment of handover. Before it the broker must keep the message. After it the consumer owns the result. Everything about reliability depends on when that moment happens.

> 💡 **Think of a Courier Parcel Signature**
> 
> A courier hands you a parcel and asks you to sign. Until you sign the courier company is responsible for it. If the delivery person drops it on the way back to the van the company must send it again.
> 
> If you sign before checking the box and later find it empty you have a hard time proving anything. If you sign only after opening and checking the parcel is safely yours.
> 
> **An ack is that signature. Sign only after the work is truly done.**

---

## 2. Auto and Manual Acks

Brokers let consumers choose when to ack.

| Mode | When the Ack Happens | Risk | Use For |
|---|---|---|---|
| Auto ack | As soon as the message is delivered | Lost if the consumer crashes | Metrics or data where loss is fine |
| Manual ack after work | After processing succeeds | Repeated if the consumer crashes after work but before ack | Most real work |
| Manual ack before work | Right after receiving | Same as auto ack | Rarely a good idea |

Auto ack gives **at most once** delivery. Manual ack after work gives **at least once** delivery. Most systems want at least once and then make processing safe to repeat. The **Message Delivery Semantics** topic explains these levels.

---

## 3. Redelivery After a Failure

If a consumer takes a message and never acks it the broker eventually gives it to another consumer.

![The broker delivers message 41 to worker 1 which crashes before acking and after 30 seconds with no ack the message becomes visible again and the broker delivers it to worker 2 which acks it](../images/message-acknowledgments/redelivery.png)

*An unacked message returns to the queue for another worker*

### 3.1 How Brokers Notice

| Broker | Trigger for Redelivery |
|---|---|
| RabbitMQ | The consumer's channel or connection closes with unacked messages |
| SQS | The visibility timeout ends before the message is deleted |
| Kafka | The consumer restarts from the last committed offset |
| Google Pub/Sub | The ack deadline passes |

### 3.2 The Timeout Trap

A timeout that is shorter than the processing time causes duplicates even when nothing fails. The broker thinks the first consumer died and hands the message to a second one while the first is still working.

- **Set the timeout above the slowest normal run:** if p99 processing is 20 seconds set 60 seconds.
- **Extend for long jobs:** SQS ChangeMessageVisibility and Pub/Sub ack deadline extension keep a message hidden while work continues.
- **Do not set it too long:** a crashed worker then delays redelivery for that whole time.

---

## 4. Duplicates Are Normal

At least once delivery means a message may be processed more than once. This happens in several ways.

- The consumer finishes the work and crashes before sending the ack.
- The ack is lost on the network.
- The timeout ends while work is still running.
- A Kafka consumer processed records but crashed before committing the offset.

You cannot remove all duplicates with broker settings alone. Make the consumer **idempotent** so that repeats do no harm.

| Technique | Example |
|---|---|
| Unique key check | Store the message id and skip if seen before |
| Natural idempotency | Set status to sent rather than add one to a counter |
| Upsert | Insert or update by order id |
| Idempotency key to the external API | Payment providers accept a key and ignore repeats |

The **Idempotency** and **Inbox Pattern** topics explain how to make consumers safe.

---

## 5. Negative Acks and Rejects

Not every failure is the same. A consumer can tell the broker what went wrong.

![A received message is processed and on success it is acked and removed while a temporary error leads to a nack with delay to try again later and a bad message is rejected and sent to the dead letter queue](../images/message-acknowledgments/outcomes.png)

*Different failures need different responses*

| Response | Meaning | What the Broker Does |
|---|---|---|
| Ack | Done | Removes the message |
| Nack with requeue | Failed but try again | Puts it back for redelivery |
| Nack with delay | Failed and wait before retrying | Redelivers after a delay |
| Reject without requeue | This message can never succeed | Moves it to the DLQ or drops it |

### 5.1 Temporary and Permanent Errors

- **Temporary:** timeouts and rate limits and a database that is briefly down. Retry later.
- **Permanent:** invalid data and missing required fields and a deleted customer. Retrying never helps.

Requeuing a permanent error at once creates a **poison message** loop. The message fails and returns to the front of the queue again and again and blocks other work. Always cap retries.

---

## 6. Retries With Backoff

Retrying at once against a struggling service makes things worse. Spread retries out.

| Attempt | Delay Before Retry |
|---|---|
| 1 | 10 seconds |
| 2 | 1 minute |
| 3 | 5 minutes |
| 4 | 30 minutes |
| 5 | Move to dead letter queue |

Add random jitter so that thousands of messages do not retry at the same instant. Ways to delay differ by broker. SQS can change visibility per message. RabbitMQ uses a delayed message plugin or a retry queue with a TTL that dead letters back to the main queue. Kafka needs separate retry topics. The **Delayed Messages** topic covers these methods.

---

## 7. Dead Letter Queues

A dead letter queue or DLQ holds messages that could not be processed after the allowed attempts. It keeps the main queue moving and keeps failed messages safe for later review.

- **Set a max receive count:** SQS moves a message to the DLQ after that many receives.
- **Keep the original:** store the error reason and attempt count as attributes.
- **Alert on growth:** a DLQ that fills up means something is broken.
- **Redrive:** after fixing the bug move messages back to the main queue.

The **Dead Letter Queues** topic goes into these steps in more detail.

---

## 8. Acks in Different Brokers

Each broker handles acks in its own way.

### 8.1 RabbitMQ

- Consumers call basic.ack and basic.nack and basic.reject.
- A **prefetch** setting limits how many unacked messages one consumer holds. A value of 10 to 50 is common.
- Unacked messages return when the channel closes.
- **Publisher confirms** are acks in the other direction from broker to producer.

### 8.2 Amazon SQS

- Receiving a message hides it for the visibility timeout.
- Deleting the message is the ack.
- Not deleting it is an implicit nack and it returns after the timeout.
- Batch delete removes up to 10 messages in one call.

### 8.3 Kafka

Kafka has no per message ack. A consumer commits an **offset** which means everything before this point is done. Committing offset 120 marks all records up to 119 as finished. One slow record therefore holds back the commit for the whole partition. Commit after processing for at least once. Use manual commits rather than automatic ones for important work. The **Kafka for System Design** topic explains offsets.

| Point | RabbitMQ | SQS | Kafka |
|---|---|---|---|
| Ack unit | One message | One message | An offset per partition |
| How to ack | basic.ack | DeleteMessage | Commit offset |
| Redelivery trigger | Channel closes | Visibility timeout | Restart from committed offset |
| Negative ack | basic.nack | Change visibility | No built in nack |

---

## 9. Producer Side Acks

Acks also matter when sending. A producer needs to know the broker has stored the message.

- **RabbitMQ publisher confirms:** the broker confirms each message after storing it.
- **Kafka acks setting:** all waits for every in sync replica.
- **SQS:** a successful SendMessage response means the message is stored.

If the producer does not wait for confirmation a crash can lose messages before they reach the broker. If it retries without care it can send duplicates. The **Transactional Outbox Pattern** topic shows how to send reliably from a service that also writes to a database.

---

## 10. Choosing Settings

Good settings depend on how long work takes and how costly a repeat is.

| Setting | Rule of Thumb |
|---|---|
| Visibility timeout or ack deadline | About 3 to 6 times the p99 processing time |
| Prefetch | Enough to keep a worker busy for a second or two |
| Max retries | 3 to 5 for most jobs |
| Backoff | Start at seconds and grow to minutes with jitter |
| DLQ retention | Longer than the main queue so failures are not lost |

Long running jobs such as video encoding need different handling. Keep the message hidden with regular extensions while work continues. Or acknowledge quickly and track job progress in a database with its own retry logic. The second approach suits jobs that take many minutes.

---

## 11. A Worked Example

Here is the Bellary system in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** about 60,000 receipts a day on SQS with 8 workers.
> - **Old setting:** auto ack. A restart with 3,000 messages in flight lost all 3,000.
> - **Second setting:** manual ack with a 15 second visibility timeout. WhatsApp p99 was 25 seconds so about 4 percent of messages were sent twice or more.
> - **New timeout:** 90 seconds with an extension for slow sends.
> - **Idempotency:** before sending the worker checks a receipts table by order id.
> - **Retries:** backoff of 10 seconds and 1 minute and 5 minutes then the DLQ after 4 receives.
> - **DLQ:** about 30 messages a day mostly invalid phone numbers. Support fixes and redrives them.
> - **Restart test:** a deploy with 2,000 messages in flight lost none and sent about 12 duplicate API calls that the check blocked.
> - **Result:** missing receipts fell to zero and duplicates seen by customers fell to zero.

| Measure | Auto Ack | Short Timeout | Tuned Acks |
|---|---|---|---|
| Lost receipts on restart | About 3,000 | None | None |
| Duplicate receipts | None | About 4 percent | None seen by customers |
| Poison messages | Lost | Loop forever | Moved to the DLQ |

---

## 12. Real World Examples

These features exist in every major broker.

| System | Ack Feature |
|---|---|
| Amazon SQS | Visibility timeout and redrive policy |
| RabbitMQ | Manual acks and prefetch and publisher confirms |
| Kafka | Offset commits per partition |
| Google Pub/Sub | Ack deadlines that can be extended |
| Celery | acks_late setting to ack after the task finishes |

---

## 13. Common Mistakes

These mistakes cause lost or repeated work.

- **Auto ack for real work:** crashes lose messages silently.
- **Timeout shorter than processing:** duplicates even with no failures.
- **Requeue forever:** poison messages block the queue.
- **No dead letter queue:** failed messages vanish or loop.
- **Non idempotent consumers:** duplicates cause double actions.
- **Huge prefetch:** one consumer hoards messages while others sit idle.
- **Kafka auto commit for important work:** offsets advance before work is done.
- **Ignoring producer confirms:** messages vanish before reaching the broker.

---

## 14. Questions Interviewers Ask

Ack questions test whether you understand reliable messaging.

- **What is a message ack?** A signal that the consumer has finished with a message.
- **Why ack after processing?** So a crash leads to redelivery instead of loss.
- **Why do duplicates happen?** Crashes after work and lost acks and timeouts that end too soon.
- **How do you handle duplicates?** Make consumers idempotent.
- **What is a visibility timeout?** How long SQS hides a received message before showing it again.
- **What is a poison message?** One that always fails and keeps returning.
- **How does Kafka acknowledge?** By committing offsets per partition.
- **What is a DLQ for?** Holding messages that failed too many times.

> **Golden Rule**
> 
> Ack only after the work is safely done and expect every message to arrive twice. Cap retries and park what cannot succeed in a DLQ.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Ack | Consumer says it is done |
| Auto ack | At most once |
| Ack after work | At least once |
| Redelivery | Unacked messages return |
| Timeout | Longer than the slowest normal run |
| Duplicates | Normal so be idempotent |
| Nack | Try again |
| Reject | Send to the dead letter queue |
| Backoff | Growing delays with jitter |
| Prefetch | Limit unacked messages per consumer |
| Kafka | Commit offsets |
| Producer | Wait for confirms |
