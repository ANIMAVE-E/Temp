# Message Conversion

*Spring Boot & Microservices › Spring Boot + RabbitMQ*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-22-spring-boot-rabbitmq/spring-boot-microservices-a-to-z-message-conversion

*Message conversion goes deeper into how the converter RabbitTemplate mentioned briefly works translating java objects to and from AMQP byte bodies.*

![RabbitTemplate mentioned a converter briefly with message conversion going deeper into how that works translating java objects to and from amqp byte bodies](../images/spring-boot-microservices-a-to-z-message-conversion/1788161597625-867069215.png)

---

## 1. What is Message Conversion?

Message conversion is the process of translating a plain Java object into an AMQP message's byte body and back again.

SimpleMessageConverter handles strings and Serializable objects using Java native serialization.

Jackson2JsonMessageConverter instead handles arbitrary POJOs by serializing them to json.

> 💡 **Definition**
> 
> Message conversion is the mechanism by which a MessageConverter translates a plain Java object into an AMQP message's byte body on the producer side and back on the consumer side.

---

## 2. Why Message Conversion Matters

Without a message converter application code would need to manually serialize every object before publishing and deserialize every payload on receipt.

The right converter choice also determines whether other services written in different languages can read a given message.

### What Message Conversion Provides

- Automatic serialization and deserialization without manual byte handling
- A pluggable strategy letting an application choose its wire format
- Interoperability across languages when a text based format is chosen
- Consistent behavior across every producer and consumer using the same converter

---

## 3. Analogy: A Translator At An International Conference

Picture a translator at an international conference where speech is converted into a format every listener understands and neither side ever needs to know the other language directly.

> 💡 **Analogy**
> 
> A translator at an international conference converts speech into a format every listener understands. Neither side ever needs to know the other language directly since the translator handles that entirely. A message converter plays that exact same role between application code and the wire format.

![A translator at an international conference with speech converted into a format every listener understands and neither side ever needing to know the other language directly](../images/spring-boot-microservices-a-to-z-message-conversion/1788161598688-918232039.png)

---

## 4. Core Concepts

A few core ideas define exactly how message conversion behaves.

### 4.1 SimpleMessageConverter

SimpleMessageConverter handles strings and Serializable objects using Java native serialization.

### 4.2 Jackson2JsonMessageConverter

Jackson2JsonMessageConverter instead handles arbitrary POJOs by serializing them to json.

### 4.3 Same Converter On Both Sides

The same converter must be used on both producer and consumer sides for correct deserialization.

![Core message conversion ideas including simple message converter handles strings and serializables jackson2 json message converter handles arbitrary pojos and same converter must be used on both producer and consumer sides](../images/spring-boot-microservices-a-to-z-message-conversion/1788161600151-288615763.png)

---

## 5. How It Works

A message converter runs transparently on both the producer and consumer sides of a publish.

1. The application passes a plain Java object to convertAndSend
2. The message converter serializes it into a byte body plus headers
3. The broker transports those bytes unchanged
4. The consumer side converter deserializes it back into a Java object

![Application passing a plain Java object to convert and send with message converter serializing it into a byte body plus headers broker transporting those bytes unchanged and consumer side converter deserializing it back into a Java object](../images/spring-boot-microservices-a-to-z-message-conversion/1788161601169-138090671.png)

---

## 6. Architecture & Components

Message conversion plugs directly into RabbitTemplate and the listener container factory together.

- MessageConverter interface as the pluggable abstraction
- SimpleMessageConverter as the Java native serialization default
- Jackson2JsonMessageConverter as the common json based alternative
- Content type header as what identifies the wire format used

| Converter Choice | Tradeoff |
|---|---|
| Java serialization based converter | Ties consumers to Java only limiting interoperability across different languages |
| Json based converter instead | Readable by consumers written in any language |

---

## 7. Setup & Configuration

A Jackson2JsonMessageConverter bean is set on both the RabbitTemplate and the listener container factory.

**java**

```java
@Bean
public Jackson2JsonMessageConverter messageConverter() { return new Jackson2JsonMessageConverter();
} @Bean
public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(ConnectionFactory connectionFactory, Jackson2JsonMessageConverter messageConverter) { SimpleRabbitListenerContainerFactory factory = new SimpleRabbitListenerContainerFactory(); factory.setConnectionFactory(connectionFactory); factory.setMessageConverter(messageConverter); return factory;
}
```

This exact configuration ensures both producing and consuming use the exact same json based converter.

---

## 8. Basic Implementation

Once configured a listener method receives an already deserialized Java object directly.

**java**

```java
@RabbitListener(queues = "order.processing.queue")
public void onOrderCreated(OrderPlacedMessage message) { inventoryService.reserveStock(message.getOrderId());
}
```

This exact method receives a fully deserialized OrderPlacedMessage instance without any manual parsing.

---

## 9. Advanced Concepts

Choosing between Java native serialization and json based conversion shapes exactly which consumers can read a message.

### 9.1 Java Serialization

A Java serialization based converter ties consumers to Java only limiting interoperability across different languages.

### 9.2 JSON Based Converter

A json based converter instead is readable by consumers written in any language.

![Java serialization based converter tying consumers to Java only limiting interoperability across different languages compared to json based converter instead readable by consumers written in any language](../images/spring-boot-microservices-a-to-z-message-conversion/1788161602134-975542971.png)

---

## 10. Practical / Real-World Usage

The order platform having services in multiple languages shows exactly why converter choice matters.

- The order platform has services in multiple languages
- Jackson2JsonMessageConverter is chosen for interoperability
- Python and Java services both read the exact same messages
- No language specific serialization format locks any team in

![Order platform having services in multiple languages with jackson2 json message converter chosen for interoperability so python and java services both read the exact same messages](../images/spring-boot-microservices-a-to-z-message-conversion/1788161602967-611749563.png)

---

## 11. Error Handling & Troubleshooting

Most message conversion related issues trace back to a mismatched converter between producer and consumer.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization fails on message receipt | Producer and consumer using different converters | Ensure both sides configure the exact same MessageConverter |
| Non Java services cannot read published messages | A Java serialization based converter was used | Switch to a json based converter for cross language interoperability |
| Unexpected fields appear missing after deserialization | A target class mismatch between producer and consumer payload types | Verify both sides reference compatible payload classes |
| Content type header missing or incorrect | A custom converter not setting the content type properly | Verify the converter sets an accurate content type header |

> **Note**
> 
> A mismatched message converter between producer and consumer is one of the most common causes of silent deserialization failures.

---

## 12. Testing Performance & Security

### Testing

Verify a published object round trips correctly through serialization and deserialization without any field loss.

### Performance

Json based conversion typically carries slightly more overhead than Java native serialization but offers far better interoperability.

### Security

Java native serialization based converters carry the exact same deserialization security risks discussed in earlier modules and should generally be avoided.

---

## 13. Best Practices

- Prefer Jackson2JsonMessageConverter over Java native serialization for most use cases
- Keep converter configuration consistent across every producer and consumer
- Avoid Java serialization based converters due to their known security risks
- Version payload classes carefully to avoid breaking deserialization
- Document the chosen wire format explicitly for cross team clarity

### Key Takeaway

1. Message conversion translates Java objects to and from AMQP byte bodies
2. SimpleMessageConverter and Jackson2JsonMessageConverter are the two common choices
3. Producer and consumer must use matching converter configuration
4. Json based conversion offers far better cross language interoperability

