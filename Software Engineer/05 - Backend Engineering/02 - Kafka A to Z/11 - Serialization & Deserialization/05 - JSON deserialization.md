# JSON deserialization

*Kafka A to Z › Serialization & Deserialization*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-11-serialization-deserialization/kafka-a-to-z-json-deserialization

JSON deserialization is the process of turning bytes back into a JSON formatted string and then parsing that string into a usable object. What is really happening here. The exact reverse of JSON serialization running on the consumer side to complete the pairing.

JSON serialization ended with the order event's value becoming a real structured JSON object. This topic picks that same value back up the moment a consumer receives it.

Deserializer's earlier topic already covered the general read side pattern. This topic gives the JSON specific version of that pattern its full dedicated depth.

---

## 1. How Bytes Become An Object Again

A JSON deserializer runs two conversions in sequence. It first turns bytes back into JSON text using a charset and then parses that text into an object using a JSON library.

![Raw bytes going through UTF-8 decoding into JSON text then a JSON library parsing that text into the target object](../images/kafka-a-to-z-json-deserialization/1789372695268-870286729.png)

*This mirrors JSON serialization's two steps exactly but runs in the opposite direction. Bytes to text and then text to object.*

A JSON based deserializer for Kafka usually wraps both steps into one call so application code only ever sees raw bytes going in and a usable object coming out.

Some client library extensions ship a ready made JSON deserializer built exactly this way matching the ready made serializer JSON serialization's own topic mentioned earlier.

A team already comfortable with JSON serialization's own mechanics finds most of this topic familiar territory since the underlying tools and concepts carry straight over.

---

## 2. Why A Target Type Matters

A JSON deserializer needs to know which class or type it is filling in since JSON text alone carries no information about the shape application code expects.

![A JSON deserializer needing a target class to map fields into an Order class with id items and total fields and the JSON library filling each matching field](../images/kafka-a-to-z-json-deserialization/1789372695675-735022254.png)

*Without a target type the deserializer would only ever produce a generic structure rather than the specific object type the rest of the application code actually relies on.*

> 💡 **Think**
> 
> A JSON deserializer is configured with an Order class as its target type. What happens if the incoming JSON text represents something completely different such as a customer profile instead of an order.

The deserialization likely fails or produces an object with missing and incorrect fields since the JSON text has no fields matching what an Order class expects. This is exactly why a topic should carry one consistent data shape.

A well designed pipeline generally reserves one target type per topic and treats any topic mixing multiple unrelated shapes as a design smell worth revisiting.

---

## 3. What Happens With Malformed JSON

Bytes that fail to parse as valid JSON at all trigger a clear exception rather than silently producing a broken object.

![A broker returning truncated or corrupted bytes the consumer attempting to parse them as JSON through the deserializer with parsing failing and a SerializationException thrown at poll time](../images/kafka-a-to-z-json-deserialization/1789372695773-566300505.png)

*This is the exact same SerializationException pattern Deserializer's earlier topic covered for any mismatched format. It is just triggered specifically by broken JSON syntax here.*

A poison record with genuinely corrupted bytes needs the same handling strategies covered earlier whether that means skipping it or routing it to a dead letter topic.

---

## 4. Handling Unknown Fields Gracefully

A producer adding a new field to its JSON payload does not automatically break every consumer. It depends on how that consumer's JSON library is configured.

![A producer adding a new field to the JSON payload with a consumer library set to lenient default mode ignoring the unknown field and succeeding versus strict mode failing on the unrecognized field](../images/kafka-a-to-z-json-deserialization/1789372695873-156423571.png)

*Most JSON libraries default to the lenient behavior. They quietly ignore a field the target class does not define. This is exactly why adding a JSON field is a safe schema change.*

A team can explicitly enable strict mode when it wants to catch unexpected fields early. This trades some flexibility for a stronger signal that something about the data shape has changed.

---

## 5. Field Name Mismatches

A JSON field and a target object field need matching names or an explicit mapping configured between them for a value to actually land in the right place.

![A JSON field named orderId checked against a target object field named order underscore id with mismatched names leaving the field null or default and matching names populating the field correctly](../images/kafka-a-to-z-json-deserialization/1789372695937-122451622.png)

*This mismatch never throws an exception on its own. The field simply ends up empty. That can be a quieter and harder to notice bug than an outright crash.*

Most JSON libraries support a naming strategy setting that automatically converts between conventions like camelCase and snake_case. This closes this exact gap without manual field mapping.

---

## 6. Interaction With Strict Versus Lenient Modes Revisited

A consumer running in strict mode gains earlier detection of a shape change at the cost of breaking on any producer change even a genuinely harmless one like an added optional field.

A consumer running in lenient mode stays more resilient to harmless changes but risks missing a genuinely meaningful shape change that should have triggered attention.

Neither mode is universally correct. The right choice depends on how much a team trusts its own internal change management process versus how much protection an automated check should provide.

Many teams start lenient by default and only tighten to strict mode for a specific critical topic once a real incident shows the extra protection would have caught the problem earlier.

A payment or billing topic is a common candidate for strict mode given the earlier discussion of when a missing or misread field genuinely matters beyond a rough estimate.

---

## 7. Handling Dates On The Read Side

A date field encoded as a string or a numeric timestamp on the producing side needs the exact matching convention configured on the consumer's deserializer to parse correctly.

A mismatched date convention here silently produces a wrong date rather than an exception. This is the same quiet failure pattern String serialization's charset coverage already warned about.

