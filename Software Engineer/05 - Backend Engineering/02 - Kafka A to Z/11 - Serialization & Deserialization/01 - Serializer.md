# Serializer

*Kafka A to Z › Serialization & Deserialization*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-11-serialization-deserialization/kafka-a-to-z-serializer

A serializer is the piece of code that turns an application object into raw bytes before Kafka ever sends it anywhere. What does that actually solve. A network connection and a disk on a broker only ever understand bytes and never Java objects or Python dictionaries directly.

Every producer setting covered across Module 10 quietly assumed this conversion already happened. acks and retries and batching all operate on bytes sitting in a buffer and not on the original object the application handed over.

This topic goes back to that earlier step and looks at exactly how an object becomes those bytes in the first place.

---

## 1. What A Serializer Actually Does

A serializer takes one input which is an object from application code. It produces one output which is a raw byte array ready to travel over a network.

![A Java object in application code passed through a serializer producing raw bytes which are then sent over the network to the broker](../images/kafka-a-to-z-serializer/1789368155166-953524368.png)

*Everything after this step works purely on bytes. Batching. Compression. Network transport. None of it has any idea what the original object even looked like.*

Once serialization happens the original object is gone as far as Kafka is concerned. Only the byte representation continues onward from that point.

This is why a broker never needs to know anything about Java or Python or whatever language a producer happens to be written in. Bytes are the one universal format every part of the system agrees on.

A consumer written in a completely different language than the producer that wrote a given record works perfectly fine precisely because both sides only ever deal in the same universal byte format.

---

## 2. Two Serializers Per Producer: Key And Value

A Kafka producer configuration always names two separate serializers. One for the record's key and a different one for the record's value.

![A ProducerRecord with its key going through key serializer and its value going through value serializer producing two byte arrays combined into one final record](../images/kafka-a-to-z-serializer/1789368155391-866377753.png)

*A key and a value can use completely different serializers since they often hold completely different types of data.*

> 💡 **Think**
> 
> A record uses a customer ID as its key and a full order object as its value. Would these two fields typically need the same serializer or different ones.

Usually different ones. A customer ID is often a simple string or integer needing only a basic serializer. The order object is usually a richer structure needing a more capable serializer such as one built around JSON.

A mismatch between key and value serializers configured on the same producer is completely normal and expected. There is no rule requiring them to match each other in any way.

A consumer reading these records needs to know which deserializer pairs correctly with each serializer used on the producing side. Deserializer covers this pairing fully next.

---

## 3. Built In Serializers Kafka Ships With

Kafka client libraries ship several ready made serializers covering the most common simple data types out of the box.

![Kafka client library built in serializers listing StringSerializer IntegerSerializer ByteArraySerializer and a custom serializer for anything else](../images/kafka-a-to-z-serializer/1789368155490-431790385.png)

*StringSerializer handles plain text. IntegerSerializer handles whole numbers. ByteArraySerializer is used when the application already has raw bytes and needs no conversion at all.*

Anything more complex than these simple types such as a full object graph generally needs a custom serializer written specifically for that shape of data.

LongSerializer and DoubleSerializer and ShortSerializer round out the numeric options for teams working with data types beyond a plain integer.

Custom serializer comes up later in this Module and walks through exactly how to write one of these from scratch for a real application object.

---

## 4. What Happens When The Serializer Does Not Match The Data

A producer configured with the wrong serializer for the actual data type it receives fails loudly rather than silently producing garbage bytes.

![value serializer configured as StringSerializer with the application sending an Integer object resulting in a ClassCastException thrown at send time](../images/kafka-a-to-z-serializer/1789368155552-609765552.png)

*This exception fires immediately at send time well before the record ever reaches the network. That makes the mismatch easy to catch during testing.*

This is a deliberate design choice. A wrong byte conversion silently accepted would be far harder to trace back to its root cause than a clear exception thrown right where the mistake happened.

---

## 5. The Full Send Path

Tracing one record from application code all the way to the broker shows exactly where serialization sits in that path.

![An application sending a record with an object value to the producer which passes it to the serializer returning raw bytes that the producer then sends over the network to the broker](../images/kafka-a-to-z-serializer/1789368155618-946816683.png)

*Everything covered in Module 10 happens after this exact step. Batching and buffering and retries all work entirely on the bytes this serializer already produced.*

This is also why serialization cost matters for producer performance. A slow or inefficient serializer adds real latency before a record even reaches the batching stage this Module already covered in depth.

---

## 6. Where This Fits Against Schema Registry

A plain serializer alone has no concept of a shared contract between a producer and every consumer reading its data. It just converts an object to bytes and stops there.

Schema Registry is covered fully later in this course and builds on top of a serializer by adding a shared schema that both sides agree on ahead of time. That agreement is what actually prevents a producer and consumer from silently drifting apart on data shape.

A team just starting out with Kafka commonly begins with a simple serializer like this topic covers and adds Schema Registry later once multiple teams start depending on the same topic's data shape staying consistent.

---

## 7. Serializer Performance Considerations

A serializer runs on every single record a producer sends. That makes even a small inefficiency here multiply quickly at real production volume.

