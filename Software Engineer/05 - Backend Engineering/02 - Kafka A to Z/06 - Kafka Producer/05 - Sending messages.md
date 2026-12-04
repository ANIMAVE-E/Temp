# Sending messages

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-sending-messages

Every topic in this module so far has looked at one piece of the puzzle in isolation. The record object. The interface. The concrete class. This topic finally puts every piece together and walks through exactly what happens during one real call to send.

Having this precise step by step picture is what lets you actually reason about a producer's behavior rather than treating send as a single mysterious action that either works or does not.

None of the concepts in this trace are new on their own. What is new here is seeing them fit together as one continuous flow rather than as separate isolated facts learned one topic at a time.

Keep this five step trace in mind as a reference point while reading the remaining topics in this module since nearly every one of them zooms into exactly one specific step covered here.

---

## 1. What Sending Messages Means Here

This topic is specifically about the sequence of steps one call to send actually triggers. Not the record structure and not the class managing it. Both are already covered. This is the live journey a record takes through those pieces.

In plain terms think of this as watching one specific package move through the small factory the producer architecture topic already described start to finish rather than reading about each machine separately.

By the end of this topic you should be able to point to exactly where in this journey a specific piece of behavior or a specific error actually originates from.

This same skill transfers directly to reading a client library's actual source code later if you ever need to since the five step shape covered here maps cleanly onto how nearly every real implementation is actually structured internally.

---

## 2. The Full Journey Of One Send Call

A single call to send actually triggers five distinct steps happening in a fixed reliable order every single time.

![An application calling send then the partitioner running then the key and value being serialized then the record being appended to a batch and finally a Future being returned to the caller](../images/kafka-a-to-z-sending-messages/1789154560866-88504912.png)

*These five steps happen in this exact order every time regardless of which specific producer configuration or client library is actually being used.*

First the call itself begins on whatever application thread invoked it. This is exactly the thread model the producer architecture topic already established as the calling side of a producer's two thread design.

Second the configured partitioner runs. Either the default partitioner's murmur2 hashing or a custom partitioner's own logic decides exactly which partition this specific record is actually headed for.

Third the key and value each pass through their own configured serializer turning them from application objects into raw bytes. This is exactly the serialization step the producer record topic already flagged as happening at this specific point rather than at construction time.

Fourth the now fully serialized record gets appended into the accumulator joining an existing batch for its destination partition or starting a fresh one. This is the exact mechanism the producer batching topic covers in far more depth later in this module.

Fifth and finally a future value is returned to the calling thread which then continues on with whatever it was doing next without having waited for any actual network activity at all.

---

## 3. What Runs On Your Thread Versus What Runs Later

Understanding exactly which of these five steps happens on your own calling thread and which happen later on the Sender thread is genuinely useful for reasoning about a producer's real performance characteristics.

![Partitioning serialization and appending all happening on the calling thread while the actual network send and waiting for acknowledgment happen later on the Sender thread](../images/kafka-a-to-z-sending-messages/1789154561253-946282731.png)

*The calling thread does a small bounded amount of fast local work. The Sender thread does the slower unpredictable network work separately.*

Steps one through four (partitioning serialization and appending) all run synchronously on your own calling thread and are genuinely fast since none of them involve any network activity or waiting on a broker at all.

Only after your thread has already returned does the Sender thread's own work actually begin. Grouping the batch with others sending it over the network and waiting for the broker's acknowledgment are exactly the responsibilities the producer architecture topic already assigned to that thread.

This split is exactly why a call to send feels fast from the calling thread's point of view even though the underlying message has not actually reached a broker yet by the time that call returns.

Measuring how long a send call itself actually takes and comparing that number against how long the record then sits waiting for real delivery gives a genuinely useful diagnostic split when investigating a producer that feels slow overall.

---

## 4. Errors That Surface Immediately From The Call Itself

Not every problem waits until the Sender thread's later network work. A specific class of errors surfaces synchronously right from the send call itself before it ever returns.

![A serialization failure and a buffer full timeout past max.block.ms both thrown directly from the send call itself rather than surfacing later](../images/kafka-a-to-z-sending-messages/1789154561366-452966880.png)

*These errors happen entirely on the calling thread during the fast local steps so they interrupt send directly rather than arriving later through a future or callback.*

A serialization failure (such as a configured serializer genuinely unable to convert a specific value into bytes) throws immediately from the send call itself since serialization is one of the synchronous steps happening on your own calling thread.

