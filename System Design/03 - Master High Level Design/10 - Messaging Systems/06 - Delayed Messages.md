# Delayed Messages

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/delayed-messages

A homestay booking site in Haldwani lists cottages in the hills of Nainital and Almora. When a guest books a room it is held for 15 minutes. If payment does not arrive the hold must be released so other guests can book. The site also sends a reminder the evening before check in.

The first version used a cron job that ran every 5 minutes and scanned the whole bookings table for expired holds. As the site grew to lakhs of bookings the scan took longer than 5 minutes. Jobs overlapped and some holds were released twice. Others stayed held for 40 minutes during busy weekends and guests saw cottages as unavailable when they were free. Reminders were sent from the same scan so some guests got none and some got two.

The team replaced the scan with **delayed messages**. When a booking is created the service schedules a message that becomes visible exactly 15 minutes later. A worker receives it and checks whether payment arrived. Reminders are scheduled the same way for the evening before the trip. Holds now release within seconds of expiry and nothing scans the whole table.

![A booking made at 10:00 goes into a delay store that holds the message and at 10:15 it is delivered to a payment check that cancels the booking if unpaid while another message is delivered the day before the trip as a reminder SMS](../images/delayed-messages/overview.png)

*A delayed message runs a task at a chosen future time*

This topic explains **delayed messages**. You will learn when to delay work and the different ways brokers support it. You will also learn how to build a scheduler with a database and when to use workflow engines. Finally you will see how to handle cancellation and accuracy and very long delays.

---

## 1. What Is a Delayed Message?

A delayed message is a message that is sent now but delivered later. The producer sets a delay or a delivery time. The broker or scheduler keeps the message hidden until that moment and then hands it to a consumer.

It turns time into an event. Instead of a job that keeps asking whether something is due yet the system is told when it is due.

> 💡 **Think of a Post Dated Cheque**
> 
> A tenant gives the landlord a cheque dated the first of next month. The cheque is handed over today but the bank will not pay it until that date. Nobody needs to remember to write a cheque next month.
> 
> If the tenant moves out early the landlord can return the cheque before its date and nothing happens.
> 
> **A delayed message is a post dated cheque for software. It is created now and acts only on its date and it can be cancelled before then.**

---

## 2. Common Uses

Delays appear in almost every product.

| Use | Delay | Example |
|---|---|---|
| Expire a hold | Minutes | Release a seat or room if unpaid |
| Retry with backoff | Seconds to minutes | Try a failed webhook again later |
| Reminders | Hours to days | Appointment or check in reminder |
| Follow ups | Days | Ask for a review after delivery |
| Timeouts in workflows | Minutes to hours | Escalate a support ticket with no reply |
| Scheduled publishing | Any | Release a post at 9 AM |
| Rate smoothing | Seconds | Spread a burst of work over time |

---

## 3. Why Not a Cron Scan?

A cron job that scans for due work is usually the first idea. It works at small scale and breaks in predictable ways.

| Problem | What Happens |
|---|---|
| Slow scans | The query grows with the table and takes longer than the interval |
| Overlap | Two runs process the same rows |
| Coarse timing | A 5 minute interval means up to 5 minutes late |
| Load spikes | Every run hits the database at once |
| Single point | If the cron server dies nothing runs |

Cron is still fine for true schedules such as a nightly report. For per item deadlines at scale a delay mechanism is better.

---

## 4. Delays Built Into Brokers

Some brokers support delays directly.

| Broker | Feature | Limit |
|---|---|---|
| Amazon SQS | DelaySeconds per message or per queue | Up to 15 minutes |
| Amazon SQS | Change visibility to hide a received message | Up to 12 hours |
| RabbitMQ | Delayed message exchange plugin | Long delays but held in memory and disk |
| Azure Service Bus | Scheduled enqueue time | Any future time |
| Google Cloud Tasks | Schedule time per task | Up to 30 days |
| Pulsar | deliverAfter and deliverAt | Configurable |
| Redis | Sorted set with time as score | Built by you |
| Kafka | No native delay | Needs a pattern |

SQS covers short delays well. For a 15 minute hold it is perfect. For a reminder 3 days later it is not enough on its own. Amazon EventBridge Scheduler handles one off schedules at any future time and can target SQS or Lambda.

