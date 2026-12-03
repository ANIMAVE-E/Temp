# Command Message and Message Envelope

*Master High Level Design › Messaging Systems*

Source: https://algorithmxlr8.io/hld/command-message-and-envelope

A turmeric trading platform in Nizamabad connects farmers with buyers and cold storage warehouses. When a buyer places an order the platform reserves space in a cold store and later bills the buyer. Several services talk to each other through RabbitMQ.

In the early days every message was a plain JSON body such as lot 4411 and 120 bags. One day a developer published the reserve storage message on a shared topic so a new reporting service could see it. But two warehouse services were also subscribed and each one reserved space. A single order of 120 bags blocked 240 bags of space for a week during peak harvest. Later a payout went wrong and nobody could trace which order had caused it because the messages carried no ids at all.

The team fixed two things. First they named every message as either a **command** or an **event** and routed each kind correctly. Commands go to exactly one owner and events go to anyone interested. Second they wrapped every message in a standard **envelope** with a message id and type and version and correlation id. Double reservations stopped and any payout can now be traced back to its order in seconds.

![The order service sends the command ReserveStorage to a queue owned by cold storage so the cold storage service is the only handler while the grading service publishes the event LotGraded to a topic that feeds the pricing service and the farmer app and analytics](../images/command-message-and-envelope/kinds.png)

*Commands have one handler and events have many listeners*

This topic explains **command messages** and the **message envelope**. You will learn how commands differ from events and documents and how to route each one. You will also learn what belongs in an envelope and how correlation and causation ids make tracing possible. Finally you will see standards such as CloudEvents and the common mistakes teams make.

---

## 1. Three Kinds of Messages

Enterprise Integration Patterns names three kinds of messages by intent.

| Kind | Intent | Naming | Receivers |
|---|---|---|---|
| Command | Ask someone to do something | Imperative such as ReserveStorage | Exactly one owner |
| Event | Announce that something happened | Past tense such as LotGraded | Zero or more listeners |
| Document | Hand over data without saying what to do | A noun such as LotDetails | Whoever asked or subscribed |

The difference is not the format. All three can be JSON with similar fields. The difference is the promise. A command expects action and may be refused. An event states a fact that already happened and cannot be refused.

> 💡 **Think of an Office Notice Board and a Task Slip**
> 
> A manager hands a task slip to one clerk saying please prepare the invoice for order 552. That slip is meant for one person. If it were pinned on the notice board three clerks might prepare the same invoice.
> 
> Later the clerk pins a note on the board saying invoice 552 has been sent. Anyone who cares can read it. Accounts updates its books and the dispatch team plans the delivery. The clerk does not need to know who reads it.
> 
> **The task slip is a command and the notice is an event. Each needs its own route to work properly.**

---

## 2. Command Messages

A command is a request for one service to change its own state.

- **One owner:** only the warehouse service may reserve space so only it receives ReserveStorage.
- **Point to point:** commands travel on a queue that the owner consumes.
- **Can fail or be refused:** the store may be full so the sender must handle a rejection.
- **Often has a reply:** the sender wants to know the outcome.
- **Needs idempotency:** a retried command must not reserve space twice.
- **Can expire:** a reservation request that is ten minutes old may no longer be wanted.

### 2.1 Request and Reply

When a command needs an answer the sender adds two things to the envelope. A **reply to** address says where the answer should go. A **correlation id** lets the sender match the answer with its request. The receiver copies the correlation id into the reply and sends it to the reply address. This keeps the call asynchronous while still giving the sender an outcome.

---

## 3. Event Messages

An event is a fact. The sender publishes it and moves on.

- **Past tense names:** LotGraded and StorageReserved and PaymentReceived.
- **Publish subscribe:** events go to a topic or exchange with any number of subscribers.
- **No reply expected:** the publisher does not wait for anyone.
- **Cannot be refused:** a subscriber may ignore an event but cannot undo the fact.
- **Producer does not know consumers:** new subscribers can join without changes upstream.

Events also make a good audit trail. Because each one records a fact with a time it can be stored and replayed later to rebuild state or feed a new report. The **Message Retention** topic explains how long such events can be kept.

