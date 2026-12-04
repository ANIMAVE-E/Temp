# Event-driven architecture

*Kafka A to Z › Kafka Introduction*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-1-kafka-introduction/kafka-a-to-z-event-driven-architecture

Every topic so far has looked at Kafka itself. This one steps back and looks at the broader style of system design Kafka is usually built to support. That style has a name. Event driven architecture.

You have already met almost every idea in this topic without the label attached. The decoupling from the why Kafka topic the shared nervous system idea and the day in the life walkthrough were all quietly describing event driven architecture the whole time.

Think of this topic as connecting several dots you already have rather than introducing an entirely new subject from scratch.

Giving it a proper name now matters because you will hear this term constantly once you start reading real job postings and real system design discussions. Knowing exactly what it means and does not mean will save you from a lot of vague conversations.

It also shows up constantly in system design interviews specifically because it forces a candidate to reason clearly about coupling failure handling and consistency all at once rather than just drawing boxes and arrows.

---

## 1. What Event Driven Architecture Actually Means

Event driven architecture is a style of building systems where services primarily communicate by announcing that something happened rather than by directly asking each other to do something.

![A request driven chain where order calls payment which calls shipping directly compared to an event driven design where order writes one event that payment and shipping both read independently](../images/kafka-a-to-z-event-driven-architecture/1788759096458-229126253.png)

*Same three services. One design chains direct calls. The other lets everyone react to one shared announcement.*

In a request driven design the order service calls the payment service directly and waits for an answer before calling the shipping service next. Every service in the chain needs to know about the next one and a failure anywhere in that chain can block everything behind it.

Notice that every service in that chain also has to be online and responsive at the exact same moment for the whole flow to succeed which is a stronger requirement than it might first appear.

In an event driven design the order service simply announces that an order was placed. It does not know or care which services are listening and it does not wait for any of them to finish before moving on.

The word driven in the name is doing real work here. It signals that events are the primary force moving the system forward rather than a side effect bolted onto an otherwise request driven design.

### 1.1 This Is Not A New Idea

The core idea of reacting to something that happened rather than being told what to do goes back decades in software design. What changed is that Kafka gave this idea a practical and scalable way to actually run in production at a size nobody could manage before.

It also matters that this decoupling is not just technical. The teams that own each of these services stop needing to synchronize their release calendars around one another which is often the more valuable half of the whole idea.

---

## 2. Events Versus Commands Versus Requests

A huge amount of confusion around event driven architecture comes from mixing up three related but distinct kinds of messages. Getting this vocabulary straight clears up most of the confusion immediately.

![Three message types side by side. A command telling one specific handler to charge a card. A request asking for a user and waiting for an answer. An event simply announcing that an order was placed](../images/kafka-a-to-z-event-driven-architecture/1788759096716-832892920.png)

*Same word message covers three genuinely different intents. Naming them correctly changes how you design around them.*

### 2.1 Commands

A command tells one specific thing to do one specific action such as charge this card. There is exactly one intended handler and that handler is expected to actually perform the action.

### 2.2 Requests

A request asks a question and expects an answer back such as get this user's profile. The caller is blocked waiting for a response before it can continue.

### 2.3 Events

An event simply states that something already happened such as an order was placed. Nobody asked for anything and nobody is required to respond. Zero or a hundred systems can react to it and the announcing system never knows or cares which.

Kafka is built almost entirely around this third category. Understanding that difference is what keeps a team from accidentally trying to force request and response thinking onto a tool that was never designed for it.

A useful test when naming a new message in your own system is asking whether it reads more naturally as a past tense fact or a present tense instruction. Order was placed reads as a fact. Charge this card reads as an instruction. That small grammatical test usually reveals which category you are actually dealing with.

---

## 3. Choreography Versus Orchestration

Once you commit to an event driven style a second decision shows up quickly. Who is actually in charge of making sure a multi step process like an order completes correctly from start to finish.

