# Callback

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-callback

Asynchronous send already told you a callback is the recommended way to learn about an eventual outcome without blocking your own thread. This topic opens the callback mechanism itself up completely so you actually know what you are working with.

Writing a callback well is genuinely simple once you understand three things clearly. Its exact shape. Which thread actually runs it. And what a well behaved callback body should and should not do.

Every section that follows covers exactly one of those three things in order before ending with the real patterns worth actually building into your own callback code.

---

## 1. What Callback Means Here

This topic is specifically about the callback object itself. Not whether to use one at all since asynchronous send already settled that. This is about exactly how to write one correctly.

A poorly written callback can genuinely hurt a producer more than skipping a callback entirely would since it introduces a new failure mode rather than only a visibility gap.

In plain terms think of a callback as a note you leave taped to your buzzer telling whoever eventually answers it exactly what to do with the result once it finally comes back.

That note needs to be short and clear. A note that takes too long to read defeats the entire purpose of walking away in the first place which is exactly the thread concern this topic covers next.

---

## 2. The Exact Shape Of A Callback

A callback implements one single method called exactly once per record. Exactly one of the two values it receives is always meaningfully populated.

![onCompletion called once with a successful outcome setting metadata and leaving exception null or a failed outcome leaving metadata null and setting exception](../images/kafka-a-to-z-callback/1789192844158-848430474.png)

*Only one of these two outcomes is ever possible for a single call. Checking exception for null is the entire decision a callback body needs to make.*

On success the method receives a populated RecordMetadata object and a null exception. It tells you plainly the record was actually delivered and gives you the concrete details of exactly where it landed.

On failure the method receives a null metadata and a populated exception describing exactly what went wrong. That might be a broker rejection a timeout or an exhausted retry budget from the producer retries topic covered later in this module.

This simple shape checking exception for null and branching from there is the entire logic every well written callback body actually needs regardless of how much other work happens inside either branch.

Everything genuinely difficult about writing a good callback lives in what happens after that simple check rather than in the check itself.

---

## 3. What RecordMetadata Actually Contains

The successful outcome hands back a small object worth knowing field by field since it carries genuinely useful information beyond a simple yes it worked.

![RecordMetadata holding the topic the partition the offset and the timestamp a successfully delivered record actually received](../images/kafka-a-to-z-callback/1789192844502-553285458.png)

*Every one of these four fields answers a specific question a callback body might actually need answered.*

topic and partition together confirm exactly where the record ended up. This is genuinely useful for logging or for a system that needs to record precisely which partition handled a given piece of data.

offset gives the exact position the offset topic already explained in depth. It lets a callback log or store a precise pointer back to this exact record for later reference or investigation.

timestamp reports the actual timestamp the record was recorded with. It reflects whichever message.timestamp.type mode the topic configuration topic already covered was actually in effect for that specific topic.

---

## 4. Which Thread A Callback Actually Runs On

This is the single most important fact about callbacks and the one most likely to cause a real production problem if it is not properly understood from the start.

If you remember only one fact from this entire topic make it this one and everything else here will fall naturally into place around it.

![A callback running on the Sender thread where slow logic inside it blocks that thread causing every other pending send to stall behind it](../images/kafka-a-to-z-callback/1789192844562-956454232.png)

*The Sender thread is shared across every single record a producer sends. Blocking it inside one callback blocks the entire producer for everyone.*

A callback does not run on your original calling thread. It runs directly on the producer's own Sender thread. This is the exact same thread the producer architecture topic already established as responsible for every single record this producer instance sends.

Putting slow work inside a callback body (a network call a database write or even a long computation) blocks that one shared Sender thread completely. That stalls every other pending send across the entire producer instance until that slow callback finally finishes.

This is genuinely one of the most damaging mistakes possible with a producer since it turns what looks like an isolated per message concern into a system wide throughput collapse affecting every single record the producer touches.

A single accidentally slow callback investigating one rare failure case can therefore drag down throughput for the overwhelming majority of records that were succeeding perfectly fine the entire time.

> **Keep callback bodies fast and hand off slow work elsewhere**
> 
> A well written callback should do the minimum work needed to record an outcome and then return immediately. Logging a line or incrementing a counter both fit. Any genuinely slow work a failure needs to trigger such as sending an alert or writing to another system should be handed off to a separate thread or queue rather than ever executed directly inside the callback body itself.

