# Custom message objects

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-custom-message-objects

Custom message objects are the plain Java classes a team designs to represent a record's value shaped deliberately rather than reused casually from somewhere else in the codebase. What makes one well designed. A handful of practical habits that keep it stable as an application grows.

Type-safe messages back in Module 11 already argued for fixed classes over a flexible map. This topic picks up exactly where that argument left off and covers how to actually design one well.

This is the seventh topic in Module 13. Producer configuration comes right after this one and closes out the Module by returning to the property based configuration side.

---

## 1. Naming A Message Class Well

A clear specific name like OrderPlaced or OrderShipped communicates far more at a glance than a vague generic name like OrderEvent covering several different underlying meanings.

---

## 2. The Core Habits Of A Good Message Class

A message class benefits from a small consistent set of habits regardless of what specific business event it represents.

![A good message object having final immutable fields and equals and hashCode implemented and a clear no argument constructor for Jackson](../images/kafka-a-to-z-custom-message-objects/1789804414817-384730061.png)

*Immutable fields prevent a record from being accidentally mutated after it has already been sent. This matters since the same object might still be referenced elsewhere in application code.*

equals and hashCode make testing far easier and let an assertion compare two Order objects for equality directly rather than checking every individual field one at a time.

---

## 3. Why Jackson Needs A Specific Constructor Shape

JsonSerializer and its matching deserializer rely on Jackson and Jackson typically needs either a no argument constructor or a constructor annotated with @JsonCreator to correctly rebuild an object from JSON.

> 💡 **Think**
> 
> A message class only has one constructor and it requires every field to be passed in. Does Jackson still manage to deserialize JSON into that class successfully.

Yes as long as that constructor's parameters are properly annotated with @JsonProperty so Jackson knows which JSON field maps to which constructor argument.

---

## 4. Evolving A Message Class Safely

A new field added to a message class should almost always be optional so an older consumer still built against the previous class shape does not break when it receives a record carrying that new field.

![An updated Order class adding an optional discountCode field then sending a record with that new field to a consumer then an old consumer simply ignoring the unrecognized field without crashing](../images/kafka-a-to-z-custom-message-objects/1789804415320-147570367.png)

*This backward compatibility comes from Jackson's own default behavior of ignoring unknown fields rather than throwing an error. It is exactly the tradeoff JSON serialization already highlighted back in Module 11.*

Removing a field or changing its type is far riskier than adding one since either change can break an older consumer that still expects the original shape.

---

## 5. Using A Builder For A Complex Object

A message class with many fields benefits from a builder pattern and lets calling code set only the fields that actually apply rather than juggling a long constructor argument list.

![Order.builder setting orderId then items then shippingAddress before build returns a fully immutable Order object](../images/kafka-a-to-z-custom-message-objects/1789804415569-149174140.png)

*The resulting object stays immutable even though the builder itself is mutable during construction. This gives a team the readability of a builder without giving up immutability on the finished object.*

---

## 6. Favoring Composition Over Inheritance

A message class extending a shared base class for common fields like a timestamp or a correlation id often causes more trouble than it saves especially once Jackson has to handle polymorphic deserialization across subclasses.

![Avoiding OrderEvent extends BaseEvent and instead favoring OrderEvent having an EventMetadata field](../images/kafka-a-to-z-custom-message-objects/1789804415651-89941035.png)

*A plain metadata field holding a small EventMetadata object achieves the same goal of sharing common fields without introducing Jackson's more fragile polymorphic type handling.*

---

## 7. Keeping A Message Class Focused

A message class representing one specific event should avoid growing into a catch all container for every field any consumer might ever want since that bloat makes the class harder to reason about over time.

---

## 8. Nested Objects And Lists

A message class often needs its own smaller supporting classes for nested data exactly the way an Order needs a list of OrderItem objects and a separate Address object for shipping.

Each nested class should follow the same core habits as the top level message class itself including immutable fields and equals and hashCode since inconsistency here tends to creep outward over time.

---

## 9. Where Message Classes Should Live In A Codebase

Keeping message classes in their own dedicated package separate from database entities or REST API models avoids accidentally coupling a Kafka contract to an unrelated part of the application that happens to evolve on a different schedule.

A shared library containing these classes can also be published for other services to depend on directly though this couples producer and consumer release schedules together and needs careful versioning.

---

## 10. A Realistic Order Event Example

Picking the order event example back up the Order class has held an orderId field and a list of OrderItem objects and a shippingAddress field the whole way through this course.

![Order holding orderId as a String and items as a List of OrderItem and shippingAddress as an Address with OrderItem itself holding productId and quantity](../images/kafka-a-to-z-custom-message-objects/1789804415741-134792695.png)

*Every field here maps directly onto the nested JSON structure JSON serialization sketched back in Module 11 and confirms the class and the wire format have stayed consistent throughout the course.*