![Choreography where order payment shipping and notification each react to the previous service's event in a chain compared to orchestration where one central orchestrator directly tells each service what to do](../images/kafka-a-to-z-event-driven-architecture/1788759096811-877559192.png)

*Choreography lets each service react on its own. Orchestration puts one service in charge of the whole sequence.*

### 3.1 Choreography

In choreography no single service is in charge. The order service emits an event. The payment service reacts to it and emits its own event. The shipping service reacts to that one and so on. Each service only needs to know about the event right before it in the chain.

This keeps every individual service simple since none of them needs to understand the whole process. The tradeoff is that nobody has a single clear view of the entire flow either which can make certain failures harder to spot quickly.

### 3.2 Orchestration

In orchestration one dedicated service directs the whole process step by step calling or triggering each participant explicitly and keeping track of where the overall process currently stands.

This gives you one clear place to look when something goes wrong at the cost of that orchestrator becoming a service every other participant now indirectly depends on.

Choreography tends to feel more natural in a genuinely event driven Kafka based system since it fits the same decoupling idea from earlier topics. Orchestration becomes attractive once a process has enough steps and enough failure handling that tracking it all implicitly across many services stops being manageable.

### 3.3 A Practical Way To Choose

A useful rule many teams settle on is starting with choreography for a small number of steps and switching to orchestration once a process grows past roughly four or five services with real failure handling between them. Neither choice is permanent and plenty of systems migrate from one to the other as they grow.

---

## 4. Real Benefits Of Going Event Driven

Most of these benefits should sound familiar by now since they are the same reasons covered back in the why Kafka topic just applied at the architecture level rather than the tool level.

Services can be deployed independently since nobody is waiting synchronously on anybody else. A slow or briefly failing service does not cascade into blocking every other service the way a chain of direct calls can.

New capabilities can be added by writing a new consumer for an event that already exists rather than modifying every upstream service to know about the new capability.

### 4.1 Resilience Under Partial Failure

If the shipping service goes down for ten minutes in a request driven chain the whole order flow can fail outright. In an event driven design the order event is still sitting safely in Kafka and the shipping service simply catches up on everything it missed the moment it comes back online.

### 4.2 Teams Move At Their Own Pace

A team building a new fraud detection service does not need to coordinate a release with the checkout team. They subscribe to an event that already exists and ship on whatever schedule makes sense for their own work.

---

## 5. A Worked Example From Start To Finish

Abstract descriptions only go so far. Walking through one concrete scenario end to end makes every idea in this topic click into place together.

A customer places an order at a small online store built as five separate services. The order service the payment service the inventory service the shipping service and a notification service.

The order service writes one order placed event to Kafka the moment the order is confirmed. It does not call any of the other four services directly and it does not wait for any of them to respond.

The payment service independently reads that event and charges the customer's card. The inventory service reads the same event and decrements stock. Both of these happen at roughly the same moment without either service knowing the other exists.

The shipping service waits until it sees a payment succeeded event before it reads the original order event and prints a label. This is choreography in action. Shipping reacting to payment's event rather than the order service telling shipping directly what to do.

The notification service reads every event in this whole sequence and sends the customer a running status update at each step without any of the other four services needing to know a notification service even exists.

Five independent services. Zero direct calls between them. One shared sequence of events tying the whole story together. That is event driven architecture in its most concrete form.

---

## 6. Real Challenges Nobody Mentions Upfront

Event driven architecture is not free and skipping this section is exactly how teams end up surprised by problems six months into a project.

### 6.1 Eventual Consistency

![A timeline showing an order event written at time zero followed by the payment service reading it fifty milliseconds later and the shipping service reading it two hundred milliseconds later before all systems finally agree](../images/kafka-a-to-z-event-driven-architecture/1788759096870-6027604.png)

*For a brief window different parts of the system see different versions of reality. That window is usually tiny but it is never exactly zero.*

Because different consumers read the same event at different moments there is always a brief window where one part of the system knows about something and another part does not yet. This is called eventual consistency and it is a genuinely different mental model from a single database transaction that either fully happened or fully did not.

For most business events this window is small enough that nobody ever notices it in practice. The honest exception is a workflow where a customer expects to see the exact same state reflected everywhere the instant they act which needs careful design regardless of which architecture style you choose.

### 6.2 Debugging Across Many Services

When one order fails to ship correctly figuring out which of five independent services actually caused the problem is harder than stepping through one linear chain of direct calls. Good logging and tracing become far more important in an event driven system than in a simpler request driven one.

Many teams solve this by attaching a shared identifier to every event tied to one original order so every log line across every service can be traced back to the same underlying story even though no single service saw the whole picture at once.

### 6.3 Designing Events Well Is Its Own Skill

A poorly designed event that leaves out a field some future consumer needs can be painful to fix once dozens of consumers already depend on the old shape. Teams that go event driven quickly learn to think carefully about event design the same way they would think about a public API.

### 6.4 Schema Changes Ripple Outward

Removing a field or changing its meaning can silently break a consumer nobody remembered still existed. This exact problem is common enough across the industry that dedicated tooling for managing event schemas exists and gets covered later in this series.

---

## 7. Where Kafka Fits Into This Picture

Kafka is not the only way to build an event driven system but it has become the default backbone for one very practical reason. It gives every service the exact same shared durable log to publish events into and read events from.

![Kafka sitting at the center with an order service writing into it and payment shipping notification and inventory services all reading from it independently](../images/kafka-a-to-z-event-driven-architecture/1788759096926-111461281.png)

*This is the same shape from every earlier topic in this series just given its proper architectural name here.*

Every concept from earlier topics slots directly into this picture. Partitions let this backbone scale. Consumer groups let many services read independently. Retention lets a new service join later and replay history it missed. Event driven architecture is the name for the overall style and Kafka is very often the tool that makes it actually work in production.

This is exactly why this topic sits where it does in the series. Everything you learned about Kafka's mechanics up to now was quietly preparing you to recognize this bigger architectural pattern the moment you saw it named.

---

## 8. Quick Answers To The First Questions

#### 1. Do I need Kafka specifically to build an event driven system

No. The architectural style can be built on other tools including traditional messaging from the last topic. Kafka has simply become the most common choice because of the scale and replay properties covered throughout this series.

#### 2. Is event driven architecture always better than request driven

No. A simple checkout flow where a customer needs an immediate confirmation is often better served by a direct request that waits for an answer. Event driven shines once multiple independent systems need to react to the same happening.

#### 3. Can a system mix both styles together

Very commonly. A checkout might use a direct request to confirm payment succeeded while simultaneously emitting an event that shipping fraud and analytics all react to independently.

#### 4. Is choreography always simpler than orchestration

Simpler to start with yes. As a process grows more steps and more failure handling choreography can become harder to reason about than a single orchestrator that tracks the whole flow explicitly in one place.

#### 5. How do teams handle eventual consistency in practice

Often by designing the user experience around it honestly such as showing an order as processing for a moment rather than pretending every system already agrees instantly. Some systems also add reconciliation jobs that catch and correct any rare mismatch after the fact.

#### 6. Does event driven architecture require microservices

No. A single larger application can still publish and react to internal events. Microservices simply make the benefits of decoupling more visible since the services are already physically separated.

#### 7. What is the biggest mistake teams make going event driven for the first time

Skipping careful event design and treating an event like a quick internal detail rather than a contract other teams will build on. Once several consumers depend on an event's shape changing it safely takes real care.

#### 8. Do events need to be small

Not necessarily but a focused event describing one clear happening is usually easier for consumers to work with than a bloated event trying to carry everything any future consumer might ever want.

---

**Key Takeaways**

- Event driven architecture means services primarily announce what happened rather than directly calling each other and waiting for a response.
- Commands requests and events are three genuinely different message types and Kafka is built almost entirely around the event category.
- Choreography lets services react to each other in a chain with no central authority while orchestration puts one service in charge of the whole process.
- Going event driven brings real benefits like independent deployability but also real costs like eventual consistency and harder cross service debugging.
- Kafka has become the default backbone for event driven systems because its partitions consumer groups and retention directly support the style at scale.
- Request driven and event driven styles are not mutually exclusive and most real systems genuinely mix both depending on what each specific interaction actually needs.

