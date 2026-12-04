# Multiple listeners

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-multiple-listeners

Multiple listeners covers how a real application ends up with more than one @KafkaListener method and how to organize them sensibly. What are the actual choices available. Several methods in one class or several separate classes or one method listening to several topics at once.

@KafkaListener's own topic already touched on this briefly while covering discovery and noted that a single class can carry more than one annotated method. This topic explores every practical angle of that idea.

This is the third topic in Module 14. Listener container comes right after this one and shifts focus to the object actually running underneath every one of these listener methods.

---

## 1. Several Listener Methods In One Class

A single class can define multiple @KafkaListener methods and each one gets independently discovered and wired into its own container the exact way @KafkaListener's own discovery topic already described.

![OrderEventListener class holding handleOrderCreated listening to orders-created and handleOrderCancelled listening to orders-cancelled](../images/kafka-a-to-z-multiple-listeners/1789821859474-562822131.png)

*Grouping related listener methods this way keeps a shared concern such as the entire lifecycle of an order visible in one place rather than scattered across many small classes.*

> 💡 **Think**
> 
> Two listener methods inside the same class use two completely different group-id values. Do they still count as one consumer group.

No. Each method's group-id decides its own group membership independently. Sharing a class has no bearing on group membership at all since that comes entirely from configuration.

---

## 2. A Quick Distinction Worth Repeating

Several plain @KafkaListener methods in one class are entirely independent listeners that simply happen to live together. Class level @KafkaHandler routing is a single listener splitting its own logic across several handler methods.

---

## 3. Class Level Routing With @KafkaHandler

A class level @KafkaListener combined with method level @KafkaHandler annotations routes incoming records to different methods automatically based on the payload's actual type.

![The orders topic delivering a record to a class-level at KafkaListener which inspects the payload type and dispatches to the matching at KafkaHandler method](../images/kafka-a-to-z-multiple-listeners/1789821859875-129082083.png)

*This pattern fits a topic genuinely carrying several distinct message shapes. A topic with only one consistent shape rarely benefits from the extra complexity this routing style introduces.*

Custom message objects already recommended keeping message classes focused rather than bloated. Most teams following that advice never actually need @KafkaHandler routing at all since each topic carries just one shape.

---

## 4. Revisiting Discovery For Several Methods At Once

The bean post processor @KafkaListener's own discovery topic described scans an entire class in one pass and registers every annotated method it finds rather than stopping after the first one.

---

## 5. Organizing Listeners Across Separate Classes

Unrelated listeners handling entirely different business concerns usually belong in separate classes rather than being crammed together just because they happen to both use Kafka.

![Related listeners grouped in one class and unrelated listeners separated into their own classes](../images/kafka-a-to-z-multiple-listeners/1789821860022-647925029.png)

*OrderEventListener and PaymentEventListener are a natural split with each one focused on one business domain rather than becoming an ever growing catch all class for every topic an application happens to consume.*

---

## 6. One Method Listening To Multiple Topics

The topics attribute on @KafkaListener accepts an array rather than a single string and lets one method handle records from more than one topic at once.

![The orders-created topic and orders-updated topic both feeding one at KafkaListener method through a topics array](../images/kafka-a-to-z-multiple-listeners/1789821860110-835776963.png)

*This only makes sense when the exact same handling logic genuinely applies to every topic in the array. Forcing unrelated topics into one array just to avoid writing a second method usually backfires later.*

---

## 7. A Small Example Of A Poor Fit

Forcing a payment event and an order event onto the same class-level @KafkaHandler routing just because they both happen to arrive on related topics usually confuses more than it clarifies since the two concerns rarely share meaningful logic.

---

## 8. Multiple Listeners And Shared Dependencies

Several listener methods in the same class can share injected dependencies such as a single OrderRepository field and avoid the duplication that would come from repeating the same injection across several separate classes.

This sharing benefit is one of the strongest practical arguments for grouping closely related listeners together rather than always defaulting to one class per method.

---

## 9. Listener Method Order And Startup

Spring makes no guarantee about which order several discovered listener methods actually start in during application startup so no listener should depend on another one being ready first.

A listener needing another service fully initialized before it can process records safely should express that dependency explicitly through Spring's own bean lifecycle rather than relying on discovery order.

---

## 10. A Note On Listener Method Count Per Class

A class growing past four or five listener methods is often a sign it has taken on too many unrelated responsibilities and could benefit from splitting into smaller focused classes.

---

## 11. Testing Multiple Listeners

The embedded broker testing support Spring Kafka introduction described lets a test verify each listener method independently and confirm a record sent to one topic never accidentally triggers an unrelated listener.

