# JSON Deserializer

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-json-deserializer

*Spring Kafka's JsonDeserializer mirrors JsonSerializer reading the type header by default but restricting which classes it will instantiate through trusted packages for genuine safety.*

![The Deserializer interface with JsonDeserializer mirroring JsonSerializer reading the type header by default](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154424312-662330793.png)

---

## 1. What is JsonDeserializer?

JsonDeserializer is Spring Kafka's specific concrete implementation of the Deserializer interface mirroring JsonSerializer from the producer side.

By default it reads the type header added by JsonSerializer to know exactly what class to deserialize into.

Trusted packages restrict which classes JsonDeserializer will instantiate from that header preventing a malicious or untrusted class name from being deserialized.

An explicit target type can also be configured directly on the consumer side as an alternative when the type header was disabled for cross language compatibility.

> 💡 **Definition**
> 
> JsonDeserializer mirrors JsonSerializer reading the type header by default while trusted packages restrict which classes it will instantiate for safety.

---

## 2. Why JsonDeserializer Matters

Blindly instantiating whatever class a type header claims would be a genuine security risk already generally flagged for Java native serialization in an earlier module.

Trusted packages give JsonDeserializer a deliberate safeguard against that exact risk while still keeping the convenience of automatic type resolution.

### What JsonDeserializer Provides

- A ready made general purpose implementation mirroring JsonSerializer
- Automatic type resolution through the type header when it is present
- Trusted packages restricting which classes can be instantiated
- An explicit target type alternative when the type header is unavailable

---

## 3. Analogy: Trusting Only Known Expected Item Types

Continuing the shipping label with a contents tag think of trusted packages like a recipient trusting only known expected item types rejecting outright anything unexpected or suspicious regardless of what the tag claims.

> 💡 **Analogy**
> 
> A recipient who blindly trusts any contents tag risks accepting something dangerous. A recipient who only trusts a known list of expected item types rejects anything suspicious outright. Trusted packages play that exact same protective role for JsonDeserializer.

![A shipping label with a contents tag where the recipient trusts only known expected item types rejecting anything unexpected or suspicious](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154424890-741328333.png)

---

## 4. Core Concepts

A few core ideas define exactly how JsonDeserializer behaves.

### 4.1 Backed By Jackson Mirroring The Serializer

JsonDeserializer relies on Jackson already referenced elsewhere in this course exactly mirroring JsonSerializer.

### 4.2 Trusted Packages Restrict Instantiation

Trusted packages limit exactly which classes JsonDeserializer will instantiate from a received type header.

### 4.3 Explicit Target Type As An Alternative

An explicit target type can be configured directly rather than relying on the type header when that header was disabled.

![Core JSON deserializer ideas including backed by Jackson mirroring the serializer trusted packages restricting instantiation and explicit target type as an alternative](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154425462-962104664.png)

---

## 5. How It Works

A received type header is only trusted after being checked against the configured trusted packages.

1. The consumer receives JSON bytes with a type header
2. JsonDeserializer reads that header
3. The referenced package is checked against the configured trusted packages list
4. The object is constructed only if it is trusted

![A consumer receiving JSON bytes with a type header read by JsonDeserializer checked against trusted packages and constructed only if trusted](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154426040-518406130.png)

---

## 6. Architecture & Components

JsonDeserializer sits directly on top of the Deserializer interface and Jackson elsewhere.

- Deserializer interface as what JsonDeserializer implements
- JsonSerializer as the producer side counterpart this exactly mirrors
- The type header as what JsonDeserializer reads by default
- Trusted packages as the deliberate safeguard against untrusted class instantiation

| Configuration | Consequence |
|---|---|
| No trusted packages restriction | A malicious type header could instantiate almost anything |
| Trusted packages configured | Only expected classes are ever instantiated |

---

## 7. Setup & Configuration

Trusted packages are configured directly on the consumer's deserializer properties.

**yaml**

```yaml
spring: kafka: consumer: value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer properties: spring.json.trusted.packages: com.example.order.events
```

This restricts JsonDeserializer to only ever instantiate classes from the order events package rather than trusting an arbitrary class name from any type header.

---

## 8. Basic Implementation

An explicit target type can be configured directly when the type header was disabled on the producer side.

**java**

```java
@Bean
public ConsumerFactory<String, OrderPlacedMessage> consumerFactory() { JsonDeserializer<OrderPlacedMessage> deserializer = new JsonDeserializer<>(OrderPlacedMessage.class); return new DefaultKafkaConsumerFactory<>(consumerProps(), new StringDeserializer(), deserializer);
}
```

This explicitly tells JsonDeserializer exactly which class to build rather than relying on the type header which the paired producer may have deliberately disabled.

---

## 9. Advanced Concepts

Whether trusted packages are configured directly determines how safe JsonDeserializer is.

### 9.1 The Risk Without Trusted Packages

With no trusted packages restriction at all a malicious type header could potentially instantiate almost any class available on the consumer's classpath.

### 9.2 Safety With Trusted Packages Configured

Configuring trusted packages instead ensures only expected classes are ever instantiated regardless of what a received type header claims.

![No trusted packages restriction risking a malicious type header instantiating almost anything compared to trusted packages configured ensuring only expected classes](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154426623-342088717.png)

---

## 10. Practical / Real-World Usage

The inventory service receiving an OrderPlacedMessage shows exactly how trusted packages deliver safety without sacrificing convenience.

- The inventory service receives an OrderPlacedMessage
- Trusted packages are limited to the order domain package
- Deserialization succeeds safely for genuine traffic matching that trusted scope
- A malicious or unexpected type header outside that scope would be rejected

![The inventory service receiving an OrderPlacedMessage with trusted packages limited to the order domain package succeeding safely for genuine traffic](../images/spring-boot-microservices-a-to-z-json-deserializer/1788154427174-226287355.png)

---

## 11. Error Handling & Troubleshooting

Most JsonDeserializer related problems come from an overly restrictive or missing trusted packages configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deserialization fails with a trust related error | A legitimate class falls outside the configured trusted packages | Add that class's package to the trusted packages configuration |
| No trusted packages restriction was ever configured | The application relies entirely on the default which may be overly permissive | Explicitly configure trusted packages as shown in the setup section |
| Deserialization fails when the type header is missing | The producer disabled the header but no explicit target type was configured | Configure an explicit target type as shown in the basic implementation |
| A specific message fails deserialization despite everything looking correct | The class shape changed since that message was originally produced | Review schema evolution generally in an earlier module |

> **Note**
> 
> Never leave trusted packages unrestricted in production. This directly mirrors the security consideration already flagged for Java native serialization risk in an earlier module of this course.

---

## 12. Testing Performance & Security

### Testing

Verify JsonDeserializer both correctly instantiates trusted classes and correctly rejects untrusted ones.

### Performance

JsonDeserializer's overhead is generally negligible with the trusted packages check adding minimal additional cost.

### Security

Trusted packages are a important safeguard against untrusted deserialization directly mirroring the risk already generally flagged in an earlier module of this course.

---

## 13. Best Practices

- Always configure trusted packages explicitly rather than relying on an overly permissive default
- Scope trusted packages as narrowly as practical for a given service
- Configure an explicit target type when the type header was disabled on the producer side
- Test both trusted and untrusted class scenarios explicitly
- Treat this configuration with the same seriousness generally for deserialization security

### Key Takeaway

1. JsonDeserializer mirrors JsonSerializer reading the type header by default
2. Trusted packages restrict which classes it will instantiate for safety
3. An explicit target type serves as an alternative when the header is unavailable
4. This closes the serialization deserialization pair covered across these dedicated Kafka topics

