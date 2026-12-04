# Producer batching

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-producer-batching

Producer architecture already introduced the accumulator holding a queue of batches per partition. Sending messages already showed how one record joins an existing batch or starts a fresh one. This topic finally covers how to actually tune that whole mechanism well.

Batching is genuinely the single biggest lever most teams have for improving Kafka producer throughput. Understanding exactly how to turn that lever is worth far more than memorizing any one specific default value.

None of what follows requires a deep background in performance engineering. It requires a willingness to actually measure real behavior rather than guess at a good configuration value from intuition alone.

---

## 1. What Producer Batching Means Here

This topic is about the two settings actually controlling batch behavior and how to choose real values for them rather than the internal data structure already covered elsewhere.

In plain terms think of this topic as learning to actually turn the dial rather than just knowing the dial exists. The earlier topics told you what a batch is. This one tells you how big to make it and how long to wait for it to fill.

Every section below builds toward one concrete repeatable workflow you can apply directly to any producer you happen to be tuning.

---

## 2. The Two Triggers That Close A Batch

A batch never stays open forever. Exactly one of two independent triggers closes it and hands it off to the Sender thread whichever one fires first.

![batch.size being reached first closing and sending the batch or linger.ms being reached first closing and sending the batch instead](../images/kafka-a-to-z-producer-batching/1789193339183-878982535.png)

*Neither trigger waits for the other. A batch closes the instant either condition is satisfied regardless of what the other one currently reads.*

batch.size caps how many bytes of serialized records a single batch is allowed to hold. A busy partition receiving a steady stream of records typically fills this limit quickly and rarely ever needs linger.ms to close a batch at all.

linger.ms caps how long a batch waits before closing regardless of how full it currently is. A quiet partition that never fills batch.size still eventually sends whatever it has once this timer runs out.

Setting both together applies exactly the same philosophy the topic retention topic already used for retention.ms and retention.bytes. It protects a producer against both a busy traffic pattern and a quiet one using the same two complementary limits.

---

## 3. The Real Latency Versus Throughput Curve

Raising linger.ms is not a purely positive change. It trades a small amount of added latency for a real throughput gain and that tradeoff follows a specific curve worth understanding rather than guessing at.

![linger.ms at zero giving the lowest latency and weakest batching. A moderate increase gives a small latency cost for much better batching. A very high increase gives diminishing batching gains for a real added latency cost](../images/kafka-a-to-z-producer-batching/1789193339569-274044917.png)

*The biggest batching improvement usually comes from the very first small increase away from zero. Going much further tends to buy far less for a much bigger latency cost.*

At linger.ms set to zero a producer sends a batch the instant the Sender thread is free to pick it up. This minimizes latency but also minimizes how many records typically end up sharing one batch together.

Raising linger.ms even modestly (often just a handful of milliseconds) lets meaningfully more records accumulate into each batch since real traffic almost always has enough natural arrival gaps for a short wait to genuinely help.

Pushing linger.ms far higher eventually stops helping much since batch.size itself becomes the limiting factor again long before the longer wait actually matters. The added latency cost keeps growing the whole time regardless.

---

## 4. How Message Size Changes The Picture

batch.size is measured in bytes rather than message count which means the same byte limit behaves very differently depending on how large individual messages actually are.

![Small messages fitting many at once under batch.size compared to large messages fitting only a handful under the exact same byte limit](../images/kafka-a-to-z-producer-batching/1789193339735-875667400.png)

*The same batch.size value can mean dozens of small messages per batch or only a few large ones. This is worth accounting for explicitly rather than assuming one universal number fits every workload.*

A topic carrying small compact records (brief status updates for example) can pack many messages into a single batch under a modest batch.size getting strong batching efficiency without needing a particularly large limit at all.

A topic carrying large records (full documents or images for example) fits far fewer messages under the same byte limit and may genuinely need a larger batch.size to get any meaningful batching benefit at all.

> **A single very large message can still exceed batch.size on its own**
> 
> If one individual serialized record is already larger than the configured batch.size that record simply becomes its own batch by itself. This is expected behavior rather than an error and is worth remembering when a workload mixes both large and small messages together on the same topic.

---

## 5. Measuring Real Batching Efficiency

Tuning either setting well requires actual measurement rather than guessing since a producer exposes exactly the metrics needed to see real batching behavior directly.

