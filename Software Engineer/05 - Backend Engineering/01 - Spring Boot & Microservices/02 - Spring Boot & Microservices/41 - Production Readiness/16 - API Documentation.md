# API Documentation

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-api-documentation-m41

*API documentation gives every consumer of a Spring Boot service a clear browsable description of what it exposes and how to call it.*

![Controller annotations leading to a generated OpenAPI spec that renders as a swagger UI](../images/spring-boot-microservices-a-to-z-api-documentation-m41/1788694583429-992051966.png)

---

## 1. What is API Documentation?

springdoc-openapi generates an OpenAPI specification directly from a Spring Boot application's existing controllers.

That specification describes every endpoint its parameters its request body and its possible responses.

A bundled Swagger UI renders that specification as an interactive browsable page.

This connects to the security configuration covered earlier in this module since the documentation endpoints themselves need thoughtful protection in production.

Good API documentation reduces the back and forth between a service team and every team consuming that service.

> 💡 **Definition**
> 
> API documentation in a Spring Boot application is an OpenAPI specification generated from controller annotations and rendered through an interactive Swagger UI page.

---

## 2. Why API Documentation Matters

Without generated documentation every consuming team has to read source code or ask questions directly to understand an API.

Generated documentation keeps descriptions accurate automatically since it derives straight from the actual controller code.

### What API Documentation Provides

- An always current specification generated straight from real controller code
- An interactive page where a consumer can try a request directly
- A shared contract both the provider and consumer teams can reference
- A foundation client SDKs can be generated from automatically

---

## 3. Analogy: A Restaurant Menu With Photos And Descriptions

Think of API documentation like a restaurant menu that shows a photo and a clear description of every dish.

> 💡 **Analogy**
> 
> A restaurant with no menu forces every customer to ask a server about each dish individually. A well made menu instead shows a photo lists the ingredients and states the price up front for every item. A customer can browse it and decide exactly what they want before ordering anything. API documentation gives a consuming developer that same experience by clearly showing every available endpoint its inputs and its possible outputs before a single request is ever made.

![A printed menu being browsed by a customer leading to an order placed confidently](../images/spring-boot-microservices-a-to-z-api-documentation-m41/1788694584011-112180324.png)

---

## 4. Core Concepts

A handful of annotations and settings shape the generated documentation.

### 4.1 @Operation

This annotation describes a single endpoint's summary and description in the generated specification.

### 4.2 @Parameter And @Schema

These describe individual request parameters and the shape of request or response bodies in detail.

### 4.3 The Generated Spec Endpoint

springdoc exposes the raw specification itself at /v3/api-docs without any extra setup.

### 4.4 The Swagger UI Page

A rendered interactive page is exposed by default at /swagger-ui.html for browsing and testing the API directly.

---

## 5. How It Works

springdoc builds the specification by scanning the application's controllers at startup.

1. The application starts and springdoc scans every controller for mapping annotations
2. It reads any @Operation @Parameter and @Schema annotations present on those controllers
3. It assembles a complete OpenAPI specification describing every discovered endpoint
4. The specification is exposed as JSON at /v3/api-docs
5. The Swagger UI page fetches that JSON and renders it as an interactive browsable page

---

## 6. Architecture & Components

A few pieces work together to turn plain controller code into browsable documentation.

- The springdoc-openapi library scanning controllers automatically
- Optional annotations refining the generated descriptions
- The generated OpenAPI JSON specification
- The bundled Swagger UI page rendering that specification interactively

| Environment | Swagger UI Access | Reasoning |
|---|---|---|
| Local development | Enabled and open | Fast iteration for the developer building the API |
| Staging | Enabled behind authentication | Available for consuming teams while still controlled |
| Production | Usually disabled entirely | Reduces exposed surface area on a live system |

---

## 7. Setup & Configuration

Documentation exposure can be tuned per environment through a couple of properties.

**yaml**

```yaml
springdoc:
  swagger-ui:
    enabled: false
  api-docs:
    enabled: false
---
spring:
  config:
    activate:
      on-profile: dev
springdoc:
  swagger-ui:
    enabled: true
  api-docs:
    enabled: true
```

---

## 8. Basic Implementation

Annotating a controller enriches the generated documentation with clear human readable detail.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @Operation(summary = "Fetch a single order by its identifier")
    @GetMapping("/{orderId}")
    public OrderResponse getOrder(@Parameter(description = "The unique order identifier") @PathVariable String orderId) {
        return orderService.findOrder(orderId);
    }
}
```

This single annotation set gives every consumer of the generated documentation a clear description without needing to read the implementation.

---

## 9. Advanced Concepts

Two refinements matter once documentation needs to serve a wider audience.

### 9.1 Grouping APIs

Larger applications can define multiple GroupedOpenApi beans to split public and internal endpoints into separate documentation sets.

### 9.2 Documenting Error Responses

Pairing @ApiResponse annotations with the error handling covered earlier in this module lets consumers see documented failure shapes alongside successful ones.

---

## 10. Practical / Real-World Usage

A new mobile team integrates with an order service entirely through its generated documentation.

- The mobile team opens the staging Swagger UI page
- They browse every available endpoint along with its expected request and response shape
- They try a sample request directly from the interactive page
- Integration begins the same day without ever needing a meeting with the backend team

---

## 11. Error Handling & Troubleshooting

Documentation problems usually mean either a mismatch between the spec and reality or unwanted exposure in production.

| Problem | Likely Cause | Fix |
|---|---|---|
| Swagger UI is reachable in production | springdoc was never disabled for the prod profile | Set springdoc.swagger-ui.enabled to false in the prod profile |
| An endpoint is missing from the generated docs | The controller method lacks a proper mapping annotation | Confirm the method uses a standard mapping annotation springdoc can scan |
| Documented fields do not match actual responses | The DTO changed without updating annotations | Review @Schema annotations whenever a response DTO changes |

> **Note**
> 
> Never assume Swagger UI is harmless to leave open in production. It can reveal the entire shape of an internal API to anyone who finds the url.

---

## 12. Testing Performance & Security

### Testing

Fetch /v3/api-docs in a test and assert that a critical endpoint is present in the generated specification.

### Performance

Specification generation happens once and gets cached so it adds negligible overhead to normal request handling.

### Security

Disable or authenticate documentation endpoints in production using the same care applied to sensitive actuator endpoints.

---

## 13. Best Practices

- Annotate controllers with clear @Operation and @Parameter descriptions
- Disable Swagger UI and the raw spec endpoint in production
- Keep generated documentation in sync by updating annotations whenever a DTO changes
- Group public and internal endpoints separately for larger applications
- Document error responses alongside successful ones for a complete picture

### Key Takeaway

1. API documentation generates an accurate specification straight from controller code
2. springdoc exposes both a raw specification and an interactive Swagger UI page
3. Annotations like @Operation and @Schema enrich the generated detail
4. Production environments should disable or protect these endpoints deliberately

