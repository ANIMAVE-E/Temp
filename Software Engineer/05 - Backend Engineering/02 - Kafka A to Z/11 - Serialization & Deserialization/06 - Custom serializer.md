# Custom serializer

*Kafka A to Z › Serialization & Deserialization*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-11-serialization-deserialization/kafka-a-to-z-custom-serializer

A custom serializer is a class an application writes itself to control exactly how one of its objects turns into bytes. What does writing one actually involve. Implementing three methods on Kafka's Serializer interface and deciding precisely how conversion happens inside them.

Serializer's topic introduced this interface briefly. JSON deserialization's own topic pointed forward here directly and promised a complete working example built from scratch.

The order event example finally gets its own dedicated OrderSerializer in this topic replacing the generic JSON wrapper used in earlier topics with something purpose built.

---

## 1. The Three Methods Every Serializer Needs

Kafka's Serializer interface defines exactly three methods a custom implementation needs to provide.

![The Serializer interface with a serialize method taking a topic and an object and returning bytes a configure method reading extra settings at startup and a close method releasing held resources](../images/kafka-a-to-z-custom-serializer/1789373812948-565093711.png)

*serialize does the actual conversion work. configure and close handle setup and teardown. Both are optional to override but available whenever a serializer needs them.*

Most simple custom serializers only ever implement serialize meaningfully. They leave configure and close as empty methods that satisfy the interface without doing real work.

Kafka's client library also expects the interface's generic type parameter to match the value being serialized. This gives the compiler a chance to catch a type mismatch before runtime ever gets involved.

A producer configured with an OrderSerializer typed against Order rejects an attempt to send anything other than an Order object right at compile time in a strongly typed language like Java.

A dynamically typed language handling this same scenario relies more heavily on tests to catch the equivalent mistake since it has no compiler step to catch it earlier.

This is one more reason a strongly typed language pairs especially well with a custom serializer approach since the type system itself does real work catching a whole class of mistakes for free.

---

## 2. Building OrderSerializer Step By Step

A working OrderSerializer wraps a JSON library internally and calls its conversion method inside the interface's required serialize method.

The class itself typically holds an ObjectMapper instance as a private field. It gets created once and reused across every serialize call rather than recreated on every single record.

![A producer calling serialize on OrderSerializer which calls writeValueAsBytes on a Jackson ObjectMapper returning raw JSON bytes back to the producer to send](../images/kafka-a-to-z-custom-serializer/1789373813299-322930696.png)

*This is exactly the wrapper pattern JSON serialization's own topic already described in general terms. It is now shown as one concrete class doing real work.*

> 💡 **Think**
> 
> OrderSerializer wraps a Jackson ObjectMapper internally. Does the application code calling producer.send ever need to know Jackson is being used at all.

No. Application code only ever calls send with an Order object and Kafka's client library handles calling OrderSerializer automatically. The Jackson detail stays entirely hidden inside the custom class.

This hiding is exactly the point of writing a wrapper class in the first place. Swapping Jackson for a different JSON library later only requires changing OrderSerializer's internals and never any calling code.

Encapsulation at this level makes a future library migration a purely internal implementation detail rather than a change every service using OrderSerializer would otherwise need to know or care about.

---

## 3. Registering The Custom Serializer

A custom serializer gets registered the exact same way any built in serializer does through the value.serializer configuration property.

![value serializer configuration pointing at the fully qualified class name com dot example dot OrderSerializer with the producer loading and instantiating that class at startup](../images/kafka-a-to-z-custom-serializer/1789373813393-153702723.png)

*Kafka's client library uses reflection to load this class by name. A simple typo in the class name only surfaces as an error once the producer actually starts up.*

Testing that this configuration string is correct as part of a startup smoke test catches this specific mistake early rather than during an actual production deployment.

A refactor renaming or moving OrderSerializer to a different package silently breaks this configuration string unless the change is caught by that same smoke test or a compile time reference check.

Some teams reduce this risk further by storing the class name as a constant referenced through code rather than typed manually into a raw configuration file. A rename then updates automatically wherever that constant is used.

---

## 4. Adding A Version Byte For Future Changes

A production grade custom serializer often writes a small version marker before the actual payload. This gives future changes to the format a way to stay backward compatible.

![An Order object having a serializer write a version byte first then the actual encoded payload with a future format change bumping the version byte](../images/kafka-a-to-z-custom-serializer/1789373813459-748352622.png)

*A consumer reading this version byte first can decide exactly how to parse the rest of the bytes and support multiple format versions side by side during a gradual migration.*

This single byte costs almost nothing in size but saves real pain later if the order structure ever needs a genuinely breaking change rolled out gradually across many services.

A team skipping this version byte early on often regrets it the first time a real breaking change needs to roll out gradually since retrofitting one after many consumers already exist is far messier than including it from the start.

---

## 5. Handling Errors Inside A Custom Serializer

A serialize method needs to convert any checked exception the underlying library throws into Kafka's own unchecked SerializationException.

![The underlying library throwing a checked exception the custom serialize method catching it wrapping it in an unchecked SerializationException and the producer send call failing predictably](../images/kafka-a-to-z-custom-serializer/1789373813564-459436885.png)

*Kafka's producer code expects a SerializationException specifically and not whatever exception type a particular JSON library happens to throw internally.*

Skipping this wrapping step means a raw library exception escapes uncaught. That can crash the calling thread in a way the producer's own error handling was never designed to catch.

Catching the specific checked exception type a library throws rather than a broad catch-all keeps a genuinely unexpected bug from being silently swallowed and misreported as a routine serialization failure.

---

## 6. Testing OrderSerializer In Isolation

Unit testing a custom serializer needs no running broker at all. It takes a plain object and produces plain bytes exactly like any other serializer.

