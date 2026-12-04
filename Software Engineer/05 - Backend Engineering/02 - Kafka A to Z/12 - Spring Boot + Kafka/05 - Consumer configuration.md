# Consumer configuration

*Kafka A to Z › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-12-spring-boot-kafka/kafka-a-to-z-consumer-configuration-m12

Consumer configuration in Spring Kafka is the full set of spring.kafka.consumer properties an application sets to control exactly how its Spring managed consumer behaves. What does this actually cover. Every consumer setting Module 10 already explained in depth now gets expressed through the same Spring property prefix pattern Producer configuration just walked through for the sending side.

Kafka configuration already showed group-id and auto-offset-reset and enable-auto-commit as consumer properties in passing. This topic goes much deeper the exact same way Producer configuration deepened the producer side.

This is the fifth topic in Module 12. KafkaTemplate already covered the sending side and @KafkaListener comes right after this one to cover the receiving side this configuration actually powers.

---

## 1. Why Spring Adds A Property Layer Here Too

A plain Kafka client reads consumer settings from a raw Properties object exactly the same way it does for a producer. Spring Kafka wraps that same setup in named typed properties under spring.kafka.consumer.

Spring Boot converts a friendly value like earliest into whatever internal representation the underlying client expects. This removes the same class of typo driven bugs Producer configuration already described for the sending side.

---

## 2. Where These Properties Typically Live

A Spring Boot application sets these properties in the same application.yml or application.properties file right alongside the producer properties Producer configuration already covered.

spring.kafka.consumer.group-id is usually the first one a new project sets since a consumer without a group id cannot properly participate in partition assignment or offset tracking.

spring.kafka.consumer.key-deserializer and spring.kafka.consumer.value-deserializer follow right after since a consumer cannot read anything without knowing how to turn bytes back into a key and a value.

---

## 3. The Full Set Of Consumer Properties

spring.kafka.consumer groups every consumer setting under one shared prefix and covers deserialization and offset handling and polling behavior together in one place.

![spring.kafka.consumer grouping group-id and key-deserializer and value-deserializer together with auto-offset-reset and enable-auto-commit and max-poll-records](../images/kafka-a-to-z-consumer-configuration-m12/1789800572124-825698721.png)

*Every one of these properties maps directly onto a Kafka client setting Module 10 already covered individually including max.poll.records and enable.auto.commit and auto.offset.reset.*

A team already comfortable with Module 10's own deep dives on that consumer side trio finds nothing conceptually new here. Only a new property naming convention matching what Producer configuration already established.

spring.kafka.consumer.client-id also exists here mapping directly onto the plain client-id setting the same way it does on the producer side. This helps identify a specific consumer instance in broker side logs.

---

## 4. How These Properties Become A Real Consumer

Spring Boot reads every spring.kafka.consumer property at startup and uses it to build an auto configured ConsumerFactory bean.

![spring.kafka.consumer properties feeding into an auto configured ConsumerFactory bean which supplies consumer instances to KafkaListener](../images/kafka-a-to-z-consumer-configuration-m12/1789800572511-43417837.png)

*This ConsumerFactory is the exact bean ConsumerFactory's own dedicated topic later in this Module explores in much more detail. It covers how the same bean can also be built entirely by hand.*

> 💡 **Think**
> 
> An application sets spring.kafka.consumer.auto-offset-reset to earliest but never touches spring.kafka.consumer.max-poll-records directly. What value does max-poll-records end up with.

Whatever Spring Boot's own default for max-poll-records happens to be. Setting one property never affects any other here either. This matches the exact independent property behavior Producer configuration already established.

A team wanting every property visible in one place rather than relying on scattered defaults can simply list every relevant spring.kafka.consumer property explicitly even ones that would otherwise inherit a default value.

---

## 5. Overriding The Auto Configured Bean With Code

A team needing logic a plain properties file cannot express can define its own ConsumerFactory bean in code. That bean takes priority over Spring Boot's own automatic configuration.

