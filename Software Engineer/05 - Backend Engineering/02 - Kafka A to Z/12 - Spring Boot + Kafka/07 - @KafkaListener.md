# @KafkaListener

*Kafka A to Z › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-12-spring-boot-kafka/kafka-a-to-z-kafkalistener

@KafkaListener is the annotation Spring Kafka gives application code for actually receiving a record. What does it do underneath. It marks a plain method as a message handler and Spring wires up everything needed to call that method whenever a new record arrives.

Spring Kafka introduction named @KafkaListener as the piece covering the consuming side back at the very start of this Module. KafkaTemplate just covered the sending side and this topic covers the exact mirror image.

This is the seventh topic in Module 12. ConsumerFactory comes right after this one and goes one layer deeper into the wiring @KafkaListener relies on without needing to know about directly.

---

## 1. The Basic Annotation Shape

A method annotated with @KafkaListener needs at minimum a topics attribute naming which topic to read from and a groupId attribute naming which consumer group it belongs to.

![at KafkaListener method with three attributes shown: topics naming the source topic and groupId naming the consumer group and containerFactory naming which wiring to use](../images/kafka-a-to-z-kafkalistener/1789801005261-148682786.png)

*topics and groupId map directly onto the same concepts Module 8's consumer groups topic already explained. containerFactory is optional and defaults to whatever Consumer configuration already built automatically.*

A team consuming order events writes something as short as one annotation line plus one method signature and Spring handles subscribing and polling and dispatching entirely on its own.

---

## 2. How A Record Actually Reaches The Method

Behind the scenes a listener container keeps polling the broker in a background thread and invokes the annotated method once for every record it receives.

![A listener container polling the broker for a batch of records then invoking the at KafkaListener method once per record before the offset gets committed](../images/kafka-a-to-z-kafkalistener/1789801005666-109014124.png)

*This background polling loop is exactly the same poll loop the plain Kafka client Spring Kafka introduction described already runs. @KafkaListener simply hides that loop behind a method call.*

Once the method returns normally the container commits the offset for that record. This matches the enable.auto.commit behavior Module 10 already explained unless manual acknowledgment is configured instead.

---

## 3. Method Signature Options

A listener method can declare just the value type as its only parameter for the simplest case where headers and metadata do not matter.

![Three method signature shapes: value only and a full ConsumerRecord parameter giving access to partition and offset and headers and a value plus Acknowledgment parameter for manual commit control](../images/kafka-a-to-z-kafkalistener/1789801005799-777942297.png)

*A ConsumerRecord parameter gives full access to the partition and offset and headers and timestamp alongside the value. An Acknowledgment parameter lets the method decide exactly when to commit rather than relying on the container's default timing.*

A team needing the assigned partition for logging typically reaches for the ConsumerRecord shaped signature rather than the plain value only version.

---

## 4. Manual Acknowledgment

Setting spring.kafka.listener.ack-mode to manual switches from automatic commit timing to a mode where the listener method itself calls acknowledgment.acknowledge to commit.

> 💡 **Think**
> 
> A listener method receives an Acknowledgment parameter but the method throws an exception before ever calling acknowledge on it. Does the offset get committed anyway.

No. Manual acknowledgment mode only commits when acknowledge is actually called. A thrown exception before that call leaves the offset uncommitted so the same record gets redelivered on the next poll.

---

## 5. Handling Errors Inside A Listener Method

A listener method that throws an exception triggers Spring Kafka's configured error handling behavior rather than crashing the whole application.

![A listener method throwing an exception then branching on whether an error handler is configured with a configured handler deciding to retry or skip or send to a dead letter topic and no handler falling back to a default logged behavior](../images/kafka-a-to-z-kafkalistener/1789801005892-631650745.png)

*Without any custom configuration Spring Kafka logs the exception and moves on to the next record by default. A custom error handler can instead retry a fixed number of times or route the failed record to a dead letter topic.*

Module 15's dedicated Error Handling module goes much deeper into ErrorHandler and CommonErrorHandler and retry and backoff strategies than this topic needs to cover.

---

## 6. Reading The Message Key Inside A Listener

A @Header annotated parameter bound to KafkaHeaders.RECEIVED_KEY gives a listener method direct access to the record key without needing the full ConsumerRecord parameter.

---

## 7. Listening To Multiple Topics At Once

The topics attribute accepts an array rather than just a single string so one method can handle records arriving from more than one topic.

A team building a generic audit logger sometimes listens across several topics this way rather than writing a separate method for each one.

---

## 8. Selecting Which ConsumerFactory To Use

The containerFactory attribute names a specific ConcurrentKafkaListenerContainerFactory bean when an application defines more than one. This exactly matches the multiple consumer group scenario Consumer configuration already described.

Leaving containerFactory unset falls back to the single default factory Spring Boot auto configures from spring.kafka.consumer properties.

---

## 9. Listener Concurrency

A concurrency attribute controls how many threads process records for a given listener in parallel up to the number of partitions the source topic actually has.

Module 14's dedicated Listener concurrency topic covers this setting in much more depth including how it interacts with partition assignment and ordering guarantees.

---

## 10. Testing A Listener Method

The embedded broker testing support Spring Kafka introduction described lets a test publish a record and then verify the annotated method actually received and processed it correctly.