---

## 5. The Ordering Guarantee Callbacks Carry

Callbacks for records sent to the same partition fire in the exact same order those records were originally sent. This guarantee is genuinely worth knowing since it lets you build logic that depends on it safely.

![Record A sent first triggering callback A first and record B sent second on the same partition triggering callback B second](../images/kafka-a-to-z-callback/1789192844625-377200735.png)

*This ordering mirrors the exact same per partition ordering guarantee the message ordering topic already established for the records themselves.*

This guarantee only ever applies within a single partition. That is exactly the same scope limit every ordering guarantee in this series has carried since partition concept first introduced it. Callbacks for records on different partitions carry no ordering relationship to each other at all.

A consumer of these callbacks that needs to track progress sequentially such as updating a running count of confirmed deliveries can rely on this ordering directly without needing to add its own separate sequencing logic on top.

This same guarantee is also what makes the periodic flush pattern asynchronous send already covered reliable. Confirming the very last record's callback fired genuinely means every earlier record on that same partition already succeeded too.

---

## 6. Real Error Handling Patterns Inside A Callback

Beyond simply checking exception for null a genuinely useful callback body distinguishes between different kinds of failure and responds to each one appropriately.

![A non null exception leading to logging the failure with context then either routing it to a dead letter mechanism or incrementing a failure metric](../images/kafka-a-to-z-callback/1789192844683-616407041.png)

*A good callback does more than notice a failure. It captures enough context to actually act on it usefully afterward.*

