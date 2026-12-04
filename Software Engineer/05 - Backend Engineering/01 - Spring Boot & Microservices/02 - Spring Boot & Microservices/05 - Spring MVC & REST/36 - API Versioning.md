# API Versioning

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-api-versioning

*API Versioning is how you evolve a REST API over time without breaking the clients that already depend on it. Old and new behavior can coexist safely.*

![API Versioning branching into URI versioning header versioning and content negotiation](../images/spring-boot-microservices-a-to-z-api-versioning/1787222062896-124223747.png)

---

## 1. What is API Versioning?

API Versioning is the practice of giving different versions of the same API endpoint distinct identifiers. A change in behavior then does not silently break clients still expecting the old behavior.

Once an API is public changing an existing endpoint's request or response shape can break every client using it. Versioning gives you a safe path to introduce breaking changes.

Several common strategies exist for expressing a version. Each has its own tradeoffs and is covered individually in later topics such as URI Versioning and Header Versioning.

> 💡 **Definition**
> 
> API Versioning is a strategy for running multiple compatible or incompatible versions of an endpoint side by side. Existing clients keep working while new clients get new behavior.

---

## 2. Why API Versioning Matters

Without versioning every API change is either backward compatible by careful discipline or it breaks something for someone often without warning.

### What API Versioning gives you

- A safe way to introduce breaking changes without breaking existing clients
- Time for consumers to migrate at their own pace
- Clear communication about what has changed and when
- The ability to run old and new logic side by side during migration
- A documented history of how the API contract has evolved

---

## 3. Analogy: App Store Releases

Think of API versions like app releases in an app store. Some users keep an older app version installed and working fine while new users download the latest version. Both run at the same time.

> 💡 **Analogy**
> 
> Just as an old app version keeps working after a new one ships an old API version keeps working after a new one is released until it is formally retired.

![API versioning analogy as app store releases running v1 and v2 side by side](../images/spring-boot-microservices-a-to-z-api-versioning/1787222063531-96933908.png)

---

## 4. Core Concepts

A handful of ideas shape how a team approaches API versioning in practice.

- Backward compatibility means keeping existing behavior unchanged where possible
- Breaking changes are modifications that require a new version to introduce
- Deprecation policy is a clear timeline for retiring an old version
- Semantic communication makes it obvious what changed between versions

![Core versioning concepts backward compatibility breaking changes deprecation policy](../images/spring-boot-microservices-a-to-z-api-versioning/1787222064148-487555681.png)

---

## 5. How It Works

A client indicates which version of an endpoint it wants through the URL path an HTTP header or the Accept header's media type.

Spring MVC's routing then dispatches the request to the controller method registered for that specific version. Each version's logic stays isolated from the others.

![Client specifies a version and the router dispatches to the correct controller](../images/spring-boot-microservices-a-to-z-api-versioning/1787222064847-32949617.png)

---

## 6. Architecture & Components

Versioned APIs are usually organized so each version's controllers and sometimes DTOs live in clearly separated packages or classes.

- Version specific controllers with one set per supported version
- Version specific DTOs used when the shape differs between versions
- Shared service layer reused across versions wherever logic has not changed
- A router or dispatcher that maps incoming requests to the right version

![Same base path routing to a V1 controller and a V2 controller](../images/spring-boot-microservices-a-to-z-api-versioning/1787222065480-799448576.png)

---

## 7. Setup & Configuration

No special dependency is required for basic versioning since it is built using standard Spring MVC mapping annotations.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

URI versioning is the simplest way to get started. It embeds the version directly in the path.

**java**

```java
@RestController
@RequestMapping("/api/v1/orders")
public class OrderControllerV1 { @GetMapping("/{id}") public OrderV1DTO getOrder(@PathVariable Long id) { return orderService.findV1(id); }
} @RestController
@RequestMapping("/api/v2/orders")
public class OrderControllerV2 { @GetMapping("/{id}") public OrderV2DTO getOrder(@PathVariable Long id) { return orderService.findV2(id); }
}
```

---

## 9. Advanced Concepts

Beyond URI versioning teams use header versioning through a custom header or content negotiation through the Accept header's media type. Each approach keeps the URL itself unchanged across versions.

Some teams avoid duplicating whole controllers by branching logic inside a single controller based on the requested version. This trades duplication for conditional complexity though.

---

## 10. Practical / Real-World Usage

A common real world scenario is changing a response shape. For example a single address field can split into structured street city and postal code fields released as /api/v2/orders while /api/v1/orders keeps the old shape.

![api v1 orders keeping the old response shape alongside api v2 orders with a new shape](../images/spring-boot-microservices-a-to-z-api-versioning/1787222066097-719319044.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Old clients break after a change | A breaking change shipped without a new version | Introduce a new version instead of altering the existing one |
| Duplicate code across versions grows fast | Every version fully reimplements shared logic | Share the service layer, only fork the DTO and controller |
| Clients unsure which version to call | No clear documentation of version differences | Document each version and its deprecation timeline clearly |
| Old version never gets retired | No deprecation policy or sunset date defined | Set and communicate a clear deprecation timeline upfront |

> **Note**
> 
> Version only what needs to change. Reusing the service layer across versions keeps the maintenance burden from growing with every new version.

---

## 12. Testing, Performance & Security

### Testing

Maintain a test suite per supported version since each version's contract needs its own verification even when they share underlying service logic.

### Performance

Running multiple versions adds some maintenance overhead but no runtime performance cost. Each request is routed to exactly one version's code path.

### Security

Old versions can accumulate unpatched vulnerabilities if left unmaintained. A clear deprecation and retirement policy is a security practice and not just a convenience.

---

## 13. Best Practices

- Version only when a change is backward incompatible
- Share the service layer across versions wherever behavior has not changed
- Document every version's differences and its deprecation timeline
- Give clients ample notice and time before retiring an old version
- Pick one versioning strategy and apply it consistently across the API

### Key Takeaway

1. API Versioning lets an API evolve without breaking existing clients
2. URI header and content negotiation are the three common strategies
3. Only the parts that changed need to be duplicated per version
4. A clear deprecation policy is essential to retiring old versions safely