![A properties file value checked against whether a custom ConsumerFactory bean is defined in code with the code defined bean winning if present and the Spring Boot auto configured bean applying if not](../images/kafka-a-to-z-consumer-configuration-m12/1789800572656-445442160.png)

*That override mechanism follows the exact same Spring dependency injection rule Producer configuration already described. A bean defined in code always wins over the automatically generated equivalent.*

A custom bean like this is the natural place to wire in a version byte aware OrderDeserializer the way Custom deserializer's own topic described if that logic needs more than a plain class name property can express.

---

## 6. From Consumer Configuration To @KafkaListener

The ConsumerFactory built from these properties feeds into a ConcurrentKafkaListenerContainerFactory which in turn powers every method annotated with @KafkaListener.

![spring.kafka.consumer properties building a ConsumerFactory feeding a ConcurrentKafkaListenerContainerFactory that powers an at KafkaListener method](../images/kafka-a-to-z-consumer-configuration-m12/1789800572741-686516981.png)

*Nothing about @KafkaListener itself needs separate configuration for these settings. It simply inherits whatever the underlying ConsumerFactory was already built with.*

@KafkaListener's own dedicated topic comes right after this one and focuses entirely on the receiving side. It treats this consumer configuration as already settled and ready to use.

---

## 7. Configuring More Than One Consumer Group

A single application can define multiple differently configured consumers and each one gets its own dedicated container factory built from its own ConsumerFactory.

![One application having a default consumer group order-service with auto-offset-reset earliest and a second group order-metrics with auto-offset-reset latest](../images/kafka-a-to-z-consumer-configuration-m12/1789800572821-713051607.png)

*A team running both a critical order processing consumer and a separate metrics consumer often makes exactly this choice and gives each its own auto-offset-reset setting appropriate to what that consumer actually needs.*

Spring's own bean qualifier annotations let a @KafkaListener method specify exactly which container factory it should use when more than one exists in the same application context.

---

## 8. Common Mistakes When Setting These Properties

A misspelled property name is silently ignored here too rather than rejected at startup. A team typing spring.kafka.consumer.group-ids instead of spring.kafka.consumer.group-id ends up with no group id set at all.

Setting a consumer property under the wrong prefix is another common slip. spring.kafka.producer.group-id has no effect on the consumer since group-id only makes sense as a consumer setting in the first place.

A value typed incorrectly where a number is expected such as max-poll-records usually fails fast at startup rather than silently falling back to a default. This matches the same strict validation Producer configuration already described.

Forgetting to set group-id entirely is a mistake unique to the consumer side. Without it Spring Kafka cannot properly track offsets or coordinate partition assignment across instances.

---

## 9. Externalizing These Properties Per Environment

A local development environment often points spring.kafka.consumer at a single broker running on localhost while a production environment points the exact same property at a full multi broker cluster address.

Spring profiles let a team keep one consumer properties file per environment exactly the same way Producer configuration already described for the sending side.

A secrets manager or environment variable often supplies the actual broker address in production rather than a plain text properties file checked into source control here as well.

> 💡 **Think**
> 
> A team has a staging environment and a production environment and wants staging consumers to always start from the earliest offset while production consumers only pick up new data. How should auto-offset-reset be set.

Set spring.kafka.consumer.auto-offset-reset to earliest in the staging profile and to latest in the production profile. Everything else about the consumer configuration can stay identical across both environments.

---

## 10. Consumer Configuration And Observability

Every property covered here also shapes what shows up in consumer lag metrics and rebalance event logs. A low max-poll-records setting for example naturally produces more frequent polling activity in the metrics dashboard.

Micrometer integration in Spring Boot automatically exposes consumer metrics built from this exact configuration without any extra setup beyond the standard actuator dependency.

A team debugging unexpectedly growing consumer lag often starts by checking whether max-poll-records or the poll interval was set far more conservatively than the workload actually needs.

---

## 11. Testing Consumer Configuration

The embedded broker testing support Spring Kafka introduction described lets a test build a real consumer against these exact properties. It confirms the full consumer configuration actually works before any real deployment.