![batch-size-avg and records-per-request-avg metrics together forming the real batching efficiency picture](../images/kafka-a-to-z-producer-batching/1789193339672-171663827.png)

*These two numbers together answer the only question that actually matters. Are records genuinely accumulating together or is each batch still holding close to just one record.*

batch-size-avg reports the actual average size of batches being sent. It lets you see directly whether real traffic is filling anywhere close to your configured batch.size or falling far short of it consistently.

records-per-request-avg reports how many individual records typically end up sharing one network request. A number close to one is the clearest possible sign that batching is barely happening at all regardless of what your configuration technically allows.

Watching both metrics together before and after any tuning change is the only reliable way to actually confirm a change helped rather than assuming it did purely because the configuration itself looks more generous on paper.

---

## 6. A Concrete Tuning Workflow

Tuning batching well follows the same iterative measurement driven loop regardless of the specific workload involved.

![Measuring current batching metrics adjusting linger.ms or batch.size then remeasuring under real traffic and repeating the cycle](../images/kafka-a-to-z-producer-batching/1789193339800-956677705.png)

*This loop repeats as many times as needed rather than being a one time exercise performed once and forgotten.*

Start by measuring current batching metrics under real production or realistic staging traffic rather than a synthetic benchmark since actual traffic patterns rarely match an artificial test exactly.

Make one small deliberate change at a time. Typically raising linger.ms first delivers the largest single improvement for the smallest configuration change. Remeasure before making any further adjustment.

Stop once records-per-request-avg and batch-size-avg both show diminishing further improvement relative to the added latency cost. This is exactly the point the earlier curve section already described as where the real gains start running out.

---

## 7. Batching Interacts With Partition Count

The producer architecture topic already explained that the accumulator holds a separate batch queue per partition. This has a direct real consequence for batching efficiency worth spelling out clearly.

Spreading the exact same total traffic volume across more partitions means each individual partition's batch queue receives proportionally less traffic. Each batch then takes longer to fill under the same batch.size and linger.ms settings.

This effect compounds precisely with cardinality the partition key topic already discussed. A key with genuinely high cardinality spread across many partitions can still end up with weaker batching per partition than the same total traffic concentrated onto fewer partitions.

This is exactly the same interaction the topic partitions topic already flagged when it warned that padding partition count well beyond what real throughput actually needs thins out producer batching. Fixing batching efficiency sometimes genuinely means revisiting partition count rather than only these two settings.

This is exactly why the layer by layer diagnosis approach the producer architecture topic already recommended is worth applying here too. A batching problem can genuinely originate from a partition count decision made much earlier rather than from either of these two settings alone.

This connection is easy to miss the first time since batching and partition count feel like completely unrelated concerns on the surface even though they genuinely interact this closely underneath.

---

## 8. Batching And The Idempotent Producer Together

The idempotent producer topic later in this module covers the sequence number mechanism idempotence depends on. It is worth a brief mention here since batching and idempotence interact in a subtle way.

Each record inside a batch still receives its own individual sequence number even though the whole batch travels together as one network request. The broker tracks and deduplicates at the individual record level rather than at the batch level.

This precise mechanism is covered again in far more depth in the idempotent producer topic itself. It is enough for now to simply know the interaction exists and causes no real conflict between the two features.

This means batching and idempotence combine cleanly without any real tension between them. Tuning batch.size and linger.ms freely never risks breaking the exactly once delivery guarantee idempotence provides.

This is worth stating clearly since it removes one potential source of hesitation a team might otherwise feel about tuning batching aggressively once idempotence is already enabled on a producer.

---

## 9. A Worked Example Tuning A Real Producer

A team running a producer sending small order update events notices records-per-request-avg sitting close to one despite genuinely high traffic volume and decides to tune batching deliberately.

This is exactly the same order update stream this module has followed throughout so the small message size context from earlier in this topic already applies directly here too.

Checking their current configuration reveals linger.ms is still at its default of zero. Raising it to five milliseconds and remeasuring under the same real traffic shows records-per-request-avg jump from close to one up to around fifteen.

This jump alone confirms the diagnosis was correct before the team even considers whether a further increase is worth trying at all.

Trying a further increase to fifty milliseconds shows only a small additional improvement in batching while the team's own latency requirements start to feel the added wait meaningfully. They settle on the smaller five millisecond value instead.

This single small change of five milliseconds of added linger.ms delivers most of the available throughput improvement while keeping added latency small enough that nothing downstream actually notices the difference.

