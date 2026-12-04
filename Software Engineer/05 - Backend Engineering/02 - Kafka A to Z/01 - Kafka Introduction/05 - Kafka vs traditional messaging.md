# Kafka vs traditional messaging

*Kafka A to Z › Kafka Introduction*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-1-kafka-introduction/kafka-a-to-z-kafka-vs-traditional-messaging

The last topic compared Kafka against one specific tool. This one zooms out to an entire generation of messaging technology that came before either of them. RabbitMQ is one member of this older family but it is far from the only one and the family as a whole shaped how an entire era of enterprise software was built.

Traditional messaging here means the systems built around a standard called JMS along with commercial products like IBM MQ and TIBCO that large companies have run for decades. Understanding what these systems got right and where they started to strain is what makes Kafka's design choices make sense rather than feel arbitrary.

This topic leans a little more historical than the last few. That history is worth sitting with because Kafka was not designed in a vacuum. It was designed by people who had watched these older systems struggle at real scale.

You will notice a few ideas repeat from the RabbitMQ topic. That repetition is intentional. Seeing the same tradeoff show up against a whole family of tools rather than just one makes it clear the pattern is real and not just one product's quirk.

---

## 1. What Traditional Messaging Actually Means

In the late nineteen nineties and through the two thousands large companies standardized around a specification called the Java Message Service usually just called JMS. It defined a common way for Java applications to send and receive messages regardless of which specific product implemented it underneath.

Products like IBM MQ TIBCO Enterprise Message Service and Apache ActiveMQ all implemented this same specification. A bank's payment system a retailer's order system and an airline's booking system might all be built on completely different vendors yet share the same underlying messaging concepts.

Some of these systems are still running today processing transactions for companies that have depended on them for over twenty years without a full rewrite. That kind of longevity is itself a real signal worth respecting even while studying a newer alternative.

### 1.1 Why This Mattered To Big Companies

Large regulated companies valued this standardization enormously. It meant they were never fully locked into one vendor and it meant new engineers already familiar with JMS from a previous job could be productive almost immediately.

### 1.2 Where Kafka Fits In This History

Kafka was not built to implement JMS or extend it. It was built years later by engineers solving a volume and replay problem that the JMS generation of tools was never designed around in the first place. The two came from genuinely different starting problems rather than one being a newer version of the other.

Treating Kafka as simply a faster JMS misses this history and leads to expecting features Kafka was never designed to offer such as complex content based routing built into the broker itself.

Keep that expectation in check as you move through the rest of this series and Kafka's design choices will make a lot more sense on their own terms.

---

## 2. Point To Point And Publish Subscribe Both Live Here

Unlike the RabbitMQ comparison in the last topic where one clear model dominated JMS actually defines two separate messaging models side by side and lets a team pick whichever one fits a given problem.

![A point to point queue delivering a message to exactly one consumer next to a publish subscribe topic delivering the same message to two independent subscribers](../images/kafka-a-to-z-kafka-vs-traditional-messaging/1788758603010-322455111.png)

*JMS gives you both models built in. You choose per message type which one fits.*

Point to point in JMS works almost exactly like a RabbitMQ queue. One message one consumer and the message disappears once handled. Publish subscribe in JMS works more like Kafka on the surface with multiple subscribers each receiving their own copy of a message.

### 2.1 Where The Similarity With Kafka Actually Ends

The surface similarity between JMS publish subscribe and Kafka hides a real difference underneath. Classic JMS publish subscribe generally only delivers to subscribers that are actively connected at the moment a message is published. A subscriber that was offline usually misses it entirely unless the system was specifically configured with a durable subscription and even then history rarely stretches back very far.

Kafka's topics behave nothing like this by default. Every message sits in the log for its full retention period regardless of whether any consumer happened to be listening at that exact moment which is the replay capability covered heavily in earlier topics.

This is easy to miss the first time you meet both systems since the diagrams look almost identical. Reading the fine print on how long a message actually survives is where the real difference lives.

### 2.2 Picking Between The Two Models In JMS Itself

A team building on JMS still has to make the same decision Kafka forces you to think about anyway. Does exactly one consumer need to handle this message and remove it or do multiple independent consumers need to see it. JMS just gives you two separate built in tools instead of one flexible one.

---

## 3. Delivery Guarantees In Depth

Every messaging system whether old or new has to answer one uncomfortable question. What happens if a message gets sent but something fails before anyone can confirm it arrived. The answer to that question falls into three categories.

![A ladder from at most once delivery which can lose a message through at least once delivery which can duplicate a message up to exactly once delivery which is the hardest guarantee to provide](../images/kafka-a-to-z-kafka-vs-traditional-messaging/1788758603448-828041739.png)

