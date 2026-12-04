# Record consumption

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-record-consumption

Record consumption returns to the everyday single record case and covers exactly what a ConsumerRecord actually exposes to a listener method. What does that object actually carry. Far more than just the value including the key and the partition and offset and timestamp and every header attached to that record.

@KafkaListener's own topic already mentioned a full ConsumerRecord as one of several method signature options. This topic goes deep into everything that object actually contains and how to use it well.

This is the seventh topic in Module 14. Consumer configuration comes right after this one and closes the loop back to the property side the way Producer configuration already did for Module 13.

---

## 1. Everything A ConsumerRecord Carries

A ConsumerRecord is far richer than the plain value a simplified listener method signature normally sees on its own.

![ConsumerRecord holding key and value together with partition and offset together with a timestamp and a headers collection](../images/kafka-a-to-z-record-consumption/1790092275271-208002244.png)

*Headers already covered how metadata rides alongside key and value on the producing side. ConsumerRecord is where all of that same information actually arrives on the consuming side.*

A listener method taking only the value as its parameter simply never sees this extra information since Spring Kafka already unwraps just the value for that simpler signature automatically.

---

## 2. Reading Multiple Fields At Once

A listener method declaring ConsumerRecord as its parameter type gets access to every field through one single object rather than several separate method arguments.

![The container invoking a listener method with the full ConsumerRecord then the method calling record.value then record.partition then record.offset all read from that one object](../images/kafka-a-to-z-record-consumption/1790092275793-251911983.png)

*This single object approach keeps the method signature simple even as the number of fields a listener actually cares about grows and avoids a long list of separate parameters.*

> 💡 **Think**
> 
> A listener method needs both the value and the partition number but nothing else from a record. Should it declare a full ConsumerRecord parameter or two separate parameters.

Either works though a full ConsumerRecord parameter is usually simpler when more than one field is actually needed while separate targeted parameters read more clearly when only one or two specific fields matter.

---

## 3. Targeted Parameter Extraction

Spring Kafka also supports pulling individual fields directly into separate method parameters rather than always working through the full ConsumerRecord object.

![A need for just one field branching into at Payload for the value and at Header for a specific header and a full ConsumerRecord parameter when everything is needed at once](../images/kafka-a-to-z-record-consumption/1790092275905-178493064.png)

*@Header's own use already appeared back in Headers' topic for reading a correlation id. The exact same annotation works for reading any custom header a producer attached to a record.*

A method wanting the key specifically can bind a parameter using @Header with the built in KafkaHeaders.RECEIVED_KEY constant. This is exactly the pattern @KafkaListener's own topic already sketched.

---

## 4. A Quick Word On record.key Being Null

Sending messages already covered a keyless send using round robin partitioning. A listener reading that same topic simply sees a null key on the corresponding ConsumerRecord with no special handling required beyond a normal null check.

---

## 5. Understanding The Record Timestamp

record.timestamp carries a meaning that depends entirely on which timestamp type the topic was actually configured with.

![record.timestamp branching into CreateTime set by the producer at send time and LogAppendTime set by the broker at the moment of append](../images/kafka-a-to-z-record-consumption/1790092276016-327589541.png)

*CreateTime reflects when the producer actually built the record. LogAppendTime instead reflects when the broker received it and these can differ noticeably during a network delay or a producer side retry.*

A team relying on this timestamp for business logic should confirm which type a topic actually uses since assuming the wrong one can silently skew any time based calculation.

---

## 6. Working With Partition And Offset

record.partition and record.offset together identify a record's exact position on the broker and are useful for logging and for building an idempotency check keyed on that specific position.

Sending to specific partition already showed how a producer might deliberately choose a partition. record.partition on the consuming side simply confirms which partition a given record actually landed on.

---

## 7. A Note On record.serializedValueSize

A ConsumerRecord also exposes the raw serialized byte size of its value and is occasionally useful for monitoring unusually large records without needing to inspect the deserialized object itself.

---

## 8. Reading Headers From A Record

record.headers returns the full Headers collection a producer attached and lets a listener iterate through every header rather than only reading one specific named header at a time.

This matches the generic iteration pattern Headers already described for a logging component that needs to capture whatever metadata happens to be present on a given record.

---

## 9. A Realistic Order Event Example

Picking the order event example back up handleOrderEvent can read record.value to get the deserialized Order object while also logging record.partition and record.offset for traceability.

![A ConsumerRecord for order 42 with record.value giving the Order object and record.partition and record.offset logged together for traceability](../images/kafka-a-to-z-record-consumption/1790092276096-649296742.png)

*Logging the partition and offset alongside the order id gives a support team an exact coordinate to look up that specific record later and complements the value's own business content.*

---

## 10. A Note On Record Immutability

