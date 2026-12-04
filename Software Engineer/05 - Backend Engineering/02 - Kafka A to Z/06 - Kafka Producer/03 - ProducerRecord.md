# ProducerRecord

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-producerrecord

Producer API already touched headers a timestamp and an explicit partition override briefly while covering the wider send call contract. This topic slows down and treats ProducerRecord as what it really is. A small carefully designed data structure worth understanding field by field.

Every single message a producer ever sends starts life as one of these objects. Getting comfortable with exactly what it holds and how it behaves pays off every time you write code that constructs one.

None of what follows requires memorizing a specific client library's exact method signatures. The field level concepts here carry across every mainstream Kafka client regardless of the surrounding syntax.

---

## 1. What ProducerRecord Means Here

This topic is about the actual object you build in code before ever calling send. Not the API that accepts it and not the internal machinery that processes it afterward.

In plain terms think of a ProducerRecord as a filled out shipping label attached to a package. Everything Kafka needs to know about where a message goes and how it should be treated lives on this one small object.

Every section below walks through one field or one behavior of that label in turn building toward a complete confident picture of the object you will end up constructing constantly in real code.

---

## 2. Every Field In One Place

A ProducerRecord carries six pieces of information total though most real messages only ever set a handful of them explicitly.

![A ProducerRecord holding a topic an optional partition a key a value an optional timestamp and headers](../images/kafka-a-to-z-producerrecord/1789153668269-888296885.png)

*Only topic and value are ever truly required. Every other field has a sensible default when left unset.*

topic names the destination and is the one field every single record must always specify. There is no default here since Kafka genuinely has no way to guess where a message should go.

value carries the actual business content of the message and is almost always required too though a null value has one very specific meaning covered later in this topic rather than being simply an oversight.

key drives the partitioning decision the partition key topic already covered in depth and can be left null entirely for data with no meaningful grouping need.

partition when explicitly set overrides the normal key based hashing entirely which the producer API topic already flagged as a deliberate escape hatch worth reaching for only in genuinely specific situations.

timestamp interacts directly with the message.timestamp.type setting the topic configuration topic already explained and headers carry small metadata pairs riding alongside the message without being part of its actual business content.

Together these six fields cover everything a single message genuinely needs to express. Nothing about ordinary Kafka usage ever requires adding custom fields beyond what this small well defined object already provides.

---

## 3. The Different Ways To Construct A Record

Most Kafka client libraries offer several different ways to build a ProducerRecord depending on exactly how many of those six fields a given message actually needs to specify.

![Four constructor shapes ranging from just topic and value up through topic partition timestamp key value and headers all together](../images/kafka-a-to-z-producerrecord/1789153668667-587277274.png)

*Choosing the simplest constructor that actually covers what a specific message needs keeps calling code clean and easy to read.*

The simplest shape takes only a topic and a value which suits a genuinely keyless message with no need for any explicit partition or extra metadata at all.

A shape adding a key on top of topic and value is by far the most common in real production code since most meaningful data genuinely does have a natural grouping worth preserving through keying.

The fullest shape accepts every field at once including an explicit partition a timestamp and headers. It is reserved for the less common situation where a message genuinely needs to specify all of them together in one call.

Choosing the narrowest constructor that actually fits a given message rather than always reaching for the fullest one keeps calling code readable since every explicitly passed argument signals a deliberate choice rather than noise.

A codebase that consistently applies this discipline ends up with record construction calls that genuinely document intent at a glance. A reader can tell immediately whether a message needed special routing or extra metadata just from which constructor shape appears in the code.

---

## 4. A Record Is Immutable Once Built

Once a ProducerRecord has been constructed none of its fields can be changed afterward which is a deliberate design choice worth understanding rather than a limitation to work around awkwardly.

![A record being constructed with its fields fixed for its lifetime meaning any actual change requires building a brand new record object entirely](../images/kafka-a-to-z-producerrecord/1789153668784-533516764.png)

*Wanting to change even one field after construction means building an entirely new record rather than modifying the existing one in place.*

This immutability matters because a record might be read by several different pieces of code before it is actually sent (a logging call and a metrics call for example) and none of that code needs to defensively guard against another piece of code mutating the record out from under it.

This same property is also exactly what makes a record safe to construct on one thread and hand off to another for the actual send call since there is no risk of one thread reading a half updated record while another thread is still in the middle of modifying it.

---

## 5. Real Size Limits A Record Has To Respect

