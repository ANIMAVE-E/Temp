# Repository Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-repository-testing

*Repository testing verifies that custom query methods and entity mappings work correctly against a real test database.*

![A real repository tested against a real or in memory test database verifying query correctness](../images/spring-boot-microservices-a-to-z-repository-testing/1788012614492-373691205.png)

---

## 1. What is Repository Testing?

Repository testing is the one exception to the mocking pattern used in the controller and service testing topics.

A repository test needs a real database since the entire point is verifying that a query returns the correct data.

Mocking the repository itself would defeat the purpose since there would be no real query logic left to verify.

The DataJpaTest annotation covered fully later in this module is the standard tool for loading just this narrow persistence slice.

> 💡 **Definition**
> 
> Repository testing verifies that custom query methods and entity mappings work correctly by exercising them against a real or in memory test database.

---

## 2. Why Repository Testing Matters

A custom query method with a subtle bug can silently return the wrong data while still compiling perfectly fine.

Only a test that runs the query against real data can catch this specific class of bug.

### What Repository Testing Provides

- Genuine verification that a custom query returns the correct data
- Confirmation that entity to table mappings are configured correctly
- Coverage for edge cases like an empty result set or a boundary condition
- Confidence that persistence logic behaves correctly before it reaches production

---

## 3. Analogy: Testing A Real Filing System Rather Than A Description Of One

Think of repository testing like testing a warehouse's real filing system rather than just reading a description of how it is supposed to work.

> 💡 **Analogy**
> 
> A written description of a filing system might sound correct on paper while the actual system misfiles items in practice. The only way to really know is to file something and then try to retrieve it for real. Repository testing does exactly that against a real database rather than trusting the query looks correct on paper.

![A warehouse's real filing system tested directly to confirm the correct item is retrieved](../images/spring-boot-microservices-a-to-z-repository-testing/1788012615072-6593593.png)

---

## 4. Core Concepts

A short list of concerns covers what a repository test typically verifies.

### 4.1 Custom Query Method Correctness

A derived query method or a custom JPQL query needs to be verified against real data to confirm it returns the intended rows.

### 4.2 Entity To Table Mapping Correctness

Column mappings relationships and constraints all need to be exercised against a real database to catch a subtle mapping mistake.

### 4.3 Real Persistence Exercised

Unlike controller and service tests a repository test deliberately keeps real persistence in the loop rather than mocking it away.

![Repository test scope covering query method correctness entity mapping correctness and real persistence being exercised](../images/spring-boot-microservices-a-to-z-repository-testing/1788012615655-466583510.png)

---

## 5. How It Works

A repository test saves real data and then queries it back to confirm correctness.

1. A narrow persistence focused Spring context loads for the test
2. Test data is saved directly into a real test database
3. The custom query method under test is called
4. The returned result is compared against the expected rows
5. A mismatch reveals a genuine bug in the query or mapping logic

![A repository test loading a narrow context saving test data running a query method and asserting the returned rows](../images/spring-boot-microservices-a-to-z-repository-testing/1788012616258-414327993.png)

---

## 6. Architecture & Components

Repository testing relies on a running database rather than mocking anything away.

- The real repository interface and its query methods under test
- A test database either in memory or a real database matching production
- Test data explicitly saved before each query assertion
- The DataJpaTest annotation loading only this narrow persistence layer

| Layer | What Gets Mocked |
|---|---|
| Controller test | The service layer is mocked |
| Service test | The repository layer is mocked |
| Repository test | Nothing is mocked. A real test database is used |

---

## 7. Setup & Configuration

No special configuration beyond the test starter earlier is needed to begin repository testing.

**java**

```java
@DataJpaTest
class OrderRepositoryTest { @Autowired private OrderRepository orderRepository; @Autowired private TestEntityManager entityManager;
}
```

DataJpaTest loads only the JPA related portion of the application context rather than the entire application.

---

## 8. Basic Implementation

A basic test saves data and confirms a custom query returns exactly the expected rows.

**java**

```java
@Test
void findByStatusReturnsMatchingOrders() { entityManager.persist(new Order("widget", OrderStatus.PENDING)); entityManager.persist(new Order("gadget", OrderStatus.SHIPPED)); List<Order> pendingOrders = orderRepository.findByStatus(OrderStatus.PENDING); assertEquals(1, pendingOrders.size()); assertEquals("widget", pendingOrders.get(0).getProductName());
}
```

This test exercises findByStatus against real persisted rows rather than trusting the query looks correct.

---

## 9. Advanced Concepts

Choosing between an in memory database and a real database matching production involves a real tradeoff.

### 9.1 In Memory Versus Production Like Databases

An in memory database like H2 runs extremely fast but can behave subtly differently from the real production database in edge cases involving vendor specific SQL features.

### 9.2 Test Containers For Higher Fidelity

A dedicated Test Containers topic later in this module covers running the actual real database engine in a container for maximum fidelity at some cost to test speed.

![A tradeoff between a fast in memory database and a real database matching production more closely](../images/spring-boot-microservices-a-to-z-repository-testing/1788012616874-207229156.png)

---

## 10. Practical / Real-World Usage

Verifying a status filtering query shows repository testing catching a real correctness concern directly.

- Several orders with different statuses are saved to the test database
- findByStatus is called querying specifically for pending orders
- The test confirms only the matching orders were returned
- This directly verifies the query logic rather than assuming it works

![Several saved orders queried by status returning only the correctly matching subset](../images/spring-boot-microservices-a-to-z-repository-testing/1788012617473-625420093.png)

---

## 11. Error Handling & Troubleshooting

Most repository testing problems come from test data setup mistakes or an in memory database behaving differently from production.

| Problem | Likely Cause | Fix |
|---|---|---|
| A query test returns unexpected rows | Test data was not set up exactly as the test assumes | Verify the exact test data saved matches the scenario being tested |
| A test passes locally but fails against the real production database | An in memory database behaves differently for a vendor specific feature | Consider Test Containers for higher fidelity on queries using vendor specific SQL |
| Data is not visible to a query within the same test | The persistence context was never flushed before the query ran | Flush or use TestEntityManager explicitly before querying |
| A DataJpaTest fails to find an expected bean | A bean outside the JPA slice was needed but never loaded | Add the specific bean explicitly or reconsider the test's scope |

> **Note**
> 
> An in memory database is fast but is not always a perfect stand in for the real production database. Reach for Test Containers when true fidelity matters for a specific query.

---

## 12. Testing Performance & Security

### Testing

Cover every custom query method with realistic test data including edge cases like an empty result set or a boundary value.

### Performance

An in memory database keeps repository tests reasonably fast while still exercising genuine persistence logic.

### Security

Repository tests are a natural place to verify that a query correctly scopes data such as filtering by tenant to prevent accidental cross tenant data exposure.

---

## 13. Best Practices

- Test every custom query method against real persisted data
- Cover edge cases like empty results and boundary conditions
- Use DataJpaTest to keep the loaded context narrow and fast
- Consider Test Containers when vendor specific SQL fidelity matters
- Never mock the repository itself in a test meant to verify its own query correctness

### Key Takeaway

1. Repository testing verifies real query and mapping correctness against a real test database
2. Unlike controller and service tests nothing is mocked away here
3. In memory databases trade some fidelity for speed compared to production like databases
4. DataJpaTest loads only the narrow persistence layer needed for this kind of test

