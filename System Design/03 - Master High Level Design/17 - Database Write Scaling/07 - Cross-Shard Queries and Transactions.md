# Cross-Shard Queries and Transactions

*Master High Level Design › Database Write Scaling*

Source: https://algorithmxlr8.io/hld/cross-shard-queries-and-transactions

A wallet app in Varanasi lets people send money to friends. It has grown to 40 million users so the team splits the users table across 8 database shards by user ID. Each shard holds about 5 million wallets and handles its own share of traffic. Everything gets faster.

Then two problems appear. Asha on shard 1 sends ₹500 to Ravi on shard 5. The app debits Asha in one database and then the server crashes before crediting Ravi. Asha's money has left her wallet and never arrived anywhere. The same week the finance team asks for the top 10 balances across all users. The query that used to be one line now has to talk to 8 databases.

Before sharding one database transaction made the transfer safe and one query answered the question. After sharding neither was true any more.

![A query for the top 10 balances goes to a router that asks all 8 shards for their own top 10 then merges 80 rows and keeps the best 10](../images/cross-shard-queries-and-transactions/scatter-gather.png)

*A cross shard query fans out and merges the answers*

This topic explains **cross shard queries and transactions**. You will learn scatter gather and its traps and how to design so that most work stays on one shard. You will also learn two phase commit and sagas for changes that must span shards and how distributed SQL databases handle it for you.

---

## 1. What Are Cross Shard Operations?

Sharding splits data across several independent databases by a shard key. An operation is **single shard** when all the data it needs lives on one shard. It is **cross shard** when it needs data from two or more shards.

| Operation | Single Shard Example | Cross Shard Example |
|---|---|---|
| Read | Show Asha's wallet and history | Top 10 balances across all users |
| Write | Asha adds money from her bank | Asha sends money to Ravi on another shard |

> 💡 **Think of Bank Branches**
> 
> A bank keeps each customer's account at one branch. A deposit or withdrawal at your own branch is simple. The clerk updates one ledger.
> 
> Sending money to a customer at a branch in another city is harder. Two ledgers in two places must both change. If the phone line drops in the middle one branch may have recorded the transfer and the other not.
> 
> **Shards are those branches. Work inside one branch is easy. Work that spans branches needs a careful protocol.**

---

## 2. Why They Are Hard

A single database gives you transactions and joins for free. Across shards you lose both.

- **No shared transaction:** each shard commits on its own. Nothing ties a commit on shard 1 to a commit on shard 5.
- **Partial failure:** one shard can succeed while another fails or times out.
- **Network uncertainty:** a timeout does not tell you whether the other side committed.
- **Latency:** every extra shard adds round trips and the slowest shard sets the pace.
- **No cross shard joins:** the database cannot join rows that live in different databases.

---

## 3. Cross Shard Queries

The standard way to query across shards is **scatter gather**. A router sends the query to every shard that might hold matching data. Each shard answers for its own data. The router merges the answers.

### 3.1 Merging Correctly

| Query Type | What Each Shard Returns | How the Router Merges |
|---|---|---|
| Count or sum | Its own count or sum | Add them up |
| Average | Its sum and its count | Total sum divided by total count |
| Top 10 | Its own top 10 | Merge all and keep the best 10 |
| Page 3 of results with 10 per page | Its first 30 rows | Merge and take rows 21 to 30 |
| Distinct count | A HyperLogLog sketch or the full set | Combine sketches for an estimate |

Two traps catch people. Averaging the averages from each shard gives the wrong answer when shards have different row counts. Deep pagination gets expensive because page 100 needs each shard to return its first 1,000 rows. Prefer cursor based pagination that continues from the last seen value.

### 3.2 The Slowest Shard Wins

A scatter gather query is only as fast as its slowest shard. If each shard is slow 1% of the time a query that touches 50 shards hits at least one slow shard about 40% of the time. The **Latency Percentiles and Tail Latency** topic explains this effect. Fewer shards per query means steadier latency.

### 3.3 Joins Across Shards

When two tables are sharded by different keys the database cannot join them. The application joins them instead. It fetches rows from the first shard and collects the foreign IDs. Then it fetches the matching rows from the other shards in one batch per shard and stitches the results together in memory. Fetching one row at a time would recreate the problem described in the **N+1 Query Problem** topic.

### 3.4 Global Indexes

A query by a field other than the shard key such as finding a user by email has to ask every shard. A **global secondary index** removes that fan out. It is a separate table sharded by email that maps each email to the user ID and shard. Keeping it in sync is itself a cross shard write. Many systems update it asynchronously so it can lag by a moment. DynamoDB global secondary indexes work this way and Vitess offers lookup indexes for the same purpose.

---

## 4. Avoiding Cross Shard Work

