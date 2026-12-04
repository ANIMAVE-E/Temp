# Mappings Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-mappings-endpoint

*The mappings endpoint lists every request mapping registered across the application showing exactly which handler method serves each URL pattern and HTTP method.*

![Every controller method registered and listed by the mappings endpoint with its URL pattern and handler](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095780847-269547393.png)

---

## 1. What is the Mappings Endpoint?

The mappings endpoint reveals exactly which controller method Spring registered to handle each specific URL pattern and HTTP method combination.

This gives a direct authoritative answer about what is wired up rather than relying on reading source code and hoping it matches reality.

It is especially useful for confirming an endpoint is registered as expected or diagnosing a mapping conflict.

It can also reveal mappings belonging to security filters and other framework infrastructure beyond just application controllers.

> 💡 **Definition**
> 
> The mappings endpoint lists every registered URL pattern HTTP method and handler combination giving a direct authoritative view of what is wired up for request routing.

---

## 2. Why the Mappings Endpoint Matters

A missing endpoint or an unexpected routing conflict can be confusing to diagnose just by reading annotations in source code.

The mappings endpoint gives a direct authoritative view of what Spring registered removing that guesswork entirely.

### What the Mappings Endpoint Provides

- Direct confirmation of exactly which handler serves a given URL pattern
- A fast way to diagnose why an expected endpoint returns 404
- Visibility into mapping conflicts that might otherwise be hard to spot
- Coverage extending beyond application controllers to framework level mappings

---

## 3. Analogy: A Building Directory Board Listing Every Room And Department

Think of the mappings endpoint like a building directory board listing every room number and exactly which department occupies it.

> 💡 **Analogy**
> 
> A directory board removes any guesswork about which department sits in which room. A visitor can confirm exactly where to go without asking around. The mappings endpoint gives an application that same direct authoritative confirmation of exactly which handler serves each URL.

![A building directory board listing every room number and which department occupies it](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095781402-850221357.png)

---

## 4. Core Concepts

A few fields together describe each individual mapping entry.

### 4.1 URL Pattern

Each entry shows the exact path pattern that request must match to reach this specific handler.

### 4.2 HTTP Method

Entries distinguish between different HTTP methods so a GET and a POST to the same path show as separate mappings.

### 4.3 Handler Method

Each entry identifies exactly which controller class and method handles that specific mapping.

![Mapping entry fields including URL pattern HTTP method and handler method](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095781935-797457017.png)

---

## 5. How It Works

The mappings endpoint reads directly from DispatcherServlet's own registered handler mappings.

1. A client requests the mappings endpoint
2. DispatcherServlet's registered handler mappings are inspected directly
3. Every registered URL pattern method and handler combination is collected
4. The complete listing is returned to the caller

![DispatcherServlet's handler mappings inspected and every registered mapping collected into a complete listing](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095782503-607481188.png)

---

## 6. Architecture & Components

The mappings endpoint relies directly on the same DispatcherServlet infrastructure earlier in this course.

- DispatcherServlet's internal handler mapping registry
- Controller annotations like RequestMapping contributing individual entries
- Framework level mappings such as security filters also appearing here
- The mappings endpoint itself exposing this registry through HTTP

| Field | Example |
|---|---|
| URL pattern | /orders/{id} |
| HTTP method | GET |
| Handler | OrderController.getOrder |

---

## 7. Setup & Configuration

The mappings endpoint is available once the Actuator starter is added as covered earlier in this module though it may need explicit exposure.

**bash**

```bash
curl http://localhost:8080/actuator/mappings
```

This returns the complete listing of every registered mapping across the entire application.

---

## 8. Basic Implementation

Filtering the raw response locally makes finding one specific mapping much easier in a large application.

**bash**

```bash
curl -s http://localhost:8080/actuator/mappings | jq '.contexts.application.mappings.dispatcherServlets.dispatcherServlet[] | select(.details.requestMappingConditions.patterns[0] == "/orders")'
```

This isolates just the mappings matching the orders path from the much larger overall listing.

---

## 9. Advanced Concepts

Diagnosing an ambiguous mapping conflict and checking non controller mappings both matter for real world usage.

### 9.1 Diagnosing An Ambiguous Mapping Conflict

Two controller methods accidentally mapped to the exact same URL pattern and HTTP method cause an ambiguous mapping error at startup which the mappings endpoint can help pinpoint quickly.

### 9.2 Checking Security Filter Mappings

Beyond application controllers this endpoint can also reveal mappings belonging to security filters and other framework infrastructure helping confirm those are wired up as expected too.

![Two controller methods sharing the same URL pattern and HTTP method causing an ambiguous mapping error](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095783068-807360363.png)

---

## 10. Practical / Real-World Usage

Diagnosing an unexpected 404 shows the mappings endpoint solving a genuine confusing problem.

- A client reports 404 for an endpoint that should exist
- An engineer checks the mappings endpoint for that exact path
- The endpoint is confirmed to have never been registered at all
- This points directly toward a component scanning or annotation mistake as the root cause

![An engineer checking the mappings endpoint to confirm an expected endpoint was never registered](../images/spring-boot-microservices-a-to-z-mappings-endpoint/1788095783634-424685743.png)

---

## 11. Error Handling & Troubleshooting

Most mappings endpoint problems come from it not being exposed or overwhelming response volume.

| Problem | Likely Cause | Fix |
|---|---|---|
| The mappings endpoint returns 404 | It was never explicitly exposed since it is not exposed by default | Explicitly expose the mappings endpoint as covered in the endpoint exposure topic |
| An expected mapping never appears in the listing | The controller was never picked up by component scanning | Verify the controller class location and its stereotype annotation |
| An ambiguous mapping error occurs at startup | Two handlers were mapped to the exact same path and method | Use the mappings endpoint to identify and resolve the exact conflict |
| The response is overwhelming to read manually | The full listing includes every controller and framework mapping | Filter the JSON response with a tool like jq to isolate specific mappings |

> **Note**
> 
> The mappings endpoint is not exposed by default alongside common endpoints like health. It typically needs to be explicitly enabled for debugging use.

---

## 12. Testing Performance & Security

### Testing

Use this endpoint during development to confirm new endpoints are registered as expected before writing integration tests against them.

### Performance

Reading already registered mapping metadata is a fast in memory operation with negligible overhead.

### Security

This endpoint reveals the application's complete internal routing structure and should generally stay disabled or tightly restricted in production.

---

## 13. Best Practices

- Use the mappings endpoint to confirm new endpoints are registered during development
- Restrict or disable this endpoint entirely in production environments
- Use it to quickly diagnose an ambiguous mapping conflict during startup
- Filter the response with a JSON tool to navigate large mapping listings efficiently
- Check both controller and framework level mappings when investigating routing issues

### Key Takeaway

1. The mappings endpoint lists every registered URL pattern method and handler
2. It reads directly from DispatcherServlet's own live handler mapping registry
3. It is a powerful diagnostic tool for missing endpoints and mapping conflicts
4. It reveals internal routing structure and needs careful production security review