A buffer that stays completely full past max.block.ms (exactly the backpressure scenario the producer architecture topic already described) also throws directly from the send call once that timeout is finally exceeded rather than waiting for the Sender thread to eventually catch up.

Both of these are worth catching directly around your send call itself with ordinary exception handling since they represent a genuine local failure rather than something a callback or a future will ever report later.

A well built application distinguishes these two synchronous failures in its own logging since they call for genuinely different responses. A serialization failure usually points to a code or data bug while a buffer timeout usually points to a genuine capacity or downstream slowness issue.

---

## 5. Errors That Surface Later Through The Future Or Callback

A second entirely different class of errors only becomes known once the Sender thread's later network work actually completes arriving well after the original send call has already returned.

![A broker rejecting the write and a network failure during send both delivered later through the returned future or a registered callback rather than at the time send was called](../images/kafka-a-to-z-sending-messages/1789154561446-499265551.png)

*These errors happen on the Sender thread doing real network work so they can only ever be reported back asynchronously once that work actually finishes.*

A broker rejecting a write (whether due to a full disk an authorization failure or a genuine cluster problem) only becomes known once the Sender thread's request actually reaches the broker and gets a response back.

A network failure partway through sending or a request that simply times out waiting for a response similarly only surfaces once the Sender thread's attempt actually fails well after your original calling thread has already moved on to other work.

Both of these classes of error are exactly why the callback topic and the asynchronous send topic both matter so much later in this module. Catching an exception around the send call itself simply cannot see either of these failures since they have not happened yet at that point.

This delayed reporting is not a flaw in the design. It is a direct and honest consequence of the calling thread genuinely not waiting around for the network work to finish. That is exactly the tradeoff this entire topic has been building toward understanding.

> **This is the single most common producer error handling mistake**
> 
> Wrapping a send call in a try catch block and assuming that covers every possible failure misses this entire second category of errors completely. A record can pass through send successfully and still ultimately fail once it reaches a broker. Only a callback or an inspected future ever reveals that outcome.

---

## 6. How A Record Actually Joins Or Starts A Batch

The fourth step in the journey (appending to the accumulator) is worth a slightly closer look here since exactly what happens depends on whether a suitable batch already exists.

![A record destined for partition two checking whether an open batch already exists for it joining that existing batch if so or creating a fresh new batch if not](../images/kafka-a-to-z-sending-messages/1789154561530-3633147.png)

*Most records simply join an already open batch. A fresh batch only gets created when no open one currently exists for that specific partition.*

If a batch for the record's destination partition is already open and still has room under batch.size the record simply joins it directly. This is exactly the efficient common case that makes batching actually work as intended.

If no open batch currently exists for that partition (whether because this is the very first record for it or the previous batch already filled up and was already handed off to the Sender thread) a brand new batch gets created to hold this record and starts its own linger.ms clock.

---

## 7. Where Compression Fits Into This Trace

The compression topic later in this module covers the full tradeoff between different compression algorithms. It is worth placing compression into this exact trace now so its timing is clear from the start.

Compression never happens per individual record during the send call itself. It happens once per whole batch right before the Sender thread actually transmits it over the network well after your calling thread has already returned.

This timing matters because it means compression ratio depends on how many records actually end up sharing one batch together. This ties compression efficiency directly back to the batching behavior this topic's fourth step already described.

---

## 8. Where Retries Fit Into This Trace

The producer retries topic later in this module covers retry behavior in real depth. Placing it into this trace now shows exactly where in the journey a retry actually intervenes.

A retry never touches steps one through four at all. Those already happened once and produced one specific serialized record sitting in a batch. A retry only ever resends that same already prepared batch again if the Sender thread's first attempt to deliver it failed.

This is exactly why idempotence matters so much for retries specifically. The record itself never gets reprocessed or reserialized. Only the already finished batch gets resent and idempotence is what keeps that resend from causing a duplicate or reordering problem on the broker side.

---

## 9. Tracing A Full Real Example Step By Step

Walking through one concrete call with real values makes every step in this topic's trace fully concrete rather than abstract.

Following this exact same worked example forward into the next several topics as they cover synchronous versus asynchronous calling callbacks and eventual retries gives every one of those topics a shared concrete scenario to build on.

An application calls send with a record carrying the key customer-482 and a value representing an order update. The partitioner hashes that key and determines the record belongs on partition three of the topic.

