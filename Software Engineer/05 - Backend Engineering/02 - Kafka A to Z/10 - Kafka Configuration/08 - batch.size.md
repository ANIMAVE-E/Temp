# batch.size

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-batchsize

batch.size is the producer setting that caps how many bytes a single batch can hold before it counts as full. What unit does this cap actually use. Bytes and not a record count. That detail surprises plenty of people the first time they look closely.

linger.ms just covered the time half of this same batching pipeline. This topic finishes the picture by covering the size half in its own full depth.

Reading that topic first makes the mental model behind this one click into place immediately.

Producer configuration already named batch.size as part of the performance group alongside linger.ms and buffer.memory. This is where it finally gets its dedicated treatment.

Nothing in this topic touches failure handling. Every idea here applies to a producer sending data exactly as intended.

---

## 1. What A Batch Buffer Actually Is

Kafka reserves a separate buffer per partition. batch.size sets the byte ceiling on how much serialized data that specific buffer can hold before it counts as full.

![A per partition buffer accumulating serialized records one after another with its capacity measured in bytes rather than record count](../images/kafka-a-to-z-batchsize/1789333341530-837602846.png)

*Three records or thirty records could fill the exact same buffer since what actually matters is total byte size and not how many records contributed to it.*

A tiny record and a large record consume that byte budget very differently. That is exactly why record size matters so much when choosing this setting.

---

## 2. A Full Batch Skips The linger.ms Wait Entirely

The moment a batch actually fills up to batch.size it gets sent immediately no matter how much time is left on that batch's linger.ms countdown.

![A batch buffer reaching batch size and being sent immediately with the linger ms wait skipped entirely](../images/kafka-a-to-z-batchsize/1789333342141-803080584.png)

*Fullness always wins the race. linger.ms only ever matters for a batch that never actually gets there on its own.*

> 💡 **Think**
> 
> A producer sets linger.ms to 50 but traffic is heavy enough that batches routinely fill up in under 5 milliseconds. What role is linger.ms actually playing in that specific scenario.

Almost none. Batches are hitting batch.size well before linger.ms ever gets a chance to expire. That makes this particular linger.ms value effectively irrelevant under this traffic level.

---

## 3. Setting batch.size Too Small

A batch.size that barely fits a couple of typical records fills up almost instantly. That quietly defeats the entire point of batching in the first place.

![A batch size too small for typical record size filling almost instantly and producing many small network requests with barely any batching benefit realized](../images/kafka-a-to-z-batchsize/1789333341935-728715404.png)

*The producer ends up back where linger.ms=0 would have left it: lots of small requests just dressed up as batches.*

This is one of the more common misconfigurations especially when a batch.size default gets copied over from a workload with much smaller records than the one actually running.

Copying a configuration between two very different workloads without checking record size is a mistake worth watching for during any migration.

A brief review before reusing an existing configuration file catches this specific problem well before it reaches production.

---

## 4. Setting batch.size Too Large

Kafka reserves that batch buffer per partition so a very large batch.size multiplies real memory cost the moment a producer writes to many partitions.

![A high batch size multiplied across many partitions pushing overall producer memory usage closer to its buffer memory ceiling](../images/kafka-a-to-z-batchsize/1789333342018-257070443.png)

*A hundred partitions each reserving a large buffer adds up fast even before any of those buffers are actually full of data.*

This multiplication effect is easy to overlook when thinking about batch.size purely from a single partition's perspective.

buffer.memory comes up next in this module and covers exactly what happens once that total memory usage across every partition buffer hits its own ceiling.

Reading the two topics together paints the full picture of a producer's memory footprint from a single partition all the way up to the whole client.

---

## 5. Right-Sizing batch.size In Practice

A sensible batch.size comfortably fits several typical records rather than just barely one. That gives batching room to actually do its job.

![Measuring the average serialized record size then picking a batch size that comfortably covers several typical records without wasting memory](../images/kafka-a-to-z-batchsize/1789333342254-718836570.png)

*Knowing an application's real average record size turns this setting from a guess into an actual calculation.*

That calculation is worth revisiting whenever a producer's typical payload shape changes meaningfully over time.

A payload shape that grows over the life of an application deserves a periodic re-check rather than a one-time decision.

A producer sending small JSON events might do well with a modest batch.size while one sending larger payloads needs a proportionally bigger buffer to see any real batching benefit at all.

---

## 6. A Simple Way To Picture batch.size

Think of a moving box with a fixed volume. A few large items fill it just as completely as many small ones. What matters is the total space taken up and not the item count.

Packing that box efficiently means picking a box size that actually matches what you are usually moving rather than guessing at a number.

A box far too large for a handful of items just wastes truck space. A box far too small forces many more trips than necessary.

The right size sits comfortably between those two extremes rather than at either edge.

Finding that comfortable middle ground is exactly what right-sizing batch.size looks like in practice.

