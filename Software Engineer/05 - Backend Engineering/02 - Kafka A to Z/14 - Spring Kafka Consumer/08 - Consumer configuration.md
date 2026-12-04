# Consumer configuration

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-consumer-configuration-m14

Consumer configuration closes Module 14 by connecting every spring.kafka.consumer property back to the concrete listening behavior this Module actually built. What is different from Module 12's own consumer configuration topic. That one explained the property group's mechanics. This one shows exactly which property shapes which behavior a team already wrote listener code against.

Consumer groups through Record consumption each relied on some property quietly working correctly underneath. This topic makes every one of those quiet dependencies explicit.

This is the eighth topic in Module 14. Listener concurrency comes right after this one and closes out the Module with the last piece of the container puzzle.

---

## 1. Mapping Module 14 Topics Back To Properties

Every topic in this Module leaned on a specific property or small group of properties without always naming them directly at the time.

![group-id feeding Consumer groups and ack-mode feeding Manual acknowledgement and listener type batch feeding Batch consumption](../images/kafka-a-to-z-consumer-configuration-m14/1790103510927-851166409.png)

*Consumer groups only worked because group-id was already set. Manual acknowledgement only mattered because ack-mode determined whether the container or the method actually controls the commit.*

Listener container and Record consumption depend on less of this property group directly since a container's core lifecycle and a ConsumerRecord's fields stay largely the same regardless of most consumer properties.

---

## 2. A Short Glossary Recap

group-id controls scaling and isolation and ack-mode controls when a commit actually happens and value-deserializer controls how a value turns back into an object and auto-offset-reset controls where a new group starts reading from.

---

## 3. group-id Through This Module's Lens

Kafka configuration already covered group-id mechanically. Consumer groups showed what actually happens on the application side when two instances share the same value and when a typo silently splits one intended group into two.

> 💡 **Think**
> 
> A team deploys three instances of order-processing-service expecting them to share the load evenly. Two instances have a trailing space accidentally included in their group-id value. What actually happens.

The two instances with the trailing space form their own separate group from the third. Both groups independently consume the full topic rather than sharing the load. This is exactly the silent split Consumer groups already warned about.

---

## 4. ack-mode And This Module's Acknowledgment Story

Manual acknowledgement depended entirely on ack-mode being set to manual. Batch consumption showed how that same setting applies to an entire batch rather than one record when batch mode is also enabled.

A team leaving ack-mode at its default auto setting never actually uses the Acknowledgment parameter this Module spent real time explaining since that parameter only does meaningful work under manual mode.

---

## 5. A Note On Default Values

Spring Boot's own sensible defaults get a listener running quickly but rarely stay appropriate once an application actually reaches production traffic and real durability requirements.

---

## 6. Environment Specific Consumer Recipes

A development environment and a production environment reasonably run different consumer settings entirely while sharing the exact same listener code.

![application-dev.properties setting auto-offset-reset earliest with a small max.poll.records and application-prod.properties setting auto-offset-reset latest with a tuned max.poll.records both feeding the same Spring Boot application](../images/kafka-a-to-z-consumer-configuration-m14/1790103511450-38247546.png)

*This mirrors the environment specific pattern Producer configuration already established for the sending side. A local developer testing @KafkaListener does not need the exact same tuning a real order pipeline needs.*

---

## 7. Troubleshooting Using What This Module Covered

An unexpected rebalance or duplicate processing points toward a configuration issue far more often than an actual bug in the listener method itself.

![Unexpected rebalances branching into checking session.timeout against batch processing time and duplicate processing pointing at ack-mode and group-id and missed messages pointing at auto-offset-reset](../images/kafka-a-to-z-consumer-configuration-m14/1790103511582-189721497.png)

*Duplicate processing specifically often traces back to acknowledging too early or too late relative to a real side effect. This is exactly the discipline Manual acknowledgement already built around outcome based commits.*

---

## 8. Verifying Properties Took Effect

Spring Boot's actuator endpoints already mentioned back in Kafka configuration can confirm which value a running listener actually resolved for any of these properties and catch a typo the same way that endpoint already caught other property mistakes.

---

## 9. Deserializer Properties And This Module's Value Handling

Record consumption depended entirely on value-deserializer already producing the correct object type before the method body ever runs. A mismatched deserializer surfaces as a failure earlier in the pipeline than the listener method itself.

key-deserializer usually stays StringDeserializer throughout this Module's examples and matches the plain string key Consumer groups and Sending with key both relied on.

---

## 10. A Pre Production Checklist Built From This Module

A short checklist built from everything this Module covered catches most configuration mistakes before a team ships a new listener to production.

![A pre production checklist covering group-id set deliberately and ack-mode matching the actual durability need and deserializer matching the value type and concurrency matching partition count](../images/kafka-a-to-z-consumer-configuration-m14/1790103511681-600716070.png)

*Every single item on this checklist maps directly onto a topic this Module already covered in depth and turns eight separate lessons into one short review pass before deployment.*

---

## 11. A Word On Reading Consumer Lag Metrics

Micrometer exposed consumer metrics mentioned briefly back in Module 12's own consumer configuration topic become far more meaningful once a team can connect a specific metric back to a specific property from this Module.

