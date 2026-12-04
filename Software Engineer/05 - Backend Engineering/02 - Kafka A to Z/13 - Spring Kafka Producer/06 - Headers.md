# Headers

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-headers

Headers are small name value pairs a record can carry alongside its key and value. What are they actually good for. Metadata that describes a record rather than being part of its business content such as a correlation id used for tracing a request across services.

Async callbacks already mentioned headers briefly while covering trace ids as an example. This topic is the full explanation of how headers actually work and when to reach for them.

This is the sixth topic in Module 13. Custom message objects comes right after this one and returns focus to the value itself rather than the metadata riding alongside it.

---

## 1. Where Headers Live On A Record

A Kafka record is more than just a key and a value. Headers sit right alongside them as a separate list of name value pairs attached to every single record.

![A Kafka record showing its key and its value and a headers list of name value pairs and a timestamp plus partition](../images/kafka-a-to-z-headers/1789804032798-676874897.png)

*Headers are optional. A record with no headers at all is completely normal and every send call this Module has covered so far has done exactly that.*

JSON serialization already showed one place headers show up automatically. JsonSerializer attaches a __TypeId__ header without any application code ever asking for it explicitly.

---

## 2. Adding A Header To A Record

Building a ProducerRecord and calling headers().add lets application code attach as many name value pairs as needed before the record ever gets sent.

![Building a ProducerRecord then adding a correlation-id header then adding a source-service header then sending the record](../images/kafka-a-to-z-headers/1789804033196-977396415.png)

*Each header name can repeat with a different value and a header value is always stored as raw bytes so a team typically converts a String header value using getBytes before adding it.*

> 💡 **Think**
> 
> A team adds a header named correlation-id twice with two different values on the same record before sending it. What happens to the first value.

Both values are kept. Kafka headers do not overwrite a repeated name so a consumer reading that header back would see both values in the order they were added.

---

## 3. Reading A Header On The Consuming Side

A record delivered to a consumer carries its headers completely intact and lets a @KafkaListener method read them the exact same way it reads the key and value.

![A producer sending a record with a correlation-id header then the broker delivering it to a consumer with headers intact then the consumer reading that header through an at Header annotated parameter](../images/kafka-a-to-z-headers/1789804033293-714942202.png)

*@KafkaListener's own topic already showed a @Header bound parameter reading the record key this same way. That exact pattern works for any custom header a producer decided to attach.*

---

## 4. Headers Are Not A Replacement For Schema Design

A well designed value schema should stand on its own without relying on a header to fill in a gap that really belongs as a proper field. Headers complement the value and never substitute for good schema design.

---

## 5. Common Uses For Headers

A correlation id or trace id is the single most common header and lets a team follow one logical request as it flows across several services and several Kafka topics.

A source service name is another common header useful when a shared topic receives records from more than one upstream producer and a consumer needs to know which one sent a given record.

A schema version number sometimes travels as a header too and gives a consumer a quick way to check compatibility before even attempting to deserialize the value.

---

## 6. Tracing A Request Across Services With Headers

A correlation id set once at the very start of a request and carried forward through every downstream topic makes it possible to reconstruct a request's full journey across an entire distributed system.

![An Order Service setting correlation-id abc123 on the orders topic then a Shipping Service reading that same correlation-id from the orders topic then the Shipping Service carrying the same correlation-id forward onto the shipments topic](../images/kafka-a-to-z-headers/1789804033423-432830112.png)

*Every service in the chain reads the incoming correlation id and writes it right back out onto whatever new record it produces next and keeps the same identifier alive across the whole pipeline.*

---

## 7. Headers Versus Putting Metadata In The Value

A team could technically add a correlationId field directly inside the JSON value instead of using a real header but doing so mixes business data with operational metadata in a way that muddies the value's actual meaning.

Keeping metadata in headers lets tooling like a log aggregator or a tracing system read it generically without needing to know anything about a specific topic's value schema.

---

## 8. A Realistic Order Event Example

Picking the order event example back up an order event carries order id as its key and order details as its value while correlation-id and source-service travel separately as headers.

![An order event with key order id and value order details and headers carrying correlation-id and source-service separately from the business data](../images/kafka-a-to-z-headers/1789804033520-616651448.png)

*A support team investigating a specific order can filter logs by correlation-id across every service that touched that order without ever needing to parse the order's own JSON structure.*

---

## 9. Headers And Compression

Compression already covered how a producer can shrink a record's value before sending it. Headers get compressed as part of the same batch and add only a small amount to the compressed size without needing any separate handling.

---

## 10. A Header Naming Convention

A consistent naming style across an organization such as always lowercase with hyphens makes headers far easier to search and filter in centralized logging tools than a mix of styles ever would.

