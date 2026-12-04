# @WebMvcTest

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-webmvctest

*WebMvcTest loads only the narrow MVC layer such as controllers filters and converters rather than the entire application context.*

![The entire application context narrowed down to only controllers filters and converters through WebMvcTest](../images/spring-boot-microservices-a-to-z-webmvctest/1788093481362-282028708.png)

---

## 1. What is @WebMvcTest?

WebMvcTest is one of Spring Boot's slice testing annotations loading only the infrastructure directly related to the web layer.

This includes controllers ControllerAdvice classes message converters and servlet filters but deliberately excludes service and repository beans.

This narrow scope directly supports the controller testing pattern earlier in this module.

Any service dependency a controller needs must be supplied through MockBean since the real service is never loaded at all.

> 💡 **Definition**
> 
> WebMvcTest is a slice testing annotation loading only controllers ControllerAdvice classes converters and filters while excluding service and repository beans entirely.

---

## 2. Why @WebMvcTest Matters

Loading the entire application through SpringBootTest for every single controller test adds real unnecessary startup cost across a large suite.

WebMvcTest gives back nearly all the same web layer testing realism at a fraction of that startup cost.

### What @WebMvcTest Provides

- Fast startup by loading only the web layer rather than the entire application
- Genuine exercise of real controller and filter logic
- A forcing function that makes service dependencies explicit through MockBean
- The ability to target one specific controller for an even narrower test

---

## 3. Analogy: Rehearsing Just The Front Of House Staff Without The Kitchen

Think of WebMvcTest like rehearsing just the front of house restaurant staff and their guest interactions without the kitchen or backstage crew present at all.

> 💡 **Analogy**
> 
> A restaurant can rehearse exactly how the host and servers greet and handle guests without needing the kitchen cooking anything in the background. That rehearsal still catches real problems in how guests are greeted and seated. WebMvcTest gives a controller that same focused rehearsal without needing the rest of the application running.

![Front of house restaurant staff rehearsed without the kitchen or backstage crew present](../images/spring-boot-microservices-a-to-z-webmvctest/1788093481929-471877663.png)

---

## 4. Core Concepts

A specific set of beans get loaded when WebMvcTest is applied.

### 4.1 Controllers

Every controller bean or a specifically named one is loaded and fully wired for request handling.

### 4.2 ControllerAdvice And Converters

Global exception handlers and message converters are loaded so real error handling and serialization behavior can be verified.

### 4.3 What Gets Excluded

Service repository and most other business logic beans are deliberately excluded requiring MockBean wherever a controller depends on one.

![WebMvcTest loading controllers ControllerAdvice classes message converters and servlet filters](../images/spring-boot-microservices-a-to-z-webmvctest/1788093482500-200067403.png)

---

## 5. How It Works

A WebMvcTest class needs MockBean for every real service dependency a controller relies on.

1. A test class annotated with WebMvcTest starts running
2. Only the MVC related infrastructure loads into the context
3. Any service dependency the controller needs is checked
4. That dependency must be supplied through MockBean since the real bean was never loaded
5. MockMvc becomes available ready to simulate requests against the loaded controller

![A WebMvcTest loading only MVC infrastructure and requiring MockBean for any service dependency before MockMvc becomes ready](../images/spring-boot-microservices-a-to-z-webmvctest/1788093483082-550480458.png)

---

## 6. Architecture & Components

WebMvcTest builds directly on the MockMvc and controller testing patterns earlier in this module.

- The WebMvcTest annotation controlling exactly which slice loads
- MockMvc automatically configured and ready for simulated requests
- MockBean supplying every real service dependency the controller needs
- Any loaded ControllerAdvice classes handling thrown exceptions

| Included In WebMvcTest | Excluded From WebMvcTest |
|---|---|
| Controllers | Service layer beans |
| ControllerAdvice classes | Repository layer beans |
| Message converters | Most other business logic beans |
| Servlet filters | A real database connection |