---

## 5. The TTL and Dead Letter Trick

RabbitMQ users often build delays from two standard features. Messages go to a waiting queue that has no consumers and a time to live. When they expire they are dead lettered to the real queue.

![A producer sends to a wait queue with a TTL of 15 minutes and no consumers and expired messages are dead lettered to the main queue where the consumer reads them](../images/delayed-messages/ttl.png)

*A waiting queue with a TTL becomes a delay*

- **One queue per delay:** separate wait queues for 10 seconds and 1 minute and 10 minutes.
- **Per queue TTL:** works reliably.
- **Per message TTL caveat:** RabbitMQ expires only messages at the head so a long delay in front blocks shorter ones behind it.

This is a common way to build retry with backoff. Each failed attempt moves the message to the next longer wait queue. The **Message Acknowledgments** topic explains retry policies.

---

## 6. Delays With Kafka

Kafka has no per message delay because it reads partitions in order. Teams use patterns instead.

- **Retry topics by delay:** retry-1m and retry-10m and retry-1h. A consumer on each topic waits until a record is old enough before processing.
- **Pause and resume:** the consumer pauses a partition until the head record is due.
- **External scheduler:** store due items elsewhere and publish to Kafka when due.

Retry topics work because every record in one topic has the same delay so time order matches due order. Uber described this pattern for its reliable retry processing.

---

## 7. Building a Scheduler With a Database

For long delays and full control many teams keep a timer table in their database.

![The booking service inserts a row to check booking 4410 due at 10:15 into a timer table and a poller fetches due rows every 10 seconds using skip locked so two pollers never take the same row and when booking 4410 is due the poller publishes it to the queue and marks the row done](../images/delayed-messages/scheduler.png)

*A timer table with polling handles delays of any length*

### 7.1 How It Works

1. Insert a row with the task and its due time in the same transaction as the business change.
2. Index the due time column.
3. Pollers fetch a small batch of due rows every few seconds.
4. Use SELECT FOR UPDATE SKIP LOCKED in PostgreSQL or MySQL so pollers never take the same row.
5. Publish each task to a queue or run it and then mark the row done.

Writing the timer row inside the business transaction means the timer exists if and only if the booking exists. This is the same idea as the **Transactional Outbox Pattern**. Cancelling is simple too. Delete or mark the row before it is due.

### 7.2 Scaling It

- **Partition by due time:** old rows can be dropped by partition.
- **Small batches:** 100 rows at a time keep locks short.
- **Time wheels:** keep near future timers in memory buckets and load later ones gradually.
- **Redis sorted sets:** use the due time as the score and pop items whose score has passed.

---

## 8. Workflow Engines

When delays are part of longer processes a workflow engine is often simpler.

| Engine | How Delays Work |
|---|---|
| Temporal | A workflow can sleep for days and resume reliably |
| AWS Step Functions | A Wait state pauses for a time or until a timestamp |
| Airflow | Scheduled runs for batch pipelines |
| Quartz and similar | Job schedulers inside an application |

Temporal lets code read like a script. Hold the room then sleep 15 minutes then check payment. The engine stores the state durably so a server restart does not lose the timer. This suits multi step flows such as onboarding sequences.

---

## 9. Accuracy and Cancellation

Two practical questions come up with every delay design. How close to the due time does it fire and how do you stop it.

### 9.1 How Exact Is the Time?

Delayed messages are rarely exact to the millisecond. Pollers run every few seconds and consumers may be busy. Design for a window such as within 30 seconds of the due time. If exact timing matters such as the start of a sale use a dedicated scheduler and keep the work small.

### 9.2 Cancelling a Delayed Message

| Method | How It Works |
|---|---|
| Delete the timer row | Works with database schedulers |
| Check state when it fires | The consumer sees the booking is paid and does nothing |
| Version check | Ignore the message if the booking changed since it was scheduled |
| Native cancel | Azure Service Bus and Cloud Tasks can cancel by id |

Checking state when the message fires is the most reliable. Even if cancellation fails the consumer sees that the booking was paid and skips the action. Consumers must also be idempotent because delayed messages can arrive twice. The **Idempotency** topic explains why.

---

## 10. Very Large Numbers of Timers

