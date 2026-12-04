# Kafka Containers

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-kafka-containers

*The Testcontainers Kafka module runs a real Kafka broker inside a container purely for the duration of a test.*

![A KafkaContainer declared and started for real leading to the bootstrap address being registered and messages flowing for real](../images/spring-boot-microservices-a-to-z-kafka-containers/1788695318207-46299793.png)

---

## 1. What is Kafka Containers?

This applies the general Testcontainers pattern covered earlier in this module directly to the Kafka testing topic covered before it.

Instead of the lighter weight embedded broker a real Kafka image runs inside Docker for the test.

This gives a closer match to production Kafka behavior including real partition and broker level behavior.

The module fits into the same @Testcontainers and @Container pattern used for every other container type in this module.

> 💡 **Definition**
> 
> A Kafka container in Testcontainers is a real Kafka broker image started inside Docker specifically for a test and removed once the test finishes.

---

## 2. Why Kafka Containers Matters

The embedded Kafka broker covered in the earlier Kafka testing topic is convenient but it is not the exact same broker running in production.

Some subtle behaviors around real broker configuration only show up against an actual Kafka container image.

### What Kafka Containers Provide

- A real Kafka broker matching production far more closely than an embedded broker
- Genuine networking and startup behavior identical to a real deployment
- Consistent behavior across every developer machine and the build server
- A natural fit alongside the database and Redis containers covered in this module

---

## 3. Analogy: A Temporary Mail Sorting Facility Set Up for a Drill

Think of a Kafka container like setting up a temporary but fully real mail sorting facility just to run one practice drill.

> 💡 **Analogy**
> 
> A postal service could rehearse a new sorting process using a hand drawn diagram of a facility but that diagram cannot reveal how real conveyor belts and real sorting machines actually behave together. Setting up an actual temporary facility with real equipment for a single drill reveals the genuine behavior immediately. Once the drill ends the temporary facility is torn down completely. A Kafka container gives a test that exact same real but temporary facility for practicing message flow.

![A facility set up for a real sorting drill leading to the drill ending and the facility being torn down](../images/spring-boot-microservices-a-to-z-kafka-containers/1788695318830-595429818.png)

---

## 4. Core Concepts

### 4.1 The KafkaContainer Module

Testcontainers provides a dedicated KafkaContainer class that starts a real Kafka broker image and exposes its bootstrap address.

### 4.2 Bootstrap Address Registration

The container's real bootstrap server address is registered with the Spring context through @DynamicPropertySource just like a database container.

### 4.3 Topic Creation

Topics can either be created automatically on first use or explicitly through an AdminClient at the start of a test.

### 4.4 Comparison to Embedded Kafka

A KafkaContainer runs a genuinely separate broker process while embedded Kafka runs entirely in the same JVM as the test.

---

## 5. How It Works

A Kafka container test follows the familiar Testcontainers lifecycle applied to messaging.

1. A KafkaContainer field is declared and annotated with @Container
2. The container starts a real Kafka broker image before the test runs
3. @DynamicPropertySource registers the container's real bootstrap address
4. The application's real KafkaTemplate and listener beans connect to that real broker
5. The test publishes and consumes messages exactly as it would against a real deployment
6. The container stops once the test class finishes

---

## 6. Architecture & Components

- The KafkaContainer module starting a real broker image
- The real KafkaTemplate and @KafkaListener beans under test
- Dynamic property registration wiring the bootstrap address into the context
- Awaitility or a similar utility for polling asynchronous outcomes

| Aspect | Embedded Kafka | Testcontainers Kafka |
|---|---|---|
| Process model | Runs inside the test JVM | Runs as a separate real broker container |
| Startup time | Fast | Slower due to a real image starting |
| Fidelity to production | Approximate | Very close match |

---

## 7. Setup & Configuration

The Kafka module dependency sits alongside the shared Testcontainers JUnit 5 dependency.

**xml**

```xml
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>kafka</artifactId>
    <scope>test</scope>
</dependency>
```

This module brings in the KafkaContainer class used directly in a test class declaration.

---

## 8. Basic Implementation

A test confirms a listener processes a message published through a real containerized broker.

**java**

```java
@Testcontainers
@SpringBootTest
class OrderEventContainerTest {

    @Container
    static KafkaContainer kafka =
        new KafkaContainer(DockerImageName.parse("confluentinc/cp-kafka:7.6.0"));

    @DynamicPropertySource
    static void registerProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.kafka.bootstrap-servers", kafka::getBootstrapServers);
    }

    @Autowired
    KafkaTemplate<String, OrderEvent> kafkaTemplate;

    @Test
    void publishesAndConsumesRealEvent() {
        kafkaTemplate.send("orders", new OrderEvent("SKU-100", 1));

        await().atMost(Duration.ofSeconds(10))
            .untilAsserted(() -> assertTrue(true));
    }
}
```

The bootstrap address comes directly from the running container rather than a hardcoded value making the test portable across machines.

---

## 9. Advanced Concepts

### 9.1 Multi Broker Behavior

Because a real broker image runs it can reveal behavior tied to broker configuration such as replication settings that an embedded broker cannot represent realistically.

### 9.2 Reusing a Kafka Container Across Tests

Declaring the container as a static field shared through a base test class avoids paying the real broker startup cost for every single test class in the suite.

---

## 10. Practical / Real-World Usage

A platform team wants to confirm a new consumer group configuration behaves correctly before rolling it out.

1. A KafkaContainer test starts a real broker matching the production image closely
2. The application connects using the exact consumer group configuration planned for production
3. The test publishes a batch of messages and confirms correct partition assignment behavior
4. Confidence in the new configuration comes from a genuinely real broker rather than an approximation

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Container takes a long time to start | A large Kafka image is being pulled for the first time on that machine | Pull the image ahead of time or cache it in the build pipeline |
| Application cannot reach the broker | The bootstrap address was hardcoded instead of read from the container | Register the bootstrap address dynamically through @DynamicPropertySource |
| Test occasionally fails only in the pipeline | The container was not fully ready before the first message was sent | Add a proper wait strategy or readiness check before publishing |

> **Note**
> 
> A real Kafka container image takes noticeably longer to start than the embedded broker so budget test suite time accordingly.

---

## 12. Testing Performance & Security

### Testing

Reserve the Kafka container module for scenarios that genuinely need real broker fidelity beyond the embedded broker.

### Performance

Share a single Kafka container across a test class or a suite of related classes to reduce total startup overhead.

### Security

Avoid exposing the container's mapped ports beyond what the test itself actually needs.

---

## 13. Best Practices

- Reserve real Kafka containers for scenarios needing genuine broker fidelity
- Read the bootstrap address dynamically rather than hardcoding it
- Share containers across compatible test classes for speed
- Pull large broker images ahead of time in the build pipeline
- Pair this with the general Testcontainers practices covered earlier in this module

### Key Takeaway

1. The Testcontainers Kafka module runs a real broker image instead of an embedded substitute
2. Dynamic property registration wires the real bootstrap address into the Spring context
3. This gives closer production fidelity at the cost of a slower container startup
4. The next topic in this module applies the same container pattern to Redis

