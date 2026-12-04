# WebFlux

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-webflux

*Spring WebFlux is Spring's fully non blocking reactive web framework built on Project Reactor and Netty as an alternative to traditional Spring MVC.*

![An incoming HTTP request handled by Netty's event loop routed through DispatcherHandler to a handler with the response streamed back reactively](../images/spring-boot-microservices-a-to-z-webflux/1788502760642-51405743.png)

---

## 1. What is WebFlux?

WebFlux is Spring's reactive web framework built from the ground up around non blocking IO and Reactive Streams.

It runs by default on Netty an asynchronous event driven network runtime rather than a traditional thread per request servlet container.

Handlers return Mono or Flux instead of plain objects letting the whole request lifecycle stay non blocking end to end.

> 💡 **Definition**
> 
> WebFlux is Spring's reactive web framework offering an alternative to Spring MVC for building non blocking applications. It runs on Netty by default and integrates with Project Reactor for Mono and Flux based handler signatures. It supports both annotated controllers similar to Spring MVC and a functional endpoint style built from router functions.

---

## 2. Why WebFlux Matters

Spring MVC's thread per request model needs roughly one thread per concurrent in flight request under its traditional servlet container.

WebFlux handles far higher concurrency using a small fixed event loop thread pool since no thread sits idle waiting on IO.

### What WebFlux Provides

- High concurrency support using a small fixed number of threads
- A natural fit for services that spend significant time waiting on downstream IO
- Full interoperability with the broader reactive JVM ecosystem through Reactive Streams
- Two distinct programming models covering both familiar and fully functional styles

---

## 3. Analogy: The Modern Automated Factory

A modern automated factory lets a few operators supervise many machines producing continuous high output far more efficiently than one worker per machine.

> 💡 **Analogy**
> 
> An old fashioned factory assigns one dedicated worker to each single machine. A modern automated factory instead lets a handful of operators supervise dozens of machines running continuously producing far higher output with far fewer people. WebFlux gives a server the same efficiency. A small handful of event loop threads supervise thousands of concurrent connections instead of needing one thread per connection.

![A modern automated factory where a few operators supervise many machines producing continuous high output far more efficiently](../images/spring-boot-microservices-a-to-z-webflux/1788502762904-650608735.png)

---

## 4. Core Concepts

WebFlux supports two distinct ways of defining how requests map to handling logic.

### 4.1 Annotated Controllers

Annotated controllers using RestController and RequestMapping feel immediately familiar to any Spring MVC developer while returning Mono and Flux instead of plain objects.

### 4.2 Functional Endpoints

Functional endpoints define routing explicitly through RouterFunction and HandlerFunction giving fine grained programmatic control over request handling.

![WebFlux programming style split between annotated controllers familiar to Spring MVC developers and functional endpoints with explicit programmatic routing](../images/spring-boot-microservices-a-to-z-webflux/1788502764787-160618366.png)

---

## 5. How It Works

A request handled by WebFlux never blocks the thread that receives it.

1. A request arrives at Netty and one of a small number of event loop threads picks it up
2. The matched handler returns a Mono or Flux representing the eventual result
3. The event loop thread is freed immediately rather than waiting for that result
4. The response completes asynchronously once the reactive pipeline resolves

![A request arriving at an event loop thread handled by a non blocking handler returning a Mono or Flux with the thread freed immediately and the response completing asynchronously later](../images/spring-boot-microservices-a-to-z-webflux/1788502766075-258860326.png)

---

## 6. Architecture & Components

WebFlux can run on more than one embedded server as long as that server supports non blocking IO.

- DispatcherHandler acting as the central reactive request dispatcher
- HandlerMapping resolving which handler should process a given request
- The pluggable embedded server layer supporting Netty Undertow or async Servlet containers
- Codecs handling reactive serialization and deserialization of request and response bodies

| Stack | Default Server |
|---|---|
| Spring MVC | Tomcat with a thread per request model |
| Spring WebFlux | Netty with a non blocking event loop model |

---

## 7. Setup & Configuration

Adding the WebFlux starter alone is enough to switch an application onto the reactive stack.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Including both spring-boot-starter-web and spring-boot-starter-webflux together defaults to Spring MVC so the two stacks should not normally coexist in the same application.

---

## 8. Basic Implementation

An annotated WebFlux controller looks nearly identical to its Spring MVC counterpart aside from its return types.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @GetMapping("/{id}")
    public Mono<OrderResponse> getOrder(@PathVariable Long id) {
        return orderRepository.findById(id)
            .map(order -> new OrderResponse(order.getId(), order.getStatus()));
    }
}
```

A functional endpoint expresses the same route explicitly through a router function.

**java**

```java
@Bean
public RouterFunction<ServerResponse> orderRoutes(OrderHandler handler) {
    return RouterFunctions.route()
        .GET("/orders/{id}", handler::getOrder)
        .build();
}
```

---

## 9. Advanced Concepts

WebFlux's server flexibility lets a team choose the runtime that best matches their deployment constraints.

### 9.1 Pluggable Server Runtimes

Netty ships as the default but Undertow or an async capable Servlet container such as Tomcat can also back a WebFlux application when needed.

### 9.2 Streaming Responses

WebFlux naturally supports streaming a Flux response such as server sent events letting a client receive results incrementally as they become available.

![An embedded server choice between Netty by default Undertow as an alternative and an async Servlet container all supporting non blocking IO](../images/spring-boot-microservices-a-to-z-webflux/1788502767076-338197618.png)

---

## 10. Practical / Real-World Usage

A notification fan out service shows WebFlux sustaining thousands of concurrent connections efficiently.

- The notification service maintains thousands of open connections for real time delivery
- WebFlux handles all of them using a small fixed thread pool
- No thread sits idle per connection the way a traditional servlet model would require
- High concurrency is achieved with far more modest hardware resources

![A notification fan out service handling thousands of open connections through WebFlux with a small fixed thread pool achieving high concurrency with modest resources](../images/spring-boot-microservices-a-to-z-webflux/1788502768204-134692933.png)

---

## 11. Error Handling & Troubleshooting

Most WebFlux problems trace back to blocking code accidentally running on the small event loop thread pool.

| Problem | Likely Cause | Fix |
|---|---|---|
| Throughput collapses under moderate concurrency | A blocking JDBC or HTTP call runs inside a WebFlux handler | Replace blocking calls with non blocking equivalents or offload them properly |
| Both Spring MVC and WebFlux behavior appear mixed together | Both starters were included together defaulting to Spring MVC | Keep only the WebFlux starter dependency in a reactive application |
| A handler never returns a response | The returned Mono or Flux was never completed by its upstream source | Verify the upstream Publisher truly emits a completion signal |
| Unexpected 500 errors with no clear cause | An exception inside a reactive chain propagated without an explicit handler | Add centralized reactive exception handling for the application |

> **Note**
> 
> WebFlux and Spring MVC are two distinct stacks that share Spring's core programming model but differ fundamentally underneath. Mixing blocking code into WebFlux defeats its entire purpose.

---

## 12. Testing Performance & Security

### Testing

Use WebTestClient which understands reactive types directly to test WebFlux endpoints end to end.

### Performance

WebFlux pays off most under high concurrency with significant IO wait time and adds little benefit for simple low concurrency CPU bound services.

### Security

Spring Security supports WebFlux through a reactive security filter chain distinct from the traditional servlet based configuration.

---

## 13. Best Practices

- Choose WebFlux for high concurrency services with significant IO wait time
- Never mix Spring MVC and WebFlux starters in the same application
- Keep every handler and downstream call fully non blocking
- Use WebTestClient for testing rather than tools built for blocking MVC controllers
- Stick with Spring MVC for simple low concurrency services where reactive complexity adds no real benefit

### Key Takeaway

1. WebFlux is Spring's non blocking reactive web framework built on Reactor and Netty by default
2. It supports both familiar annotated controllers and an explicit functional endpoint style
3. A small event loop thread pool handles far higher concurrency than a thread per request model
4. WebFlux is most valuable for high concurrency IO bound services not simple low traffic ones

