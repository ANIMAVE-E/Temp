# Message

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-message

*A message is the actual unit of data sent through the broker structured as headers carrying metadata alongside a body carrying the real payload.*

![Data needing to cross the broker with a message as the actual unit transmitted structured as headers plus body](../images/spring-boot-microservices-a-to-z-message/1788112218733-957153829.png)

---

## 1. What is a Message?

A message is the concrete unit of data transmitted through the broker of this module.

It is structurally similar to the event object carrying a fact for something to react to but now serialized into bytes to cross the network.

A typical message has two parts headers carrying metadata such as an id timestamp and routing information alongside a body carrying the actual payload.

How this message gets created and received is covered fully in the producer and consumer topics right after this one.

> 💡 **Definition**
> 
> A message is the concrete unit of data sent through a broker structured as headers carrying metadata alongside a body carrying the actual payload.

---

## 2. Why Understanding The Message Structure Matters

A broker needs enough metadata to route and process a message correctly without needing to inspect the actual payload deeply.

Understanding this two part structure clarifies exactly what data belongs in headers versus what belongs in the body.

### What A Well Structured Message Provides

- Metadata the broker can use for routing without inspecting the payload
- A clear separation between operational metadata and actual business data
- A structure that mirrors the event object from the previous module
- The foundation for producer and consumer covered as the next two topics

---

## 3. Analogy: A Physical Letter With An Envelope

Think of a message like a physical letter with an envelope carrying the address postmark and sender information as headers alongside the actual letter contents inside acting as the body.

> 💡 **Analogy**
> 
> A postal worker can route a letter correctly just by reading the envelope without ever opening it. A message plays that exact same role letting a broker route it correctly using only its headers without needing to inspect the actual payload inside.

![A physical letter with an envelope carrying address postmark and sender alongside the actual letter contents inside](../images/spring-boot-microservices-a-to-z-message/1788112219288-633042015.png)

---

## 4. Core Concepts

A few core ideas define exactly how a message is structured.

### 4.1 Headers Carry Metadata

Headers typically carry a message id a timestamp content type and routing information the broker relies on.

### 4.2 Body Carries The Payload

The body carries the actual business data the receiving service needs to react to.

### 4.3 Similar To The Event Object

A message plays structurally the same fact carrying role as the event object though it must cross a genuine network boundary.

![Core message ideas including headers carry metadata body carries the payload and similar to the event object](../images/spring-boot-microservices-a-to-z-message/1788112219852-343970902.png)

---

## 5. How It Works

Application data becomes a complete message once it is serialized and given the necessary headers.

1. Application data is ready to send to another service
2. That data is serialized into bytes to cross the network
3. Headers describing the message are attached alongside it
4. The complete message is sent to the broker as one unit

![Application data serialized into bytes with headers attached and sent to the broker as one complete message](../images/spring-boot-microservices-a-to-z-message/1788112220435-845459239.png)

---

## 6. Architecture & Components

The message sits at the exact center of everything covered throughout this module.

- The broker as where a message is sent to and read from
- Producer covered in the next topic as what creates a message
- Consumer covered after that as what receives a message
- Serialization covered later in this module for the exact byte format of the body

| Concept | Scope |
|---|---|
| Event object | Stays in process as a live Java object |
| Message | Crosses the network as serialized bytes plus headers |

---

## 7. Setup & Configuration

A message is typically constructed with explicit headers and a body before being sent to the broker.

**java**

```java
Message<String> message = MessageBuilder.withPayload(orderJson).setHeader("eventType", "OrderPlaced").build();
```

This constructs a message with an explicit header identifying the event type alongside the actual order data serialized as its body.

---

## 8. Basic Implementation

A message payload commonly mirrors the exact same fields already designed for a custom event.

**java**

```java
public class OrderPlacedMessage { private final Long orderId; private final Long customerId;
}
```

This body carries exactly the same kind of deliberately sized payload for custom events applying the exact same design principles across a real network boundary.

---

## 9. Advanced Concepts

The event object and a message differ in one crucial respect worth understanding clearly.

### 9.1 The Event Object Stays In Process

The event object stays entirely in process as a live Java object never needing to be serialized.

### 9.2 A Message Must Cross The Network

A message crosses the network which means it must be serialized into bytes covered fully in the dedicated serialization topic later in this module.

![The event object staying in process as a live Java object compared to a message crossing the network requiring serialization to bytes](../images/spring-boot-microservices-a-to-z-message/1788112221001-665209790.png)

---

## 10. Practical / Real-World Usage

An order placed fact shows exactly how it becomes a real message ready to send.

- The order placed fact is ready to share with another service
- A message is built with headers identifying it and a JSON body carrying the order details
- That message is sent to the broker
- The inventory service consumes it as its own separate process

![An order placed fact built into a message with headers and a JSON body sent to the broker for the inventory service to consume](../images/spring-boot-microservices-a-to-z-message/1788112221567-886656113.png)

---

## 11. Error Handling & Troubleshooting

Most message related problems come from missing headers or a payload sized incorrectly.

| Problem | Likely Cause | Fix |
|---|---|---|
| The broker cannot route a message correctly | A required routing header is missing | Include the necessary routing headers as covered in the setup section |
| A consumer cannot deserialize the payload | The body format does not match what the consumer expects | Align serialization format as covered later in the dedicated serialization topic |
| Consumers make extra calls just to get missing context | The payload is too minimal similar to the risk for custom events | Include the fields listeners need in the payload |
| A message carries far more data than any consumer uses | The payload is oversized similar to the risk for custom events | Trim the payload to needed fields |

> **Note**
> 
> Design a message payload with the exact same goldilocks zone thinking for custom events. Too little forces extra lookups while too much wastes bandwidth and couples consumers unnecessarily.

---

## 12. Testing Performance & Security

### Testing

Verify a message's headers and body carry exactly the metadata and payload a consumer needs.

### Performance

A well sized message body avoids unnecessary network overhead which matters more at scale than it does for the in process event object.

### Security

Avoid including sensitive data directly in a message body since it now travels across the network and may be visible to broker administrators or monitoring tools.

---

## 13. Best Practices

- Keep headers focused on metadata the broker needs for routing
- Keep the body focused on the actual payload a consumer needs
- Apply the same payload sizing discipline for custom events
- Avoid embedding sensitive data directly in a message body
- Design message shape consistently across a codebase for predictability

### Key Takeaway

1. A message is the concrete unit of data transmitted through a broker
2. It carries headers for metadata and a body for the actual payload
3. It is structurally similar to the event object but must cross the network
4. It sets up producer and consumer covered as dedicated topics right after this one

