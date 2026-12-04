# Consumer

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-consumer

A consumer has been described so far as simply the thing that reads messages. That is true the same way saying a car is the thing that moves is true. It hides every interesting detail about how it actually works and how it can quietly stop working without ever crashing.

This topic opens up what a consumer is really doing between calls to your code the two separate things happening at once inside it and the handful of configuration values that decide whether it behaves well under real load.

---

## 1. The Poll Loop Is Everything

A consumer does not passively receive messages the way a phone receives a call. It actively asks for them over and over through a method almost always called poll and nothing arrives at your application code except in response to that call.

![A cycle diagram showing poll returning a batch which gets processed then committed before poll is called again](../images/kafka-a-to-z-consumer/1788853512956-340481547.png)

*This loop is the entire shape of a consumer. Everything else in this topic is detail sitting on top of this one repeating cycle.*

Each call to poll can return anywhere from zero messages up to a configured maximum. Zero is completely normal and simply means nothing new has arrived since the last call. Your code is expected to call poll again shortly after either way.

This loop shape has a real consequence worth internalizing early. A consumer that never calls poll again is a consumer that stops receiving anything at all no matter how much data is sitting ready and waiting on the broker.

---

## 2. What Happens Inside One Fetch Request

Calling poll in your code triggers a fetch request under the hood sent to whichever broker leads the partitions this consumer is currently responsible for.

![A consumer sending a fetch request to a broker which waits until either fetch.min.bytes is ready or fetch.max.wait.ms elapses before responding with whatever records are available](../images/kafka-a-to-z-consumer/1788853513240-394575714.png)

*This is the mirror image of the producer's batching behavior. Instead of a producer waiting to fill a batch a broker waits to fill a response.*

fetch.min.bytes tells the broker not to bother responding until at least that many bytes of data are ready which avoids a flood of tiny nearly empty responses during quiet periods.

fetch.max.wait.ms caps how long the broker is willing to hold that request open waiting to reach fetch.min.bytes before responding anyway with whatever is currently available. This keeps a quiet partition from making a consumer wait forever for data that simply is not coming yet.

Together these two settings shape the same latency versus efficiency tradeoff the producer topic covered from the opposite direction. A consumer tuned for low latency wants a small fetch.min.bytes. A consumer tuned for efficiency under heavy load tolerates a larger one.

---

## 3. From Bytes Back To Your Objects

Whatever a fetch request returns arrives as plain bytes exactly the way they were written by whichever producer originally sent them. A deserializer is the mirror image of the producer's serializer covered in the previous topic.

![Raw bytes from a partition passing through a deserializer to become the application object your code actually works with](../images/kafka-a-to-z-consumer/1788853513325-101154467.png)

*This step only works correctly if it agrees with whatever serializer the producer used. A mismatch here fails loudly and immediately.*

A deserializer configured for the wrong format fails fast and obviously the moment it receives bytes it cannot make sense of which is usually a blessing since a silent misinterpretation of data would be far more dangerous than a clear error.

This is exactly why the earlier note about every producer and consumer of a topic agreeing on one serialization format matters so much. A consumer has no way to guess the right format on its own. It has to be told and it has to match.

---

## 4. The Two Threads Running Inside Every Consumer

A consumer is not doing just one thing at a time even though your application code looks like a single simple loop calling poll repeatedly. A background thread is quietly doing something else at the same time without your code ever touching it directly.

![A main thread running the poll loop and processing batches while a separate background heartbeat thread continuously sends heartbeats to the group coordinator confirming the consumer is still alive](../images/kafka-a-to-z-consumer/1788853513378-591305246.png)

*Your poll loop can be busy processing a batch while a completely separate thread keeps telling the coordinator this consumer is still here.*

That background thread sends periodic heartbeats to the group coordinator letting it know this consumer instance is still alive and still part of the group. This is exactly how the coordinator notices when a consumer has actually crashed or lost network connectivity.

session.timeout.ms controls how long the coordinator waits without receiving a heartbeat before deciding a consumer is gone and triggering a rebalance to hand its partitions to someone else in the group.

> **A healthy heartbeat does not mean your code is actually working**
> 
> The background heartbeat thread can keep confirming a consumer is alive even while your main thread is stuck in an infinite loop a deadlock or simply painfully slow processing. Being alive and being useful are two different things and this split threading design is exactly why Kafka needs a second separate safeguard covered next.

---

## 5. When A Consumer Looks Alive But Isn't

Because heartbeats run on their own thread a consumer can appear perfectly healthy to the group coordinator while its main thread is completely stuck processing a single batch that never seems to finish.

![A timeline where poll returns a batch, processing takes too long and exceeds max.poll.interval.ms, and the coordinator assumes the consumer is stuck and triggers a rebalance](../images/kafka-a-to-z-consumer/1788853513460-906649160.png)