The best cross shard operation is the one you never run. Most of the effort goes into design.

- **Choose the shard key from access patterns:** if most queries are about one customer shard every table by customer ID so a customer's orders and payments and addresses live together.
- **Replicate small reference tables:** tables such as currencies or product categories are copied to every shard so joins with them stay local.
- **Build global lookup tables:** a table that maps email to user ID and shard lets a login find the right shard in one step.
- **Send analytics elsewhere:** stream changes into a data warehouse or a search engine built for queries across everything. Reports never touch the shards.
- **Precompute global views:** keep a leaderboard table updated by events instead of computing it from all shards on demand.

Some cross shard writes are unavoidable. Money moving between two users on different shards is the classic example.

---

## 5. Two Phase Commit

Two phase commit or 2PC is the classic protocol for making several databases commit together or not at all. A **coordinator** runs it.

![The coordinator asks shard 1 to prepare a debit and shard 5 to prepare a credit and both reply ready with rows locked then the coordinator tells both to commit and if it dies after prepare both wait with locks held](../images/cross-shard-queries-and-transactions/two-phase.png)

*Two phase commit makes shards agree before anyone commits*

1. **Prepare:** the coordinator asks each shard to get ready. Each shard does the work and writes it durably but does not commit. It locks the rows and replies ready or abort.
2. **Decide:** if every shard said ready the coordinator records commit. If any said abort it records abort.
3. **Commit or abort:** the coordinator tells every shard the decision and each one finishes and releases its locks.

### 5.1 The Blocking Problem

After a shard says ready it has promised to commit if told to. It cannot change its mind. If the coordinator crashes at that moment the shard does not know the decision. It must keep the rows locked until the coordinator comes back. Other transactions that touch those rows wait too.

2PC also adds round trips and holds locks for the whole protocol. That is fine inside one data centre at moderate volume and painful at high volume or across regions. Databases expose it through the XA standard and through PREPARE TRANSACTION in PostgreSQL.

The coordinator must write its decision to durable storage before telling anyone. After a restart it reads that log and finishes every transaction it had decided. A variant called three phase commit tries to avoid blocking but it assumes network delays are bounded which real networks do not promise. It is rarely used in practice.

---

## 6. Sagas

A **saga** breaks a cross shard change into a sequence of local transactions. Each step commits on its own shard. If a later step fails earlier steps are undone by **compensating** transactions.

![Step 1 debits Asha 500 on shard 1 then step 2 credits Ravi 500 on shard 5 and if it works the transfer is complete otherwise a compensation refunds Asha on shard 1](../images/cross-shard-queries-and-transactions/saga.png)

*A saga undoes earlier steps when a later one fails*

1. Debit Asha ₹500 on shard 1 and record the transfer as pending.
2. Credit Ravi ₹500 on shard 5.
3. If the credit succeeds mark the transfer complete.
4. If the credit fails for good refund Asha ₹500 on shard 1 and mark the transfer failed.

### 6.1 Orchestration and Choreography

| Style | How It Works | Good For |
|---|---|---|
| Orchestration | A central saga service tells each step what to do and tracks progress | Clear flows that are easy to monitor |
| Choreography | Each step emits an event and the next step reacts to it | Simple flows with few steps |

### 6.2 What Sagas Give Up

Sagas are not isolated. Between step 1 and step 2 Asha's balance is lower and Ravi's has not risen yet. Anyone reading at that moment sees money in flight. Apps handle this by showing the transfer as pending and by refusing to let the pending amount be spent twice.

Compensations must be designed with care. Some actions cannot be undone such as an SMS already sent. Those steps go last or get a follow up action such as a correction message.

---

## 7. Making Sagas Reliable

A saga is only safe if every step eventually runs exactly once in effect even when servers crash.

- **Transactional outbox:** write the debit and an event saying credit Ravi in the same local transaction. A relay publishes the event later. The **Transactional Outbox Pattern** topic covers the pattern.
- **Idempotent steps:** give every transfer an ID. The credit step records that ID so a retried message cannot credit Ravi twice.
- **Retries with backoff:** temporary failures are retried before giving up and compensating.
- **A saga log:** store the state of every transfer so a recovery job can finish or compensate stuck ones.

### 7.1 Reconciliation

Even careful sagas can have bugs. Money systems add a reconciliation job as a safety net. Every night it checks that the sum of all wallet balances plus all pending transfers equals the total money deposited minus the total withdrawn. Any difference raises an alert with the transfer IDs involved. A small mismatch caught the next morning is far cheaper than one found by an auditor months later.

---

## 8. Let the Database Do It

Distributed SQL databases run cross shard transactions for you. They hide the shards behind one SQL endpoint.