StringSerializer and IntegerSerializer are both extremely lightweight since they do almost no real work converting their input. A JSON based custom serializer typically costs noticeably more per call since it has to walk an entire object graph.

Teams sending very high volumes of records sometimes switch away from JSON toward a more compact binary format specifically to reduce this per record serialization cost.

Avro is a common choice for this kind of binary format and it pairs naturally with Schema Registry since both are built around the same idea of a shared schema known ahead of time.

---

## 8. Configuring A Serializer In Code

Setting a serializer follows the same configuration pattern as every other producer setting from Module 10. A Java producer sets key.serializer and value.serializer through ProducerConfig and each points at a fully qualified class name.

Python and Go clients typically accept a plain function or callable instead of a class name since those languages handle this kind of conversion a little differently under the hood.

---

## 9. A Common Beginner Mistake

A common early mistake is configuring value.serializer as StringSerializer and then calling toString on a complex object before sending it rather than writing a proper serializer for that object's actual shape.

That approach technically works for simple debugging but breaks down quickly for anything meant to be read back reliably later since Java's default toString format is not designed to be parsed back into an object.

The correct fix is almost always either JSON serialization which is covered as its own topic shortly or a properly written custom serializer designed around the object's real structure.

---

## 10. Handling Null Values

A serializer sometimes receives a null key or a null value depending on how the application constructed the record before sending it.

Kafka's built in serializers generally handle a null input by returning null bytes rather than throwing an error. A custom serializer needs to explicitly decide how it wants to handle this case instead.

A record with a null key gets distributed across partitions differently than one with a real key. That is a detail worth remembering from Module 5's partitioning coverage.

---

## 11. Closing Thought Before Moving On

A serializer looks like a small mechanical detail at first glance but it quietly shapes how every other producer setting in Module 10 actually behaves in practice.

Getting this piece right early on saves real debugging time later since a poorly chosen serializer tends to surface as confusing downstream errors rather than an obvious problem at its actual source.

---

## 12. A Quick Recap

A serializer converts an application object into raw bytes before a producer sends it anywhere. Separate serializers get configured for a record's key and its value.

Deserializer comes up next and covers the exact opposite job. It turns those same raw bytes back into a usable object once a consumer receives them.

---

## 13. Interface Requirements For A Custom Serializer

Writing a custom serializer in Java means implementing the Serializer interface. That requires a single method taking a topic name and an object and returning a byte array.

The topic name parameter exists specifically so one serializer implementation could theoretically behave differently depending on which topic a record is headed toward. Most implementations simply ignore that parameter entirely.

A close method also exists on the interface for releasing any resources the serializer opened such as a network connection to an external schema service.

---

## 14. A Realistic Testing Approach

Unit testing a serializer in isolation is straightforward since it takes a plain object and produces plain bytes with no dependency on a running broker at all.

A solid test suite for a custom serializer checks a normal object serializes correctly. It also checks a null value is handled the way the application expects and checks an unusual edge case such as an empty string or a deeply nested structure.

Running these tests as part of a CI pipeline catches a broken serializer before it ever reaches a real deployment. That happens well before any downstream consumer has a chance to fail on malformed bytes.

A staging environment running an actual consumer against test records produced by the candidate serializer adds one more layer of confidence beyond pure unit testing alone.

---

## 15. A Realistic End To End Example

Say an e commerce application sends order events to Kafka. Each order carries an ID and a customer reference and a list of items and a total amount.

The key serializer here is typically StringSerializer since the customer reference is just a plain string. The value serializer needs to handle the full order structure including its nested list of items.

A team just getting started often reaches for a JSON based value serializer at this point since JSON naturally represents this kind of nested structure without much extra code. JSON serialization is covered next as its own topic.

This same order event pipeline will come back as a running example in the next few topics of this Module to show how each new concept builds on what came before it.

As this pipeline matures and more services start consuming these same order events Schema Registry usually enters the picture to keep every consumer's understanding of the order shape in sync with the producer's.

---

## 16. Common Questions

#### 1. Can A Producer Use A Different Serializer For Different Topics

No. A single producer instance uses one key.serializer and one value.serializer for every record it sends across every topic. A different data shape usually means a separate producer instance.

#### 2. Does Serialization Happen Before Or After Compression

Before. Compression works on the raw bytes a serializer already produced so the serializer always runs first in the overall send pipeline.

#### 3. Is Serialization The Same Thing As Encryption

No. Serialization only changes the format of the data from an object into bytes. Encryption separately protects the content of those bytes and is handled by a different layer entirely.

#### 4. Does A Slow Serializer Show Up In Any Producer Metric

Not directly through a dedicated metric of its own. It shows up indirectly as added latency in the overall send call. Worth investigating if request-latency-avg looks unexpectedly high for otherwise simple records.

#### 5. Can A Serializer Throw A Checked Exception

This depends on the client library. Many implementations expect a serializer to throw an unchecked SerializationException rather than a checked exception. That keeps the calling code simpler.

#### 6. Does Every Kafka Client Library Use The Same Serializer Interface Name

No. Each language client defines its own equivalent concept using that language's own conventions. The underlying job of converting an object into bytes stays identical across all of them regardless.