*This is a separate safeguard from session.timeout.ms. It specifically catches a consumer whose heartbeat looks fine but whose actual processing has stalled.*

max.poll.interval.ms sets a maximum amount of time allowed between two consecutive calls to poll. If your code takes longer than this to finish processing one batch and call poll again the coordinator assumes something is genuinely wrong and removes that consumer from the group.

This distinction between session.timeout.ms watching the heartbeat thread and max.poll.interval.ms watching the actual poll loop trips up a lot of people the first time they hit it. A consumer doing unusually slow processing per batch can get kicked out of its group even though its heartbeats never stopped.

Logs showing a rebalance with no corresponding crash or restart anywhere are the classic fingerprint of this exact situation. Checking how long the last batch took to process before jumping to any other explanation saves real debugging time.

The honest fix when this happens is rarely raising the timeout blindly. It is usually reducing max.poll.records so each batch is smaller and faster to process or moving genuinely slow work like a network call out of the tight processing loop entirely.

---

## 6. What Happens The Moment You Call Subscribe

Calling subscribe does not immediately hand your consumer any partitions to read. It kicks off a short join process with the group coordinator that has to finish before the very first call to poll can return any real data.

The consumer first discovers which broker is currently acting as coordinator for its consumer group then sends a join request identifying itself and the topics it wants to read.

The coordinator waits briefly for every member of the group to check in then decides how to split the group's partitions across all of them using whichever assignment strategy the group is configured to use, a topic covered in full in the next lesson on consumer groups.

Only once this assignment finishes does the consumer know which specific partitions it owns and where to start reading from each one, either from a previously committed offset or from whatever auto.offset.reset dictates for a brand new group.

This entire handshake usually finishes in a small fraction of a second on a healthy cluster. It becomes noticeable mainly during a rebalance triggered by a consumer joining or leaving since every member briefly pauses consuming while the group re-coordinates.

The full mechanics of how that split actually happens across a group of consumers and what changed with cooperative rebalancing are exactly what the next topic covers in depth.

---

## 7. Handling A Message That Keeps Failing

Sooner or later a consumer encounters one specific message that its processing code simply cannot handle. Maybe it is malformed. Maybe it triggers a bug. Naively retrying it forever blocks that partition from making any further progress at all.

A common pattern called a dead letter topic solves this cleanly. After a message fails processing some fixed number of times the consumer gives up on it, publishes a copy of it into a separate dead letter topic for later inspection, and commits past it so the rest of the partition can keep moving.

This trades perfect delivery for overall system health. One consistently poisonous message no longer has the power to stall every other message queued up behind it in the same partition.

Deciding how many retries is enough before giving up is a judgment call specific to each workload. Too few risks giving up on messages that would have succeeded with a bit more patience. Too many risks a slow partition stuck retrying the same failure repeatedly.

> **A dead letter topic needs its own attention not just a place to hide problems**
> 
> A dead letter topic that nobody ever looks at is really just a slower more expensive way to silently lose data. Treating it as a real queue that a team monitors and periodically reviews is what actually makes this pattern worth the extra complexity it adds.

---

## 8. Key Consumer Configuration That Actually Matters

- max.poll.records caps how many records one call to poll can return at most
- fetch.min.bytes and fetch.max.wait.ms shape the latency versus efficiency tradeoff on the read side
- session.timeout.ms decides how quickly the coordinator notices a genuinely dead consumer
- max.poll.interval.ms decides how much processing time between polls is tolerated before a consumer is considered stuck

A sensible starting point is Kafka's own defaults which are reasonable for a large share of ordinary workloads. Tuning any of these deliberately only really pays off once real monitoring shows a specific concrete problem such as climbing lag or unexpected rebalances.

Lag from the previous topic and the frequency of rebalances are together the two clearest external signals that one of these settings genuinely needs adjusting rather than a guess made ahead of any real evidence.

Changing several of these settings at once without understanding each one individually is a common way to trade one problem for a different and sometimes worse one. Adjust one setting at a time and watch what actually changes.

---

## 9. Subscribing Versus Manually Assigning Partitions

Most consumers call subscribe naming one or more topics and let Kafka's own group coordinator decide which specific partitions this consumer instance is responsible for as part of a consumer group covered in full in the next topic.

A consumer can instead call assign to manually claim specific partitions by number without joining a consumer group or triggering any rebalancing logic at all. This hands full control to your own application code.

Manual assignment fits specialized cases such as a tool that always needs to read every partition of a topic by itself regardless of what other consumers exist or a system that wants to implement its own custom coordination logic instead of relying on Kafka's built in group protocol.

For the overwhelming majority of ordinary applications subscribing and letting Kafka manage group membership and partition assignment automatically is the right default. Manual assignment gives up real conveniences in exchange for control most consumers never actually need.

---

## 10. Consumer Threading Models In Practice

A single consumer instance is generally not thread safe for calling poll from multiple threads at once which surprises engineers coming from other messaging systems built differently.

