# Controller Testing

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-controller-testing

*Controller testing verifies a controller's HTTP handling behavior using MockMvc with its real service dependencies mocked away.*

![A simulated request handled by a real controller with a mocked service dependency verifying HTTP concerns](../images/spring-boot-microservices-a-to-z-controller-testing/1788012468542-899663005.png)

---

## 1. What is Controller Testing?

Controller testing focuses narrowly on the web layer's own responsibilities such as routing status codes and response shape.

It uses MockMvc to simulate requests against a real controller.

Service dependencies are typically mocked entirely so the test isolates HTTP concerns from the actual business logic underneath.

The WebMvcTest annotation covered fully later in this module is commonly used to load only this narrow web layer slice.

> 💡 **Definition**
> 
> Controller testing verifies a controller's HTTP specific behavior such as routing status codes and response shape using MockMvc with service dependencies mocked away.

---

## 2. Why Controller Testing Matters

A controller has its own real responsibilities like mapping URLs producing the correct status code and shaping the response body correctly.

Testing this layer in isolation from real business logic keeps the test focused and fast while still catching genuine HTTP handling bugs.

### What Controller Testing Provides

- Focused verification of HTTP specific concerns like routing and status codes
- Fast execution since real business logic is mocked away entirely
- Coverage for validation error handling at the web layer
- A clean separation between web layer testing and service layer testing

---

## 3. Analogy: Testing A Receptionist's Responses Without Testing The Whole Building

Think of controller testing like verifying a receptionist gives the correct response to different visitor requests without testing every other department in the building.

> 💡 **Analogy**
> 
> A receptionist's job is routing visitors correctly and giving the right initial response. Testing that specifically does not require testing what happens deep inside every other department the receptionist might route someone to. Controller testing focuses that same narrow way on the web layer's own specific job.

![A receptionist giving the correct response to a visitor without the rest of the building's departments being involved in that test](../images/spring-boot-microservices-a-to-z-controller-testing/1788012469179-855911962.png)

---

## 4. Core Concepts

A handful of concerns cover almost everything a controller test needs to check.

### 4.1 Correct Endpoint Mapping

A test confirms a request reaches the intended controller method for a given path and HTTP method.

### 4.2 Correct HTTP Status Codes

A test confirms the controller returns the correct status such as 200 201 or 404 for a given scenario.

### 4.3 Correct Response Body Shape

A test confirms the response body contains exactly the expected fields in the expected structure.

![Controller test scope covering request mapping status codes response body shape and validation error handling](../images/spring-boot-microservices-a-to-z-controller-testing/1788012469757-595979887.png)

---

## 5. How It Works

A typical controller test combines MockMvc with a mocked service dependency.

1. MockMvc simulates an HTTP request against the real controller
2. The real controller handles that request exactly as it would in production
3. It calls into a mocked service dependency rather than real business logic
4. The mocked service returns a stubbed result configured for this specific test
5. Result matchers assert against the resulting status body and headers

![A controller test simulating a request through a real controller calling a mocked service and asserting on the HTTP response](../images/spring-boot-microservices-a-to-z-controller-testing/1788012470357-45981560.png)

---

## 6. Architecture & Components

Controller testing combines several tools separately earlier in this module.

- MockMvc for simulating HTTP requests
- MockBean for replacing a real service dependency with a mock
- The real controller class being tested
- Bean validation triggered automatically for an invalid request body

| Concern | What A Controller Test Checks |
|---|---|
| Routing | The request reaches the correct controller method |
| Status codes | The response returns the expected HTTP status |
| Response body | The response contains the expected fields and structure |
| Validation | An invalid request is correctly rejected with 400 |

---

## 7. Setup & Configuration

A controller test typically combines MockMvc with a mocked service bean.

**java**

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest { @Autowired private MockMvc mockMvc; @MockBean private OrderService orderService;
}
```

This setup loads only the web layer around OrderController while OrderService is replaced entirely with a mock.

---

## 8. Basic Implementation

A basic test verifies both the status and response body for a successful GET request.

**java**

```java
@Test
void getOrderReturnsOrderDetails() throws Exception { Order order = new Order(1L, "widget", 2); when(orderService.findById(1L)).thenReturn(order); mockMvc.perform(get("/orders/1")).andExpect(status().isOk()).andExpect(jsonPath("$.productName").value("widget"));
}
```

The mocked OrderService controls exactly what data flows back through the real controller during this test.

---

## 9. Advanced Concepts

Testing validation and error scenarios is just as important as testing the success path.

### 9.1 Testing Validation Errors

**java**

```java
@Test
void createOrderWithInvalidBodyReturnsBadRequest() throws Exception { mockMvc.perform(post("/orders").contentType(MediaType.APPLICATION_JSON).content("{\"quantity\":-1}")).andExpect(status().isBadRequest());
}
```

### 9.2 Testing Different Status Codes

A well rounded controller test suite covers 200 201 400 404 and any other status the controller might realistically return for different scenarios.

![An invalid request body triggering bean validation and resulting in a 400 bad request response](../images/spring-boot-microservices-a-to-z-controller-testing/1788012470940-444663511.png)

---

## 10. Practical / Real-World Usage

A GET order endpoint test shows the full controller testing pattern working together.

- A GET request for a specific order id is simulated through MockMvc
- OrderController handles that request calling into a mocked OrderService
- The mocked service returns a stubbed order configured just for this test
- jsonPath assertions confirm the response body contains the correct fields

![A GET orders request handled by OrderController with a mocked OrderService and jsonPath assertions verifying response fields](../images/spring-boot-microservices-a-to-z-controller-testing/1788012471506-192879831.png)

---

## 11. Error Handling & Troubleshooting

Most controller testing problems come from a missing mock bean or an unexpected context configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| A test fails with a missing bean error | A required dependency was never mocked with MockBean | Add MockBean for every dependency the controller needs |
| A validation test unexpectedly passes with an invalid body | Bean validation annotations were never applied to the request DTO | Add proper validation annotations to the request object |
| A security related test behaves unexpectedly | Security configuration was not properly loaded or mocked for the test | Configure or mock the security context explicitly for the scenario |
| Response body assertions fail unexpectedly | The actual JSON structure differs from what the test assumes | Print the actual response body to confirm its real structure |

> **Note**
> 
> Controller tests should mock away real business logic entirely. Testing genuine service behavior belongs in the dedicated service testing topic covered next in this module.

---

## 12. Testing Performance & Security

### Testing

Cover every realistic status code and validation scenario a controller might produce rather than only the happy path.

### Performance

Loading only the narrow web layer slice keeps controller tests fast compared to loading the entire application context.

### Security

Controller tests are the natural place to verify a secured endpoint correctly rejects an unauthorized simulated request with the right status code.

---

## 13. Best Practices

- Mock every service dependency entirely rather than exercising real business logic
- Cover success validation and error scenarios for every meaningful endpoint
- Assert against both status code and response body content
- Keep controller tests focused purely on HTTP specific concerns
- Reserve real business logic verification for dedicated service tests

### Key Takeaway

1. Controller testing verifies HTTP specific concerns using MockMvc
2. Service dependencies are mocked entirely to isolate the web layer
3. Both success and validation error scenarios need thorough coverage
4. This layer stays focused on routing status codes and response shape

