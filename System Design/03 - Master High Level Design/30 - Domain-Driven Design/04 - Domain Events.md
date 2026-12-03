# Domain Events

*Master High Level Design › Domain-Driven Design*

Source: https://algorithmxlr8.io/hld/domain-events

An electric scooter rental company in Shimla runs about 6,000 trips a day. When a rider ended a trip the Trip service did everything itself. It called Billing and then Loyalty and then the SMS vendor and then Maintenance and finally Analytics. Each call took about 200 ms so ending a trip took a full second on a good day.

Good days were not the problem. One evening the SMS vendor slowed down to 8 seconds. Riders at the Mall Road could not end their trips and the meter kept running. Some calls failed halfway so a rider was charged but received no receipt or got points without paying. Every new idea also meant changing the Trip service. When the fraud team wanted to check unusual trips they waited two weeks for a slot from the Trips team.

The team changed one thing. Ending a trip now saves the trip and records one fact called Trip Ended. Billing and Loyalty and Notifications and Maintenance each listen for that fact and do their own work. The Trip service does not know they exist. It answers in about 15 ms whatever the SMS vendor is doing. The fraud team added their check in two days without talking to the Trips team at all.

![The trip service ends the trip and records the fact Trip Ended which billing and loyalty and notifications and maintenance each receive and act on](../images/domain-events/overview.png)

*One fact is recorded and many independent reactions follow*

This topic explains **domain events**. You will learn what they are and how they differ from commands. You will also learn what an event should contain and how to name it. Finally you will see how to publish events reliably and how to build safe consumers and how to change an event over time.

---

## 1. What Is a Domain Event?

A domain event is a record of something important that happened in the business. It is named in the past tense in the language of the domain. Order Placed and Payment Received and Trip Ended are all domain events.

Three properties define an event. It is a **fact** so it cannot be refused because it has already happened. It is **immutable** so it never changes after it is written. It is **meaningful to the business** so an expert would nod on hearing it. A row updated in a table is not a domain event.

> 💡 **Think of a Railway Station Announcement**
> 
> The announcer says train 12011 has arrived on platform 3. That is a fact. The announcer does not know who is listening and does not wait for anyone to reply.
> 
> Passengers walk to the platform. Porters pick up their carts. A tea seller moves closer. Each person chooses a next step. New listeners can appear tomorrow and the announcer changes nothing.
> 
> **A domain event is that announcement. The publisher states what happened and each listener decides how to react.**

---

## 2. Why Domain Events Matter

Events change the direction of dependency. Instead of the Trip service knowing about everyone everybody who cares knows about Trip Ended.

| Benefit | What It Means | Shimla Example |
|---|---|---|
| Loose coupling | The publisher does not know its consumers | Trips never calls Billing |
| Easy extension | New consumers need no publisher change | Fraud check added in two days |
| Faster responses | Slow side work happens later | 15 ms instead of 1 second |
| Failure isolation | A slow consumer does not hurt the publisher | SMS delay no longer blocks riders |
| Business history | Events show what happened and when | A clear trail for any disputed trip |

Events also reveal hidden concepts in a design. In the workshops from the **What is Domain-Driven Design?** topic the team found that Battery Low and Scooter Parked Outside Zone were important facts that the old code had never named.

### 2.1 When a Direct Call Is Better

Events are not a replacement for every call. If the caller needs an answer before it can continue then use a direct request. Checking whether a rider has enough balance before starting a scooter must happen right now. Events suit the work that can follow a moment later. A good design usually has a short synchronous core with events around it.

---

## 3. Events and Commands

An event and a command look alike but they mean opposite things.

| Point | Command | Event |
|---|---|---|
| Meaning | A request to do something | A statement that something happened |
| Tense | Imperative such as End Trip | Past such as Trip Ended |
| Can be refused | Yes | No |
| Receivers | Exactly one handler | Zero or many listeners |
| Sender knows receiver | Yes | No |

If the sender needs a specific action to happen then it is a command. If the sender only reports a fact then it is an event. A message called Send Receipt on an event topic is really a command in disguise and it couples the sender to one idea of what comes next.

---

## 4. Naming and Structure

A clear name and a predictable shape make events easy to use for years. Both deserve careful thought.

### 4.1 Good Names

Use the business words and the past tense. Say what happened and not which data changed.

