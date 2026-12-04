# API Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-api-documentation

*API documentation describes exactly what a REST API accepts and returns so a team can integrate with it without reading the source code.*

![A REST controller scanned by a documentation tool generating a machine readable spec served as an interactive documentation page](../images/spring-boot-microservices-a-to-z-api-documentation/1788500459889-333237212.png)

---

## 1. What is API Documentation?

API documentation is a structured description of an API's endpoints request shapes response shapes and error behavior.

In a Spring Boot application it is most commonly generated automatically from controller code rather than written by hand.

Good documentation lets a consumer integrate correctly without ever opening the service's source repository.

> 💡 **Definition**
> 
> API documentation is a description of an API's available endpoints their inputs their outputs and their error responses. It can be written manually or generated automatically from code annotations. Generated documentation stays current with the code because it is produced from the same source rather than a separate document.

---

## 2. Why API Documentation Matters

A microservices architecture means many teams integrate with services they did not build and cannot easily browse.

Without clear documentation every integration question turns into a Slack message or a meeting instead of a quick lookup.

### What Good API Documentation Enables

- Independent integration by other teams without reading the service's source code
- A shared source of truth for exactly what an endpoint accepts and returns
- Faster onboarding for new engineers joining a team that owns an existing API
- Automated client code generation directly from the documented contract

---

## 3. Analogy: The Restaurant Menu

A restaurant menu describes each dish clearly. A customer orders with confidence without needing to ask the kitchen how every dish is made.

> 💡 **Analogy**
> 
> A diner does not need to interview the chef before ordering. A printed menu describes each dish its ingredients and its price clearly enough to order with confidence. API documentation plays the same role for a service. A consuming team reads the documentation and integrates confidently without interrogating the service's engineers.

![A restaurant menu describing each dish letting a customer order with confidence](../images/spring-boot-microservices-a-to-z-api-documentation/1788500460910-958402374.png)

---

## 4. Core Concepts

Documentation can be written by hand or generated directly from the running application's code.

### 4.1 Hand Written Documentation

Manually maintained documents describe the API separately from the code and require discipline to keep updated as the code changes.

### 4.2 Generated Documentation

Tooling that reads controller annotations and types produces documentation automatically so it reflects the actual deployed behavior.

![A documentation approach split between hand written docs that risk drifting out of sync and generated docs that stay current with the code](../images/spring-boot-microservices-a-to-z-api-documentation/1788500461695-78333939.png)

---

## 5. How It Works

Generated API documentation follows a consistent pipeline from source code to an interactive page.

1. The application starts and a documentation tool scans every controller class
2. Annotations parameter types and return types are read from each endpoint
3. A specification document describing every endpoint is built in memory
4. An interactive UI page is served at a fixed path letting the team explore and try endpoints

![Application startup scanning controller classes reading annotations building a spec document and serving an interactive UI page for exploration](../images/spring-boot-microservices-a-to-z-api-documentation/1788500462392-304739199.png)

---

## 6. Architecture & Components

A documentation pipeline sits alongside the application's normal request handling without changing it.

- A scanning library that inspects controller classes at startup or on demand
- Annotations on endpoints and models providing extra descriptive metadata
- A generated specification document in a standard machine readable format
- An interactive UI rendering that specification for humans to browse and test

| Approach | Sync With Code |
|---|---|
| Hand written documents | Requires manual updates and can drift |
| Code generated documentation | Regenerates automatically from live endpoints |

---

## 7. Setup & Configuration

A documentation generation library is typically added as a single dependency with minimal required configuration.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

Basic metadata such as the API title and version is commonly set through a small configuration bean or properties.

**yaml**

```yaml
springdoc:
  api-docs:
    path: /v3/api-docs
  swagger-ui:
    path: /swagger-ui.html
```

---

## 8. Basic Implementation

A plain REST controller needs no special annotations to appear in generated documentation at all.

**java**

```java
@RestController
@RequestMapping("/orders")
public class OrderController {

    @GetMapping("/{id}")
    public OrderResponse getOrder(@PathVariable Long id) {
        return orderService.findById(id);
    }
}
```

This endpoint alone is enough for the documentation tool to infer its path parameters and response type automatically.

---

## 9. Advanced Concepts

Generated documentation can also feed automated tooling beyond a human readable page.

### 9.1 Client Code Generation

A downloaded specification file can be fed into a code generator producing a fully typed client library in another language automatically.

### 9.2 Contract Testing

The same specification can back contract tests that verify a service's actual behavior never silently diverges from what is documented.

![An external team downloading a spec file and feeding it into a code generator producing a typed API client](../images/spring-boot-microservices-a-to-z-api-documentation/1788500463046-37819901.png)

---

## 10. Practical / Real-World Usage

An order service's documentation page shows two different teams integrating independently without direct coordination.

- The order service exposes an interactive documentation page automatically
- A frontend team explores available endpoints and builds their integration
- A partner team downloads the specification and generates their own client
- Both teams ship their features faster with no direct back and forth needed

![An order service API documentation page used independently by a frontend team and a partner team both shipping features faster](../images/spring-boot-microservices-a-to-z-api-documentation/1788500463793-666814795.png)

---

## 11. Error Handling & Troubleshooting

Documentation problems usually mean either missing endpoints or a stale specification.

| Problem | Likely Cause | Fix |
|---|---|---|
| An endpoint never appears in the documentation | The controller class is outside the package the scanner is configured to inspect | Verify the scanning package configuration covers the controller's package |
| Documentation shows an outdated response shape | A cached documentation page was not regenerated after a deployment | Confirm the documentation is generated at runtime rather than served from a stale cache |
| Consumers integrate incorrectly despite reading the docs | Endpoints lack descriptive metadata explaining intent beyond raw types | Add clear descriptions and examples on endpoints and models |
| Documentation page fails to load | The documentation dependency version conflicts with the Spring Boot version in use | Align the documentation library version with the current Spring Boot version |

> **Note**
> 
> Generated documentation reflects exactly what the code does not what the code was intended to do. A misnamed field or missing description in code shows up identically in the documentation.

---

## 12. Testing Performance & Security

### Testing

Verify the generated specification includes every expected endpoint as part of a build pipeline check.

### Performance

Specification generation typically runs once at startup or on first request so it adds negligible ongoing runtime cost.

### Security

Disable the interactive documentation UI in production or protect it behind authentication since it can reveal internal API structure.

---

## 13. Best Practices

- Prefer generated documentation over hand written documents to avoid drift
- Add clear descriptions and examples rather than relying on bare type names alone
- Restrict access to the documentation UI in production environments
- Version the specification alongside the API itself
- Treat missing or incorrect documentation as a defect equivalent to a code bug

### Key Takeaway

1. API documentation describes an API's endpoints inputs outputs and errors for consumers
2. Generated documentation stays current with code far better than hand written documents
3. A specification document can also drive client generation and contract testing
4. Production documentation access should be restricted since it exposes internal API structure

