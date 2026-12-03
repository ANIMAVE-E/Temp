# Message Ordering

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/message-ordering

A furniture marketplace in Sonipat sells sofas and beds to customers across Haryana and Delhi. Order events such as placed and paid and cancelled go through a queue to a fulfilment service. The fulfilment service ran 10 workers to keep up with sale days.

Customers began to complain that cancelled orders were still delivered. One man cancelled a ₹38,000 sofa within a minute of ordering. The sofa still arrived and the refund took two weeks. The team found the cause. The placed event and the cancel event went to two different workers. The cancel worker was fast and ran first. It found no order to cancel and did nothing. The placed worker ran a moment later and created the order. During one sale week about 120 orders went wrong this way.

The team fixed it in two layers. Events for the same order now carry the order id as a key so they go to the same partition and are handled in sequence. Each event also carries a version number. The fulfilment service applies an event only if its version is newer than the one it has already stored. Cancelled orders stopped shipping.

![A queue sends order 501 placed to worker 1 and order 501 cancelled to worker 2 and worker 2 is fast so the cancel runs first and finds no order while worker 1 is slow and creates and ships the order afterwards](../images/message-ordering/overview.png)

*Parallel workers can process related events in the wrong sequence*

This topic explains **message ordering**. You will learn why order breaks in distributed systems and what kinds of ordering guarantee exist. You will also learn how partition keys and FIFO queues keep related messages in order. Finally you will see how to design consumers that stay correct even when messages arrive out of order.

---

## 1. Why Order Breaks

Messages leave a producer in order and still reach consumers out of order for many reasons.

| Cause | What Happens |
|---|---|
| Parallel consumers | Two workers process related messages at the same time |
| Retries | A failed message is retried after later messages have succeeded |
| Multiple producers | Two servers send events for one order with slightly different clocks |
| Partitions | Related messages land in different partitions |
| Network delays | One message takes a slower path |
| Batching | Messages are grouped and sent in a different order |

Order is easy with one producer and one consumer and one queue. It becomes hard as soon as anything runs in parallel. Parallelism is how systems scale so the two goals pull against each other.

> 💡 **Think of Railway Coaches**
> 
> A train leaves Delhi with coaches in order from 1 to 20. If the whole train travels on one track the coaches arrive in Sonipat in the same order.
> 
> Now split the train into four parts on four tracks to move faster. Coach 12 may arrive before coach 3. To keep the order you must decide which coaches must stay together and send them on the same track.
> 
> **A partition key is the rule that keeps related coaches on one track.**

---

## 2. Levels of Ordering

Not every system needs the same guarantee. Stronger guarantees cost more.

| Level | Meaning | Cost |
|---|---|---|
| No ordering | Messages may arrive in any order | Cheapest and fully parallel |
| Per key ordering | Messages with the same key stay in order | Parallel across keys |
| Per producer ordering | Messages from one producer stay in order | Moderate |
| Total ordering | Every consumer sees every message in one global order | Expensive and hard to scale |
| Causal ordering | A reply always comes after the message it answers | Needs extra tracking |

Most business systems need **per key ordering**. Events for order 501 must stay in order. Events for order 501 and order 777 have no relation so they can run in parallel. Total ordering is rarely needed and does not scale well because one sequence must pass through one place.

---

## 3. Partition Keys

The main tool for per key ordering is the **partition key**. Brokers that split a stream into partitions keep order within each partition. Messages with the same key always go to the same partition.

![Events for many orders are hashed by order id so order 501 placed then cancelled go to partition 0 and order 777 placed then paid go to partition 1 and order 912 placed goes to partition 2 and each partition is read by one consumer](../images/message-ordering/keyed.png)

*A key keeps related events in one partition and one consumer*

### 3.1 How It Works in Kafka

- The producer sets the key to the order id.
- Kafka hashes the key to choose a partition.
- Each partition is read by one consumer in a group.
- That consumer handles records one after another in offset order.

### 3.2 Choosing the Key

