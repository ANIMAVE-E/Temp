# Service Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-service-testing

*Service testing verifies a service class's real business logic directly with its repository and other dependencies mocked away entirely.*

![A real service class with a mocked repository verifying its business logic](../images/spring-boot-microservices-a-to-z-service-testing/1788012543022-44429387.png)

---

## 1. What is Service Testing?

Service testing calls methods directly on a real service instance constructed with mocked dependencies rather than going through any HTTP layer.

It focuses specifically on business rules calculations and orchestration logic that lives inside the service layer.

No Spring context or real database is typically involved which keeps these tests fast in the same way the earlier unit testing topic described.

This differs from controller testing which focuses on HTTP concerns and from repository testing covered next which focuses on persistence concerns.

> 💡 **Definition**
> 
> Service testing verifies a real service class's business logic directly with mocked dependencies and no Spring context or real database involved.

---

## 2. Why Service Testing Matters

The service layer is usually where an application's most valuable business logic lives.

Testing it directly and thoroughly catches genuine business logic bugs without the overhead of a full HTTP or database round trip.

### What Service Testing Provides

- Focused verification of business rules and calculations
- Fast execution with no Spring context or real database required
- Coverage for orchestration logic spanning several dependencies
- A clean separation between business logic testing and HTTP or persistence testing

---

## 3. Analogy: Testing The Factory Assembly Line Itself

Think of service testing like verifying a factory's assembly line process itself rather than testing the loading dock or the shipping department separately.

> 💡 **Analogy**
> 
> The assembly line has its own specific job of correctly building the product according to the real manufacturing rules. That is a distinct concern from how raw materials arrive at the loading dock or how finished goods eventually ship out. Service testing focuses that same specific way on the actual business logic doing the real work.

![A factory assembly line tested on its own separate from the loading dock and shipping department concerns](../images/spring-boot-microservices-a-to-z-service-testing/1788012543625-692424317.png)

---

## 4. Core Concepts

A short list of properties describes exactly what service testing focuses on.

### 4.1 Business Rules And Calculations

A service test verifies pricing logic discount rules and any other real business calculation the service performs.

### 4.2 Orchestration Across Dependencies

A service often coordinates calls across several repositories or other services and this coordination logic itself needs verification.

### 4.3 No HTTP Or Database Concerns

A service test never touches an actual HTTP request or a real database keeping it fast and tightly focused.

![Service test scope covering business rules orchestration with no HTTP or real database concerns involved](../images/spring-boot-microservices-a-to-z-service-testing/1788012544209-691659694.png)

---

## 5. How It Works

A service test calls the real class directly with every dependency mocked.

1. A real service instance is constructed with mocked dependencies
2. A method is called directly on that real service just like the earlier unit testing topic described
3. The real business logic inside that method runs
4. It calls into a mocked repository which returns a stubbed result
5. The test asserts against the resulting business outcome

![A method called directly on a real service running real logic and calling a mocked repository before asserting the business outcome](../images/spring-boot-microservices-a-to-z-service-testing/1788012544826-167057176.png)

---

## 6. Architecture & Components

Service testing directly reuses the Mockito tools earlier in this module.

- The real service class under direct test
- Mocked repositories and other collaborating dependencies
- InjectMocks for wiring mocks into the real service instance
- verify for confirming orchestration calls happened correctly

| Layer | What Gets Tested | What Gets Mocked |
|---|---|---|
| Controller test | HTTP routing and status codes | The service layer |
| Service test | Business logic and orchestration | Repositories and other services |
| Repository test | Persistence and query correctness | Nothing. A real test database is used |

---

## 7. Setup & Configuration

No special configuration beyond the Mockito setup earlier is needed for service testing.

**java**

```java
@ExtendWith(MockitoExtension.class)
class OrderServiceTest { @Mock private OrderRepository orderRepository; @InjectMocks private OrderService orderService;
}
```

This setup gives every test method a fresh real OrderService instance wired with a mocked OrderRepository.

---

## 8. Basic Implementation

A discount calculation test verifies real business logic directly.

**java**

```java
@Test
void appliesBulkDiscountForLargeOrders() { when(orderRepository.save(any())).thenAnswer(inv -> inv.getArgument(0)); Order order = orderService.createOrder(new OrderRequest("widget", 50)); assertEquals(new BigDecimal("0.15"), order.getDiscountRate());
}
```

This test verifies real discount calculation logic inside OrderService with the repository stubbed out entirely.

---

## 9. Advanced Concepts

Testing orchestration across several dependencies is a common advanced service testing need.

### 9.1 Testing Orchestration Order

**java**

```java
InOrder inOrder = inOrder(inventoryRepository, orderRepository);
inOrder.verify(inventoryRepository).decrementStock("widget", 2);
inOrder.verify(orderRepository).save(any());
```

### 9.2 Testing Transactional Boundaries At The Unit Level

A unit test cannot verify a real transaction committed or rolled back since no real database is involved. It can only verify the correct sequence of calls was made which real transaction behavior would then rely on.

![Multiple mocked repositories with orchestration logic verified through InOrder to confirm the correct call sequence](../images/spring-boot-microservices-a-to-z-service-testing/1788012545391-100793184.png)

---

## 10. Practical / Real-World Usage

An order placement service test shows business logic and orchestration verified together.

- placeOrder is called directly on a real OrderService instance
- Mocked InventoryRepository and OrderRepository stand in for real persistence
- The test verifies the correct discount was calculated and the correct total produced
- No Spring context or real database round trip is needed anywhere in this test

![A directly called placeOrder method verified against mocked inventory and order repositories with the correct discount and total confirmed](../images/spring-boot-microservices-a-to-z-service-testing/1788012545991-135897168.png)

---

## 11. Error Handling & Troubleshooting

Most service testing problems come from accidentally leaking a real dependency or missing a mocked interaction.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service test unexpectedly touches a real database | A real repository implementation leaked in instead of a mock | Confirm every dependency is properly mocked through InjectMocks |
| Business logic assertions fail unexpectedly | The mocked repository returned an unexpected stubbed value | Verify the exact stubbing matches what the real logic expects |
| Orchestration order verification fails | The real service logic changed its call sequence unintentionally | Confirm whether the new sequence is correct and update the test accordingly |
| A service test becomes slow | A real Spring context was accidentally loaded for what should be a pure unit test | Remove any Spring context loading annotation from the service test |

> **Note**
> 
> A true service test never loads a Spring context or touches a real database. Any of those turns it into an integration test rather than a fast focused service test.

---

## 12. Testing Performance & Security

### Testing

Cover every meaningful business rule and edge case including boundary conditions like zero quantity or a maximum discount threshold.

### Performance

Service tests run just as fast as the plain unit tests covered earlier in this module since no Spring context is involved.

### Security

Service tests are a natural place to verify authorization logic embedded directly in business methods rather than only at the controller layer.

---

## 13. Best Practices

- Keep service tests free of any Spring context or real database
- Mock every collaborating repository or service dependency
- Test business rules and orchestration logic thoroughly including edge cases
- Use InOrder verification when call sequence matters
- Keep controller HTTP concerns and repository persistence concerns out of service tests

### Key Takeaway

1. Service testing verifies real business logic directly with dependencies mocked
2. No Spring context or real database is involved keeping these tests fast
3. Orchestration across several dependencies can be verified with InOrder
4. This layer stays distinct from controller testing and repository testing

