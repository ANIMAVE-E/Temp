# max.poll.records

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-maxpollrecords

max.poll.records is the consumer setting that caps how many records a single poll call can return at once. What is actually being protected here. The application's own processing loop kept from being handed more work than it can safely chew through before its next check-in.

Consumer configuration already named max.poll.records as part of the performance group. This topic gives it the full dedicated depth linger.ms and batch.size and buffer.memory already received on the producer side.

Every setting covered across the last five topics shaped a producer's own performance. This one shifts that same lens fully over to the consumer.

---

## 1. What A Single poll Call Actually Returns

A poll call never returns everything currently available on a partition. It returns up to max.poll.records worth of data and leaves the rest waiting for the next call.

The default value ships at five hundred. Plenty of consumers never touch this setting at all and run fine on that default because their per-record work is fast and light.

Kafka does not automatically adjust this cap based on observed processing speed. Sizing it correctly is entirely the operator's own responsibility.

The setting only caps records. It does not cap total bytes returned in one poll. That separate limit is handled by fetch.max.bytes and max.partition.fetch.bytes instead.

![Ten thousand records available on the broker with a poll call under max poll records five hundred returning only five hundred while the remainder waits for the next poll](../images/kafka-a-to-z-maxpollrecords/1789365936613-518911472.png)

*The remaining records are never lost. They are simply queued up for whenever the consumer calls poll again.*

This cap exists specifically so an application never gets handed an unpredictably huge batch that could take an unbounded amount of time to work through.

Setting max.poll.records in code is straightforward. A Java consumer sets it through ConsumerConfig with the key max.poll.records. A Python consumer passes it into the constructor. A Go client using a Kafka library exposes it as a plain configuration field on the consumer setup struct.

---

## 2. Low Versus High Values In Practice

A low max.poll.records means frequent smaller batches and more overall poll round trips. A high value means fewer larger batches and more processing time between each poll call.

Neither choice is inherently wasteful. Frequent small polls cost a little overhead per call while infrequent large polls concentrate risk into fewer but heavier windows of processing time.

![Low max poll records producing frequent small batches a moderate value producing balanced batches and a high value producing fewer larger batches with longer processing time per poll](../images/kafka-a-to-z-maxpollrecords/1789365936977-562492413.png)

*Neither extreme is automatically correct. The right value depends entirely on how long processing one record actually takes.*

> 💡 **Think**
> 
> A consumer processes each record in roughly two milliseconds. Would a max.poll.records of ten thousand likely cause any real problem for this specific consumer.

Probably not on its own since ten thousand records at two milliseconds each finishes in around twenty seconds. That comfortably fits most default session timeout budgets. The real risk only shows up if per-record processing time runs much higher than that.

Two milliseconds per record is genuinely fast. A consumer writing to a remote database or calling another service per record often runs closer to tens of milliseconds instead.

A batch processing pipeline that writes to a database per record behaves very differently from one that just logs a metric per record. The same max.poll.records value can be perfectly safe for one and dangerous for the other.

---

## 3. The Real Danger: Triggering An Unwanted Rebalance

A consumer must call poll again within session.timeout.ms to stay considered alive by the group coordinator. A batch that takes too long to process can push that next call late enough to look like a failure.

![A large batch taking a long time to process pushing the next poll call past session timeout ms triggering the coordinator to mark the consumer dead and start a rebalance](../images/kafka-a-to-z-maxpollrecords/1789365937076-201229003.png)

*The consumer was never actually broken. It was simply still busy working through a batch that was too large for its own processing speed.*

Rebalancing back in Module 8 already covered exactly what this unwanted rebalance costs the rest of the consumer group in lost time and reassigned partitions.

A second related setting worth knowing here is max.poll.interval.ms. Newer Kafka client versions use this specific value as the true deadline for calling poll again after a large batch rather than session.timeout.ms directly.

