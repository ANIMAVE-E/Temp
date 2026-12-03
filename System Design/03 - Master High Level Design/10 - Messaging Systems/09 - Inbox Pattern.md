# Inbox Pattern

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/inbox-pattern

A digital wallet app in Thanjavur gives cashback on every UPI payment at partner shops. The payments service publishes a cashback earned event to Kafka. The wallet service reads the event and adds the amount to the user's balance.

One evening the wallet service was redeployed while it was busy. It had added cashback for a batch of events but had not yet committed the Kafka offsets. When it restarted Kafka delivered those events again and the service added the money a second time. About 2,600 users got double cashback worth about ₹1.3 lakh in total. Recovering it meant awkward messages to customers. A week later the same thing happened after a network blip.

Every reliable messaging system delivers at least once so duplicates are normal. The wallet service was simply not ready for them. The team added an **inbox**. Each incoming event id is now stored in a table in the same transaction that updates the balance. If the id is already there the event is skipped. Double cashback never happened again.

![Kafka sends event e77 to credit 50 rupees cashback and the wallet service inserts e77 into the inbox and adds 50 rupees in one transaction then when the same event arrives again after a retry the insert fails with a duplicate key so it is skipped and the balance changes only once](../images/inbox-pattern/overview.png)

*The inbox records each processed message so repeats are ignored*

This topic explains the **inbox pattern**. You will learn why consumers see duplicates and how an inbox table removes them safely. You will also learn the simple and the asynchronous forms of the pattern and how it pairs with the outbox. Finally you will see how to choose ids and clean up the table and when other techniques are enough.

---

## 1. Why Consumers See Duplicates

Brokers and relays choose at least once delivery because losing a message is usually worse than seeing it twice. Duplicates appear in many ways.

| Source | How a Duplicate Happens |
|---|---|
| Consumer crash | Work done but the ack or offset commit never sent |
| Visibility timeout | Processing took longer than the broker waited |
| Producer retry | The broker stored a message but the reply was lost so the producer sent it again |
| Outbox relay restart | A row was published but not marked sent |
| Rebalance | A partition moved to another consumer before offsets were committed |
| Manual replay | Someone re-sent messages to fix a bug |

The broker cannot fully prevent these. The consumer must decide whether a message is new or a repeat. The **Message Acknowledgments** and **Message Delivery Semantics** topics explain where duplicates come from.

> 💡 **Think of a Cheque Deposit Register**
> 
> A shop owner deposits cheques at the bank every evening. Sometimes a bank clerk unsure whether a cheque was entered might enter it again. To prevent double credit the bank records each cheque number as it is processed.
> 
> Before crediting a cheque the clerk checks the register. If the number is already there the cheque is set aside. The register and the credit are entered together so one never happens without the other.
> 
> **The inbox is that register of cheque numbers. Each message id is recorded once and a repeat is recognised instantly.**

---

## 2. How the Inbox Works

The idea is simple. Record the id of every processed message in the same database transaction as the business change.

![A message arrives and a transaction begins then if the message id is already in the inbox the service commits and acks and does nothing while if it is new the service inserts the id and applies the business change then commits and acks](../images/inbox-pattern/flow.png)

*Check the id and apply the change in one transaction*

1. Start a database transaction.
2. Insert the message id into the inbox table with a unique constraint.
3. If the insert fails because the id exists then the message was already processed. Commit and acknowledge.
4. If the insert succeeds then apply the business change.
5. Commit the transaction and then acknowledge the message.

Because the inbox row and the balance change commit together they always match. A crash before commit rolls back both so the message will be processed again correctly. A crash after commit but before the ack leads to a repeat that the inbox catches.

### 2.1 What Happens at Each Crash Point

| Crash Point | What Happens Next | Result |
|---|---|---|
| Before the transaction starts | Broker redelivers | Processed once on retry |
| After the insert but before commit | Database rolls back the id and the change | Processed once on retry |
| After commit but before the ack | Broker redelivers and the insert hits the unique key | Skipped safely |
| After the ack | Nothing more arrives | Done |

Every row ends with the change applied one time only. That is why the order of steps matters. Commit first and acknowledge second.

---