---

## 7. Setup & Configuration

A basic WebMvcTest class combines the annotation with MockMvc and a mocked service.

**java**

```java
@WebMvcTest
class OrderControllerTest { @Autowired private MockMvc mockMvc; @MockBean private OrderService orderService;
}
```

This loads every controller in the application along with the required MVC infrastructure while OrderService remains entirely mocked.

---

## 8. Basic Implementation

A simple test exercises a real controller with its service dependency mocked.

**java**

```java
@Test
void getOrderReturnsOk() throws Exception { when(orderService.findById(1L)).thenReturn(new Order(1L, "widget", 2)); mockMvc.perform(get("/orders/1")).andExpect(status().isOk()).andExpect(jsonPath("$.productName").value("widget"));
}
```

The real OrderController handles this request while OrderService remains fully mocked throughout the test.

---

## 9. Advanced Concepts

Targeting a specific controller narrows the loaded slice even further.

### 9.1 Targeting One Specific Controller

**java**

```java
@WebMvcTest(OrderController.class)
class OrderControllerTest {
}
```

### 9.2 Testing ControllerAdvice Behavior

Since ControllerAdvice classes are loaded a test can throw a business exception from the mocked service and verify the resulting error response the advice produces.

![WebMvcTest with no argument loading every controller narrowed further to only OrderController when explicitly specified](../images/spring-boot-microservices-a-to-z-webmvctest/1788093483629-648813975.png)

---

## 10. Practical / Real-World Usage

Verifying real global error handling shows a WebMvcTest exercising more than just the happy path.

- A loaded ControllerAdvice class is wired into the test context
- The mocked service is configured to throw a specific business exception
- The real controller lets that exception propagate up to the ControllerAdvice
- The test confirms the resulting error response matches exactly what the advice should produce

![A loaded ControllerAdvice producing the correct error response when a controller throws a business exception](../images/spring-boot-microservices-a-to-z-webmvctest/1788093484180-931460472.png)

---

## 11. Error Handling & Troubleshooting

Most WebMvcTest problems come from a missing MockBean or an assumption that a service bean is available.

| Problem | Likely Cause | Fix |
|---|---|---|
| A test fails with a missing bean error | A required service dependency was never supplied through MockBean | Add MockBean for every service the controller depends on |
| Security related behavior differs from production | Security configuration was not loaded as part of this narrow slice | Import the relevant security configuration explicitly or test it separately |
| ControllerAdvice never seems to apply | The ControllerAdvice class lives outside the scanned package for this slice | Confirm the ControllerAdvice is discoverable within the loaded slice |
| A test unexpectedly touches a real database | SpringBootTest was used by mistake instead of WebMvcTest | Switch to WebMvcTest when only the web layer needs testing |

> **Note**
> 
> WebMvcTest deliberately excludes service and repository beans. Any controller dependency on those layers must be supplied through MockBean.

---

## 12. Testing Performance & Security

### Testing

Use WebMvcTest as the default choice for controller specific tests reserving SpringBootTest for genuine end to end scenarios.

### Performance

Loading only the narrow web layer slice meaningfully speeds up a large controller test suite compared to loading the entire application repeatedly.

### Security

Confirm security configuration is included in this narrow slice before relying on a WebMvcTest to verify security behavior accurately.

---

## 13. Best Practices

- Prefer WebMvcTest over SpringBootTest for controller specific tests
- Target a specific controller class when only that one needs testing
- Supply MockBean for every real service dependency a controller needs
- Verify ControllerAdvice behavior explicitly through this slice
- Confirm security configuration is included before relying on this slice for security testing

### Key Takeaway

1. WebMvcTest loads only controllers ControllerAdvice converters and filters
2. Service and repository beans are excluded requiring MockBean instead
3. Targeting a specific controller narrows the loaded slice even further
4. This annotation directly supports the controller testing pattern with faster startup than SpringBootTest

