# Producer configuration

*Kafka A to Z › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-12-spring-boot-kafka/kafka-a-to-z-producer-configuration-m12

Producer configuration in Spring Kafka is the full set of spring.kafka.producer properties an application sets to control exactly how its Spring managed producer behaves. What does this actually cover. Every producer setting Module 10 already explained in depth now gets expressed through the exact Spring property prefix pattern Kafka configuration already introduced.

Kafka configuration ended by pointing here directly and named this topic as covering producer settings in much finer detail than its own introductory pass.

This is the fourth topic in Module 12. KafkaTemplate comes right after this one and builds directly on top of the producer configured here.

---

## 1. Why Spring Adds A Property Layer At All

A plain Kafka client reads its settings from a raw Properties object keyed by string constants scattered across the client library. Spring Kafka instead wraps that same setup in named typed properties a developer can autocomplete inside an IDE.

Spring Boot also handles converting a friendly value like all into whatever internal representation the underlying client expects. This removes a small class of typo driven bugs entirely.

---

## 2. The Full Set Of Producer Properties

spring.kafka.producer groups every producer setting under one shared prefix and covers serialization and reliability and performance settings together in one place.

![spring.kafka.producer grouping key-serializer and value-serializer together with acks and retries and batch-size and buffer-memory](../images/kafka-a-to-z-producer-configuration-m12/1789756809287-962412707.png)

*Every one of these properties maps directly onto a Kafka client setting Module 10 already covered individually including key-serializer and value-serializer and acks and retries and batch-size and buffer-memory.*

A team already comfortable with Module 10's own deep dives on acks and retries and the linger.ms plus batch.size plus buffer.memory trio finds nothing conceptually new here. Only a new property naming convention.

spring.kafka.producer.client-id also exists here mapping directly onto the plain client-id setting. This is useful for identifying a specific producer instance in broker side logs and metrics.

---

## 3. Where These Properties Typically Live

A Spring Boot application typically sets these properties in application.yml or application.properties right alongside every other application level setting.

spring.kafka.producer.bootstrap-servers is usually the very first one a new project sets since nothing else works without a broker address to connect to.

spring.kafka.producer.key-serializer and spring.kafka.producer.value-serializer follow right after since a producer cannot send anything without knowing how to turn a key and a value into bytes.

---

## 4. How These Properties Become A Real Producer

Spring Boot reads every spring.kafka.producer property at startup and uses it to build an auto configured ProducerFactory bean.

![spring.kafka.producer properties feeding into an auto configured ProducerFactory bean which builds the underlying plain Kafka Producer instance](../images/kafka-a-to-z-producer-configuration-m12/1789756809667-629712289.png)

*This ProducerFactory is the exact bean ProducerFactory's own dedicated topic later in this Module explores in much more detail. It covers how the same bean can also be built entirely by hand.*

> 💡 **Think**
> 
> An application sets spring.kafka.producer.acks to all but never touches spring.kafka.producer.retries directly. What value does retries end up with.

Whatever Spring Boot's own default for retries happens to be. Setting one property never affects any other. This is exactly the same independent property behavior Kafka configuration already established for every setting.

A team wanting every property visible in one place rather than relying on scattered defaults can simply list every relevant spring.kafka.producer property explicitly even ones that would otherwise inherit a default value.

---

## 5. Overriding The Auto Configured Bean With Code

A team needing logic a plain properties file cannot express can define its own ProducerFactory bean in code. That bean takes priority over Spring Boot's own automatic configuration.

![A properties file value checked against whether a custom ProducerFactory bean is defined in code with the code defined bean winning if present and the Spring Boot auto configured bean applying if not](../images/kafka-a-to-z-producer-configuration-m12/1789756809758-940465767.png)

*That override mechanism follows standard Spring dependency injection rules. A bean explicitly defined in code always takes priority over Spring Boot's own automatically generated equivalent.*

A custom bean like this is the natural place to wire in a version byte aware OrderSerializer the way Custom serializer's own topic described if that logic needs more than a plain class name property can express.

---

## 6. From Producer Configuration To KafkaTemplate

The ProducerFactory built from these properties feeds directly into KafkaTemplate which is the actual object application code calls to send a record.

![spring.kafka.producer properties building a ProducerFactory which injects into a KafkaTemplate bean ready to send using this exact configuration](../images/kafka-a-to-z-producer-configuration-m12/1789756809879-199735568.png)

*Nothing about KafkaTemplate itself needs separate configuration for these settings. It simply inherits whatever the underlying ProducerFactory was already built with.*

KafkaTemplate's own dedicated topic comes right after this one and focuses entirely on the sending side. It treats this producer configuration as already settled and ready to use.

---

## 7. A Note On Sensible Defaults

Spring Boot ships reasonable defaults for almost every producer property so a small application often needs only bootstrap-servers and the two serializer properties to get a working producer.

A team scaling toward production traffic usually revisits acks and retries and the batching trio first since those defaults favor a quick start over strong durability or maximum throughput.

Reading through the full spring.kafka.producer property list once during initial setup helps a team decide deliberately which defaults to keep and which ones need an explicit override for their workload.

---

## 8. Configuring More Than One Producer

A single application can define multiple differently configured producers and each one gets its own dedicated KafkaTemplate bean built from its own ProducerFactory.

![One application having a default KafkaTemplate with acks all for orders and a second custom bean with acks one for low priority logs](../images/kafka-a-to-z-producer-configuration-m12/1789756809964-803103692.png)

*A team producing both critical order events and low priority logging events often makes exactly this choice and gives each its own acks setting appropriate to how much that data actually matters.*

Spring's own bean qualifier annotations let application code specify exactly which KafkaTemplate a given component should receive when more than one exists in the same application context.