Some systems hold crores of timers such as reminders for every subscription renewal. A few techniques keep this manageable.

- **Store far future timers in the database:** only load the next hour into a fast store.
- **Bucket by minute:** keep one list per minute and process a whole bucket at once.
- **Hierarchical timing wheels:** wheels for seconds and minutes and hours as used inside Kafka and Netty.
- **Spread bursts:** add small random jitter so a million renewals at midnight do not fire in the same second.

Jitter matters more than it seems. If every monthly plan renews at exactly 00:00 on the first the payment gateway sees a huge spike. Spreading renewals across the first hour keeps load smooth. The **Backpressure Handling** topic explains why smooth load is safer.

---

## 11. A Worked Example

Here is the Haldwani system in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** about 15,000 bookings a day and each creates a hold timer and a reminder timer.
> - **Holds:** SQS DelaySeconds of 900 seconds which is exactly 15 minutes.
> - **Reminders:** a timer table in PostgreSQL because they can be weeks ahead.
> - **Polling:** 2 pollers every 10 seconds fetch up to 200 due rows using SKIP LOCKED.
> - **Timing:** holds release within about 5 seconds and reminders within about 20 seconds.
> - **Paid bookings:** about 80 percent pay in time. The hold check finds them paid and does nothing.
> - **Database load:** the indexed query reads only due rows instead of scanning lakhs.
> - **Duplicates:** the reminder service records sent reminders so a repeat is skipped.
> - **Result:** no double releases and no missing reminders in the next peak season.

| Measure | Cron Scan | Delayed Messages |
|---|---|---|
| Hold release delay | Up to 40 minutes | About 5 seconds |
| Double releases | Common on busy days | None |
| Reminders missed or doubled | Some | None |
| Database load | Full table scan every 5 minutes | Indexed due rows only |

---

## 12. Real World Examples

Many products depend on delays.

| Company or Tool | Use |
|---|---|
| Ticketing sites | Release unpaid seats after a few minutes |
| Uber | Retry topics with delays in Kafka |
| Slack | Scheduled messages sent at a chosen time |
| Temporal users | Long running workflows with sleeps |
| Amazon EventBridge Scheduler | One off and recurring schedules at scale |

---

## 13. Common Mistakes

These mistakes make timers unreliable.

- **Cron scans at scale:** slow and overlapping and late.
- **Assuming exact timing:** delays are approximate.
- **No state check when firing:** a paid booking gets cancelled.
- **Timers outside the transaction:** a booking exists without its timer or the reverse.
- **Per message TTL in RabbitMQ:** long delays block short ones.
- **Using SQS delay for days:** it caps at 15 minutes.
- **Non idempotent consumers:** repeated timers send repeated SMS.
- **Millions of timers in broker memory:** use a database for far future work.

---

## 14. Questions Interviewers Ask

These questions appear in booking and notification designs.

- **What is a delayed message?** A message sent now and delivered at a later time.
- **Why not use cron?** Scans slow down with scale and overlap and are late.
- **Which SQS features delay work?** DelaySeconds for short waits or a visibility change.
- **What are the RabbitMQ options?** The delayed exchange plugin or a TTL queue that dead letters.
- **How do you delay in Kafka?** Retry topics per delay or an external scheduler.
- **How do you build delays of weeks?** A timer table with indexed due times and SKIP LOCKED pollers.
- **How do you cancel a delayed message?** Delete the timer or let the consumer see the new state and skip.
- **When use a workflow engine?** When delays are part of multi step processes.

> **Golden Rule**
> 
> Turn deadlines into scheduled events instead of scanning for them. Always check current state when a timer fires so a stale message cannot undo newer work.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Send now and deliver later |
| Uses | Holds and retries and reminders |
| Cron | Fine for schedules and poor for per item deadlines |
| SQS | Short delays of a quarter hour at most |
| RabbitMQ | Plugin or TTL with dead letter |
| Kafka | Retry topics or external scheduler |
| Database | Timer table and SKIP LOCKED |
| Transaction | Write the timer with the business change |
| Workflow engine | Temporal or Step Functions |
| Accuracy | Seconds and not milliseconds |
| Cancel | Consumer rechecks current state |
| Consumers | Idempotent |
