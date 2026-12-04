# REST API Integration Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-rest-api-integration-testing

*REST API integration testing sends genuine HTTP calls through the entire real application stack from controller down to a real database.*

![A real HTTP call flowing through a real controller service repository and database](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094105352-756784076.png)

---

## 1. What is REST API Integration Testing?

REST API integration testing combines RANDOM_PORT in the SpringBootTest topic with a real HTTP client to exercise the complete application stack.

Unlike the earlier controller testing topic which mocked the service layer entirely this style runs every real layer together.

A genuine network call travels from the test through a real embedded server real controller real service and often a real database.

This is the highest fidelity testing style covered in this module short of testing an deployed application.

> 💡 **Definition**
> 
> REST API integration testing sends genuine HTTP calls through a real running embedded server exercising the complete application stack from controller through to the database.

---

## 2. Why REST API Integration Testing Matters

Some bugs only ever appear from the genuine interaction between every real layer including real serialization real HTTP semantics and a real database.

This style of testing catches exactly that class of bug that narrower slice tests structurally cannot see.

### What REST API Integration Testing Provides

- The highest fidelity testing coverage short of a fully deployed application
- Genuine verification of real HTTP status codes headers and response shape
- Confidence that every real layer works together end to end
- A contract level guarantee about exactly what an API returns

---

## 3. Analogy: A Full Customer Order Placed Through The Actual Storefront

Think of REST API integration testing like a full customer order placed through the actual storefront rather than testing just the register drawer in isolation.

> 💡 **Analogy**
> 
> Testing the register drawer alone confirms it opens and closes correctly but says nothing about the entire buying experience from browsing to checkout to receipt. A full customer order walks through every real stage of that experience. REST API integration testing gives an API that same complete end to end verification.

![A full customer order placed through the actual storefront verifying the entire buying experience rather than just the register drawer](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094105923-628584846.png)

---

## 4. Core Concepts

A few tools cover the majority of REST API integration testing needs.

### 4.1 RANDOM_PORT

This webEnvironment option in the SpringBootTest topic starts a genuine embedded server on a free port for real network calls.

### 4.2 TestRestTemplate

This client makes genuine synchronous HTTP calls against the running embedded server and is the traditional choice for this kind of test.

### 4.3 WebTestClient

This client offers a fluent reactive style API for making HTTP calls and asserting on responses supporting both blocking and non blocking styles.

![REST API integration testing tools including RANDOM_PORT TestRestTemplate and WebTestClient](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094106472-472149980.png)

---

## 5. How It Works

A genuine network call travels through every real layer of the application.

1. A test starts with RANDOM_PORT bringing up a genuine embedded server
2. The test client sends a real HTTP call over the network to that server
3. The request travels through the real controller service and repository layers
4. A real database if configured persists or retrieves data
5. The test verifies the resulting status code headers and response body

![A test starting with RANDOM_PORT sending a genuine HTTP call through the full real stack and verifying the response](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094107057-893395214.png)

---

## 6. Architecture & Components

REST API integration testing ties together nearly every tool.

- SpringBootTest with RANDOM_PORT providing the real running server
- TestRestTemplate or WebTestClient making the genuine HTTP calls
- Every real application layer from controller through to the database
- Test Containers or an embedded database backing real persistence

| Test Style | What Is Real | What Is Mocked |
|---|---|---|
| Controller test | The controller and MVC infrastructure | The service layer |
| REST API integration test | The entire application stack | Nothing by default |

---

## 7. Setup & Configuration

RANDOM_PORT combined with TestRestTemplate is the standard starting point for this style of test.

**java**

```java
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OrderApiIntegrationTest { @Autowired private TestRestTemplate restTemplate;
}
```

TestRestTemplate here is automatically configured to point at the exact random port the embedded server started on.

---

## 8. Basic Implementation

A basic test verifies a genuine full stack order creation.

**java**

```java
@Test
void createOrderPersistsAndReturnsCreated() { OrderRequest request = new OrderRequest("widget", 2); ResponseEntity<Order> response = restTemplate.postForEntity("/orders", request, Order.class); assertEquals(HttpStatus.CREATED, response.getStatusCode()); assertNotNull(response.getBody().getId());
}
```

This test exercises the entire stack including real serialization and a real persisted database row rather than any mocked layer.

---

## 9. Advanced Concepts

Verifying error responses and choosing between the two client styles matter as a suite matures.

### 9.1 WebTestClient For A Fluent Style

**java**

```java
webTestClient.post().uri("/orders").bodyValue(new OrderRequest("widget", 2)).exchange().expectStatus().isCreated().expectBody().jsonPath("$.productName").isEqualTo("widget");
```

### 9.2 Contract Level Error Response Verification

A well rounded REST API integration test suite verifies not just success responses but also exactly what error responses look like for invalid input or a missing resource.

![Contract level verification covering exact status codes exact response body shape and response headers](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094107593-136581033.png)

---

## 10. Practical / Real-World Usage

Creating an order through a genuine HTTP call shows every real layer working together end to end.

- A real HTTP POST request is sent to the running embedded server
- The entire real stack processes that request
- A real row is persisted into the actual test database
- The test verifies both the 201 status code and the correct response body content

![A real POST orders call flowing through the entire real stack persisting a real database row and returning a verified 201 response](../images/spring-boot-microservices-a-to-z-rest-api-integration-testing/1788094108155-504462633.png)

---

## 11. Error Handling & Troubleshooting

Most REST API integration testing problems come from environment differences or an overly broad test scope.

| Problem | Likely Cause | Fix |
|---|---|---|
| A test fails to connect to the running server | TestRestTemplate was never correctly autowired with the random port | Confirm RANDOM_PORT is configured and TestRestTemplate is properly injected |
| Tests behave inconsistently across environments | Different databases or external dependencies are configured differently | Standardize the test environment using test profiles and Test Containers |
| The suite runs unacceptably slowly overall | Every test uses this heaviest full stack style unnecessarily | Reserve this style for genuine end to end scenarios and use narrower tests elsewhere |
| An error response test fails unexpectedly | The actual error response shape differs from what the test assumes | Inspect the actual response body to confirm its real structure |

> **Note**
> 
> Reserve REST API integration testing for critical end to end flows. This is the heaviest testing style covered in this module and should not replace the narrower faster tests covered earlier.

---

## 12. Testing Performance & Security

### Testing

Cover both success and meaningful failure scenarios including validation errors and missing resources at this contract level.

### Performance

This is the heaviest and slowest testing style covered in this module so use it deliberately for critical flows rather than every possible scenario.

### Security

This is the most realistic way to verify that real security configuration such as authentication and authorization behaves correctly end to end.

---

## 13. Best Practices

- Reserve REST API integration testing for critical end to end flows
- Verify both success responses and meaningful error responses at the contract level
- Choose TestRestTemplate or WebTestClient based on the style the team prefers
- Standardize the test environment consistently across local development and CI
- Layer this heaviest testing style on top of the narrower faster tests

### Key Takeaway

1. REST API integration testing exercises the complete real application stack
2. RANDOM_PORT paired with TestRestTemplate or WebTestClient enables genuine HTTP calls
3. This is the highest fidelity but slowest testing style covered in this module
4. It should complement rather than replace the narrower tests covered earlier

