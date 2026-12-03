# Transactional Outbox Pattern

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/transactional-outbox

A microfinance company in Aizawl gives small loans to women's self help groups across Mizoram. When a loan officer approves a loan the loan service saves it in PostgreSQL and then publishes a loan approved event to Kafka. The accounting service reads that event to set up repayment schedules. The notification service sends the borrower an SMS.

Every few weeks a borrower called to ask why no repayment schedule existed for an approved loan. The team found a pattern. The loan service saved the loan and then crashed or lost its Kafka connection before publishing. The database said approved but nobody else knew. Sometimes the opposite happened. The event went out but the database transaction then failed and rolled back. Accounting created a schedule for a loan that did not exist.

This is the **dual write problem**. A service cannot update a database and a broker together as one unit. The team fixed it with the **transactional outbox**. The loan service now writes the loan and the event into the same database in one transaction. A separate relay reads new events from that outbox table and publishes them to Kafka. Either both the loan and its event exist or neither does. Missing schedules stopped completely.

![The loan service writes to the loans table and the outbox table in one transaction then a relay reads new outbox rows and publishes them to a Kafka topic named loan-events which notifications and accounting consume](../images/transactional-outbox/overview.png)

*The outbox turns two writes into one local transaction*

This topic explains the **transactional outbox pattern**. You will learn why writing to a database and a broker separately is unsafe and how the outbox fixes it. You will also learn the two ways to build the relay and how to design the outbox table. Finally you will see how to handle ordering and duplicates and cleanup.

---

## 1. The Dual Write Problem

Many services need to change their own data and tell other services about it. The obvious code does two steps. Save to the database and then send to the broker. Each step can succeed or fail on its own.

![The loan service commits loan 3301 approved to the database which confirms and then the service crashes so the loan approved event is never sent to Kafka and accounting never hears about loan 3301](../images/transactional-outbox/dualwrite.png)

*A crash between two writes leaves systems out of step*

| Order | Failure | Result |
|---|---|---|
| Database then broker | Crash before publishing | Data changed and nobody is told |
| Database then broker | Broker is down | Same as above unless retried |
| Broker then database | Database commit fails | Event announces a change that never happened |
| Both in a loop with retries | Partial failures | Duplicates or gaps |

Distributed transactions using two phase commit could in theory cover both. Most modern brokers do not support them and they add latency and fragile locks across systems. The outbox avoids the need entirely. The **Database per Service** topic introduces this problem in the wider context of microservices.

> 💡 **Think of a Bank Passbook Entry**
> 
> When a clerk records a deposit they write it in the ledger and also in a slip that goes to head office. If the clerk writes the ledger and then forgets the slip head office never learns of the deposit.
> 
> A careful bank prints the head office slip from the ledger itself at the end of the day. Every ledger line produces a slip and nothing else does. The slip cannot exist without the ledger entry and the entry always produces a slip.
> 
> **The outbox table is that end of day printout. Events are produced from what was actually committed.**

---

## 2. How the Outbox Works

The pattern has two parts.

1. **Write:** in the same database transaction as the business change insert a row into an outbox table describing the event.
2. **Relay:** a separate process reads unsent outbox rows and publishes them to the broker. After the broker confirms it marks the rows as sent.

Because the business row and the outbox row commit together the database guarantees they match. If the transaction rolls back there is no event. If it commits the event is stored durably and will eventually be published even if the service crashes immediately after.

---

## 3. Designing the Outbox Table

A simple table works well.

| Column | Purpose | Example |
|---|---|---|
| id | Unique event id used by consumers to remove repeats | A UUID |
| aggregate_type | Kind of entity | loan |
| aggregate_id | Which entity and the partition key | 3301 |
| event_type | What happened | LoanApproved |
| payload | Event data as JSON | Amount and group and schedule |
| created_at | When it was written | 2026-10-31 11:04 |
| sent_at | When the relay published it or empty | Empty until sent |

