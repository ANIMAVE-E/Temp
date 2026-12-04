# Partition

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-partition

The topic before this one kept calling a partition a slice of a topic without ever opening one up to look inside. That stops now. A partition is where every promise Kafka makes about order speed and durability actually gets kept or broken.

Everything in this topic happens on one single machine at a time. No cluster talk. No controller. Just one partition sitting on one broker's disk and the very physical reasons it behaves the way it does.

---

## 1. A Partition Is Really Just A Folder Of Files

Open the data directory of any broker and look inside one partition's folder. There is no single giant file holding every message that partition has ever received. Instead there is a set of smaller files called segments.

![A partition folder containing two closed segment files holding older offset ranges and one active segment file currently receiving new messages](../images/kafka-a-to-z-partition/1788852781061-697671373.png)

*A partition on disk is really a small stack of segment files. Only the newest one is still being written to. Every older one is closed and immutable.*

Kafka only ever appends new messages to the newest segment which is called the active segment. Every other segment sitting behind it is closed and completely immutable. Nothing inside a closed segment ever gets edited again.

Once the active segment grows past a configured size or has been open longer than a configured time Kafka seals it and opens a brand new active segment to take over. This rolling behavior is what keeps any single file from growing forever.

Splitting a partition into many smaller segments instead of one huge file also makes deleting old data cheap. Deleting an entire expired segment file is close to instant. Trying to cut old messages out of the middle of one enormous file would be painfully slow by comparison.

### 1.1 The Two Files That Ride Along With Every Segment

Every segment actually comes as a small family of files sharing the same base name. The .log file holds the real message bytes. A matching .index file and .timeindex file sit next to it purely to make lookups fast.

The .index file maps an offset to a rough byte position inside the .log file so Kafka does not have to scan a segment from the very beginning every time a consumer asks for a specific offset. The .timeindex file does the same trick but keyed by timestamp instead of offset.

> **These index files are rebuildable not sacred**
> 
> If an index file ever gets corrupted or goes missing Kafka can regenerate it entirely from the corresponding .log file the next time that broker starts up. The .log file is the only piece of a segment that actually matters. Everything else is a performance shortcut built on top of it.

---

## 2. How A Key Decides Where A Message Lands

A producer sending a message with a key does not get to pick the partition directly. Kafka runs that key through a hashing function and uses the result to consistently choose one partition out of however many the topic has.

![A message with key customer dash 42 passing through a hash function modulo four which sends it to partition two while the other three partitions are not chosen](../images/kafka-a-to-z-partition/1788852781424-493382444.png)

*The same key always hashes to the same number. As long as the partition count never changes that same key keeps landing in the same partition every single time.*

This is exactly why a key is the tool you reach for whenever order matters between related messages. Every event carrying the same customer id lands in the same partition and a partition never reorders the messages sitting inside it.

A message sent without any key at all does not get this guarantee. Kafka spreads keyless messages across partitions on a rotation so that no single partition gets overloaded but two keyless messages sent back to back can easily land on two completely different partitions.

Notice the earlier note in this series about increasing partition count on an existing topic. Because the formula depends on the current partition count the very same key can start hashing to a different partition the moment that count changes which quietly breaks any ordering guarantee you were relying on.

---

## 3. Why Partition Count Is The Real Parallelism Dial

A topic with exactly one partition can never be read by more than one consumer inside the same consumer group at the same time. There is simply nothing left over to hand a second consumer even if that second consumer is sitting there idle and ready to help.

![A topic with one partition served by a single consumer next to a topic with four partitions served by four separate consumers working in parallel](../images/kafka-a-to-z-partition/1788852781500-766733770.png)

*Partition count sets a hard ceiling on how many consumers in one group can ever work on a topic at the same time. More partitions raises that ceiling.*

Four partitions raise that ceiling to four consumers all reading in parallel. A fifth consumer joining that same group at that point simply sits idle with nothing left to assign to it since every partition already has an owner.

This is the real reason partition count gets called Kafka's main parallelism dial. It is not about how fast a producer can write. It is about how many independent workers can ever read that topic side by side inside one consumer group.

> 💡 **More partitions is not automatically better**
> 
> It is tempting to read that last section and create every topic with fifty partitions just in case. Every partition carries real overhead in broker memory open file handles and metadata replicated across the entire cluster. A topic sized for far more parallelism than its actual consumers will ever use is mostly just adding operational weight for no real benefit.

---

## 4. The Leader Epoch: A Small Detail That Quietly Prevents Data Loss

Every time leadership for a partition changes hands Kafka stamps the new leader with a number called the leader epoch that only ever increases and never goes backward for that partition.

