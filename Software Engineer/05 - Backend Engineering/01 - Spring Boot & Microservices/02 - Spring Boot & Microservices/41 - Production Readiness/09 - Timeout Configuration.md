# Timeout Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-timeout-configuration

*Timeout configuration puts a hard limit on how long a Spring Boot application will wait for something before giving up.*

![A call being made and checked against a time limit resulting in a timeout error when exceeded](../images/spring-boot-microservices-a-to-z-timeout-configuration/1788694575095-39677290.png)

---

## 1. What is Timeout Configuration?

Every network call a service makes could in theory hang forever without a timeout in place.

Timeout configuration bounds how long a call to a database an HTTP client or an internal component is allowed to take.

This applies to several layers at once including the HikariCP connection-timeout covered earlier and outbound HTTP clients like RestTemplate or WebClient.

Without sensible timeouts a single slow dependency can quietly stall an entire service.

Timeout values also directly shape how retry configuration covered in the next topic actually behaves.

> 💡 **Definition**
> 
> Timeout configuration is the set of properties and code level settings that cap how long a Spring Boot application waits for a network call or operation to complete before failing it.

---

## 2. Why Timeout Configuration Matters

A slow dependency without a timeout can hold a thread hostage indefinitely.

Once enough threads get stuck waiting the entire service can grind to a halt even though the root cause is a single downstream system.

### What Timeout Configuration Provides

- A predictable upper bound on how long any single call can take
- Protection for the thread pool covered in the previous topic from being exhausted by hangs
- A clear failure signal instead of an indefinite silent wait
- A foundation retry logic can build on safely

---

## 3. Analogy: A Coffee Shop Drive Through With A Maximum Wait

Think of a timeout like a drive through that promises an order within a set number of minutes or it gets canceled.

> 💡 **Analogy**
> 
> A busy drive through cannot let one car sit at the window indefinitely while the kitchen struggles with a complicated order. A clear maximum wait time is set and if the order is not ready in time the car is asked to pull forward so the line keeps moving. The customer gets a clear signal instead of sitting there wondering if anything is happening at all. Timeout configuration gives a Spring Boot application that exact same discipline for any call it makes to another system.

![An order being placed and checked against a time limit leading to the car being waved forward if not ready](../images/spring-boot-microservices-a-to-z-timeout-configuration/1788694575693-645564179.png)

---

## 4. Core Concepts

Timeouts show up in several distinct places across a typical service.

### 4.1 Connect Timeout

This bounds how long a client waits just to establish a network connection before giving up.

### 4.2 Read Timeout

This bounds how long a client waits for a response after the connection is already established.

### 4.3 Resilience4j TimeLimiter

This wraps a call and cancels it after a configured duration regardless of what the underlying client itself is doing.

### 4.4 Async Request Timeout

spring.mvc.async.request-timeout bounds how long an asynchronous web request can take before the container gives up on it.

---

## 5. How It Works

A timeout wraps a call with a clock that fires a failure once the limit is reached.

1. The application initiates a call to a database or another service
2. A timer starts counting from the moment the call begins
3. If a response arrives before the limit the result returns normally
4. If the limit is reached first the call gets interrupted and treated as a failure
5. The calling code handles that failure the same way it would handle any other error

---

## 6. Architecture & Components

Timeouts apply independently at every layer a request passes through.

- The HTTP client's own connect and read timeout settings
- HikariCP's connection-timeout covered earlier for database access
- A Resilience4j TimeLimiter wrapping a specific call
- The embedded server's async request timeout for long running web requests

| Layer | Timeout Setting | Typical Symptom If Missing |
|---|---|---|
| HTTP client | connect and read timeout | A hung outbound call ties up a thread indefinitely |
| Database pool | connection-timeout | A request waits forever for a free connection |
| Async web request | spring.mvc.async.request-timeout | A client connection hangs open with no response |

---

## 7. Setup & Configuration

A WebClient can be built with explicit connect and read timeouts applied consistently.

**yaml**

```yaml
resilience4j:
  timelimiter:
    instances:
      inventoryLookup:
        timeout-duration: 2s
spring:
  mvc:
    async:
      request-timeout: 5000
```

---

## 8. Basic Implementation

A WebClient bean can set connect and response timeouts directly through its underlying HTTP connector.

**java**

```java
@Bean
public WebClient inventoryClient() {
    HttpClient httpClient = HttpClient.create()
        .option(ChannelOption.CONNECT_TIMEOUT_MILLIS, 2000)
        .responseTimeout(Duration.ofSeconds(3));

    return WebClient.builder()
        .baseUrl("https://inventory.internal")
        .clientConnector(new ReactorClientHttpConnector(httpClient))
        .build();
}
```

Every call made through this client now fails fast instead of hanging if the inventory service is slow or unreachable.

---

## 9. Advanced Concepts

Two refinements matter once timeout values need to hold up under real production conditions.

### 9.1 Layering Timeouts Correctly

An outer timeout should always be slightly longer than the timeouts of everything it calls. Otherwise the outer layer gives up before the inner one even had a chance to fail cleanly.

### 9.2 Feeding Into Retry Logic

A timeout by itself only stops a hang. Deciding whether to try the call again belongs to retry configuration which is covered directly in the next topic.

---

## 10. Practical / Real-World Usage

An order service calls an inventory service and needs a sensible timeout budget across the whole chain.

- The inbound web request has an overall budget of five seconds
- The outbound call to inventory is capped at two seconds
- A slow inventory response triggers the two second timeout well before the five second budget runs out
- The order service returns a clear error to its own caller instead of hanging

---

## 11. Error Handling & Troubleshooting

Timeout related problems usually appear as intermittent slowness rather than a clear consistent failure.

| Problem | Likely Cause | Fix |
|---|---|---|
| Threads pile up during a dependency slowdown | No read timeout was ever configured on the client | Set an explicit read timeout on every outbound HTTP client |
| An outer request times out before an inner failure is even reported | Timeouts are not layered with enough margin between them | Give the outer timeout more headroom than every inner timeout |
| A batch job hangs indefinitely on a stuck connection | The database pool has no connection-timeout configured | Set connection-timeout explicitly on the HikariCP pool |

> **Note**
> 
> A timeout that is too aggressive causes needless failures under normal load. A timeout that is too generous defeats the entire purpose. Base every value on real measured latency rather than a guess.

---

## 12. Testing Performance & Security

### Testing

Simulate a slow dependency in a test using a delayed mock response and confirm the configured timeout actually fires.

### Performance

Well tuned timeouts protect throughput by freeing up threads quickly instead of letting them sit blocked on a slow dependency.

### Security

A missing timeout on an outbound call can be exploited to exhaust the calling service's thread pool through a deliberately slow response.

---

## 13. Best Practices

- Set an explicit connect and read timeout on every outbound HTTP client
- Layer timeouts so outer limits always exceed inner ones with margin to spare
- Base timeout values on measured latency rather than a guess
- Combine timeouts with retry configuration rather than relying on either alone
- Review timeout values whenever a dependency's typical latency changes

### Key Takeaway

1. Timeout configuration bounds how long any single call is allowed to take
2. Timeouts exist at multiple layers including HTTP clients and the database pool
3. Layering timeouts with enough margin avoids confusing overlapping failures
4. Sensible timeouts are the foundation the next topic's retry logic depends on

