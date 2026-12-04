# Default partitioner

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-default-partitioner

Partition key explained that a key deterministically hashes to a partition. This topic finally opens up exactly what that hashing step is doing since every producer that never explicitly configures a partitioner is quietly relying on this exact algorithm without necessarily knowing it.

Understanding the default partitioner well matters even for teams who never plan to write a custom one since it explains behavior that otherwise looks mysterious like why increasing partition count changes where a key lands or why null key messages batch the way they do.

---

## 1. What The Default Partitioner Actually Is

The default partitioner is simply the routing logic Kafka runs automatically whenever a producer does not plug in its own custom one. Every producer uses it unless told otherwise.

In plain terms it is Kafka's built in answer to the question partition key raised: given a key how do we actually turn it into a partition number. This topic opens up exactly what that answer is.

---

## 2. The Murmur2 Hash For Keyed Messages

When a message carries a key Kafka's default partitioner runs that key through a specific well known hashing algorithm to turn it into a partition number.

![A key serialized to bytes passed through the murmur2 hash function its absolute value taken then reduced modulo the topic's partition count to produce the final partition number](../images/kafka-a-to-z-default-partitioner/1789105713398-601434070.png)

*This exact sequence runs identically every single time which is the entire foundation of the deterministic routing partition key already described.*

Murmur2 is a fast well distributed non cryptographic hash function chosen specifically for this use case because it produces a good spread of output values across typical real world keys without being expensive to compute on every single message a producer sends.

Being non cryptographic matters here in a good way. A cryptographic hash function is deliberately expensive to compute so that it resists being reversed or predicted. Those are properties that are actively unnecessary overhead for something that simply needs to route messages quickly and evenly.

Taking the absolute value before the modulo step matters because a hash function's raw output can be negative and a negative result fed directly into modulo could produce a negative partition number which is not a valid partition and would break the whole mechanism.

This is a small implementation detail but it is exactly the kind of detail worth knowing if you ever find yourself implementing this same computation independently (in a monitoring tool for example) since skipping the absolute value step would produce a different incorrect result for any key whose raw hash happens to come out negative.

The modulo by the current partition count is exactly the step that ties a key's assigned partition to how many partitions the topic actually has right now which is why partition key already warned that this assignment is not permanent across a partition count change.

It is worth noticing that none of these steps involve looking at the value of the message at all only the key. Two messages with identical keys but completely different values still land on exactly the same partition since the algorithm genuinely never inspects the value for routing purposes.

This separation between key and value is deliberate and consistent with how the topic naming topic already described a message's schema. The key and the value are two genuinely separate concerns serialized and handled independently throughout the entire producer pipeline.

---

## 3. Why The Same Key Always Produces The Same Partition

A detail worth being explicit about is that this entire computation has no dependency on anything outside the key itself and the current partition count which is exactly what makes it reliable across an entire distributed system of many independent producers.

![Two separate producer instances both hashing the key customer-482 and both arriving at the exact same partition number](../images/kafka-a-to-z-default-partitioner/1789105713773-780821061.png)

*Murmur2 is a pure function. No producer instance identity timing or state ever factors into the result which is exactly why many independent producers agree without ever coordinating.*

This is worth appreciating precisely because it looks unremarkable. Two producer processes running on different machines started at different times with no communication between them still route the same key to the same partition purely because they are both running the identical deterministic algorithm against the identical input.

This property is what makes the co-partitioning pattern from the partitioning strategy topic actually work in a distributed system with many producers since no coordination step is needed for every producer to agree on where a given key's data belongs.

It is also worth appreciating what this determinism does not guarantee. Nothing about murmur2 tries to spread similar looking keys apart or cluster them together. It simply produces a well distributed but otherwise unpredictable looking mapping which is exactly the property a good general purpose hash function needs to avoid accidental clustering.

A team that needs a more specific human predictable mapping (keys starting with a certain prefix always landing in a certain partition range for example) cannot get that from the default partitioner at all and needs the custom partitioner covered next instead.

---

## 4. Sticky Partitioning For Messages With No Key

The default partitioner handles a message with no key completely differently from a keyed one since there is no key to hash in the first place and how it evolved here is worth understanding on its own.

![The old default before Kafka 2.4 spreading null key messages round robin per individual message into small scattered batches compared to the newer sticky default filling one partition per batch into larger more efficient batches](../images/kafka-a-to-z-default-partitioner/1789105713891-451912663.png)

*The newer sticky behavior produces meaningfully larger batches for the exact same amount of null key traffic purely by changing how partitions are chosen.*

Older Kafka versions distributed null key messages in strict round robin fashion moving to the next partition on every single message. This spread load evenly but fragmented batches badly since a batch is built per partition and switching partitions constantly means each individual batch stays small before it gets sent.

Kafka 2.4 introduced sticky partitioning as the new default filling one partition with as large a batch as possible before switching to the next dramatically improving batching efficiency for null key traffic without sacrificing overall even distribution measured over time.

> **Sticky partitioning still balances load evenly just not per message**
> 
> It is worth being clear that sticky partitioning does not favor one partition over others long term. It simply changes the unit of switching from per message to per batch meaning load still spreads evenly across all partitions over any reasonably sized window of time just with far better batching efficiency along the way.

---

## 5. Configuring Or Replacing The Partitioner

The default partitioner is not hardcoded into every producer. It is simply what runs when a producer does not configure anything different controlled through a specific well known producer setting.

![The partitioner.class producer configuration using the default partitioner when left unset or using a specified custom partitioner class when configured](../images/kafka-a-to-z-default-partitioner/1789105713959-99711976.png)

*Swapping in a custom partitioner (the subject of the very next topic) is as simple as pointing this one configuration at a different class.*

partitioner.class accepts the fully qualified class name of any partitioner implementation and leaving it unset simply means the producer falls back to the built in default partitioner covered throughout this entire topic.

This is exactly the mechanism the custom partitioner topic builds on next meaning everything learned here about murmur2 hashing and sticky partitioning is the specific baseline behavior that a custom partitioner exists to override or extend.

It is worth noting this configuration lives entirely on the producer side. A consumer has no equivalent setting and no say in how messages were originally partitioned. It simply reads whatever partition each message actually ended up on.

---

## 6. The partitioner.ignore.keys Setting

A lesser known configuration lets a producer keep using keys for reasons unrelated to partitioning (logging or downstream filtering for example) while still getting sticky partitioning's batching benefit instead of key based hash routing.

![partitioner.ignore.keys set to true causing keyed messages to use sticky distribution instead of hash based routing compared to the default false setting where keyed messages still use murmur2 hash routing](../images/kafka-a-to-z-default-partitioner/1789105714026-801716405.png)

*This setting exists specifically for the case where a key is genuinely useful information but was never actually meant to control which partition a message lands on.*

Setting partitioner.ignore.keys to true tells the default partitioner to treat every message as if it had no key at all for partitioning purposes specifically while the key itself is still attached to the message and still visible to any consumer reading it.

This is a genuinely niche setting worth knowing exists rather than reaching for casually since the vast majority of systems that attach a key to a message do so specifically because they want that key to control partition assignment which is exactly what partition key already covered in depth.

A realistic case where this setting genuinely helps is a system migrating away from a key based scheme it no longer needs for ordering but still wants to keep the key around temporarily for backward compatibility with existing consumers reading that field without paying the uneven distribution cost of a low cardinality key still driving partition routing.

Reaching for this setting without such a specific reason usually signals a design that would be clearer served by simply removing the key entirely once it truly serves no purpose rather than keeping a key around and explicitly telling Kafka to ignore it for routing.

---

## 7. Sticky Partitioning And Producer Batching Configuration

Sticky partitioning's benefit does not exist in isolation. It works together with the producer's own batching settings and understanding that relationship explains why the improvement over the old round robin approach is as significant as it is.

linger.ms controls how long a producer waits hoping to accumulate more messages before sending a batch and batch.size caps how large that batch can grow. Sticky partitioning gives both of these settings a real chance to do their job since messages destined for the same partition now actually accumulate together instead of being scattered thin across every partition immediately.

Under the old round robin approach even a generous linger.ms setting could not help much since consecutive null key messages were deliberately sent to different partitions meaning each partition's batch stayed small regardless of how long the producer was willing to wait.

This is a good example of why understanding partitioning strategy and producer configuration together matters more than tuning either one in isolation since the two settings genuinely interact to determine real world throughput for null key traffic.

A team migrating a high volume unkeyed logging pipeline from an older Kafka client to a newer one that includes sticky partitioning by default often sees a real throughput improvement purely from this change without touching a single line of application code themselves.

---

## 8. Inspecting What Partition A Message Would Actually Get

Since the entire algorithm is deterministic and fully documented it is possible to compute ahead of actually producing a message exactly which partition a given key would land on for a topic with a known partition count.

Most Kafka client libraries expose a way to call the partitioner logic directly against a sample key without actually producing anything which is exactly the mechanism behind the distribution testing technique partition key already recommended running before committing to a key choice.

Being able to compute this ahead of time rather than only observing it after messages have already been produced turns key and partition planning from a guessing exercise into something that can be verified with actual numbers before a topic ever sees real production traffic.

This same computation is also genuinely useful during incident investigation. Given a specific key that a consumer reports missing or delayed computing which partition that key actually belongs to immediately narrows the search from an entire topic down to one specific partition worth inspecting.

Keeping a small internal tool or script that performs this calculation built once and reused across incidents saves real time compared to reasoning it out manually under the pressure of an active production issue.

This same small tool doubles as a useful teaching aid for anyone new to a team letting them see the abstract hashing description in this topic actually produce a concrete partition number for a real key they choose themselves.

---

## 9. How Kafka's Default Behavior Got Here

The sticky behavior described earlier was not always simply the default partitioner's built in logic. It is worth knowing the short history since older documentation and older Kafka deployments can still describe things slightly differently.

Sticky partitioning was first introduced as a separate opt in class that a producer had to explicitly configure through partitioner.class if it wanted this improved batching behavior instead of the then current round robin default.

Kafka 2.4 folded that same sticky logic directly into the default partitioner itself making it the behavior every producer gets automatically without needing to configure anything which is exactly why a producer upgraded across this version boundary sees its null key batching behavior change without any configuration change of its own.

This history matters practically for one reason. A team running a Kafka client library old enough to predate this change may still be seeing the older round robin behavior even today which is worth checking directly rather than assuming every deployment automatically benefits from sticky partitioning.

Checking a client library's own release notes for the version in use rather than assuming based on the broker's version alone matters here since the partitioner logic lives in the producer client and not on the broker and the two can genuinely be running different generations of this behavior in the same system.

---

## 10. A Worked Example Reasoning Through Hash Behavior

A team notices that after doubling a topic's partition count from four to eight some keys that used to share a partition together now land on different partitions than each other going forward.

This is expected and directly follows from the modulo step in this topic's very first section. The hash value for each key did not change at all but the modulo divisor did (from four to eight) which can change the remainder and therefore the resulting partition number for any given key.

The practical lesson echoes what partition key already warned about. Any consumer relying on a stable mapping between a specific key and a specific partition number needs to treat a partition count change as a real event worth accounting for and not an invisible operational detail.

The team resolves this specific case by confirming that no consumer actually depended on the old mapping directly only on the general per key ordering guarantee which the modulo change does not break since a key still always lands on one consistent partition going forward just possibly a different one than before the change.

This distinction (between a key having a stable partition forever versus a key having a consistent partition going forward from any given point) is subtle but important and confusing the two is a common source of unnecessary worry when a partition count change is actually perfectly safe for most real use cases.

Framing the concern this precisely rather than reacting to a vague sense that partitioning changed is what turns an anxious escalation into a calm confirmable technical question with a clear testable answer.

---

## 11. Common Default Partitioner Misunderstandings

- Assuming the default partitioner behaves the same way across every Kafka client version when the sticky partitioning change genuinely altered null key behavior at a specific version
- Believing partitioner.ignore.keys removes the key from the message entirely rather than just excluding it from the partitioning decision
- Expecting a key's partition assignment to survive a partition count change when the underlying modulo math guarantees it generally will not
- Overlooking that murmur2 is deterministic and assuming partition assignment involves some element of randomness or producer specific state

Every one of these traces back to treating the default partitioner as an unexamined black box rather than the well defined documented algorithm it actually is.

The fix for all of them is really the same habit. Whenever a partition assignment question comes up actually walk through the specific steps this topic laid out: serialize the key hash it take the absolute value apply modulo rather than relying on intuition or a half remembered assumption about how it works.

That habit alone applied consistently is really the whole value of this topic. A precisely understood default algorithm turns partitioning from something that feels like magic into something anyone on the team can reason about confidently from first principles.

---

## 12. Quick Answers To The First Questions

#### 1. Does the default partitioner ever change its behavior based on message size or content

No. For keyed messages it only ever looks at the key's bytes and for null key messages it only looks at batching state. The message value or size stay completely irrelevant to the partitioning decision.

#### 2. Is murmur2 the same hash function used anywhere else in Kafka's internals

Murmur2 is specifically chosen here for its speed and distribution quality on typical key data. Other parts of Kafka's internals such as checksums for data integrity use entirely different algorithms suited to their own specific purpose.

#### 3. Does the default partitioner behave differently for different key data types such as a string versus a number

No. The partitioner never sees a key's original data type at all only its serialized bytes which are what murmur2 actually hashes. Two keys that serialize to the same bytes hash identically regardless of what type they started as before serialization.

#### 4. Can partitioner.class be changed on a running producer without restarting it

No. This is a producer configuration read once at producer creation time. Changing it requires restarting the producer with the new configuration applied. It cannot be swapped while the producer instance keeps running.

#### 5. Does the default partitioner's behavior differ between different Kafka client languages

The underlying algorithm (murmur2 hashing and sticky partitioning) is standardized and reimplemented consistently across every official client library whether Java Python or another language precisely because different producers written in different languages still need to agree on the same partition for the same key.

#### 6. Does the consumer side need to know anything about which partitioner a producer used

Not directly. A consumer simply reads whatever partition a message actually landed on. It only needs to know the partitioning approach conceptually if it depends on ordering guarantees that assume messages were keyed a specific way.

#### 7. Does sticky partitioning apply to keyed messages at all

No. Sticky partitioning only ever applies to messages with no key or to keyed messages when partitioner.ignore.keys is explicitly set. A keyed message with default settings always uses murmur2 hash routing regardless of any batching considerations.

#### 8. Can murmur2 produce the exact same hash for two genuinely different keys

In principle yes. A hash collision is always theoretically possible for any hash function mapping a large input space to a smaller output space. In practice this is extremely rare and does not cause any correctness problem since a collision simply means those two different keys happen to share a partition which Kafka already handles as completely normal.

---

**Key Takeaways**

- The default partitioner hashes a keyed message's key using murmur2 takes its absolute value then applies modulo against the current partition count to get a final partition number.
- This computation is a pure deterministic function with no dependency on producer identity or timing which is exactly why many independent producers agree on routing without any coordination.
- Null key messages use sticky partitioning by default since Kafka 2.4 filling one partition per batch for much better batching efficiency than the older per message round robin approach.
- partitioner.class controls which partitioner implementation a producer actually uses defaulting to this built in algorithm when left unconfigured.
- partitioner.ignore.keys lets a producer keep a key attached to a message for other purposes while still using sticky partitioning instead of hash based routing.
- A partition count change alters the modulo math this entire algorithm depends on meaning a key's assigned partition is not guaranteed to survive a partition count change.
- Most client libraries expose a way to compute a key's partition ahead of time turning partition planning into something verifiable with real numbers rather than a guess.
- Understanding this default algorithm in depth is exactly the foundation the custom partitioner topic builds on next.

