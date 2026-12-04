# ProducerFactory

*Kafka A to Z › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-12-spring-boot-kafka/kafka-a-to-z-producerfactory

ProducerFactory is the interface Spring Kafka uses to actually create a producer instance. What does it do underneath. Producer configuration builds one automatically from spring.kafka.producer properties and KafkaTemplate quietly depends on it for every single send.

Producer configuration already forward-pointed here directly and named this exact topic as the place to explore that auto built bean in more depth. This is that exploration.

This is the ninth and final topic in Module 12. It closes out the same two layer pattern ConsumerFactory already covered for the consuming side applied here to the producing side instead.

---

## 1. The ProducerFactory Interface Itself

ProducerFactory is a small interface with essentially one job. Its createProducer method returns a Kafka Producer instance ready to send records.

![ProducerFactory interface showing its createProducer method alongside DefaultKafkaProducerFactory as the standard implementation Spring Boot actually uses](../images/kafka-a-to-z-producerfactory/1789801635939-181337470.png)

*DefaultKafkaProducerFactory is the implementation Spring Boot reaches for automatically. A team almost never needs a different implementation unless it has a genuinely unusual connection pooling requirement.*

Every property Producer configuration already covered including acks and retries and both serializer classes ultimately gets handed to this factory as the configuration it should build a producer with.

---

## 2. How Spring Boot Builds This Bean Automatically

At startup Spring Boot reads every spring.kafka.producer property and constructs a DefaultKafkaProducerFactory bean from them without any code needing to be written.

![spring.kafka.producer properties building a DefaultKafkaProducerFactory at startup which injects one shared Producer instance into KafkaTemplate reused across threads](../images/kafka-a-to-z-producerfactory/1789801636338-655532951.png)

*KafkaTemplate.send borrows this exact shared Producer instance for every call rather than creating a new one each time. That reuse is what makes calling send cheap even under heavy load.*

> 💡 **Think**
> 
> An application has two separate KafkaTemplate beans built from two different ProducerFactory beans. Does one factory's Producer instance ever get shared with the other bean.

No. Each ProducerFactory manages its own independent Producer instance entirely separate from any other factory bean in the same application.

---

## 3. The Key Difference From ConsumerFactory

ConsumerFactory creates a fresh Consumer instance per listener container thread since a plain Kafka Consumer is not thread safe. ProducerFactory instead typically shares one single Producer instance across every calling thread.

![ProducerFactory building one shared Producer that is thread safe by design compared against ConsumerFactory building one Consumer per thread since a Consumer is not thread safe](../images/kafka-a-to-z-producerfactory/1789801636458-937797365.png)

*This asymmetry comes straight from the plain Kafka client itself. A Producer instance is explicitly designed to be called safely from many threads at once while a Consumer instance is not.*

This is exactly why KafkaTemplate never needed to worry about thread safety in its own topic. The safety guarantee already lives one layer below inside the shared Producer instance ProducerFactory hands it.

---

## 4. Where This Fits Compared To ConsumerFactory

ConsumerFactory already forward-pointed toward this exact symmetry. Both sides of Spring Kafka follow the same two layer pattern of properties feeding a factory feeding the object application code actually touches.

---

## 5. Serializer Wiring Two Different Ways

A ProducerFactory can be built with serializer class names as plain strings or with actual serializer instances passed directly in code. This mirrors the exact same choice ConsumerFactory already offered for deserializers.

![ProducerFactory constructor branching on serializer source with a class name property leading to an internally built instance and an instance passed in code leading to the exact shared instance being used directly](../images/kafka-a-to-z-producerfactory/1789801636535-547473056.png)

*Custom serializer's OrderSerializer works fine either way. Passing it as an already constructed instance only matters when that serializer itself needs constructor arguments a plain class name cannot express.*

---

## 6. Connection Level Tuning Beyond Plain Properties

A custom bean built in code is also the natural place to add connection level tuning such as a custom SSL context that has no dedicated spring.kafka.producer property of its own.

---

## 7. Writing A Custom ProducerFactory Bean

A team needing behavior a plain properties file cannot express such as connection pooling tuned for an unusually bursty workload can define its own ProducerFactory bean in code.

This follows the exact same override priority rule Producer configuration already described. A bean defined in code always wins completely over the automatically generated equivalent.

---

## 8. Closing The Full Picture

ProducerFactory feeds KafkaTemplate on the sending side and ConsumerFactory feeds @KafkaListener on the receiving side. Together they form the complete wiring Spring Kafka introduction promised back at the very start of this Module.

![ProducerFactory feeding KafkaTemplate which sends to the orders topic and ConsumerFactory feeding an at KafkaListener that reads from the same orders topic](../images/kafka-a-to-z-producerfactory/1789801636615-814818701.png)

*Every topic in Module 12 from the dependency through the two configuration topics through KafkaTemplate and at KafkaListener finally converges here into one complete send-and-receive picture.*

---

## 9. Testing With A Custom ProducerFactory

A test needing precise control over producer behavior such as forcing synchronous sends for deterministic assertions can build a ProducerFactory by hand just for that test.

The embedded broker testing support Spring Kafka introduction described works identically whether the underlying ProducerFactory is the default auto configured one or a hand built test specific one.

---

## 10. A Realistic Order Event Example