A short shared document listing every standard header name a team uses saves a lot of guesswork for anyone adding a new producer or consumer later.

---

## 11. Testing Headers

The embedded broker testing support Spring Kafka introduction described lets a test send a record with a specific header and then consume it back to verify that header survived the round trip unchanged.

A narrower unit test can call the header reading logic directly against a manually built ConsumerRecord without needing a running broker at all.

---

## 12. Iterating Over All Headers On A Record

A consumer can iterate through every header a record carries rather than looking up known names one at a time. This is useful for a generic logging component that needs to capture whatever metadata happens to be present.

---

## 13. Removing Or Replacing A Header

The Headers object exposed on a ProducerRecord also supports a remove method that clears every value stored under a given name before the record actually gets sent.

A team wanting to replace a value rather than accumulate duplicates should remove the old header first and then add the new one since add alone always appends rather than overwrites.

---

## 14. Headers And Interceptors

A ProducerInterceptor or ConsumerInterceptor can inspect and modify headers as part of a broader cross cutting concern applied uniformly to every record passing through an application.

> 💡 **Think**
> 
> A team wants every outgoing record across an entire application to automatically carry the current request's trace id as a header without every single send call setting it manually. What is a clean way to achieve this.

A ProducerInterceptor is the clean way to achieve this. It runs automatically before every send and can attach the trace id header centrally rather than repeating that logic at every individual call site.

---

## 15. Headers In A Multi Language Environment

A consumer written in a different language entirely such as Python or Go can still read Kafka headers since they are a core part of the wire protocol rather than something specific to the Java client.

This makes headers a genuinely useful cross language tool for metadata that every consumer regardless of implementation language needs to understand consistently.

---

## 16. Headers And Schema Registry

A team using Avro through Generic records sometimes carries a schema id as a header rather than embedding it in the value bytes depending on which serialization convention the broader ecosystem has adopted.

Confluent's own Avro serializer actually embeds the schema id directly in the value bytes rather than a header so this pattern is more of an alternative convention than a universal standard.

---

## 17. Debugging With Headers

A command line consumer tool that prints headers alongside the key and value makes it straightforward to confirm a specific header actually made it onto a record during manual testing.

Missing headers during debugging usually trace back to either a typo in the header name or a producer path that never actually reaches the code adding that header.

---

## 18. Common Mistakes With Headers

Forgetting that a header value is stored as raw bytes and trying to read it back as a String without decoding it correctly produces garbled or unreadable output.

Overloading headers with actual business data that belongs in the value instead blurs the line between metadata and content and confuses anyone reading the code later.

Assuming a header set by one service automatically appears on a completely unrelated record produced independently by another service is a common misunderstanding worth correcting early.

---

## 19. Where This Fits In The Bigger Producer Picture

Every earlier topic in Module 13 shaped the record's key and value and destination. Headers is the first one to focus entirely on metadata that lives alongside that content rather than inside it.

Custom message objects returns to shaping the value itself and closes out the content focused half of this Module before Producer configuration wraps things up from a purely configuration angle.

---

## 20. A Quick Recap

Headers are optional name value pairs attached to a record that carry operational metadata separately from the key and value. A correlation id is the most common use and lets a team trace one logical request across many services and topics.

Custom message objects comes up next and returns to the value itself and covers how to design a well structured object rather than the metadata surrounding it.

---

## 21. Common Questions

#### 1. Can A Header Value Be Something Other Than A Plain String

Yes since a header value is always raw bytes underneath. A team can encode a number or a small structured value the same way it would encode any other byte array.

#### 2. Do Headers Count Toward The Maximum Message Size Limit

Yes headers are part of the overall record size and count toward whatever maximum message size limit the broker enforces.

#### 3. Are Headers Preserved If A Record Goes Through A Custom Interceptor

Usually yes since an interceptor typically receives and returns the full record including its headers though a poorly written interceptor could technically strip them.

#### 4. Can Headers Be Removed From A Record Before It Reaches A Consumer

Only by a broker side or producer side interceptor explicitly designed to remove them. Kafka itself never strips headers automatically during normal delivery.

#### 5. Is There A Practical Limit To How Many Headers A Record Can Carry

No hard limit beyond the overall message size cap though a record with an excessive number of headers wastes space that could otherwise go toward the actual value.

#### 6. Do Headers Affect Which Partition A Record Lands On

No. Partitioning depends entirely on the key or an explicit partition number as Sending with key and Sending to specific partition already covered. Headers play no role in that decision at all.

---

Headers give a record a place for metadata that has nothing to do with its business content. Custom message objects returns to shaping that business content itself.

