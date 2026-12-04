# MockMvc

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-mockmvc

*MockMvc lets a test send simulated HTTP requests through Spring's real web layer without ever starting an actual running server.*

![A simulated HTTP request handled by MockMvc exercising real DispatcherServlet logic with no real running server needed](../images/spring-boot-microservices-a-to-z-mockmvc/1788012394266-741668323.png)

---

## 1. What is MockMvc?

MockMvc simulates an HTTP request and routes it through Spring's real web layer including the actual DispatcherServlet.

No real network socket or running server is ever involved which keeps these tests fast while still exercising genuine controller logic.

It exposes request builders for constructing a simulated request and result matchers for asserting against the response.

The next topic in this module applies MockMvc specifically to testing controllers in depth.

> 💡 **Definition**
> 
> MockMvc is Spring's tool for sending simulated HTTP requests through the real web layer including DispatcherServlet without starting an actual running server.

---

## 2. Why MockMvc Matters

Testing a controller by starting a full running server and making real network calls is slow and adds real infrastructure overhead.

MockMvc gets nearly all the same realistic coverage without paying that cost since it exercises the real Spring MVC machinery directly in memory.

### What MockMvc Provides

- Realistic exercise of the actual Spring MVC request handling pipeline
- No real network socket or running server required at all
- A readable fluent API for building requests and asserting on responses
- Fast execution compared to a genuine end to end HTTP test

---

## 3. Analogy: A Flight Simulator For Testing Requests Without A Real Server

Think of MockMvc like a flight simulator that lets a pilot practice real maneuvers using genuine flight controls without an actual plane ever leaving the ground.

> 💡 **Analogy**
> 
> A flight simulator responds to the exact same controls a real cockpit would and produces realistic behavior without the risk and cost of an actual flight. MockMvc gives a controller test that same realistic behavior by exercising real Spring MVC logic without the cost of a real running server.

![A pilot practicing real maneuvers in a flight simulator without an actual plane ever leaving the ground](../images/spring-boot-microservices-a-to-z-mockmvc/1788012394908-27174369.png)

---

## 4. Core Concepts

Three pieces cover almost everything MockMvc is used for.

### 4.1 perform

This method sends the simulated request through the web layer and returns a result that can be asserted against.

### 4.2 Request Builders

MockMvcRequestBuilders provides get post put and delete builders for constructing a simulated request of any HTTP method.

### 4.3 Result Matchers

MockMvcResultMatchers provides status jsonPath and content matchers for asserting against the response that came back.

![The MockMvc API covering perform for sending requests request builders for each HTTP method and result matchers for assertions](../images/spring-boot-microservices-a-to-z-mockmvc/1788012395493-888452213.png)

---

## 5. How It Works

A MockMvc test follows a short predictable sequence.

1. A request builder constructs a simulated HTTP request
2. perform sends that request through the real DispatcherServlet
3. The real controller and everything wired beneath it runs
4. The resulting response is captured entirely in memory without a real socket
5. Result matchers verify the response status body and headers

![A request builder constructing a request perform sending it through real controller logic and result matchers verifying the response](../images/spring-boot-microservices-a-to-z-mockmvc/1788012396094-236048919.png)

---

## 6. Architecture & Components

A few pieces cooperate to make MockMvc feel like a genuine HTTP test without any real network activity.

- MockMvc itself the entry point every simulated request goes through
- MockMvcRequestBuilders for constructing requests of any HTTP method
- MockMvcResultMatchers for asserting against the captured response
- The real DispatcherServlet and controller layer being exercised

| Piece | Role |
|---|---|
| perform | Sends the simulated request through the web layer |
| MockMvcRequestBuilders | Constructs a request for a specific HTTP method and path |
| MockMvcResultMatchers | Asserts against the captured response |

---

## 7. Setup & Configuration

MockMvc is typically injected directly into a test class using Spring's testing support.

**java**

```java
@AutoConfigureMockMvc
@SpringBootTest
class OrderControllerTest { @Autowired private MockMvc mockMvc;
}
```

AutoConfigureMockMvc configures a fully wired MockMvc instance ready to send simulated requests against the real application context.

---

## 8. Basic Implementation

A simple GET request test shows the core perform and result matcher pattern.

**java**

```java
@Test
void getOrderReturnsOk() throws Exception { mockMvc.perform(get("/orders/1")).andExpect(status().isOk()).andExpect(jsonPath("$.id").value(1));
}
```

This single test simulates a GET request against a real running controller and asserts against both the status and the response body.

---

## 9. Advanced Concepts

Deeper assertions and setup style choices matter once a suite grows beyond simple cases.

### 9.1 jsonPath Assertions

**java**

```java
mockMvc.perform(post("/orders").contentType(MediaType.APPLICATION_JSON).content("{\"product\":\"widget\",\"quantity\":2}")).andExpect(status().isCreated()).andExpect(jsonPath("$.product").value("widget"));
```

### 9.2 Standalone Versus Full Context Setup

Standalone setup wires just one controller for a fast narrow test while full context setup loads the entire application for a more realistic but slower test.

![A choice between standalone setup covering one controller only and full context setup wiring the entire application](../images/spring-boot-microservices-a-to-z-mockmvc/1788012396662-326613730.png)

---

## 10. Practical / Real-World Usage

A POST request test shows MockMvc verifying both the status and the response body together.

- A simulated POST request is sent to the orders endpoint
- The real OrderController handles that request through actual Spring MVC logic
- A status matcher confirms the response returned 201 Created
- A jsonPath matcher confirms the response body contains the expected fields

![A simulated POST orders request handled by a real controller with status and jsonPath matchers verifying the result](../images/spring-boot-microservices-a-to-z-mockmvc/1788012397241-363364243.png)

---

## 11. Error Handling & Troubleshooting

Most MockMvc problems come from a missing context bean or a mismatched content type.

| Problem | Likely Cause | Fix |
|---|---|---|
| A test fails with 404 for a real existing endpoint | The controller was never registered because the wrong context was loaded | Verify the test loads the correct application context or standalone setup |
| A POST request fails with an unsupported media type error | The request's content type was never set correctly | Set contentType explicitly to APPLICATION_JSON or the correct type |
| jsonPath assertions fail unexpectedly | The actual response body structure differs from the assumed structure | Print the actual response body to confirm its real structure |
| A test relying on security behaves unexpectedly | Security configuration was not loaded or mocked correctly for the test | Configure or mock security explicitly for the MockMvc test scenario |

> **Note**
> 
> Print the actual response body during debugging with andDo print to quickly confirm what MockMvc received before chasing a confusing assertion failure.

---

## 12. Testing Performance & Security

### Testing

Use MockMvc to cover every meaningful controller scenario including validation errors and different HTTP status outcomes.

### Performance

MockMvc tests run considerably faster than genuine end to end HTTP tests since no real network socket or server startup is involved.

### Security

MockMvc is the natural place to verify that a secured endpoint correctly rejects an unauthenticated or unauthorized simulated request.

---

## 13. Best Practices

- Use AutoConfigureMockMvc for realistic full context controller tests
- Assert against both status and response body content for thorough coverage
- Use andDo print during debugging to inspect the actual response
- Choose standalone setup only when true isolation from the rest of the context is needed
- Cover both success and failure scenarios for every meaningful endpoint

### Key Takeaway

1. MockMvc simulates HTTP requests through the real Spring web layer
2. perform sends the request while result matchers assert against the response
3. No real network socket or running server is required at all
4. Standalone and full context setup trade off speed against realism