A team can also call the listener method directly in a narrower unit test bypassing Kafka entirely when only the method's own business logic needs verification.

---

## 11. A Realistic Order Event Example

Picking the order event example back up a handleOrderEvent method is annotated with topics orders and groupId order-processing-service and receives the deserialized Order value.

![The orders topic feeding an at KafkaListener annotated with topics orders and groupId order-processing-service into a handleOrderEvent method where OrderDeserializer builds the Order object before it gets processed and saved](../images/kafka-a-to-z-kafkalistener/1789801005967-529186831.png)

*OrderDeserializer is the exact class Custom deserializer built and it runs automatically before the method body even starts since it was already wired in through Consumer configuration's value-deserializer property.*

handleOrderEvent then saves the order to a database and logs the order id. This closes the loop KafkaTemplate opened on the producing side of this same running example.

---

## 12. Class Level Versus Method Level Placement

@KafkaListener normally sits directly on a method but Spring also supports a class level variant combined with @KafkaHandler for routing different payload types to different methods within the same class.

Most teams stick with the simpler method level style covered throughout this topic and reach for the class level variant only when one topic genuinely carries several distinct message shapes.

---

## 13. Listener Startup And Shutdown

A listener container starts automatically when the application context starts and stops cleanly when the application shuts down. It closes its underlying consumer connection without losing any in flight offset commits.

A team can also disable auto startup for a specific listener and start it manually later. This is useful for a feature flag controlled consumer that should not run until explicitly enabled.

---

## 14. Conditional Listening With Properties

The topics attribute accepts a property placeholder like the dollar sign brace syntax so the actual topic name can come from application.properties rather than being hardcoded in the annotation.

This matters most for the environment specific setup Kafka configuration already described where a staging topic name differs from the production one but the listener code itself stays unchanged.

---

## 15. @KafkaListener And Batch Consumption

Setting the listener to batch mode changes the method parameter from a single value to a list of records and lets one invocation process an entire poll batch at once.

> 💡 **Think**
> 
> A batch mode listener processes ten records in one call but the ninth one fails halfway through. What happens to the first eight already processed.

Nothing gets automatically rolled back. Batch consumption is Module 14's dedicated topic and covers exactly this partial failure scenario along with the recovery strategies available for it.

---

## 16. Combining @KafkaListener With Other Spring Features

A listener method can inject any other Spring managed bean the same way any other component does and can call a repository or another service directly inside the handler.

@Transactional can also wrap a listener method so a database write and the Kafka offset commit succeed or fail together. Many order processing services rely on this pattern for consistency.

---

## 17. Common Mistakes With @KafkaListener

Forgetting groupId is a common mistake for a new team member coming from the plain client where a group id sometimes gets set through a shared properties file instead.

Doing slow blocking work directly inside a listener method such as a synchronous call to a third party service can stall the whole poll loop and trigger a rebalance if it exceeds the session timeout.

Assuming automatic retry happens by default is another common mistake. Without an explicitly configured error handler a failed record is simply logged and skipped rather than retried.

---

## 18. Where @KafkaListener Fits In The Bigger Picture

Every earlier topic in this Module built toward this exact point. The dependency made the annotation available and the configuration and consumer properties shaped how a listener actually behaves once records start arriving.

ConsumerFactory and ProducerFactory close out the rest of this Module by covering the underlying wiring both @KafkaListener and KafkaTemplate quietly rely on without exposing it directly.

---

## 19. A Quick Recap

@KafkaListener turns a plain method into a Kafka consumer by handling the poll loop and deserialization and offset commit automatically. Method signature choice controls how much detail the method actually sees and error handling decides what happens when the method itself fails.

ConsumerFactory comes up next and covers exactly how the ConcurrentKafkaListenerContainerFactory powering every @KafkaListener method actually gets built underneath.

---

## 20. Common Questions

#### 1. Can One Method Have More Than One at KafkaListener Annotation

Yes through the newer at KafkaListeners wrapper annotation which groups several at KafkaListener declarations onto a single method though most teams find one annotation per method simpler to follow.

#### 2. Does at KafkaListener Block The Main Application Thread

No. Each listener runs on its own background thread managed by the listener container so the rest of the application keeps running normally.

#### 3. Can A Listener Method Return A Value

Yes when combined with at SendTo which forwards the returned value straight to another topic. This is a pattern useful for simple request reply style pipelines.

#### 4. What Happens If Two Methods Are Both Annotated With The Same groupId And Topic

Both join the same consumer group and Kafka's own partition assignment protocol splits the topic's partitions between them exactly as Module 8 already described for ordinary consumer scaling.

#### 5. Is at KafkaListener Required To Use Spring Kafka At All

No. A team can still use a plain manually managed KafkaConsumer inside a Spring Boot application without this annotation though doing so gives up all the automatic wiring this topic just described.

#### 6. Does @KafkaListener Support Pausing And Resuming Consumption At Runtime

Yes through Spring's KafkaListenerEndpointRegistry which exposes methods to pause and resume a specific listener by id without restarting the whole application.

---

@KafkaListener closes out the two pieces application code directly touches in this Module. ConsumerFactory and ProducerFactory now cover the wiring underneath both KafkaTemplate and @KafkaListener.