---

## 10. Batching Under Compression Awareness

Since the compression topic right after this one goes into full depth on compression itself this section simply flags the one fact worth carrying forward from batching into that topic.

A larger better filled batch gives a compression algorithm more repeated patterns to actually work with which generally produces a meaningfully better compression ratio than compressing many small thin batches separately.

A team optimizing purely for network bandwidth or storage cost specifically should keep this connection in mind since the biggest available win might come from batching tuning rather than from choosing a different compression algorithm entirely.

This means tuning batching well before ever touching compression settings is usually the right order of operations since a batching improvement often improves compression efficiency almost for free without any separate compression specific tuning at all.

---

## 11. Common Producer Batching Mistakes

- Assuming batch.size alone controls batching without ever checking or adjusting linger.ms at all
- Raising linger.ms far beyond the point of diminishing returns without ever measuring whether it actually kept helping
- Never checking real batching metrics and assuming a generous configuration automatically means batching is actually happening
- Applying one universal batch.size value across topics with wildly different message sizes without accounting for the difference

Every one of these traces back to treating batching configuration as a set once fact rather than something worth actually measuring against real traffic and revisiting periodically.

Reviewing this list alongside a producer's real metrics during any performance investigation catches most of these before chasing a much more complicated explanation for the exact same underlying throughput problem.

---

## 12. Quick Answers To The First Questions

#### 1. Does increasing batch.size alone help if linger.ms stays at zero

Only for a genuinely busy partition that would fill a larger batch.size quickly anyway. A quiet partition still closes its batch the instant the Sender thread checks in since linger.ms at zero never gives it a real chance to accumulate more.

#### 2. Is there a maximum reasonable value for linger.ms worth ever setting

Most real workloads rarely benefit from going much beyond a few hundred milliseconds at most. Values far beyond that usually mean the actual bottleneck lies somewhere else entirely rather than in batching itself.

#### 3. Is there a single universally correct linger.ms value every producer should use

No. The right value depends entirely on a specific workload's actual traffic pattern and latency tolerance. This is exactly why the measurement driven workflow in this topic matters more than copying a number from somewhere else.

#### 4. Does batching affect message ordering in any way

No. Batching only changes when and how records are grouped for sending. It has no effect on the ordering guarantees already covered in the message ordering topic which come entirely from partitioning and idempotence.

#### 5. Can different producer instances in the same application use different batching settings

Yes exactly the same pattern the KafkaProducer topic already covered for running multiple instances tuned differently. A high volume stream and a low volume critical stream can reasonably use different linger.ms values entirely.

#### 6. Does linger.ms apply per partition or once across an entire producer

Per partition. Each partition's batch queue runs its own independent linger.ms timer starting from whenever its own current batch first received a record rather than sharing one single clock across the whole producer.

#### 7. Does compression interact with these two settings

Yes directly since compression happens once per whole batch rather than per record. A larger better filled batch generally compresses more efficiently which the compression topic right after this one covers in full depth.

#### 8. Does batching ever fail entirely if buffer.memory runs out before a batch closes

This is exactly the backpressure scenario the producer architecture topic already described. A full buffer blocks new records from being appended at all regardless of how the batch itself is progressing toward closing.

#### 9. Should batching settings ever be revisited after they were tuned once

Yes. A workload's traffic pattern and message size can both drift meaningfully over time. This is exactly why the tuning workflow in this topic is worth treating as a periodic check rather than a one time exercise.

---

**Key Takeaways**

- A batch closes the instant either batch.size or linger.ms is reached whichever trigger fires first.
- Setting both together protects a producer against both busy and quiet traffic patterns using the same complementary logic the retention topic already applied to its own two limits.
- Raising linger.ms trades a small amount of latency for real batching improvement with the biggest gain usually coming from the very first small increase away from zero.
- batch.size is measured in bytes so the same configured value behaves very differently depending on how large individual messages actually are.
- batch-size-avg and records-per-request-avg together reveal whether real batching is actually happening rather than only theoretically possible under the current configuration.
- Tuning batching well follows a measurement driven loop of measuring adjusting and remeasuring rather than a single one time configuration decision.
- A single very large message can exceed batch.size entirely on its own and simply becomes its own batch which is expected rather than an error.
- Batching never affects message ordering on its own since ordering comes entirely from partitioning and idempotence covered in earlier topics.

