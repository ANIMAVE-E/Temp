# KafkaTemplate

*Kafka A to Z › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-12-spring-boot-kafka/kafka-a-to-z-kafkatemplate

KafkaTemplate is the object Spring Kafka gives application code for actually sending a record. What does it do underneath. It wraps the ProducerFactory Producer configuration already built and exposes a small set of send methods on top of it.

Spring Kafka introduction named KafkaTemplate as the piece covering the producing side back at the very start of this Module. Everything since then existed to get a working KafkaTemplate ready to use including the dependency and the configuration and the producer properties.

This is the sixth topic in Module 12. @KafkaListener comes right after this one and mirrors everything covered here for the receiving side instead of the sending side.

---

## 1. The send Method Family

KafkaTemplate offers several overloaded send methods rather than just one. Each one accepts a different combination of arguments depending on how much control a caller actually needs.

![KafkaTemplate.send overloaded across topic plus value and topic plus key plus value and topic plus partition plus key plus value and a full ProducerRecord](../images/kafka-a-to-z-kafkatemplate/1789800727084-466787876.png)

*The simplest overload takes only a topic name and a value. The most detailed overload takes a full ProducerRecord object letting a caller set headers and an explicit partition and a timestamp all at once.*

A team producing order events typically reaches for the topic plus key plus value overload since the order id makes a natural partition key and needs no other detail.

---

## 2. What send Actually Returns

Every send method returns a CompletableFuture rather than blocking the caller until the broker replies. This lets application code keep running while the actual network round trip happens in the background.

> 💡 **Think**
> 
> A method calls kafkaTemplate.send and immediately moves on to the next line without checking the return value at all. Does the record still get sent.

Yes. The send still happens in the background regardless of whether the caller inspects the returned future. Ignoring the future only means the caller never learns whether that send actually succeeded or failed.

---

## 3. Handling The Result Asynchronously

The recommended pattern attaches a callback to the returned future rather than blocking on it. whenComplete or the separate success and failure handlers both work for this.

![Application code calling send and immediately getting a CompletableFuture back while KafkaTemplate sends the record to the broker and the callback fires once an acknowledgement or error arrives](../images/kafka-a-to-z-kafkatemplate/1789800727491-950098738.png)

*The caller never blocks waiting for the broker. Once the broker responds the callback fires with either the record metadata on success or an exception on failure.*

This asynchronous style matches exactly how the plain Kafka client Spring Kafka introduction described already behaves underneath. KafkaTemplate simply gives that same behavior a friendlier CompletableFuture based interface.

---

## 4. Blocking For A Synchronous Send

A caller needing to know the outcome before continuing can call get on the returned future. This blocks the current thread until the broker actually replies.

![A branch showing template.send returning a future then a decision of whether to call get on it with yes leading to a blocking wait and no leading to attaching a callback instead](../images/kafka-a-to-z-kafkatemplate/1789800727620-574023138.png)

*Calling get trades the async advantage for a simpler linear flow. A batch job processing records one at a time sequentially sometimes prefers this simplicity over managing callbacks.*

A high throughput web request handler almost never wants this blocking behavior since it ties up a request thread for the full round trip time to the broker.

---

## 5. Success And Failure Callbacks

Attaching separate onSuccess and onFailure handlers keeps the two outcomes cleanly apart rather than checking a single result object for which case actually happened.

![A future completing and branching into an onSuccess handler with record metadata available and an onFailure handler with an exception available that can log or retry or route to a dead letter topic](../images/kafka-a-to-z-kafkatemplate/1789800727704-551184288.png)

*onSuccess typically logs the assigned partition and offset for traceability. onFailure typically logs the exception and may retry or forward the failed record to a dead letter topic for later inspection.*

A team building an alerting pipeline usually wires onFailure straight into whatever monitoring system already tracks other application errors rather than inventing a separate failure channel just for Kafka sends.

---

## 6. KafkaTemplate And The Underlying ProducerFactory

KafkaTemplate does not build its own producer connection. It simply borrows one from the ProducerFactory bean Producer configuration already built from spring.kafka.producer properties.

Changing an acks or retries value in Producer configuration changes how every send through KafkaTemplate actually behaves without a single line of KafkaTemplate specific code needing to change.

ProducerFactory's own dedicated topic later in this Module explores exactly how that underlying producer instance gets created and shared. It goes one layer deeper than KafkaTemplate itself needs to know about.

---

## 7. Working With The Returned Record Metadata

A successful send returns a SendResult object carrying the actual partition and offset the broker assigned to that record.

Logging this metadata alongside a business identifier like an order id gives a support team an exact place to look up a specific message later without scanning through an entire topic.

---

## 8. Sending To A Specific Partition

The ProducerRecord based overload lets a caller name an exact partition number rather than letting the key based partitioning strategy decide automatically.

This is rarely needed for ordinary application code. A team usually reaches for it only when a very specific partition placement strategy matters more than the default key hashing behavior.

---

## 9. Adding Headers To A Record

A ProducerRecord accepts a list of headers alongside the key and value. A correlation id or a trace id are common examples teams attach this way for cross service tracing.

KafkaTemplate passes these headers straight through to the underlying producer without modifying them. Any header naming convention an application already uses elsewhere works here unchanged.

---

