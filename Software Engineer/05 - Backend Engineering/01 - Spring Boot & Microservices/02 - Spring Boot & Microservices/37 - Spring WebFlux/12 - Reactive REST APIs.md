# Reactive REST APIs

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-rest-apis

*A reactive REST API stays non blocking at every layer from the controller through the repository down to any downstream service call it makes.*

![A client request flowing through a reactive endpoint a reactive repository call and a reactive downstream call producing a fully non blocking response end to end](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503066922-189865190.png)

---

## 1. What is a Reactive REST API?

A reactive REST API is a REST API where every layer of the request path returns a Mono or Flux instead of a plain synchronous value.

The controller the repository and any outbound calls to other services all participate in one continuous non blocking chain.

A single blocking call anywhere in that chain breaks the whole benefit even if every other layer is written reactively.

> 💡 **Definition**
> 
> A reactive REST API is a REST API built entirely on non blocking components including a WebFlux controller a reactive repository and reactive clients for any downstream calls. Every layer returns Mono or Flux and composes together into one continuous asynchronous pipeline. The benefit of reactive programming only holds if no layer secretly blocks.

---

## 2. Why Reactive REST APIs Matter

A REST API that is reactive at the controller but blocking at the repository or a downstream call gains nothing from its reactive controller layer.

Designing the entire path reactively is what unlocks the real concurrency benefits WebFlux promises.

### What End To End Reactive Design Enables

- Real concurrency benefits instead of a reactive facade over blocking internals
- Natural composition of multiple downstream calls without nested callback complexity
- Consistent streaming support all the way from database to client
- A coherent error handling model shared across every layer of the API

---

## 3. Analogy: The Relay Race Team

A relay race team passes the baton between runners without a pause. The total time stays fast and continuous.

> 💡 **Analogy**
> 
> A relay race team only wins if every runner hands off the baton smoothly. One runner stopping to tie a shoelace ruins the whole team's time no matter how fast the others ran. A reactive REST API works the same way. Every layer must stay non blocking or the one blocking layer undermines the whole pipeline's performance.

![A relay race team passing the baton between runners without a pause producing a fast continuous total time](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503067870-604564003.png)

---

## 4. Core Concepts

Several concerns come together when designing a real reactive REST API beyond just picking Mono or Flux return types.

### 4.1 Pagination And Error Mapping

A reactive API still needs pagination for large result sets and a consistent way of mapping errors to HTTP status codes across every endpoint.

### 4.2 Aggregating Multiple Sources

Many real endpoints combine data from a repository and one or more downstream services into a single composed response.

![Reactive API design concerns covering pagination consistent error mapping and aggregating multiple sources all producing a clean predictable API contract](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503068603-708185091.png)

---

## 5. How It Works

A typical reactive endpoint composing multiple sources chains operators together into one pipeline.

1. A request arrives and a repository call returns a Mono or Flux
2. flatMap chains a downstream WebClient call off that result
3. zip aggregates results from multiple independent sources
4. map builds the final response DTO before it is returned to the client

![A repository call chained through flatMap into a downstream call aggregated with zip and mapped into a final response DTO that gets returned](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503069284-421273263.png)

---

## 6. Architecture & Components

A production reactive API assembles several distinct pieces into one coherent whole.

- Reactive controllers returning Mono or Flux for every endpoint
- A reactive repository layer such as R2DBC backed data access
- WebClient for any calls this service makes to other services
- A centralized reactive exception handler mapping errors consistently

| Layer | Reactive Component |
|---|---|
| Controller | RestController returning Mono or Flux |
| Data access | R2DBC based reactive repository |
| Downstream calls | WebClient |

---

## 7. Setup & Configuration

