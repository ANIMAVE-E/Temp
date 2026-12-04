# Message ordering

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-message-ordering

Partition concept already stated the headline rule. Order is guaranteed within a single partition and never across an entire topic. This topic takes that one sentence apart and asks the harder question. What can actually break that guarantee even inside one partition and what can a system do when it genuinely needs order across more than one.

Most Kafka ordering incidents are not caused by Kafka breaking its own promise. They are caused by a producer or a consumer quietly doing something that undermines an assumption nobody wrote down.

---

## 1. What Message Ordering Actually Means Here

Message ordering in this topic is not the simple per partition rule again. It is everything that can go wrong around that rule in a real running system: retries thread safety on the producer side and what a consumer can honestly promise once messages cross partition lines.

In plain terms think of this topic as a checklist. If a system genuinely needs messages to arrive in a specific order these are the exact places that guarantee can quietly slip.

---

## 2. How A Producer Retry Can Reorder Messages

A producer does not always send a batch successfully on the first attempt. Network issues and broker hiccups cause retries and a naive retry can land a message after one that was actually sent later.

![Batch 1 failing and being retried while batch 2 sent right after succeeds immediately resulting in a log ending up as batch 2 followed by batch 1](../images/kafka-a-to-z-message-ordering/1789110429391-24615991.png)

*A retry is not automatically inserted back into its original position. Without protection it simply lands wherever it happens to land once it finally succeeds.*

Picture a producer sending batch one which briefly fails then batch two right behind it which succeeds immediately. If batch one is then retried and succeeds after batch two already landed the partition now holds batch two before batch one even though batch one was produced first.

This is not a bug in Kafka. It is a natural consequence of retries and concurrent requests interacting without any extra protection. Fixing it requires a specific producer setting covered in the next section.

---

## 3. max.in.flight.requests.per.connection And The Idempotent Producer

Two producer settings together decide whether the retry scenario above can actually happen on a real producer.

![max.in.flight greater than one without idempotence allowing reordering on retry compared to enable.idempotence true where the broker tracks sequence numbers and preserves order even with retries](../images/kafka-a-to-z-message-ordering/1789110429770-556698406.png)

*Idempotence does not remove retries. It makes the broker smart enough to reject or reorder them correctly so the final log stays in the order the producer actually intended.*

max.in.flight.requests.per.connection controls how many unacknowledged requests a producer allows to be outstanding at once. A value greater than one lets a later batch race ahead of an earlier one that is still waiting on a retry which is exactly the scenario the previous section described.

enable.idempotence set to true fixes this properly. The broker tracks a sequence number per producer per partition and rejects or correctly orders any duplicate or out of order retry so the final log always reflects the producer's true intended order regardless of how many requests were in flight at once.

Modern Kafka client versions enable idempotence by default which is exactly why many teams never encounter this reordering problem even without configuring anything themselves. Teams running an older client or one that explicitly disabled idempotence are the ones who genuinely need to worry about this.

Confirming enable.idempotence is actually true for any producer whose ordering guarantee genuinely matters is a five minute check worth doing rather than assuming a default that may not apply to an older deployment.

This same check is worth adding to whatever topic creation or producer onboarding checklist a team already keeps alongside the naming and configuration reviews the earlier topics in this series recommended.

---

## 4. Producer Thread Safety And Ordering

A subtler source of reordering has nothing to do with Kafka at all. It happens before a message ever leaves the application.

![A single thread sending sequentially guaranteeing order before Kafka is even reached compared to multiple threads sending concurrently where order can already be scrambled before Kafka sees any of it](../images/kafka-a-to-z-message-ordering/1789110430001-435884983.png)

*Kafka can only preserve the order it actually receives. If two application threads race to call send for the same key the order Kafka gets was already decided by that race.*

A single application thread calling send for messages that must stay ordered guarantees that order automatically since each call happens strictly after the previous one completes from the application's point of view.

Multiple threads calling send concurrently for the same key have no such guarantee. Whichever thread's call happens to reach the producer's internal buffer first wins even if the other thread's message was logically produced first in the business sense.

This is worth stating plainly because it is easy to assume ordering is entirely Kafka's responsibility. A system that genuinely needs strict ordering for a given key needs to ensure a single logical writer produces that key's events in the correct sequence before they ever reach the producer client at all.

A practical pattern many teams reach for is routing all events for a given key through the same in process queue before handing them to the producer ensuring one single thread always calls send for that key in the correct order regardless of how many threads originally generated those events.

This pattern shifts the coordination problem from Kafka client configuration into ordinary application design which is exactly where it belongs since Kafka genuinely has no visibility into how an application internally decided what order to call send in.

---

## 5. Ordering Across A Consumer Rebalance

A natural worry when first learning about consumer groups is whether a rebalance moving a partition from one consumer to another could disturb the order messages arrive in.

