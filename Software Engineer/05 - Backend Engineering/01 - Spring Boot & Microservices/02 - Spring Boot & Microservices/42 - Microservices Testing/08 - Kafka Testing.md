# Kafka Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-kafka-testing-m42

*Kafka testing verifies that a Spring Boot application correctly produces and consumes messages through Kafka.*

![A producer sending to a Kafka topic which a consumer reads leading to the effect being verified](../images/spring-boot-microservices-a-to-z-kafka-testing-m42/1788695312123-288718467.png)

---

## 1. What is Kafka Testing?

Because Kafka involves an asynchronous broker testing it well requires more than a simple method call and a direct assertion.

A good Kafka test confirms both that a producer publishes the right message and that a consumer correctly processes it.

This builds on the service integration testing ideas covered earlier in this module but focuses specifically on asynchronous messaging.

Spring for Apache Kafka offers dedicated test utilities that make this easier than testing raw asynchronous code by hand.

> 💡 **Definition**
> 
> Kafka testing is the practice of verifying that a producer publishes correct messages and a consumer correctly processes messages received through a Kafka topic.

---

## 2. Why Kafka Testing Matters

A broken message format or a silently failing consumer can go unnoticed for a long time in a purely asynchronous system.

Testing the messaging path directly catches these problems long before they reach production traffic.

### What Kafka Testing Provides

- Confidence that a producer sends the correctly formatted message
- Verification that a consumer correctly processes an incoming message
- Coverage for error handling when a message cannot be processed
- A safety net for the asynchronous parts of a microservices system

---

## 3. Analogy: A Post Office Sorting and Delivering Mail

Think of Kafka testing like confirming a letter both gets correctly stamped for delivery and correctly opened and read at the other end.

> 💡 **Analogy**
> 
> A post office is only doing its job if a sender's letter is properly addressed and stamped and the receiver actually opens and reads it correctly. Checking only that the letter left the sender's hands is not enough. Checking only that the receiver opened something is not enough either. Kafka testing checks both ends of that same journey. It confirms the producer sends the correctly formatted message and the consumer correctly processes what actually arrives.

![A letter stamped and sent through a post office leading to the letter being delivered and read](../images/spring-boot-microservices-a-to-z-kafka-testing-m42/1788695312689-717224401.png)

---

## 4. Core Concepts

### 4.1 Embedded Kafka

Spring for Apache Kafka provides an in process embedded broker through the @EmbeddedKafka annotation useful for lightweight tests.

### 4.2 Testcontainers Kafka Module

The Testcontainers Kafka module covered later in this module runs a real Kafka broker in a container for a more realistic test.

### 4.3 Producer Testing

A producer test typically consumes from the same topic within the test itself to confirm the exact message that was published.

### 4.4 Consumer Testing

A consumer test typically publishes a message directly and then confirms the expected side effect happens such as a database row appearing.

---

## 5. How It Works

A typical Kafka consumer test follows a predictable pattern.

1. A test broker is started either embedded or through Testcontainers
2. The application's real KafkaListener bean is loaded through the Spring context
3. The test publishes a message directly onto the relevant topic
4. The test waits for the listener to process that message
5. Assertions confirm the expected outcome such as a saved entity or a follow up event

---

## 6. Architecture & Components

- A test Kafka broker either embedded or containerized
- The real KafkaTemplate used to publish test messages
- The real KafkaListener annotated method under test
- Awaitility or a similar polling utility for waiting on asynchronous effects

| Approach | Realism | Speed |
|---|---|---|
| @EmbeddedKafka | Lower since it is an in process broker | Faster startup |
| Testcontainers Kafka | Higher since it runs a real broker image | Slower startup |

---

## 7. Setup & Configuration

The embedded broker is enabled with a single annotation and a matching test property.

**yaml**

```yaml
spring:
  kafka:
    bootstrap-servers: ${spring.embedded.kafka.brokers}
```

This property lets the application's own KafkaTemplate and listener beans point at whichever broker address the test provides.

---

## 8. Basic Implementation

A test confirms that publishing an order event triggers the inventory listener correctly.

**java**

```java
@SpringBootTest
@EmbeddedKafka(partitions = 1, topics = "orders")
class OrderEventListenerTest {

    @Autowired
    KafkaTemplate<String, OrderEvent> kafkaTemplate;

    @Autowired
    InventoryRepository inventoryRepository;

    @Test
    void listenerReducesStockOnOrderEvent() {
        kafkaTemplate.send("orders", new OrderEvent("SKU-100", 2));

        await().atMost(Duration.ofSeconds(5)).untilAsserted(() -> {
            Stock stock = inventoryRepository.findBySku("SKU-100");
            assertEquals(8, stock.getQuantity());
        });
    }
}
```

@EmbeddedKafka starts an in process broker and the await block accounts for the listener processing the message asynchronously.

---

## 9. Advanced Concepts

### 9.1 Testing Consumer Error Handling

A dedicated test should publish a malformed message and confirm it lands correctly on a dead letter topic instead of crashing the consumer.

### 9.2 Testing Producer Serialization

A separate test can consume raw bytes from the topic to confirm the actual serialized format matches what a downstream consumer expects.

---

## 10. Practical / Real-World Usage

A shipping service team wants confidence that every order event actually results in a shipment record.

1. A test publishes a realistic order event onto the orders topic
2. The shipping service's real listener consumes that event
3. The test polls until a corresponding shipment record appears
4. A missing shipment record after the wait window points at a real listener bug

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Listener never receives the test message | The topic name or partition count does not match the listener configuration | Align the test topic configuration with the real listener configuration |
| Test is flaky and sometimes times out | The await window is too short for the listener to finish processing | Increase the wait window or investigate a genuinely slow listener |
| Message fails to deserialize during the test | The test message type does not match the configured deserializer | Match the test producer type to the real consumer deserializer |

> **Note**
> 
> Kafka tests are asynchronous by nature so always poll for an outcome instead of asserting immediately after publishing.

---

## 12. Testing Performance & Security

### Testing

Cover both the successful listener path and the failure path where a message cannot be processed.

### Performance

Prefer the embedded broker for most tests and reserve the heavier Testcontainers Kafka module for the scenarios that truly need real broker behavior.

### Security

Avoid publishing real customer data into a shared test topic even inside a test environment.

---

## 13. Best Practices

- Poll for asynchronous outcomes rather than asserting immediately
- Use a unique topic name per test class to avoid cross test interference
- Cover both successful processing and failure handling
- Reserve Testcontainers Kafka for scenarios needing real broker fidelity
- Keep test messages realistic but free of real sensitive data

### Key Takeaway

1. Kafka testing verifies both the producer side and the consumer side of an asynchronous message flow
2. Embedded Kafka and the Testcontainers Kafka module offer two different levels of realism
3. Polling utilities like Awaitility handle the asynchronous nature of message processing
4. The next topic in this module covers RabbitMQ testing which follows a similar overall approach

