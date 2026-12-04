# Producer retries

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-producer-retries

A producer retry is the client automatically trying to send a failed record again without any application code asking it to. What is a producer retry in practice. It is the built in safety net that turns many transient failures into something the sending application never even notices.

Message ordering already introduced why a retry can sometimes reorder records and how idempotence fixes that. This topic sets that framing aside and instead opens up the retry mechanism itself in full detail.

Understanding retries well means understanding exactly which failures qualify for a retry at all. It also means understanding how long the client keeps trying and how much delay it waits between attempts.

---

## 1. The Retry Decision Path

Not every failure triggers a retry. The client first checks whether the specific exception it caught actually qualifies as one worth retrying at all.

![A failed send() attempt checked for whether the exception is retriable. A retriable exception waits retry.backoff.ms then retries the same record. A non retriable exception fails immediately and invokes the callback with the exception](../images/kafka-a-to-z-producer-retries/1789194259781-666258702.png)

*This single branch point decides everything that follows. Getting this classification wrong for a custom exception type is one of the more common mistakes teams make when writing their own retry logic on top of the client.*

A retriable exception represents a failure the client has good reason to believe might succeed on a second attempt. A non retriable exception represents a failure that will keep failing no matter how many times the client tries again.

This distinction only matters because retrying a non retriable failure would waste time and delay the eventual failure the caller needs to know about anyway.

---

## 2. Retriable Versus Non Retriable Exceptions

Kafka's client draws a clear line between the two categories and every exception type falls cleanly on one side of it.

![Retriable exceptions like NotEnoughReplicasException and TimeoutException on one side. Non retriable exceptions like RecordTooLargeException and SerializationException on the other](../images/kafka-a-to-z-producer-retries/1789194260045-916872895.png)

*The pattern behind this split is worth internalizing rather than memorizing every exception name individually. Transient cluster conditions are retriable. Problems with the record itself are not.*

NotEnoughReplicasException and TimeoutException both describe a cluster that is temporarily struggling rather than a record that is fundamentally broken. Waiting briefly and trying again genuinely has a real chance of succeeding.

RecordTooLargeException and SerializationException both describe a problem baked into the record itself. The ProducerRecord topic already covered size limits and the exact same oversized record will fail identically no matter how many times it gets resent.

> **A non retriable exception surfaces through the callback or the returned future**
> 
> Callback already covered onCompletion receiving an exception argument for failures. A non retriable exception reaches application code through exactly that same path immediately rather than after any retry attempts at all.

---

## 3. delivery.timeout.ms Is The Real Governing Window

retries alone does not fully describe how long a producer keeps trying. delivery.timeout.ms is the setting that actually bounds the whole retry process from first attempt to final outcome.

![The first send attempt followed by retries happening entirely within the delivery.timeout.ms window followed by either success or a final failure once that window expires](../images/kafka-a-to-z-producer-retries/1789194260130-489254980.png)

*Every retry attempt for a given record must fit inside this single window. Once the window closes the client stops trying regardless of how many retry attempts remain configured.*

This means raising the retries count alone does not guarantee more retry attempts actually happen. If delivery.timeout.ms expires first the client gives up even with retry attempts still technically available.

A team wanting a producer to keep trying through a longer outage needs to raise delivery.timeout.ms directly rather than only raising retries and assuming that alone extends how long the producer keeps working.

Once delivery.timeout.ms expires without success the client invokes the callback with a TimeoutException and the record is considered a final failure for that send call.

---

## 4. Backoff Between Retry Attempts

The client does not retry instantly after a failure. retry.backoff.ms controls how long it waits before trying the same record again.

A short backoff tries again quickly which suits a brief transient blip. A longer backoff spaces attempts further apart which avoids hammering an already struggling broker with repeated attempts in quick succession.

The default backoff value works well for most workloads. A team seeing many retries against a cluster already under real pressure might raise it slightly to avoid adding further load during that pressure.

Every backoff wait still counts against the overall delivery.timeout.ms window. A very long backoff combined with a short delivery.timeout.ms can leave little real time for more than a single retry attempt to actually happen.

---

## 5. How Retries Can Reorder Records

Message ordering already named this risk. This section walks through the exact mechanical sequence that produces it so the earlier warning makes complete sense.