A test asserting on class-level @KafkaHandler routing specifically should cover every payload type the class claims to handle rather than just the most common one.

---

## 12. A Realistic Order Event Example

Picking the order event example back up order-processing-service actually runs two separate listener classes with OrderEventListener reading the orders topic and PaymentEventListener reading a separate payments topic.

![The orders topic feeding OrderEventListener and the payments topic feeding PaymentEventListener with both belonging to order-processing-service](../images/kafka-a-to-z-multiple-listeners/1789821860194-889267990.png)

*Splitting these two concerns into separate classes keeps each one focused on its own topic and its own business logic. This is exactly the separation Organizing listeners across separate classes already recommended.*

---

## 13. Naming Multiple Listener Methods Clearly

A method name that states exactly what event it handles such as handleOrderCreated rather than a vague process makes a class with several listener methods far easier to scan at a glance.

Consistent naming across every listener method in an application also helps a new team member quickly recognize the pattern once they have seen it applied a couple of times.

---

## 14. Handling Cross Cutting Concerns Across Listeners

A shared logging or metrics wrapper applied consistently across every listener method avoids duplicating that same boilerplate logic in each individual method body.

> 💡 **Think**
> 
> Five listener methods across three different classes each duplicate the exact same try catch logging block. What is a cleaner way to apply that same logging consistently.

An AOP aspect or a shared error handler configured once at the container level applies that same logging behavior everywhere without repeating the same block in every single method.

---

## 15. Listener Method Visibility Across A Codebase

A large codebase benefits from a consistent package structure for listener classes such as grouping them all under a listener package so anyone new to the project can quickly find every entry point Kafka actually drives.

Discoverability like this matters more as an application grows since a scattered set of listener classes becomes genuinely hard to audit during an incident.

---

## 16. Multiple Listeners And Deployment Boundaries

A very large application sometimes splits its listeners across separate deployable services entirely rather than keeping every listener in one monolith and lets each service scale independently based on its own specific load.

Splitting things apart like this introduces real operational overhead though and is usually only worth it once a single monolith's listener load genuinely becomes a scaling bottleneck.

---

## 17. Reviewing A New Listener Method In Code Review

A reviewer checking a newly added listener method should confirm it lives in a sensible class and uses a deliberate group-id and is tested independently before merging.

This short checklist catches most of the organizational mistakes this topic has already described before they ever reach production.

---

## 18. Common Mistakes With Multiple Listeners

Cramming every unrelated listener into one giant class purely for convenience makes that class harder to navigate and test as an application grows.

Reaching for @KafkaHandler routing when a topic actually only ever carries one payload type adds unnecessary complexity for no real benefit.

Forgetting that each listener method gets its own independent container means assuming shared configuration between listeners in the same class that was never actually shared.

---

## 19. Where This Fits In The Bigger Picture

Consumer groups covered scaling identical listener instances horizontally. Multiple listeners covers the orthogonal question of how many distinct listener methods exist and how they should be organized within an application.

Both decisions work together freely. A single listener method can scale across many instances while an application separately runs several other unrelated listener methods entirely independently.

---

## 20. A Quick Recap

Multiple listeners in one application usually means either several focused methods in a related class or class level routing through @KafkaHandler for genuinely mixed payload types or one method listening across several topics when the exact same logic applies to all of them.

Listener container comes up next and covers the object each of these methods actually depends on to run its background poll loop and manage its own lifecycle.

---

## 21. Common Questions

#### 1. Can Two Listener Methods In Different Classes Both Read The Same Topic

Yes as long as they use different group-id values since each group gets its own independent copy of the topic exactly the way Consumer groups already explained.

#### 2. Does @KafkaHandler Routing Add Meaningful Runtime Overhead

No the type based dispatch is fast and adds no meaningful overhead compared to a plain single-type listener method.

#### 3. Should Every Listener Method Have Its Own Dedicated Test

Generally yes for any method carrying real business logic. This matches the same testing discipline Custom message objects already recommended for message classes.

#### 4. Can A Listener Method Call Another Listener Method Directly

Yes it is just a normal Java method call and works fine though the called method's own Kafka annotation plays no role in that direct call.

#### 5. Is There A Limit To How Many Listener Methods One Application Can Have

No practical limit exists at the framework level. Very large applications sometimes split listeners across multiple modules simply for organizational clarity rather than any technical constraint.

#### 6. Can Class Level at KafkaHandler Routing Coexist With Ordinary Method Level Listeners In The Same Application

Yes both styles are completely independent choices made per class. An application can freely mix ordinary single-type listeners with class-level routed ones wherever each style fits best.

---

Multiple listeners is mostly a design decision rather than a technical one. Listener container now explores the machinery every single one of these methods actually depends on underneath.

