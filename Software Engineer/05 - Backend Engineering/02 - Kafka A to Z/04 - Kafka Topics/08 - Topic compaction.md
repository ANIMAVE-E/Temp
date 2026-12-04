# Topic compaction

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-compaction

The topic topic in Module 2 introduced compact as one of two cleanup policies a topic can use: the one that keeps only the latest value per key instead of aging everything out by time or size. That was enough to understand what compaction does. This topic looks at how it actually works underneath and where it genuinely earns its place in a real system.

Compaction is not a constant background rewrite happening the instant a newer value for a key shows up. It runs in distinct passes governed by its own settings on its own schedule. Understanding that schedule is the difference between trusting compaction correctly and being surprised by it.

---

## 1. What This Topic Means By Compaction

Compaction at this depth is not just the word you pick for cleanup.policy at topic creation. It is the actual background machinery: a cleaner thread deciding when to run settings controlling how long a value survives and a tombstone lifecycle deciding when a deleted key truly disappears.

In plain terms think of compaction as Kafka quietly walking through old data and throwing away anything superseded by a newer value for the same key while leaving everything else exactly where it was.

---

## 2. The Cleaner Thread And The Dirty Ratio

Each broker runs a background cleaner thread whose entire job is finding partitions that need compacting and rewriting their segments to keep only the latest value per key.

![A log split into a clean portion already compacted and a dirty portion not yet compacted with the ratio of dirty bytes to total bytes triggering the cleaner thread once it exceeds the configured minimum](../images/kafka-a-to-z-topic-compaction/1788934909481-638480843.png)

*A partition is not compacted continuously. It waits until enough new uncompacted data has piled up to be worth the rewrite.*

Every compacted partition tracks a clean portion (segments already rewritten to hold just the latest value per key) and a dirty portion (newer segments not yet processed). The dirty ratio is simply how much of the partition's total data currently sits in that dirty unprocessed state.

min.cleanable.dirty.ratio sets the threshold that ratio must cross before the cleaner thread bothers compacting that partition at all. A low value compacts aggressively and keeps storage tight at the cost of more constant background rewrite work. A high value compacts less often tolerating more redundant old data sitting around between passes.

The default value strikes a reasonable middle ground for most workloads and most teams never need to touch it. It becomes worth adjusting specifically when a compacted topic is either growing larger than expected between passes or when the rewrite work itself is competing too heavily with normal broker traffic.

The cleaner thread itself is single threaded per log cleaner instance by default though a broker can run multiple cleaner threads in parallel across its partitions. That is a setting worth increasing on a broker hosting many actively updated compacted topics rather than just a handful.

Watching how long a single compaction pass actually takes on your largest compacted partition gives a much more concrete sense of whether current settings are appropriate than simply trusting the defaults were tuned with your specific data volume in mind.

---

## 3. The Two Compaction Lag Settings

Two related settings shape exactly when a given message actually becomes eligible for compaction and they pull in opposite directions for good reason.

![A message written then min.compaction.lag.ms requiring a wait before it becomes eligible followed by an eligible window then max.compaction.lag.ms guaranteeing compaction happens by that point at the latest](../images/kafka-a-to-z-topic-compaction/1788934909770-654797677.png)

*One setting protects a message from being compacted away too soon. The other guarantees it will not sit dirty forever.*

min.compaction.lag.ms guarantees a message stays available in its raw uncompacted form for at least this long after being written. That matters for a consumer that specifically wants to see every intermediate value for a key rather than only ever seeing the latest one.

max.compaction.lag.ms works as the opposite guarantee. It forces the cleaner thread to compact a partition within this window even if the dirty ratio threshold has not technically been crossed yet which matters for a topic where compliance or business rules require an old value to disappear by a known deadline.

Most compacted topics never set either of these explicitly and simply rely on the dirty ratio alone which is perfectly fine for a typical current state topic. These two settings earn their place specifically when a topic has a genuine reason to bound compaction timing more tightly in one direction or the other.

A concrete case for min.compaction.lag.ms is a topic feeding an audit style consumer that specifically wants to observe every intermediate change to a record within a short window after it happens even though the topic overall still wants to compact away old history eventually.

A concrete case for max.compaction.lag.ms is a topic tracking something like a temporary access grant where the business rule requires an old grant to actually disappear from the log within a fixed number of hours regardless of how much other traffic the topic is or is not seeing.

---

## 4. The Full Tombstone Lifecycle