| System | Approach |
|---|---|
| Google Spanner | Two phase commit across replicated groups with TrueTime timestamps |
| CockroachDB | Distributed transactions with a parallel commit protocol to cut latency |
| YugabyteDB | Distributed transactions inspired by Spanner |
| Citus for PostgreSQL | Two phase commit for writes that touch several worker nodes |
| Vitess for MySQL | An optional atomic mode but its guidance is to design so most transactions stay on one shard |

These systems are a great fit when cross shard transactions are common. They still pay for coordination with extra latency on those transactions. Good shard key choice remains just as important.

---

## 9. Choosing an Approach

Each approach trades simplicity against guarantees and speed.

| Approach | Atomic | Isolated | Latency | Best For |
|---|---|---|---|---|
| Redesign so work is single shard | Yes | Yes | Lowest | Most operations |
| Two phase commit | Yes | Yes while locks are held | Higher and can block | Few participants in one region |
| Saga | Eventually | No | Low per step | Long or cross service workflows |
| Distributed SQL | Yes | Yes | Higher for cross shard writes | Frequent cross shard transactions |

---

## 10. A Worked Example

The Varanasi app has 8 shards with users placed by a hash of user ID. It handles 1,000 transfers per second at peak. A local transaction takes about 5 ms and a round trip between app and shard takes about 1 ms.

> 💡 **Dry Run**
> 
> - **How many transfers cross shards:** with random placement the receiver is on a different shard 7 times out of 8. So about 875 of 1,000 transfers per second are cross shard.
> - **Before any protocol:** a crash between debit and credit loses money. Even a tiny crash rate means real losses at 875 transfers per second.
> - **With two phase commit:** two extra rounds of messages add a few milliseconds and rows stay locked through both rounds. A coordinator crash leaves locked wallets until it recovers.
> - **With a saga and an outbox:** the debit and a pending transfer event commit together on shard 1 in about 5 ms. A worker credits Ravi on shard 5 using the transfer ID so retries are safe.
> - **Failure case:** if Ravi's wallet is frozen the credit fails. The saga refunds Asha and marks the transfer failed within seconds.
> - **Top 10 balances:** each shard returns its top 10 in about 10 ms. The router merges 80 rows and the total takes as long as the slowest shard.
> - **Average balance:** each shard returns its sum and count. The router divides total sum by total count instead of averaging 8 averages.

| Need | Chosen Approach | Why |
|---|---|---|
| Transfers between users | Saga with outbox and idempotent credit | No blocking and safe retries |
| Wallet history for one user | Single shard query | Shard key is user ID |
| Finance reports | Data warehouse fed by change streams | Keeps heavy queries off the shards |
| Live leaderboard | Precomputed table updated by events | Avoids scatter gather on every view |

---

## 11. Common Mistakes

Cross shard bugs often stay hidden until a crash or a peak.

- **Writing to two shards with no protocol:** a crash in between leaves data half changed.
- **Averaging averages:** results are wrong when shards hold different numbers of rows.
- **Deep offset pagination across shards:** every shard returns huge result sets.
- **Running reports on production shards:** scatter gather queries compete with user traffic.
- **Sagas without idempotency:** a retried message credits money twice.
- **Compensations that cannot work:** a refund step that fails leaves money stuck forever.
- **Choosing a shard key without checking queries:** most requests end up crossing shards.

---

## 12. Questions Interviewers Ask

Cross shard questions follow almost any answer that mentions sharding. These answers cover the usual follow ups.

- **How do you query across shards?** Scatter gather. Send the query to every relevant shard and merge results carefully.
- **How do you compute an average across shards?** Collect sum and count from each shard and divide the totals.
- **How do you keep a transfer between shards atomic?** Two phase commit for strict atomicity or a saga with compensation and an outbox for availability.
- **What is the weakness of 2PC?** It blocks with locks held if the coordinator fails after prepare and it adds latency.
- **What do sagas give up?** Isolation. Intermediate states are visible so the app must show pending states.
- **How do you reduce cross shard work?** Pick a shard key that matches access patterns and replicate reference data and move analytics elsewhere.

> **Golden Rule**
> 
> Design so most work stays on one shard. When a change must span shards use a saga with idempotent steps or a database that runs distributed transactions for you.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Cross shard | Needs data from more than one shard |
| Scatter gather | Ask every shard and merge |
| Average | Sum and count from each shard |
| Top K | K from each shard then merge |
| Tail latency | Slowest shard sets the pace |
| Avoid it | Shard key from access patterns and reference tables everywhere |
| 2PC | Prepare then commit with a coordinator |
| 2PC weakness | Blocks with locks if the coordinator fails |
| Saga | Local steps with compensations |
| Saga safety | Outbox and idempotent steps and a saga log |
| Distributed SQL | Spanner and CockroachDB do it for you |