Older client versions tied both liveness detection and poll-interval checking to session.timeout.ms alone. That older behavior made a slow batch even riskier since one setting had to cover two very different jobs at once.

---

## 4. Tuning max.poll.records Against Real Processing Time

A sensible max.poll.records keeps the worst-case processing time for one full batch comfortably under the session.timeout.ms budget with real room to spare.

![Average processing time per record combined with the session timeout ms budget producing a rough safe max poll records value that keeps batch processing comfortably under budget](../images/kafka-a-to-z-maxpollrecords/1789365937208-690171367.png)

*This calculation turns a guess into an actual number grounded in how the application genuinely behaves.*

A consumer whose per-record processing time is unpredictable such as one calling out to a slow external service needs an especially conservative max.poll.records to stay safely within budget.

---

## 5. Watching It Through Metrics

Consumer clients expose a records-per-request-avg metric showing the real average batch size a poll call is actually returning over time.

Comparing this metric against the configured max.poll.records shows whether the cap is regularly being hit or whether actual traffic almost never comes close to it.

A separate metric called commit-latency-avg is also worth watching alongside this one since a growing batch size often shows up there first as slower commits before any rebalance ever happens.

#### 1. Troubleshooting An Unexpected Rebalance Tied To max.poll.records

Start by checking consumer logs for a rebalance triggered right after a period of heavy processing. That timing pattern is the clearest sign max.poll.records is set too high for the actual workload.

Next check records-per-request-avg against the configured cap. A value regularly close to the cap combined with slow per-record work points straight at this setting as the cause.

The fix is almost always the same. Lower max.poll.records or raise max.poll.interval.ms or speed up the per-record processing itself. Most teams start by lowering max.poll.records since it needs no client-version considerations.

---

## 6. The Cost Of Setting It Too Low

Going too conservative with max.poll.records is not free either. A very low value means far more poll round trips are needed to work through the exact same total volume of data.

A consumer stuck at a tiny max.poll.records spends a larger share of its time on per-call overhead instead of actual record processing. At high traffic volume that overhead becomes the real bottleneck rather than the processing logic itself.

![A max poll records value set too low producing many poll round trips for the same total data leading to more overhead and lower overall throughput](../images/kafka-a-to-z-maxpollrecords/1789365937307-236607760.png)

*Every extra round trip adds a small amount of overhead that adds up meaningfully at real scale.*

The goal is finding a value large enough to keep throughput healthy while still staying safely inside the processing time budget session.timeout.ms allows.

Load testing a candidate value before shipping it beats guessing. Running the consumer against realistic traffic volume and realistic per-record processing time shows the actual poll frequency and actual batch sizes long before production traffic does.

---

## 7. A Note On Testing In A Staging Environment

Simulating realistic per-record processing time in staging is worth the setup cost. A staging consumer that fires through synthetic light records in under a millisecond each will never expose a max.poll.records problem that only shows up under real production load.

Injecting an artificial delay per record close to the real production average during a staging test surfaces poll-interval risk long before it reaches customers.

---

## 8. How This Setting Interacts With fetch.min.bytes And fetch.max.wait.ms

fetch.min.bytes tells the broker not to respond to a fetch request until at least a certain amount of data is ready. fetch.max.wait.ms caps how long the broker will wait for that minimum before answering anyway.

max.poll.records sits downstream of both settings. Even if the broker returns a large amount of data because fetch.min.bytes was satisfied the client-side poll call still trims that data down to max.poll.records before handing it to application code.

Getting these three settings to agree with each other matters more than tuning any single one in isolation. A high fetch.min.bytes paired with a very low max.poll.records wastes network transfer on data the client immediately holds back anyway.

---

## 9. Interaction With Manual Offset Commits

A consumer that commits offsets manually after processing each batch effectively ties its commit frequency to max.poll.records as well.

A large max.poll.records paired with manual commits means more work sits uncommitted at any one time. A crash mid-batch replays that entire uncommitted stretch once the consumer restarts.

