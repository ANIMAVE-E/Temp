# Generic records

*Kafka A to Z › Serialization & Deserialization*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-11-serialization-deserialization/kafka-a-to-z-generic-records

A generic record is a way to represent Avro data without ever writing a fixed Java class for it. It holds fields by name instead of through typed getters. What problem does this actually solve. Every custom class covered so far needed compiling ahead of time and a generic record removes that requirement entirely.

Custom deserializer closed by pointing here directly and called this a genuinely different alternative worth understanding regardless of which approach a team ultimately picks for its own classes.

OrderSerializer and OrderDeserializer both assumed a fixed Order class existed ahead of time. This topic looks at what happens when that assumption is dropped entirely.

---

## 1. What A Generic Record Actually Is

A GenericRecord pairs raw field data with an Avro schema describing that data's shape without requiring any generated class matching that schema.

![An Avro schema and raw field data both feeding into a GenericRecord with no fixed Java class needed at all](../images/kafka-a-to-z-generic-records/1789584166496-508199436.png)

*The schema itself carries all the structural information a fixed class would otherwise hardcode. That lets the record stay flexible about exactly what type it represents.*

This is an Avro specific concept. JSON is the format every earlier topic in this Module focused on and it has no equivalent built in idea of a generic versus specific record distinction.

A single GenericRecord instance can even represent completely different schemas across separate calls. That is something a fixed class by definition can never do.

A generic record can still be serialized and deserialized through Kafka the same way any other object does using Avro specific serializer and deserializer classes rather than the JSON ones this Module built earlier.

These Avro serializer and deserializer classes ship as part of Kafka's own ecosystem tooling and integrate directly with Schema Registry out of the box.

This integration is a big part of why Avro and Schema Registry are so commonly discussed together throughout the Kafka ecosystem.

---

## 2. Accessing Fields On A Generic Record

A generic record exposes its fields through a get method taking a field name and returns a plain object rather than a strongly typed value.

![Calling record dot get with a field name returning the value as a plain Object with the caller casting it to the expected type manually](../images/kafka-a-to-z-generic-records/1789584167475-704516096.png)

*This manual casting step is the direct tradeoff for skipping a fixed class. The compiler can no longer catch a wrong field name or a wrong expected type ahead of time.*

> 💡 **Think**
> 
> Code calls record.get("totalAmount") expecting a Double but the schema actually defines that field as a String. When does this mismatch get caught.

Only at runtime and likely as a ClassCastException the moment the code tries to use the returned value as a Double. A fixed class with a typed getter would have caught this exact mistake at compile time instead.

A field can also be accessed by numeric position instead of name in some Avro tooling. Relying on field names stays the far more common and readable approach in practice.

Missing a field name entirely such as through a typo returns null from get rather than throwing an exception in most Avro implementations. That is another quiet failure mode worth testing for explicitly.

---

## 3. Generic Versus Specific Records

Avro actually supports both patterns side by side. Generic records and specific records let a team choose per use case rather than committing to one approach everywhere.

![GenericRecord requiring no generated class with fields accessed by name at runtime versus SpecificRecord using a class generated from the schema with fields accessed through typed getters](../images/kafka-a-to-z-generic-records/1789584167835-559008804.png)

*SpecificRecord is Avro's own equivalent to the OrderSerializer and OrderDeserializer pattern this Module already built. It is just generated automatically from a schema instead of hand written.*

A team already comfortable with Custom serializer and Custom deserializer's fixed class approach is effectively already using something conceptually close to SpecificRecord just without Avro's code generation step.

Adopting SpecificRecord over a hand written custom class is worth considering for a team already committed to Avro anyway since the generated class removes the manual wrapper work entirely.

The generated class regenerates automatically whenever its source schema changes and keeps typed getters in sync without a developer manually updating them by hand.

---

## 4. Schema Evolution Without Recompiling

A generic record based consumer can keep working through a schema change without ever needing a code change or a rebuild since it never depended on a fixed class matching the old schema in the first place.

![A producer registering a new schema version in Schema Registry with the consumer code never recompiled sending a record using the new schema and the GenericRecord consumer reading fields generically by name still working without a rebuild](../images/kafka-a-to-z-generic-records/1789584168137-126274598.png)

*This is the single biggest advantage a generic record offers over a fixed class approach. Real flexibility during a schema change with zero deployment coordination required on the read side.*

That flexibility comes at the cost of losing compile time safety entirely. Custom deserializer's own closing framing already asked every team to weigh this exact tradeoff deliberately rather than default into it.

Weighing this tradeoff well means genuinely knowing both sides of it. That is exactly why understanding generic records matters even for a team confident it will stick with fixed classes forever.

---

## 5. Where Generic Records Actually Get Used

A generic record shines specifically in tooling that needs to handle many different record shapes without maintaining a separate class per shape.

![A generic ETL pipeline reading many different topic schemas using one GenericRecord handler instead of one class per schema](../images/kafka-a-to-z-generic-records/1789584168803-753981761.png)

*A monitoring tool or a data lake ingestion pipeline or a generic audit logger are all natural fits here since they genuinely do not care about any single topic's specific field meanings.*

The order event example this Module has followed throughout is exactly the opposite case. A single well known shape a specific application cares deeply about makes OrderSerializer's fixed class approach the better fit there.

That same order event topic could still be read generically by an unrelated audit tool at the same time since nothing prevents multiple consumers from choosing different approaches against the exact same underlying bytes.

---

## 6. Building And Reading A Generic Record In Code

Constructing a generic record typically starts with a GenericRecordBuilder. It takes a schema object and a series of set calls naming each field and its value.