| Weak Name | Better Name | Why |
|---|---|---|
| Trip Updated | Trip Ended | States the real business change |
| Status Changed | Payment Failed | Readers learn what happened |
| Row Inserted | Rider Registered | Business language and not storage |
| Send Email | Receipt Requested | A fact and not an instruction |

### 4.2 What an Event Contains

| Field | Purpose | Example |
|---|---|---|
| Event id | Unique id used to detect repeats | e91 |
| Event type | What happened | trip.ended |
| Schema version | Lets consumers read old and new shapes | 2 |
| Aggregate id | The thing it happened to and the partition key | trip 7781 |
| Occurred at | When it really happened | 2026-10-31 18:04:11 |
| Payload | Facts that consumers need | Distance and duration and fare |
| Correlation id | Links related work across services | req 55a |

### 4.3 Thin and Fat Events

| Style | Contains | Strength | Weakness |
|---|---|---|---|
| Thin notification | Only ids | Small and private | Consumers must call back for details |
| Fat event | All the data consumers need | Consumers work alone even if the publisher is down | Larger and exposes more data |

Martin Fowler calls the fat style **event carried state transfer**. A good middle path is to include the stable facts most consumers need and leave out private detail. If every consumer calls back to fetch more then the event is too thin and the coupling has only moved.

---

## 5. Domain Events and Integration Events

Events inside a bounded context and events between contexts have different jobs. Many teams separate them.

![The trip aggregate raises a private domain event handled inside the Trips context which publishes a public integration event with a stable schema to a Kafka topic that the billing and loyalty contexts consume](../images/domain-events/layers.png)

*Private events stay inside and public events form a contract*

| Type | Audience | Can Change Freely | Delivery |
|---|---|---|---|
| Domain event | Inside one context | Yes | Often in the same process |
| Integration event | Other contexts | No because it is a public contract | Broker such as Kafka |

This split protects your internal model. The Trips team can reshape its aggregate as it likes while the public Trip Ended schema stays stable. Treat public events as carefully as any public API.

---

## 6. Publishing Reliably

Saving data and publishing an event are two separate steps. If the service crashes between them then the trip ends but nobody hears about it. This is the dual write problem from the **Database per Service** topic.

![The trip service saves the trip and event in one transaction then an outbox relay reads unpublished events and sends Trip Ended with id e91 through Kafka to Billing which charges and remembers the id and then skips the same event when it arrives again after a retry](../images/domain-events/publish.png)

*The outbox publishes safely and the consumer ignores repeats*

1. Save the aggregate and the event row in the same local transaction.
2. A relay or a CDC tool such as Debezium reads the new event rows.
3. It publishes them to the broker and marks them as sent.
4. If it crashes before marking one it will publish that event again.

So delivery is **at least once**. Duplicates are normal and consumers must expect them. The **Message Delivery Semantics** topic explains why exactly once delivery across systems is so hard.

### 6.1 Keeping Order

Events for one aggregate must usually be read in order. Trip Started must come before Trip Ended. Use the aggregate id as the partition key so that all events for one trip land in one Kafka partition. Order across different trips does not matter and is not guaranteed.

---

## 7. Building Safe Consumers

Most event bugs appear on the consumer side.

| Problem | Answer |
|---|---|
| Same event arrives twice | Store processed event ids and skip repeats |
| Event arrives out of order | Compare the sequence number or ignore stale versions |
| Handler keeps failing | Retry with backoff and then move it to a dead letter queue |
| Consumer was down for hours | Read from its last offset and catch up |
| Need to rebuild data | Replay old events from the log |

Do the processed id check and the business change in one transaction. Otherwise a crash between them can repeat or lose the work. The **Idempotency** and **Dead Letter Queues** topics cover these patterns in depth.

---

## 8. Changing an Event Over Time

Events live for a long time and consumers read them for years. A schema must change without breaking anyone.

- **Add fields only:** new optional fields are safe for older consumers.
- **Never reuse or rename a field:** add a new one and retire the old one slowly.
- **Version breaking changes:** publish trip.ended version 2 alongside version 1 until consumers move.
- **Use a schema registry:** it rejects incompatible changes before they ship.
- **Upcast old events:** convert old shapes to the new shape when reading history.

---

## 9. Events and Related Ideas

Three ideas are often mixed up.

| Idea | What It Is | Difference |
|---|---|---|
| Domain events | Business facts chosen on purpose | A design choice with business meaning |
| Event sourcing | Storing all state as a sequence of events | A storage method and not required for domain events |
| Change data capture | Streaming row changes from a database log | Technical changes and not business meaning |
| Event-driven architecture | Services react to events | The overall style that uses domain events |