Events reduce coupling because the publisher has no list of receivers. Commands increase coupling because the sender must know who owns the action. Both are useful. Use a command when you need something done and an event when you want to tell the world what you did. The **Fan-Out and Fan-In** topic shows how events reach many consumers.

---

## 4. When the Kinds Get Mixed Up

Most messaging bugs of this type come from treating one kind as another.

| Mistake | What Goes Wrong |
|---|---|
| Command on a shared topic | Several services act on it and the work happens twice |
| Event named like a command | Readers think they must act on CreateInvoice |
| Command named like an event | InvoiceCreated is sent before the invoice exists |
| Event that expects a reply | Publisher waits for listeners it should not know about |
| Commands sent to many services in turn | Sender becomes a hidden orchestrator |

A simple naming rule prevents most of these bugs. Commands use a verb first and events use past tense. Code reviews can then catch a mix up just by reading the message name.

---

## 5. The Message Envelope

An envelope separates information about the message from the business data inside it.

![The envelope header holds message id m7781 and type ReserveStorage and version 2 and correlation id order552 and causation id m7770 and reply to storage replies queue and sent at 10:42:05 and expires after 5 minutes while the body holds lot 4411 and 120 bags of turmeric for buyer 2093](../images/command-message-and-envelope/envelope.png)

*Header fields describe the message and the body carries the business data*

| Field | Purpose |
|---|---|
| Message id | Unique id for deduplication and logging |
| Type | Name of the command or event so handlers can route it |
| Version | Schema version of the body |
| Correlation id | Ties every message of one business flow together |
| Causation id | Id of the message that directly caused this one |
| Reply to | Where a reply should be sent |
| Timestamp | When the message was created |
| Expiry | When the message should no longer be processed |
| Source | Which service sent it |
| Content type | How the body is encoded such as JSON or Avro |

Consumers can route and filter and deduplicate by reading only the header. They do not need to parse the body until they know they want it. The **Inbox Pattern** topic uses the message id to skip repeats.

---

## 6. Correlation and Causation

Two ids make distributed flows traceable.

![The order service sends command m1 ReserveStorage with correlation order552 to the cold storage service which replies with m2 StorageReserved caused by m1 and then sends event m3 StorageReserved caused by m1 to the billing service and the correlation id order552 ties all three messages together](../images/command-message-and-envelope/trace.png)

*Correlation groups a flow and causation links each step to its parent*

- **Correlation id:** the same value on every message in one business flow. Search logs for order552 and you see the whole story.
- **Causation id:** the message id of the direct parent. Following causation ids rebuilds the tree of what caused what.
- **Rule for new messages:** copy the incoming correlation id and set causation to the incoming message id.

With both ids a support engineer can answer the question of why a buyer was billed twice. They follow the causation chain from each bill back to the command that started it. Tracing tools use the same idea with trace ids and span ids. The **Distributed Tracing** topic explains them.

---

## 7. Standard Envelopes

You do not have to invent your own envelope.

| Standard | Fields |
|---|---|
| CloudEvents | id and source and type and specversion and time and subject and datacontenttype and dataschema |
| AMQP message properties | message id and correlation id and reply to and expiration and type and timestamp and content type |
| Kafka record headers | Free form key value pairs that teams fill with their own envelope fields |
| HTTP headers for webhooks | Event id and event type and signature and delivery time |

CloudEvents is a CNCF specification supported by many cloud services and SDKs. It works across HTTP and Kafka and AMQP so an event keeps the same envelope as it moves between systems. RabbitMQ exposes the AMQP properties directly so teams often map their envelope fields onto them.

---

## 8. Header or Body

Deciding where a field belongs keeps messages clean.

| Put in the Header | Put in the Body |
|---|---|
| Ids and type and version | Business data such as lot and bags and price |
| Routing hints such as tenant or region | Details only the handler needs |
| Tracing ids | Large or sensitive fields |
| Signature and content type | Anything that changes with the business schema |

