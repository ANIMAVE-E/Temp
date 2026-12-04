# Partition key

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-partition-key

Partition concept left off with a single question. How does a message actually decide which lane it belongs in. The answer for the vast majority of real Kafka usage is the key attached to that message.

Every message a producer sends carries an optional key alongside its value. That key is not part of the business data itself. It exists purely to control routing and understanding exactly how it does that is what this topic is about.

---

## 1. What A Partition Key Actually Is

A partition key is simply an extra piece of data attached to a message whose only job is deciding which partition that message ends up on. It never affects the business meaning of the message itself.

In plain terms think of the key as an address label stuck to a message. Kafka reads that label and uses it to decide which lane from the partition concept topic the message travels down.

---

## 2. From Key To Partition Number

A key is not a partition number itself. It is turned into one through a deterministic hashing step that runs the same way every single time for the same key.

![A message with key customer-482 passing through a hash function to produce a partition number computed as the hash value modulo the topic's partition count](../images/kafka-a-to-z-partition-key/1789104840025-588364628.png)

*The same key always produces the same hash and the same hash modulo a fixed partition count always lands on the same partition.*

This is what makes the guarantee from the partition concept topic actually true in practice. Every message carrying the exact same key produced at any time from any producer instance resolves to the exact same partition because the hash function itself has no randomness or state involved at all.

The default partitioner topic goes into the specific hashing algorithm Kafka uses by default. For now the important idea is simply that the key deterministically decides the partition and nothing else about the message (not its value not its timestamp) plays any role in that decision.

It follows directly from this that partition assignment is entirely a function of the key and the partition count and never of when a message happens to be produced. Two messages with the same key produced years apart still land on exactly the same partition as long as the partition count itself has not changed in between.

This determinism is also why a partition count increase discussed in Module 4's Topic partitions topic is such a significant decision. It changes the very math this hashing step depends on meaning the same key can start landing on a different partition than it used to the moment that count changes.

A consumer maintaining local state keyed the same way as the topic should treat any partition count change as a signal to double check its own assumptions since historical data written before the change and new data written after it can now map to different partitions for what is otherwise the exact same key.

---

## 3. What Happens With No Key At All

A key is optional. A producer can send a message with no key and Kafka still has to decide where that message goes just through a different mechanism entirely.

![A keyed message always resolving to the same partition compared to a null key message following sticky batch distribution across partitions over time](../images/kafka-a-to-z-partition-key/1789104840316-43540963.png)

*Without a key Kafka spreads messages for load balancing rather than routing them for any grouping based reason.*

Modern Kafka producers handle null key messages using what is called sticky partitioning: filling one partition with a batch of messages before moving to the next rather than switching partitions on every single message. This keeps batches large and efficient while still spreading load reasonably evenly over time.

The practical implication is straightforward. Sending messages with no key is a reasonable choice when there is no meaningful grouping and pure load spreading is the only real goal but it forfeits any of the per key ordering guarantee that the partition concept topic already explained matters for related events.

A common real example of a genuinely keyless topic is a raw metrics or logging pipeline where every individual log line is independent of every other one and the only goal is spreading ingestion load evenly across the cluster's brokers as fast as possible.

Recognizing this genuinely keyless case matters just as much as recognizing a case that needs a key since forcing an artificial key onto data with no real grouping only adds complexity without buying any actual ordering benefit in return.

---

## 4. Cardinality: How Many Distinct Values A Key Actually Has

Choosing a good key is mostly a question of cardinality: roughly how many distinct values that key can realistically take across the traffic a topic actually sees.

![A low cardinality key like status with only three possible values leaving most partitions idle compared to a high cardinality key like customer id spreading evenly across every partition](../images/kafka-a-to-z-partition-key/1789104840225-550195630.png)

*A key's cardinality directly limits how many partitions can ever actually receive traffic regardless of how many partitions the topic has.*

A key like an order status field with only a handful of possible values such as created shipped and delivered can never actually use more partitions than it has distinct values no matter how many partitions the topic was created with. Most of that parallelism simply sits unused.

A key like a customer id or an order id with a huge and constantly growing number of distinct values spreads naturally across every partition a topic has making full use of whatever parallelism the topic was actually designed for.

This is precisely why the partition concept topic's advice to size partition count around real consumer parallelism only pays off if the chosen key's cardinality can actually reach that many partitions in the first place. A high partition count paired with a low cardinality key wastes most of that capacity.

A practical rule worth applying whenever choosing a key is estimating its cardinality against the topic's actual partition count before committing and aiming for a key whose distinct value count comfortably exceeds the partition count many times over and not just barely matches it.

Comfortably exceeding partition count matters because even a key with technically enough distinct values can still leave a few partitions thin if the values happen to map unevenly through the hash function which is a separate and additional concern from skew in the actual traffic itself.

---

## 5. Skew: When Cardinality Alone Is Not Enough

Even a genuinely high cardinality key can still produce uneven load if the actual distribution of traffic across those values is far from uniform in practice.

![One disproportionately hot key overloading a single partition compared to evenly spread keys balancing load across every partition](../images/kafka-a-to-z-partition-key/1789104840373-840130128.png)

*Cardinality counts how many distinct values exist. Skew describes whether traffic is actually spread evenly across those values in reality.*

A customer id key technically has extremely high cardinality but if one enormous customer accounts for half of a system's total traffic that single customer's partition still ends up carrying a hugely disproportionate share of load compared to every other partition.

This exact scenario is what Module 4's Topic partitions topic described as a hot partition and it is worth recognizing here that the root cause traces directly back to a key choice and not to anything wrong with the partitions themselves or how they were sized.

Detecting this kind of skew early by actually measuring per partition traffic rather than assuming a high cardinality key automatically means even distribution catches the problem while it is still a design conversation rather than a production incident.

Skew is often predictable in advance if a team is honest about the actual shape of its business. A ride sharing platform a retail marketplace and a social network all have a small number of unusually large accounts and any key based on account identity should expect that reality rather than being surprised by it later.

One practical mitigation when a hot key genuinely cannot be avoided borrows from the key salting technique the topic partitions topic already introduced: appending a small random suffix to just the hottest key's value to spread its own traffic across a handful of partitions instead of one.

Salting a hot key does complicate the consumer side since a consumer now has to reassemble that one logical entity's data back together from multiple partitions instead of finding it all in one place. That is exactly the tradeoff the topic partitions topic described when it first introduced this technique.

---

## 6. Composite Keys For Compound Grouping

Sometimes the meaningful grouping a system actually needs is not a single field but a combination of two or more and a composite key built by joining several fields together handles this cleanly.

![A region field and a customer id field combined into one composite key string that groups messages by both region and customer together](../images/kafka-a-to-z-partition-key/1789104840430-493927197.png)

*A composite key is still just one string as far as Kafka's hashing is concerned. The compound meaning lives entirely in how that string was constructed.*

A common pattern joins two fields with a clear separator producing something like us-east:customer-482 which groups every message sharing both that region and that customer into the same partition while still spreading different combinations broadly across the topic.

This matters when a consumer needs order preserved across a compound grouping rather than a single field alone such as a system processing events per store per day where store alone would be too coarse and day alone would mix unrelated stores together in the same partition.

> **A composite key changes cardinality math too**
> 
> Combining two fields into one key typically increases overall cardinality compared to either field alone since the composite now has as many distinct values as the two fields combined can produce together. This usually helps spread load more evenly but it is still worth checking that the resulting distribution is not skewed by one particular combination being disproportionately common.

---

## 7. Keys Are Part Of A Topic's Contract

The topic naming topic already emphasized documenting a topic's schema for anyone producing or consuming it. The key deserves the exact same treatment since silently changing what a topic uses as its key is a breaking change even if the value's schema never moves at all.

A consumer that built local state assuming a topic is keyed by customer id will produce completely wrong results if a producer starts keying by order id instead even though nothing about the actual data fields changed because every guarantee about which messages land together depends entirely on the key choice staying consistent.

Treating key choice as a documented deliberate part of a topic's design right alongside its value schema avoids this exact category of quiet hard to diagnose bug showing up much later after a well meaning change.

A short line in a topic's documentation stating exactly what field the key represents and why that field was chosen over any alternative gives a future engineer everything they need to evaluate whether a proposed change is actually safe before making it.

This is a small amount of writing that pays for itself the very first time someone considers changing what a topic is keyed by since it turns what could be a guessing game about original intent into a quick confident check against a documented decision.

---

## 8. Keys And Compacted Topics

The topic compaction topic already explained that compaction works by keeping only the latest record per key. That single sentence quietly makes the key choice even more important for a compacted topic than for a plain event topic.

A compacted topic with no key or a key that does not actually identify the entity a record represents cannot be compacted meaningfully at all. Kafka has no way to know two records represent the same logical thing to collapse down to just the latest one unless the key itself is the thing making that identity explicit.

This is exactly why a state store changelog topic (the pattern the compaction topic described) always keys its records by whatever identifier the state itself is tracking: an account id a session id a device id since that identifier is the only thing telling compaction what latest actually means for a given key.

Designing a key with an eventual compacted use case in mind even for a topic not currently compacted is worth doing anytime an entity has an obvious natural identifier since it keeps that option genuinely available later without requiring a breaking rekey.

This is a small piece of forward thinking that costs nothing at design time since choosing a natural identifier as a key is usually the right call for ordinary event topics anyway and it happens to also be exactly what a future compacted use case would need.

---

## 9. Testing A Key Choice Before Committing To It

Because key choice is a genuine breaking change once consumers depend on it it deserves the same kind of validation before launch that a database schema decision would and not just a reasonable sounding guess.

A simple test runs a representative sample of real or realistic production data through the exact same hashing logic the default partitioner uses then counts how many records actually land on each partition turning cardinality and skew from a theoretical concern into an actual measured distribution.

Seeing the real numbers from this kind of test catches problems early that intuition alone often misses since a key that sounds like it should distribute evenly (like a customer id) can still reveal a surprisingly lopsided distribution once actual production traffic patterns are accounted for.

This test is cheap to run and worth repeating anytime a topic's traffic pattern changes meaningfully such as a large new customer onboarding since a key distribution that looked healthy at launch can quietly become skewed as the underlying business itself changes shape.

Building this kind of check into a topic's own creation checklist alongside the naming and configuration review the topic naming and topic creation topics already recommended keeps key validation from being a step that only happens when someone happens to remember it.

---

## 10. A Worked Example Choosing Between Two Reasonable Keys

A ride sharing system produces an event every time a ride changes state: requested matched started completed. Two keys look reasonable at first glance. Driver id and rider id.

Keying by driver id groups every ride a given driver takes into one partition which is useful for a consumer computing per driver metrics like total rides completed today since it can process one driver's full history sequentially without ever needing to coordinate across partitions.

Keying by rider id instead groups every ride a given rider takes together useful for a completely different consumer building a per rider ride history view instead. Neither key is objectively correct. Each one optimizes for a different consumer's actual access pattern.

In practice a system with both needs often solves this by producing to two separate topics one keyed by driver id and one keyed by rider id echoing the topic concept topic's earlier point that different access patterns are often better served by different topics than by forcing one key to satisfy every consumer at once.

An alternative some teams reach for instead is a single topic keyed by ride id itself accepting that neither the per driver nor the per rider consumer gets strict ordering guarantees but gaining the simplicity of one topic and one clear identifier that both consumers can filter against independently.

Which of these two approaches is actually right depends entirely on whether either consumer genuinely needs strict ordering for its use case or whether both are simply aggregating data where eventual consistency across a short time window is perfectly acceptable.

---

## 11. Common Partition Key Mistakes

- Choosing a low cardinality key without checking whether it can realistically use the topic's actual partition count
- Assuming high cardinality alone guarantees even load without checking for a hot key skewing real traffic
- Changing a topic's effective key without treating it as the breaking change it actually is for existing consumers
- Using no key at all for data that genuinely needs per grouping ordering then being surprised when related events arrive out of order

Every one of these comes from treating key choice as a minor implementation detail rather than the single decision that actually determines whether a topic's parallelism and ordering behave the way a system genuinely needs them to.

A short checklist before finalizing any key choice (does this need per grouping order is the cardinality genuinely high is the distribution likely to be even and is the choice documented) catches nearly every mistake on this list before a topic ever reaches production traffic.

---

## 12. Quick Answers To The First Questions

#### 1. Does a message's key ever change which partition it lands on if the topic's partition count changes

Yes. Since the partition is computed from the key's hash modulo the current partition count increasing partition count changes that computation going forward meaning the same key can map to a different partition than it did before the change for any newly produced message.

#### 2. Can two different keys ever land on the same partition

Yes this is completely normal and expected. Many distinct keys hashing to the same partition is exactly how a topic with far more distinct key values than partitions still works. Each partition simply ends up holding many different keys.

#### 3. Does choosing a good key require knowing anything about hashing algorithms in detail

No not for the vast majority of teams. Understanding cardinality skew and consistency across time covers nearly every real decision. The default partitioner topic is there for anyone who wants the deeper mechanical detail of the hash function itself.

#### 4. Is the key visible to a consumer reading the message

Yes the key is part of the message itself and is delivered to every consumer alongside the value which is exactly what lets a consumer building local state key its own storage the same way the topic is partitioned.

#### 5. Does an empty string key behave the same as a null key

No these are different. An empty string is still a real valid key value that hashes to a specific partition and every message using it lands on that same partition consistently unlike a genuinely null key which uses sticky partitioning instead.

#### 6. Should a key ever be something that changes over an entity's lifetime such as a status field

Generally no. A key that changes over time causes related events for the same underlying entity to scatter across different partitions depending on when they were produced breaking the very ordering guarantee choosing a key was meant to provide in the first place.

#### 7. Does the key affect how a message is compressed or serialized

No the key and value are serialized and compressed entirely independently. Choosing a key never constrains what serialization format the value itself uses since the two travel through completely separate parts of the producer's pipeline.

#### 8. Can a key be a complex structure like a JSON object rather than a simple string

Yes as long as it is serialized to bytes consistently. The important requirement is that the same logical key always produces the exact same serialized bytes since even a semantically identical object serialized in a different field order would hash differently and break the routing guarantee.

---

**Key Takeaways**

- A key is deterministically hashed into a partition number guaranteeing every message with the same key always lands on the same partition.
- A message with no key uses sticky partitioning for load balancing trading away per key ordering for simplicity when no meaningful grouping actually exists.
- Cardinality (how many distinct values a key can take) sets a hard ceiling on how many partitions that key can ever actually put traffic on.
- Skew describes whether traffic is spread evenly across those distinct values and even a high cardinality key can still produce a hot partition if one value dominates real traffic.
- A composite key built by joining multiple fields together supports compound grouping but its resulting cardinality and skew still deserve the same scrutiny as any single field key.
- Key choice is part of a topic's contract with every producer and consumer and changing it silently is a breaking change even when the value schema never moves at all.
- Different consumers with genuinely different access patterns are often better served by separate topics keyed differently than by forcing one key to satisfy every use case at once.
- A key that changes over an entity's lifetime breaks the entire point of keying since related events for that entity would no longer reliably land on the same partition.