## 3. Designing the Inbox Table

A small table is enough.

| Column | Purpose |
|---|---|
| message_id | Primary key or unique key from the producer |
| consumer_name | Lets several handlers share one table |
| received_at | When it arrived |
| processed_at | When the business change committed |

Make the key **message_id plus consumer_name** if one service has several handlers for the same event. Each handler then records its own progress. A unique constraint does the real work. Checking with a SELECT first and inserting later leaves a gap where two workers can both see no row. The constraint closes that gap.

### 3.1 Where the Id Comes From

| Source | Quality |
|---|---|
| Event id from the outbox | Best because it is stable across retries |
| Broker message id | Fine if the producer never re-sends with a new id |
| Business key such as payment id plus event type | Good when no event id exists |
| Hash of the payload | Risky because two real events may look the same |

### 3.2 One Table or Many

Small systems keep one inbox table for the whole service. Very busy systems give each handler its own table so cleanup and indexes stay small. Either way the table lives in the same database as the data it protects.

The producer must set the id once and keep it for every retry. If each retry gets a new id the inbox cannot see the repeat. The **Transactional Outbox Pattern** topic shows how to generate stable ids at the source.

---

## 4. The Asynchronous Inbox

A second form stores incoming messages first and processes them later.

![The broker delivers to a receiver that stores the message in an inbox table and acks then the inbox row has status pending and a worker processes pending rows in order and marks them done on success while a failure adds one attempt and retries later until five attempts mark the row failed and alert the team](../images/inbox-pattern/async.png)

*Store first and process later for slow or ordered work*

- **Fast ack:** the broker sees the message acknowledged as soon as it is stored.
- **Own pace:** workers process pending rows when they can.
- **Retries in the database:** failed rows keep a status and attempt count.
- **Ordering:** workers can process rows per entity in sequence.

This suits slow processing and strict ordering per entity. It costs more storage and another worker loop. The simple form is enough for most cases.

---

## 5. Failures Inside the Handler

The inbox stops repeats. It does not decide what happens when the handler itself fails.

| Failure | What to Do |
|---|---|
| Temporary error such as a database timeout | Roll back and let the broker redeliver |
| Downstream service down | Retry with backoff before giving up |
| Bug in the handler code | Move the message to a dead letter queue after a few tries |
| Bad message that can never succeed | Mark it failed and alert the team |

A failed message must never be marked processed. If the transaction rolls back then the inbox row disappears too and the next attempt starts fresh. Poison messages should move to a dead letter queue so they do not block the rest of the stream.

### 5.1 Ordering With an Inbox

The inbox removes repeats but it does not reorder messages. If version 3 of an event arrives before version 2 the simple form applies them in arrival order. Store the last applied version for each entity next to the business data. Skip any event whose version is older. The **Message Ordering** topic covers this in detail.

---

## 6. Outbox and Inbox Together

The two patterns form a reliable path between services.

| Side | Pattern | Guarantees |
|---|---|---|
| Producer | Transactional outbox | Every committed change produces an event |
| Transport | Broker | At least once delivery |
| Consumer | Inbox | Each event changes data only once |

Together they give an effect that behaves like exactly once processing from one database to another. Neither side needs a distributed transaction. This combination is common in payments and ledgers and inventory systems.

---

## 7. Other Ways to Be Idempotent

An inbox is not always needed. Some operations are safe to repeat by nature.

| Technique | Example | Needs an Inbox? |
|---|---|---|
| Set to a value | Set order status to shipped | No |
| Upsert by key | Insert or update profile by user id | No |
| Version check | Apply only if the event version is newer | No |
| Add or subtract | Add ₹50 to a balance | Yes |
| Send an email or SMS | Notify the user | Yes or a provider key |
| Call an external API | Charge a card | Yes plus an idempotency key |

Use the inbox for changes that are not naturally safe to repeat such as adding money or sending messages. For external calls pass an idempotency key to the provider as well because the inbox only protects your own database. The **Idempotency** topic covers these techniques.

---

## 8. Cleaning Up

Inbox tables grow with every message. They do not need to keep ids forever.