You can use domain events with a normal relational database. Event sourcing is a separate decision that the **Event Sourcing** topic covers.

### 9.1 Watch Long Chains

When one event triggers another and that triggers more the flow of a business process becomes hard to see. Nobody can read one file and know what happens after a trip ends. For long flows with compensation use an orchestrator as described under sagas. Keep simple reactions as events. Good tracing helps too so carry a correlation id on each event.

---

## 10. A Worked Example

Here is the Shimla system in numbers.

> 💡 **Dry Run**
> 
> - **Before:** 5 synchronous calls at about 200 ms each make about 1 second per trip end.
> - **Bad evening:** the SMS vendor took 8 seconds so riders waited 8.8 seconds and many gave up.
> - **Partial failures:** about 0.5 percent of 6,000 trips or 30 a day ended half done.
> - **After:** saving the trip and the event in one transaction takes about 15 ms.
> - **Event delay:** the relay publishes in about 300 ms so Billing charges within about a second.
> - **Duplicates:** about 20 events a day arrive twice and the processed id check skips each one.
> - **Consumer outage:** Loyalty is down for 2 hours. About 1,000 events wait in Kafka and it catches up in about 3 minutes.
> - **Extension:** the fraud check subscribes to Trip Ended in two days with no change to Trips.
> - **New cost:** receipts can arrive a few seconds late and the team now runs Kafka and watches consumer lag.

| Measure | Direct Calls | Domain Events |
|---|---|---|
| Time to end a trip | About 1 second | About 15 ms |
| Effect of slow SMS | Riders stuck | Receipt arrives later |
| Half finished trips per day | About 30 | Close to zero |
| Adding a new reaction | About 2 weeks | About 2 days |
| Billing timing | Immediate | Within about a second |

---

## 11. Real World Examples

Many public platforms expose domain events directly to their customers.

| Platform | Example Events | How They Are Used |
|---|---|---|
| Stripe | invoice.paid and charge.refunded | Webhooks tell merchants what happened |
| Shopify | orders/create and orders/paid | Apps react to store activity |
| GitHub | push and pull_request | CI systems start builds |

Notice how these names read like business facts and how each provider versions its payloads with care. Their customers are consumers that nobody can force to change quickly.

---

## 12. Common Mistakes

These mistakes cost teams the benefits of events.

- **Publishing database changes as events:** consumers couple to your tables.
- **CRUD event names:** Trip Updated tells a reader nothing.
- **Commands disguised as events:** the publisher still decides what happens next.
- **Publishing before commit:** consumers react to something that was rolled back.
- **Non idempotent consumers:** a repeated event charges a rider twice.
- **Breaking schema changes:** a renamed field stops every consumer.
- **Hidden long chains:** nobody can explain the full business flow.
- **No monitoring of consumer lag:** a stuck consumer goes unnoticed for hours.

---

## 13. Questions Interviewers Ask

Domain events come up in DDD and in event driven design rounds. These answers cover the usual follow ups.

- **What is a domain event?** An immutable record of something important that happened in the business.
- **How is an event different from a command?** A command asks for something and can be refused while an event states a fact.
- **How do you publish events reliably?** Use a transactional outbox with a relay or CDC.
- **What delivery guarantee do you assume?** At least once so consumers must be idempotent.
- **How do you keep events in order?** Partition by aggregate id.
- **What are thin and fat events?** Thin events carry ids while fat events carry the data consumers need.
- **How do you change an event schema?** Add optional fields and version breaking changes and use a registry.
- **Is this the same as event sourcing?** No. Event sourcing stores state as events while domain events can sit on any database.

> **Golden Rule**
> 
> Announce facts in the language of the business and let others decide how to react. Save the event with the data and assume every event will arrive twice.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | An immutable business fact in past tense |
| Command | A request that can be refused |
| Event | A fact with zero or many listeners |
| Naming | Trip Ended and not Trip Updated |
| Must have | Event id and type and version and aggregate id |
| Thin or fat | Ids only or full data |
| Integration event | A public contract between contexts |
| Publishing | Transactional outbox |
| Delivery | At least once |
| Consumers | Idempotent with a dead letter queue |
| Order | Partition by aggregate id |
| Schema change | Add fields and version breaks |