---

## 7. Watching batch.size Through Metrics

A producer exposes a batch-size-avg metric showing the real average batch size actually being sent. That number can then be compared directly against the configured batch.size ceiling.

This comparison is one of the fastest ways to sanity check whether a chosen batch.size actually reflects real traffic.

A five minute look at this metric can save hours of guessing about why throughput does not match expectations.

This same five minute check is worth building into any regular performance review of a producer application.

> **Note**
> 
> An average batch size sitting far below the configured batch.size ceiling is a strong hint that either traffic is lighter than expected or linger.ms is cutting batches off before they can fill naturally.

---

## 8. A Quick Recap

batch.size caps a per-partition buffer in bytes rather than record count. It triggers an immediate send the moment it fills regardless of linger.ms and needs to be sized against real record size to avoid being either pointlessly small or wastefully large.

buffer.memory is next in this module and zooms out from one partition's buffer to the total memory ceiling covering every partition buffer a producer maintains at once.

---

## 9. batch.size And Compression Working Together

A larger batch does not just cut down on network requests. It also compresses more efficiently since compression algorithms usually do better on bigger chunks of similar data.

This side effect means a well sized batch.size can meaningfully improve compression ratio on top of the throughput gain it already delivers by itself.

compression.type previewed earlier in this module becomes noticeably more effective once batch.size gives it larger chunks to actually work with.

#### 1. Why This Pairing Matters For Bandwidth-Constrained Systems

A producer running over an expensive or limited network connection benefits doubly from a well sized batch.size through fewer requests and smaller compressed payloads together.

Cloud deployments spanning regions or availability zones often see this exact pairing pay off the most.

A high-throughput system pushing data across long network paths is exactly where this combination earns its keep.

---

## 10. A Real Before And After Comparison

A producer sending small records under a batch.size barely large enough for one record might send hundreds of requests per second.

The exact same traffic under a properly sized batch.size could easily fold into a fraction of that request count with each one now carrying many more records.

> 💡 **Think**
> 
> A team doubles batch.size and sees throughput improve noticeably with almost no added latency. What does that result suggest about their previous batch.size value.

It suggests the old value was too small for their actual record size and traffic pattern. That left real throughput unused for no meaningful benefit in return.

---

## 11. Common Questions

#### 1. Does A Larger batch.size Always Improve Throughput

Only up to the point where batches are actually filling with real traffic. Beyond that a larger batch.size mostly just reserves unused memory without adding any real throughput benefit.

#### 2. How Do I Find My Application's Typical Record Size

Logging the serialized byte length of a sample of real records during development gives a solid estimate. Some client libraries also expose an average record size metric directly.

A quick sample taken from real production traffic is even more reliable than any estimate made during early development.

Revisiting that sample periodically catches drift as an application's typical payload naturally evolves over time.

#### 3. Does batch.size Affect Consumers At All

Not directly. It only shapes how a producer groups outgoing records. A consumer simply receives whatever batches eventually arrive without needing to know how large they were configured to be.

This is yet another producer-only setting with no direct equivalent anywhere in consumer configuration.

Keeping that boundary clear avoids searching for a batch.size equivalent on the consumer side that simply does not exist.

#### 4. Should batch.size And linger.ms Always Change Together

In practice yes. Whichever limit triggers first controls the actual send so tuning one without considering the other often produces a confusing and incomplete picture of what is really happening.

#### 5. Does A Bigger Cluster Change How batch.size Should Be Set

Not directly. batch.size is a producer-side decision based on record size and traffic and stays independent of how many brokers actually make up the cluster on the other end.

#### 6. Does A Higher batch.size Ever Increase Latency Directly

Only indirectly through waiting longer for a batch to fill. Once a batch does trigger sending a larger batch itself takes only marginally more time than sending a smaller one.

That marginal cost is usually negligible next to the savings from avoiding many separate smaller requests.

Measuring the actual difference rather than assuming it removes any doubt about whether the tradeoff is genuinely worth it.

#### 7. Is There A Maximum Allowed Value For batch.size

Yes bounded ultimately by max.request.size and the broker's own message size limits. Setting batch.size far beyond what those ceilings allow provides no additional benefit.

Checking those ceilings before picking an unusually large batch.size value avoids configuring something that can never actually take effect.

A quick check against the broker's documented limits takes only a moment and prevents a confusing dead-end configuration.

---

## 12. Why This Setting Deserves Real Measurement

Guessing a batch.size without knowing actual record size almost always leaves either memory wasted or throughput unrealized.

A short experiment comparing a few candidate values against real production-like traffic settles this far more reliably than any rule of thumb ever could.

linger.ms already established this same testing habit. batch.size simply carries it forward to the other half of the same pipeline.

buffer.memory closes out this three-part pipeline by covering the total memory ceiling every partition buffer must fit within together.

