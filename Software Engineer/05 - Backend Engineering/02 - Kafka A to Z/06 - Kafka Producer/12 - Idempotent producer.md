# Idempotent producer

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-idempotent-producer

An idempotent producer is a producer that can safely resend the same batch without ever causing a duplicate on the broker. What is an idempotent producer in plain terms. It is a producer that turns a retry into a truly harmless action instead of a risky one.

Producer retries already showed how a retry can reorder or duplicate a batch without this feature enabled. This topic finally opens up the exact mechanism that fixes both problems at once.

The idea sounds complex from the name alone but the actual mechanism rests on just two simple pieces of information attached to every batch a producer sends.

---

## 1. The Two Pieces Behind Idempotence

Every idempotent producer carries a producer ID and a sequence number. Together these two values let a broker tell a genuine new batch apart from a retried copy of one it already stored.

![A producer receiving a unique PID once during initialization. Every batch sent to a given partition then carries a sequence number that increases by one each time. The broker tracks the last sequence number seen for each PID on each partition](../images/kafka-a-to-z-idempotent-producer/1789194469540-955051294.png)

*This is the entire mechanism in one picture. A PID identifies the producer session and a sequence number identifies the batch's position within that session for one specific partition.*

The PID is assigned once when the producer initializes and stays fixed for the life of that producer instance. It has nothing to do with any application level identifier and exists purely for this internal bookkeeping.

The sequence number starts at zero for a given partition and increases by exactly one for every batch that partition receives from that producer. The broker remembers the last sequence number it accepted for each PID and partition pair.

---

## 2. How The Broker Detects A Duplicate

Armed with these two values a broker can now make a simple comparison every time a batch arrives. It decides in one step whether it has already seen this exact batch before.

![A retried batch arriving with the same PID and sequence number as one already seen gets silently discarded and the broker returns the original success response instead. A batch with the next expected sequence number gets appended and stored normally](../images/kafka-a-to-z-idempotent-producer/1789194469813-803220048.png)

*This single check is what makes a retry safe. A duplicate is recognized and thrown away rather than stored a second time on the log.*

If the incoming sequence number matches one the broker already recorded for that PID and partition it recognizes the batch as a retry of something already stored. It discards the duplicate silently and simply returns the same success response the original attempt would have received.

If the incoming sequence number is exactly the next one expected the broker treats it as a genuinely new batch. It appends the batch normally and updates its record of the last sequence number seen.

> **The application layer never sees this exchange happen**
> 
> Duplicate detection happens entirely inside the client and broker. Application code calling send() has no visibility into whether a given attempt was a first try or a retry that got silently deduplicated on arrival.

---

## 3. What Enabling Idempotence Actually Changes

Turning on enable.idempotence does more than flip a single flag. It forces several related settings into the specific values the guarantee actually depends on.

![enable.idempotence set to true forcing acks to all forcing retries above zero and allowing max.in.flight.requests.per.connection up to five](../images/kafka-a-to-z-idempotent-producer/1789194469900-931615334.png)

*Each forced setting exists for a real reason. Removing any one of them would quietly break the exact guarantee idempotence is supposed to provide.*

acks gets forced to all since the broker can only track sequence numbers reliably if every acknowledged write is confirmed by every in sync replica rather than just the partition leader alone.

retries gets forced above zero since idempotence exists specifically to make retries safe. A producer with retries disabled would gain none of the actual benefit idempotence provides.

max.in.flight.requests.per.connection is allowed up to five with idempotence enabled. This is a notable relaxation from the strict value of one that Producer retries described as necessary to prevent reordering without idempotence.

---

## 4. Where The Guarantee Actually Applies

Idempotence is powerful but its guarantee has clear boundaries worth knowing precisely rather than assuming it protects everything a producer might ever do.

![Idempotence guaranteeing exactly once delivery within a single partition during a single producer session. It does not guarantee anything across multiple partitions or across a producer restart without transactions involved](../images/kafka-a-to-z-idempotent-producer/1789194469957-670361821.png)

*Knowing exactly where this line sits prevents a team from assuming a stronger guarantee than idempotence alone actually provides.*

The guarantee holds for a single partition during a single continuous producer session. Every sequence number check described earlier only ever compares against the same PID and partition pair.

The guarantee does not extend across multiple partitions on its own. A record duplicated by an application level bug and sent to two different partitions would still result in two separate stored copies since each partition tracks its own independent sequence.