A tombstone (a message with a null value for a key) is how an application tells a compacted topic that a key should eventually disappear entirely rather than simply being updated to a new value.

![A tombstone written for a key remaining visible to consumers until delete.retention.ms passes then being removed entirely by the next compaction pass after that window](../images/kafka-a-to-z-topic-compaction/1788934909833-634480077.png)

*A tombstone is not removed the moment compaction sees it. It stays visible on purpose for exactly as long as delete.retention.ms allows.*

This delay exists deliberately. A consumer that was behind and had not yet read the tombstone needs a real chance to see it and react typically by removing that key from its own local state before the tombstone itself vanishes and that consumer loses any evidence the key was ever deleted at all.

delete.retention.ms controls exactly how long that window lasts defaulting to a full day in most Kafka versions. Shortening it reclaims disk space faster at the cost of giving slow consumers less time to catch the deletion signal before it disappears.

> **A slow consumer can miss a tombstone entirely**
> 
> If a consumer falls behind by longer than delete.retention.ms it can resume reading after the tombstone has already been cleaned up and that key will simply appear to have always been absent rather than explicitly deleted. Consumers maintaining their own local state from a compacted topic should treat a long enough outage as a signal to rebuild that state from scratch rather than trusting an incremental catch up.

Producing a tombstone deliberately is also worth doing carefully since an application bug that accidentally writes a null value for the wrong key can quietly erase a legitimate record with no warning. It is exactly as unintentional as a bad update only far harder to notice because the record does not appear changed. It simply appears to disappear later.

Treating tombstone production the same way a genuine delete operation would be treated in a traditional database with the same care and the same testing before shipping the code that writes it avoids this class of mistake before it ever reaches production.

> 💡 **Why not just delete the key from a database instead of using a tombstone**
> 
> A tombstone exists because Kafka's log is append only. There is no in place update or delete the way a database table supports. Writing a special null value record is the only mechanism a purely append only log has for expressing the idea that a key's value should now be considered gone. Compaction is what eventually turns that expressed intent into an actual removal from disk.

---

## 5. Compacted Topics As A Changelog Behind A State Store

One of the most common real uses of compaction has nothing to do with reducing storage cost on a raw event topic. It is backing the internal state of a stream processing application.

