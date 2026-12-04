# Flux

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-flux

*A Flux represents an asynchronous stream of zero to many values making it the reactive equivalent of a collection delivered over time.*

![A multi item source represented as a Flux of zero to many values emitted one after another ending in a completion or error signal](../images/spring-boot-microservices-a-to-z-flux/1788502518323-683647846.png)

---

## 1. What is a Flux?

A Flux is Reactor's Publisher implementation that emits zero to an unbounded number of items followed by a completion or error signal.

It represents anything from a finite list of database rows to a truly infinite live event stream.

Every operator available on a Flux processes items one at a time as they arrive rather than waiting for the whole collection first.

> 💡 **Definition**
> 
> A Flux is a Publisher that emits zero to many items over time and then completes or errors. It handles both bounded collections such as a list of orders and unbounded streams such as a continuous sensor feed. Reactor provides a rich operator set for filtering transforming and combining Flux instances declaratively.

---

## 2. Why Flux Matters

Loading an entire large collection into memory before sending it to a client wastes memory and delays the first byte of response.

A Flux streams items as they become available letting a client start processing results immediately.

### What Flux Enables

- Streaming a large or unbounded dataset without loading it entirely into memory first
- Lower time to first byte since items can be sent as soon as they are ready
- A natural representation for live event streams that never truly complete
- Declarative operator chains that express complex multi item processing clearly

---

## 3. Analogy: The Conveyor Belt

A conveyor belt passes items one by one. A worker inspects each item as it arrives until the belt eventually stops.

> 💡 **Analogy**
> 
> A factory worker inspecting a conveyor belt does not wait for every item on the entire production run to pile up before starting. Each item passes one at a time and gets inspected as it arrives. A Flux processes a stream the same way. Each item flows through the pipeline as soon as it is available instead of everything arriving at once.

![A conveyor belt passing items one by one with a worker inspecting each item as it arrives until the belt eventually stops](../images/spring-boot-microservices-a-to-z-flux/1788502519325-163184241.png)

---

## 4. Core Concepts

A Flux can represent either a finite bounded sequence or a truly unbounded stream.

### 4.1 Finite Flux

A Flux built from a fixed collection or a bounded database query completes naturally once every item has been emitted.

### 4.2 Infinite Flux

A Flux built from a live event source such as a message stream keeps emitting indefinitely until a subscriber cancels it.

![A Flux source split between a finite Flux from a fixed collection completing naturally and an infinite Flux from a live stream running forever until cancelled](../images/spring-boot-microservices-a-to-z-flux/1788502520246-669154546.png)

---

## 5. How It Works

A controller returning a Flux streams its response instead of waiting to assemble the entire result first.

1. A controller method returns a Flux representing a stream of results
2. The WebFlux runtime streams the response body item by item
3. The client receives each item as it becomes available
4. The client never needs to wait for the entire dataset to finish before processing begins

![A controller returning a Flux streaming the response item by item so the client receives items as they arrive with no need to wait for the entire set](../images/spring-boot-microservices-a-to-z-flux/1788502521108-352431875.png)

---

## 6. Architecture & Components

A Flux supports a broad operator set for filtering transforming and grouping items.

- Creation operators such as fromIterable range and interval
- Transformation operators such as map filter and flatMap
- Grouping operators such as buffer and window
- Combination operators such as merge zip and concat

| Operator | Purpose |
|---|---|
| filter | Removes items that do not match a condition |
| map | Transforms each item synchronously |
| buffer | Groups items into batches of a given size |

---

## 7. Setup & Configuration

No special configuration is required beyond Reactor being available through the WebFlux starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

A reactive repository method can return a Flux directly by extending ReactiveCrudRepository.

---

## 8. Basic Implementation

A controller method returns a Flux streaming a customer's order history.

**java**

```java
@GetMapping("/customers/{id}/orders")
public Flux<OrderResponse> getOrderHistory(@PathVariable Long id) {
    return orderRepository.findByCustomerId(id)
        .map(order -> new OrderResponse(order.getId(), order.getStatus()));
}
```

Adding a filter before the map narrows the stream declaratively without changing the overall shape of the pipeline.

**java**

```java
return orderRepository.findByCustomerId(id)
    .filter(order -> order.getStatus() != OrderStatus.CANCELLED)
    .map(order -> new OrderResponse(order.getId(), order.getStatus()));
```

---

## 9. Advanced Concepts

Grouping and batching operators turn a raw item by item stream into a more structured output.

### 9.1 Buffering And Windowing

buffer collects items into fixed size lists while window groups items into sub Flux instances useful for batch processing downstream.

### 9.2 Combining Multiple Flux Streams

merge interleaves items from multiple Flux sources as they arrive while concat processes them fully in sequence one after another.

![A Flux operator chain filtering unwanted items mapping each item and buffering into batches producing a batched output stream](../images/spring-boot-microservices-a-to-z-flux/1788502521858-81665623.png)

---

## 10. Practical / Real-World Usage

A customer order history endpoint shows a Flux streaming a potentially large result set with low memory usage.

- A repository query returns a Flux of every order for a customer
- The pipeline filters to keep only active orders
- Results stream directly to the client rather than assembling a full in memory list first
- Memory usage stays low even for a customer with a very long order history

![A get order history request returning a Flux filtered to active orders streamed to the client with low memory usage even for a large history](../images/spring-boot-microservices-a-to-z-flux/1788502522714-115616956.png)

---

## 11. Error Handling & Troubleshooting

Flux related bugs often come from treating it as a synchronous collection or forgetting operators run per item.

| Problem | Likely Cause | Fix |
|---|---|---|
| Code tries to iterate a Flux directly like a list | The Flux is treated as a synchronous collection instead of an asynchronous stream | Use operators or collectList when a final synchronous list is truly required |
| Memory grows unexpectedly with a large Flux | collectList was used to buffer an unbounded stream entirely into memory | Stream results directly instead of collecting an unbounded source into one list |
| An infinite Flux never completes in a test | The source stream never terminates on its own by design | Use take or a timeout to bound the stream in tests |
| Order of combined streams looks unpredictable | merge was used where a deterministic sequence was needed instead | Use concat instead of merge when strict ordering across sources matters |

> **Note**
> 
> collectList turns a Flux back into a Mono of a single list. It is convenient but defeats the streaming benefit of a Flux if the underlying source is large or unbounded.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier to assert the exact sequence of items a Flux emits along with its terminal signal.

### Performance

Streaming a Flux directly to the client avoids the memory and latency cost of assembling a full in memory collection first.

### Security

Validate and filter items in a Flux pipeline just as carefully as a single value since each item still represents untrusted or sensitive data.

---

## 13. Best Practices

- Use Flux for any operation naturally producing multiple items over time
- Stream results directly rather than collecting into a list unless a full list is truly required
- Bound infinite Flux sources with take or a timeout in tests
- Choose concat over merge whenever strict ordering across combined sources matters
- Keep operator chains readable by breaking very long pipelines into named steps

### Key Takeaway

1. A Flux represents an asynchronous stream of zero to many values
2. It handles both finite bounded collections and truly infinite live streams
3. Streaming a Flux directly avoids the memory cost of assembling a full collection first
4. Rich operators like filter map buffer and merge compose complex multi item pipelines declaratively

