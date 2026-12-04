# WebClient

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-webclient

*WebClient handles both blocking and non blocking reactive calls beyond what RestClient handles as blocking synchronous calls built on Project Reactor's Mono and Flux types.*

![RestClient handles blocking synchronous calls with webclient handling both blocking and non blocking reactive calls built on project reactors mono and flux types](../images/spring-boot-microservices-a-to-z-webclient/1788170630576-264409473.png)

---

## 1. What is WebClient?

Mono represents zero or one asynchronous result.

Flux represents zero to many asynchronous results.

Nothing happens until something subscribes to the stream.

> 💡 **Definition**
> 
> WebClient is Spring's reactive HTTP client returning Mono or Flux publishers that only trigger an actual network call once subscribed.

---

## 2. Why WebClient Matters

A blocking client ties up a thread for the entire duration of a network call limiting concurrent throughput.

WebClient's non blocking nature lets a single thread handle many concurrent calls without ever waiting idle.

### What WebClient Provides

- Non blocking high throughput calling
- Support for both blocking and reactive usage styles
- Composable operators for combining multiple calls
- Natural fan out patterns calling multiple services concurrently

---

## 3. Analogy: A Kitchen That Never Stands Idle

Picture a kitchen that takes many orders without standing idle waiting where staff move on to the next task while food cooks in the background and every order is handled eventually without blocking the next one.

> 💡 **Analogy**
> 
> A kitchen that takes many orders without standing idle waiting has staff move on to the next task while food cooks in the background. Every order is handled eventually without blocking the next one from starting. WebClient processes calls the exact same non blocking way.

![A kitchen that takes many orders without standing idle waiting with staff moving on to the next task while food cooks in the background and every order handled eventually without blocking the next one](../images/spring-boot-microservices-a-to-z-webclient/1788170631264-672007528.png)

---

## 4. Core Concepts

A few core ideas define exactly how WebClient behaves.

### 4.1 Mono

Mono represents zero or one asynchronous result.

### 4.2 Flux

Flux represents zero to many asynchronous results.

### 4.3 Lazy Subscription

Nothing happens until something subscribes to the stream.

![Core webclient ideas including mono represents zero or one asynchronous result flux represents zero to many asynchronous results and nothing happens until something subscribes to the stream](../images/spring-boot-microservices-a-to-z-webclient/1788170631881-932905317.png)

---

## 5. How It Works

A publisher returned by WebClient only performs its actual network call once subscribed.

1. Code builds a request and calls retrieve or exchange
2. A call to bodyToMono returns a publisher immediately
3. The actual network call only starts once subscribed
4. The calling thread is free to do other work meanwhile

![Code building a request and calling retrieve or exchange with a call to body to mono returning a publisher immediately the actual network call only starting once subscribed and the calling thread free to do other work meanwhile](../images/spring-boot-microservices-a-to-z-webclient/1788170632567-843642304.png)

---

## 6. Architecture & Components

WebClient builds on Project Reactor's reactive streams foundation.

- WebClient.Builder as the configuration entry point
- Mono as a publisher for a single value
- Flux as a publisher for multiple values
- Reactor Netty as the default non blocking transport implementation

| Usage Style | Tradeoff |
|---|---|
| Calling block on a Mono | Forces synchronous waiting behavior giving simpler code but throwing away the non blocking advantage |
| Staying reactive throughout instead | Preserves high throughput but requires reactive style code |

---

## 7. Setup & Configuration

A WebClient bean is configured with a base URL targeting a specific service.

**java**

```java
@Bean
public WebClient inventoryWebClient(WebClient.Builder builder) { return builder.baseUrl("http://inventory-service:8082").build();
}
```

This exact bean configures a WebClient targeting inventory-service's base URL.

---

## 8. Basic Implementation

A reactive call returns a Mono rather than blocking immediately.

**java**

```java
public Mono<AvailabilityResponse> checkAvailability(String productId) { return inventoryWebClient.get().uri("/internal/inventory/{id}/availability", productId).retrieve().bodyToMono(AvailabilityResponse.class);
}
```

This exact method returns a Mono immediately without blocking the calling thread.

---

## 9. Advanced Concepts

Choosing to block versus staying reactive throughout dramatically affects whether WebClient's actual advantage is realized.

### 9.1 Calling Block

Calling block on a Mono forces synchronous waiting behavior giving simpler code but throwing away the non blocking advantage.

### 9.2 Staying Reactive

Staying reactive throughout instead preserves high throughput but requires reactive style code.

![Calling block on a mono forcing synchronous waiting behavior giving simpler code but throwing away the non blocking advantage compared to staying reactive throughout instead preserving high throughput but requiring reactive style code](../images/spring-boot-microservices-a-to-z-webclient/1788170633366-293979817.png)

---

## 10. Practical / Real-World Usage

Notification service fanning out to many providers shows exactly why WebClient's concurrency advantage matters.

- Notification service fans out to many providers
- WebClient calls email SMS and push providers concurrently
- All three complete faster than calling them one at a time
- No thread sat idle waiting on any single provider's response

![Notification service fanning out to many providers with webclient calling email sms and push providers concurrently so all three complete faster than calling them one at a time](../images/spring-boot-microservices-a-to-z-webclient/1788170633963-393417712.png)

---

## 11. Error Handling & Troubleshooting

Most WebClient related issues trace back to accidentally blocking a reactive chain.

| Problem | Likely Cause | Fix |
|---|---|---|
| A reactive service's throughput stays no better than blocking | Code called block on every Mono defeating the purpose | Stay fully reactive by chaining operators rather than blocking |
| Deadlocks inside a reactive pipeline | block was called from within a reactive scheduler thread | Never call block from inside a reactive chain |
| Errors from a downstream call go unnoticed | No onErrorResume or error operator was applied | Add explicit error handling operators to the reactive chain |
| A Flux never emits anything | Nothing ever subscribed to the returned publisher | Verify something downstream subscribes to the stream |

> **Note**
> 
> A Mono or Flux does nothing at all until something subscribes to it.

---

## 12. Testing Performance & Security

### Testing

Verify a reactive chain emits the expected result once subscribed using StepVerifier.

### Performance

WebClient's non blocking nature lets far fewer threads handle far more concurrent calls than a blocking client would allow.

### Security

WebClient supports the exact same interceptor style authentication propagation as RestClient.

---

## 13. Best Practices

- Choose WebClient when genuine reactive non blocking behavior is needed
- Avoid calling block inside a reactive pipeline
- Use fan out patterns to call multiple services concurrently
- Add explicit error handling operators to every reactive chain
- Test reactive streams using StepVerifier rather than blocking assertions

### Key Takeaway

1. WebClient supports both blocking and non blocking reactive calls
2. Mono and Flux are lazy publishers until subscribed
3. Staying reactive throughout preserves WebClient's real throughput advantage
4. It suits high concurrency scenarios like fanning out to multiple services

