# Compression

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-compression

Compression is the producer feature that shrinks a batch of records before it ever leaves the machine. What is compression in this specific context. It is a step that takes the raw bytes inside a finished batch and rewrites them in a smaller form using a chosen algorithm.

Sending messages already mentioned this step exists inside the send pipeline. Producer batching already mentioned that a well filled batch compresses better than a thin one. This topic finally opens up the compression step itself and treats it as the main subject.

None of this requires prior experience with compression algorithms. A working producer never needs to implement compression by hand. It only needs to pick a sensible algorithm and understand what that choice actually costs and saves.

---

## 1. What Compression Actually Buys A Producer

Every record eventually becomes bytes traveling over a network and sitting on a broker's disk. Compression exists to make those bytes smaller without losing any of the original information.

Smaller bytes mean less network bandwidth used per batch sent and less disk space used once the broker stores that batch. Both savings can be substantial on a busy cluster moving large volumes of similar looking records.

The cost is not free though. Compressing bytes takes real CPU time on the producer and decompressing them later takes real CPU time on the consumer. Every algorithm choice is really a tradeoff between these CPU costs and the bandwidth and storage savings gained.

---

## 2. The Four Algorithms Kafka Supports

Kafka ships support for four compression algorithms through the compression.type setting. Each one sits at a different point along the same CPU cost versus compression ratio tradeoff.

![gzip giving the highest compression ratio at the highest CPU cost. snappy giving low CPU cost with a modest ratio. lz4 giving very fast compression with a modest ratio. zstd giving a strong ratio at a moderate CPU cost](../images/kafka-a-to-z-compression/1789194083824-117509893.png)

*No single algorithm wins on every dimension at once. Choosing one always means accepting a specific tradeoff rather than finding a universally best option.*

gzip produces the smallest output of the four but demands the most CPU time to get there. It suits workloads where bandwidth or storage cost matters far more than producer or consumer CPU headroom.

snappy was built specifically for speed rather than maximum shrinkage. It barely touches CPU usage but only shrinks data modestly compared to gzip.

lz4 sits close to snappy on raw speed while often achieving a slightly better ratio in practice. Many teams treat it as a strong everyday default precisely because it rarely becomes a bottleneck anywhere.

zstd is the newest of the four and manages a genuinely strong compression ratio approaching gzip while asking for meaningfully less CPU time than gzip does. It has become a popular choice specifically because it narrows the old tradeoff between ratio and speed.

---

## 3. Where Compression Actually Happens

Compression is not applied to individual records one at a time. It is applied once to an entire finished batch right before that batch leaves the producer for the network.

![A batch fully assembled by the accumulator then compressed once as a whole unit then sent as one compressed batch over the network](../images/kafka-a-to-z-compression/1789194084145-50447818.png)

*Whole batch compression is exactly why a larger better filled batch tends to compress more efficiently than a thin nearly empty one.*

This single fact explains the connection Producer batching already flagged. Compressing many similar records together as one unit lets the algorithm find repeated patterns across those records that a single lonely record could never offer on its own.

A batch holding only one or two records still gets compressed if compression.type is enabled but sees far less benefit than a batch holding dozens of similar records packed tightly together.

> **Compression is configured on the producer not on individual send calls**
> 
> compression.type is a producer level setting applied to every batch that producer sends. There is no per record or per send call override. Different producer instances can still use different settings the same way the KafkaProducer topic already described for running several tuned instances.

---

## 4. What The Broker Does With A Compressed Batch

A broker also has its own compression.type setting on each topic which can match or differ from whatever a producer chose for that same topic.

![Producer and topic compression settings matching so the broker stores the batch untouched compared to the settings differing so the broker must decompress and recompress the batch itself](../images/kafka-a-to-z-compression/1789194084239-823436588.png)

*A mismatch is not an error. It simply adds real decompression and recompression work on the broker that a matching configuration would have avoided entirely.*

When a producer's chosen algorithm matches the topic's configured algorithm the broker can store the compressed batch exactly as it arrived without touching its contents at all.

When the two settings disagree the broker must decompress the incoming batch using the producer's algorithm and then recompress it using the topic's configured algorithm before storing it. This recompression work is real and adds measurable CPU load on the broker.

Keeping producer and topic compression settings aligned across a cluster avoids this hidden recompression cost entirely and is worth checking explicitly during any performance investigation involving compression.

