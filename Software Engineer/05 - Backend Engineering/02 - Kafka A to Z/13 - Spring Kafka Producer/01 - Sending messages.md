# Sending messages

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-sending-messages-m13

Sending messages is the most basic action a Spring Kafka producer performs. What does it actually involve step by step. A value gets handed to KafkaTemplate and travels to a broker and the broker appends it to a partition and assigns it an offset.

Module 12's KafkaTemplate topic already covered the send method family at a survey level. This Module goes back to that same starting point and treats every piece of a real send as its own focused deep dive.

This is the opening topic in Module 13. Sending JSON comes right after this one and builds directly on the plain send call this topic establishes.

---

## 1. What Happens During A Basic Send

Calling kafkaTemplate.send triggers four things in sequence. A value gets built and the send call fires and the broker appends the record to a partition and an offset gets assigned to that exact position.

![Four steps: build a value then call kafkaTemplate.send then broker appends to a partition then offset assigned](../images/kafka-a-to-z-sending-messages-m13/1789801939981-686576589.png)

*Every one of these four steps happens for every single send no matter how simple or complex the call looks in application code.*

Nothing about this sequence changes based on which send overload gets used. A minimal call and a fully detailed ProducerRecord call both walk through the exact same four steps underneath.

---

## 2. The Full Lifecycle Of One Send Call

Following a single send call end to end shows exactly where KafkaTemplate fits between application code and the broker.

![OrderService calling send on KafkaTemplate which delivers the record to the broker and receives an acknowledgement with partition and offset before the CompletableFuture completes back in OrderService](../images/kafka-a-to-z-sending-messages-m13/1789801940490-52330011.png)

*The application code never talks to the broker directly. KafkaTemplate sits in the middle and hides every detail of that network round trip behind a single method call.*

> 💡 **Think**
> 
> A send call fires and the method returns immediately without waiting. Has the record actually reached the broker by the time the next line of code runs.

Not necessarily. The send happens asynchronously by default so the next line of code can easily run before the broker has even received the record let alone acknowledged it.

---

## 3. Choosing How Much Detail To Send

A team can send just a value or a key plus a value or a full ProducerRecord depending on how much control the situation actually calls for.

![A decision of how much control is needed branching into a minimal send with just topic and value and a send with topic key and value and a full ProducerRecord for complete control](../images/kafka-a-to-z-sending-messages-m13/1789801940637-23333270.png)

*Most everyday application code lands on the middle option topic plus key plus value since a key is almost always needed for correct partitioning and ordering.*

Reaching for the full ProducerRecord overload every single time even when nothing extra is actually needed only adds noise without adding any real benefit.

---

## 4. Sending From A Scheduled Task

A background job running on a fixed schedule can call send the exact same way a request driven service does. Nothing about the send call itself cares what triggered it.

A nightly batch job producing summary records is a common example where every send happens outside of any user request entirely yet still follows the exact same four step process.

---

## 5. Sending A Plain Value With No Key

The simplest possible send passes only a topic name and a value with no key at all. Kafka spreads keyless records across partitions using a round robin style strategy.

This works fine for something like a raw event log where ordering between records genuinely does not matter but it gives up the ordering guarantee a key provides for related records.

---

## 6. What Happens If The Topic Does Not Exist Yet

A send call to a topic that has never been created before behaves differently depending on whether auto topic creation is enabled on the broker.

![A send to the orders topic checking whether it already exists with yes leading to a normal append and no branching further into whether auto create is enabled which creates the topic then appends on yes and fails with an error on no](../images/kafka-a-to-z-sending-messages-m13/1789801940713-92230811.png)

*Most production clusters disable auto topic creation entirely and expect every topic to already exist through the process Topic configuration already described. A send to a missing topic then simply fails.*

Relying on auto creation during local development is common and convenient. Relying on it in production is usually a mistake since it hides a missing topic that should have been created deliberately.

---

## 7. A Note On Message Immutability

Once a value is handed to send it should be treated as immutable from that point forward. Mutating an object after passing it to send risks the serializer seeing a half changed state depending on timing.

---

## 8. Confirming A Send Actually Succeeded

A send call returning without throwing an exception does not by itself confirm success since the actual outcome only arrives later through the returned future.

Attaching an onSuccess callback and checking the resulting SendResult's partition and offset is the reliable way to confirm a specific record actually landed where expected.

---

## 9. Sending From A Service Class

A typical Spring Boot application injects KafkaTemplate into a service class and calls send from inside a business method rather than scattering send calls across controllers directly.

Keeping the send call inside a dedicated service method also gives a natural place to attach logging or metrics around every outgoing message consistently.

---

## 10. A Realistic Order Event Example

Picking the order event example back up an OrderService.placeOrder method builds the order id as a key and the order details as a value before calling send on the orders topic.