![Consumer A reading up to offset forty then a rebalance handing the partition to consumer B which resumes at offset forty continuing the same strict order](../images/kafka-a-to-z-message-ordering/1789110429867-753974234.png)

*A rebalance changes who is reading a partition. It never changes the order the partition's own messages are stored in.*

A partition's messages sit in one fixed order regardless of which consumer instance happens to be assigned to read them. A rebalance simply hands off the job of reading from a specific committed offset onward. It never reshuffles anything already written.

The one real risk during a rebalance is not reordering but duplication or a small gap if an offset was not committed cleanly before the handoff which the consumer group topic already covered as the rebalance listener's job to handle properly.

It is worth separating this concern clearly from ordering itself since teams new to consumer groups sometimes worry about a rebalance scrambling message order when the real risk during a rebalance is entirely about offset bookkeeping rather than the sequence of the messages themselves.

---

## 6. Why Cross Partition Order Cannot Be Truly Guaranteed

Partition concept already explained why Kafka trades a single global order for horizontal scale. It is worth being explicit here about exactly what that tradeoff makes impossible even in principle.

Two messages sitting on different partitions can be read by two different consumer instances at genuinely different real world moments even if they were produced a fraction of a second apart. No setting or configuration changes this since it follows directly from partitions being independent logs read independently.

Any cross partition ordering a system needs has to be reconstructed by the application itself. Kafka provides the raw ingredients (timestamps and per partition order) but never assembles them into one combined sequence automatically.

---

## 7. Reconstructing Approximate Cross Partition Order

When a system genuinely needs something close to a combined order across partitions a consumer side buffering pattern is the practical way to approximate it.

![Messages from partition zero and partition one both feeding into a consumer that buffers by timestamp before emitting an approximate cross partition order](../images/kafka-a-to-z-message-ordering/1789110429934-924452142.png)

*Buffering briefly and sorting by timestamp trades a small amount of latency for an approximate combined order that Kafka itself does not provide natively.*

A consumer reading from multiple partitions holds each partition's next message in a small buffer and emits whichever buffered message has the earliest timestamp waiting only long enough to be reasonably confident nothing older is still arriving from another partition.

This approach is deliberately approximate and depends heavily on the message.timestamp.type setting the topic configuration topic already covered. CreateTime reflects genuine event timing better than LogAppendTime for this specific purpose since it is closer to when something actually happened rather than when a broker happened to write it.

The tradeoff is latency. Waiting to be confident no earlier message is still in flight from another partition means a consumer using this pattern cannot process the very latest message the instant it arrives. This is the direct cost of buying an approximate global order Kafka does not provide for free.

Many systems that appear to need cross partition order actually only need it for a narrower grouping which is exactly the case partition key already solved through keying. Reaching for this heavier buffering pattern is worth doing only after confirming a well chosen key genuinely cannot solve the same problem more simply.

A useful test before building this kind of buffering logic is asking whether the actual business requirement is truly a global order across every event or simply a correct order within some grouping that a good key choice already delivers for free.

---

## 8. Ordering Inside A Single Batch Versus Across Batches

It helps to separate two related but distinct questions. Does a producer preserve order inside one batch and does it preserve order across separate batches sent one after another.

Inside a single batch order is never in question. A batch is one atomic unit written to the broker in the exact sequence the producer assembled it and nothing about network retries or broker processing can reorder messages that already sit together inside the same batch.

Across batches is exactly where the earlier retry scenario applies. Two separate batches sent close together are two separate requests each with its own chance to fail and retry independently which is why the max in flight setting and idempotence specifically matter at the batch boundary rather than within one.

Understanding this distinction helps when reading Kafka client documentation or debugging an ordering issue since the actual risk only ever lives at the seam between batches never inside the contents of one.

---

## 9. Ordering And Compacted Topics Together

The topic compaction topic already explained that compaction preserves the relative order of every surviving record while only removing older superseded values for the same key.

This means everything covered in this topic about producer side ordering still applies fully to a compacted topic. A retry reordering problem on a compacted topic causes exactly the same wrong final state as it would on a plain event topic since compaction only changes what gets kept later not the order records were originally written in.

A stream processing state store rebuilding from a compacted changelog depends on this producer side ordering being correct even more than a typical event topic does since an out of order update to the same key can leave that rebuilt state permanently wrong until a human notices the discrepancy.

---

## 10. Monitoring For Ordering Problems Proactively

Because an ordering bug often produces no error message at all it tends to hide until a downstream consumer notices a value that looks wrong which is why proactive monitoring is worth setting up rather than waiting for a symptom to surface.

A lightweight check some teams build embeds an application level sequence number inside each message for a key that genuinely needs strict ordering then has the consumer log a warning the moment it sees a sequence number lower than one it already processed for that same key.

