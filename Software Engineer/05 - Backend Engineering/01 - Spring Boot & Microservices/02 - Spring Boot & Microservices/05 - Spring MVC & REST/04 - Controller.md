# Controller

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-controller-m5

*Module 1 introduced Controller as one of four stereotype annotations without going deep into how a controller class maps individual methods to individual requests. Now that DispatcherServlet and the request lifecycle are covered this topic goes into that anatomy directly.*

![A GET request to orders 5 matched to a controller method producing a response](../images/spring-boot-microservices-a-to-z-controller-m5/1787210565434-581424739.png)

---

## 1. What is a Controller?

In the context of Spring MVC a controller is a class holding one or more methods each mapped to a specific combination of URL pattern and HTTP method that DispatcherServlet can route a matching request to directly.

> 💡 **Definition**
> 
> A controller is a class whose methods are individually mapped to specific request patterns through annotations like RequestMapping and its shortcuts letting DispatcherServlet route a matching incoming request straight to exactly the right method.

---

## 2. Why Do We Need This Mapping Layer?

Every request needs to reach exactly one piece of code. Annotation based mapping keeps that routing declarative and readable directly on the method it applies to rather than buried in some separate configuration file.

### 2.1 What This Mapping Layer Provides

- A URL pattern and HTTP method combination declared right next to the code that handles it
- Flexible method signatures that pull exactly the data a handler needs from the request
- One class naturally grouping every endpoint related to the same resource
- A consistent pattern every team member already recognises across any Spring project

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Switchboard Operator**
> 
> An old fashioned switchboard operator hears which department a caller needs and physically connects the call to the right extension without the caller needing to know anything about how the building is wired internally. A controller method mapping works the same way. DispatcherServlet plays the caller reading the request and the mapping annotation tells it exactly which extension inside the class to connect to.

![A caller connected by a switchboard operator to the right extension mirroring a request routed to the right controller method](../images/spring-boot-microservices-a-to-z-controller-m5/1787210565780-925104093.png)

---

## 4. Core Concepts

A controller method's parameters are not just plain Java arguments. Each one can be annotated to pull a specific piece of the incoming request automatically.

- PathVariable extracts a value embedded directly in the URL path
- RequestParam extracts a value from the query string or form data
- RequestBody deserialises the entire request body into a Java object
- Plain unannotated parameters like HttpServletRequest are still injected automatically when needed

![A controller method pulling values through PathVariable RequestParam and RequestBody](../images/spring-boot-microservices-a-to-z-controller-m5/1787210565848-285890483.png)

---

## 5. How It Works

1. A request arrives at DispatcherServlet as covered in the earlier topics of this module
2. RequestMappingHandlerMapping scans every registered controller method's mapping annotation for a match
3. The exact matching method is selected based on URL pattern and HTTP method together
4. Every annotated parameter on that method is resolved from the request before the method runs

![A request matched by RequestMappingHandlerMapping to a method with its arguments resolved](../images/spring-boot-microservices-a-to-z-controller-m5/1787210565918-115978446.png)

---

## 6. Architecture & Components

RequestMappingHandlerMapping locates the correct method while RequestMappingHandlerAdapter knows how to invoke it correctly including resolving every one of its annotated parameters beforehand.

![RequestMappingHandlerMapping working together with RequestMappingHandlerAdapter](../images/spring-boot-microservices-a-to-z-controller-m5/1787210565973-565137358.png)

---

## 7. Setup & Configuration

No extra setup beyond spring-boot-starter-web 3 is required. Any RestController or Controller annotated class is picked up automatically through component scanning.

---

## 8. Basic Implementation

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController { @GetMapping("/{id}") public Order getOrder(@PathVariable Long id) { return orderService.findById(id); } @GetMapping public List<Order> listOrders(@RequestParam(defaultValue = "10") int limit) { return orderService.findAll(limit); }
}
```

The class level RequestMapping supplies a shared base path that every method level mapping builds on top of rather than repeating orders in every single method.

---

## 9. Advanced Concepts

### 9.1 Mapping Composition

Class level and method level mappings combine automatically so a class mapped to orders and a method mapped to id together resolve to orders slash id without either annotation needing to repeat the other's path.

### 9.2 Flexible Return Types

A method can return a plain object serialised directly a ResponseEntity carrying explicit status and headers or void for an endpoint that produces no meaningful body which the next topics in this module cover in more depth.

---

## 10. Practical / Real-World Usage

![An OrderController grouping GET POST PUT and DELETE methods together under one class](../images/spring-boot-microservices-a-to-z-controller-m5/1787210566027-548769713.png)

A typical REST resource controller groups every CRUD operation for that resource together in one class with each HTTP method mapped to its own clearly named handler method.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 for a URL that should match | Class level and method level mapping paths do not combine the way expected |
| Ambiguous mapping exception at startup | Two methods map to the exact same URL pattern and HTTP method |
| PathVariable value is always null | The path variable name in the annotation does not match the placeholder in the mapping |
| RequestBody fails to deserialise | The incoming JSON shape does not match the target class fields |

> **Debugging Tip**
> 
> Logging every registered mapping at startup through the actuator mappings endpoint or debug logging quickly confirms exactly what URL pattern a controller method resolved to.

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc exercises the full mapping and argument resolution path directly making it possible to verify a controller method behaves correctly without a running server.

### 12.2 Performance

Mapping resolution is built once at startup into an efficient lookup structure which keeps per request routing cost effectively negligible regardless of how many controllers a project has.

### 12.3 Security

A controller method is the first application code a malicious request reaches which makes validating every incoming parameter here just as important as anything covered in the earlier Validated topic.

---

## 13. Best Practices

- Group every endpoint for one resource inside one controller class with a shared base mapping
- Keep controller methods thin and delegate real logic to a Service as covered in Module 1
- Name methods clearly enough that their mapping annotation feels almost redundant
- Validate every incoming parameter rather than trusting request data blindly

### Key Takeaway

1. A controller maps individual methods to individual request patterns through annotations
2. PathVariable RequestParam and RequestBody each pull a different part of the incoming request automatically
3. Class level and method level mappings combine together into the final resolved path
4. RequestMappingHandlerMapping and RequestMappingHandlerAdapter together do the actual matching and invoking

