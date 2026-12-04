# Response Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-response-documentation

*Response documentation describes what an endpoint returns across every realistic outcome not just the happy path success case.*

![An endpoint definition documenting a success response schema possible status codes and response headers so a caller is prepared for every outcome](../images/spring-boot-microservices-a-to-z-response-documentation/1788501200028-959003451.png)

---

## 1. What is Response Documentation?

Response documentation covers every status code an endpoint can return and the schema associated with each one.

By default only the success response is inferred automatically from the method's return type.

Other outcomes such as a not found or validation error response need to be documented explicitly.

> 💡 **Definition**
> 
> Response documentation is the part of generated API documentation describing the possible outcomes of calling an endpoint. It includes the success response schema plus every other status code the endpoint can realistically return. The success case is often inferred automatically while other outcomes are documented through explicit response annotations.

---

## 2. Why Response Documentation Matters

A caller who only sees the success response documented has no idea how to handle a validation error or a missing resource.

Complete response documentation lets a caller build correct error handling before ever encountering the error in production.

### What Complete Response Documentation Enables

- Correct client side error handling built before an error ever occurs in production
- Clear expectations for every status code an endpoint can realistically return
- Fewer surprises when a client encounters an undocumented response shape
- Faster debugging when an actual response does not match what was documented

---

## 3. Analogy: The Store Receipt

A store receipt lists every item purchased along with the total and tax. A customer confirms the transaction went as expected.

> 💡 **Analogy**
> 
> A store does not hand a customer a receipt that only shows the item names with no prices or total. A complete receipt lists everything so the customer can confirm the transaction matches what they expected. Response documentation plays the same role. It shows a caller exactly what to expect back so nothing about the outcome is a surprise.

![A store receipt listing items purchased with total and tax shown letting the customer confirm the transaction](../images/spring-boot-microservices-a-to-z-response-documentation/1788501201104-975310406.png)

---

## 4. Core Concepts

A well documented endpoint describes multiple status codes not just the success case.

### 4.1 Success Response

The 200 or 201 response schema is usually inferred automatically from the controller method's return type.

### 4.2 Error And Alternate Responses

Status codes such as 404 or 400 need explicit documentation through response annotations since they cannot be inferred from a single return type alone.

![Response documentation parts covering a 200 OK schema a 404 not found schema and a 400 bad request schema giving the caller the full picture](../images/spring-boot-microservices-a-to-z-response-documentation/1788501201818-725243057.png)

---

## 5. How It Works

Success and error responses are documented through two different mechanisms that get merged into one document.

1. The controller method's return type is inspected to infer the default success response
2. An ApiResponses annotation if present documents additional status codes explicitly
3. Both sources are merged into the endpoint's full set of documented responses
4. Swagger UI renders every documented status code as its own expandable section

![A method return type inferring the default success response and an ApiResponses annotation documenting extra codes both merged into a full response set shown in the UI](../images/spring-boot-microservices-a-to-z-response-documentation/1788501202683-132722185.png)

---

## 6. Architecture & Components

Response documentation draws from the return type plus explicit response level annotations.

- The method return type providing the default success schema
- The ApiResponses and ApiResponse annotations documenting additional status codes
- A Content annotation describing the media type and schema for each response
- Reusable response schemas defined once in components and referenced across many endpoints

| Status Code | Typical Meaning |
|---|---|
| 200 or 201 | The request succeeded and returns the documented resource |
| 400 | The request failed validation with details in the response body |
| 404 | The requested resource could not be found |

---

## 7. Setup & Configuration

No special configuration is required since response documentation uses the same library already generating the rest of the document.

**xml**

```xml
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.5.0</version>
</dependency>
```

A shared error response schema can be defined once through the OpenAPI bean and referenced by many endpoints.

---

## 8. Basic Implementation

The ApiResponses annotation documents multiple outcomes for one endpoint explicitly.

**java**

```java
@ApiResponses({
    @ApiResponse(responseCode = "200", description = "Order found", content = @Content(schema = @Schema(implementation = OrderResponse.class))),
    @ApiResponse(responseCode = "404", description = "Order not found", content = @Content(schema = @Schema(implementation = ErrorResponse.class)))
})
@GetMapping("/{id}")
public OrderResponse getOrder(@PathVariable Long id) {
    return orderService.findById(id);
}
```

This single method now documents both a success schema and a matching not found error schema clearly.

---

## 9. Advanced Concepts

Large APIs benefit from reusing one shared error schema across every endpoint rather than redefining it repeatedly.

### 9.1 Shared Error Response Schema

A single ErrorResponse schema referenced by every endpoint keeps error shapes consistent and avoids duplicating the same definition dozens of times.

### 9.2 Response Headers Documentation

A Header annotation documents custom response headers such as a rate limit count that a caller might need to read.

![A shared error response schema referenced across many endpoints producing a consistent error shape everywhere](../images/spring-boot-microservices-a-to-z-response-documentation/1788501203433-349724621.png)

---

## 10. Practical / Real-World Usage

A frontend developer building order lookup handling shows response documentation preventing a fragile client.

- A frontend developer reads the documented response codes for the get order endpoint
- They see 200 404 and 400 all clearly documented with their own schemas
- They implement handling for each documented case in the client code
- The user interface never crashes on an unexpected response shape in production

![A frontend developer reading documented response codes handling 200 404 and 400 cases resulting in a UI that never crashes on an unexpected shape](../images/spring-boot-microservices-a-to-z-response-documentation/1788501204544-390836610.png)

---

## 11. Error Handling & Troubleshooting

Response documentation gaps usually mean an error path was implemented but never explicitly documented.

| Problem | Likely Cause | Fix |
|---|---|---|
| Only the success response appears in the documentation | No ApiResponses annotation documents the endpoint's error paths | Add ApiResponses entries for every realistic error status code |
| Documented response does not match the real error shape | The error schema referenced in the annotation is outdated | Update the referenced schema to match the actual GlobalExceptionHandler output |
| Response headers are missing from the documentation | No Header annotation documents the custom header being returned | Add a Header annotation describing the custom response header |
| Multiple endpoints show inconsistent error schemas | Each endpoint defines its own separate error schema instead of a shared one | Consolidate onto one shared error response schema referenced everywhere |

> **Note**
> 
> A method's return type only documents the success case automatically. Every other realistic outcome needs to be documented explicitly through response annotations.

---

## 12. Testing Performance & Security

### Testing

Verify documented response schemas match the real GlobalExceptionHandler output as part of a contract test.

### Performance

Response documentation is generated once and adds no measurable cost to actual request handling at runtime.

### Security

Avoid documenting internal stack traces or sensitive fields in error response schemas exposed to external consumers.

---

## 13. Best Practices

- Document every realistic status code an endpoint can return not just the success case
- Use one shared error response schema referenced consistently across endpoints
- Keep documented error schemas synchronized with the actual exception handler output
- Document custom response headers explicitly when a caller needs to read them
- Review response documentation alongside error handling code changes

### Key Takeaway

1. Response documentation covers every realistic outcome an endpoint can return
2. Success responses are often inferred automatically while error responses need explicit annotation
3. A shared error schema keeps documentation consistent across a large API
4. Complete response documentation lets clients build correct error handling before errors ever occur