*Every messaging system including Kafka has to pick where it sits on this ladder for a given configuration.*

### 3.1 At Most Once

A message is sent and never retried even if something goes wrong. This is the fastest option and the easiest to implement but it can silently lose messages during a failure which makes it a poor fit for anything where losing data actually matters.

### 3.2 At Least Once

A message is retried until the sender gets confirmation it arrived. This guarantees nothing gets lost but it can deliver the same message more than once if the confirmation itself gets lost on its way back. Consumers need to be built to handle a duplicate safely.

### 3.3 Exactly Once

Every message is delivered precisely once with no loss and no duplication. This sounds like the obvious right answer for everything but it is by far the hardest guarantee to provide correctly and it usually comes with a real performance cost.

Traditional JMS brokers and Kafka both support configuring different guarantees for different use cases. Neither system magically gives you exactly once delivery for free everywhere. Both require the team to understand the tradeoff and configure accordingly.

A useful habit is picking the weakest guarantee your problem can actually tolerate rather than reaching for exactly once by default. The stronger guarantees cost real throughput and complexity that a simple use case rarely needs to pay for.

---

## 4. The Enterprise Service Bus Pattern

As companies grew the number of systems that needed to talk to each other through JMS grew too and many companies introduced a pattern called the enterprise service bus or ESB to manage all of that traffic in one place.

![Four systems named Orders Billing Shipping and CRM all connected through one central Enterprise Service Bus that routes and transforms messages between them](../images/kafka-a-to-z-kafka-vs-traditional-messaging/1788758603545-280098292.png)

*The ESB became the single place every message passed through for routing and transformation between systems.*

An ESB sits in the middle transforming and routing messages between systems that speak slightly different formats. In theory this centralizes complexity in one well managed place. In practice many companies found the ESB itself became an enormous tangle of custom routing rules that only a handful of specialists fully understood.

The idea itself was reasonable. Rather than every system building its own point to point integration with every other system a single bus handles translation and routing once in a shared place. The problems showed up later as that shared place kept absorbing more and more special case logic over the years.

Engineers who worked directly on these buses over many years often describe the same experience. Every new integration request added one more special case rule until nobody could confidently predict what would happen if an existing rule changed even slightly.

### 4.1 Why This Became A Cautionary Tale

Changing anything on a heavily used ESB became genuinely risky since a single routing rule touched by the wrong hands could silently break a dozen unrelated integrations. Many engineers who lived through this era describe the ESB as a single point of both integration and fragility at the same time.

Kafka's design deliberately avoids centralizing transformation logic this way. A topic just holds events. Any transformation happens inside a specific consumer's own code rather than inside a shared central bus that every team depends on and fears touching.

---

## 5. Storage And Memory Differences

Traditional JMS brokers were generally built around holding messages in memory until a consumer picked them up with disk used mainly as a safety net for guaranteed delivery rather than as the primary long term home for data.

![A traditional broker holding a message in memory until delivered next to a Kafka broker writing every message to disk for the full retention period](../images/kafka-a-to-z-kafka-vs-traditional-messaging/1788758603639-312522860.png)

*Memory as a waiting room versus disk as the actual long term record. This single choice explains most of Kafka's other differences.*

This memory first design is part of why traditional brokers can start to strain under very high sustained volume. Kafka flips the assumption entirely and treats disk as the primary home for every message which is exactly the design decision covered back in the very first topic of this series.

### 5.1 A Practical Consequence Of This Difference

A traditional broker that crashes with undelivered messages still sitting in memory risks losing them entirely depending on configuration. A Kafka broker that crashes can restart and pick up exactly where it left off because every message it had already accepted was already durably written to disk.

---

## 6. Where Traditional Messaging Still Wins

None of this makes traditional messaging obsolete. Real regulated industries still run enormous JMS based systems today and for good reason.

Mature JMS products come with decades of tooling around transactional guarantees that tie a message send directly to a database update in one atomic operation. Some banking and financial workloads genuinely need that exact guarantee and traditional messaging has had far longer to mature it.

> **A fair point in traditional messaging's favor**
> 
> Vendor support contracts for products like IBM MQ come with decades of enterprise grade support and compliance certifications that some regulated industries specifically require. That kind of institutional trust is not something a newer tool can simply claim overnight no matter how good its engineering is.

### 6.1 A Concrete Case For Traditional Messaging

Picture a bank moving money between two accounts. The debit from one account and the credit to the other must either both succeed or both fail together with nothing in between. Mature JMS products have spent decades refining exactly this kind of guarantee across a message send and a database update in one atomic operation.