![A stream processing application's state store backed by a compacted changelog topic with a restarted application rebuilding its state by replaying that compacted log](../images/kafka-a-to-z-topic-compaction/1788934909923-586071083.png)

*The compacted topic acts as durable replayable backup for in memory state that would otherwise vanish the moment the application restarted.*

A stream processing application maintaining running state (a running total per customer for example) typically keeps that state in a fast local store while also writing every update to a compacted changelog topic keyed the same way as the state itself.

When that application restarts whether from a routine deploy or an actual crash it rebuilds its local state entirely by replaying the changelog topic from the beginning. Because the topic is compacted that replay only has to process one entry per key rather than every historical update ever made.

This pattern is exactly why compaction was designed the way it is. A raw event topic answers what happened over time. A compacted changelog answers what is true right now and doing that efficiently is the entire point of collapsing history down to the latest value per key.

Frameworks like Kafka Streams manage this changelog pattern automatically behind the scenes creating and configuring the compacted topic on an application's behalf. This is worth knowing since it means a team using such a framework may already be relying on compaction correctly without ever having configured it by hand.

Understanding what that automatically created changelog topic is actually doing rather than treating it as an opaque implementation detail matters the moment something goes wrong since debugging a slow state rebuild after a restart requires exactly the mental model this section just built.

> **A changelog topic is still a normal Kafka topic underneath**
> 
> Even when a framework creates and manages a changelog topic automatically it is still an ordinary compacted Kafka topic subject to everything in this topic: the cleaner thread the dirty ratio and the tombstone lifecycle included. Nothing about being framework managed changes how compaction actually behaves on it.

---

## 6. Monitoring Whether Compaction Is Actually Keeping Up

Compaction running correctly is mostly invisible. Compaction falling behind is a quiet problem that grows storage cost and slows down state store rebuilds until someone actually notices which is why it deserves its own explicit monitoring rather than being assumed to always just work.

![The uncleanable-partitions-count and max-compaction-delay metrics feeding into a compaction health check that alerts when compaction is falling behind](../images/kafka-a-to-z-topic-compaction/1788934910022-976248718.png)

*These two metrics turn compaction health from an assumption into something you can actually watch and alert on.*

The uncleanable-partitions-count metric reports partitions the cleaner thread has given up on entirely usually due to a corrupted segment. That is a genuine problem worth paging someone about rather than letting it silently accumulate.

The max-compaction-delay metric reports how far behind the cleaner thread currently is relative to what max.compaction.lag.ms actually promises and a rising trend here is an early warning that broker resources are struggling to keep pace with the volume of compacted data flowing in.

Folding both of these into the same periodic health review the partition and retention topics already recommended keeps compaction from being the one blind spot in an otherwise well monitored cluster.

Total log size per compacted partition is worth tracking alongside these two metrics since a partition that keeps growing steadily despite compaction running normally often means the underlying key space itself is simply growing (more distinct keys) rather than a compaction problem at all.

Distinguishing between these two very different causes of growth (a genuinely unhealthy cleaner thread versus a healthy cleaner thread doing its job against an ever expanding set of keys) avoids chasing a compaction tuning fix for a problem that tuning was never going to solve.

---

## 7. When Compaction Is The Wrong Choice

Compaction is easy to reach for once its benefits are clear but it genuinely does not fit every topic and forcing it onto the wrong kind of data causes real problems rather than solving them.

A topic whose value is precisely its full ordered history (an audit log or a raw event stream feeding analytics that needs every individual event rather than just the latest one) loses exactly the data that made it valuable if compaction silently collapses it down to one entry per key.

A topic where messages genuinely do not have a meaningful key at all is also a poor fit since compaction's entire mechanism depends on grouping records by key and a topic of unkeyed events has no natural way to decide what counts as an old value replacing a new one.

The topic concept topic's framing of content shapes applies directly here. A compacted topic fits a state shape: the current condition of something. It does not fit an event shape: a fact about something that happened. Choosing based on which shape a topic's data genuinely has avoids reaching for compaction out of habit rather than actual fit.

A useful test before enabling compaction on any topic is asking whether losing every intermediate value for a key and keeping only the latest one would actually be acceptable to every current and reasonably foreseeable future consumer. If the honest answer is no for even one of them compaction is the wrong policy for that topic.

---

## 8. Compaction And Ordering Guarantees

A natural worry when first learning about compaction is whether rewriting segments could ever reorder messages or break the ordering guarantees the leader and follower topic already established within a partition.

Compaction never reorders anything. It only ever removes older superseded records for a given key while leaving the relative order of every record that survives exactly as it was originally written including records for keys that were never touched by compaction at all.

What compaction does change is density. A consumer reading a compacted partition from the beginning sees fewer total records than were originally produced but the records it does see remain in their original relative order never shuffled or rewritten out of sequence.

This matters specifically for a changelog use case since a stream processing application rebuilding state depends on applying updates for a given key in the order they actually happened. Compaction preserving order while only reducing volume is exactly what makes that rebuild produce a correct final state.

Offsets themselves are never reassigned during compaction either. A record that survives compaction keeps its original offset permanently which is why seeking to a specific offset on a compacted topic can land on a gap where a now removed record used to be rather than the offset always corresponding to a still present record.

---

## 9. Compacted Topic Read Patterns For Consumers

Reading a compacted topic well requires a slightly different mental model than reading a plain event topic since the two are answering genuinely different kinds of questions for a consumer.

A consumer that wants the current value for every key needs to read the entire compacted topic from the beginning at least once building up its own local view one record at a time since no single point in the log holds a summary of everything. Only the individual latest records per key scattered across it.

A consumer that only cares about a specific key going forward rather than the current full set of keys can instead track its own last seen offset and simply resume from there treating the compacted topic much like it would treat any ordinary event topic for that narrower purpose.

Building this kind of local view is precisely what the consumer group topic's committed offset mechanism supports well letting a consumer resume an in progress rebuild after a restart instead of always having to replay the entire compacted topic again from scratch.

A consumer that maintains its own local cache from a compacted topic should also handle the case where a key it previously saw simply stops appearing at all treating prolonged silence for a key as a signal worth investigating rather than assuming that key's last known value is still accurate forever.

---

## 10. A Worked Example Sizing Compaction Settings

A team runs a compacted topic tracking current shopping cart contents keyed by cart id updated frequently while a customer is actively shopping and then abandoned once they leave.

Left at defaults the dirty ratio alone eventually triggers compaction but the team also wants any abandoned cart's last known state to disappear within thirty days for storage and privacy reasons which the dirty ratio alone cannot guarantee on its own schedule.

Setting cleanup.policy to compact,delete combines both forces exactly as the topic retention topic described with retention.ms set to thirty days handling the outer age limit while the dirty ratio continues handling the routine cleanup of actively updated carts in between.

This combination means an active cart stays lean through ordinary compaction while an abandoned one still eventually ages out completely giving the team both the storage efficiency of compaction and the hard privacy guarantee that retention alone actually provides.

The team also chooses to leave min.cleanable.dirty.ratio at its default since carts update frequently enough during active shopping that the default threshold already triggers compaction often enough to keep storage reasonable without any manual tuning at all.

---

## 11. Common Compaction Mistakes

- Assuming compaction happens instantly rather than in periodic passes governed by the dirty ratio
- Applying compaction to a topic whose real value is its full event history rather than just its latest state
- Never checking uncleanable-partitions-count and discovering a stuck partition only once storage costs get noticed
- Forgetting that a slow consumer can miss a tombstone entirely once delete.retention.ms has passed
- Relying on compaction alone for a hard compliance deadline instead of combining it with retention.ms

Every one of these comes down to treating compaction as a single simple switch rather than a background process with its own timing its own settings and its own genuine limits worth understanding before depending on it.

A quick review of these five points before enabling compaction on any new topic catches the majority of real world compaction problems before they ever reach production well before a difficult debugging session ever becomes necessary.

---

## 12. Quick Answers To The First Questions

#### 1. Does lowering min.cleanable.dirty.ratio make compaction run continuously

No. It lowers the threshold at which the cleaner thread considers a partition worth compacting making passes more frequent but compaction still runs in discrete passes rather than continuously rewriting on every single new message.

#### 2. Can a compacted topic still have a retention.ms configured

Yes and the topic retention topic already covered exactly why combining cleanup.policy compact,delete with retention.ms is a common and useful pattern for a compacted topic that also needs a hard age limit.

#### 3. What happens to the offset of a key that gets compacted away

The offset itself is never reused. Compaction simply removes the old record physically from disk. A consumer seeking to that now missing offset lands on whatever record happens to occupy the next valid offset onward exactly as with any other form of log cleanup.

#### 4. Does compaction work the same way across a topic with multiple partitions

Yes but only within each partition individually. Compaction never looks across partition boundaries which is exactly why a compacted topic must use a partitioner that always routes the same key to the same partition. Otherwise two records for one logical key could end up compacted independently in two different places.

#### 5. Does compaction guarantee exactly one record per key at every single moment

Not at every instant. Between cleaner thread passes a key can briefly have more than one record on disk if it was updated multiple times recently. Compaction guarantees the older duplicates eventually collapse away and not that duplicates never briefly exist.

#### 6. Is the cleaner thread the same thing as the flush that writes messages to disk

No these are separate mechanisms entirely. The flush process persists newly produced messages to disk as they arrive. The cleaner thread runs independently afterward rewriting already persisted segments to remove old superseded values for compacted topics.

#### 7. Does a framework managed changelog topic need its own monitoring separate from application metrics

Yes. Application level metrics rarely surface a slow or stuck cleaner thread directly so checking the underlying changelog topic's own compaction health (uncleanable-partitions-count included) is still worth doing even when a framework is managing that topic on your behalf.

---

**Key Takeaways**

- Compaction runs in discrete passes driven by the cleaner thread and the dirty ratio and not continuously the instant a newer value appears.
- min.compaction.lag.ms and max.compaction.lag.ms bound compaction timing in opposite directions protecting recent values from disappearing too soon while guaranteeing old ones do not linger forever.
- A tombstone stays visible for delete.retention.ms specifically so a slow consumer has a real chance to see the deletion before the evidence disappears.
- Backing a stream processing state store with a compacted changelog topic is one of compaction's most valuable real uses letting an application rebuild its state efficiently after any restart.
- uncleanable-partitions-count and max-compaction-delay turn compaction health from an assumption into something a team can actually monitor and alert on.
- Compaction fits a state shape of data (the current condition of something) and not an event shape where full history is exactly the point.
- Combining compact with delete and a retention.ms age limit gives a topic both compaction's storage efficiency and a hard guarantee that abandoned data eventually disappears completely.
- A slow enough consumer can miss a tombstone entirely which is why any consumer rebuilding state from a compacted topic should treat a long outage as a reason to rebuild from scratch rather than trust an incremental catch up.

