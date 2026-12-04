# JSON serialization

*Kafka A to Z › Serialization & Deserialization*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-11-serialization-deserialization/kafka-a-to-z-json-serialization

JSON serialization is the process of converting a structured object into a JSON formatted string before turning that string into bytes. What problem does this actually solve. String serialization handles flat text well but has no natural way to represent an object with nested fields and JSON fixes exactly that gap.

String serialization ended with a clear limitation. A plain string cannot represent something like an order with a list of items and a total amount. JSON serialization is the most common answer to that exact problem.

The order event example carries its key forward as a plain string from the previous topic. This topic finally gives its value a real structured shape.

---

## 1. How An Object Becomes JSON

A JSON library walks through an object's fields and produces a text representation using JSON's own syntax for objects and arrays and simple values.

![An order object with items and total passed through a JSON library converting to JSON text producing a JSON string which then goes through UTF-8 encoding into raw bytes](../images/kafka-a-to-z-json-serialization/1789371228864-237733972.png)

*This is really two conversions stacked together. Object to JSON text is the first step. JSON text to bytes using String serialization's own charset encoding is the second.*

A JSON based serializer for Kafka usually wraps both of these steps into a single call so application code only ever sees the object going in and the bytes coming out.

Some client library extensions ship a ready made JSON serializer built exactly this way. This saves a team from writing this thin wrapper themselves for common cases.

The final byte output looks identical to what String serialization would produce for the exact same JSON text since both ultimately rely on the same charset encoding step at the very end.

---

## 2. What JSON Can Represent

JSON supports nested objects and arrays and simple key value pairs. That covers the vast majority of real world data shapes an application ever needs to send.

![JSON structure supporting nested objects like a shipping address arrays like a list of items and simple key value pairs like order id and total](../images/kafka-a-to-z-json-serialization/1789371229174-674202149.png)

*An order with a list of items and a nested shipping address is exactly the kind of structure String serialization could never represent directly.*

> 💡 **Think**
> 
> An order object has a list of items where each item itself has a name and a quantity and a price. Can JSON represent this nested list of nested objects correctly.

Yes. JSON arrays can hold objects and those objects can hold their own nested fields including more arrays. This lets JSON represent arbitrarily deep structures without any special handling.

The one thing JSON has no native way to express is a distinction between different numeric types. A whole number and a decimal number both simply look like a JSON number regardless of how the original object stored them.

A JSON library usually resolves this ambiguity by inspecting the target object's field type during deserialization. It converts the number back into whichever specific numeric type that field actually expects.

---

## 3. JSON Library Choices Across Languages

Every mainstream language ships or commonly uses a dedicated JSON library rather than hand writing JSON text manually.

![JSON libraries by language listing Jackson for Java Gson for Java the json module for Python and encoding json for Go](../images/kafka-a-to-z-json-serialization/1789371229275-190373496.png)

*Jackson is the most common choice for a Kafka producer or consumer written in Java and is often already pulled in as a dependency for other parts of an application.*

A custom serializer built around JSON typically just calls into one of these libraries rather than implementing JSON encoding from scratch. That keeps the actual custom code small.

---

## 4. Schema Evolution With JSON

JSON has no built in schema enforcement. That makes certain changes safe automatically while others quietly break existing consumers.

![A producer adding a new optional field to JSON with the old consumer ignoring the unknown field and existing fields still reading correctly versus removing a field the consumer expects causing that consumer to break looking for the missing field](../images/kafka-a-to-z-json-serialization/1789371229372-985154793.png)

*Adding a new field is almost always safe since an old consumer simply never looks at it. Removing or renaming an existing field breaks any consumer still expecting it under its old name.*

This lack of enforcement is exactly the gap Schema Registry fills for teams that need stronger guarantees than JSON alone provides.

---

## 5. The Verbosity Tradeoff

JSON repeats every field name in every single record. That adds real size to each message compared to a format that stores its structure once separately.

![The same order record showing JSON encoding repeating field names every record producing a larger payload size versus Avro encoding storing the schema once separately producing a smaller payload size](../images/kafka-a-to-z-json-serialization/1789371229470-772095565.png)

*This extra size directly affects throughput and storage. Both were covered back in Module 10's batch.size and buffer.memory topics since a larger payload fills those buffers faster.*

A team sending a small number of large records rarely notices this cost. A team sending millions of small records per second often finds this repeated field name overhead adds up to a meaningful amount of wasted bandwidth.

Shortening field names deliberately such as using a two letter code instead of a full descriptive name is a crude but occasionally used trick for shaving some of this overhead off without switching formats entirely.

---

## 6. Handling Dates And Special Types

A date field is a common source of confusion in JSON serialization since JSON has no native date type at all.

The order event example runs into this directly if it ever adds an order timestamp field which it will need for anything downstream that cares about when an order actually happened.

Most JSON libraries either represent a date as a formatted string such as an ISO timestamp or as a plain numeric timestamp. A team needs to pick one convention and apply it consistently across every service touching the same data.

A mismatched date convention between a producer and a consumer is a subtle bug that often only shows up once a downstream system tries to parse the date and fails or misreads it.

Documenting the exact date convention a topic uses right alongside its overall field documentation prevents this exact class of mismatch from ever reaching production.

An ISO timestamp is usually the more portable choice across different languages and systems since a raw numeric timestamp still leaves ambiguity about whether it counts seconds or milliseconds.