---

## 9. Common Mistakes When Setting These Properties

A misspelled property name is silently ignored rather than rejected at startup. A team typing spring.kafka.producer.retry instead of spring.kafka.producer.retries ends up with the default retries value and no warning at all.

Setting a producer property under the wrong prefix is another common slip. spring.kafka.consumer.acks has no effect on the producer since acks only makes sense as a producer setting in the first place.

A value typed as a string where a number is expected such as batch-size usually fails fast at startup rather than silently falling back to a default. This is one of the few cases Spring Kafka actually validates strictly.

Mixing an environment variable override with a properties file value can also surprise a team. Spring's own property resolution order decides which one actually wins and it rarely matches a quick guess.

---

## 10. Externalizing These Properties Per Environment

A local development environment often points spring.kafka.producer at a single broker running on localhost while a production environment points the exact same property at a full multi broker cluster address.

Spring profiles let a team keep one properties file per environment and Spring Boot automatically picks the active one at startup based on the running profile name.

A secrets manager or environment variable often supplies the actual broker address in production rather than a plain text properties file checked into source control. Spring Kafka does not care which source the value came from as long as the final resolved property is correct.

> 💡 **Think**
> 
> A team has three environments and wants each one talking to a different Kafka cluster without changing any code. What is the simplest way to achieve this with these properties.

One properties file per environment profile each setting spring.kafka.producer.bootstrap-servers to that environment's own broker address. Everything else about the producer configuration can stay identical across every environment.

---

## 11. Producer Configuration And Observability

Every property covered here also shapes what shows up in broker side and client side metrics. A low acks setting for example naturally produces faster send latency metrics at the cost of weaker durability guarantees.

Micrometer integration in Spring Boot automatically exposes producer metrics built from this exact configuration without any extra setup beyond the standard actuator dependency.

A team debugging unexpectedly slow sends often starts by checking whether linger.ms or batch.size was set far more aggressively than the workload actually needs. The metrics dashboard usually points straight back to one of these properties.

---

## 12. Testing Producer Configuration

The embedded broker testing support Spring Kafka introduction described lets a test build a real KafkaTemplate against these exact properties. It confirms the full producer configuration actually works before any real deployment.

A test asserting on the resolved acks or retries value directly catches a property typo well before checking only whether a send call succeeds. This is the same class of build failure Kafka configuration already warned about.

---

## 13. A Realistic Order Event Example

Picking the order event example back up a Spring Boot service producing order events sets spring.kafka.producer.value-serializer to OrderSerializer and spring.kafka.producer.acks to all.

This exact combination matches the durability guarantee Module 9's data durability topic already described. It requires every in sync replica to confirm a write before the producer considers it successful.

A separate low priority logging producer in the same service might instead set acks to one. This accepts the lighter durability guarantee Module 9 also covered for less critical data.

---

## 14. Producer Configuration Versus Consumer Configuration

spring.kafka.producer and spring.kafka.consumer live as two separate property groups under the shared spring.kafka prefix and neither one affects the other.

Consumer configuration right after this one covers the exact same pattern applied to the consumer side including group-id and auto-offset-reset and the other consumer specific properties Module 10 already explored.

An application acting as both a producer and a consumer for different topics sets both property groups side by side in the same properties file with zero overlap between the two.

---

Some teams keep producer and consumer properties in entirely separate files loaded through Spring profiles just to keep the two concerns visually separated even though nothing technically requires this split.

---

## 15. A Quick Recap

Producer configuration in Spring Kafka maps every Module 10 producer setting onto a spring.kafka.producer property. It automatically builds a ProducerFactory and feeds it into KafkaTemplate. Code based overrides and multiple producer beans are both fully supported when a plain properties file is not enough.

KafkaTemplate comes up next and covers exactly how application code actually uses this configured producer to send real records.

---

## 16. Common Questions

#### 1. Does Every Property This Topic Covers Apply Equally To Every Producer In An Application

Only the default auto configured one. A custom ProducerFactory bean defined separately for a second producer needs its own explicit configuration rather than inheriting these same properties automatically.

#### 2. Can A Producer Configuration Property Be Changed At Runtime Without Restarting

No. These properties get read once at startup to build the ProducerFactory bean. This matches exactly the restart requirement Kafka configuration already described for any Spring Kafka property change.

#### 3. Does Spring Kafka Validate These Properties Before Using Them

Only loosely. An invalid value for a known property such as a non numeric batch-size typically fails at startup. An unrecognized property name is simply ignored rather than raising an error.

#### 4. Is There A Way To Confirm Which Serializer A Running Producer Actually Ended Up Using

Yes. Spring Boot's actuator endpoints mentioned in Kafka configuration's own coverage can expose the resolved producer configuration a running application actually built its ProducerFactory with.

#### 5. What Happens If Both A Properties File And A Custom ProducerFactory Bean Set The Same Property

The custom bean wins completely. Once a team defines its own ProducerFactory in code Spring Boot stops applying its own auto configuration for that bean entirely rather than merging the two sources.

#### 6. Does Changing acks From All To One Require Any Other Property To Change As Well

No other property needs to change. acks stands alone as an independent setting exactly like every other property in this group and Kafka configuration already established that independence for the whole set.

#### 7. Can A Team Configure A Producer Without Spring Boot Auto Configuration At All

Yes. A fully manual ProducerFactory and KafkaTemplate pair built entirely in code works without relying on any spring.kafka.producer property at all though most teams find the properties approach far simpler.

---

Producer configuration turns every setting Module 10 already explained into a small set of Spring properties. KafkaTemplate is the natural next stop since it is the object that actually uses this configuration to send a record.