- **Index unsent rows:** the relay must find them fast.
- **Keep the payload complete:** consumers should not need to call back for details.
- **Use the aggregate id as the message key:** events for one loan stay in order.
- **Never update payloads:** outbox rows are facts.

---

## 4. Building the Relay

There are two main ways to move rows from the outbox to the broker.

![The outbox table feeds either a polling relay that selects unsent rows or a CDC relay where Debezium reads the write ahead log and both publish to the broker](../images/transactional-outbox/relay.png)

*Polling and CDC are the two common relay designs*

### 4.1 Polling Relay

A small process queries the outbox every second or so for rows with no sent time. It publishes them in order and then sets the sent time. With several relay instances use SELECT FOR UPDATE SKIP LOCKED so they do not pick the same rows.

| Strengths | Limits |
|---|---|
| Simple to build and understand | Adds query load on the database |
| Works with any database | Latency equals the poll interval |
| Easy to retry | Ordering needs care with several relays |

### 4.2 Change Data Capture Relay

A CDC tool reads the database's own change log and publishes each new outbox row. **Debezium** reads the PostgreSQL write ahead log or the MySQL binlog and has a ready made outbox event router.

| Strengths | Limits |
|---|---|
| No polling queries | More moving parts such as Kafka Connect |
| Low latency in milliseconds | Needs access to the database log |
| Follows commit order exactly | Operating it takes skill |

With CDC the outbox rows can even be deleted right after insert. The log still holds the change and Debezium publishes it. This keeps the table tiny. The **Change Data Capture** topic explains log based capture.

---

## 5. Delivery Guarantees

The outbox gives **at least once** delivery. A relay may publish a row and crash before marking it sent. On restart it publishes the row again.

- **Consumers must remove repeats:** use the outbox id as an idempotency key.
- **The Inbox Pattern** stores processed ids on the consumer side. The **Inbox Pattern** topic covers it.
- **Producer idempotence** in Kafka removes duplicates caused by network retries but not by relay restarts.

Exactly once from database to consumer is not possible without consumer cooperation. The outbox plus an idempotent consumer gives the same practical result. The **Message Delivery Semantics** topic explains why.

---

## 6. Ordering

Events for one entity should arrive in the order they happened.

- **Publish in commit order:** CDC does this naturally. A polling relay should sort by a sequence column.
- **Key by aggregate id:** all events for loan 3301 land in one partition.
- **Avoid parallel relays per key:** two relays sending events for one loan can swap their order.
- **Include a version:** consumers can ignore older events. The **Message Ordering** topic explains version checks.

Sorting by created_at alone can mislead because two transactions may commit in a different order than they started. A database sequence or the log position is safer.

---

## 7. Cleaning Up

An outbox that is never cleaned grows forever and slows the relay.

| Approach | How It Works |
|---|---|
| Delete after send | The relay deletes rows once published |
| Scheduled purge | A job deletes sent rows older than a few days |
| Partitioned table | Drop old daily partitions |
| CDC with immediate delete | Insert and delete in the same transaction and let CDC publish from the log |

Keeping sent rows for a few days helps debugging because you can see exactly what was published. Watch the count of unsent rows. A growing number means the relay is stuck.

---

## 8. Related Patterns

The outbox sits among several patterns that solve similar problems.

| Pattern | How It Relates |
|---|---|
| Inbox pattern | The receiving side twin that removes duplicates |
| Change data capture | Can publish all table changes or just the outbox |
| Event sourcing | The event log is the source of truth so there is no dual write |
| Saga | Each step uses the outbox to publish its result reliably |
| Listen to yourself | The service publishes first and updates its own data when it consumes the event |

Listen to yourself avoids the outbox table but makes the service wait for its own event and complicates reads. Event sourcing removes the problem but is a much bigger design change. For most services the outbox is the simplest reliable choice. The **Event Sourcing** topic compares the approaches.

---

## 9. Testing and Operating the Outbox

The outbox is small but it sits on the critical path of every event. Treat it as production infrastructure.