Logging the failure with genuine context (the record's key or a business identifier alongside the exception itself) turns an otherwise generic error into something an engineer can actually investigate later rather than a bare unhelpful stack trace.

Routing a genuinely failed record to a separate storage location or queue (a pattern often called a dead letter mechanism) gives a system a chance to retry or manually inspect that specific failure later without simply discarding it the moment the callback fires.

Incrementing a dedicated failure metric lets a monitoring system track failure rate over time as a genuine health signal. This is exactly the kind of visibility asynchronous send's earlier warning about pure fire and forget's silent failures was specifically trying to close.

---

## 7. Callbacks And Batches Sent Together

It is worth being precise about how callbacks relate to batches since the producer batching topic later in this module explains batching in far more depth than this one touches.

Every individual record inside a batch still gets its own separate callback invocation. A batch succeeding or failing as a whole still triggers one callback call per record it contained rather than a single combined callback for the entire batch.

This means a batch that partially fails (which is rare but possible depending on the specific failure mode) can in principle report success for some records and failure for others within the exact same underlying batch.

---

## 8. Combining Callbacks With Structured Logging

A callback body benefits enormously from structured logging rather than plain text messages since a failure logged with clear labeled fields is far easier to search and aggregate later during a real investigation.

Logging the topic partition and key alongside the exception type gives an operations team enough structured context to quickly filter for every failure affecting a specific customer or a specific partition without manually parsing free text log lines.

This small investment in structured logging pays for itself the very first time a real incident requires quickly answering the question of exactly how many and which specific records were actually affected by a given failure.

Many logging systems can then aggregate these structured failure records automatically into a dashboard showing failure rate by partition or by key pattern which turns individual callback failures into a genuinely useful trend worth watching over time.

---

## 9. A Worked Example Writing A Well Behaved Callback

Continuing the same order update stream this module has followed throughout shows what a genuinely well written callback for it actually looks like in practice.

The callback checks exception first. On success it simply increments a lightweight in memory counter tracking confirmed deliveries. That is a fast operation that never risks blocking the Sender thread even briefly.

On failure it logs the order id and the exception together then hands the failed record off to a separate background queue a different thread later drains and retries rather than attempting that retry logic directly inside the callback body itself.

Every single operation inside this callback completes in microseconds. The genuinely slow work of actually retrying a failed record happens entirely on a separate thread the Sender thread never has to wait on at all.

This exact same shape of callback (a fast success branch and a fast failure branch that hands off any real work elsewhere) generalizes well to nearly any producer a team writes regardless of what specific data it actually carries.

---

## 10. Testing A Callback In Isolation

A callback's own logic can and should be tested directly as a plain function without needing a real producer or a real send call anywhere involved.

Calling onCompletion directly with a manually constructed RecordMetadata and a null exception tests the success path. Calling it with a null metadata and a manually constructed exception tests the failure path. Neither requires any actual Kafka infrastructure at all.

This makes a callback's error handling logic just as easy to unit test as any other piece of business logic in an application which removes any excuse for leaving that logic genuinely untested.

A test suite that covers both the success branch and the failure branch of every real callback in a codebase gives genuine confidence that a failure will actually be handled correctly the first time it happens in production rather than discovering a bug in that logic only during a real incident.

---

## 11. Callbacks Across Multiple Producer Instances

An application running more than one producer instance for genuinely different traffic streams (exactly the pattern the KafkaProducer topic already discussed) can and often should use different callback implementations tuned to each stream's own needs.

A high volume stream's callback might do almost nothing beyond a lightweight metric increment while a low volume critical stream's callback does meaningfully more logging and alerting. This reflects the genuinely different stakes each stream actually carries.

---

## 12. Common Callback Mistakes

- Putting a slow operation directly inside a callback body without realizing it blocks the shared Sender thread for every other record
- Only checking whether the callback fired at all rather than actually inspecting whether exception is null or populated
- Assuming callback ordering applies across different partitions rather than only within one single partition
- Discarding a failure silently inside a callback rather than logging it or routing it somewhere it can actually be acted on

Every one of these traces back to treating a callback as a simple afterthought rather than genuine code running on a shared critical thread that every other message depends on too.

Reviewing every new callback body for exactly these four points before it ever reaches production catches the vast majority of real callback related incidents before they actually happen.

---

## 13. Quick Answers To The First Questions

#### 1. Can a callback throw its own exception without causing a problem

Most client libraries catch and log an exception thrown from inside a callback rather than crashing the Sender thread entirely. Relying on this safety net is still worse practice than simply handling errors properly inside the callback body itself.

#### 2. Does every send call require its own separate callback instance

No. The same reusable callback instance can be registered on many different send calls as long as its logic does not depend on state specific to only one particular call. This keeps memory overhead low for a high volume producer.

#### 3. Can a callback access the original ProducerRecord it was registered for

Not directly through the callback interface itself. A common pattern captures whatever context is needed such as the record's key in a variable the callback closes over at the time it was created rather than expecting the interface to hand it back.

#### 4. Does registering a callback prevent get from also being called on the same future

No both can be used together though doing so is usually redundant since a callback already delivers the exact same information get would eventually return.

#### 5. Does the order callbacks fire in ever match the order the producer batching topic groups records into

Only for records on the same partition since that is the only scope this ordering guarantee ever covers. Records grouped together purely because they shared a destination broker across different partitions carry no such ordering relationship between their callbacks.

#### 6. Should a callback ever retry a failed send itself

Generally no directly inside the callback body. The producer's own internal retry logic already attempted this before the callback ever fired. Any additional retry logic belongs on a separate thread rather than blocking the Sender thread with a fresh send attempt.

#### 7. Does a callback fire even if the producer is closed before the record is fully processed

A properly implemented close call (exactly the KafkaProducer topic's coverage of blocking shutdown) waits for outstanding callbacks to fire before actually completing. This ensures a callback is not simply abandoned mid flight during a clean shutdown.

---

**Key Takeaways**

- A callback's single method receives either a populated RecordMetadata with a null exception on success or a null metadata with a populated exception on failure.
- RecordMetadata reports the topic partition offset and timestamp a successfully delivered record actually received.
- A callback runs directly on the producer's shared Sender thread never on your original calling thread which is the single most important fact to understand about it.
- Slow work inside a callback body blocks that shared thread for every other pending record across the entire producer instance and not just the one record the callback belongs to.
- Callbacks for records on the same partition fire in the exact same order those records were originally sent mirroring the underlying per partition ordering guarantee.
- A good callback distinguishes real failure types logs genuine context and routes a failure somewhere actionable rather than simply discarding it silently.
- Keeping every callback body fast and handing off genuinely slow work to a separate thread protects the entire producer's throughput from one single slow callback.
- A callback and a directly called get can both be used on the same future though doing so together is usually redundant given they report the exact same outcome.