---

## 7. Pretty Printing Versus Compact JSON

JSON can be written with extra whitespace and indentation for readability. This is called pretty printing. It can also be written as compactly as possible with no extra characters at all.

Kafka records almost always use compact JSON since every extra space or newline adds real bytes to a payload that gets sent and stored at scale.

Most JSON libraries default to compact output already. This is usually a matter of simply not enabling a pretty print option rather than something requiring extra configuration.

Pretty printing is still useful for local debugging and manual inspection. It is not useful for the actual bytes that travel through the broker in a production pipeline.

---

## 8. Configuring A JSON Based Serializer

Kafka has no single official built in JSON serializer the way it does for strings and integers. Most teams either write a small wrapper around a JSON library or use one provided by a client library extension.

This wrapper typically implements the Serializer interface covered in an earlier topic and calls into Jackson or an equivalent library inside the serialize method.

---

## 9. A Realistic Order Event In JSON

Picking up the order event example its value now becomes a real JSON object holding an order ID and a customer reference and a list of items and a total amount.

Each item inside that list is itself a small JSON object holding a product name and a quantity and a price. This is exactly the nested structure String serialization could never represent directly.

A consumer reading this record needs a matching JSON deserializer to turn this text back into a usable object. That is exactly the subject of the next topic.

---

## 10. When JSON Is Not The Right Choice

A pipeline handling extremely high message volume where every byte and every microsecond of processing time matters often outgrows JSON's verbosity and moves toward a binary format instead.

A pipeline needing strict schema enforcement across many independent teams often outgrows plain JSON's lack of built in validation and adopts Schema Registry backed Avro instead.

A team can also add a lightweight JSON Schema validation layer on top of plain JSON without fully moving to Avro. This gains some structural safety while still keeping JSON's readability intact.

JSON remains an excellent starting point for most teams though since it requires no extra infrastructure and works with tools every developer already knows.

---

## 11. A Closing Thought Before Moving On

JSON strikes a genuinely useful balance between readability and structural power. That explains why it remains the default choice for so many production Kafka pipelines despite its known verbosity cost.

The next topic completes this pairing by covering how a consumer turns this same JSON text back into a usable object.

Every idea covered here about structure and readability and verbosity keeps applying identically on that read side since deserialization is simply this exact process running backward.

That symmetry between the write side and the read side has held true across every format this course has covered so far and continues holding true for the topics still ahead.

---

## 12. A Quick Recap

JSON serialization converts a structured object into readable text using JSON syntax. It solves String serialization's structural limitation at the cost of extra size from repeated field names.

JSON deserialization comes up next and covers the exact reverse process. It turns that JSON text back into a usable object once a consumer receives it.

---

## 13. Testing A JSON Based Serializer

Testing follows the same approach every other custom serializer covered so far uses. Feed it a known object and confirm the resulting JSON text matches expectations exactly.

A test comparing exact JSON text output can be fragile since field ordering can differ between library versions without changing meaning. Comparing the parsed structure instead avoids this fragility.

A useful additional test round trips a value through the serializer and its matching deserializer. This confirms the object that comes back out is equal to the object that originally went in.

This round trip test catches subtle bugs a one directional test alone might miss such as a date field that loses precision somewhere in the conversion.

Running this same test as part of a shared CI pipeline for both the producer and consumer teams keeps the JSON contract between them from silently drifting apart over time.

---

## 14. A Note On JSON And Compression Together

JSON's repeated field names compress unusually well since the same short strings appear over and over across every record in a batch.

A team already leaning on JSON for its readability often finds that pairing it with compression from Module 10 recovers most of the size disadvantage against a binary format without giving up any of JSON's convenience.

This makes JSON plus compression a genuinely reasonable middle ground for teams not yet ready to invest in a full Schema Registry setup but still wanting to control payload size seriously.

Measuring actual compression ratio on a team's own real data before committing to this approach beats assuming a generic ratio applies since compressibility varies with how repetitive the actual field content turns out to be.

---

## 15. Common Questions

#### 1. Does JSON Serialization Support Every Data Type A Language Might Have

Not directly. JSON only natively supports strings and numbers and booleans and arrays and objects and null. A language specific type like a Java date usually needs a custom conversion rule in the JSON library's configuration.

#### 2. Is JSON Serialization Slower Than Plain String Serialization

Yes generally since walking an object's structure and producing JSON text takes more work than converting a single flat string. The difference is usually small unless the object is very large or deeply nested.

#### 3. Can Compression Reduce JSON's Verbosity Cost

Yes to a meaningful degree. Repeated field names compress well since the same text appears over and over. That is part of why compression covered in Module 10 pairs especially well with JSON heavy topics.

#### 4. Does Every Consumer Need The Exact Same JSON Library As The Producer

No. Any JSON library capable of reading standard JSON text works fine on the consumer side regardless of which library the producer used to write it since JSON itself is a plain text format not tied to any specific library.

#### 5. Can Malformed JSON Cause A SerializationException On The Consumer Side

Yes. If a JSON deserializer receives bytes that fail to parse as valid JSON it throws the same kind of exception Deserializer's earlier topic covered for any mismatched format.

#### 6. Is JSON Case Sensitive For Field Names

Yes. A field named orderId is treated as completely different from a field named orderid in standard JSON. This makes consistent naming conventions important across a whole team.

