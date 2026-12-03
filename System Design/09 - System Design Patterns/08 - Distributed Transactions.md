# Distributed Transactions

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Maintain consistency across multiple services using sagas, 2PC, or eventual consistency.

Source: https://algorithmxlr8.io/system-design/interview-pattern/distributed-transactions

## 1. What are Distributed Transactions?

**A distributed transaction is a piece of work that must update data in more than one place, all together or not at all.** One database makes this easy. Multiple services with their own databases make it one of the hardest problems in system design.

![Flowchart showing a single logical order-placement operation fanning out to the Order, Payment, and Inventory services, converging on a decision to commit all changes together or roll back everything.](images/distributed-transactions/1785234269043-380385092.png)

The classic example: placing an order touches the order service, the payment service, and the inventory service. If any step fails halfway, you must not end up with a charged card and no stock reserved.

> **One line definition:** keep multiple independent services consistent when one business action spans all of them, using 2PC, sagas, or the outbox pattern.

**The classic textbook version of this problem is a bank transfer:** moving money from account A to account B must debit one and credit the other together, or not at all.

- If only the debit happens, the money simply disappears.
- If only the credit happens, money is created out of nothing.
- When A and B are the same database, a local transaction solves this instantly. When they are different services, this is the entire problem this topic addresses.

---

## 2. Why It Is Hard: One Database vs Many

Inside a single database, transactions are a solved problem. BEGIN, make all your changes, COMMIT. The database guarantees all or nothing.

![Side-by-side flowchart comparing a single database, which gets an atomic BEGIN/COMMIT for free, against many databases, where each commits locally and no single global COMMIT covers them all.](images/distributed-transactions/1785234271188-605219087.png)

The moment the work spans two databases owned by two services, **there is no single COMMIT button anymore.** Each service commits locally, networks fail between calls, and services crash mid flow. Every technique in this topic is a different answer to that missing COMMIT button.

- **Partial failure:** step 2 of 4 fails, and steps 1 and 2 are already committed elsewhere.
- **No global lock:** nobody can freeze all services at once.
- **Retries cause duplicates:** a timeout does not tell you whether the work happened.

#### 2.1 The ambiguous timeout

The trickiest failure mode is not "the call failed," it is **"the call might have succeeded, and I cannot tell."**

- If you assume failure and retry, you might duplicate a side effect that actually completed.
- If you assume success and move on, you might skip work that never happened.
- **This single ambiguity is why idempotency (section 6) is not optional** in any distributed transaction design: it turns "not sure if it happened" into "safe either way."

---

## 3. Option 1: Two-Phase Commit (2PC)

The classic textbook answer. A **coordinator** asks every participant to prepare, and only if all say yes does it tell everyone to commit.

![Sequence diagram of two-phase commit: the coordinator sends Prepare to the Payment and Inventory services in phase one, then sends Commit to both only after receiving unanimous yes votes in phase two.](images/distributed-transactions/1785234272931-390949681.png)

#### 3.1 The two phases

1. **Prepare:** each participant does the work, locks the rows, and promises it CAN commit.
2. **Commit:** if every participant said yes, the coordinator orders all to commit. If anyone said no, all abort.

#### 3.2 Why modern systems avoid it

- **Blocking:** between prepare and commit, rows stay locked. If the coordinator crashes, participants wait, locked, possibly for a long time.
- **Slow:** two round trips to every participant, on every transaction.
- **Fragile at scale:** the coordinator is a single point of failure in the hottest path.
- **Use only when:** you control every participant tightly (for example inside one database cluster), flows are short, and strict atomicity is non negotiable.

#### 3.3 Three-Phase Commit: the attempted fix

Three-phase commit (3PC) adds an extra "pre-commit" phase specifically to reduce the blocking window, giving participants a way to time out and abort more safely instead of hanging indefinitely.

- In practice, 3PC is rarely used: it still cannot fully solve blocking during a network partition, and it adds another full round trip to every transaction.
- Most systems that considered 3PC ended up choosing sagas instead, which sidestep the blocking problem entirely rather than trying to shrink it.

> **Why this is worth knowing**
> 
> Interviewers sometimes ask "have you heard of 3PC" specifically to see if you understand it is a partial fix, not a full solution, this is a good one-line answer that shows depth without needing to implement it.

---

## 4. Option 2: The Saga Pattern

**The saga is the modern default for microservices.** Break the big transaction into a chain of local transactions, one per service. If a step fails, run **compensating actions** to undo the completed steps.

![Flowchart of a saga as a chain of local transactions (create order, charge payment, reserve stock); when reserving stock fails, compensating actions undo the completed steps in reverse order.](images/distributed-transactions/1785234274424-769761590.png)

- Each step is a normal, fast, local transaction in one service.
- Each step has a compensation: charge has refund, reserve has release, create has cancel.
- No locks are held across services, so nothing blocks.

> **The key mental shift**
> 
> A saga does not prevent intermediate states, it embraces them. For a few seconds the card is charged while stock is unknown. The system is eventually consistent, and the compensations guarantee it always converges to a correct final state: either fully done or fully undone.

