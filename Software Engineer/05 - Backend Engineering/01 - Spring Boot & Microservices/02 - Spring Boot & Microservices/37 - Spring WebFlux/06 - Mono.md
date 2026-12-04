# Mono

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-mono

*A Mono represents an asynchronous computation that produces at most one value making it the reactive equivalent of a single optional result.*

![An async operation represented as a Mono of zero or one value either emitting a single value then completing or completing empty with no value](../images/spring-boot-microservices-a-to-z-mono/1788502409041-447953755.png)

---

## 1. What is a Mono?

A Mono is Reactor's Publisher implementation that emits at most one item followed by a completion or error signal.

It represents exactly the kind of result a single database lookup or a single HTTP call would naturally produce.

A Mono can also complete empty representing the reactive equivalent of an absent optional value.

> 💡 **Definition**
> 
> A Mono is a Publisher that emits zero or one item and then completes or errors. It is the natural reactive type for any operation that produces at most a single result such as fetching one entity by id. Reactor provides a rich set of operators for creating transforming and composing Mono instances.

---

## 2. Why Mono Matters

Many operations in a typical service naturally produce a single result or nothing such as looking up one record by its id.

Using a Mono for these cases keeps the type signature precise instead of overusing Flux for something that is never truly a multi item stream.

### What Mono Provides

- A type accurately signaling that at most one result is expected
- A natural fit for single entity lookups and single value async computations
- Composable operators for transforming and chaining single value results
- A clean way to represent an absent value without relying on null

---

## 3. Analogy: The Package Locker

A package locker has one reserved slot. A customer collects one package if it arrives and the slot stays empty if nothing ships.

> 💡 **Analogy**
> 
> A single package locker slot never holds more than one item at a time. Either a package sits waiting for pickup or the slot is simply empty. A Mono behaves the same way in a reactive pipeline. It either carries exactly one value or completes empty with nothing at all.

![A package locker with one reserved slot where a customer collects one package if it arrives and the slot stays empty if nothing ships](../images/spring-boot-microservices-a-to-z-mono/1788502410200-318369589.png)

---

## 4. Core Concepts

A Mono can be created from an already known value a blocking call or an empty signal.

### 4.1 Creating A Mono From A Known Value

Mono.just wraps an already available value while Mono.empty represents the explicit absence of any value.

### 4.2 Creating A Mono From A Blocking Call

Mono.fromCallable wraps a legacy blocking operation letting it participate in a reactive pipeline with proper scheduling.

![Mono creation methods including just wrapping a known value empty representing no value and fromCallable wrapping a blocking call all producing a ready pipeline](../images/spring-boot-microservices-a-to-z-mono/1788502411039-84494020.png)

---

## 5. How It Works

A controller returning a Mono lets the WebFlux runtime handle subscription and response writing automatically.

1. A controller method returns a Mono representing the eventual result
2. The WebFlux runtime subscribes to that Mono on the caller's behalf
3. The Mono resolves asynchronously to either a value or an empty signal
4. The runtime writes the response body when a value is present or returns an appropriate empty or not found response otherwise

![A controller returning a Mono with WebFlux subscribing resolving asynchronously and either writing a response body or returning a not found response](../images/spring-boot-microservices-a-to-z-mono/1788502411834-893416956.png)

---

## 6. Architecture & Components

A Mono supports the same rich operator set as Flux adapted for its single value cardinality.

- Creation operators such as just empty error and fromCallable
- Transformation operators such as map and flatMap
- Fallback operators such as switchIfEmpty and onErrorResume
- Combination operators such as zip for combining multiple Mono results

| Operator | Purpose |
|---|---|
| map | Transforms the emitted value synchronously |
| flatMap | Chains another asynchronous Mono returning operation |
| switchIfEmpty | Supplies a fallback Mono when the source completes empty |

---

## 7. Setup & Configuration