This kind of check costs very little to add during initial development and pays for itself the very first time a producer misconfiguration or a client library downgrade quietly reintroduces the retry reordering risk this topic has been describing throughout.

Pairing this check with an alert rather than only a log line ensures someone actually notices the very first occurrence instead of the pattern quietly repeating for weeks before anyone happens to read through old log files.

---

## 11. A Worked Example Diagnosing An Ordering Bug

A team reports that a downstream system occasionally sees an account balance update followed by an older balance update for the same account arriving after it seemingly overwriting the correct value.

The investigation starts with the partition concept checklist. Both updates carry the same account id as the key so both should land on the same partition and therefore keep their produced order. Something else is going on.

Checking the producer configuration reveals enable.idempotence was explicitly set to false years ago for a reason nobody currently remembers combined with max.in.flight.requests.per.connection left at its higher default. That is exactly the retry reordering scenario this topic opened with.

Enabling idempotence resolves the issue completely without touching a single line of business logic since the fix lives entirely in producer configuration rather than in how the application decides what to send.

This example is worth remembering because the actual bug had nothing to do with partitioning or keys at all despite initially looking exactly like a key or partition problem. Checking producer level ordering settings deserves to be high on the list before assuming a deeper architectural issue.

The team also adds the sequence number check described in the previous section to this specific topic once the incident closes since catching a similar regression automatically going forward is far cheaper than waiting for another confused downstream report months later.

Writing up this incident briefly and sharing it with other teams running their own producers turns one team's afternoon of debugging into a shared lesson that can save every other team the same investigation the next time a similar symptom appears somewhere else in the organization.

---

## 12. Common Message Ordering Mistakes

- Assuming Kafka guarantees order across an entire topic rather than only within each individual partition
- Running an older client or explicit configuration with idempotence disabled without realizing the retry reordering risk that creates
- Sending for the same key from multiple application threads without any coordination between them
- Reaching for consumer side buffering across partitions before checking whether a better key choice would solve the same need more simply

Every one of these traces back to treating ordering as something Kafka handles entirely on its own rather than a guarantee that depends on specific choices made on both the producer and consumer sides.

---

## 13. Quick Answers To The First Questions

#### 1. Does enabling idempotence have any real downside

The overhead is small enough that most teams never notice it and modern client versions enable it by default. There is essentially no reason to disable it unless a very specific legacy compatibility requirement demands it.

#### 2. Can a consumer detect that messages arrived out of order on its own

Only if the message itself carries information a consumer can compare against such as an application level sequence number or a meaningful timestamp. Kafka's own offset only reflects storage order and does not by itself reveal whether that order matches the producer's original intent.

#### 3. Does compression affect message ordering

No. Compression changes how bytes are packed for storage and transport but never changes the relative order of the messages themselves within a batch or across batches.

#### 4. Is ordering affected by consumer parallelism within a single partition

Only one consumer instance within a group ever reads a given partition at a time so this specific concern does not apply. It only becomes relevant if an application deliberately processes messages from one partition using multiple worker threads after reading them which introduces its own separate ordering risk worth handling carefully.

#### 5. Does a transaction guarantee ordering across multiple partitions

No. Kafka transactions guarantee atomicity (either all writes in a transaction become visible or none do) which is a different guarantee entirely from ordering across those partitions. The two concepts solve genuinely different problems.

#### 6. Should every producer just always set enable.idempotence to true regardless of need

Yes for the vast majority of real use cases. The cost is minimal and the protection against exactly the kind of retry reordering this topic described applies broadly enough that leaving it disabled deserves a specific documented reason rather than being an accidental leftover default.

#### 7. Does message ordering behave any differently for a compacted topic versus a plain event topic

No. Every producer side ordering concern in this topic applies identically to both. Compaction only changes which old records eventually get removed and never touches the relative order of whatever records actually survive.

---

**Key Takeaways**

- A producer retry without idempotence enabled can land a message after one that was actually sent later even on the same partition.
- enable.idempotence set to true lets the broker track sequence numbers per producer per partition correctly ordering retries so the final log matches the producer's true intent.
- Ordering can already be lost before a message reaches Kafka if multiple application threads send for the same key without coordination.
- A consumer rebalance changes who reads a partition. It never changes the order that partition's messages were originally stored in.
- Cross partition order cannot be truly guaranteed since partitions are independent logs read independently. Any combined order has to be reconstructed by the consuming application.
- Consumer side buffering by timestamp can approximate cross partition order at the cost of added latency and depends heavily on which timestamp mode the topic actually uses.
- Many apparent cross partition ordering needs are better solved by a well chosen partition key than by heavier consumer side buffering logic.
- Most real ordering bugs trace back to producer configuration or application level concurrency rather than anything wrong with Kafka's own partition guarantee.

