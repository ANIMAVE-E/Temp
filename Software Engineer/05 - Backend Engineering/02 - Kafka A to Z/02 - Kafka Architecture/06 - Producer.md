# Producer

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-producer

A producer has been mentioned in every single topic so far as the thing that writes messages into Kafka. That description was always true and always incomplete. A real producer does five separate jobs before a single byte ever leaves your application.

This topic opens up everything that happens between calling send in your code and a message actually landing safely on a broker's disk. None of it is magic. All of it is configurable and every one of those configurations has real consequences.

---

## 1. What A Producer Actually Sends

A producer call bundles up more than just a raw value. A full record includes a topic name an optional key an optional value optional headers and a timestamp all traveling together as one unit.

The key and value both start out as whatever object your application code is working with such as a plain object a string or a class instance. Neither one is sent over the network in that form since Kafka only ever moves raw bytes.

A serializer is the piece of code responsible for turning that application level object into bytes on the way out. A matching deserializer on the consumer side has to agree on the exact same format or the bytes coming back out will not make sense.

> **Kafka does not care what format you choose**
> 
> JSON plain strings Avro and Protobuf are all common choices and Kafka is completely indifferent between them. The only rule that actually matters is that every producer writing to a topic and every consumer reading from it agree on the same serialization format. Mixing formats on the same topic without a very deliberate migration plan is asking for trouble.

---

## 2. Following A Message Through The Producer Pipeline

Calling send does not throw a message onto the network immediately. It walks through several stages inside the producer's own process first.

![Application code calling producer send passes through a serializer then a partitioner then a per partition batch buffer then compression before finally being sent to the partition leader](../images/kafka-a-to-z-producer/1788853315068-914261892.png)

*Four stages happen entirely inside your own application process before a single byte reaches the network.*

After serialization decides the partitioner decides which partition this record belongs in exactly the way the earlier partition topic described using a key's hash or a rotation strategy for keyless records.

The record then lands in a batch buffer dedicated to that specific partition rather than going out on the network by itself. Compression runs on that whole accumulated batch right before it finally leaves the process.

Understanding this pipeline matters because most of the interesting producer configuration lives inside these stages rather than in the network call at the very end. Batching and compression in particular are where real throughput gains or losses happen.

---

## 3. Batching And The Linger Tradeoff

Sending every single message the instant your code calls send would be wasteful. Each network round trip carries fixed overhead regardless of how much data rides along with it so sending many tiny messages one at a time wastes most of that overhead on nearly empty trips.

![Three messages sitting in a batch buffer for partition two waiting until either batch size is reached or linger.ms elapses before the whole batch is sent to the broker](../images/kafka-a-to-z-producer/1788853315542-501129180.png)

*A batch goes out the moment either condition is met. Whichever one happens first wins and the wait ends there.*

batch.size sets an upper limit on how large one batch is allowed to grow before it gets sent regardless of how long it has been waiting. linger.ms sets a maximum amount of time a batch will wait hoping more messages arrive to fill it further.

A linger.ms of zero sends almost immediately which minimizes latency per message and sacrifices the efficiency that comes from larger batches. A slightly higher linger.ms such as five or ten milliseconds often dramatically improves throughput at a barely noticeable cost in per message delay.

This is a genuine dial rather than a setting with one universally correct value. A system prioritizing the lowest possible latency per message leans linger.ms toward zero. A system prioritizing maximum throughput under heavy load leans it higher on purpose.

---

## 4. Compression: Trading CPU For Network

A producer can compress an entire batch before sending it which shrinks the amount of data traveling over the network and sitting on a broker's disk at the cost of spending CPU time compressing and later decompressing it.

- gzip compresses the most but costs the most CPU time doing it
- snappy is fast and lighter on CPU with a more modest compression ratio
- lz4 sits in a similar fast and light category to snappy with slightly different tradeoffs
- zstd offers a strong balance of compression ratio and speed and has become a common modern default

Compression happens once per batch on the producer side and gets undone once per batch on the consumer side which means a larger batch size actually improves the compression ratio too since there is more repeated structure for the algorithm to find patterns in.

A producer sending already compressed data such as images or video should generally skip Kafka level compression entirely since compressing already compressed bytes wastes CPU for close to zero additional size reduction.

---

## 5. Acks: How Sure Do You Need To Be

The acks setting decides how much confirmation a producer waits for before considering a write successful and this single setting has more influence over durability than almost anything else a producer controls.

![A producer sending a message with three possible acks settings, acks zero returning instantly with no confirmation, acks one waiting for the leader, and acks all waiting for every in sync replica](../images/kafka-a-to-z-producer/1788853315335-139757187.png)

*Each step down this list trades some speed for a stronger durability guarantee. There is no single correct answer for every workload.*

acks set to zero means the producer does not wait for any confirmation at all and simply assumes success the moment the request leaves. This is the fastest option and the only one that can silently lose a message with no error raised anywhere.