Picking the order event example back up the order-processing-service relies entirely on the default auto configured ProducerFactory built from its spring.kafka.producer properties.

OrderSerializer runs through whichever wiring path that factory was built with. The single shared Producer instance it manages is exactly what every OrderService.placeOrder call actually sends through underneath KafkaTemplate.

---

## 11. Why This Layer Exists At All

A team could in theory build a plain Kafka Producer object directly inside every service without any factory at all. ProducerFactory exists to avoid repeating that construction logic in dozens of places.

Centralizing producer creation behind one factory also makes it trivial to swap every producer's configuration at once by changing a single bean rather than hunting down scattered construction code.

---

## 12. Producer Reuse And Resource Limits

A plain Kafka Producer holds its own connection pool and internal buffer memory. Creating a fresh one for every send call would exhaust connections and memory quickly under real traffic.

ProducerFactory's shared instance model is exactly what avoids this problem. One producer connection and one buffer serve an entire application no matter how many threads call KafkaTemplate.send concurrently.

---

## 13. Interceptors And ProducerFactory

A ProducerFactory can also be configured with producer interceptors that run just before a record actually leaves the application useful for cross cutting concerns like metrics or logging every outgoing record uniformly.

An interceptor added this way applies to every send made through the factory automatically without needing to modify KafkaTemplate or any calling code.

---

## 14. ProducerFactory In A Testing Pyramid

A narrow unit test rarely touches ProducerFactory directly and instead mocks KafkaTemplate entirely to check whether send was called with the right arguments.

An integration test using the embedded broker exercises the real ProducerFactory end to end confirming the whole chain from application code to broker actually works together.

> 💡 **Think**
> 
> A team wants to verify a custom ProducerFactory correctly sets acks to all without spinning up a real broker at all. What is the simplest way to check this.

Inspect the factory's own configuration properties directly in a plain unit test. Reading back what acks was actually set to needs no broker connection at all.

---

## 15. Comparing ProducerFactory Across Environments

A staging environment's ProducerFactory often points at a smaller broker cluster while production points at a much larger one yet both share identical Java code since only the underlying properties differ per Spring profile.

This environment independence matches exactly why Kafka configuration recommended keeping broker addresses in profile specific files rather than hardcoding them anywhere near ProducerFactory itself.

---

## 16. A Note On Producer Instance Lifecycle

The shared Producer instance created by ProducerFactory stays alive for the entire lifetime of the application and gets closed cleanly when the application context shuts down.

Any buffered records still waiting to be sent at shutdown time get flushed as part of this cleanup so a graceful shutdown rarely loses a record that was already queued for sending.

---

## 17. A Small Naming Note

ProducerFactory as a class name can look intimidating next to the plain properties file most teams actually interact with day to day. Underneath it is a small and deliberately boring piece of plumbing doing one narrow job well.

---

## 18. Common Mistakes With ProducerFactory

Assuming a fresh Producer connection gets created for every single send call is a common misunderstanding. In reality one shared instance handles every send for the lifetime of the application.

Building a brand new ProducerFactory instance inside a frequently called method rather than defining it once as a Spring bean wastes resources exactly the same way ConsumerFactory already warned against for its own case.

---

## 19. A Quick Recap

ProducerFactory is the interface behind every send KafkaTemplate ever makes. Spring Boot builds a DefaultKafkaProducerFactory automatically from spring.kafka.producer properties and shares one thread safe Producer instance across every caller. A team can always override that default with a hand built bean when a plain properties file falls short.

This closes Module 12. Spring Kafka introduction opened with four pieces to cover and dependency and configuration and KafkaTemplate and @KafkaListener and their two underlying factories have now all been fully explained.

---

## 20. Common Questions

#### 1. Is ProducerFactory The Same Thing As A Producer

No. ProducerFactory only builds and holds a Producer instance. It never calls send itself since that job belongs entirely to KafkaTemplate.

#### 2. Can Two Different KafkaTemplate Beans Share One ProducerFactory

Yes if both are built from the exact same ProducerFactory bean though most teams configuring multiple KafkaTemplate beans give each its own separate factory instead for clearer isolation.

#### 3. Does Changing A ProducerFactory Bean Affect Sends Already In Flight

No. A send already dispatched keeps running against whatever Producer instance was active when it was called until the application restarts and rebuilds the factory.

#### 4. Is DefaultKafkaProducerFactory Thread Safe

Yes. Its shared Producer instance is explicitly designed for concurrent use which is exactly why KafkaTemplate itself needs no extra synchronization.

#### 5. Does ProducerFactory Handle Retrying A Failed Send

No that retry logic lives inside the plain Kafka client's own retries setting Producer configuration already covered. ProducerFactory only handles building the Producer instance itself.

#### 6. Can A Team Skip ProducerFactory Entirely And Wire A Producer By Hand

Yes though it means giving up Spring Kafka's automatic wiring and managing a raw KafkaProducer directly the same way a plain Kafka client application already does without Spring involved at all.

#### 7. Does A Larger concurrency Setting On at KafkaListener Also Increase The Number Of Producer Instances

No. Listener concurrency only affects ConsumerFactory's per-thread Consumer creation and has no effect at all on the single shared Producer instance ProducerFactory manages.

---

Module 12 is now complete. Every piece from the dependency through both configuration layers through KafkaTemplate and @KafkaListener and their two underlying factories has been fully covered end to end.

