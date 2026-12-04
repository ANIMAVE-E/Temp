# Context Propagation

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-context-propagation

*Context Propagation is the mechanism that carries that same linkage across network calls and without it every service would start a disconnected trace of its own instead of continuing the shared journey.*

![Parent span covered how spans link together inside one service while context propagation is the mechanism that carries that same linkage across network calls since without it every service would start a disconnected trace of its own](../images/spring-boot-microservices-a-to-z-context-propagation/1788325648582-134747959.png)

---

## 1. What is Context Propagation?

Trace and span ids are encoded into outgoing request headers.

The receiving service reads those headers to continue the same trace.

Different transport types need their own propagation mechanism.

> 💡 **Definition**
> 
> Context propagation is the encoding of trace and span ids into outgoing request headers so a receiving service can read them and continue the same trace instead of starting a brand new disconnected one.

---

## 2. Why Context Propagation Matters

Assuming propagation works automatically for every kind of call breaks silently for asynchronous or message based communication paths.

Explicitly verifying propagation for each transport type used instead catches gaps before they show up as broken traces in production.

### What Verified Propagation Provides

- Confidence that every transport type in use carries context
- Fewer broken traces discovered only after they cause confusion
- A complete connected trace across HTTP messaging and other transports
- Early detection of propagation gaps before they reach production

---

## 3. Analogy: A Relay Race Baton

Picture a relay race baton handed from one runner to the next where the baton carries the team's identity across every leg of the race and dropping it partway through breaks the connection to the rest of the team.

> 💡 **Analogy**
> 
> A relay race baton handed from one runner to the next has the baton carry the team's identity across every leg of the race. Dropping it partway through breaks the connection to the rest of the team's run. Context propagation carries trace identity that same continuous way.

![A relay race baton handed from one runner to the next where the baton carries the team's identity across every leg of the race and dropping it partway through breaks the connection to the rest of the team](../images/spring-boot-microservices-a-to-z-context-propagation/1788325649233-495618006.png)

---

## 4. Core Concepts

A few core ideas define exactly how context propagation behaves.

### 4.1 Encoding Into Headers

Trace and span ids are encoded into outgoing request headers.

### 4.2 Reading On The Receiving Side

The receiving service reads those headers to continue the same trace.

### 4.3 Per Transport Mechanisms

Different transport types need their own propagation mechanism.

![Core context propagation ideas including trace and span ids are encoded into outgoing request headers the receiving service reads those headers to continue the same trace and different transport types need their own propagation mechanism](../images/spring-boot-microservices-a-to-z-context-propagation/1788325649821-307785043.png)

---

## 5. How It Works

Every outbound call injects context and every inbound call extracts it before handling continues.

1. A service is about to make an outbound call to another service
2. The tracing library injects trace and span ids into the outgoing headers
3. The receiving service extracts those headers before handling the request
4. It continues the same trace instead of starting a brand new one

![Service about to make an outbound call to another service the tracing library injecting trace and span ids into the outgoing headers the receiving service extracting those headers before handling the request and it continuing the same trace instead of starting a brand new one](../images/spring-boot-microservices-a-to-z-context-propagation/1788325650437-957956048.png)

---

## 6. Architecture & Components

Context propagation relies on instrumentation built into common client and server libraries.

- Header injection built into HTTP client instrumentation
- Header extraction built into HTTP server instrumentation
- Message header propagation for messaging systems like Kafka
- A consistent propagation format shared across every service

| Propagation Assumption | Tradeoff |
|---|---|
| Assuming propagation works automatically for every kind of call | Breaks silently for asynchronous or message based communication paths |
| Explicitly verifying propagation for each transport type used instead | Catches gaps before they show up as broken traces in production |

---

## 7. Setup & Configuration

HTTP based context propagation works automatically once tracing instrumentation is added to a service.

**gradle**

```gradle
dependencies {
    implementation 'io.micrometer:micrometer-tracing-bridge-brave'
    implementation 'io.zipkin.reporter2:zipkin-reporter-brave'
}
```

This exact dependency pair automatically injects and extracts propagation headers for standard HTTP client and server calls.

---

## 8. Basic Implementation

Messaging based propagation often needs explicit configuration to carry context through message headers.

**java**

```java
@Autowired
private Propagator propagator;

public void publishWithContext(String topic, OrderEvent event) {
    Span currentSpan = tracer.currentSpan();
    ProducerRecord<String, OrderEvent> record = new ProducerRecord<>(topic, event);
    propagator.inject(currentSpan.context(), record.headers(), (carrier, key, value) -> carrier.add(key, value.getBytes()));
    kafkaTemplate.send(record);
}
```

This exact code explicitly injects trace context into a Kafka record's headers so the consuming service can continue the same trace.

---

## 9. Advanced Concepts

Choosing to assume propagation versus explicitly verifying it dramatically affects how many transport paths silently break tracing.

### 9.1 Assuming Propagation Works Everywhere

Assuming propagation works automatically for every kind of call breaks silently for asynchronous or message based communication paths.

### 9.2 Explicitly Verifying Propagation

Explicitly verifying propagation for each transport type used instead catches gaps before they show up as broken traces in production.

![Assuming propagation works automatically for every kind of call breaking silently for asynchronous or message based communication paths compared to explicitly verifying propagation for each transport type used instead catching gaps before they show up as broken traces in production](../images/spring-boot-microservices-a-to-z-context-propagation/1788325651038-71345647.png)

---

## 10. Practical / Real-World Usage

An order service using both HTTP and Kafka shows exactly why per transport verification matters.

- An order service calls payment service over HTTP with full propagation
- The same order service then publishes a Kafka event without propagation headers
- The HTTP call stays connected while the Kafka consumer starts a broken new trace
- The gap is only found once someone explicitly checks the Kafka path

![Order service calling payment service over http with full propagation with the same order service then publishing a Kafka event without propagation headers so the http call stays connected while the Kafka consumer starts a broken new trace](../images/spring-boot-microservices-a-to-z-context-propagation/1788325651616-179928873.png)

---

## 11. Error Handling & Troubleshooting

Most context propagation issues trace back to a transport type that was never explicitly instrumented.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace breaks at a specific service boundary | That boundary uses a transport type without propagation support | Add explicit propagation instrumentation for that transport |
| Async processing starts a disconnected new trace | Context was not carried across the async execution boundary | Propagate context explicitly into async tasks and thread pools |
| Messaging consumers never continue the producer's trace | Message headers were never populated with propagation data | Inject and extract trace context explicitly around message headers |
| Propagation works in one environment but not another | Different tracing library versions or configurations were used | Standardize tracing library versions and configuration across environments |

> **Note**
> 
> Context propagation only keeps a trace connected when every transport type a request crosses is verified to carry it correctly.

---

## 12. Testing Performance & Security

### Testing

Test propagation explicitly across every transport type a platform uses including HTTP messaging and async paths.

### Performance

Propagating a small set of header values adds negligible overhead compared to the network call it accompanies.

### Security

Propagation headers should be limited to tracing metadata and never carry sensitive application data.

---

## 13. Best Practices

- Verify propagation explicitly for every transport type in use
- Propagate context deliberately across async and messaging boundaries
- Standardize tracing library versions across every environment
- Keep propagation headers limited to tracing metadata only
- Test propagation as part of any new service or integration added to a platform

### Key Takeaway

1. Context propagation carries trace and span identity across every network call
2. Different transport types each need their own propagation mechanism
3. Explicit verification catches gaps before they reach production
4. It is what makes distributed tracing truly distributed rather than isolated per service

