# Reactive Streams

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-streams

*Reactive Streams is the JVM specification that defines a common set of interfaces so different reactive libraries can interoperate without custom bridging code.*

![The Reactive Streams specification defining Publisher Subscriber Subscription and Processor interfaces enabling interoperability across libraries](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502103684-266645127.png)

---

## 1. What is Reactive Streams?

Reactive Streams is a specification not a library that defines four interfaces every compliant reactive implementation must follow.

Project Reactor RxJava and Akka Streams all implement this same specification underneath their own distinct APIs.

Because they share the same underlying interfaces a Publisher from one library can be consumed directly by a Subscriber from another.

> 💡 **Definition**
> 
> Reactive Streams is a JVM specification defining Publisher Subscriber Subscription and Processor interfaces along with strict rules about how they must interact including backpressure. Any library implementing these interfaces correctly can interoperate with any other compliant library. Project Reactor which backs Spring WebFlux is one such compliant implementation.

---

## 2. Why Reactive Streams Matters

Before this specification existed each reactive library invented its own incompatible async abstractions.

A shared specification means a database driver a web framework and a messaging library can all speak the same reactive language without translation layers.

### What The Specification Provides

- A common contract that different reactive libraries can implement and interoperate through
- Standardized backpressure rules preventing a fast producer from overwhelming a slow consumer
- A Technology Compatibility Kit verifying any implementation follows the rules correctly
- Freedom to swap the underlying reactive library without rewriting every integration point

---

## 3. Analogy: The Standard Power Outlet

A standard power outlet lets any compliant device plug in and work. A toaster and a lamp both work with no custom wiring needed.

> 💡 **Analogy**
> 
> A standard power outlet does not care what brand of toaster or lamp gets plugged in. As long as the plug follows the standard shape and voltage it simply works. Reactive Streams gives reactive libraries that same standard interface. Any compliant Publisher plugs directly into any compliant Subscriber regardless of which library built each one.

![A standard power outlet letting any compliant device plug in with a toaster and a lamp both working with no custom wiring needed](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502104707-373937021.png)

---

## 4. Core Concepts

Four interfaces make up the entire Reactive Streams specification.

### 4.1 Publisher Subscriber And Subscription

A Publisher produces items a Subscriber consumes them and a Subscription connects the two carrying demand signals between them.

### 4.2 Processor

A Processor implements both Publisher and Subscriber simultaneously acting as an intermediate transformation stage in a larger pipeline.

![Four core interfaces where Publisher produces items Subscriber consumes items Subscription carries demand and Processor both consumes and produces](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502105546-113593462.png)

---

## 5. How It Works

Interoperability between libraries works because they all speak the same interface contract underneath.

1. One library such as Reactor produces a value implementing the Publisher interface
2. Another library such as RxJava can consume any Publisher regardless of its origin
3. Both libraries agree on the same compliant interface shape
4. The two libraries interoperate directly with no custom adapter code required

![Reactor producing a Reactive Streams Publisher and RxJava consuming any compliant Publisher through the same compliant interface letting two different libraries interoperate](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502106323-501744480.png)

---

## 6. Architecture & Components

The specification itself is deliberately minimal leaving library specific ergonomics to each implementation.

- Four interfaces Publisher Subscriber Subscription and Processor with no implementation logic
- Strict rules governing signal ordering and backpressure behavior
- A Technology Compatibility Kit that any implementation can be tested against
- Rich library specific APIs such as Reactor's Mono and Flux built on top of these bare interfaces

| Library | Reactive Streams Role |
|---|---|
| Project Reactor | Backs Spring WebFlux with Mono and Flux implementations |
| RxJava | An alternative popular JVM reactive library |
| Akka Streams | A reactive library built around the actor model |

---

## 7. Setup & Configuration

In a Spring Boot project the Reactive Streams interfaces arrive transitively through Project Reactor.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

No separate dependency is needed to use the raw Reactive Streams interfaces since Reactor's Mono and Flux already implement Publisher directly.

---

## 8. Basic Implementation

A Reactor Flux can be treated directly as a raw Reactive Streams Publisher when needed.

**java**

```java
import org.reactivestreams.Publisher;
import reactor.core.publisher.Flux;

Publisher<Integer> publisher = Flux.range(1, 5);
```

Any compliant Subscriber implementation could subscribe to this exact same Publisher regardless of which library created that subscriber.

---

## 9. Advanced Concepts

Compliance verification is what keeps this interoperability promise trustworthy across the ecosystem.

### 9.1 The Technology Compatibility Kit

The TCK is a shared test suite any implementation can run against itself to verify it correctly follows every rule in the specification.

### 9.2 Backpressure Rules

The specification defines exact rules for how demand must be requested and honored preventing implementations from silently dropping or buffering unboundedly.

![A Technology Compatibility Kit running against any implementation verifying spec rules are followed producing trusted cross library compliance](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502107132-680736685.png)

---

## 10. Practical / Real-World Usage

Spring's own reactive stack shows Reactive Streams enabling a coherent ecosystem of interoperable pieces.

- Spring WebFlux is built on top of Project Reactor
- Reactor's Mono and Flux types implement the Reactive Streams Publisher interface directly
- R2DBC database drivers also implement Reactive Streams letting them plug into the same pipelines
- The result is one unified reactive stack from the web layer down to the database layer

![Spring WebFlux built on Project Reactor implementing Reactive Streams and interoperating with R2DBC drivers to form one unified reactive stack](../images/spring-boot-microservices-a-to-z-reactive-streams/1788502107890-764638058.png)

---

## 11. Error Handling & Troubleshooting

Most Reactive Streams confusion comes from misunderstanding which library level API sits on top of the raw specification.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two reactive libraries fail to interoperate as expected | One library's type is not truly Reactive Streams compliant | Verify both libraries implement the standard org.reactivestreams interfaces |
| Confusion between Mono Flux and raw Publisher | The library specific API is mistaken for the bare specification interface | Understand that Mono and Flux are Reactor's rich API implementing the plain Publisher interface |
| Backpressure seems ignored by a custom Publisher | A hand rolled Publisher does not honor the requested demand correctly | Follow the specification rules precisely or build on a compliant library instead of writing one from scratch |
| Adapting a non compliant async type feels awkward | The source type predates Reactive Streams and never implemented the interfaces | Use an adapter or bridging utility to wrap it into a compliant Publisher |

> **Note**
> 
> Almost nobody implements the raw Reactive Streams interfaces directly in application code. Everyday work happens through a rich library API like Reactor's Mono and Flux which already satisfies the specification underneath.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier from reactor-test which understands the underlying Reactive Streams contract to assert pipeline behavior precisely.

### Performance

The specification's backpressure rules are what let compliant pipelines run efficiently under load without unbounded buffering.

### Security

Reactive Streams itself carries no security concerns directly but pipelines built on it should still validate data entering at each boundary.

---

## 13. Best Practices

- Build on a mature compliant library like Reactor rather than implementing the raw interfaces by hand
- Trust compliant libraries to handle backpressure correctly instead of reinventing that logic
- Understand that Mono and Flux are Reactor's API built on top of the bare specification
- Prefer sticking with one reactive library per application to avoid unnecessary bridging complexity
- Rely on the TCK's existence as evidence of genuine cross library compliance

### Key Takeaway

1. Reactive Streams is a specification defining four interfaces for interoperable reactive libraries
2. Project Reactor implements this specification underneath Spring WebFlux's Mono and Flux types
3. Standardized backpressure rules are central to what the specification guarantees
4. The specification enables a unified reactive stack from web handling down to database access

