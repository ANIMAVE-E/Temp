# WebClient

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-webclient-m37

*WebClient is Spring's non blocking HTTP client that calls other services without tying up a thread while waiting for a response.*

![Service code calling WebClient get or post sending a non blocking request to a remote API with the result delivered as a Mono or Flux](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502958282-33177296.png)

---

## 1. What is WebClient?

WebClient is Spring's reactive HTTP client for calling external services and returns Mono or Flux instead of a synchronous result.

It is part of the Spring WebFlux module though it can be used in any application including a traditional Spring MVC one.

It replaces RestTemplate which is now in maintenance mode with no further feature development.

> 💡 **Definition**
> 
> WebClient is Spring's non blocking reactive HTTP client for making outbound calls to other services. Every request returns a Mono or Flux representing the eventual response rather than blocking the calling thread. It supports request building header configuration and reactive response handling through a fluent API.

---

## 2. Why WebClient Matters

RestTemplate blocks the calling thread for the entire duration of every outbound HTTP call.

In a microservices architecture with many downstream calls that blocking model quickly becomes a concurrency bottleneck.

### What WebClient Improves

- No thread blocked while waiting for a downstream service to respond
- Natural composition of multiple outbound calls through reactive operators
- Consistent programming model shared with the rest of a WebFlux application
- Built in support for streaming responses and reactive error handling

---

## 3. Analogy: The Hotel Concierge

A hotel concierge places a call for a guest then continues helping other guests. They return with the answer when it is ready.

> 💡 **Analogy**
> 
> A good hotel concierge does not stand frozen holding the phone waiting on hold for one guest's request. They place the call step away to help other guests and come back once an answer arrives. WebClient behaves the same way toward downstream services. It fires off a request and frees the calling thread to do other work while waiting for the response.

![A hotel concierge placing a call for a guest continuing to help other guests and returning with the answer when ready](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502959305-916469831.png)

---

## 4. Core Concepts

WebClient represents a clear generational shift away from Spring's older blocking HTTP client.

### 4.1 RestTemplate

RestTemplate blocks the calling thread for each call and is now in maintenance mode receiving no new features.

### 4.2 WebClient

WebClient is fully non blocking and is the recommended HTTP client for all new Spring code regardless of whether the calling application itself uses WebFlux.

![RestTemplate representing a blocking thread per call model now in maintenance mode compared against WebClient representing a non blocking reactive call recommended for all new code](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502960072-484719350.png)

---

## 5. How It Works

A WebClient call builds a request declaratively before subscribing to its eventual response.

1. A request is built with a target uri and any needed headers
2. retrieve is called to begin extracting the response
3. The response status is checked before the body is extracted
4. The body is returned as a Mono or Flux with no thread blocked while waiting

![A request built with uri and headers calling retrieve checking status extracting the body as Mono or Flux with no thread blocked while waiting](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502960809-62348080.png)

---

## 6. Architecture & Components

WebClient's fluent builder API mirrors the shape of an HTTP request itself.

- WebClient.Builder for configuring shared settings such as a base URL
- Method selectors such as get and post starting a request
- retrieve for the common case of extracting a decoded body
- exchangeToMono or exchangeToFlux for cases needing full control over the raw response

| Client | Model |
|---|---|
| RestTemplate | Blocking synchronous calls |
| WebClient | Non blocking reactive calls |

---

## 7. Setup & Configuration

A WebClient bean is typically created once and shared across the application through a configuration class.

**java**

```java
@Bean
public WebClient inventoryWebClient(WebClient.Builder builder) {
    return builder
        .baseUrl("https://inventory-service/api")
        .build();
}
```

The injected builder respects any auto configured settings such as codecs and connection pooling already present in the application.

---

## 8. Basic Implementation

A service method uses WebClient to call an inventory service and extract a reactive result.

**java**

```java
public Mono<StockLevel> getStock(String sku) {
    return webClient.get()
        .uri("/stock/{sku}", sku)
        .retrieve()
        .bodyToMono(StockLevel.class);
}
```

Error handling can be chained directly onto the same reactive pipeline.

**java**

```java
public Mono<StockLevel> getStock(String sku) {
    return webClient.get()
        .uri("/stock/{sku}", sku)
        .retrieve()
        .onStatus(HttpStatusCode::is4xxClientError, response -> Mono.error(new StockNotFoundException(sku)))
        .bodyToMono(StockLevel.class);
}
```

---

## 9. Advanced Concepts

Combining multiple independent WebClient calls concurrently is where reactive composition really pays off.

### 9.1 Combining Independent Calls

zip runs two independent WebClient calls concurrently and combines their results once both complete finishing faster than calling them one after another.

### 9.2 Timeouts And Retries

timeout and retry operators applied to a WebClient call add resilience against a slow or momentarily failing downstream service.

![Two independent WebClient calls combined with zip completing concurrently finishing faster than calling them sequentially](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502961554-428739681.png)

---

## 10. Practical / Real-World Usage

An order service calling two downstream services concurrently shows WebClient composing independent calls efficiently.

- The order service calls the inventory service through WebClient
- It simultaneously calls the pricing service through a separate WebClient call
- Both results are combined with zip once they both complete
- A single composed response returns to the caller faster than sequential calls would allow

![An order service calling inventory and pricing services through WebClient combining both results with zip into a single composed response](../images/spring-boot-microservices-a-to-z-webclient-m37/1788502962254-877852620.png)

---

## 11. Error Handling & Troubleshooting

WebClient related bugs usually come from missing error handling or accidentally blocking on the result.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream 4xx or 5xx response is not handled explicitly | No onStatus handler was added to the request chain | Add onStatus handlers mapping error responses to meaningful exceptions |
| Calling block on the returned Mono stalls the event loop | The result was extracted synchronously inside a reactive handler | Return or chain the Mono instead of calling block inside reactive code |
| A slow downstream service hangs a request indefinitely | No timeout was configured on the WebClient call | Add an explicit timeout operator to bound how long the call can take |
| Connection pool exhaustion under load | The default connection pool size does not match real downstream call volume | Tune the underlying HTTP client's connection pool settings |

> **Note**
> 
> Calling block on a WebClient response inside a WebFlux handler defeats the framework's entire non blocking design. Reserve block for standalone scripts or tests outside a reactive request path.

---

## 12. Testing Performance & Security

### Testing

Use MockWebServer or WireMock to simulate downstream responses and verify WebClient calls behave correctly under different scenarios.

### Performance

WebClient's non blocking model shines most when an application makes many concurrent outbound calls to slow downstream services.

### Security

Configure TLS and authentication headers consistently across WebClient instances calling secured downstream services.

---

## 13. Best Practices

- Create WebClient instances once through a shared bean rather than per call
- Always add explicit error handling for non 2xx responses
- Set timeouts on every outbound call to a downstream service
- Combine independent calls with zip instead of chaining them sequentially
- Never call block on a WebClient response inside reactive request handling code

### Key Takeaway

1. WebClient is Spring's non blocking HTTP client replacing the now maintenance mode RestTemplate
2. Every call returns a Mono or Flux instead of blocking the calling thread
3. zip lets independent downstream calls run concurrently instead of sequentially
4. Explicit error handling and timeouts are essential for resilient downstream calls

