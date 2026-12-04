# Error Handling

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-error-handling

*Error handling is the broader strategy surrounding retry classifying every listener failure as retryable or not and routing it appropriately.*

![Retry handles transient failures with error handling here as the broader strategy of classifying failures and routing them appropriately](../images/spring-boot-microservices-a-to-z-error-handling/1788155304133-314286317.png)

---

## 1. What is Error Handling in Kafka Consumers?

Error handling here is the broader strategy surrounding retry deciding exactly how every listener failure gets classified and routed.

A failure is first classified as either retryable or non retryable before any further action is taken.

A recoverer then defines exactly what happens once retrying is exhausted or was never applicable in the first place.

> 💡 **Definition**
> 
> Error handling in Kafka consumer processing is the combined strategy of classifying a listener failure as retryable or not and routing it through retry or directly to a recoverer accordingly.

---

## 2. Why Error Handling Matters

Treating every failure identically wastes effort retrying something that can never succeed like a deserialization error.

Proper classification ensures retry effort is spent only where it can help.

### What Error Handling Provides

- A clear split between retryable and non retryable failures
- Centralized decision logic rather than scattered try catch blocks
- A defined recoverer for every exhausted or non retryable case
- Consistent behavior across every listener in an application

---

## 3. Analogy: Hospital Triage

Picture hospital triage sorting patients by urgency where some cases are treated immediately on the spot and others are referred to a specialist queue instead.

> 💡 **Analogy**
> 
> Hospital triage sorting patients by urgency ensures effort goes where it matters most. Some cases are treated immediately on the spot while others are referred to a specialist queue instead. Error handling classifies Kafka failures the exact same way.

![Hospital triage sorting patients by urgency with some cases treated immediately on the spot and others referred to a specialist queue instead](../images/spring-boot-microservices-a-to-z-error-handling/1788155304696-3449047.png)

---

## 4. Core Concepts

A few core ideas define exactly how error handling behaves.

### 4.1 Retryable Versus Non Retryable Classification

Every exception is classified as either retryable or non retryable before any routing decision happens.

### 4.2 Error Handler Centralizes Decision Logic

A single configured error handler centralizes this decision logic rather than scattering it across every listener.

### 4.3 Recoverer Defines What Happens After Exhaustion

A recoverer defines exactly what happens once a failure is non retryable or retry is fully exhausted.

![Core error handling ideas including retryable versus non retryable exception classification error handler centralizing the decision logic and recoverer defining what happens after exhaustion](../images/spring-boot-microservices-a-to-z-error-handling/1788155305262-302789344.png)

---

## 5. How It Works

Classification happens immediately after a listener throws leading to two distinct paths.

1. A listener throws an exception during processing
2. The error handler classifies it as retryable or not
3. Retryable failures follow the retry rules
4. Non retryable failures route straight to a recoverer

![Listener throwing an exception during processing with error handler classifying it as retryable or not retryable failures following retry rules and non retryable failures routing straight to a recoverer](../images/spring-boot-microservices-a-to-z-error-handling/1788155305845-565585716.png)

---

## 6. Architecture & Components

Error handling ties retry classification and recovery together into one coherent strategy.

- DefaultErrorHandler as the standard central classifier
- Exception classifier configuration marking specific types as fatal
- Recoverer as the final handler for non retryable outcomes
- Retry policy driving the retryable path

| Failure Type | Typical Behavior |
|---|---|
| Deserialization failure | Never retryable since retrying the exact same bad bytes never helps |
| Network timeout | Usually retryable since the underlying condition often clears up shortly |

---

## 7. Setup & Configuration

Specific exception types can be marked as fatal so they skip retry entirely.

**java**

```java
@Bean
public DefaultErrorHandler defaultErrorHandler() { DefaultErrorHandler handler = new DefaultErrorHandler(new FixedBackOff(1000L, 3)); handler.addNotRetryableExceptions(DeserializationException.class); return handler;
}
```

This exact bean skips retry entirely for deserialization failures while still retrying everything else.

---

## 8. Basic Implementation

A listener method distinguishes retryable from non retryable failures purely by the exception type it throws.

**java**

```java
@KafkaListener(topics = "order.events", groupId = "inventory-service-group")
public void onOrderEvent(OrderPlacedMessage message) { if (!isValid(message)) { throw new MalformedMessageException(message.getOrderId()); } pricingClient.fetchCurrentPrice(message.getOrderId());
}
```

This exact listener throws a distinct exception type for malformed input letting the configured classifier route it straight to a recoverer.

---

## 9. Advanced Concepts

Correctly classifying an exception type as retryable or not is the single most important decision in this strategy.

### 9.1 Deserialization Failures

Deserialization failures are never retryable since retrying the exact same bad bytes never helps.

### 9.2 Network Timeouts

Network timeouts instead are usually retryable since the underlying condition often clears up shortly.

![Deserialization failures being never retryable since retrying the exact same bad bytes never helps compared to network timeouts instead being usually retryable since the condition often clears up shortly](../images/spring-boot-microservices-a-to-z-error-handling/1788155306429-929571890.png)

---

## 10. Practical / Real-World Usage

The inventory service classifying two failure types shows exactly how this strategy plays out.

- The inventory service classifies two failure types
- Transient pricing api errors are retried automatically
- Malformed messages are routed straight to a dead letter destination
- Neither failure type blocks the other from being handled correctly

![Inventory service classifying two failure types with transient pricing api errors retried automatically and malformed messages routed straight to dead letter](../images/spring-boot-microservices-a-to-z-error-handling/1788155306994-603799213.png)

---

## 11. Error Handling & Troubleshooting

Most error handling related issues trace back to an incorrect retryable classification.

| Problem | Likely Cause | Fix |
|---|---|---|
| A permanently broken record gets retried forever | A non retryable exception was not registered as fatal | Add the exception type to the not retryable list |
| A transient failure skips retry entirely | The exception was mistakenly marked as fatal | Remove it from the not retryable list |
| Different listeners behave inconsistently on the same failure | Each listener configured its own separate error handler | Centralize error handling into one shared bean |
| Failures disappear without any visibility | No recoverer logging or metrics configured | Add explicit logging or metrics inside the recoverer |

> **Note**
> 
> Misclassifying a non retryable failure as retryable can block a partition indefinitely.

---

## 12. Testing Performance & Security

### Testing

Verify both retryable and non retryable exception types route through their expected path.

### Performance

Correct classification prevents wasted retry effort on failures that can never succeed.

### Security

Error handling introduces no new security surface beyond the standard listener processing elsewhere in this module.

---

## 13. Best Practices

- Explicitly classify every meaningful exception type as retryable or not
- Centralize error handling into one shared configuration
- Always pair non retryable failures with a visible recoverer
- Log every non retryable failure for later investigation
- Review classification decisions periodically as new failure modes appear

### Key Takeaway

1. Error handling classifies every listener failure as retryable or not
2. A centralized error handler drives that classification consistently
3. Retryable failures follow retry rules while others route to a recoverer
4. Correct classification is essential to avoiding wasted effort or blocked partitions