Kafka has its own transactional guarantees covered later in this series but they were added to Kafka's design well after this exact pattern had already been mature in JMS products for years.

---

## 7. Vendor Lock In Compared

One quieter difference between these two worlds is who controls the software itself and what it costs to keep running it.

Traditional messaging products like IBM MQ and TIBCO are commercial software with licensing costs that scale with usage and a real cost to switch away from once a company has built years of integrations on top of one vendor's specific tooling.

Kafka is open source software maintained by the Apache Software Foundation with no licensing fee for the software itself. Companies still pay for managed hosting or support contracts if they want them but nothing prevents a team from running Kafka entirely on their own infrastructure for free.

### 7.1 Why This Matters Beyond Cost

Being open source also means Kafka's internals are visible to anyone willing to read the source code. Engineers debugging a strange production issue can step directly into Kafka's own code rather than filing a support ticket and waiting for an answer from a vendor.

A large ecosystem of managed Kafka providers has also grown up around this openness giving teams a middle path between running every server themselves and being locked into one closed vendor's roadmap.

---

## 8. Migrating From Traditional Messaging To Kafka

Companies that do decide to move away from a legacy ESB rarely rip it out overnight. The realistic path runs both systems side by side for a while.

![A legacy ESB with dozens of custom routes gradually running alongside Kafka before Kafka eventually becomes the shared event backbone](../images/kafka-a-to-z-kafka-vs-traditional-messaging/1788758603702-420378862.png)

*Nobody flips a switch overnight. Routes get retired from the old system one at a time as Kafka takes over.*

### 8.1 Why Teams Move Slowly On Purpose

A single ESB route often represents years of accumulated business logic that nobody fully documented. Moving one route at a time onto Kafka lets a team verify each piece still behaves correctly before retiring the old path rather than gambling the whole integration layer on one risky cutover weekend.

A common technique during this kind of migration runs both systems in parallel for a while comparing their outputs on real traffic before trusting the new path alone. It is slower than a clean cutover but it catches mistakes while the old system is still there to fall back on.

---

## 9. Quick Answers To The First Questions

That covers the full comparison from history through storage through cost. A handful of the most common follow up questions round out this topic below.

#### 1. Is JMS itself a product or a standard

JMS is a specification. IBM MQ TIBCO and ActiveMQ are examples of actual products that implement that specification each with their own extra features layered on top.

#### 2. Does Kafka support JMS directly

Not natively. Kafka has its own client protocol rather than implementing JMS although some bridging tools exist to help systems built around JMS gradually connect to Kafka during a migration.

#### 3. Is an ESB always a bad idea

Not always. The pattern works fine at a modest scale with careful governance. It tends to become a problem specifically once the number of routes and the number of teams touching it grows past what a small group of specialists can safely manage.

#### 4. Which delivery guarantee does Kafka default to

Kafka can be configured for any of the three guarantees depending on producer and consumer settings. At least once is a common practical default for many real systems with exactly once available for cases that specifically need it.

#### 5. Do banks still use traditional messaging today

Many do particularly for core transactional systems with strict regulatory requirements. It is common to see traditional messaging handling the most sensitive transactional core while Kafka handles broader event streaming around it.

#### 6. Is Kafka completely free to run

The software itself carries no licensing fee but running it well still costs real money in infrastructure and engineering time. Free software is not the same thing as free to operate.

#### 7. Can traditional messaging and Kafka be bridged together

Yes. Bridging tools exist specifically to let a JMS based system and a Kafka cluster exchange messages during a gradual migration rather than forcing a company to choose one on day one.

#### 8. Why did some companies stop building new ESB style integrations

Many teams found the central bus accumulated so much undocumented routing logic over the years that changing it safely became its own specialized and risky job. Event driven designs built around Kafka intentionally push that logic back out into each individual service instead.

---

**Key Takeaways**

- Traditional messaging built around the JMS standard offers both point to point and publish subscribe models side by side inside the same system.
- JMS publish subscribe looks similar to Kafka on the surface but generally only delivers to subscribers connected at that moment rather than replaying full history.
- Every messaging system old or new has to choose between at most once at least once and exactly once delivery and each comes with a real tradeoff.
- The enterprise service bus pattern centralized routing and transformation in one place which often turned into a fragile tangle few people fully understood.
- Kafka's disk first storage model is the same core decision from the first topic in this series and explains much of why it behaves differently from memory first traditional brokers.
- Traditional messaging still wins in regulated industries needing mature transactional guarantees and decades of vendor support which is why many companies run both side by side rather than fully replacing one with the other.
- Kafka is open source with no licensing fee for the software itself while traditional messaging products are typically commercial software with usage based licensing and real switching costs.