Documenting the convention on the producing side is what prevents this exact mismatch from reaching a consumer team unannounced. JSON serialization's own topic already recommended exactly this.

---

## 8. A Realistic Failure Scenario

Say a producer team renames a field from customerId to customerReference without telling the consumer team maintaining a downstream service.

The consumer's target class still expects customerId. The renamed field never populates and the old field name simply never appears in the incoming JSON at all.

This is exactly the kind of scenario a naming strategy setting cannot fix on its own since renaming is a genuine data shape change and not just a formatting convention difference.

No exception fires here since this is a field name mismatch rather than malformed JSON. The bug surfaces only once someone notices customer references are consistently missing downstream.

This scenario is exactly why a shared schema or at minimum clear documentation between teams matters as much for JSON as it does for any other format covered so far.

A monitoring check comparing recent JSON field names against a known expected set can catch this exact kind of silent drift before it grows into a larger data quality problem.

This same class of monitoring extends naturally to alerting on a sudden spike in fields ending up null after deserialization. That is another useful early signal of a producer side change.

---

## 9. Round Tripping The Order Event Example

Picking the order event example back up a consumer reading the orders topic configures its JSON deserializer with the same Order class the producer's serializer was built around.

The nested items list and shipping address JSON serialization introduced come back out correctly structured. Each item gets populated as its own object rather than a flat piece of text.

Object to JSON to bytes on the producer and bytes to JSON to object on the consumer is a complete round trip. That is exactly what makes this pairing genuinely useful for real structured data.

Neither side of this round trip works in isolation. A change on one end without a matching change on the other reintroduces exactly the mismatch problems covered throughout this topic.

---

## 10. Configuring A JSON Based Deserializer

Setting up a JSON deserializer follows the same wrapper pattern JSON serialization used. It implements the Deserializer interface and calls into a library like Jackson inside the deserialize method.

The target class typically gets passed into this wrapper's constructor or configure method. That lets one generic JSON deserializer implementation work across many different record shapes.

---

## 11. Testing A JSON Based Deserializer

Testing follows the pairing pattern JSON serialization already established. Feed the deserializer known JSON bytes and confirm the resulting object matches expectations exactly.

A particularly valuable test feeds the deserializer bytes representing an entirely different shape than its target type expects. This confirms it fails predictably rather than producing a silently broken object.

A round trip test that serializes an object and immediately deserializes the result catches drift between the two sides before either one ever reaches production.

Running this test on both sides of a producer and consumer relationship as a shared contract test is more reliable than each team testing its own half in isolation.

---

## 12. Performance Considerations On The Read Side

JSON deserialization costs more per record than String deserialization since it has to both decode charset bytes and parse structured text into an object graph.

Profiling a consumer under real load and separating deserialization time from actual business logic time reveals exactly how much of the total processing budget JSON parsing is actually consuming.

This cost feeds directly into max.poll.records timing the same way Deserializer's earlier topic already described for any deserializer. A heavy JSON payload deserves the same processing time budgeting.

A consumer discovering JSON deserialization as its actual bottleneck faces the same two options JSON serialization's own topic already named. Switch to a leaner binary format or optimize the parsing logic directly.

---

## 13. A Quick Recap

JSON deserialization reverses JSON serialization by turning bytes back into text and then parsing that text into a specific target object. Malformed JSON throws a clear exception while field name mismatches fail quietly instead.

Custom serializer comes up next and walks through building one of these wrapper serializers from scratch as a complete working example.

---

## 14. A Closing Thought Before Moving On

JSON serialization and deserialization together give a producer and consumer pair a genuinely usable structured format without any extra infrastructure beyond a JSON library both sides already likely have.

The mismatch scenarios covered throughout both topics are almost always preventable with a small amount of documentation and testing discipline rather than requiring any exotic tooling.

The next two topics move from using a built in approach to writing a fully custom one from scratch starting with the producer side.

Every idea about target types and mismatch handling covered here still applies once that custom code is in place. Only the specific implementation detail changes.

That continuity across the next two topics is exactly why understanding this JSON pairing well pays off even for a team that eventually moves toward a fully custom serialization approach.

---

## 15. Common Questions

#### 1. Does JSON Deserialization Require The Same Library The Producer Used

No. Any JSON library capable of parsing standard JSON text works. This is exactly what JSON serialization's own coverage of this same question already explained.

#### 2. Can A JSON Deserializer Populate A Nested Object Automatically

Yes as long as the target class defines a matching nested field type. Most JSON libraries handle this recursively without any extra configuration needed.

#### 3. What Happens If A Required Field Is Missing From The JSON

The corresponding field on the target object typically ends up null or at its default value. Some libraries can be configured to throw an exception instead when a required field is missing.

#### 4. Is There A Metric For Tracking JSON Parsing Failures Specifically

Not a dedicated one beyond the general deserialization error metrics Deserializer's earlier topic already covered. A JSON parsing failure is simply one specific cause of that same broader category.

#### 5. Can A JSON Deserializer Handle An Empty Byte Array

It depends on the library. Some treat an empty input as invalid JSON and throw immediately while others may return a null object. Testing this specific edge case is worth doing for any custom wrapper.

#### 6. Does JSON Deserialization Support Deserializing Directly Into A Map Instead Of A Fixed Class

Yes. Most JSON libraries can target a generic map or dictionary type when a fixed class is not available or not desired though this loses the type safety a dedicated class would provide.

