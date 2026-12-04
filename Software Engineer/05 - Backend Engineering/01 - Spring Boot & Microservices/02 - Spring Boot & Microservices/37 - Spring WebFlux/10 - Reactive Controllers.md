# Reactive Controllers

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-controllers

*A reactive controller looks like an ordinary Spring MVC controller but returns Mono and Flux letting the entire request handle non blocking end to end.*

![An incoming HTTP request handled by a RestController method returning Mono or Flux with the WebFlux runtime subscribing and writing the response as it resolves](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502861719-625164261.png)

---

## 1. What is a Reactive Controller?

A reactive controller is a WebFlux controller annotated the same way as a Spring MVC controller but returning Mono or Flux instead of plain objects.

The WebFlux runtime subscribes to that returned Publisher and writes the HTTP response once it resolves.

The handler method itself returns almost immediately since it only builds a pipeline rather than executing it synchronously.

> 💡 **Definition**
> 
> A reactive controller is a RestController style class whose methods return Mono or Flux instead of plain domain objects. The method body builds and returns a reactive pipeline without blocking. Spring WebFlux subscribes to that pipeline and streams the resolved result back to the client as an HTTP response.

---

## 2. Why Reactive Controllers Matter

A controller that blocks internally even briefly ties up one of WebFlux's small number of event loop threads defeating the framework's purpose.

Writing every handler reactively keeps the entire request path non blocking from the network layer down to the data layer.

### What Reactive Controllers Enable

- A request path that stays fully non blocking from entry to response
- Native support for streaming responses such as server sent events
- Declarative composition of validation transformation and downstream calls
- High concurrency without dedicating a thread to every in flight request

---

## 3. Analogy: The Call Center Agent

A call center agent takes a call and passes the request to the back office. The agent is freed for the next call and the answer is delivered when ready.

> 💡 **Analogy**
> 
> A skilled call center agent does not stay on hold in silence waiting for the back office to finish researching one caller's question. They log the request pass it along and immediately take the next call. A reactive controller works the same way. It hands off the actual work to a reactive pipeline and stays free to handle other requests while that work completes.

![A call center agent taking a call passing it to the back office and becoming free for the next call while the answer is delivered when ready](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502862870-244828375.png)

---

## 4. Core Concepts

The chosen return type shapes exactly how the response is delivered to the client.

### 4.1 Mono And Flux Responses

A Mono produces a single JSON body while a Flux streams a JSON array or a continuous sequence of items depending on the configured media type.

### 4.2 Server Sent Events

A Flux returned with a text event stream media type keeps the connection open and pushes new events to the client as they occur.

![A controller return type split between Mono for a single JSON body Flux for a streamed JSON array and Flux with server sent events for a continuous event stream](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502863913-613333942.png)

---

## 5. How It Works

Request bodies and validation both integrate naturally into the reactive pipeline a controller returns.

1. A request body arrives and is decoded into a Mono of the target request type
2. Reactive validation is applied to that decoded value
3. The validated value is chained into a downstream service call
4. The service's result is composed into the final response and returned

![A request body decoded into a Mono validated reactively chained into a service call and composed into a returned response](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502864609-938315073.png)

---

## 6. Architecture & Components

A reactive controller has access to the same low level request context that Spring MVC exposes through its own reactive equivalents.

- RestController and RequestMapping annotations working identically to Spring MVC
- ServerWebExchange giving direct low level access to the request and response
- Reactive codecs handling JSON serialization for Mono and Flux bodies automatically
- ResponseEntity wrapping a Mono when explicit status codes or headers are needed

| Return Type | Typical Media Type |
|---|---|
| Mono of an object | application/json |
| Flux of an object | application/json as a streamed array |
| Flux with SSE | text/event-stream |

---

## 7. Setup & Configuration

No special configuration is required beyond having the WebFlux starter present on the classpath.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Controllers are declared and scanned exactly as they would be under Spring MVC.

---

## 8. Basic Implementation

A reactive controller handling a create order request chains validation and persistence in one pipeline.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @PostMapping
    public Mono<OrderResponse> createOrder(@Valid @RequestBody Mono<CreateOrderRequest> request) {
        return request
            .flatMap(orderService::create)
            .map(order -> new OrderResponse(order.getId(), order.getStatus()));
    }
}
```

Accepting the request body as a Mono lets validation and processing chain naturally into the same reactive pipeline.

---

## 9. Advanced Concepts

ServerWebExchange gives a controller direct access to low level request and response details when the standard annotations are not enough.

### 9.1 Accessing ServerWebExchange

Injecting ServerWebExchange as a parameter lets a method read raw headers or manipulate the response directly for cases needing finer control than annotations provide.

### 9.2 Streaming With Server Sent Events

Returning a Flux with produces set to text event stream turns an endpoint into a live push channel the client keeps open for continuous updates.

![A ServerWebExchange injected letting a method read request headers directly and manipulate the response directly for fine grained low level control](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502865326-775389870.png)

---

## 10. Practical / Real-World Usage

A live order dashboard shows a reactive controller streaming updates through server sent events.

- The dashboard endpoint returns a Flux configured for server sent events
- A browser opens a persistent connection to that endpoint
- New order events are pushed to the browser as they happen
- The dashboard updates in real time with no manual polling required

![A live order dashboard using an SSE endpoint where a browser opens a persistent connection and receives pushed events for real time updates](../images/spring-boot-microservices-a-to-z-reactive-controllers/1788502866010-601978501.png)

---

## 11. Error Handling & Troubleshooting

Reactive controller bugs usually come from accidentally reintroducing blocking behavior or mishandling the request body Mono.

| Problem | Likely Cause | Fix |
|---|---|---|
| A handler blocks the event loop under load | A blocking JDBC or HTTP call runs synchronously inside the method | Replace blocking calls with reactive equivalents throughout the handler |
| Request body validation never runs | Valid was applied to the wrong type when the body is wrapped in a Mono | Ensure validation annotations target the actual decoded type correctly |
| SSE connection closes unexpectedly | The underlying Flux completed or errored instead of continuing indefinitely | Verify the event source Flux is designed to emit continuously without terminating |
| Response never gets sent to the client | The returned Mono or Flux never completes because its upstream never terminates | Confirm every upstream source in the chain eventually completes or errors |

> **Note**
> 
> Wrapping a request body as Mono lets validation and processing chain into the reactive pipeline naturally instead of decoding the body synchronously before the method runs.

---

## 12. Testing Performance & Security

### Testing

Use WebTestClient to test reactive controllers end to end including streaming responses without needing a running server.

### Performance

A properly non blocking controller sustains far more concurrent connections than an equivalent blocking implementation under the same hardware.

### Security

Reactive Spring Security integrates with reactive controllers through a filter chain that must be configured separately from the traditional servlet based setup.

---

## 13. Best Practices

- Keep every call inside a reactive controller fully non blocking
- Chain validation and downstream calls into the same reactive pipeline rather than breaking the flow
- Use server sent events for genuine push scenarios rather than client side polling
- Reach for ServerWebExchange only when the standard annotations are insufficient
- Test reactive controllers with WebTestClient rather than tools built for blocking MVC

### Key Takeaway

1. A reactive controller returns Mono or Flux letting WebFlux subscribe and stream the response
2. Request bodies wrapped as Mono let validation and processing chain naturally
3. Server sent events turn a Flux endpoint into a real time push channel
4. Keeping the entire handler non blocking is essential to realizing WebFlux's concurrency benefits