A rising consumer lag for example often traces straight back to max.poll.records or concurrency rather than a network problem and saves a team from chasing the wrong root cause.

---

## 12. Testing Consumer Configuration Against Real Behavior

The embedded broker testing support Spring Kafka introduction described lets a test confirm not just that a listener receives records but that it behaves the way a specific property setting actually promises.

A test asserting that a crash before acknowledge actually redelivers a record rather than only checking a happy path catches an ack-mode misconfiguration a simpler test alone would completely miss.

---

## 13. A Realistic Order Event Example

Picking the order event example back up one final time order-processing-service sets group-id to order-processing-service and ack-mode to manual and value-deserializer to JsonDeserializer with auto-offset-reset set to earliest.

![order-processing-service configured with group-id order-processing-service and ack-mode manual and value-deserializer JsonDeserializer and auto-offset-reset earliest](../images/kafka-a-to-z-consumer-configuration-m14/1790103511771-12304862.png)

*Every single one of these choices was covered somewhere across this Module. This configuration block is simply where all of them finally come together in one place.*

---

## 14. max.poll.records Through This Module's Lens

Kafka configuration already covered max.poll.records mechanically. Batch consumption showed what actually happens on the application side when that ceiling shapes how large a single method invocation's List parameter actually gets.

A team tuning this value after reading Batch consumption already understands the real tradeoff since larger batches mean fewer invocations but longer processing time per call and a real risk of tripping session.timeout.ms.

---

## 15. Listener Type And This Module's Batch Story

spring.kafka.listener.type set to batch is the single property switch behind everything Batch consumption covered and changes a method's parameter shape from a value to a List with no other code needing to change.

> 💡 **Think**
> 
> A team sets listener type to batch but the listener method signature still expects a plain value rather than a List. What happens at startup.

The application typically fails to start with a clear configuration error since Spring Kafka validates that a batch mode listener's method signature actually matches what batch mode delivers.

---

## 16. Concurrency As A Preview

concurrency briefly appeared throughout this Module without a dedicated deep dive since Listener concurrency's own topic right after this one covers exactly how that property controls thread count per listener.

---

## 17. Consumer Configuration And Testing Discipline

A team writing tests for a new listener should verify behavior against the actual configured properties rather than assuming defaults since a property left at its Spring Boot default in one environment might be explicitly overridden in another.

Testing against the real application-prod.properties values even in an isolated test environment catches an environment specific misconfiguration that a purely default-based test would miss entirely.

---

## 18. Revisiting The Deserializer Failure Path

Record consumption already noted that a deserialization failure happens before a listener method ever sees a record. Consumer configuration is exactly where that failure mode actually gets introduced through a mismatched value-deserializer property.

---

## 19. Common Mistakes Tying Back To This Module

Copying a consumer configuration from an unrelated project without reconsidering ack-mode or auto-offset-reset is a common mistake since a setting that made sense for a metrics consumer rarely fits an order pipeline needing careful processing guarantees.

Writing careful batch aware processing logic and then forgetting to actually set listener type to batch wastes all of that careful design work entirely.

Leaving default properties unexamined simply because a project happens to work in testing is risky since Consumer groups already showed how scaling behavior differs meaningfully under real production traffic.

---

## 20. Closing Module 14

Eight topics have each looked at one piece of the consuming side. This final topic simply steps back and shows how every property from Module 12 actually shows up in the code those eight topics wrote.

A team reaching the end of this Module should be able to look at any spring.kafka.consumer property and immediately picture which behavior it actually controls rather than treating it as an abstract setting.

---

## 21. A Quick Recap

Consumer configuration closes Module 14 by connecting every property back to the listening behavior this Module actually built. group-id shapes what Consumer groups can observe and ack-mode shapes what Manual acknowledgement and Batch consumption can control and environment specific recipes keep development and production behaving appropriately differently.

Listener concurrency comes up next and covers the final piece of how many threads actually run underneath one listener method at once.

---

## 22. Common Questions

#### 1. Does This Topic Cover Any New Properties Beyond What Module 12 Already Named

No new properties. Every property here was already named in Module 12. This topic only reconnects them to the concrete behavior Module 14 built around them.

#### 2. Should A Team Read This Topic Before Or After The Rest Of Module 14

After. It assumes familiarity with groups and containers and acknowledgment and batching and reads best as a wrap up rather than an introduction.

#### 3. Does Consumer Configuration Ever Need To Change Without A Code Deployment

Typically no since these properties get read once at startup. A running instance needs a restart to pick up a changed property value.

#### 4. Is There A Single Most Important Property Among Everything Covered Here

group-id is usually the one with the biggest consequence since it single handedly decides whether instances actually share load or independently duplicate work.

#### 5. Does This Configuration Differ At All For A Producer Heavy Application

No spring.kafka.consumer only affects the receiving side. A producer heavy application still configures its consumer properties independently through this exact same property group.

#### 6. What Is The One Habit Worth Carrying Forward From This Module

Treating every consumer property as a deliberate choice tied to a real behavior rather than an untouched default left over from a starter template.

---

Module 14 is nearly complete. Consumer configuration closes the loop between every property Module 12 already explained mechanically and the real listening behavior this Module built with them.