#### 4.1 A concrete walkthrough with real steps

Take a real e-commerce checkout with four services: Order, Payment, Inventory, and Shipping. Here is exactly what a saga looks like end to end, including the unhappy path.

1. **Order service** creates the order in a PENDING state (local transaction).
2. **Payment service** charges the card (local transaction). Compensation: refund.
3. **Inventory service** reserves the stock (local transaction). Compensation: release reservation.
4. **Shipping service** schedules a pickup (local transaction). Compensation: cancel pickup.
5. If shipping fails: release inventory, refund payment, mark order CANCELLED, in that exact reverse order.

> **Why compensations run in reverse order**
> 
> Undo the most recently completed step first. This mirrors how you would manually unwind a mistake: the last thing you did is the first thing you take back, because later steps may depend on earlier ones having happened.

---

## 5. Choreography vs Orchestration

Sagas come in two flavours, and interviewers love asking the difference.

![Flowchart comparing choreography, where services react to each other's events with no central controller, against orchestration, where a single orchestrator directs the order, payment, and inventory services.](images/distributed-transactions/1785234275853-356966135.png)

- **Choreography:** no central brain. Each service listens for events and emits its own: OrderCreated makes Payment charge, PaymentDone makes Inventory reserve. Simple flows stay simple, but long flows become invisible spaghetti.
- **Orchestration:** a saga orchestrator explicitly calls each step and each compensation. One place to see, debug, and change the flow. Slightly more infrastructure, much easier at 4 or more steps.

> **Rule of thumb:** choreography for 2 to 3 steps, orchestration for anything longer or anything with complex compensation logic.

#### 5.1 A concrete choreography example

Consider a 3-step choreography: OrderCreated triggers Payment, PaymentCompleted triggers Inventory, InventoryReserved triggers Shipping. Each service only needs to know one event to listen for and one event to emit.

- Adding a new step (say, fraud check between order and payment) means one new service subscribing to OrderCreated, with zero changes to Order, Payment, or Inventory.
- The cost appears when you need to answer "where is order 4021 right now?" There is no single place to look, you must trace events across every service log.

> **Debugging choreography in production**
> 
> Most teams solve the visibility problem with distributed tracing (a trace id attached to every event in the chain) so a single query can reconstruct the full path an order took, even though no single service orchestrated it.

---

## 6. The Outbox Pattern: Reliable Events

Sagas run on events, which creates a hidden trap: **how do you update your database AND publish an event, atomically?** If you save the order but crash before publishing OrderCreated, the saga never starts.

![Sequence diagram of the outbox pattern: the service writes the order and an outbox row in one local transaction, then a separate relay process polls the outbox and publishes the event to the message broker.](images/distributed-transactions/1785234277388-18393946.png)

1. In one local transaction, save the order AND insert the event into an **outbox table** in the same database.
2. A relay process reads the outbox and publishes each event to the queue, marking it sent.
3. If the relay crashes it re-reads and re-publishes, so events may arrive twice.
4. Therefore every consumer must be **idempotent**: processing the same event twice has no extra effect.

```sql
-- one atomic local transaction
BEGIN;
INSERT INTO orders (id, user_id, total) VALUES (101, 7, 499);
INSERT INTO outbox (event_type, payload)
       VALUES ('OrderCreated', '{"orderId": 101}');
COMMIT;
-- the relay publishes from outbox afterwards, at least once
```

> **Idempotency in one line**
> 
> Give every event and every request a unique id, and have consumers record processed ids. Seen it before? Skip it. This single habit makes retries and at least once delivery safe everywhere.

#### 6.1 The advanced alternative: Change Data Capture (CDC)

Polling an outbox table works well, but there is a more elegant variant used at larger scale: **read directly from the database write-ahead log instead of a dedicated table.**

- Tools like Debezium tail the database replication log (the same log used for replica sync) and turn every row change into an event automatically.
- This removes the need for a separate outbox table and a polling relay entirely, the database own durability guarantees do the work.
- **Tradeoff:** more moving infrastructure (a CDC connector, Kafka Connect) versus the outbox table simple polling relay. Use CDC once you are already running Kafka at scale; use a plain outbox table for a simpler first version.

#### 6.2 Ordering guarantees

One detail that trips people up: **most queues only guarantee order within a single partition or single key**, not globally. If two events for the same order must be processed in order, they must be published with the same partition key (like the order id), so they always land in the same partition and are consumed in sequence.

---

## 7. Choosing Between Them

- **Can it fit in one database?** Then use a plain local transaction. This is the most underrated answer in interviews.
- **Multiple services, event driven flow?** Saga, with the outbox pattern making event publishing reliable.
- **Short flow, tightly controlled participants, strict atomicity?** 2PC, accepting the blocking risk.

One more dimension worth naming explicitly: **read-only queries across services rarely need any of this.** If a request only reads data from multiple services and does not write to any of them, you do not need 2PC, sagas, or an outbox at all, just query each service (or an API composition / BFF layer) and merge the results. Distributed transactions are specifically a write-side problem.

---

## 8. Design Rules That Make Sagas Work

1. **Order steps by risk:** put the hardest to compensate step LAST. Reserve stock before charging money, because releasing stock is easier than refunding.
2. **Make every step idempotent:** retries must be safe, because timeouts are ambiguous.
3. **Make compensations that cannot fail permanently:** retry them forever from a queue, and alert a human if they keep failing.
4. **Store saga state:** the orchestrator persists where each saga is, so a crash resumes instead of losing track.
5. **Show pending states honestly:** the UI says "confirming your order" during the intermediate seconds, not "done".

#### 8.1 Real systems that use this pattern

You rarely hand-roll a saga orchestrator from scratch in a mature system. **Purpose-built workflow engines exist specifically for this:** AWS Step Functions, Temporal, and Camunda all provide durable saga state, automatic retries, and built-in observability out of the box.

- **AWS Step Functions:** a visual state machine defines each step and its compensation, AWS manages durability and retries.
- **Temporal:** write sagas as ordinary code; the framework handles crash recovery, retries, and timers transparently.
- **Rolling your own:** reasonable for 2 to 3 step sagas; reach for a workflow engine once you have many sagas or many steps, so you are not rebuilding a workflow engine badly, one bug fix at a time.

---

## 9. When a Region of This Fails: What Can Go Wrong

![Sequence diagram of a saga failing partway through: order creation and payment succeed but inventory reservation fails, triggering the orchestrator to run compensating actions on payment and order in reverse order.](images/distributed-transactions/1785234278964-31371277.png)

- **Compensation fails:** refund API is down. Answer: retry from a durable queue; compensations must eventually succeed.
- **Saga step times out:** unknown if it happened. Answer: idempotent retry, or a status check endpoint.
- **Duplicate events:** at least once delivery. Answer: consumer side idempotency keys.
- **Orchestrator crashes:** answer: saga state is persisted; a new instance picks up mid flow.

#### 9.1 Observability: watching sagas in production

A saga that fails silently is a customer complaint waiting to happen. **Production saga systems are built with observability from day one, not bolted on after an incident.**

- **Persist saga state explicitly:** every saga instance has a row showing which step it is on and its status.
- **Dashboard by state:** how many sagas are running, completed, stuck, or failed right now.
- **Alert on stuck sagas:** if a saga has not advanced in N minutes, page someone, do not wait for a customer to notice.

#### 9.2 Recovering the orchestrator itself

**The orchestrator itself must be crash-resilient.** Every completed step is written to a durable saga log before moving on, so if the orchestrator process dies mid-flow, a new instance reads the log and resumes from the last completed step, instead of starting over or losing track entirely.

---

## 10. When to Use What

![Decision flowchart for choosing a distributed transaction strategy: stay in one database when possible, use two-phase commit when strict atomicity across a few services is required, and use the saga pattern for flows that can tolerate eventual consistency.](images/distributed-transactions/1785234280574-896927346.png)

> **The ladder:** keep the transaction in one database if you possibly can. Add the outbox when services must react to changes. Use sagas when a business flow spans services. Reach for 2PC only inside tightly controlled infrastructure.

#### 10.1 A quick self-check before reaching for sagas

- Can this actually just be one database transaction? Then stop here, you do not need any of this.
- Is the flow read-only across services? Then you need query composition, not a saga.
- Are there more than 5 steps, or steps owned by different teams? Favor a workflow engine (Temporal, Step Functions) over hand-rolled orchestration.
- Is every step idempotent yet? If not, fix that before writing a single line of saga code, since retries will happen regardless of what you build.

---

## 11. How to Answer This in an Interview

1. Name the problem: one business action, many services, no global commit.
2. Say the underrated answer first: if it fits in one database, use a local transaction.
3. Explain 2PC in two sentences and why it blocks, so you can reject it credibly.
4. Present the saga: local steps plus compensations, choreography vs orchestration.
5. Add the outbox for atomic save plus publish, and idempotent consumers for retries.
6. Close with the risk ordering rule: hardest to compensate step goes last.

Distributed transactions are ultimately a tradeoff between consistency, availability, and complexity. There is no single right answer, only the right answer for your specific consistency requirements and failure tolerance.

- Start simple: single database transaction beats any distributed pattern
- Add the outbox pattern the moment you need reliable events out of a service
- Reach for sagas once a business flow genuinely spans multiple services
- Reserve 2PC for tightly controlled infrastructure where blocking is acceptable

## 12. Key Takeaways

- Distributed transactions exist because there is no COMMIT across services.
- 2PC gives real atomicity but blocks on coordinator failure; use rarely.
- Sagas are the default: local transactions forward, compensations backward.
- Choreography for short flows, orchestration for long ones.
- The outbox pattern makes save plus publish atomic; relays deliver at least once.
- Idempotency everywhere makes retries and duplicates harmless.
- Order saga steps so the hardest to undo happens last.
- The best distributed transaction is the one you avoided by keeping data together.