Keep headers small because brokers often limit their size and copy them into logs. Never put secrets or personal data in headers. A signature in the header lets receivers check that the body was not changed in transit. The **Claim Check Pattern** topic shows how to keep heavy data out of the body as well.

---

## 9. Versioning Through the Envelope

The type and version fields let a consumer choose the right parser.

- **Same type and new version:** a compatible change such as an added optional field.
- **New type name:** a breaking change such as ReserveStorageV2 with a different meaning.
- **Upcasting:** consumers convert old versions to the newest shape when reading.
- **Schema registry:** the version or schema id in the header points to the exact schema.

The **Schema Registry and Schema Evolution** topic explains which changes are safe and how a registry enforces them.

---

## 10. A Worked Example

Here is the Nizamabad platform after the change.

> 💡 **Dry Run**
> 
> - **Volume:** about 80,000 messages a day at harvest peak.
> - **Commands:** ReserveStorage and ReleaseStorage and ChargeBuyer each go to one queue owned by one service.
> - **Events:** LotGraded and StorageReserved and PaymentReceived go to topic exchanges.
> - **Before:** one command on a shared topic was handled by two warehouses. 120 bags became 240 bags of blocked space for a week.
> - **Envelope:** every message carries message id and type and version and correlation id and causation id and timestamp.
> - **Header size:** about 300 bytes on top of a body of about 600 bytes.
> - **Deduplication:** handlers record message ids so about 400 redelivered messages a day are skipped.
> - **Expiry:** reservation commands older than 5 minutes are dropped and the order service is told to retry.
> - **Tracing:** a disputed payout is traced from bill to order in under a minute instead of half a day.

| Measure | Plain Bodies | Commands and Envelopes |
|---|---|---|
| Double reservations | Happened during peak | None |
| Time to trace a payout | About half a day | Under a minute |
| Duplicate handling | Not possible without ids | About 400 skipped a day |
| Extra bytes per message | None | About 300 |

---

## 11. Real World Examples

These ideas appear across messaging frameworks.

| Example | Use |
|---|---|
| NServiceBus | Separates commands sent to one endpoint from events published to many |
| MassTransit | Wraps messages in an envelope with ids and addresses and message types |
| CloudEvents with Knative and Azure Event Grid | Standard envelope for events across systems |
| Axon Framework | Distinct command bus and event bus for CQRS systems |
| Stripe webhooks | Each event has an id and type and creation time in a standard wrapper |

---

## 12. Common Mistakes

These mistakes lead to duplicate work or lost context.

- **Publishing commands to topics:** more than one handler acts.
- **Unclear names:** nobody can tell a command from an event.
- **No message id:** duplicates cannot be detected.
- **No correlation id:** flows cannot be traced across services.
- **Business data in headers:** headers grow and leak into logs.
- **No version field:** consumers guess which format they are reading.
- **Ignoring expiry:** stale commands act on old decisions.

---

## 13. Questions Interviewers Ask

These questions test whether you understand message intent and metadata.

- **What is a command message?** A request for one owner to perform an action that may fail or be refused.
- **What is an event message?** A past tense fact published to any number of listeners.
- **How do you route each?** Commands on a queue owned by one service and events on a topic.
- **What is a message envelope?** A standard header around the body with ids and type and version and routing data.
- **What is a correlation id?** A value shared by every message in one business flow.
- **What is a causation id?** The id of the message that directly caused this one.
- **What is CloudEvents?** A CNCF standard envelope for events across protocols.
- **What belongs in the header?** Metadata for routing and tracing and parsing but not business data.

> **Golden Rule**
> 
> Name every message by intent and route it accordingly. Wrap each one in an envelope with ids and type and version so it can be deduplicated and traced and parsed safely.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Command | Imperative with one owner on a queue |
| Event | Past tense fact on a topic |
| Document | Data handed over without instructions |
| Reply | Reply to address plus correlation id |
| Envelope | Metadata header around the body |
| Message id | Deduplication and logging |
| Correlation id | Same across one business flow |
| Causation id | Parent message id |
| Version | Lets consumers pick the parser |
| Expiry | Drop stale commands |
| CloudEvents | Standard event envelope |
| Headers | Small and no secrets |
