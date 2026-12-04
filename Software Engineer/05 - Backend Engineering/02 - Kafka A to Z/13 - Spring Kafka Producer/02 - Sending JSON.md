# Sending JSON

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-sending-json

Sending JSON is the act of handing KafkaTemplate a plain Java object and letting it turn that object into JSON bytes automatically before the record ever leaves the application. What makes this possible. Configuring JsonSerializer as the value serializer does all the work behind a normal looking send call.

Module 11's JSON serialization topic already explained the format itself in depth and covered how a nested structure gets encoded and why JSON allows fields to be added without breaking older readers.

This is the second topic in Module 13. Sending with key comes right after this one and layers a partitioning key on top of the JSON send this topic establishes.

---

## 1. The Basic JSON Send Pipeline

Sending JSON follows the exact same send call Sending messages already described. Only now the value passed in is a plain Java object rather than a raw string.

![An Order Java object passed to JsonSerializer which produces JSON bytes that then travel to the broker](../images/kafka-a-to-z-sending-json/1789802260005-454610229.png)

*JsonSerializer sits between the application code and the broker and handles the conversion automatically so the calling code never has to build a JSON string by hand.*

The plain Kafka client Custom serializer already covered required writing a serializer from scratch. JsonSerializer is Spring Kafka's own ready made equivalent using the exact same Jackson library underneath.

---

## 2. Configuring JsonSerializer

Setting spring.kafka.producer.value-serializer to JsonSerializer is all that is needed to send plain objects directly through KafkaTemplate without writing any conversion code.

![spring.kafka.producer.value-serializer set to JsonSerializer feeding into ProducerFactory which leaves KafkaTemplate ready to send Java objects directly](../images/kafka-a-to-z-sending-json/1789802260754-854188295.png)

*This single property change is enough. Every call to send from that point forward can pass a plain object as the value with no other code needing to change.*

> 💡 **Think**
> 
> A team switches value-serializer from StringSerializer to JsonSerializer but keeps calling send with a String value the same way it always did. What happens.

JsonSerializer still works on a plain String value since a String is itself valid input for Jackson to encode. The output changes slightly though since JsonSerializer wraps the value in quotes as a JSON string rather than sending the raw bytes String serialization already covered.

---

## 3. What Happens Underneath JsonSerializer

JsonSerializer delegates the actual conversion work to a Jackson ObjectMapper instance which walks the object's fields and produces the matching JSON structure.

![KafkaTemplate.send passing an Order object to JsonSerializer which calls writeValueAsBytes on a Jackson ObjectMapper and receives JSON bytes back before delivering them to the broker](../images/kafka-a-to-z-sending-json/1789802260477-416775331.png)

*This is the exact same Jackson library JSON serialization already used when building a custom serializer by hand. JsonSerializer simply packages that same logic as a ready to use class.*

A team already comfortable with Jackson from other parts of an application such as a REST controller returning JSON responses finds nothing new to learn here since the same annotations and conventions apply.

---

## 4. The Type Header JsonSerializer Adds

JsonSerializer automatically attaches a header named __TypeId__ carrying the full class name of the object that was serialized.

![JsonSerializer sending a record with a __TypeId__ header carrying the full class name and a consumer reading that header and the consumer deserializing back into the matching Java class](../images/kafka-a-to-z-sending-json/1789802260875-83638745.png)

*This header is what lets JsonDeserializer on the consuming side figure out which Java class to rebuild the object into without the consumer needing to hardcode that class name anywhere.*

A team that does not want this header included perhaps because the consumer is written in a different language entirely can disable it through a JsonSerializer specific property.

---

## 5. Sending A Nested Object Structure

JsonSerializer handles nested objects and lists exactly the same way Jackson would in any other part of a Spring application including a list of items inside an order or a nested shipping address object.

Nothing about the send call itself changes based on how deeply nested the object is. The complexity stays entirely inside JsonSerializer and never leaks into application code calling send.

---

## 6. Renaming A Field In The Output

A Jackson @JsonProperty annotation lets a Java field named differently than its JSON key still map correctly without changing the field name itself in code.

This is a common need when a consuming team expects a specific field naming convention that does not match the producing team's own internal class naming style.

---

## 7. Handling Fields That Should Not Be Sent

A field marked with Jackson's own @JsonIgnore annotation gets skipped automatically during serialization. This is useful for something like an internal audit flag that has no business appearing on the wire.

This works because JsonSerializer uses a completely ordinary Jackson ObjectMapper underneath. Every standard Jackson annotation a team already knows applies here without any special Kafka specific syntax.

---

## 8. A Realistic Order Event Example

Picking the order event example back up an Order object carrying an items list and a shipping address gets passed straight into kafkaTemplate.send with no manual JSON building anywhere in the code.

![An Order object with an items list plus a shipping address passed into JsonSerializer producing nested JSON bytes that land on the orders topic](../images/kafka-a-to-z-sending-json/1789802260954-452481357.png)

*JsonSerializer produces exactly the same nested JSON shape JSON serialization already sketched by hand back in Module 11. Only now Spring Kafka handles the conversion automatically.*

---

## 9. Pretty Printing And Field Order

