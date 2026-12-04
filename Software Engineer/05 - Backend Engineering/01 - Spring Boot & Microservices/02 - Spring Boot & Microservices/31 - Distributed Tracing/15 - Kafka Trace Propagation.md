# Kafka Trace Propagation

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-kafka-trace-propagation

*Kafka trace propagation carries trace context through async messages since a consumer reading a message later has no call stack linking it back to the original producer.*

![Http trace propagation covered carrying context across synchronous calls while kafka trace propagation carries trace context through async messages since a consumer reading a message later has no call stack linking it back](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326598060-544314158.png)

---

## 1. What is Kafka Trace Propagation?

Trace context is written into Kafka message headers at produce time.

The producer span ends as soon as the message is successfully published.

The consumer span starts as a child when the message is later read.

> 💡 **Definition**
> 
> Kafka trace propagation is the mechanism where trace context is written into Kafka message headers at produce time the producer span ends as soon as the message is successfully published and the consumer span starts as a child when the message is later read.

---

## 2. Why Kafka Trace Propagation Matters

Treating a consumed message as a regular child of the producer span produces misleading durations since messages can sit queued for minutes.

Linking the consumer span to the producer span instead keeps queue wait time separate from actual processing duration.

### What Correct Kafka Propagation Provides

- Accurate processing durations unaffected by queue wait time
- A visible connection between a message and its eventual consumer
- Clear identification of slow consumers versus a backed up queue
- Consistent tracing across both synchronous and asynchronous calls

---

## 3. Analogy: A Sealed Letter

Picture a sealed letter mailed today but opened by the reader next week where the letterhead still identifies which conversation the letter belongs to and without that letterhead the reply would look like an unrelated message.

> 💡 **Analogy**
> 
> A sealed letter mailed today but opened by the reader next week has the letterhead still identify which conversation the letter belongs to. Without that letterhead the reply would look like an unrelated message with no history. Kafka message headers carry that same identifying context across the delay.

![A sealed letter mailed today but opened by the reader next week where the letterhead still identifies which conversation the letter belongs to and without that letterhead the reply would look like an unrelated message](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326598743-938836514.png)

---

## 4. Core Concepts

A few core ideas define exactly how Kafka trace propagation behaves.

### 4.1 Header Injection

Trace context is written into Kafka message headers at produce time.

### 4.2 Producer Span Lifetime

The producer span ends as soon as the message is successfully published.

### 4.3 Consumer Span Lifetime

The consumer span starts as a child when the message is later read.

![Core kafka propagation ideas including trace context is written into kafka message headers at produce time the producer span ends as soon as the message is successfully published and the consumer span starts as a child when the message is later read](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326599395-491695288.png)

---

## 5. How It Works

Context travels inside the message itself rather than over a live network connection.

1. A producer service creates a span before publishing a message
2. The producer writes trace context into the message headers
3. The message sits on the topic until a consumer polls it later
4. The consumer reads the headers and starts a linked child span

![Producer service creating a span before publishing a message the producer writing trace context into the message headers the message sitting on the topic until a consumer polls it later and the consumer reading the headers and starting a linked child span](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326600076-70661619.png)

---

## 6. Architecture & Components

Kafka propagation relies on message headers rather than the request headers used for HTTP calls.

- A producer interceptor that injects trace headers on send
- A consumer interceptor that extracts trace headers on poll
- A link relationship connecting consumer spans back to producer spans
- A shared instrumentation library covering both producer and consumer

| Span Relationship Choice | Tradeoff |
|---|---|
| Treating a consumed message as a regular child of the producer span | Produces misleading durations since messages can sit queued for minutes |
| Linking the consumer span to the producer span instead | Keeps queue wait time separate from actual processing duration |

---

## 7. Setup & Configuration

Micrometer Tracing instruments Kafka producers and consumers automatically once the tracing starter is on the classpath.

**yaml**

```yaml
management:
  tracing:
    enabled: true
spring:
  kafka:
    producer:
      properties:
        interceptor.classes: io.micrometer.tracing.propagation.kafka.TracingProducerInterceptor
```

This exact configuration enables tracing and wires the producer interceptor that injects trace headers into every published message.

---

## 8. Basic Implementation

Reading trace headers manually inside a consumer confirms propagation is landing correctly.

**java**

```java
@KafkaListener(topics = "orders")
public void consume(ConsumerRecord<String, String> record) {
    Header header = record.headers().lastHeader("traceparent");
    log.info("consumed order event");
}
```

This exact listener reads the traceparent header off the incoming record confirming the producer's trace context arrived intact.

---

## 9. Advanced Concepts

Choosing a plain child span versus a link changes whether queue delay distorts reported durations.

### 9.1 Plain Child Spans

Treating a consumed message as a regular child of the producer span produces misleading durations since messages can sit queued for minutes.

### 9.2 Linked Spans

Linking the consumer span to the producer span instead keeps queue wait time separate from actual processing duration.

![Treating a consumed message as a regular child of the producer span producing misleading durations since messages can sit queued for minutes compared to linking the consumer span to the producer span instead which keeps queue wait time separate from actual processing duration](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326600817-461039913.png)

---

## 10. Practical / Real-World Usage

Investigating an order event flowing into a warehouse service shows exactly how produce and consume spans connect in the UI.

- An order event is published and a warehouse service processes it later
- An engineer opens the order trace and sees both the produce and consume spans
- The gap between them reveals exactly how long the message waited queued
- A backed up consumer group is identified without touching application code

![Order event being published and a warehouse service processing it later an engineer opening the order trace and seeing both the produce and consume spans and the gap between them revealing exactly how long the message waited queued](../images/spring-boot-microservices-a-to-z-kafka-trace-propagation/1788326601484-325548436.png)

---

## 11. Error Handling & Troubleshooting

Most Kafka propagation issues trace back to a missing interceptor a stripped header or a manual record construction that skips it.

| Problem | Likely Cause | Fix |
|---|---|---|
| Consumer spans never link to producer spans | The producer interceptor was never configured | Add the tracing producer interceptor to the Kafka configuration |
| Trace headers are missing on the consumer side | A proxy or gateway strips unknown headers in transit | Verify the message pipeline preserves custom Kafka headers |
| Manually built records lose trace context | The record was constructed without the interceptor chain | Route manual record creation through the standard producer template |
| Duration numbers look impossibly long | Queue wait time is being counted as processing time | Use linked spans instead of plain child spans for consumers |

> **Note**
> 
> Kafka trace propagation only produces accurate durations when consumer spans are linked to producer spans rather than treated as ordinary children.

---

## 12. Testing Performance & Security

### Testing

Verify a published event produces a trace showing both the producer span and the eventual consumer span.

### Performance

Header injection on Kafka messages adds negligible overhead compared to the cost of the message itself.

### Security

Trace headers on Kafka messages should never carry sensitive payload data since they can be inspected by any consumer.

---

## 13. Best Practices

- Configure producer and consumer interceptors on every Kafka client
- Use linked spans rather than plain child spans for consumers
- Never place sensitive data inside Kafka trace headers
- Route manual record construction through instrumented templates
- Monitor queue wait time separately from processing duration

### Key Takeaway

1. Kafka trace propagation carries context through message headers
2. Linked spans keep queue wait time distinct from processing time
3. Producer and consumer interceptors handle propagation automatically
4. The next topic covers correlating trace ids with application logs