A ConsumerRecord itself is effectively read only once it reaches a listener method. Application code inspects it freely but never mutates the record object in place.

---

## 11. Extracting A Value For Logging Frameworks

A structured logging setup often pulls specific ConsumerRecord fields into named log context values such as attaching partition and offset as separate structured fields rather than concatenating them into a plain message string.

This structured approach lets a log aggregator filter and search by those fields directly and matches the same structured logging discipline Async callbacks already recommended for producer side failures.

---

## 12. Testing Record Field Access

The embedded broker testing support Spring Kafka introduction described lets a test send a record with a known key and headers and confirm a listener correctly reads each field it claims to depend on.

A narrower unit test can build a ConsumerRecord manually with specific field values and pass it directly into a listener method without needing a running broker at all.

---

## 13. Record Consumption With Manual Acknowledgment

A ConsumerRecord parameter and an Acknowledgment parameter can be declared together on the same listener method and combine full record access with Manual acknowledgement's own precise commit control in one signature.

> 💡 **Think**
> 
> A method declares both a ConsumerRecord parameter and an Acknowledgment parameter. Does Spring care about the order these two parameters appear in.

No. Spring Kafka resolves each parameter by its declared type rather than its position so the order these two parameters appear in the method signature does not matter.

---

## 14. Comparing This To The Producing Side's SendResult

KafkaTemplate's own topic already showed SendResult carrying partition and offset metadata back to the producer after a successful send. ConsumerRecord is effectively the consuming side mirror of that same metadata arriving on delivery instead.

---

## 15. Working With The Record's Leader Epoch

A newer ConsumerRecord field carries the leader epoch at the time a record was written. This is a lower level detail mostly relevant to advanced offset management scenarios rather than everyday application logic.

Most listener methods never need to touch this field directly since Spring Kafka and the underlying client already handle leader epoch tracking correctly on their own.

---

## 16. Serialization Exceptions And Record Consumption

A deserialization failure happens before a listener method ever receives a ConsumerRecord at all so a listener body can generally assume the value it receives already matches the expected type.

Module 15's dedicated Error Handling module covers exactly how a deserialization failure gets surfaced and handled since it happens earlier in the pipeline than the listener method itself.

---

## 17. Record Consumption In A Multi Topic Listener

Multiple listeners already showed one method listening across several topics through an array. record.topic on a ConsumerRecord tells that method exactly which topic a given record actually came from.

---

## 18. Common Mistakes With Record Consumption

Assuming record.timestamp always means when the producer sent the record ignores the LogAppendTime possibility and can quietly introduce incorrect timing assumptions.

Declaring a full ConsumerRecord parameter when only the value is actually needed adds unnecessary complexity to a method signature that a simple value parameter would have handled just as well.

Forgetting that record.key can be null for a keyless send causes a null pointer surprise in code that assumes a key is always present.

---

## 19. Where This Fits In The Bigger Picture

Every earlier topic in Module 14 touched some piece of the receiving pipeline without always spelling out exactly what data a listener method has access to at each step. This topic finally makes that explicit.

Consumer configuration closes the loop next by tying spring.kafka.consumer properties back to the concrete behaviors this Module has built the same way content-125 closed Module 13 for the producing side.

---

## 20. A Quick Recap

Record consumption is about knowing everything a ConsumerRecord actually carries including key and value and partition and offset and timestamp and headers. Choosing the right method signature shape depends on how much of that information a listener genuinely needs.

Consumer configuration comes up next and closes Module 14's property side the same way Producer configuration already closed Module 13's.

---

## 21. Common Questions

#### 1. Does record.value Ever Return Null

Yes for a tombstone record on a compacted topic. This is exactly the null-value pattern Sending with key already described for marking a key eligible for eventual removal.

#### 2. Can A Listener Method Access The Record's Serialized Size

Not directly through ConsumerRecord itself though the broker exposes size related metrics separately for monitoring purposes outside application code.

#### 3. Is record.offset Always Increasing Within A Partition

Yes offsets increase monotonically within a single partition and match the ordered append-only structure Module 4 already established for how a partition actually works.

#### 4. Does @Header Throw An Error If The Named Header Is Missing

It depends on how the parameter is declared. A required parameter throws while an Optional or nullable one simply receives a missing value gracefully.

#### 5. Can Record Consumption Details Change Between auto And manual ack-mode

No the fields a ConsumerRecord exposes stay identical regardless of ack-mode. Only how and when the offset gets committed differs between the two modes.

#### 6. Does record.topic Ever Return A Different Value Than The Topic Named In at KafkaListener

Only when that method listens to multiple topics through an array. In that case record.topic tells the method which one of those several topics this specific record actually came from.

---

Record consumption rounds out everything a listener method can actually see about one record. Consumer configuration now ties every property covered across this Module back to the concrete behaviors it enables.