JsonSerializer produces compact JSON by default with no extra whitespace and keeps every record as small as reasonably possible for network transfer.

Field order in the output generally follows declaration order in the Java class though this is an implementation detail a consumer should never rely on since JSON objects are unordered by definition.

---

## 10. Comparing JsonSerializer To A Custom Serializer

Custom serializer already built OrderSerializer from scratch with an optional version byte scheme for safe format evolution. JsonSerializer skips that extra scheme entirely and produces plain JSON with no version marker.

A team needing that version byte control still reaches for a hand built serializer. A team happy with plain JSON and Jackson's own conventions gets a working setup for free with JsonSerializer.

---

## 11. Customizing The ObjectMapper JsonSerializer Uses

A team needing a custom date format or a different naming strategy can supply its own configured ObjectMapper bean and JsonSerializer picks it up automatically instead of using a plain default one.

That is the same ObjectMapper customization pattern a Spring REST controller already relies on elsewhere in the application so nothing here is truly Kafka specific.

---

## 12. Handling Null Fields

A field left as null in the Java object appears as a JSON null value by default rather than being omitted entirely though this behavior can be changed through standard Jackson inclusion settings.

---

## 13. JsonSerializer And Polymorphic Types

A field typed as a shared interface rather than a concrete class needs extra Jackson configuration to serialize correctly since plain JSON has no built in concept of which subclass produced a given object.

> 💡 **Think**
> 
> An order has a payment field typed as a generic Payment interface with two implementations CreditCardPayment and WalletPayment. Does JsonSerializer know which one to reconstruct on the consuming side without any extra configuration.

No. Without Jackson's own polymorphic type handling configured explicitly the consumer has no reliable way to know which concrete subclass the JSON actually represents.

---

## 14. Comparing JSON Size To Other Formats

JSON's own verbosity tradeoff already covered in Module 11 applies here unchanged. Field names repeat in every single record which makes JSON noticeably larger than a binary format like Avro for the same data.

A team sending millions of small records per day sometimes reconsiders this tradeoff and moves toward Generic records or a custom binary format once JSON's overhead becomes measurable at that volume.

---

## 15. Testing A JSON Send

The embedded broker testing support Spring Kafka introduction described lets a test send a real object through JsonSerializer and then consume the raw bytes back to verify the exact JSON shape produced.

A narrower unit test can instead call the ObjectMapper directly without touching Kafka at all when only the serialization shape itself needs checking.

---

## 16. JSON Versus A Plain String Send

A team not yet ready to adopt a full object model can still send a manually built JSON string through the plain StringSerializer and gives up automatic conversion in exchange for complete control over the exact bytes produced.

Most teams eventually move away from this manual approach once the object model stabilizes since JsonSerializer removes an entire category of hand written formatting bugs.

---

## 17. Common Mistakes When Sending JSON

Forgetting that JsonSerializer adds the __TypeId__ header is a common mistake that surfaces only when a consumer written outside Spring Kafka receives an unexpected extra header it does not know how to handle.

Sending an object with a circular reference between two fields causes Jackson to throw at serialization time rather than producing broken output silently.

Assuming JsonSerializer validates the object's shape before sending is another common misunderstanding. It only converts whatever object it receives and never checks business rules on its own.

---

## 18. Where This Fits In The Bigger Producer Picture

Sending messages established the four step lifecycle every send goes through. Sending JSON adds one concrete choice on top of it since it decides which serializer actually turns a value into bytes.

Every remaining topic in Module 13 continues layering choices this same way one property or one design decision at a time without ever replacing the underlying send call itself.

---

## 19. A Quick Recap

Sending JSON configures JsonSerializer as the value serializer and lets KafkaTemplate send plain Java objects directly. Jackson handles the actual conversion underneath and automatically attaches a __TypeId__ header the consuming side uses to rebuild the correct class.

Sending with key comes up next and adds a partitioning key on top of this exact same JSON based send.

---

## 20. Common Questions

#### 1. Does JsonSerializer Work With Records As Well As Regular Classes

Yes. Jackson supports Java records the same way it supports ordinary classes so JsonSerializer handles either one without any extra configuration.

#### 2. Can JsonSerializer Send A Plain Map Instead Of A Typed Class

Yes. A plain Map gets converted into a JSON object the same way a typed class does since Jackson only cares about the structure it can walk through not the specific class name.

#### 3. Does Sending JSON Require A Schema Registry

No. JsonSerializer works entirely standalone with no external registry needed unlike Avro based approaches Generic records already covered which typically depend on one.

#### 4. What Happens If The Object Being Sent Has A Field Jackson Cannot Serialize

The send call throws an exception before any bytes ever reach the broker rather than sending a partially built or corrupted record.

#### 5. Can The Type Header Be Customized Instead Of Using The Full Class Name

Yes through Jackson's own type id mapping configuration which lets a shorter custom label stand in for the full class name in the header.

#### 6. Does JsonSerializer Add Any Measurable Overhead Compared To A Manually Built String

A small amount from reflection based field access but it is negligible for almost every real workload and rarely worth optimizing away by hand.

---

Sending JSON removes the manual conversion step Custom serializer once required by hand and trades a small amount of control for a much simpler everyday send call.