A solid test suite for OrderSerializer confirms a normal order serializes to the expected bytes. It also confirms a null order returns null bytes as expected and confirms a deeply nested order with many items still serializes correctly.

A round trip test pairing OrderSerializer with its matching deserializer is especially valuable here. It catches any drift between the two implementations before either one ships to production.

Running this suite as part of a shared CI pipeline for the internal library covering both serializer and deserializer catches a regression the moment either class changes rather than after a downstream service breaks.

---

## 7. Reusability Across Multiple Producers

One OrderSerializer class can be reused across every producer instance sending order events since the class itself holds no state tied to a single producer.

A team maintaining multiple services that all produce orders benefits from sharing this one serializer class through a common library. This keeps every producer's byte format perfectly consistent.

A shared internal library also becomes the natural place to publish a matching OrderDeserializer alongside OrderSerializer. This keeps both halves of the pairing versioned and released together.

---

## 8. A Realistic Migration Scenario

Say a team starts with a plain JSON wrapper for its order events and later needs to add a version byte scheme once a breaking format change becomes unavoidable.

The migration path is straightforward. Wrap the existing JSON conversion logic inside a version aware OrderSerializer. Write the version byte first and then write the JSON bytes exactly as before.

Every existing consumer needs its matching deserializer updated at the same time to read this new version byte. Otherwise it misreads the first byte of what it expects to be pure JSON.

Rolling this kind of change out gradually with both old and new consumers running temporarily side by side is exactly the scenario the version byte scheme was designed to support.

---

## 9. A Closing Thought Before Moving On

A custom serializer is not inherently better than a generic JSON wrapper. It is simply the tool reached for once a specific need the generic approach cannot satisfy shows up.

Recognizing that need clearly rather than reaching for custom code out of habit keeps a codebase simpler for everyone maintaining it going forward.

This same discipline applies equally to the matching Custom deserializer built next since the pairing only stays maintainable when both sides share the same clear reasoning for existing at all.

---

## 10. A Quick Recap

A custom serializer implements Kafka's Serializer interface. It wraps a library like Jackson inside its serialize method and optionally adds a version byte and always converts checked exceptions into SerializationException.

Custom deserializer comes up next and builds the exact matching class for the read side. It completes this pairing the same way every earlier format's serializer and deserializer completed each other.

---

## 11. Performance Notes For A Custom Serializer

A custom serializer wrapping a JSON library carries the exact same performance profile JSON serialization's own topic already described since the wrapper adds negligible overhead beyond the underlying library call itself.

A genuinely custom binary encoding written without leaning on JSON at all can meaningfully outperform this pattern but requires far more implementation and maintenance effort in return.

A version byte adds one single byte of overhead per record. That cost is small enough to ignore for almost every real production workload.

Storing multiple bytes for a version number rather than a single one is worth considering only for a system expecting to cycle through dozens of format revisions over its lifetime.

A single byte already supports two hundred fifty six distinct format versions which comfortably covers the vast majority of real systems for their entire operational lifetime.

---

## 12. When A Custom Serializer Is The Right Call

A team reaching for a fully custom serializer usually has one of a few specific reasons. A version byte scheme. A highly optimized binary encoding. Or integration with an internal system a generic library cannot reach.

None of these reasons apply universally. Most teams building their first Kafka pipeline will never need to reach past a plain JSON wrapper for years if they ever do at all.

A team without one of these specific reasons is usually better served by the simpler JSON wrapper pattern covered in earlier topics. That saves the extra maintenance burden a fully custom class carries.

A useful heuristic here is asking whether the team can name the specific problem a generic wrapper actually causes today rather than one it might theoretically cause someday.

A team unable to name a concrete problem is usually reaching for custom code out of premature optimization rather than a genuine measured need.

Reassessing this decision later once real usage data exists always beats guessing upfront based on a hypothetical future scale that may never actually arrive.

Custom deserializer picks up next and applies this exact same discipline to the matching read side implementation.

---

## 13. Common Questions

#### 1. Does A Custom Serializer Need To Be Thread Safe

Yes generally since a single producer instance can be used concurrently from multiple application threads and its serializer gets called from whichever thread calls send.

#### 2. Can A Custom Serializer Read From An External Configuration File

Yes. The configure method receives the full producer configuration map. This lets a custom serializer read any extra settings it needs beyond the standard Kafka properties.

#### 3. Is Writing A Custom Serializer Usually Worth The Extra Effort Over Using A JSON Wrapper

Only when a team needs something a generic wrapper cannot provide such as a version byte scheme or a highly optimized binary format. Many teams never need to go beyond the JSON wrapper pattern.

#### 4. Does close Get Called Automatically When A Producer Shuts Down

Yes. Kafka's client library calls close on every configured serializer as part of a clean producer shutdown. This makes it the right place to release any resources configure opened.

#### 5. Can A Custom Serializer Depend On Another Custom Serializer Internally

Yes. Composing smaller serializers inside a larger one is a valid pattern such as a header serializer nested inside a full record serializer. It adds real complexity worth weighing against the benefit.

#### 6. Should A Custom Serializer Log Every Record It Processes

Generally no for a high volume topic since that would add real overhead and noise. Logging only on failure or at a sampled rate is the more common and practical approach.

#### 7. Does A Version Byte Scheme Require Schema Registry

No. A version byte is a simpler manual alternative to what Schema Registry handles automatically. Teams already using Schema Registry generally do not need a hand rolled version byte scheme at all.

#### 8. Can A Custom Serializer Be Written In A Language Other Than Java

Yes. Every mainstream Kafka client library exposes an equivalent extension point in its own idiomatic style even though the exact interface name and method signatures differ from Java's Serializer interface.