Reading a generic record back after deserialization looks almost identical to writing one. It just calls get instead of set for each field a caller cares about.

That symmetry between building and reading mirrors the same object shape every serializer and deserializer pairing in this Module has already followed just without a compiled class backing either side.

---

## 7. Combining Generic Records With Partial Type Safety

A team can wrap generic record access behind a small helper class exposing typed methods internally. This regains some safety without committing to full code generation.

This middle ground trades a bit of the flexibility a pure generic record offers for meaningfully safer calling code. It is a reasonable compromise for a team not ready to fully commit to either extreme.

A helper class built this way still needs updating whenever the schema changes in a way that affects its typed methods though the surrounding calling code stays untouched.

---

## 8. A Realistic Decision Example

Say a platform team building an internal data catalog tool needs to inspect field names and types across dozens of unrelated Kafka topics owned by different application teams.

Writing a fixed class for each of these topics would mean tracking every schema change made by every other team just to keep the catalog tool compiling.

That maintenance burden grows linearly with every new topic added to the organization and quickly becomes impractical for a platform team already stretched across many other responsibilities.

A generic record based approach sidesteps this entirely. The catalog tool reads whatever schema Schema Registry hands it and inspects fields generically without caring what any individual team's data actually represents.

Every other team keeps writing and reading their own topics however they choose whether through generic records or a fixed class of their own completely unaware the catalog tool even exists.

This exact scenario is why platform and infrastructure tooling reaches for generic records so consistently while individual application teams usually stick with fixed classes for their own specific data.

Neither choice is wrong. Each simply matches the actual shape of the problem being solved. That is a lesson worth carrying forward into every future serialization decision a team makes.

---

## 9. A Closing Thought Before Moving On

Generic records are not a replacement for the fixed class approach this Module has built throughout. They solve a genuinely different problem for a genuinely different kind of consumer.

A team building a new pipeline should default toward the fixed class approach unless it can name a concrete reason a generic tool actually needs the flexibility instead.

This mirrors the exact same discipline Custom serializer's own topic asked teams to apply before reaching for custom code in the first place. Name the real need before choosing the tool.

That discipline scales well beyond serialization decisions too and applies just as cleanly to almost any architecture choice a team faces along the way.

A specific application cares about one well known shape while a generic tool cares about none. Recognizing which category a given piece of code falls into is the real decision worth making deliberately here.

---

## 10. A Quick Recap

A generic record holds Avro data through a schema rather than a fixed class. It trades compile time type safety for genuine flexibility during schema changes and cross schema tooling.

Type-safe messages comes up next and looks at the opposite end of this same tradeoff. It makes the case for why fixed classes still matter for most application code.

---

## 11. Testing Code That Uses Generic Records

Testing generic record based code needs the same schema every production consumer expects since a missing or mismatched schema produces a misleading test result unrelated to the actual code under test.

A solid test suite confirms a known set of field values builds correctly into a generic record and reads back out correctly through get calls. This mirrors exactly the round trip tests already covered for OrderSerializer and OrderDeserializer.

---

## 12. A Realistic Example: A Generic Audit Logger

Picture a service that logs every record crossing a set of Kafka topics for compliance purposes regardless of which specific topic or schema each record actually uses.

Writing a fixed class per topic would mean constantly updating this logger every time any team adds a new topic or changes an existing schema.

A generic record based deserializer handles every topic uniformly instead. It reads whatever fields exist and logs them without needing any prior knowledge of what those fields actually mean.

This is exactly the kind of cross cutting tooling use case Custom serializer and Custom deserializer's fixed class approach was never really designed for.

A compliance requirement mandating every record be logged regardless of shape is a real world scenario where this generic approach genuinely earns its extra complexity over a per topic class.

Scoping this kind of tooling clearly to only what it genuinely needs to handle keeps it from quietly growing into something far more complicated than the original problem actually required.

A team maintaining this kind of tooling still benefits from testing it against a handful of representative real schemas even though it works generically since a truly untested code path can still hide bugs.

---

## 13. Common Questions

#### 1. Does A Generic Record Require Schema Registry

Not strictly though it is by far the most common pairing. A schema needs to come from somewhere and Schema Registry is the standard way Kafka pipelines distribute one.

#### 2. Can A Generic Record Be Converted Into A Specific Record Later

Yes. Avro's tooling supports converting between the two representations. Useful when a generic tool needs to hand off a record to code that expects a specific typed class.

#### 3. Is A Generic Record Slower Than A Specific Record At Runtime

Generally yes by a small margin since field access goes through a lookup by name rather than a direct compiled getter. This difference rarely matters outside extremely high throughput pipelines.

#### 4. Does Using Generic Records Mean Giving Up Schema Validation Entirely

No. Schema Registry still validates that incoming bytes match a known registered schema. Generic records only give up the compile time class matching and not the runtime schema validation itself.

#### 5. Can A Generic Record Be Missing A Field The Schema Defines

No. A record either satisfies its full schema or fails validation entirely. Individual optional fields can be defined with default values but a required field cannot simply be absent.

#### 6. Does Every Kafka Client Library Support Generic Records The Same Way

Not exactly. Java has the most mature Avro tooling by far. Other language clients support Avro too but with varying levels of generic record ergonomics compared to Java's implementation.

#### 7. Can A Generic Record Be Logged Or Printed Directly For Debugging

Yes. Most Avro tooling provides a readable toString representation for a generic record. This makes manual debugging reasonably convenient despite the lack of a fixed class.

#### 8. Does Generic Record Support Mean Giving Up Avro's Compact Binary Encoding

No. A generic record still serializes down to the exact same compact Avro binary format a specific record does. The flexibility only affects how the object is represented in application code.