A ProducerRecord cannot grow arbitrarily large. Two separate size limits (one on the producer side and one on the broker side) both constrain how big a single record's serialized form is allowed to be.

![A record's serialized size first checked against max.request.size on the producer then checked again against message.max.bytes on the broker](../images/kafka-a-to-z-producerrecord/1789153668868-900138256.png)

*Both limits have to be satisfied. A record passing the producer side check can still be rejected by the broker if the two settings are not sized consistently.*

max.request.size is a producer side setting rejecting an oversized record before it is even sent. This gives the calling application immediate feedback rather than a delayed rejection after a real network round trip has already happened.

message.max.bytes is the corresponding broker side ceiling the topic configuration topic already introduced in its own coverage of this exact setting. A producer whose max.request.size exceeds what the broker actually allows still gets rejected once the request finally arrives there.

> **Keeping both size limits consistent avoids a confusing mismatch**
> 
> A producer configured with a generous max.request.size talking to a topic whose message.max.bytes is much smaller will see requests accepted locally but rejected by the broker. Sizing both settings consistently across a producer and the topics it writes to avoids this exact class of confusing intermittent failure.

---

## 6. Constructing A Tombstone Deliberately

The topic compaction topic already explained what a tombstone means from the broker's point of view. This section covers the specific producer side action that actually creates one.

![A ProducerRecord constructed with a real key and an explicitly null value which the broker then treats as a tombstone for that key](../images/kafka-a-to-z-producerrecord/1789153668953-28295447.png)

*A tombstone is not a special record type. It is an ordinary record with a real key and a deliberately null value.*

Constructing a record with a genuine key and passing null explicitly as the value is the entire mechanism. Nothing else about the record needs to be special or different from any other message sent to that same topic.

This is exactly why the earlier field breakdown flagged value as almost always required rather than strictly always required. A null value is not an accident or a bug. It is the one deliberate documented meaning this field is allowed to carry.

Some codebases add a small dedicated helper function specifically for constructing a tombstone rather than relying on every call site remembering to pass null explicitly by hand. This tiny wrapper makes the deliberate intent unmistakable to anyone reading the code later.

Constructing a tombstone accidentally (such as a bug that leaves a value field unset when it should genuinely have real content) is a real risk worth guarding against with validation before a record with a suspiciously empty value ever actually gets sent.

---

## 7. Designing A Good Value Structure Before Ever Writing Code

Because the value field is where nearly all of a message's real information lives thinking through its shape deliberately before writing any producing code pays off far beyond the mechanics this topic has covered so far.

The topic concept topic's framing of events commands and state applies directly here too. Whatever shape a topic's content actually has should be reflected honestly in the value structure a record carries rather than forced awkwardly into whatever structure happened to be convenient to code first.

A schema registry (covered in its own dedicated module later in this series) formalizes this value structure with real enforcement and versioning. Even without one a team benefits from documenting a value's expected shape clearly the same way the topic naming topic already recommended documenting a topic's key.

---

## 8. Debugging With A Record's String Representation

Most Kafka client libraries give a ProducerRecord a readable string representation useful for quickly inspecting exactly what a record actually contains during debugging without writing custom logging code for every single field.

Logging this representation right before calling send is a simple habit that catches a surprising number of bugs early. A key that came out null unexpectedly or a value that serialized oddly both tend to show up immediately once you actually look at the record as a whole.

This is worth doing sparingly in real production code given the performance cost of formatting and logging every single record. It earns its place specifically during development and while actively debugging a specific issue rather than as a permanent fixture on every send call.

A feature flag or a log level check around this kind of verbose record logging lets a team turn it on temporarily during an active investigation and back off again once the issue is actually resolved.

---

## 9. How Serialization Actually Happens After Construction

Constructing a ProducerRecord does not itself turn the key and value into bytes. That conversion happens afterward as the very first step inside the send call the producer API topic already described.

The producer reads the configured key and value serializer classes from ProducerConfig and applies them to the record's key and value fields respectively converting each one into raw bytes before the record can actually be appended to the accumulator.

This ordering matters practically. A record can be constructed successfully with perfectly valid looking Java or application objects and still fail at send time if those objects cannot actually be serialized correctly by whatever serializer was configured.

Testing that your configured serializers actually handle every real value shape your application constructs (including edge cases like null nested fields or unusually large collections) catches this specific class of failure well before it ever reaches production traffic.

---

## 10. A Worked Example Choosing The Right Constructor

A team produces three different kinds of records onto the same orders topic. A routine order created event a rare manually triggered order correction event and a compliance driven deletion for one specific order.

The routine order created event uses the simplest topic key and value constructor since it needs nothing beyond ordinary key based routing and carries no special metadata worth attaching.

The manually triggered correction event adds a header naming which internal tool or person triggered the correction. This is useful purely for audit purposes without needing to pollute the actual business value with that same information.

The compliance driven deletion constructs a record with the affected order's real key and an explicitly null value which is exactly the tombstone pattern this topic covered done deliberately and correctly rather than by accident.

Three genuinely different situations reach for three genuinely different constructor shapes and field choices showing how the small decisions this topic covers actually play out across one real system handling more than one kind of message.

---

## 11. Common ProducerRecord Mistakes

- Reaching for the fullest constructor by habit even when a message genuinely needs only a topic key and value
- Setting an explicit partition casually rather than reserving it for a genuinely deliberate routing need
- Never checking that max.request.size and a target topic's message.max.bytes are actually sized consistently
- Accidentally constructing a tombstone by leaving a value field unset rather than populating it with real intended content

Every one of these traces back to treating record construction as a mechanical step to copy from an example rather than a small deliberate decision worth making consciously for each specific message.

A short code review checklist covering exactly these four points catches most of them before a new producing code path ever reaches production for the very first time.

---

## 12. Quick Answers To The First Questions

#### 1. Does the order fields are set in during construction matter

No. A constructor accepts its arguments in one fixed defined order but nothing about the internal record cares about any notion of field ordering afterward. All six fields are simply attributes sitting on one finished object.

#### 2. Can a ProducerRecord's key and value be different types from each other

Yes and this is completely normal. A common real pattern uses a simple string key alongside a richer structured object as the value since the two fields serve entirely different purposes and rarely need matching types.

#### 3. Does leaving the timestamp field unset cause an error

No. Leaving it unset simply means the producer client fills in the current time automatically at the moment send is called which is the correct default behavior for the vast majority of ordinary messages.

#### 4. Does the topic field need to already exist before a record naming it can be constructed

No. Construction itself never checks against a real cluster at all. Whether that topic actually exists only gets checked once the record is actually sent which the topic creation topic already covered from the auto creation angle.

#### 5. Can headers be read by a consumer without deserializing the value first

Yes. Headers are available independently of the value's own deserialization which is exactly why they suit lightweight metadata a consumer might want to check quickly before deciding whether to bother deserializing the full value at all.

#### 6. Is there a maximum number of headers a single record can carry

Most client libraries impose no hard specific limit on header count though the overall record size limits covered in this topic still apply to the combined size of every header attached to a record.

#### 7. Does explicitly setting a partition on a record ever get validated against the topic's real partition count

Yes. Specifying a partition number that does not actually exist on the target topic causes the send to fail with a clear error rather than silently being accepted and then mishandled somewhere downstream.

#### 8. Does a null key behave any differently when the value is also null

A null key combined with a null value has no special meaning of its own beyond simply being an unkeyed message with empty content. The tombstone meaning specifically requires a real non null key paired with a null value.

#### 9. Should a tombstone record's key match exactly the key used for that entity's original data

Yes precisely. Compaction identifies which records represent the same logical entity purely by comparing keys directly so any mismatch between a tombstone's key and the original data's key means the tombstone simply fails to delete what it was actually meant to.

---

**Key Takeaways**

- A ProducerRecord carries six fields total (topic partition key value timestamp and headers) though only topic and value are ever truly required.
- Different constructor shapes let calling code specify only the fields a given message actually needs rather than always passing every field explicitly.
- A record is immutable once constructed which makes it safe to read from multiple places and safe to hand off across threads without defensive copying.
- max.request.size on the producer and message.max.bytes on the broker both constrain a record's real size and need to be sized consistently with each other.
- A tombstone is simply an ordinary record with a real key and a deliberately null value rather than any special dedicated record type.
- Thinking through a value's shape deliberately before writing producing code pays off well beyond this topic's mechanics connecting directly back to the topic concept topic's content shape framing.
- Different messages on the same topic can and often should reach for genuinely different constructor shapes based on what each one actually needs to carry.
- Treating record construction as a small deliberate decision rather than a copy paste habit catches most of the mistakes this topic covers before they ever reach production.

