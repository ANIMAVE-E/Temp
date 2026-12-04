# Message Conversion

*Spring Boot & Microservices › Spring Cloud Stream*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-35-spring-cloud-stream/spring-boot-microservices-a-to-z-message-conversion-m35

*Message conversion is what turns a Java object into bytes on the way out and turns bytes back into a Java object on the way in.*

![A Java object passed through a message converter producing a byte array payload that is sent over the wire](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499863396-60004954.png)

---

## 1. What is Message Conversion?

Message conversion is the process of translating a Java object into a serialized wire format and back again.

Spring Cloud Stream applies conversion automatically based on the content type configured on a binding.

Functional bean code deals only with plain Java objects and never touches raw bytes directly.

> 💡 **Definition**
> 
> Message conversion is the mechanism Spring Cloud Stream uses to serialize an outbound payload into bytes and deserialize inbound bytes into a target Java type. It is driven by the content-type property configured per binding. A registered MessageConverter bean handles each supported format.

---

## 2. Why Message Conversion Matters

A broker only ever transports bytes so every message must be serialized before it leaves and deserialized after it arrives.

Without automatic conversion every functional bean would need to manually serialize and deserialize its own payloads.

### What Message Conversion Simplifies

- Functional beans working with plain Java types instead of raw byte arrays
- Consistent serialization format applied automatically across every binding
- Support for multiple formats such as JSON Avro and plain text through configuration alone
- Easy extension with a custom converter for a specialized format

---

## 3. Analogy: The Translator

An English speaker talks. A translator converts each sentence into French so the listener understands it.

> 💡 **Analogy**
> 
> A speaker never needs to learn French just to be understood by a French listener. A translator sits in between converting each sentence automatically. A message converter plays the same role between application code and the broker. The application speaks plain Java objects and the converter handles the translation into wire bytes.

![An English speaker talking through a translator to a French listener who understands the message in French](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499864375-331182328.png)

---

## 4. Core Concepts

The content type header on a binding decides which converter handles a given message.

### 4.1 Content Type Drives Converter Selection

A binding's configured content type such as application json or application avro determines which registered converter is used.

### 4.2 Built In Converters

Spring Cloud Stream ships with converters for JSON plain text byte arrays and Java serialization out of the box.

![A content type header selecting between JSON Avro and plain text formats each backed by its own message converter](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499865156-659173721.png)

---

## 5. How It Works

Conversion happens on both the outbound and inbound side of a binding.

1. A producer returns a plain Java object from a Supplier or Function
2. The binder checks the binding's configured content type
3. A matching converter serializes the object into bytes before sending it
4. On the consumer side the reverse happens converting bytes back into the declared parameter type

![A producer returning an object checking content type and serializing to bytes on one side while a consumer deserializes bytes back into a Java object on the other](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499865873-994686009.png)

---

## 6. Architecture & Components

Message conversion sits as a pluggable layer between functional beans and the binder's wire format.

- The content-type property configured per binding naming the desired format
- Registered MessageConverter beans each supporting one or more content types
- The default Jackson based converter handling application json out of the box
- Custom converter beans for specialized formats registered like any other Spring bean

| Content Type | Typical Converter |
|---|---|
| application/json | Jackson based converter using ObjectMapper |
| text/plain | Plain string converter with no transformation |
| application/avro | Schema based Avro converter |

---

## 7. Setup & Configuration

Content type is set per binding and defaults to application json when left unset.

**yaml**

```yaml
spring:
    cloud:
    stream:
      bindings:
        processOrder-in-0:
          destination: orders
          content-type: application/json
        processOrder-out-0:
          destination: processed-orders
          content-type: application/json
```

A registered custom converter bean automatically joins the pool of converters Spring Cloud Stream checks against the configured content type.

---

## 8. Basic Implementation

A Function bean stays completely unaware of serialization details since the framework applies conversion transparently.

**java**

```java
@Bean
public Function<OrderEvent, ProcessedOrderEvent> processOrder() {
    return order -> new ProcessedOrderEvent(order.getOrderId(), order.getAmount());
}
```

A custom converter bean can be registered when a format outside the built in set is required.

**java**

```java
@Bean
public MessageConverter customCsvConverter() {
    return new CsvMessageConverter();
}
```

---

## 9. Advanced Concepts

Schema based formats add an extra layer of contract enforcement on top of basic serialization.

### 9.1 Schema Based Formats

Avro and similar schema based formats validate a payload against a registered schema catching structural mismatches earlier than plain JSON would.

### 9.2 Converter Priority

When multiple converters could handle the same content type Spring Cloud Stream selects based on registration order so custom converters should be registered deliberately.

![A domain specific type registering a custom converter bean chosen by content type match with custom conversion applied](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499866654-473081372.png)

---

## 10. Practical / Real-World Usage

A standard JSON pipeline shows message conversion working transparently in the common case.

- An OrderEvent Java object is returned from application code
- The Jackson based converter serializes it into JSON bytes automatically
- The JSON bytes travel across the topic to the consumer side
- The same Jackson based converter deserializes those bytes back into an OrderEvent for the consumer

![An OrderEvent object serialized to JSON bytes by a Jackson converter then deserialized back into an OrderEvent for the consumer](../images/spring-boot-microservices-a-to-z-message-conversion-m35/1788499867288-711599850.png)

---

## 11. Error Handling & Troubleshooting

Conversion errors usually mean a mismatch between the declared content type and the real payload shape.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization exception on a valid looking message | The consumer's declared parameter type does not match the producer's payload structure | Align both sides on the exact same schema or class shape |
| Custom format silently falls back to default JSON handling | No matching converter was registered for the configured content type | Register a MessageConverter bean supporting that exact content type |
| Numbers or dates parse incorrectly across services | Different services use inconsistent Jackson configuration for date and number formatting | Standardize ObjectMapper configuration across producer and consumer services |
| Schema validation rejects an otherwise valid message | The producer's schema version does not match what the consumer expects | Align schema versions or add compatible schema evolution rules |

> **Note**
> 
> Content type defaults to application json when left unset so most teams never configure it explicitly until a non JSON format becomes necessary.

---

## 12. Testing Performance & Security

### Testing

Round trip a sample object through the configured converter directly in a unit test to catch serialization mismatches early.

### Performance

JSON conversion is convenient but heavier binary formats such as Avro reduce payload size and conversion cost at higher message volumes.

### Security

Never deserialize untrusted payloads with Java native serialization since it is a well known source of remote code execution vulnerabilities.

---

## 13. Best Practices

- Set content-type explicitly rather than relying on an implicit default across services
- Standardize ObjectMapper configuration across every service sharing JSON payloads
- Consider a schema based format once payload contracts need strict enforcement
- Register custom converters deliberately and verify their priority against built in ones
- Avoid Java native serialization for any payload originating outside a fully trusted service

### Key Takeaway

1. Message conversion translates Java objects to wire bytes and back based on content type
2. Spring Cloud Stream ships built in converters for JSON text and byte array formats
3. Custom converter beans extend support to specialized or schema based formats
4. Content type mismatches between producer and consumer are the most common conversion bug