![A partition's leader epoch climbing from one to two to three as leadership moves from broker two to broker three to broker one across two separate crashes](../images/kafka-a-to-z-partition/1788852781547-22899836.png)

*The leader epoch only ever climbs. A follower can use it to tell a stale leadership claim from the real current one without any ambiguity.*

Picture a broker that briefly loses network contact with the rest of the cluster while still technically running. Meanwhile the cluster promotes a new leader and moves on without it. When the isolated broker's connection comes back it might still believe it is the leader.

The leader epoch is exactly what stops that confused old leader from doing damage. Every other broker and every client can compare epoch numbers and instantly recognize that a broker claiming leadership under an old epoch number is out of date and should be ignored.

Without this safeguard a stale leader could accept writes that directly conflict with what the real current leader has already accepted which risks two different versions of the truth existing at once. The leader epoch closes that gap cleanly.

---

## 5. Reading Through A Partition Sequentially

A consumer does not ask a broker for one message at a time. It sends a fetch request naming a partition and a starting offset and the broker reads forward from that point returning a whole batch of messages in one response.

The broker finds where to start reading using the segment's index file to jump close to the right byte position instead of scanning the whole segment from its very first byte every single time a fetch request comes in.

From that starting point the read itself is purely sequential straight through the file. Sequential disk access is dramatically faster than jumping around to random positions which is the same physical reason sequential writes made the append only design fast in the first place.

- The index file gets a fetch request close to the right position without a full scan
- Reading forward from there is sequential which disks and file systems handle efficiently
- Recently written data often still sits in the OS page cache avoiding a disk read entirely
- Kafka can hand bytes straight from disk or cache to the network without copying them through application memory first

That last point is a real technique called zero copy transfer. A broker serving a fetch request can use an operating system call that moves bytes directly from a file into a network socket without Kafka's own code ever touching or copying that data in between.

> **Why this makes rewinding a consumer more expensive than reading forward**
> 
> All of this speed assumes a consumer reading roughly where it left off last time which tends to still be warm in the page cache. A consumer that seeks far backward to replay old history is reading data far more likely to have been evicted from memory which means more real disk reads and a noticeably slower catch up than a consumer just keeping pace with new messages.

---

## 6. What A Partition Guarantees And What It Does Not

It is worth being precise here because this exact boundary trips up a lot of people building their first real system on Kafka.

A partition guarantees strict order for every message written into it. Message seven always comes after message six inside that same partition with no exceptions and no reordering once they are written.

A partition guarantees nothing at all about order relative to any other partition. Two messages sitting in different partitions of the same topic carry no promise about which one a consumer sees first even if one was produced slightly before the other in real time.

- Order is guaranteed only within a single partition never across an entire topic
- A partition does not guarantee exactly once delivery on its own without additional producer and consumer configuration
- A partition does not know or enforce anything about the meaning or schema of the bytes it stores
- A partition's durability depends entirely on its replication factor not on the partition concept by itself

Confusing topic level order with partition level order is one of the more common early misunderstandings. If your system genuinely needs a strict global order across everything in a topic the honest answer is using exactly one partition and accepting the parallelism ceiling that comes with it.

---

## 7. Common Partition Mistakes

- Assuming a topic guarantees order across all its partitions when it only guarantees order within each one
- Sending every message without a key and being surprised when related events land on different partitions
- Increasing partition count on a topic with key dependent ordering without checking what that does to existing keys
- Sizing partition count around today's traffic with no thought for what next year's traffic will need

None of these mistakes show up immediately. A topic can run for months looking perfectly healthy before traffic grows enough or a new consumer gets added that finally exposes one of these assumptions as false.

The fix for all four is the same habit repeated throughout this series. Decide partitioning key strategy and expected scale deliberately at the moment a topic is created rather than discovering the real requirements only after production data is already flowing through it.

---

## 8. How Compaction Actually Touches These Files

The previous topic covered log compaction as a concept keeping only the latest value per key. Compaction on disk actually works segment by segment rather than rewriting an entire partition in one enormous pass.

A background cleaner thread reads through older closed segments looking for keys that have since been overwritten by a newer message further along in the log. It writes a fresh compacted copy of that segment containing only the survivors and swaps it in for the original.

The active segment currently being written to is never touched by this process. Compaction only ever works on segments that are already closed which is one more reason the segment boundary matters more than it might first appear to.

> **Compaction needs spare disk space to do its job**
> 
> Building a fresh compacted copy of a segment before removing the original means a broker briefly needs extra disk headroom while a compaction pass runs. A broker running dangerously close to full disk can struggle to compact effectively at exactly the moment compaction would most help free up space.

---

## 9. Moving A Partition Between Brokers

The cluster topic already covered partition reassignment from the outside. Seeing what actually happens to the files during that move makes the process far less mysterious.

![Broker four copying partition five's segment files while broker one still holds the original copy, then broker one dropping the partition once broker four is fully caught up](../images/kafka-a-to-z-partition/1788852781597-177659503.png)

*A reassignment is really just copying segment files to a new broker in the background and only removing the old copy once the new one is fully caught up.*

The destination broker starts out with nothing and begins fetching segment files from an existing replica exactly the way a regular follower would. From the outside this looks identical to ordinary replication traffic.

Only once the new replica has fully caught up does Kafka switch it into the official replica set for that partition and drop the old copy. A reassignment that gets interrupted partway through leaves the original copy untouched and safe.

---

## 10. Choosing A Partition Count You Won't Regret

There is no single correct partition count that fits every topic. There is a reasonable process for picking one that avoids the two most common regrets: too few to ever scale and too many to comfortably manage.

- Start from how many consumers you realistically expect to run in parallel against this topic
- Add some headroom for growth since increasing partition count later is possible but not painless for keyed data
- Remember replication factor multiplies partition count in terms of total copies the cluster has to store and manage
- A few dozen partitions is plenty for the overwhelming majority of real topics

Teams that get burned here usually err in one of two opposite directions. Either they create every topic with a single partition out of habit and hit a parallelism wall the moment real traffic shows up or they create every topic with a hundred partitions out of caution and end up managing far more metadata and file handles than the actual workload ever needed.

### 10.1 A Worked Example

Say a team expects to eventually run eight consumer instances processing an orders topic at peak load. That number alone suggests at least eight partitions since a ninth consumer would otherwise sit idle with nothing left to claim.

Rounding up to twelve partitions leaves comfortable room for a future ninth tenth or eleventh consumer without needing a disruptive partition increase later. Going all the way to a hundred partitions for the same workload would be pure overhead with no consumer ever able to use most of them.

This same rough process of starting from real expected parallelism and rounding up modestly works for the overwhelming majority of topics most teams ever create.

---

## 11. Quick Answers To The First Questions

#### 1. Can a partition be read by more than one consumer group at once

Yes. The one consumer per partition limit only applies within a single consumer group. A completely separate consumer group can read every message in that same partition independently on its own schedule.

#### 2. Does a bigger segment size mean better performance

Not automatically. Larger segments mean fewer files to manage but also mean a broker holds onto expired data slightly longer since a whole segment only gets deleted once every message inside it has aged out.

#### 3. What happens if the active segment file gets corrupted

Kafka detects corruption during a broker restart and truncates the damaged segment back to the last verified good offset. Some very recent unacknowledged data can be lost in this scenario which is exactly why replication across multiple brokers matters so much.

#### 4. Can two partitions of the same topic sit on the same broker

Yes as long as they are not required to also serve as each other's replica which would defeat the purpose of replication. A broker holding two different partitions of the same topic for load spreading purposes is completely normal.

#### 5. Is the leader epoch the same thing as the offset

No. An offset tracks position within a partition's log. The leader epoch tracks which leadership term a given portion of that log was written under. They solve two different problems and Kafka uses both together to reason correctly about a partition's history.

#### 6. Does zero copy transfer skip disk entirely

No. Zero copy avoids an unnecessary memory copy on the broker's side while sending data it already has. If the data is not sitting in the page cache the broker still reads it from disk first. Zero copy only removes the wasted copying step that would otherwise happen afterward.

#### 7. Can a partition be reassigned to a broker that already holds another replica of it

No. Kafka never places two replicas of the same partition on the same broker since that would defeat the entire purpose of replication protecting against a single machine failing.

#### 8. What happens to in flight fetch requests during a partition reassignment

Consumers and producers keep talking to whichever broker currently holds the active leader for that partition throughout the reassignment. Only once the new replica takes over as leader does traffic actually shift and clients get redirected automatically.

#### 9. Does every partition have to use the same segment size

Segment size is a topic level setting so every partition belonging to that topic uses the same value by default. It is not something that varies partition by partition within one topic.

#### 10. Can a consumer read a partition's data without going through Kafka's client library

Technically the on disk format is documented well enough that specialized tools can read segment files directly for recovery or forensic purposes. In ordinary day to day use every consumer reads through the standard client protocol rather than touching files directly.

---

**Key Takeaways**

- A partition on disk is a small stack of segment files. Only the newest one is ever written to. Every older one is closed and immutable which makes old data cheap to delete.
- A message's key deterministically hashes to one partition as long as the partition count stays fixed. Keyless messages get spread around without that same guarantee.
- Partition count is Kafka's real parallelism ceiling for consumers inside one group. More partitions is not automatically better since every partition carries real cluster overhead.
- The leader epoch is a strictly increasing number stamped on every leadership change that lets the cluster reject a confused old leader trying to act after it has already been replaced.
- Moving a partition between brokers is really just copying its segment files to a new home in the background and only dropping the old copy once the new one is fully caught up.
- Pick a partition count from realistic parallelism needs plus some headroom rather than defaulting to either one partition out of habit or a huge number out of caution.
- Order is only ever guaranteed within a single partition never across an entire topic. Sequential reads and zero copy transfer are a large part of why fetching from a partition stays fast under real load.