| Key | Order Kept For | Watch Out For |
|---|---|---|
| Order id | All events of one order | Good spread |
| Customer id | All events of one customer | Large customers create hot partitions |
| Account id | All money movements of one account | Needed for balances |
| Product id | Stock changes for one product | Popular products get busy |
| No key | Nothing | Fine only when order does not matter |

Pick the smallest unit whose events must stay in order. A wider key such as city keeps more in order but limits parallelism and creates hot spots. The **Kafka for System Design** topic explains partitions further.

### 3.3 Retries Inside a Partition

A consumer that fails on one message must not skip ahead. If it moves on and retries later then order breaks within the key. Options are to retry in place with a short backoff or to pause that key and park its later messages. Sending one failed message to a retry topic while continuing with the rest of the partition breaks order for that key.

---

## 4. FIFO Queues

Queues usually trade order for throughput. FIFO queues bring order back with limits.

### 4.1 SQS FIFO

- Each message carries a **message group id**. Messages in one group are delivered in order.
- While one message of a group is in flight the next one in that group waits.
- Different groups are processed in parallel.
- A **deduplication id** drops repeats sent within 5 minutes.

The group id plays the same role as a Kafka key. Use the order id as the group so each order stays in sequence while thousands of orders move in parallel.

### 4.2 RabbitMQ

A single RabbitMQ queue with one consumer keeps order. Several consumers on one queue break it. The **consistent hash exchange** can route messages by key to several queues each with one consumer. RabbitMQ Streams also keep order in a log. The **RabbitMQ vs SQS vs SNS vs Pulsar** topic compares these options.

---

## 5. Designing Consumers That Tolerate Disorder

Even with keys some disorder slips through. Producers retry and clocks differ and old events get replayed. Well designed consumers handle it.

### 5.1 Version Numbers

Give each entity a version that increases with every change. The event carries the version. The consumer stores the latest version it has applied and ignores anything older.

![An event with version 3 and status shipped is compared with stored version 4 and is older so it is ignored while an event with version 5 and status delivered is newer than version 4 so it is applied](../images/message-ordering/version.png)

*A version check ignores stale events*

### 5.2 Other Techniques

| Technique | How It Works | Example |
|---|---|---|
| Sequence numbers | Each event has a number per key and gaps are held until filled | Bank statement lines |
| State machines | Only allowed transitions are applied | Cannot move from cancelled to shipped |
| Last write wins by timestamp | Keep the newest by time | Profile updates |
| Commutative updates | Updates that give the same result in any order | Adding to a set or a counter |
| Full state events | Each event carries the whole current state | Latest delivery status |

A state machine is especially useful. A cancel that arrives before the order exists can be stored as a pending cancel. When the placed event arrives the service sees the pending cancel and does not ship. Timestamps are risky because clocks drift as the **Clock Skew** topic explains. Version numbers from one source are safer.

---

## 6. Ordering Across Services

Ordering within a broker is not enough when several services are involved.

- **Use one producer per entity:** the order service alone publishes order events.
- **Publish from the database log:** CDC reads changes in commit order. The **Change Data Capture** topic explains the method.
- **Use the outbox:** events are written in the same transaction as the change and sent in sequence. The **Transactional Outbox Pattern** topic covers it.
- **Avoid two writers:** if two services both change an order their events race.

---

## 7. The Cost of Ordering

Ordering always limits parallelism somewhere.

| Choice | Gain | Cost |
|---|---|---|
| One partition | Total order | One consumer handles everything |
| Keyed partitions | Order per key | A hot key slows its partition |
| FIFO queue | Order per group | A slow message blocks its group |
| No ordering plus versions | Full parallelism | Consumer logic is more complex |

This is called **head of line blocking**. One slow message holds up every message behind it in the same ordered stream. Keep ordered streams narrow so that a slow key affects only itself.

---

## 8. Finding Ordering Problems

Ordering bugs are rare and hard to reproduce. They show up under load and vanish in testing. A few practices bring them to light.