The most common pattern runs exactly one consumer instance per thread with each thread handling its own poll loop independently. Scaling up processing power means running more consumer instances often as separate threads or entirely separate processes rather than sharing one consumer instance across many worker threads.

Some applications separate the fast act of polling from the potentially slow act of processing by handing each fetched batch off to a separate worker pool to process while the polling thread quickly goes back to calling poll again. Done carelessly this can accidentally violate the max.poll.interval.ms expectation if commits end up tied to work that has not actually finished yet.

Whichever model a team chooses the underlying rule stays the same. The thread actually calling poll has to keep calling it often enough to satisfy max.poll.interval.ms regardless of how the real processing work gets organized around it.

A simple single threaded consumer per partition is genuinely the right choice for most workloads. Reach for a more complex threading model only once real measurements show that simple approach cannot keep up.

---

## 11. Common Consumer Mistakes

- Doing slow work like a blocking network call directly inside the poll loop and triggering unexpected rebalances
- Sharing one consumer instance unsafely across multiple threads calling poll concurrently
- Setting max.poll.records too high for how long each record actually takes to process
- Confusing session.timeout.ms and max.poll.interval.ms when diagnosing an unexpected rebalance

Every one of these shows up as the same confusing symptom from the outside. A consumer that seemed to be working suddenly gets kicked out of its group and a rebalance fires with no obvious crash or error anywhere in the logs.

Checking these four points first before assuming a deeper Kafka level bug saves a lot of wasted investigation time since the actual cause is almost always sitting in application code rather than in the broker or client library itself.

---

## 12. Quick Answers To The First Questions

#### 1. Does a consumer need to call poll on a fixed schedule

No fixed schedule is required. Calling it again as soon as your code is ready for more data is the normal pattern. The only real constraint is not exceeding max.poll.interval.ms between calls.

#### 2. What happens if poll is called but no partitions are currently assigned

It simply returns no records and waits, which commonly happens for a moment right after a consumer joins a group and is still waiting for the coordinator to finish assigning it any partitions.

#### 3. Can a single consumer read from more than one topic at once

Yes. Subscribing to multiple topic names at once is fully supported and poll will return records from whichever of those topics currently has data ready across this consumer's assigned partitions.

#### 4. Is a higher max.poll.records always better for throughput

Not automatically. A larger batch means more time spent processing between polls which raises the real risk of exceeding max.poll.interval.ms if per record processing is not correspondingly fast.

#### 5. Does the background heartbeat thread ever call poll itself

No. It only sends heartbeats to the coordinator. Fetching and returning actual records only ever happens through your own thread explicitly calling poll.

#### 6. What is the difference between fetch.min.bytes and max.poll.records

fetch.min.bytes controls the network conversation between the consumer and the broker before a response is even sent. max.poll.records controls how many of the records already sitting in the client's local buffer one call to poll hands to your code at once. They operate at two different layers.

#### 7. Can a consumer skip ahead and ignore messages it does not care about

Yes, by filtering inside application code after poll returns or by seeking past a range on purpose. Kafka itself has no concept of a consumer selectively ignoring messages by content since it only deals in raw bytes and offsets.

#### 8. Does closing a consumer cleanly matter

Yes. A clean close lets the consumer leave its group gracefully and often triggers a faster rebalance than waiting for session.timeout.ms to notice it is gone, which is why shutting down a consumer properly rather than just killing its process is worth doing.

#### 9. Can a consumer read messages faster than it commits offsets

Yes, this is completely normal. Committing does not need to happen after every single message. Batching several processed messages before one commit call is a common and reasonable way to reduce commit overhead.

#### 10. Is it possible for two different applications to accidentally use the same consumer group id

Yes and this is a real operational hazard. Kafka has no way to know two unrelated applications sharing a group id were not meant to split work between them, so they end up competing for the same partitions instead of each seeing every message.

---

**Key Takeaways**

- A consumer only ever receives data by actively calling poll. Nothing arrives on its own and a consumer that stops calling poll effectively stops consuming.
- fetch.min.bytes and fetch.max.wait.ms shape the same latency versus efficiency tradeoff on the read side that batch.size and linger.ms shape on the producer side.
- A background thread sends heartbeats independently of your main poll loop, which is exactly why a consumer can look alive while its actual processing has stalled.
- session.timeout.ms catches a genuinely dead consumer through missing heartbeats. max.poll.interval.ms separately catches a consumer whose processing between polls has stalled even with healthy heartbeats.
- Subscribing lets Kafka manage group membership and partition assignment automatically. Manual assignment trades that convenience for full control and fits only specialized cases.
- A consumer instance is not safe to call poll from multiple threads at once. Scaling processing power means running more consumer instances rather than sharing one across threads.
- Calling subscribe kicks off a join and assignment handshake with the group coordinator before any real data flows. A dead letter topic pattern keeps one poisonous message from stalling an entire partition behind it.