- **Keep ids longer than any possible redelivery:** retention of the broker plus a margin.
- **Delete old rows on a schedule:** for example ids older than 14 days.
- **Partition by day:** drop old partitions cheaply.
- **Watch replays:** a replay of 30 days needs ids kept for 30 days or the replay will reapply them.

If old data must be replayed often then combine the inbox with a version check so very old events are ignored even after their ids are removed.

---

## 9. Performance

The inbox adds one insert per message. A unique index on a short id is fast. In practice it adds about 1 ms per message.

- **Batch inserts:** insert many ids at once when consuming in batches. The **Message Batching** topic explains bulk writes.
- **Keep ids short:** UUIDs stored as binary or 64 bit numbers keep the index small.
- **Use the same database:** the inbox must share the transaction with business data so it cannot live in Redis alone.

A Redis set can remove most duplicates cheaply as a first filter but it cannot guarantee correctness. Redis and the database do not commit together so a crash can leave them out of step. Keep the real check in the database.

---

## 10. A Worked Example

Here is the Thanjavur wallet after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 2 lakh cashback events a day.
> - **Duplicates:** about 0.5 percent arrive twice after restarts and rebalances. That is about 1,000 a day.
> - **Before:** two incidents caused about ₹1.3 lakh of double cashback.
> - **Inbox:** a table keyed by event id with a unique constraint.
> - **Transaction:** insert the id and update the balance together.
> - **Cost:** about 1 ms extra per event.
> - **Storage:** 2 lakh ids a day at about 50 bytes each is about 10 MB a day.
> - **Cleanup:** ids older than 14 days deleted nightly so the table stays near 140 MB.
> - **Result:** about 1,000 duplicates a day are skipped and no balance changes twice.

| Measure | No Inbox | Inbox |
|---|---|---|
| Duplicates applied | About 1,000 a day possible | None |
| Double cashback incidents | Two in a month | None |
| Extra latency | None | About 1 ms |
| Storage | None | About 140 MB |

---

## 11. Real World Examples

Many frameworks include inbox support.

| Example | Use |
|---|---|
| NServiceBus and MassTransit | Built in inbox and outbox for .NET services |
| Payment platforms | Record processed event ids before moving money |
| Debezium users | Pair CDC based outboxes with consumer inboxes |
| Eventuate Tram | Provides transactional messaging with duplicate detection |
| Stripe webhooks | Advise merchants to record event ids and skip repeats |

---

## 12. Common Mistakes

These mistakes let duplicates slip through.

- **Checking with SELECT then inserting:** two workers both see no row.
- **Inbox in a separate transaction:** the id and the change can disagree.
- **Inbox only in Redis:** no shared commit with the database.
- **New id on each retry:** repeats look like new messages.
- **Deleting ids too soon:** late redeliveries are applied again.
- **Acking before commit:** a crash loses the message.
- **Forgetting external side effects:** SMS and card charges need their own keys.

---

## 13. Questions Interviewers Ask

The inbox comes up whenever reliable consumption is discussed.

- **What is the inbox pattern?** Recording each processed message id with the business change so repeats are ignored.
- **Why are duplicates unavoidable?** Brokers deliver at least once to avoid losing messages.
- **Why use a unique constraint?** It closes the race between two workers.
- **Why must it share a transaction?** So the id and the change always match.
- **How does it relate to the outbox?** The outbox is the producer side and the inbox is the consumer side.
- **When is an inbox unnecessary?** When the change is naturally idempotent such as setting a value.
- **How long do you keep ids?** Longer than any possible redelivery or replay.
- **Is a Redis set enough?** No. It can filter but cannot guarantee correctness.

> **Golden Rule**
> 
> Expect every message to arrive twice. Record its id in the same transaction as the change and let a unique key turn the second arrival into a harmless no op.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | At least once means duplicates |
| Idea | Store processed ids with the change |
| Key | message_id with a unique constraint |
| Transaction | Same as the business change |
| Ack | After commit |
| Id source | Stable event id from the producer |
| Async form | Store then process later |
| Pair | Outbox on the producer side |
| Not needed | Naturally idempotent changes |
| External calls | Also send an idempotency key |
| Cleanup | Keep ids past retention and replays |
| Redis | Filter only and never the source of truth |