> 💡 **Why would a broker ever configure a different algorithm on purpose**
> 
> A team might deliberately set a topic's compression.type to a stronger algorithm like zstd even if producers send using a lighter one like snappy. This trades a real recompression cost on the broker for smaller long term storage across every replica holding that topic. It only makes sense when storage savings clearly outweigh the added broker CPU cost across the whole cluster.

---

## 5. A Decision Framework For Choosing An Algorithm

Choosing among the four algorithms comes down to identifying which resource is actually scarce for a specific workload rather than picking whichever name sounds most impressive.

![A CPU constrained producer favoring lz4 or snappy compared to a network or storage constrained producer favoring gzip or zstd compared to a balanced everyday workload defaulting to lz4](../images/kafka-a-to-z-compression/1789194084330-535279076.png)

*Most teams never need to agonize over this choice. Starting from lz4 as a safe everyday default and only moving away from it once a specific constraint shows up covers the large majority of real workloads.*

A producer already running close to its CPU limit for other reasons should favor snappy or lz4 since both barely add to that load compared to gzip or zstd.

A team paying real money for network egress or broker disk space should favor gzip or zstd since both shrink data meaningfully more than snappy or lz4 do.

A team with no specific constraint yet identified can reasonably start with lz4 as a safe default and only revisit the choice once an actual bottleneck appears somewhere specific.

---

## 6. Measuring Real Compression Ratio

Choosing an algorithm from a table of general tradeoffs only goes so far. Confirming the real benefit on an actual workload requires measuring the actual compression ratio achieved.

![Uncompressed batch bytes and compressed batch bytes together forming the real compression ratio for a given workload](../images/kafka-a-to-z-compression/1789194084394-206858448.png)

*The same algorithm can behave very differently across two workloads depending entirely on how repetitive or random the underlying data actually is.*

Kafka exposes a compression-rate-avg producer metric reporting the real average ratio achieved across sent batches. This number reflects the actual data a producer is sending rather than a generic published benchmark number.

Highly repetitive data such as structured JSON events with many shared field names typically compresses very well under any of the four algorithms. Already dense binary data such as images or already compressed files barely shrinks further no matter which algorithm gets applied.

Checking compression-rate-avg before and after switching algorithms is the only reliable way to confirm a change actually helped a specific workload rather than assuming a documented general benchmark automatically applies.

---

## 7. Compression Ratio Depends On Real Data Shape

The measuring section already introduced compression-rate-avg as the way to check a real result. It helps to understand ahead of time why that number swings so widely between workloads.

Text heavy structured data such as JSON or log lines carries lots of repeated characters and repeated field names. Every one of the four algorithms finds real patterns to exploit in data shaped like this.

Numeric or already random looking data such as hashes or already encrypted fields carries almost no repeated structure. An algorithm can spend real CPU time on data like this and still barely shrink it at all.

Knowing which shape a specific topic's payloads actually fall into ahead of time sets a realistic expectation before ever running a single real measurement.

---

## 8. Compression And Message Size Limits

The ProducerRecord topic already covered max.request.size and message.max.bytes as size limits enforced on records. Compression interacts with these limits in a way worth spelling out clearly.

These size limits are checked against the compressed size of a batch rather than its original uncompressed size. A batch that would have exceeded a limit uncompressed can still pass once compression shrinks it enough.

This means enabling compression can sometimes let a producer succeed at sending batches that would otherwise be rejected for exceeding a configured size limit without ever needing to raise that limit at all.

This is worth remembering during any troubleshooting involving unexpected size limit errors since switching to a stronger compression algorithm is sometimes a simpler fix than raising a size limit setting on both the producer and the broker.

---

## 9. Common Compression Mistakes

- Choosing gzip purely because it sounds the most thorough without checking whether the producer actually has spare CPU capacity for it
- Letting producer and topic compression settings drift apart and never noticing the resulting broker side recompression cost
- Enabling compression on a workload already sending mostly random or already compressed data and expecting a large benefit that never materializes
- Never checking compression-rate-avg and assuming a chosen algorithm is definitely helping without any real confirmation

Every one of these traces back to picking an algorithm on assumption rather than actually measuring its effect against real production traffic.

Reviewing this list alongside compression-rate-avg and a producer's CPU usage during any performance investigation catches most of these quickly.

---

## 10. Compression Working Alongside Batching

Producer batching already flagged that a larger better filled batch generally compresses more efficiently. This section makes that connection concrete with the mechanism now fully explained.