The guarantee also does not survive a producer restart on its own. A fresh producer instance receives a brand new PID during initialization. The broker then treats it as a completely new session with no memory of the previous one's sequence numbers.

---

## 5. Idempotence Versus Full Transactions

Kafka offers a stronger guarantee called transactions for cases where idempotence's single partition single session scope is not enough.

![The idempotent producer providing exactly once delivery per partition per session compared to the transactional producer providing exactly once delivery across multiple partitions and topics together](../images/kafka-a-to-z-idempotent-producer/1789194470009-286056882.png)

*Idempotence is the foundation transactions build on top of rather than a separate competing feature. Every transactional producer is also an idempotent producer underneath.*

A workload writing to just one partition per logical unit of work is usually well served by idempotence alone without needing the added complexity transactions bring.

A workload needing atomic writes across several partitions or topics together needs the full transactional producer covered later in this course. A stream processing application reading from one topic and writing to several others as one unit is a good example of this need.

This distinction is worth remembering specifically so the transactions module later does not feel like it is repeating this topic. Idempotence solves duplication within one partition. Transactions solve atomicity across many.

---

## 6. Idempotence After A Broker Failover

A partition leader failing over to a new broker does not disturb the idempotence guarantee. The new leader inherits the exact sequence tracking state the old leader held for that partition.

This works because sequence tracking is stored as part of the partition's own replicated data rather than living only in the memory of whichever broker currently leads it. Every in sync replica carries the same tracked state.

This replicated tracking is the same underlying replication mechanism the earlier replication topics in this course already covered applied here specifically to idempotence bookkeeping rather than to the records themselves.

A producer sending a retry right after a leader failover still gets correctly deduplicated by the new leader exactly as the old leader would have handled it. No special recovery step is needed on the producer side for this case.

> 💡 **Why does moving from acks=1 to acks=all matter so much for correctness here**
> 
> With acks=1 a leader could acknowledge a write and then fail before replicating it. That would silently lose an already acknowledged batch. Idempotence's sequence tracking depends on every acknowledged write genuinely surviving a leader change. Forcing acks=all closes exactly this gap so the guarantee actually holds through a real failover.

---

## 7. Idempotence And Batching Together

Producer batching already explained that a batch is the actual unit sent over the network. Idempotence tracks sequence numbers at the level of individual records within that batch rather than the batch as a single opaque unit.

Each record inside a batch receives its own sequence number even though the whole batch travels and gets acknowledged together as one request. This lets the broker detect a duplicate even if only part of a batch needed to be retried.

This precise interaction is exactly what Producer batching flagged earlier as a topic worth revisiting here. There is no real tension between the two features. They combine cleanly without either one weakening the other.

A batch that only partially fails at the broker still resolves correctly under this per record tracking. Any record already accepted keeps its stored copy while only the records that genuinely need a retry get resent and rechecked individually.

---

## 8. Idempotence And Producer Metrics

Producer retries already introduced record-retry-rate as a way to watch retry activity over time. Idempotence adds one more useful signal worth watching alongside it.

A producer exposes counts that reflect how many sends were completed without needing a retry versus how many needed one. A healthy idempotent producer typically shows most retries succeeding cleanly on their very next attempt rather than needing several attempts in a row.

Watching this alongside record-retry-rate during an incident helps confirm that idempotence is actually doing its job. Retries keep happening as expected but no duplicate records show up anywhere downstream.

This confirmation step matters more than it might first seem since a silent misconfiguration in enable.idempotence would otherwise only surface much later as a hard to trace duplicate record deep in some downstream system.

---

## 9. Idempotence Across A Multi Producer Application

A larger application often runs several producer instances at once. This is the same pattern the KafkaProducer topic already covered for isolating different streams.

Each instance receives its own independent PID during initialization. Idempotence guarantees hold separately within each instance's own session rather than being shared across instances running side by side in the same application.

This means enabling idempotence on one instance has no effect on another instance running alongside it. Each one needs enable.idempotence set explicitly if every producer in the application should carry the same guarantee.

A team auditing an application for idempotence coverage should check every producer instance individually rather than assuming one correctly configured instance means the whole application is protected.

---

## 10. A Worked Example Enabling Idempotence Safely

The same order update event producer running throughout this module decides to finally enable idempotence after the earlier Producer retries topic exposed a real duplicate risk during a cluster instability event.

