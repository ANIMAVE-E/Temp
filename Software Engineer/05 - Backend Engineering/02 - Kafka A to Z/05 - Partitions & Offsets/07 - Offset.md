# Offset

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-offset-m5

Module 2 already explained committing an offset. Auto versus manual commit and committing to Kafka versus an external store. All of that assumed you already knew what an offset actually is. This topic goes back and answers exactly that question in real depth.

Everything in the offset management and offset reset topics later in this module builds directly on the structural facts covered here. Getting this foundation solid first makes every later topic click into place much faster.

None of what follows requires memorizing any new command. It requires building an accurate mental picture of a number most people use daily without ever really examining closely.

---

## 1. What This Topic Means By Offset

Offset here is not the committing story from Module 2. It is the raw structural fact underneath that story: what number actually gets assigned to a message the instant it lands on a partition and everything that follows from that single fact.

In plain terms think of an offset as a message's permanent address inside its partition. This topic explains exactly how that address gets assigned and what it does and does not tell you.

---

## 2. An Offset Is A Position Not An Identity Of Its Own

Partition concept already described a partition as an append only sequence where every message gets a permanent position the instant it is written. An offset is exactly that position number.

![A message arriving at the broker the broker assigning the next sequential offset and that offset becoming permanent never reassigned or reused](../images/kafka-a-to-z-offset-m5/1789110691260-826577432.png)

*An offset is handed out once at write time and then never changes for the rest of that message's life in the log.*

The broker leading a partition assigns the very next available offset to every message it writes starting from zero and increasing by exactly one for each subsequent message with no gaps under normal circumstances and no way for two different messages on the same partition to ever share the same offset.

This assignment is a pure side effect of write order. It says nothing about the message's content its key or when it was logically created from a business point of view. It only says this message was the nth thing ever written to this specific partition.

Once assigned an offset never moves and never gets reused even after the message it originally pointed to eventually gets deleted through retention or removed through compaction. A gap where offset seven used to point to something that is now gone is completely normal and expected.

---

## 3. Where Gaps In Offsets Actually Come From

New Kafka users are often surprised the first time they notice a partition's offsets are not perfectly consecutive when read by a plain consumer. This is normal and has a specific well understood cause.

![offset ten holding a real message offset eleven holding a control record hidden from ordinary consumers and offset twelve holding the next real message](../images/kafka-a-to-z-offset-m5/1789110691568-554233548.png)

*A gap in the offsets a consumer actually sees usually means a control record or an aborted transaction marker occupies that number rather than any data ever having been lost.*

Kafka's transactional producer support introduced control records: small internal markers written directly into a partition's log to mark where a transaction commits or aborts. These records consume a real offset number but are never delivered to an ordinary consumer reading with default isolation settings.

An aborted transaction leaves behind exactly this kind of invisible gap. The data that was tentatively written as part of that transaction still occupied real offsets on disk but a consumer configured to only see committed data skips right over them as though they never existed.

Retention and compaction create a second unrelated kind of gap by physically deleting old records entirely. An offset that used to hold a now deleted message simply no longer exists anywhere meaning a seek to that exact number lands on whatever record happens to occupy the next valid offset instead.

Neither kind of gap indicates data loss in the sense of something going wrong. Both are entirely expected consequences of features this series already covered: Kafka transactions in a later module and compaction and retention already covered in Module 4.

---

## 4. Three Different Offset Concepts Living On One Partition

The word offset actually gets reused for three genuinely different concepts and confusing them is one of the most common sources of confusion for anyone new to Kafka's internals.

![The log end offset marking where the next write will land the high watermark marking the latest offset safely replicated across the ISR and the committed offset marking where a consumer group last checkpointed](../images/kafka-a-to-z-offset-m5/1789110691628-947710118.png)

*These three numbers usually sit at different points on the same partition and each answers a genuinely different question.*

The log end offset marks where the very next message written to a partition will actually land. It advances the instant the leader writes a new message regardless of whether that write has been replicated to any follower yet.

The high watermark marks the latest offset that has been safely replicated across the ISR and is therefore actually safe for a consumer to read under normal settings. The leader and follower and ISR topics already explained why this number can lag slightly behind the log end offset.

The committed offset is the one Module 2's Offset topic already covered in depth: a consumer group's own checkpoint recording how far that specific group has actually processed. It has nothing to do with replication and everything to do with one group's own reading progress.

Keeping these three straight matters because a question like why is my consumer not seeing the latest message could have three completely different correct answers depending on which of these three numbers is actually the bottleneck in a given situation.

If the log end offset and high watermark are close together but the committed offset lags far behind both the problem lives entirely on the consumer side. The consumer is simply not keeping up with data that is already safely written and fully available to read.

If instead the high watermark itself lags noticeably behind the log end offset the problem lives on the replication side most likely a follower falling behind which points a team toward checking replica health rather than consumer performance.