![OrderService.placeOrder building an order id as the key and order details as the value then calling kafkaTemplate.send on orders with the key and the value](../images/kafka-a-to-z-sending-messages-m13/1789801940835-504147717.png)

*This exact call is the same one KafkaTemplate's own topic already walked through in Module 12. This topic goes further into the mechanics behind that single line.*

---

## 11. Sending As Part Of A Larger Business Operation

A real world send call rarely stands alone. It usually happens right after a database write or right before triggering a downstream notification as part of one larger business operation.

Deciding whether that surrounding operation should wait for the send to succeed or simply fire and move on is a design choice every team eventually has to make explicitly.

---

## 12. Sending In A Loop

Sending multiple records in a tight loop works fine since KafkaTemplate batches records internally through the linger.ms and batch.size settings Producer configuration already covers.

> 💡 **Think**
> 
> A loop sends one thousand records one after another without ever calling get on any of the returned futures. Does this block the loop while waiting for each broker acknowledgement.

No. Each send returns immediately so the loop runs at full speed while every record gets batched and sent in the background without the loop ever pausing to wait.

---

## 13. Sending With A Timeout In Mind

A send call that never gets an acknowledgement eventually times out based on delivery.timeout.ms rather than waiting forever. This matches the exact timeout behavior Producer retries already established for the plain client.

A caller blocking with get can also pass an explicit timeout duration of its own. This is useful when a slower fallback path needs to kick in after a fixed wait.

---

## 14. Verifying A Send In A Local Environment

A local Kafka broker running through Docker or a similar tool lets a developer send a real record and inspect it immediately using a command line consumer tool.

This quick manual verification loop is often the fastest way to confirm a new send call actually produces the exact shape of record a team expects before writing any automated test.

---

## 15. Sending From A REST Controller

A REST endpoint accepting an order request commonly calls straight into a service method that then calls send and keeps the controller itself free of any Kafka specific code.

Returning a response to the HTTP caller before the send's future actually completes is a common and reasonable choice since the caller usually only cares that the request was accepted and not that Kafka has fully acknowledged it yet.

---

## 16. Sending Multiple Related Records Together

A single business event sometimes needs more than one record sent such as an order placed event and a separate inventory reserved event and each one gets its own independent send call.

Kafka itself offers no built in way to send several records as one atomic unit outside of a full transaction which later Modules on exactly once semantics cover in depth.

---

## 17. Common Mistakes When Sending Messages

Assuming a send call is synchronous by default is a common mistake for anyone coming from a simpler messaging library. Without an explicit blocking call every send happens in the background.

Forgetting a key entirely when ordering actually matters for that data is another common mistake that only surfaces once records start arriving out of order in production.

Sending a raw unserialized object without checking that a matching serializer is actually configured leads to a runtime failure the moment the first real send attempt happens.

---

## 18. Where Sending Fits In The Bigger Producer Picture

Sending is only the final step of a larger producer story that started back in Module 6 with the plain client and continued through Module 12's Spring wiring.

Every deep dive left in Module 13 from JSON encoding to headers to custom objects attaches one more layer on top of this exact same send call rather than replacing it with something new.

---

## 19. A Quick Recap

Sending messages walks through the exact four steps every KafkaTemplate call goes through underneath from building a value to receiving an offset back. The right level of detail depends entirely on what the situation actually needs whether that is a plain value or a key plus value or a full ProducerRecord.

Sending JSON comes up next and focuses specifically on how a structured object like the order event actually gets turned into bytes before this same send call ever runs.

---

## 20. Common Questions

#### 1. Does Sending A Message Block The Calling Thread By Default

No. A send call returns a CompletableFuture immediately and the actual network work happens in the background unless the caller explicitly blocks on that future.

#### 2. Can A Send Call Be Retried Automatically

Yes through the retries property Producer configuration already covers. That retry behavior is entirely automatic and needs no extra code in the send call itself.

#### 3. What Is The Smallest Possible Send Call

kafkaTemplate.send with just a topic name and a value. Everything else including the key and any headers is optional.

#### 4. Does Every Send Get Its Own Network Connection

No. Every send through a given KafkaTemplate reuses the same shared Producer connection ProducerFactory already built rather than opening a fresh connection each time.

#### 5. Is There A Limit To How Large A Single Message Can Be

Yes the broker enforces a configurable maximum message size and a send exceeding that limit fails with an error rather than silently truncating the record.

#### 6. Can A Team Send To A Topic It Does Not Yet Know The Full Name Of At Compile Time

Yes since the topic name is just a plain string argument. A dynamically built topic name works fine as long as the resulting string matches an actual topic on the broker.

---

Sending messages sets the foundation for the rest of Module 13. Every later topic builds on this exact same underlying send call with one more layer of detail added at a time.