No special configuration is needed beyond Reactor being available through the WebFlux starter.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

A reactive repository method can return a Mono directly without any additional wiring beyond extending ReactiveCrudRepository.

---

## 8. Basic Implementation

A controller method returns a Mono representing a single user lookup by id.

**java**

```java
@GetMapping("/users/{id}")
public Mono<UserResponse> getUser(@PathVariable Long id) {
    return userRepository.findById(id)
        .map(user -> new UserResponse(user.getId(), user.getName()));
}
```

The empty case is handled explicitly by switching to an error signal when no user is found.

**java**

```java
@GetMapping("/users/{id}")
public Mono<UserResponse> getUser(@PathVariable Long id) {
    return userRepository.findById(id)
        .map(user -> new UserResponse(user.getId(), user.getName()))
        .switchIfEmpty(Mono.error(new UserNotFoundException(id)));
}
```

---

## 9. Advanced Concepts

Chaining Mono operations lets a complex async workflow read as a linear declarative pipeline.

### 9.1 Chaining Multiple Async Steps

flatMap chains one Mono returning call after another letting a multi step async workflow read top to bottom without nested callbacks.

### 9.2 Handling Empty And Error Cases

switchIfEmpty and onErrorResume provide clean fallback paths for the empty and error cases a Mono can terminate with.

![A chained Mono pipeline transforming with map chaining with flatMap and providing a fallback with switchIfEmpty producing a composed result](../images/spring-boot-microservices-a-to-z-mono/1788502412615-408287835.png)

---

## 10. Practical / Real-World Usage

A user lookup endpoint shows a Mono handling both the found and not found cases cleanly.

- findById is called returning a Mono of User
- The pipeline checks whether a user is present at all
- A present user is mapped and returned directly to the client
- An absent user signals a not found exception instead of returning null

![findById called returning a Mono of User checked for presence either returning the user to the client or signaling a not found exception](../images/spring-boot-microservices-a-to-z-mono/1788502413399-208914009.png)

---

## 11. Error Handling & Troubleshooting

Mono related bugs usually come from treating it like a value instead of an asynchronous pipeline.

| Problem | Likely Cause | Fix |
|---|---|---|
| Code tries to read a value directly from a Mono | The Mono is treated like a synchronous container instead of subscribed to properly | Chain operators or return the Mono itself rather than calling a blocking get |
| An empty Mono silently produces no response | No switchIfEmpty or error handling was added for the empty case | Add explicit handling for the empty case with switchIfEmpty or a similar operator |
| Calling block on a Mono inside a reactive handler stalls the event loop | A blocking call was used to extract the value synchronously | Never call block inside a reactive request handling path |
| Two different Mono results need to be combined but code awkwardly nests them | flatMap chains are used where zip would express the combination more clearly | Use zip to combine independent Mono results cleanly |

> **Note**
> 
> Calling block on a Mono defeats the entire purpose of using WebFlux. It should only ever be used outside a reactive context such as in a standalone script or test.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier to assert a Mono emits exactly the expected value or completes empty or with a specific error.

### Performance

A Mono adds negligible overhead over a plain value and its real benefit comes from staying non blocking through an entire call chain.

### Security

Security context propagation across a Mono chain needs explicit reactive context handling since thread local context does not survive operator boundaries.

---

## 13. Best Practices

- Use Mono for any operation that naturally produces at most one result
- Handle the empty case explicitly rather than assuming a value is always present
- Never call block on a Mono inside a reactive request handling path
- Chain operators to express multi step async logic instead of nesting callbacks
- Use zip when combining independent Mono results rather than nesting flatMap calls

### Key Takeaway

1. A Mono represents an asynchronous computation producing zero or one value
2. It is the natural reactive type for single entity lookups and single value async calls
3. Operators like map flatMap and switchIfEmpty compose Mono pipelines declaratively
4. Calling block on a Mono inside reactive code defeats the purpose of using WebFlux