> **A tool reporting lag should specify which offset it measures against**
> 
> Consumer lag is technically the gap between a consumer group's committed offset and the log end offset but some tools measure against the high watermark instead. The difference is usually tiny but can matter during a genuine replication problem. It is worth knowing which one a specific monitoring tool actually uses before trusting its number during an incident.

---

## 5. Why The Same Offset Number Means Nothing Across Partitions

A subtle but important fact follows directly from offsets being assigned independently per partition. The number itself carries zero meaning outside the specific partition it belongs to.

![Partition zero offset forty two holding an order created event and partition one offset forty two holding a completely unrelated payment processed event](../images/kafka-a-to-z-offset-m5/1789110691720-779333916.png)

*Two messages sharing the exact same offset number on different partitions have absolutely nothing to do with each other.*

Every partition starts its own offset counter at zero and increments it independently of every other partition on the same topic. Partition zero reaching offset one million says nothing about how many messages partition one has received and the two numbers are never meant to be compared directly.

This is exactly why any tool or dashboard reporting a topic's overall progress needs to sum or compare lag per partition rather than treating one partition's offset as representative of the whole topic which is a mistake worth watching for when building custom monitoring around offsets.

A related mistake is assuming a busier partition always has a higher offset than a quieter one on the exact same topic. That is usually true in practice but only because a busier partition receives more writes over time and not because Kafka enforces any rule tying offset size to traffic volume directly.

> 💡 **Could Kafka have used one shared counter across an entire topic instead**
> 
> Technically yes but it would have defeated the entire point of splitting a topic into independent partitions in the first place. A shared counter requires coordination between every partition on every write which is exactly the kind of coordination the partition concept topic explained partitions exist to avoid. Independent per partition counters are what let every partition's leader assign offsets without ever needing to check in with any other partition first.

---

## 6. How The Sparse Index Makes Seeking To An Offset Fast

The partition topic already introduced index files as part of a segment's on disk structure. Revisiting that briefly here explains exactly how a seek to a specific offset actually resolves quickly even on a partition holding millions of messages.

![A seek to offset five thousand using a sparse index file that maps a nearby offset to a file position after which the broker scans forward a short distance to the exact offset](../images/kafka-a-to-z-offset-m5/1789110691828-623948534.png)

*The index does not need an entry for every single offset. A sparse mapping plus a short forward scan is enough to make seeking fast without bloating the index file itself.*

Rather than storing a file position for every single offset which would make the index roughly as large as the log itself Kafka stores entries only periodically for example every few kilobytes of log data and finds the nearest entry at or before the requested offset then scans forward a short distance to land exactly on it.

This sparse design keeps the index small enough to stay comfortably cached in memory while still making an arbitrary seek fast since the forward scan portion only ever covers a small bounded amount of data regardless of how large the overall segment has grown.

This same index also has to be rebuilt if it ever becomes corrupted or goes missing which a broker handles automatically during startup by scanning the actual log segment and regenerating the index entries from scratch.

Knowing this rebuild happens automatically is reassuring during an unexpected broker restart since a missing or damaged index file is a recoverable situation rather than a sign that the underlying message data itself has been lost.

Understanding this mechanism explains why seeking to a very specific offset is a cheap well supported operation rather than something that requires scanning an entire partition from the beginning which matters directly for the message replay topic later in this module.

---

## 7. Offsets And Transactions Together

The gaps section already mentioned control records briefly. Understanding a bit more about how a transactional producer interacts with offset numbering clears up a genuinely common point of confusion.

Every message written as part of a transaction still consumes a real offset the moment it is written to disk regardless of whether that transaction eventually commits or aborts. The offset is assigned at write time and transaction outcome is decided afterward.

A consumer reading with the default read committed isolation level never sees the data from an aborted transaction at all even though those offsets were genuinely consumed on disk. A consumer reading with read uncommitted sees everything including data that later gets marked aborted.

This is exactly why two consumers reading the exact same partition with different isolation settings can report different numbers of visible messages even though the underlying log on disk is identical for both of them.

A team building a monitoring tool that simply counts raw offset differences to estimate topic volume needs to account for this. That raw number can meaningfully overstate the actual amount of real business data a topic carries once transactions are in regular use.

---

## 8. Why Offset Uniqueness Only Holds Within One Partition

It is worth stating this guarantee precisely since it is easy to state it too broadly by accident. Kafka guarantees no two messages on the same partition ever share an offset. It makes no such promise across an entire topic.

A topic with four partitions can easily have four different messages all sitting at offset one hundred at the same time (one per partition) and this is completely normal rather than any kind of conflict or error.

Any system that needs a truly unique identifier for a message across an entire topic rather than just within one partition needs to combine the partition number and the offset together as a compound identifier since neither number alone is unique at the topic level.

This compound identifier pattern shows up often in systems that log which exact message caused a downstream error since simply recording the offset alone leaves out the partition needed to actually locate that specific message again later.