- **Crash test:** kill the service right after commit and confirm the event still arrives.
- **Rollback test:** force a transaction to fail and confirm no event is published.
- **Relay restart test:** stop the relay mid batch and confirm consumers handle the repeats.
- **Lag metric:** the age of the oldest unsent row is the single best health signal.
- **Throughput metric:** rows published per second should match rows written.

### 9.1 Many Services and One Pattern

Each service keeps its own outbox table in its own database. Do not share one outbox across services because that couples their databases again. A shared library or framework can give every service the same table shape and the same relay code. Debezium can run one connector per service database and route every outbox to the right topic by aggregate type.

---

## 10. A Worked Example

Here is the Aizawl system after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 3,000 loan events a day across approvals and repayments.
> - **Before:** about 1 in 2,000 events lost or sent for rolled back changes. That is about 1 or 2 bad cases a day.
> - **Write path:** the outbox insert adds about 1 ms to each loan transaction.
> - **Relay:** Debezium reads the PostgreSQL WAL and publishes within about 200 ms.
> - **Duplicates:** about 5 a day after Kafka Connect restarts. Accounting skips them using the event id.
> - **Ordering:** events keyed by loan id so approval always comes before the first repayment.
> - **Cleanup:** sent rows older than 3 days are deleted nightly. The table stays near 10,000 rows.
> - **Alert:** unsent rows older than 1 minute page the on call engineer.
> - **Result:** no missing schedules and no schedules for loans that do not exist.

| Measure | Dual Write | Transactional Outbox |
|---|---|---|
| Lost events | About 1 or 2 a day | None |
| Events for rolled back changes | Occasional | None |
| Extra write latency | None | About 1 ms |
| Duplicates | Rare | Handled by consumers |
| New components | None | Relay or CDC connector |

---

## 11. Real World Examples

The outbox is a standard building block.

| Example | Use |
|---|---|
| Debezium | Ships an outbox event router for Kafka Connect |
| Many microservice platforms | Use the outbox for order and payment events |
| MassTransit and NServiceBus | .NET libraries with built in outbox support |
| Spring Modulith | Event publication registry acts as an outbox |
| Chris Richardson's patterns | Documents the transactional outbox as a core microservices pattern |

---

## 12. Common Mistakes

These mistakes undo the guarantee.

- **Publishing directly and also writing the outbox:** duplicates and confusion.
- **Writing the outbox in a separate transaction:** the two writes drift apart again.
- **Consumers that cannot handle repeats:** at least once delivery causes double actions.
- **Never cleaning the table:** the relay slows down.
- **Sorting by timestamp only:** commit order can differ.
- **Thin payloads:** consumers call back and the outbox loses its point.
- **No alert on unsent rows:** a stuck relay goes unnoticed.

---

## 13. Questions Interviewers Ask

The outbox appears in most microservices and event driven designs.

- **What goes wrong with dual writes?** Writing to a database and a broker separately can leave them out of step.
- **How does the outbox solve it?** The event is written in the same transaction as the data and a relay publishes it later.
- **What are the relay options?** A polling process or change data capture such as Debezium.
- **What delivery guarantee does it give?** At least once so consumers must be idempotent.
- **How do you keep order?** Publish in commit order and key by aggregate id.
- **Why not two phase commit?** Brokers rarely support it and it is slow and fragile.
- **How do you stop the table growing?** Delete or purge sent rows or use partitions.
- **What is its twin on the consumer side?** The inbox pattern.

> **Golden Rule**
> 
> Never write to a database and a broker as two separate steps. Commit the event with the data and let a relay deliver it and let consumers ignore repeats.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | Dual writes drift apart |
| Idea | Event in the same transaction as data |
| Outbox table | id and aggregate and type and payload |
| Relay | Polling or CDC |
| Polling | SKIP LOCKED with several relays |
| CDC | Debezium reads the WAL |
| Guarantee | At least once |
| Consumers | Remove repeats by event id |
| Order | Commit order and aggregate key |
| Cleanup | Delete or purge sent rows |
| Alert | Unsent rows growing |
| Twin | Inbox pattern |
