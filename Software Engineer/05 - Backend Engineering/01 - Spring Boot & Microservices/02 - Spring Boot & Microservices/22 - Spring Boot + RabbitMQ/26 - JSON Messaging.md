# JSON Messaging

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-json-messaging

*JSON messaging is the actual practice of using message conversion's mechanism giving human readable payloads inspectable directly from the management UI.*

![Message conversion explained the mechanism with json messaging as the actual practice of using it giving human readable payloads inspectable from the management ui](../images/spring-boot-microservices-a-to-z-json-messaging/1788161675414-484540522.png)

---

## 1. What is JSON Messaging?

JSON messaging is the practice of publishing RabbitMQ messages as json rather than any binary format.

It carries no enforced schema unlike Avro from Module 21 meaning field names and types must be agreed manually by teams.

It is easily inspected through the RabbitMQ management console making debugging straightforward.

> 💡 **Definition**
> 
> JSON messaging is the practice of using json as a RabbitMQ message's wire format giving human readable payloads at the cost of any enforced schema.

---

## 2. Why JSON Messaging Matters

Readable payloads dramatically simplify debugging compared to opaque binary formats that require special tooling to inspect.

Json's ubiquity also makes it the natural default choice for interoperability across teams and languages.

### What JSON Messaging Provides

- Human readable payloads inspectable without special tooling
- Broad interoperability across languages and frameworks
- Simple debugging directly through the management console
- No schema registry infrastructure required unlike Avro

---

## 3. Analogy: A Handwritten Note

Picture a handwritten note passed between coworkers where anyone who picks it up can read it immediately and no special decoder is ever needed to understand it.

> 💡 **Analogy**
> 
> A handwritten note passed between coworkers means anyone who picks it up can read it immediately. No special decoder is ever needed to understand it unlike an encoded message. Json messaging gives that exact same immediate readability.

![A handwritten note passed between coworkers with anyone who picks it up able to read it immediately and no special decoder ever needed to understand it](../images/spring-boot-microservices-a-to-z-json-messaging/1788161676039-561069347.png)

---

## 4. Core Concepts

A few core ideas define exactly how json messaging behaves in practice.

### 4.1 No Enforced Schema

Json messaging carries no enforced schema unlike Avro from Module 21.

### 4.2 Manually Agreed Field Structure

Field names and types must be agreed manually by teams rather than enforced automatically.

### 4.3 Easily Inspected

Json payloads are easily inspected through the RabbitMQ management console without any decoding tools.

![Core json messaging ideas including no enforced schema unlike avro from module 21 field names and types must be agreed manually by teams and easily inspected through the RabbitMq management console](../images/spring-boot-microservices-a-to-z-json-messaging/1788161676677-774743224.png)

---

## 5. How It Works

A content type header marks the message as json letting any tooling correctly interpret its payload.

1. A producer serializes a POJO to json via Jackson
2. The content type header is set to application/json
3. Operators can read the payload directly in the management UI
4. The consumer deserializes it back into its own matching POJO

![Producer serializing a pojo to json via jackson with content type header set to application json operators reading the payload directly in the management ui and consumer deserializing back into its own matching pojo](../images/spring-boot-microservices-a-to-z-json-messaging/1788161677443-530816889.png)

---

## 6. Architecture & Components

Json messaging builds directly on top of the message conversion mechanics from the previous topic.

- Jackson2JsonMessageConverter as what performs the actual json serialization
- Content type header as application/json marking the wire format
- Management UI as what lets operators inspect payloads directly
- Shared POJO contracts as the manually agreed schema replacement

| Format Choice | Tradeoff |
|---|---|
| Json payloads | Larger than compact binary formats but the tradeoff is accepted for readability and simplicity |
| Avro from Module 21 instead | Smaller and schema enforced but less immediately readable |

---

## 7. Setup & Configuration

Json messaging relies on the exact same Jackson2JsonMessageConverter configuration as message conversion generally.

**java**

```java
@Bean
public Jackson2JsonMessageConverter messageConverter() { Jackson2JsonMessageConverter converter = new Jackson2JsonMessageConverter(); converter.setCreateMessageIds(true); return converter;
}
```

This exact bean enables json based conversion while also assigning a unique message id to every published message.

---

## 8. Basic Implementation

Publishing a plain POJO automatically produces a readable json payload.

**java**

```java
public void publishOrderCreated(OrderPlacedMessage message) { rabbitTemplate.convertAndSend("order.exchange", "order.created", message);
}
```

This exact call produces a json payload readable directly in the RabbitMQ management console.

---

## 9. Advanced Concepts

Choosing json versus Avro depends on how much a team values readability against compactness and schema enforcement.

### 9.1 JSON Payloads

Json payloads are larger than compact binary formats but the tradeoff is accepted for readability and simplicity.

### 9.2 Avro

Avro from Module 21 instead is smaller and schema enforced but less immediately readable.

![Json payloads being larger than compact binary formats but tradeoff accepted for readability and simplicity compared to avro from module 21 instead being smaller and schema enforced but less immediately readable](../images/spring-boot-microservices-a-to-z-json-messaging/1788161678159-591049652.png)

---

## 10. Practical / Real-World Usage

A support team debugging a stuck order message shows exactly why json readability matters operationally.

- The support team debugs a stuck order message
- They open the management UI and read the payload directly
- No special tooling is needed to understand what went wrong
- The issue is diagnosed in minutes rather than requiring a custom decoder

![Support team debugging a stuck order message opening the management ui and reading the payload directly so no special tooling is needed to understand what went wrong](../images/spring-boot-microservices-a-to-z-json-messaging/1788161678967-116014248.png)

---

## 11. Error Handling & Troubleshooting

Most json messaging related issues trace back to a field structure mismatch since there is no enforced schema to catch it earlier.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field silently appears null after deserialization | Producer and consumer POJOs have mismatched field names | Align field names and types explicitly across services |
| A breaking field change reaches production unnoticed | No schema enforcement exists to catch it automatically | Adopt disciplined manual review or consider Avro for stricter guarantees |
| Payload appears as raw bytes rather than readable text in the UI | Content type header not set correctly to application/json | Verify the message converter sets the content type header properly |
| Inconsistent date or number formatting across services | Different Jackson configurations across producers and consumers | Standardize Jackson serialization settings across the whole system |

> **Note**
> 
> Json messaging's lack of enforced schema puts the full burden of field agreement on team discipline rather than tooling.

---

## 12. Testing Performance & Security

### Testing

Verify a published json payload deserializes correctly into every consuming service's own POJO.

### Performance

Json's larger payload size compared to Avro generally remains acceptable for most application messaging workloads.

### Security

Json messaging introduces no new security surface beyond the standard message converter mechanics from the previous topic.

---

## 13. Best Practices

- Document shared json contracts explicitly across every team
- Standardize Jackson serialization settings across the whole system
- Use the management console actively for debugging stuck or failed messages
- Consider Avro when schema enforcement matters more than readability
- Version payload classes carefully following schema evolution principles from Module 21

### Key Takeaway

1. Json messaging gives human readable payloads easily inspected in the management console
2. It carries no enforced schema unlike Avro from Module 21
3. Field structure agreement relies on team discipline rather than tooling
4. It remains the practical default for readability and cross language interoperability