A test asserting on the resolved auto-offset-reset or group-id value directly catches a property typo well before checking only whether a message gets consumed at all.

---

## 12. A Realistic Order Event Example

Picking the order event example back up a Spring Boot service consuming order events sets spring.kafka.consumer.value-deserializer to OrderDeserializer and spring.kafka.consumer.group-id to order-processing-service.

spring.kafka.consumer.auto-offset-reset is set to earliest for this consumer group. It matches the choice auto.offset.reset already recommended for a group that cannot afford to miss any order event.

A separate order-metrics consumer group reading the same topic might instead set auto-offset-reset to latest since a metrics dashboard only cares about new activity going forward.

---

## 13. Consumer Configuration Versus Producer Configuration

spring.kafka.consumer and spring.kafka.producer live as two separate property groups under the shared spring.kafka prefix exactly as Producer configuration already described from the other direction.

An application acting as both a producer and a consumer for different topics sets both property groups side by side in the same properties file with zero overlap between the two.

---

Some teams keep producer and consumer properties in entirely separate files loaded through Spring profiles just to keep the two concerns visually separated even though nothing technically requires this split.

---

## 14. A Note On Sensible Defaults

Spring Boot ships reasonable defaults for almost every consumer property so a small application often needs only bootstrap-servers and group-id and the two deserializer properties to get a working consumer.

A team scaling toward production traffic usually revisits max-poll-records and enable-auto-commit and auto-offset-reset first since those defaults favor a quick start over precise control of delivery guarantees.

Reading through the full spring.kafka.consumer property list once during initial setup helps a team decide deliberately which defaults to keep and which ones need an explicit override for their workload.

---

## 15. A Quick Recap

Consumer configuration in Spring Kafka maps every Module 10 consumer setting onto a spring.kafka.consumer property. It automatically builds a ConsumerFactory and feeds it into @KafkaListener through a container factory. Code based overrides and multiple consumer groups are both fully supported when a plain properties file is not enough.

@KafkaListener comes up next and covers exactly how application code actually uses this configured consumer to receive real records.

---

## 16. Common Questions

#### 1. Does Every Property This Topic Covers Apply Equally To Every Consumer In An Application

Only the default auto configured one. A custom ConsumerFactory bean defined separately for a second consumer group needs its own explicit configuration rather than inheriting these same properties automatically.

#### 2. Can A Consumer Configuration Property Be Changed At Runtime Without Restarting

No. These properties get read once at startup to build the ConsumerFactory bean. This matches exactly the restart requirement Producer configuration already described for its own properties.

#### 3. Does Spring Kafka Validate These Properties Before Using Them

Only loosely here too. An invalid value for a known property such as a non numeric max-poll-records typically fails at startup. An unrecognized property name is simply ignored rather than raising an error.

#### 4. Is There A Way To Confirm Which Deserializer A Running Consumer Actually Ended Up Using

Yes. Spring Boot's actuator endpoints mentioned in Kafka configuration's own coverage can expose the resolved consumer configuration a running application actually built its ConsumerFactory with.

#### 5. What Happens If Both A Properties File And A Custom ConsumerFactory Bean Set The Same Property

The custom bean wins completely here too. Once a team defines its own ConsumerFactory in code Spring Boot stops applying its own auto configuration for that bean entirely rather than merging the two sources.

#### 6. Does Changing group-id Require Any Other Property To Change As Well

Not automatically. Changing group-id alone gives that consumer a fresh set of committed offsets to track and often needs auto-offset-reset revisited since there is no prior committed offset for the new group yet.

#### 7. Can A Team Configure A Consumer Without Spring Boot Auto Configuration At All

Yes. A fully manual ConsumerFactory and listener container pair built entirely in code works without relying on any spring.kafka.consumer property at all though most teams find the properties approach far simpler.

---

Consumer configuration turns every setting Module 10 already explained into a small set of Spring properties on the receiving side. @KafkaListener is the natural next stop since it is the method that actually uses this configuration to receive a record.