A fully reactive stack combines the WebFlux starter with a reactive database driver.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-r2dbc</artifactId>
</dependency>
```

No JDBC dependency should remain in a fully reactive service since a blocking driver anywhere breaks the end to end non blocking chain.

---

## 8. Basic Implementation

A product detail endpoint aggregates a repository call and two downstream calls into one composed response.

**java**

```java
@GetMapping("/products/{id}")
public Mono<ProductDetailResponse> getProductDetail(@PathVariable Long id) {
    Mono<Product> product = productRepository.findById(id);
    Mono<StockLevel> stock = inventoryClient.getStock(id);
    Mono<List<Review>> reviews = reviewClient.getReviews(id);

    return Mono.zip(product, stock, reviews)
        .map(tuple -> new ProductDetailResponse(tuple.getT1(), tuple.getT2(), tuple.getT3()));
}
```

All three sources run concurrently through zip rather than being fetched one after another sequentially.

---

## 9. Advanced Concepts

Pagination needs a reactive friendly shape rather than the traditional Page object Spring MVC uses.

### 9.1 Reactive Pagination

skip and take operators applied to a Flux express offset based pagination naturally while cursor based pagination avoids needing a total count upfront.

### 9.2 Consistent Reactive Error Mapping

A centralized ExceptionHandler annotated with ControllerAdvice maps reactive pipeline errors to HTTP responses the same way it would in Spring MVC.

![Cursor based pagination enabling stateless navigation and offset based pagination using skip and take operators both working naturally with a Flux](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503069967-61719515.png)

---

## 10. Practical / Real-World Usage

A product detail endpoint aggregating three independent sources shows a reactive REST API composing cleanly.

- The product is fetched from a reactive repository
- Stock level is fetched concurrently through a WebClient call
- Reviews are fetched concurrently through a separate WebClient call
- All three results combine through zip into one rich aggregated response

![A get product detail request fetching product stock and reviews concurrently combined through zip into one rich aggregated product response](../images/spring-boot-microservices-a-to-z-reactive-rest-apis/1788503070667-964233228.png)

---

## 11. Error Handling & Troubleshooting

Reactive REST API bugs commonly come from one blocking layer hiding inside an otherwise reactive path.

| Problem | Likely Cause | Fix |
|---|---|---|
| Throughput does not scale despite a reactive controller | The repository or a downstream client still uses a blocking driver | Audit every layer including the data access layer for hidden blocking calls |
| One failed downstream source fails the entire aggregated response | zip propagates any single source's error to the whole combined result | Use onErrorResume on individual sources to provide fallbacks where appropriate |
| Pagination behaves inconsistently under concurrent writes | Offset based pagination shifts results as the underlying data changes | Consider cursor based pagination for a more stable experience under concurrent writes |
| Error responses differ in shape across endpoints | No centralized reactive exception handler exists for the application | Add a shared ControllerAdvice mapping errors consistently across every endpoint |

> **Note**
> 
> A reactive API is only as reactive as its weakest layer. One blocking JDBC call buried inside a repository undermines the concurrency benefit of an otherwise fully reactive controller.

---

## 12. Testing Performance & Security

### Testing

Use WebTestClient for end to end testing and StepVerifier for testing individual reactive service methods in isolation.

### Performance

Aggregating independent sources with zip rather than sequential calls is often the single biggest latency win in a reactive REST API.

### Security

Reactive Spring Security must be configured explicitly for a WebFlux application since it differs from the traditional servlet based security filter chain.

---

## 13. Best Practices

- Keep every layer of the request path non blocking including data access and downstream calls
- Aggregate independent sources with zip rather than chaining them sequentially
- Centralize reactive error handling for a consistent response shape across endpoints
- Choose a pagination strategy that fits naturally with a Flux based data source
- Audit the full call chain regularly for accidentally introduced blocking calls

### Key Takeaway

1. A reactive REST API stays non blocking across its controller repository and downstream calls
2. zip lets independent data sources aggregate concurrently instead of sequentially
3. Reactive pagination and centralized error handling need deliberate design choices
4. One hidden blocking layer anywhere undermines the benefit of an otherwise reactive API

