# Transaction Boundaries

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-transaction-boundaries

*Transaction boundaries mark exactly where a transaction starts and ends around a piece of application logic.*

![A controller calling a service method whose transaction starts before two repository calls and ends after them](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943354812-213217423.png)

---

## 1. What is Transaction Boundaries?

A transaction boundary is the exact start and end point around which a set of database operations run as one atomic unit.

Everything inside that boundary either commits together or rolls back together.

Spring draws that boundary automatically at the entry and exit of whichever method carries the Transactional annotation.

Choosing where that boundary sits is one of the most consequential decisions in any transactional design.

> 💡 **Definition**
> 
> A transaction boundary is the exact scope within which a group of operations either all commit together or all roll back together.

---

## 2. Why Transaction Boundaries Matter

A boundary drawn in the wrong place either groups operations that should stay independent or splits operations that must succeed or fail together.

Getting the boundary right is what keeps related writes consistent under failure.

### What A Boundary Decides

- Which repository calls succeed or fail together as one unit
- How long database locks stay held during a request
- Whether a partial failure leaves related rows inconsistent
- How independent one write is from another running nearby

---

## 3. Analogy: A Fence Around A Property

Think of a transaction boundary like a fence drawn around a piece of land.

> 💡 **Analogy**
> 
> Everything inside the fence belongs to one owner and gets treated as one property. Land just outside the fence belongs to someone else entirely. A transaction boundary works the same way around a group of database operations.

![A fence line separating land that belongs to one owner from land that belongs to someone else](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943356018-314380417.png)

---

## 4. Core Concepts

A few placement decisions repeat across almost every transactional codebase.

### 4.1 The Service Layer Boundary

Placing Transactional on a service method is the standard boundary location in a layered Spring application.

### 4.2 Boundary Width

A wide boundary wraps many operations together while a narrow boundary wraps just one or two.

### 4.3 Layer Placement Rules

Controllers should never carry a transaction boundary and repositories should never define one either.

### 4.4 Boundary And Call Depth

A boundary opened by an outer method stays open for every method it calls inside the same thread unless a different propagation value changes that.

| Layer | Should It Open A Boundary | Reason |
|---|---|---|
| Controller | No | Should stay a thin request handler |
| Service | Yes | Owns the business operation as one unit |
| Repository | No | Should stay a reusable single purpose call |

![A controller calling a service that opens one transaction boundary wrapping two repository calls](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943357121-493786466.png)

---

## 5. How It Works

A boundary opens the moment the proxy wrapped method is entered from outside the class.

It closes the moment that same method returns or throws leaving no ambiguity about its exact scope.

1. The proxy intercepts the call at the annotated method's entry point
2. It opens a transaction boundary before the method body runs
3. Every call made from inside that method stays within the same boundary
4. The proxy closes the boundary the moment the method returns or throws

![A proxy opening a boundary at method entry running the method body then closing it before touching the database](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943357867-335828839.png)

---

## 6. Architecture & Components

Boundaries are implicit rather than being a separate object anywhere in the codebase.

They emerge entirely from where the Transactional annotation happens to be placed.

- The Transactional annotation marking the exact method where a boundary begins
- The transaction proxy enforcing that boundary at runtime
- The propagation setting deciding how nested calls interact with it
- The PlatformTransactionManager committing or rolling back at the boundary's edge

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

No global property controls boundary placement since it is decided per method through the annotation alone.

---

## 8. Basic Implementation

A service method drawing one boundary around two related repository calls.

**java**

```java
@Service
public class OrderService { @Transactional public void placeOrder(Order order) { orderRepository.save(order); inventoryRepository.reserveStock(order.getItems()); }
}
```

A controller staying outside any boundary and simply delegating to the service.

**java**

```java
@RestController
public class OrderController { @PostMapping("/orders") public ResponseEntity<Void> createOrder(@RequestBody Order order) { orderService.placeOrder(order); return ResponseEntity.ok().build(); }
}
```

---

## 9. Advanced Concepts

A boundary drawn too wide holds database locks for far longer than the actual write work requires.

A boundary drawn too narrow can split operations that needed to succeed or fail together.

### 9.1 Boundary Width Tradeoffs

Wrapping an external call like an email send inside the same boundary as a database write holds locks for as long as that external call takes.

![A wide boundary locking many rows for longer compared to a narrow boundary locking fewer rows briefly](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943358539-988754968.png)

### 9.2 Boundaries Across Service Calls

Calling a second service method from inside a transactional method usually joins the same boundary unless propagation explicitly opens a new one.

---

## 10. Practical / Real-World Usage

Boundary placement decisions show up in almost every multi step write operation across a typical Spring application.

- A checkout flow drawing one boundary around order save and stock reservation
- A signup flow drawing one boundary around account creation and profile setup
- A batch import job drawing narrow boundaries around each individual record

![A checkout request opening one transaction boundary around saving an order and reserving stock](../images/spring-boot-microservices-a-to-z-transaction-boundaries/1787943359333-954562111.png)

---

## 11. Error Handling & Troubleshooting

Boundary problems usually surface as either inconsistent data or unexpectedly long held locks.

| Problem | Likely Cause | Fix |
|---|---|---|
| Order saved but stock reservation missing after a crash | The two calls sat in separate transaction boundaries | Wrap both calls inside one service method boundary |
| Database locks held far longer than expected | An external call sits inside the same boundary as the writes | Move the external call outside the transactional method |
| Transactional annotation on a controller has no visible effect | Controllers are the wrong layer to open a boundary at all | Move the annotation down to the service method instead |
| Nested call unexpectedly shares the outer boundary | REQUIRED propagation joined the already open outer boundary | Use REQUIRES_NEW if that call truly needs its own boundary |

> **Note**
> 
> A boundary should wrap exactly the operations that must succeed or fail together. Nothing more and nothing less.

---

## 12. Testing Performance & Security

### Testing

Test that every operation inside a boundary rolls back together when any single one of them fails.

### Performance

Keeping a boundary as narrow as correctness allows reduces how long database locks stay held under load.

### Security

A correctly scoped boundary stops a failed sensitive operation from leaving a related write partially applied.

---

## 13. Best Practices

- Draw boundaries at the service layer rather than the controller or repository layer
- Keep boundaries as narrow as correctness requires
- Move slow external calls outside the boundary whenever possible
- Group only the operations that must truly succeed or fail together
- Review boundary placement whenever a new call gets added to an existing method

### Key Takeaway

1. A transaction boundary marks the exact scope of one atomic unit of work
2. Spring draws that boundary at the entry and exit of a transactional method
3. Boundary placement directly affects both data consistency and lock duration
4. Service layer methods are the standard and correct place to draw one