The team sets enable.idempotence to true and observes acks automatically move to all and max.in.flight.requests.per.connection get raised from its previous strict value of one up to five for better throughput.

Running the same instability scenario again shows retries happening exactly as before but this time producing zero duplicate order events on the receiving side. The team confirms this by checking for repeated order identifiers downstream.

The team notes the producer session boundary explicitly in their runbook so a future engineer understands that a full producer restart during an incident still resets the idempotence guarantee even though ordinary retries within one running session remain fully protected.

---

## 11. Common Idempotent Producer Mistakes

- Assuming idempotence protects against duplicates created by application level bugs like calling send() twice for the same logical event
- Assuming the guarantee survives a producer restart without realizing a new PID resets the broker's tracked sequence entirely
- Enabling idempotence but never verifying that acks and max.in.flight.requests.per.connection actually landed on their forced values in a specific client version
- Reaching for full transactions when a single partition idempotent producer would have solved the actual problem with far less added complexity

Every one of these traces back to misunderstanding exactly where the PID and sequence number mechanism's protection starts and stops.

Reviewing this list before enabling idempotence on an existing producer helps set the right expectation about what actually changes and what still needs separate handling.

A short written note in a team's own runbook covering these exact boundaries tends to prevent far more confusion later than relying on everyone remembering the details from this topic months afterward.

This closes out the producer side of the course. Everything from here forward in the next module shifts focus to how a consumer reads records back out of Kafka.

---

## 12. Quick Answers To The First Questions

#### 1. Is idempotence enabled by default on a new producer

It depends on the client version. Many recent client versions default enable.idempotence to true already so checking the actual effective configuration on startup is worth doing rather than assuming either way.

#### 2. Does idempotence add meaningful overhead to a producer

The overhead is small. Tracking a PID and an incrementing sequence number per partition costs very little compared to the network and disk work already happening for every batch regardless.

#### 3. Can idempotence be combined with every compression algorithm

Yes. The compression topic already covered that compression applies once per whole batch. Sequence numbers are tracked per record within that batch so the two features operate independently with no conflict at all.

#### 4. Does an idempotent producer still need a callback to detect failures

Yes. Idempotence prevents duplicates from a successful retry. It does not turn a genuine non retriable failure into a success so Callback's onCompletion still matters for catching those real failures.

#### 5. Does idempotence guarantee ordering across a producer restart

No. Message ordering guarantees from idempotence apply only within one continuous session tied to a single PID. A restart begins a fresh session with no ordering relationship to records sent before it.

#### 6. Is there any reason not to enable idempotence on a producer

Very few. The forced settings mainly trade a small amount of flexibility for real safety so most teams enable it by default unless a very specific legacy configuration depends on the older unsafe behavior.

#### 7. Does the broker need any special configuration to support idempotent producers

No separate broker side flag is needed for basic idempotence. The PID and sequence number tracking is handled automatically once a producer connects using enable.idempotence.

#### 8. How does this topic's PID relate to the transactional id used in transactions

A transactional id is a separate application supplied identifier that lets a producer recover its exact PID after a restart specifically for transactional use. Idempotence alone without transactions has no equivalent recovery mechanism across a restart.

#### 9. Does a leader failover ever break the idempotence guarantee

No. The new leader inherits the same sequence tracking state the old leader held since that state is replicated along with the partition data itself rather than kept only in the old leader's memory.

#### 10. Is enabling idempotence a reversible change

Yes. Setting enable.idempotence back to false on a future deployment removes the forced settings and the sequence tracking behavior. Existing already stored records on the broker are unaffected either way.

---

**Key Takeaways**

- An idempotent producer uses a PID and an increasing sequence number per partition to let a broker recognize and discard a retried duplicate.
- The broker compares an incoming sequence number against the last one it saw for that PID and partition. It discards a match and appends anything new.
- Enabling idempotence forces acks to all and retries above zero while allowing max.in.flight.requests.per.connection up to five instead of the strict value of one.
- The guarantee holds within a single partition during a single producer session and does not extend across multiple partitions or survive a producer restart on its own.
- Full transactions build directly on top of idempotence to add atomic writes across multiple partitions and topics together.
- Sequence numbers are tracked per record within a batch so idempotence and batching combine cleanly with no real tension between them.
- Idempotence prevents duplicates from retries. It does not replace a callback for catching genuine non retriable failures.
- A producer restart always begins a fresh session with a new PID unless a transactional id is used to recover the previous one.