## 10. Testing Code That Uses KafkaTemplate

The embedded broker testing support Spring Kafka introduction described lets a test send through a real KafkaTemplate and then consume the same record back out to verify it arrived correctly.

A team can also mock KafkaTemplate entirely in a narrower unit test that only checks whether send was called with the expected arguments without spinning up any broker at all.

---

## 11. A Realistic Order Event Example

Picking the order event example back up an OrderService builds an order id as the key and a nested order value containing items and a shipping address then calls kafkaTemplate.send with the orders topic.

![OrderService.placeOrder building an order id key and order value then calling kafkaTemplate.send on the orders topic with onSuccess logging the order id and onFailure logging and alerting](../images/kafka-a-to-z-kafkatemplate/1789800727783-968601216.png)

*onSuccess logs the order id alongside the assigned partition and offset for later lookup. onFailure logs the failure and raises an alert so the team notices a lost order event quickly.*

This exact pattern where the key stays a plain string and the value stays a nested JSON object has run through every Module 11 topic and now finally reaches the actual line of code that sends it.

---

## 12. Using KafkaTemplate Outside A Service Class

A quick test or a small admin script can inject KafkaTemplate the same way any other Spring bean gets injected. Nothing about it requires a full service layer around it.

A team building a one off migration tool that needs to replay old records into a new topic often wires up KafkaTemplate exactly this way rather than writing a plain producer by hand.

---

## 13. KafkaTemplate And Message Ordering

Sending multiple records with the same key through KafkaTemplate lands them on the same partition and keeps their relative order intact. This matches the partitioning behavior Module 5 already established.

Calling send from multiple threads at once for the same key can still reorder records at the network level. A team needing strict ordering usually sends related records from a single thread.

> 💡 **Think**
> 
> Two threads both call kafkaTemplate.send for the same order id within a few milliseconds of each other. Is the arrival order at the broker guaranteed to match the call order.

No. Two separate threads racing to call send offer no ordering guarantee between themselves even though both records share the same key and land on the same partition.

---

## 14. Flushing Pending Records

KafkaTemplate exposes a flush method that forces any records still sitting in the underlying producer's buffer to be sent immediately rather than waiting for linger.ms to elapse.

A short lived script or a batch job often calls flush right before shutting down to make sure every queued record actually leaves before the process exits.

A long running web service rarely needs to call flush manually since linger.ms already keeps buffered records from waiting too long under normal traffic.

---

## 15. KafkaTemplate In A Multi Module Application

A large application often keeps one shared KafkaTemplate bean for common events and a handful of specialized ones for high volume or differently configured topics.

Keeping a clear naming convention for each qualifier avoids confusion later when a new team member has to figure out which KafkaTemplate bean a given service class is actually supposed to use.

---

## 16. Common Mistakes With KafkaTemplate

Blocking on get for every single send inside a tight loop is a common performance mistake. It turns what should be a fast batched send into a slow one record at a time round trip.

Forgetting to attach any callback at all is another common mistake. A failed send then disappears silently with no log line and no alert anywhere in the application.

Reusing a single hardcoded topic name string scattered across many call sites instead of a shared constant makes a future topic rename far riskier than it needs to be.

---

## 17. Where KafkaTemplate Fits In The Bigger Picture

Every earlier topic in this Module built toward this exact point. Spring Kafka introduction named it and the dependency made it available and the configuration and producer properties shaped how it behaves.

@KafkaListener and ConsumerFactory and ProducerFactory close out the rest of this Module by covering the receiving side and the underlying wiring both KafkaTemplate and @KafkaListener actually rely on.

---

## 18. A Quick Recap

KafkaTemplate wraps the ProducerFactory Producer configuration built and exposes several send overloads all returning a CompletableFuture. A caller can block on that future or attach success and failure callbacks depending on how much control the situation actually needs.

@KafkaListener comes up next and covers the mirror image of everything this topic just described this time for receiving a record rather than sending one.

---

## 19. Common Questions

#### 1. Is KafkaTemplate Thread Safe

Yes. A single KafkaTemplate bean can be safely shared and called concurrently from many threads across an application without any extra synchronization needed.

#### 2. Does KafkaTemplate Retry A Failed Send Automatically

Retry behavior comes entirely from the retries property Producer configuration already covers. KafkaTemplate itself adds no separate retry logic on top of whatever the underlying producer already does.

#### 3. Can One Application Have More Than One KafkaTemplate Bean

Yes. Producer configuration already covered configuring multiple producers and each one typically gets its own KafkaTemplate bean selected through a qualifier annotation.

#### 4. What Happens If send Is Called Before The Underlying Producer Finishes Connecting

The call still returns a future immediately. The actual send simply waits in the background until the connection is ready and the caller does not need to check connection status manually.

#### 5. Does KafkaTemplate Support Transactions

Yes through a transactional variant covered by later Modules on exactly once semantics. Ordinary non transactional sends work exactly as described in this topic without any extra setup.

#### 6. Can KafkaTemplate Send To A Topic That Does Not Exist Yet

Usually yes since most broker setups auto create a missing topic on first use. A production cluster often disables that auto creation and expects the topic to already exist through Topic configuration instead.

---

KafkaTemplate is the last piece application code directly calls on the producing side. @KafkaListener now takes over the story on the consuming side.