- **Count rejected events:** track how often consumers ignore an older version or refuse a transition. A rise means order is breaking somewhere.
- **Log sequence gaps:** when a consumer sees version 7 after version 5 it should log the missing 6.
- **Shuffle in tests:** feed events to the consumer in random order and check the final state stays the same.
- **Run parallel load tests:** many workers and retries at once reveal races that a single thread never shows.
- **Reconcile:** compare the final state with the source of truth every night.

### 8.1 Ordering and Replays

Replaying old events from a log is common after a bug fix. Replay keeps order within each partition so per key order holds. Version checks make replays safe because events already applied are simply ignored. Without them a replay could move an order back to an older status.

---

## 9. A Worked Example

Here is the Sonipat marketplace in numbers.

> 💡 **Dry Run**
> 
> - **Volume:** about 20,000 orders a day with about 6 events each.
> - **Before:** 10 workers on one plain queue. About 0.6 percent of orders saw events out of order on sale days.
> - **Damage:** about 120 wrong shipments in a sale week at about ₹2,500 each in return costs.
> - **Change:** a Kafka topic with 12 partitions keyed by order id and 10 consumers.
> - **Versions:** each order event carries a version and the service ignores older ones.
> - **State machine:** cancelled is final so a later shipped event is refused.
> - **Hot key check:** the busiest order had 14 events so no partition was overloaded.
> - **Blocking:** a stuck event delays only orders in its partition for the retry time.
> - **Result:** out of order processing fell to zero in the next sale.

| Measure | Plain Queue | Keyed Partitions With Versions |
|---|---|---|
| Wrongly applied sequences | About 0.6 percent of orders | None |
| Cancelled orders shipped | About 120 a sale week | None |
| Parallel consumers | 10 | 10 |
| Effect of a slow event | None on others | Delays its partition |

---

## 10. Real World Examples

Ordering decisions appear in many systems.

| System | Approach |
|---|---|
| Banks | Order transactions per account so balances are correct |
| Kafka users | Key by entity id for per key order |
| SQS FIFO | Message group ids for per group order |
| Chat apps | Sequence numbers per conversation |
| Stock exchanges | Strict total order within one instrument's order book |

---

## 11. Common Mistakes

These mistakes cause subtle bugs that appear only under load.

- **Assuming a queue keeps order with many workers:** it does not.
- **No key on related messages:** they spread across partitions.
- **Keys that are too broad:** one hot partition slows everything.
- **Retrying out of band:** later messages overtake the failed one.
- **Trusting timestamps from many servers:** clocks differ.
- **Two services writing one entity:** their events race.
- **Demanding total order:** it rarely needs to be global.
- **No state checks:** impossible transitions are applied.

---

## 12. Questions Interviewers Ask

Ordering questions test how well you understand parallel systems.

- **Why do messages arrive out of order?** Parallel consumers and retries and multiple producers and partitions.
- **What ordering do most systems need?** Order within each entity such as one order or one account.
- **How does Kafka keep order?** Only within a partition so related messages share a key.
- **How does SQS FIFO keep order?** Per message group id.
- **What is head of line blocking?** A slow message holds up all messages behind it in an ordered stream.
- **How do you handle disorder in the consumer?** Version checks and state machines and sequence numbers.
- **Why avoid total ordering?** It forces everything through one sequence and limits scale.
- **Why are timestamps risky?** Clocks on different machines drift.

> **Golden Rule**
> 
> Keep order only where it matters by keying on the smallest unit that needs it. Then make consumers check versions so a stray late message cannot undo newer work.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Cause | Parallelism and retries |
| Common need | Per key ordering |
| Kafka | Order within a partition |
| Key | Smallest unit that needs order |
| SQS FIFO | Message group id |
| RabbitMQ | One consumer per queue for order |
| Versions | Ignore older events |
| State machine | Refuse impossible transitions |
| Timestamps | Risky across machines |
| Head of line | Slow message blocks its stream |
| Retries | Never skip ahead within a key |
| Total order | Rarely needed and costly |