acks set to one waits for the partition's leader broker to write the message before confirming success. If that leader crashes before followers replicate the message the write can still be lost even though the producer already received a success response.

acks set to all waits for every broker in the current in sync replica set to confirm the write before responding to the producer. This is the strongest guarantee Kafka offers on the producer side and it directly ties back to the min.insync.replicas topic setting covered earlier in this series.

> 💡 **acks all does not mean waiting for every single replica ever assigned**
> 
> A common misreading of acks all assumes it waits for every replica the topic was ever configured with including ones that have fallen out of sync. It actually only waits for whichever replicas are currently in the in sync replica set at that moment. A partition that has temporarily shrunk down to fewer in sync replicas due to a slow follower still satisfies acks all with fewer confirmations than its full replication factor would suggest.

---

## 6. Retries And The Order Problem

Network blips broker restarts and temporary unavailability are a normal part of running any distributed system and a producer needs a sensible way to handle a send that fails on the first attempt.

![A producer's first two send attempts failing because the broker is unreachable followed by a third attempt succeeding and the delivery callback finally firing](../images/kafka-a-to-z-producer/1788853315609-881440042.png)

*Retries with backoff between attempts are the normal path for a temporary failure. Most sends that eventually succeed do so within the first couple of retries.*

Retries introduce a subtle danger of their own around ordering. If a producer has multiple requests in flight at once and an earlier one fails and retries while a later one succeeds on the first try messages can arrive at the broker out of the order your application originally sent them in.

The setting max.in.flight.requests.per.connection controls how many unacknowledged requests a producer allows at once. Setting it to one guarantees strict ordering at the cost of some throughput since a producer can no longer have several requests racing ahead in parallel.

> **Idempotence solves this more elegantly than a strict limit does**
> 
> Enabling the idempotent producer covered next actually allows Kafka to preserve ordering correctly even with several requests in flight at once by tracking sequence numbers per partition. Modern Kafka clients default to idempotence being enabled specifically so teams do not have to sacrifice throughput just to avoid this reordering risk.

---

## 7. The Idempotent Producer

Retries also introduce a second danger separate from ordering. If a producer's request actually succeeded on the broker but the acknowledgment got lost on the way back the producer has no way to know that and will retry sending the exact same message again.

![A producer with id 100 sending a message with sequence 5, losing the acknowledgment to a network blip, retrying the same sequence 5, and the broker recognizing the duplicate and discarding it while still returning the original acknowledgment](../images/kafka-a-to-z-producer/1788853315444-610493938.png)

*The broker remembers the last sequence number it accepted per producer per partition. A retried duplicate gets recognized and safely dropped instead of written twice.*

An idempotent producer solves exactly this. Kafka assigns the producer a unique producer id and the producer attaches a steadily increasing sequence number to every message it sends per partition.

When a retried message arrives carrying a sequence number the broker has already seen and already written for that producer id the broker recognizes it as a duplicate and discards it while still returning a successful acknowledgment so the producer's own retry logic is satisfied.

This closes the exact duplicate write gap that plain retries leave open all without requiring the application code to track anything extra itself. Enabling idempotence is close to a free durability upgrade for the overwhelming majority of producers.

---

## 8. Three Ways To Actually Call Send

Kafka's producer client offers more than one way to call send and picking the wrong one for your situation is a common source of accidentally silent failures or accidentally blocked application code.

### 8.1 Fire And Forget

The simplest pattern calls send and never looks at the result at all. This is fast and simple to write and it means any failure on that particular message disappears completely unnoticed by your application.

Fire and forget is a reasonable choice only for data where losing an occasional message truly does not matter such as some kinds of high volume metrics or logging where a gap is tolerable.

### 8.2 Synchronous Send

Calling get on the result returned by send blocks the calling code until that specific message is fully acknowledged or fails. This is the easiest pattern to reason about and also the slowest since every message waits in line for the one before it.

Synchronous send is rarely the right default for high throughput producers though it remains useful for simple scripts or for the final message before a graceful shutdown where waiting for certainty matters more than speed.

### 8.3 Asynchronous Callback

Attaching a callback to send lets the producer keep moving on to the next message immediately while still being notified later whether that specific earlier message succeeded or failed. This pattern captures nearly all of the speed of fire and forget while still catching failures.

Most real production producers use this callback pattern as their default specifically because it avoids both the silent failures of fire and forget and the throughput cost of blocking on every single message.

---

## 9. Choosing A Key Strategy That Won't Bite You Later

The partition topic already covered how a key deterministically hashes to one partition. Choosing what to actually use as that key is a design decision worth its own dedicated thought.

A natural business identifier such as a customer id or an order id is the most common choice since it keeps every event about that same entity landing in the same partition and therefore staying in order relative to each other.

A key chosen carelessly can create a hot partition problem where one particular key value produces far more traffic than every other key combined. A single extremely active customer id or a shared default value used by mistake across many unrelated records can overload one partition while every other partition sits nearly idle.

> **A hot partition cannot be fixed by adding more consumers**
> 
> Adding more consumer instances to a group does nothing for a hot partition problem since Kafka can never split the work of one single partition across more than one consumer within a group. The only real fixes are choosing a better key that spreads traffic more evenly or accepting that specific hot key needs different handling entirely, such as its own dedicated topic.

There is no key strategy that fits every situation perfectly. The right approach is picking a key that reflects the actual ordering your downstream consumers genuinely need and checking early whether that choice risks concentrating too much traffic onto too few partitions.

---

## 10. Producer Timeouts And Backpressure

A producer's batch buffer is not infinite. buffer.memory sets a hard ceiling on how much unsent data a producer is allowed to hold in memory across every partition it is currently writing to.

If a producer is generating messages faster than the network and brokers can absorb them that buffer eventually fills up completely. At that point a new send call blocks waiting for room to free up rather than failing immediately.

max.block.ms caps how long a send call is willing to wait for that room before giving up and throwing an error back to your application code instead of blocking forever.

This is Kafka's version of backpressure on the producer side. A struggling cluster or a saturated network naturally slows down how fast an application can keep producing rather than allowing an unbounded pile of unsent data to build up silently in memory.

---

## 11. Common Producer Mistakes

- Using acks set to zero or one for data that genuinely cannot afford to be lost
- Sending every message without a key when related messages actually need to stay in order
- Ignoring delivery callbacks and never noticing when sends are actually failing
- Leaving linger.ms at zero under heavy load and missing an easy throughput improvement

The delivery callback deserves special attention here. A producer's send call can return immediately without the message actually being confirmed yet and the only reliable way to know whether that particular message ultimately succeeded or failed is checking the callback tied to it.

A surprising number of real production incidents trace back to a producer silently swallowing send failures because nobody ever wired up that callback to log or alert on errors.

---

## 12. Quick Answers To The First Questions

#### 1. Does a producer need to know how many partitions a topic has

A producer's client library fetches a topic's partition count automatically as part of connecting to the cluster. Application code does not need to hardcode or manually track that number itself.

#### 2. Can a single producer write to many different topics

Yes. A single producer instance can send messages to any topic it has permission to write to. There is no rule limiting one producer to one topic.

#### 3. What happens to a batch if the leader for its partition changes mid send

The producer's client library detects the leadership change and automatically resends the batch to the new leader without requiring any code change on your part.

#### 4. Is idempotence the same thing as exactly once delivery

No. Idempotence prevents a single producer from creating duplicates through its own retries. Full exactly once semantics across an entire pipeline additionally requires transactions which a later topic in this series covers in depth.

#### 5. Does compression happen per message or per batch

Per batch. Kafka compresses the entire accumulated batch as one unit right before sending which is also why a larger batch size tends to compress more effectively than many small ones would.

#### 6. Can a producer target a specific partition directly instead of relying on a key

Yes. Most client libraries allow explicitly specifying a partition number on send which bypasses the partitioner entirely. This is uncommon and generally reserved for specialized use cases where the application itself needs full manual control over placement.

#### 7. Does enabling idempotence slow a producer down

The overhead is small enough that modern Kafka versions enable it by default. It requires acks to be set to all and a small amount of extra bookkeeping per partition which is a reasonable tradeoff for the durability it provides.

#### 8. What happens to buffered messages if a producer process crashes

Anything still sitting unsent in the producer's own memory buffer is lost since it never made it to a broker at all. This is exactly why relying on delivery callbacks or synchronous sends for critical messages matters more than assuming buffered data is somehow safe.

---

**Key Takeaways**

- A producer serializes partitions batches and optionally compresses a record before it ever reaches the network. Most useful producer configuration lives inside these stages.
- batch.size and linger.ms together control the tradeoff between per message latency and overall throughput. Neither setting has one universally correct value.
- acks decides how much confirmation a producer waits for. acks all ties directly into a topic's min.insync.replicas setting for its actual durability guarantee.
- Retries risk both reordering and duplicate writes. max.in.flight.requests.per.connection controls the first risk while the idempotent producer elegantly solves the second.
- The idempotent producer uses a producer id and per partition sequence numbers so a broker can recognize and safely discard a retried duplicate without any extra application code.
- buffer.memory and max.block.ms give a producer natural backpressure so a struggling cluster slows an application down instead of letting unsent data pile up without limit.
- Asynchronous send with a callback captures most of fire and forget's speed while still catching failures, which is why it is the default pattern for most real production producers.
- A carelessly chosen key can create a hot partition that no amount of extra consumers can fix. Pick a key that reflects real ordering needs and spreads traffic reasonably evenly.