Teams that care deeply about limiting reprocessing on crash often keep max.poll.records modest specifically to shrink this replay window down to something manageable.

---

## 10. A Realistic Sizing Example

Say a consumer processes each record in about eight milliseconds and session.timeout.ms is set to the common default of forty five seconds.

Eight milliseconds per record against a forty five second budget allows roughly five thousand six hundred records in the worst case. A safe max.poll.records here lands well under that ceiling and commonly sits somewhere around one to two thousand to leave real margin.

That margin matters because processing time is rarely perfectly steady. A slow database call or a garbage collection pause or a brief network hiccup can all push one batch's actual processing time above its typical average.

---

## 11. A Quick Recap

max.poll.records caps how many records one poll call returns. It trades throughput against processing-time risk and needs tuning against real per-record processing time to avoid an unwanted rebalance while still keeping throughput reasonable.

enable.auto.commit comes up next and moves from how much data a consumer takes on at once to how that consumer tracks its own progress through it.

---

## 12. Common Questions

#### 1. Does max.poll.records Guarantee That Many Records Every Poll

No. It only sets an upper limit. A poll call can return fewer records or even none at all if that is genuinely all that happens to be available on the partition at that moment.

#### 2. Can max.poll.records Be Changed Without Restarting The Consumer

No. It is read once when the consumer starts up. Changing it requires updating the configuration and restarting the consumer process for the new value to take effect.

#### 3. Does A Higher max.poll.records Always Mean Higher Throughput

Not automatically. Throughput only improves if the consumer can actually process that larger batch fast enough to stay within its poll interval. Otherwise the gain in batch size is offset by rebalances that cost far more time than they save.

#### 4. Does Increasing session.timeout.ms Instead Of Lowering max.poll.records Ever Make Sense

Sometimes. A longer session.timeout.ms tolerates a slower per-batch processing time directly though it also slows down how quickly the group notices a genuinely failed consumer.

#### 5. Does max.poll.records Affect How Many Partitions A Consumer Gets Assigned

No. Partition assignment is handled entirely separately by the group coordinator. max.poll.records only shapes how much data comes back from the partitions already assigned.

#### 6. Is There A Metric For Watching Actual Poll Batch Sizes

Yes. Consumer clients expose metrics tracking records consumed per poll. This is useful for confirming whether a configured max.poll.records is actually being hit regularly or rarely reached at all.

#### 7. Should Every Consumer In A Group Use The Same max.poll.records

Not necessarily. Each consumer instance can run its own value if their per-record processing time genuinely differs. In practice most teams keep it uniform across a group simply to keep behavior predictable and easier to reason about.

#### 8. Does Batch Size From The Producer Side Affect max.poll.records At All

No. They are unrelated. batch.size on the producer controls how records get grouped before being sent to the broker. max.poll.records only controls how many records the consumer's own poll call returns from what is already sitting on the broker.

---

## 13. When A Batch Contains A Poison Record

A single bad record inside an otherwise normal batch can stall an entire poll cycle if the consumer's processing logic throws an unhandled error partway through.

A smaller max.poll.records limits the blast radius of this kind of failure. Fewer records sit in the stalled batch and fewer records need reprocessing once the bad one is identified and skipped or routed to a dead letter destination.

That risk is a strong argument for leaning toward a smaller max.poll.records in any pipeline handling untrusted or unpredictable input even beyond the pure timing math covered above.

---

## 14. A Short Migration Note For Older Deployments

Kafka clients before version zero point ten point one only had session.timeout.ms covering both liveness and poll-interval duties together.

Teams still running an older client library should treat session.timeout.ms itself as the real ceiling for batch processing time and budget max.poll.records more conservatively than the sizing example above suggests.

Upgrading the client library to a version that supports max.poll.interval.ms separately is worth doing before pushing max.poll.records much higher than the safe default.