The configured serializers turn the string key and the structured value object into raw bytes. No error occurs here since both are perfectly valid for their configured serializers.

The accumulator checks for an open batch on partition three finds one already accepting new records and appends this newly serialized record directly onto the end of it.

A future is returned to the calling thread immediately. Sometime later once linger.ms elapses or the batch fills the Sender thread picks it up sends it to the correct broker and eventually completes that future once an acknowledgment actually comes back.

---

## 10. Where Headers Get Attached In This Trace

The producer record topic already explained what headers are for. Placing them into this trace shows they are simply part of the record from the very start rather than added at some separate later step.

Headers travel through every single step of this journey exactly alongside the key and value. They are present from the moment the record is constructed all the way through partitioning serialization appending and eventual delivery.

This is worth noting because it means a header is never lost or dropped partway through the pipeline. Whatever headers were set at construction time are exactly what a consumer eventually sees once the message is actually delivered.

The same is true of an explicit timestamp set at construction time. It rides through this exact same trace unchanged unless the topic's message.timestamp.type setting overrides it at the broker as the topic configuration topic already explained.

---

## 11. Common Sending Messages Mistakes

- Assuming a successful return from send means a message has actually reached a broker rather than simply been buffered locally
- Only handling errors caught directly around the send call and never checking the returned future or a registered callback
- Believing serialization happens at record construction time rather than during the send call itself
- Not realizing partitioning happens synchronously on the calling thread rather than somewhere later in the pipeline

Every one of these traces back to an incomplete mental model of exactly when each step in this topic's five step trace actually happens and on which specific thread.

Drawing this five step trace out once on a whiteboard during a team's own onboarding is a small exercise that pays off every single time someone later has to reason about where in the pipeline a specific production issue is actually occurring.

---

## 12. Quick Answers To The First Questions

#### 1. Does calling send guarantee message ordering for records sent right after each other on the same thread

For records sharing the same key and therefore the same partition yes assuming idempotence is enabled exactly as the message ordering topic already explained. The order calls happen on your thread is preserved through to the final log.

#### 2. Can the partitioner step ever fail and throw an exception

Yes if a custom partitioner's own logic throws for some reason such as an unhandled edge case in its routing rules. This is exactly the kind of scenario the custom partitioner topic already warned about needing a safe fallback for.

#### 3. Does the order of the five steps ever change based on producer configuration

No. This exact sequence (partition then serialize then append then return) is fixed and consistent regardless of which specific settings a producer is configured with.

#### 4. Is it possible for a record to skip the accumulator entirely and be sent immediately

No. Every record passes through the accumulator as its fourth step no matter what. Even a producer configured with linger.ms set to zero still appends first before the Sender thread very quickly picks that batch up.

#### 5. Does the calling thread ever wait for the partitioner or serializer to finish before continuing

Yes for those specific fast local steps since they are genuinely synchronous work happening on your own thread. The calling thread only avoids waiting for the much slower network related work handled later by the Sender thread.

#### 6. Can two different records for the same key ever end up in two different batches

Yes if the first batch already closed before the second record arrived. Both still land on the same partition since the key determines that deterministically. They simply travel there as part of two separate batches instead of one.

#### 7. Should application code check the returned future even when using a callback

Not typically since a callback already reports both success and failure information equivalently. Using both together is usually redundant. The asynchronous send and callback topics later in this module cover choosing between them properly.

#### 8. Does the five step trace apply the same way to a transactional producer

The same five steps still happen. A transactional producer simply wraps this entire sequence inside additional transaction boundary bookkeeping which is a subject covered in its own dedicated module later in this series.

---

**Key Takeaways**

- One call to send triggers five steps in a fixed order: partition then serialize then append then return a future. Actual sending happens later on the Sender thread.
- Partitioning serialization and appending all happen synchronously on the calling thread and are fast since none of them touch the network.
- A serialization failure or a buffer timeout throws directly from the send call itself since both happen during the calling thread's own fast local work.
- A broker rejection or a network failure can only ever be reported later through a future or a callback since they happen during the Sender thread's separate later network work.
- A record either joins an already open batch for its destination partition or triggers a brand new batch to be created and start its own linger.ms clock.
- A successful return from send only means a record was buffered locally. It never means the record has actually reached a broker yet.
- Relying only on a try catch block around send misses an entire category of real failures that can only surface asynchronously later.
- Having this complete five step trace in mind turns debugging a producer from guessing into checking a specific known step where the actual problem is most likely to live.

