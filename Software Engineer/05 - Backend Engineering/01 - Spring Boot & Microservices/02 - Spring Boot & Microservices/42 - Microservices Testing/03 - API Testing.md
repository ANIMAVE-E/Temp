# API Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-api-testing

*API testing verifies that an HTTP endpoint accepts the right requests and returns the right responses.*

![An HTTP request built and sent to a controller endpoint leading to a response returned and checked](../images/spring-boot-microservices-a-to-z-api-testing/1788695306007-873104715.png)

---

## 1. What is API Testing?

It treats a service mostly as a black box reachable only through its exposed endpoints.

A caller sends a real or simulated HTTP request and checks the status code headers and body that come back.

This picks up right where integration testing covered earlier in this module leaves off by focusing specifically on the HTTP contract.

Spring Boot offers two common ways to test an API layer. MockMvc simulates requests without a running server while RestAssured or a real HTTP client can call a fully running instance.

> 💡 **Definition**
> 
> API testing is an automated check that sends a request to an HTTP endpoint and verifies the status code headers and body of the response.

---

## 2. Why API Testing Matters

A microservice is only as reliable as the contract its API actually honors for every caller.

API tests catch broken status codes wrong field names and missing validation before a client ever notices.

### What API Testing Provides

- Confidence that every endpoint returns the documented status code
- Verification that request validation actually rejects bad input
- Coverage for response body shape and required fields
- A contract check that protects every consumer of the service

---

## 3. Analogy: A Restaurant Order Window

Think of an API test like checking the order window of a restaurant rather than watching the whole kitchen.

> 💡 **Analogy**
> 
> A customer at the window never sees how the kitchen actually cooks the food. All they know is that placing a specific order should produce a specific plate coming back through that same window. An API test plays the exact same role for a service. It sends a request through the window and checks that the plate that comes back matches what was promised regardless of what happens behind the scenes.

![A customer placing an order at an order window leading to the kitchen preparing a plate leading to the plate being returned](../images/spring-boot-microservices-a-to-z-api-testing/1788695306608-60453026.png)

---

## 4. Core Concepts

A small set of tools cover almost every API testing scenario in a Spring Boot project.

### 4.1 MockMvc

MockMvc simulates HTTP requests against Spring MVC controllers without starting a real network listener. It is normally used together with @WebMvcTest or @SpringBootTest.

### 4.2 RestAssured

RestAssured provides a fluent style for sending real HTTP requests and asserting on the response. It works well against a fully running application in a broader integration scenario.

### 4.3 Status Codes and Bodies

A thorough API test checks the status code the response headers and the actual body content together rather than only one of them.

### 4.4 Request Validation

Bean validation annotations such as @NotBlank and @Valid drive automatic rejection of malformed input. API tests should confirm this rejection actually happens.

---

## 5. How It Works

A typical MockMvc based API test follows a clear sequence.

1. The test class loads the web layer through @WebMvcTest or a full @SpringBootTest
2. MockMvc builds a simulated HTTP request with a method a path and a body
3. The request is dispatched through the real controller and its real filters
4. The response status headers and body are captured
5. Assertions check every part of that response against the expected contract

---

## 6. Architecture & Components

API tests sit around the web layer of a Spring Boot application.

- The controller class exposing the actual endpoints
- MockMvc or a real HTTP client sending requests
- Jackson or a similar library serializing and deserializing JSON
- Bean validation enforcing request shape before a controller method runs

| Tool | Runs Real Server | Typical Use |
|---|---|---|
| MockMvc | No | Fast controller level checks during the build |
| RestAssured | Yes | Checks against a fully running deployed instance |
| TestRestTemplate | Yes | Simple HTTP calls inside a @SpringBootTest |

---

## 7. Setup & Configuration

MockMvc is usually auto configured the moment a web slice test annotation is present.

**yaml**

```yaml
spring:
  application:
    name: order-service
server:
  port: 0
```

Setting server port to zero lets the test start on a random free port so RestAssured or TestRestTemplate can call the running instance safely.

---

## 8. Basic Implementation

A MockMvc test confirms that fetching an order by id returns the correct JSON body.

**java**

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest {

    @Autowired
    MockMvc mockMvc;

    @MockBean
    OrderService orderService;

    @Test
    void returnsOrderById() throws Exception {
        when(orderService.findById(1L)).thenReturn(new OrderResponse(1L, "NEW"));

        mockMvc.perform(get("/orders/1"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("NEW"));
    }
}
```

@WebMvcTest loads only the web layer while @MockBean replaces the real service with a controllable fake.

---

## 9. Advanced Concepts

### 9.1 Testing Error Responses

A thorough API suite also checks the failure path. Sending an invalid payload should return a 400 status with a clear error body rather than a generic server failure.

### 9.2 Contract Alignment

API tests confirm current behavior but they do not guarantee a consumer's expectations stay stable over time. Contract testing covered next in this module addresses that broader concern.

---

## 10. Practical / Real-World Usage

A payments team adds a new required field to a request body and needs confidence nothing else breaks.

1. A new required field is added to the request DTO
2. An existing API test sending the old payload now fails validation as expected
3. The test suite is updated to include the new field going forward
4. A separate negative test confirms omitting the field still returns a 400 status

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| A test expects 200 but gets 404 | The mapped path or HTTP method does not match the controller | Double check the exact path and method declared on the endpoint |
| jsonPath assertion fails unexpectedly | The response field name differs from what the test expects | Print the raw response body and compare it against the actual DTO fields |
| MockMvc test cannot find a bean | A required dependency was not mocked with @MockBean | Add a @MockBean for every collaborator the controller depends on |
| Validation error is not triggered | The DTO field is missing a validation annotation or @Valid is missing on the controller method | Add the correct bean validation annotation and confirm @Valid is present |

> **Note**
> 
> Always test the failure responses just as carefully as the success responses since most real bugs live in the error paths.

---

## 12. Testing Performance & Security

### Testing

Cover both the happy path and the validation failure path for every endpoint that accepts a request body.

### Performance

MockMvc based tests avoid starting a real network listener which keeps a large API suite fast during every build.

### Security

Confirm that endpoints requiring authentication actually reject anonymous requests during API testing rather than assuming it elsewhere.

---

## 13. Best Practices

- Test both success and failure responses for every endpoint
- Prefer MockMvc for fast controller level checks during the build
- Reserve RestAssured for checks against a fully running instance
- Assert on the full response shape rather than a single field
- Keep API tests aligned with the actual documented contract

### Key Takeaway

1. API testing verifies the HTTP contract of an endpoint from the outside
2. MockMvc and RestAssured cover the two most common styles of this testing
3. Both success and failure responses deserve equal test coverage
4. This topic sets up the contract testing concepts covered next in this module