Since compression applies once per whole batch a batch holding many similar records gives the chosen algorithm far more repeated structure to work with than several tiny batches compressed separately ever could.

This means tuning batch.size and linger.ms upward before touching compression settings often improves the real compression ratio almost for free without any separate compression specific tuning at all.

A team chasing better bandwidth or storage savings should generally check its batching efficiency first since a batching improvement frequently delivers more benefit than switching to a stronger compression algorithm alone.

---

## 11. A Worked Example Choosing An Algorithm

The same order update event producer from Producer batching now wants to also cut its network bandwidth usage and considers enabling compression.

Its order update events are small structured JSON records sharing many repeated field names across the stream which typically compresses very well under most algorithms.

The producer already runs with some spare CPU headroom after the earlier batching tuning improved throughput without raising CPU usage meaningfully. This makes gzip or zstd both reasonable candidates worth trying.

Testing zstd first shows compression-rate-avg improving substantially with only a small CPU increase. Testing gzip afterward shows a slightly better ratio but at a noticeably higher CPU cost that starts competing with other work on the same machine.

The team settles on zstd since it delivers most of the available bandwidth savings while keeping CPU usage comfortably within its existing headroom rather than chasing the very last small improvement gzip could offer.

---

## 12. Quick Answers To The First Questions

#### 1. Does compression change what a consumer receives

No. A consumer always receives the original uncompressed records after Kafka's client library decompresses the batch automatically. Compression is entirely transparent to application code reading records on the consumer side.

#### 2. Can compression be disabled entirely

Yes. Setting compression.type to none disables it and sends batches exactly as assembled. This remains the default for producers that have not explicitly set compression.type themselves.

#### 3. Does compression affect message ordering in any way

No. Compression only changes how bytes are represented on the wire and on disk. It has no effect on the ordering guarantees the message ordering topic already covered which come entirely from partitioning and idempotence.

#### 4. Is zstd always the best default choice given how it narrows the tradeoff

It is a strong default for many workloads but not universally best. A producer already tight on CPU headroom for other reasons may still prefer the lighter cost of snappy or lz4 even at a weaker ratio.

#### 5. Does a very old Kafka client support all four algorithms

zstd support was added later than the other three algorithms. A cluster running a genuinely old broker or client version should confirm zstd support explicitly before relying on it in production.

#### 6. Does compression interact with the idempotent producer feature

No real conflict exists between the two. The idempotent producer topic later in this module covers its sequence number mechanism which operates entirely independently of whichever compression algorithm a batch happens to use.

#### 7. Should every topic in a cluster use the same compression algorithm

Not necessarily. Keeping a producer and its specific target topic aligned matters far more than keeping every topic across an entire cluster on one identical setting. Different topics can reasonably carry very different data shapes deserving different choices.

#### 8. Can compression settings be changed on a producer that is already running in production

Yes. compression.type can be updated and the producer restarted with the new setting applied going forward. Existing already stored batches on the broker remain exactly as they were compressed originally.

#### 9. Does a stronger compression algorithm ever slow down consumer side processing noticeably

Decompression is generally far cheaper than compression for every one of the four algorithms. A consumer under normal load rarely notices meaningful overhead even when reading batches compressed with gzip.

#### 10. Can compression help reduce cross region replication cost between clusters

Yes. Any mechanism moving batches across a network benefits from smaller compressed bytes the same way producer to broker traffic does. Cross region replication specifically tends to be a strong candidate for a stronger algorithm like zstd since network cost there is often the dominant expense.

---

**Key Takeaways**

- Compression shrinks a whole finished batch once right before it leaves the producer rather than compressing individual records separately.
- gzip snappy lz4 and zstd each sit at a different point along the same CPU cost versus compression ratio tradeoff with no single universal winner.
- A mismatch between a producer's compression setting and a topic's configured setting forces the broker to decompress and recompress every batch adding real hidden CPU cost.
- Choosing an algorithm should start from identifying whether CPU or bandwidth and storage is the actual scarce resource for a specific workload.
- compression-rate-avg reveals the real achieved ratio on actual traffic and should be checked before and after any algorithm change.
- Size limits like max.request.size are checked against compressed size which means compression can sometimes let a batch pass that would otherwise be rejected.
- A larger better filled batch from good batching tuning generally compresses more efficiently which often delivers more benefit than switching algorithms alone.
- Compression is entirely transparent to a consumer which always receives the original uncompressed records automatically.