A well designed logging or tracing setup records both numbers together every time and treats the pair as the real identifier rather than ever logging just the offset by itself out of habit.

---

## 9. A Worked Example Reasoning Through An Offset Question

A team notices a partition's log end offset sitting at one hundred thousand while a specific consumer group's committed offset for that same partition sits at ninety eight thousand five hundred.

Working through the three concepts from earlier in this topic makes the situation clear immediately. The consumer group is roughly fifteen hundred messages behind the very latest write which is simply lag and not evidence of anything actually broken.

Checking the high watermark separately confirms it sits very close to the log end offset meaning replication itself is healthy and keeping up. The lag is purely a consumer processing speed question rather than a cluster health question.

This kind of quick triage (log end offset against high watermark against committed offset) is exactly the habit worth building any time an offset related question comes up rather than guessing at which layer is actually responsible for what looks like a discrepancy.

Writing this three step check down as a simple runbook entry saves a team from re-deriving the same reasoning from scratch every single time a similar question comes up during a future on call rotation.

Sharing that runbook with anyone newly joining an on call rotation also spreads this understanding beyond whoever originally figured it out reducing how often the same senior engineer gets paged just to explain the same three numbers again.

---

## 10. Common Offset Misunderstandings

- Assuming a gap in visible offsets always means data was lost rather than a control record or an aborted transaction marker
- Comparing raw offset numbers across two different partitions as though they represented the same amount of progress
- Confusing the log end offset with the high watermark when diagnosing a replication or visibility question
- Assuming seeking to an arbitrary offset requires scanning an entire partition from the very beginning

Every one of these traces back to treating offset as one simple idea rather than a term that quietly covers several genuinely distinct concepts depending on the exact context it is used in.

A quick habit worth adopting whenever the word offset appears in a conversation or a bug report is asking out loud which of the specific meanings this topic covered is actually intended before assuming everyone in the room means the same thing by it.

---

## 11. Quick Answers To The First Questions

#### 1. Can an offset ever be negative

No. A valid offset is always zero or a positive integer. A negative value returned by some client APIs is typically a sentinel meaning no offset is currently known rather than an actual position in the log.

#### 2. Does every partition on a topic start counting from the exact same offset when the topic is first created

Yes. Every partition begins at offset zero the moment it is created regardless of how many partitions the topic has or what order they were created in. Their counters simply advance independently from that identical starting point afterward.

#### 3. Does deleting messages through retention ever cause offsets to shift downward

No. Deleting old messages never renumbers anything that remains. The earliest available offset simply moves forward to whatever the oldest surviving message happens to be while every remaining message keeps the exact offset it always had.

#### 4. Is the log end offset the same thing as the number of messages ever written to a partition

Not exactly if any messages have ever been deleted. The log end offset always reflects the next number that will be assigned which keeps counting upward regardless of deletions. It reflects total messages ever written rather than messages currently present.

#### 5. Does compaction ever delete the message currently sitting at the log end offset

No. Compaction and retention only ever act on already closed segments and never the currently active segment a partition is still writing to. The very latest message a partition holds is always safe from being removed by either process.

#### 6. Do control records count toward consumer lag calculations

This depends on the specific tool computing lag. Some tools calculate lag purely from raw offset numbers which can include control records while others specifically account for them. Checking how a particular monitoring tool defines lag avoids a misleading number.

#### 7. Can two different topics ever share offset numbering

No. Offset numbering is scoped strictly to one partition of one specific topic. Two entirely different topics each start their own partitions at offset zero completely independently of one another.

#### 8. Does an offset ever get reassigned to a different message later

No. Once assigned an offset permanently refers to whatever message originally received it or to nothing at all if that message was later deleted. It never gets handed to a different message.

#### 9. Can a client read a specific offset from any broker regardless of which one is the partition leader

By default no. Reads normally go through the current partition leader though some Kafka setups support reading from a nearby follower replica for latency reasons. Either way the offset itself means exactly the same thing no matter which broker actually served the read.

---

**Key Takeaways**

- An offset is simply the permanent sequential position a message receives the instant it is written to a partition and it never changes for the rest of that message's life.
- Gaps in the offsets a consumer actually sees usually come from transactional control records or aborted transaction markers rather than genuine data loss.
- Log end offset high watermark and committed offset are three genuinely different concepts that happen to share the word offset and each answers a different question about a partition's state.
- The same offset number on two different partitions carries no shared meaning since every partition numbers its own offsets independently starting from zero.
- A sparse index lets Kafka seek to any specific offset quickly by finding a nearby entry and scanning forward a short bounded distance rather than reading an entire partition from the start.
- Retention and compaction can leave permanent gaps where an offset used to point to something that no longer exists which is expected behavior and not a sign of corruption.
- Diagnosing an offset related question well usually means checking which of the three distinct offset concepts is actually the bottleneck rather than treating offset as one single undifferentiated idea.
- This structural foundation is exactly what the offset management and offset reset topics later in this module build directly on top of.

