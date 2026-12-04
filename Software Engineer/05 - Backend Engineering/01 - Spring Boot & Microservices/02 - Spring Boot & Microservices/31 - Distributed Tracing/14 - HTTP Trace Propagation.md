# HTTP Trace Propagation

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-http-trace-propagation

*HTTP trace propagation carries trace context across every HTTP call since without it each service would start an unrelated disconnected trace.*

![Trace sampling covered which requests get fully recorded while http trace propagation carries trace context across every http call since without it each service would start an unrelated disconnected trace](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326508154-629196315.png)

---

## 1. What is HTTP Trace Propagation?

A propagation header carries trace id span id and sampled flag.

The outgoing client injects the header before sending the request.

The receiving server extracts the header before handling the request.

> 💡 **Definition**
> 
> HTTP trace propagation is the mechanism where a propagation header carries trace id span id and sampled flag the outgoing client injects the header before sending the request and the receiving server extracts the header before handling the request.

---

## 2. Why HTTP Trace Propagation Matters

Mixing incompatible propagation formats across different services silently breaks trace continuity with no obvious error raised.

Standardizing on one shared propagation format platform wide instead keeps traces connected across every service regardless of language.

### What Consistent Propagation Provides

- Complete traces that span every service in a request chain
- Interoperability across services written in different languages
- No silent breakage that is hard to notice until debugging
- A single format that every team can rely on without guessing

---

## 3. Analogy: A Relay Race

Picture a relay race where each runner passes the same baton forward where the baton carries the race identity from one runner to the next and dropping the baton would break the chain of the race entirely.

> 💡 **Analogy**
> 
> A relay race where each runner passes the same baton forward has the baton carry the race identity from one runner to the next. Dropping the baton would break the chain of the race entirely and disqualify the team. HTTP trace propagation is that same baton carried across every service call.

![A relay race where each runner passes the same baton forward where the baton carries the race identity from one runner to the next and dropping the baton would break the chain of the race entirely](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326508896-335386660.png)

---

## 4. Core Concepts

A few core ideas define exactly how HTTP trace propagation behaves.

### 4.1 The Propagation Header

A propagation header carries trace id span id and sampled flag.

### 4.2 Injection

The outgoing client injects the header before sending the request.

### 4.3 Extraction

The receiving server extracts the header before handling the request.

![Core propagation ideas including a propagation header carries trace id span id and sampled flag the outgoing client injects the header before sending the request and the receiving server extracts the header before handling the request](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326509509-819036501.png)

---

## 5. How It Works

A header travels alongside a normal HTTP request carrying just enough context to reconnect two spans.

1. Service A starts a span for an outgoing http call to Service B
2. The http client injects the propagation header into the request
3. Service B receives the request and extracts the header values
4. Service B starts a new span as a child of the extracted context

![Service a starting a span for an outgoing http call to service b the http client injecting the propagation header into the request service b receiving the request and extracting the header values and service b starting a new span as a child of the extracted context](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326510101-296844102.png)

---

## 6. Architecture & Components

Propagation sits in the HTTP client and server layers as a thin instrumentation wrapper.

- A propagation format such as W3C trace context or B3
- Client interceptors that inject headers on outgoing calls
- Server filters that extract headers on incoming requests
- A shared library ensuring every service speaks the same format

| Format Choice | Tradeoff |
|---|---|
| Mixing incompatible propagation formats across different services | Silently breaks trace continuity with no obvious error raised |
| Standardizing on one shared propagation format platform wide instead | Keeps traces connected across every service regardless of language |

---

## 7. Setup & Configuration

Micrometer Tracing enables W3C trace context propagation through a single dependency and a small config flag.

**yaml**

```yaml
management:
  tracing:
    propagation:
      type: w3c
```

This exact configuration makes every outgoing and incoming call use the W3C trace context format.

---

## 8. Basic Implementation

Inspecting the propagated header on an incoming request confirms propagation is working end to end.

**java**

```java
@GetMapping("/orders")
public String orders(@RequestHeader("traceparent") String traceparent) {
    log.info("received traceparent");
    return "ok";
}
```

This exact endpoint logs the incoming traceparent header confirming the upstream service propagated its trace context correctly.

---

## 9. Advanced Concepts

Choosing mixed formats versus one shared format changes whether traces stay connected across a diverse platform.

### 9.1 Mixed Formats

Mixing incompatible propagation formats across different services silently breaks trace continuity with no obvious error raised.

### 9.2 One Shared Format

Standardizing on one shared propagation format platform wide instead keeps traces connected across every service regardless of language.

![Mixing incompatible propagation formats across different services silently breaking trace continuity with no obvious error raised compared to standardizing on one shared propagation format platform wide instead which keeps traces connected across every service regardless of language](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326510797-251214248.png)

---

## 10. Practical / Real-World Usage

Tracking down a trace that stops mid chain shows exactly how a missing header reveals itself in practice.

- An engineer notices a trace stops at one service boundary
- They inspect the outgoing request and find a missing propagation header
- Adding the missing client instrumentation reconnects the full trace
- The team adds a check ensuring every new service propagates headers

![Engineer noticing a trace stops at one service boundary them inspecting the outgoing request and finding a missing propagation header and adding the missing client instrumentation reconnecting the full trace](../images/spring-boot-microservices-a-to-z-http-trace-propagation/1788326511460-966405867.png)

---

## 11. Error Handling & Troubleshooting

Most propagation issues trace back to a missing header a format mismatch or an uninstrumented HTTP client.

| Problem | Likely Cause | Fix |
|---|---|---|
| A trace breaks at one particular service | That service uses an uninstrumented HTTP client | Wrap the client with tracing instrumentation that injects headers |
| Spans never link into a single trace | Two services use incompatible propagation formats | Standardize every service on the same propagation format |
| Headers appear present but context is still lost | The receiving side never extracts the incoming header | Verify server instrumentation extracts the propagation header |
| Only some requests show broken traces | A code path bypasses the shared HTTP client wrapper | Route every outgoing call through the instrumented client |

> **Note**
> 
> HTTP trace propagation only keeps a trace intact when every service in the chain injects and extracts the same header format.

---

## 12. Testing Performance & Security

### Testing

Verify a multi service request produces one continuous trace with no missing spans at any boundary.

### Performance

Propagation headers add negligible size to a request and have no meaningful performance cost.

### Security

Propagation headers should never carry sensitive data since they cross every service boundary and get logged widely.

---

## 13. Best Practices

- Standardize on one propagation format across the whole platform
- Route every outgoing call through instrumented HTTP clients
- Never place sensitive data inside propagation headers
- Verify new services propagate headers before they go live
- Add automated checks that catch broken traces early

### Key Takeaway

1. HTTP trace propagation carries trace context across service calls
2. A shared format keeps traces connected across a diverse platform
3. Missing instrumentation on one client breaks the whole trace chain
4. The next topic covers propagating trace context over Kafka messages