![Batch 1 failing and beginning its retry while Batch 2 already sent successfully in the meantime. Batch 1's retry then lands on the broker after Batch 2 breaking the original order](../images/kafka-a-to-z-producer-retries/1789194260184-626610544.png)

*The root cause is simple once traced through step by step. A later batch can slip past an earlier one that is busy waiting on its own retry.*

If a producer has more than one request in flight to the same partition at once a later batch can be sent and succeed while an earlier batch is still stuck waiting on its retry backoff.

When the earlier batch's retry finally succeeds it lands on the broker after the later batch already landed. The two batches are now stored in the opposite order from how the application originally sent them.

This exact scenario is why the idempotent producer topic right after this one matters so much. Its sequence number mechanism is what lets a producer safely retry without this reordering risk even under real failures.

---

## 6. max.in.flight.requests.per.connection Controls The Risk Window

This single setting decides how many unacknowledged requests a producer allows to be outstanding to one broker connection at once which directly controls how wide the reordering risk window actually is.

![max.in.flight.requests.per.connection set to one giving strict ordering with no reordering risk compared to a value above one giving higher throughput but real reordering risk without idempotence enabled](../images/kafka-a-to-z-producer-retries/1789194260241-329764311.png)

*This is the exact same lever the default partitioner topic and message ordering topic already referenced without fully explaining. Here is the full mechanical reason it matters.*

Setting this value to one means the producer never sends a second request to a connection until the first one is fully acknowledged which makes reordering from retries structurally impossible on that connection.

Setting it above one allows more requests in flight at once for better throughput but reopens the exact reordering window the earlier diagram walked through step by step.

Enabling the idempotent producer removes this tradeoff entirely by letting the broker itself detect and correctly order retried batches using sequence numbers even with several requests in flight at once. That full mechanism is the entire subject of the next topic.

---

## 7. Retries And The Callback Interface Together

Callback already covered onCompletion receiving either a populated RecordMetadata on success or an exception on failure. Retries change exactly when that callback actually fires relative to the original send() call.

A record that succeeds on its very first attempt invokes its callback almost immediately once the broker acknowledges it. A record that needs several retry attempts delays its callback until either a retry finally succeeds or delivery.timeout.ms expires entirely.

This means application code relying on callback timing for anything time sensitive should account for the fact that a struggling cluster can genuinely delay callbacks well beyond what a healthy cluster would ever produce.

Logging the exception passed into a failed callback is the most direct way to see whether a given failure was retriable and simply ran out of time or was non retriable and failed immediately without ever attempting a retry at all.

---

## 8. Retries And Producer Metrics

A producer exposes a record-retry-rate metric reporting how often retries are actually happening across recent activity. Watching this number over time reveals cluster health trends a single failed callback never shows on its own.

A steady low retry rate is normal for almost any production cluster since brief transient issues happen occasionally even on a healthy system. A sudden sustained spike is the real signal worth investigating.

Correlating a retry rate spike with cluster side metrics such as broker CPU or under replicated partition counts usually points directly at the underlying cause faster than reading through individual callback exceptions one at a time.

Graphing record-retry-rate alongside deployment events also helps rule out or confirm whether a recent producer or broker change is the actual trigger behind a new pattern of retries.

---

## 9. Common Producer Retry Mistakes

- Raising retries without also checking whether delivery.timeout.ms actually allows those extra attempts to happen in time
- Assuming every exception is automatically retried and never checking whether a specific caught exception is actually retriable
- Running with several in flight requests and no idempotence enabled while still expecting strict ordering guarantees
- Treating a final TimeoutException from an exhausted delivery window the same as any ordinary application bug rather than investigating cluster health first

Every one of these traces back to treating retries as a simple always on safety net rather than a mechanism with real specific boundaries worth understanding precisely.

Reviewing this list during any investigation into unexpected send failures usually narrows down the real cause quickly.

A team building genuine familiarity with these boundaries tends to spend far less time debugging seemingly random producer failures since most of them trace back to one of these same few root causes.

This checklist is also a useful starting point for onboarding a new engineer onto a team's existing producer code since it covers the exact assumptions worth verifying before trusting any inherited retry configuration.

---

## 10. Retries Alongside Compression And Batching

The compression topic already established that a batch is compressed once as a whole unit before being sent. A retried batch reuses those exact same compressed bytes rather than recompressing anything.

This means retries add no additional compression cost at all beyond the original attempt. The only added cost from a retry is the network request itself and the backoff wait before it.

Producer batching already covered how a full batch closes and moves to the Sender thread. Once a batch is handed off for sending its contents are fixed. A retry resends that same fixed batch rather than rebuilding it with newer records that may have arrived since.

This fixed nature of a batch during retries is worth remembering. Records already assigned to a batch that is currently retrying are not held up waiting. They simply queue into a new batch and proceed independently.

> **A retry never re-serializes a record**
> 
> Sending messages already covered serialization as an early synchronous step in the send() trace. That work happens exactly once per record before it ever joins a batch. A retry resends the already serialized bytes rather than repeating serialization.

---

## 11. A Worked Example Diagnosing A Retry Failure

The same order update event producer from earlier Module 6 topics starts seeing occasional TimeoutException failures reported through its callback during a period of cluster instability.

Checking the exception type first confirms it is genuinely retriable rather than a problem with the records themselves which rules out any recent change to the ProducerRecord construction code.

Checking delivery.timeout.ms next reveals it is still set fairly low from an earlier unrelated tuning pass focused purely on latency. The retry window closes before the cluster instability actually clears up.

Raising delivery.timeout.ms to a more generous value gives the same retriable failures enough time to actually succeed once the underlying cluster instability passes. The callback failures disappear entirely without touching application code at all.

---

## 12. Quick Answers To The First Questions

#### 1. Do retries apply to a synchronous send().get() call the same way

Yes. The retry mechanism operates inside the client regardless of whether the calling code uses synchronous or asynchronous send. A blocked get() call simply waits longer while retries happen underneath it.

#### 2. Does a retry create a duplicate record on the broker without idempotence enabled

It can. Without idempotence the broker has no way to recognize a retried batch as the same one it already received which is exactly the duplicate delivery risk the idempotent producer topic addresses directly.

#### 3. Is there a maximum reasonable value worth setting for retries itself

Since delivery.timeout.ms is the real governing limit setting retries to a fairly high number is generally safe. The timeout window naturally caps how many attempts actually get used in practice.

#### 4. Do all four compression algorithms behave the same way under a retry

Yes. A retried batch is resent using the exact same compressed bytes as the original attempt. Compression itself has no special interaction with the retry mechanism at all.

#### 5. Does raising retry.backoff.ms ever meaningfully hurt latency

Only for records that actually need a retry. A record that succeeds on its first attempt never touches the backoff value at all regardless of how it is configured.

#### 6. Can a team disable retries entirely

Yes by setting retries to zero. This is rarely a good idea for most workloads since it turns every transient blip into an immediate application visible failure with no automatic recovery attempt at all.

#### 7. Does the KafkaProducer topic's construction cost relate to retries in any way

No direct relationship exists. Retries happen entirely within an already constructed producer instance and never involve creating a new instance or repeating any of the construction steps covered there.

#### 8. Should retry settings differ between a critical stream and a low priority stream

Yes exactly the same pattern the earlier producer batching topic already covered for tuning different instances differently. A critical stream might warrant a longer delivery.timeout.ms than a low priority one that can tolerate faster failure instead.

#### 9. Does record-retry-rate distinguish between retriable and non retriable failures

No. It only counts actual retry attempts which by definition only ever happen for retriable exceptions. A non retriable failure never generates a retry attempt so it never contributes to this metric at all.

#### 10. Can a slow callback implementation make retries worse

Yes indirectly. Callback already noted that callbacks run on the shared Sender thread. A slow callback delays that thread from processing other work including handling the results of ongoing retry attempts for other records.

---

**Key Takeaways**

- A producer retry automatically resends a failed record without any application code requesting it explicitly.
- Only retriable exceptions like NotEnoughReplicasException and TimeoutException trigger a retry. Non retriable ones like RecordTooLargeException fail immediately instead.
- delivery.timeout.ms bounds the entire retry process from first attempt to final outcome regardless of how high retries itself is set.
- retry.backoff.ms controls the wait between attempts and every wait still counts against the overall delivery.timeout.ms window.
- A later batch can slip past an earlier one still waiting on its retry which is the exact mechanical cause of reordering under retries.
- max.in.flight.requests.per.connection set to one prevents this reordering structurally at the cost of some throughput.
- The idempotent producer removes this tradeoff by letting the broker correctly order retried batches using sequence numbers even with several requests in flight.
- Diagnosing an unexpected retry failure should start with checking whether the exception is retriable and whether delivery.timeout.ms actually allows enough time for recovery.