---

## 11. Handling Optional Fields Cleanly

A field that genuinely may or may not have a value reads more clearly wrapped in Optional at the accessor level even though the underlying serialized JSON still just omits or nulls it.

This keeps the class's public API explicit about which fields callers must handle carefully rather than leaving that assumption implicit and easy to forget.

---

## 12. Testing A Custom Message Object

A plain unit test that serializes an object and deserializes it right back confirms the class round trips correctly through Jackson before any actual Kafka broker gets involved.

equals and hashCode make that round trip assertion a single line comparison rather than a tedious field by field check across every property.

---

## 13. Validating A Message Object Before Sending

A validation step run right before send catches a malformed object early rather than letting a bad record reach the broker and confuse every downstream consumer that eventually reads it.

Bean Validation annotations like @NotNull and @Size work on a message class the exact same way they would on any other validated object elsewhere in a Spring application.

---

## 14. Serialization Format Independence

A well designed message class stays independent of any specific serialization format. The same Order class works whether it gets serialized through JsonSerializer or a hand built Custom serializer or even Avro through a code generation step.

> 💡 **Think**
> 
> A team switches an application from JsonSerializer to a custom Avro based serializer. Does the Order class itself need to change for this switch to work.

Not necessarily. As long as the class exposes its fields in a way the new serializer can read the same Order class can often serve both serialization strategies without any changes at all.

---

## 15. Documenting A Message Class

A short comment above each field explaining its meaning and any constraints saves a future team member from guessing what a value like status actually represents.

A shared schema document or a README alongside the message classes gives consumer teams a single reference point rather than forcing them to read producer source code directly.

---

## 16. Versioning A Message Class Deliberately

A major breaking change to a message class such as restructuring shippingAddress entirely usually calls for a brand new topic rather than silently changing the existing one and breaking every consumer at once.

A version number embedded as a header the way Headers already covered lets a consumer detect which shape it is actually receiving during a gradual migration between two versions.

---

## 17. Message Objects And Domain Driven Design

A team already practicing domain driven design elsewhere often finds message classes map naturally onto domain events representing something that already happened rather than a command asking for something to happen.

Naming a class OrderPlaced rather than PlaceOrder reflects this distinction clearly and helps every reader immediately understand the event has already occurred by the time it reaches Kafka.

---

## 18. Common Mistakes With Custom Message Objects

Reusing a database entity class directly as a Kafka message is a common shortcut that quietly couples a database schema change to a Kafka contract change and breaks consumers unexpectedly.

Adding a required field without a default value breaks every older consumer still expecting the original shape. This is exactly the fragility Evolving a message class safely already warned about.

Forgetting equals and hashCode makes tests noticeably harder to write and often leads to subtle test bugs that compare object references rather than actual content.

---

## 19. Where This Fits In The Bigger Picture

Every earlier topic in Module 13 sent a record built from a value that until now was treated as a given. This topic finally slows down and asks how that value should actually be shaped as a class.

Producer configuration closes the Module next and shifts entirely back to the property based side with nothing further to say about class design itself.

---

## 20. A Quick Recap

Custom message objects deserve the same care as any other important class in a codebase. Immutability and proper equals and hashCode and careful backward compatible evolution keep a message class stable as an application grows over time.

Producer configuration comes up next and closes out Module 13 with a focused look at the spring.kafka.producer property group from this Module's own particular angle.

---

## 21. Common Questions

#### 1. Should A Message Class Implement Serializable

No. Java's built in Serializable interface has nothing to do with JsonSerializer or Avro based serialization and is not needed for Kafka message classes at all.

#### 2. Can Lombok Be Used To Reduce Boilerplate On A Message Class

Yes. Lombok's @Value or @Data annotations can generate equals and hashCode and constructors automatically and save a significant amount of repetitive code.

#### 3. Should A Message Class Ever Contain Business Logic Methods

Generally no. Keeping a message class as a plain data holder with no behavior keeps its responsibility clear and makes it easier to reason about across producer and consumer boundaries.

#### 4. Is It Safe To Reuse The Same Message Class Across Multiple Topics

Only if the events genuinely share the exact same meaning and shape. Reusing a class purely to avoid writing a new one usually creates confusing coupling between unrelated topics.

#### 5. Should Every Message Class Have Its Own Dedicated Unit Test File

For any class with real logic yes. A pure data holder with generated equals and hashCode may need only the serialization round trip test rather than a full dedicated test file.

#### 6. Does A Message Class Need To Match The Consumer's Class Exactly

Not exactly since it only needs to match closely enough for Jackson to map the fields it recognizes. A consumer can safely ignore fields it does not care about as long as the ones it needs are present and correctly typed.

---

Custom message objects tie together everything Module 11 and Module 13 have both said about shaping a record's value well. Producer configuration closes the loop back to the property side of this Module.

