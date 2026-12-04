# URI Versioning

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-uri-versioning

*URI Versioning embeds the API version directly in the URL path. It is the simplest and most widely used way to run multiple versions of an endpoint side by side.*

![URI Versioning showing api v1 path and api v2 path](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222396306-696923600.png)

---

## 1. What is URI Versioning?

URI Versioning is an API versioning strategy where the version number appears as a segment in the URL path. This is most commonly right after the API's base path such as /api/v1/orders or /api/v2/orders.

Each version's path maps to its own controller or set of controllers. This means v1 and v2 requests are routed to entirely separate handler code from the moment they arrive.

It is the most common versioning strategy in practice because it is immediately visible easy to test in a browser and simple to implement with standard Spring MVC mappings.

> 💡 **Definition**
> 
> URI Versioning identifies an API version through a segment in the URL path itself routing each version to distinct controller logic based on that path.

---

## 2. Why URI Versioning Matters

URI Versioning is often the first strategy teams reach for because it requires no special client configuration just a different URL.

### What URI Versioning gives you

- Immediate visibility of which version a request is targeting
- Easy manual testing since the version is right there in the browser URL
- Simple routing using standard Spring MVC RequestMapping paths
- Independent caching since different versions have different cache keys
- No reliance on clients correctly setting custom headers

---

## 3. Analogy: A Building With Wings

Think of URI Versioning like a building with separate wings added over time. The original wing stays open and functional while a new wing is built alongside it. Each has its own clearly marked entrance.

> 💡 **Analogy**
> 
> Visitors simply walk to the entrance marked for the wing they need just like a client calls the URL path marked for the API version it needs.

![URI versioning analogy as a building with a v1 wing still open and a v2 wing newly built](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222397018-625427061.png)

---

## 4. Core Concepts

URI Versioning has clear strengths and one well known tradeoff worth understanding upfront.

- Simple to implement using ordinary RequestMapping path prefixes
- Visible and cacheable since the URL itself changes per version
- Pollutes the URL since the version becomes part of every resource path
- Considered by REST purists to conflate identity with representation

![URI versioning tradeoffs simple to implement visible and cacheable pollutes the URL](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222397793-881014938.png)

---

## 5. How It Works

When a request arrives Spring MVC matches its path against every registered RequestMapping including the version prefix. It picks the single controller whose mapping matches.

Because each version's controller has a distinct base path there is no ambiguity. A request to /api/v1/orders can never match a controller mapped to /api/v2/orders.

![Request path matched and routed to the version specific controller](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222398490-991431205.png)

---

## 6. Architecture & Components

Most Spring Boot projects using URI Versioning organize controllers into version specific packages. This keeps each version's code easy to locate and eventually remove.

- A base path segment per version such as /api/v1 and /api/v2
- One controller class per version for each resource
- Version specific DTOs when the response shape differs
- A shared service layer reused across versions wherever logic has not changed

---

## 7. Setup & Configuration

No extra dependency is needed. URI Versioning is built entirely on standard Spring MVC request mapping.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Each version gets its own controller with a version specific base path.

**java**

```java
@RestController
@RequestMapping("/api/v1/products")
public class ProductControllerV1 { @GetMapping("/{id}") public ProductV1DTO getProduct(@PathVariable Long id) { return productService.findV1(id); }
} @RestController
@RequestMapping("/api/v2/products")
public class ProductControllerV2 { @GetMapping("/{id}") public ProductV2DTO getProduct(@PathVariable Long id) { return productService.findV2(id); }
}
```

---

## 9. Advanced Concepts

Some teams use a path variable for the version instead of separate controllers matching a pattern like /api/{version}/orders and branching internally. This reduces class duplication but adds conditional logic inside a single controller.

Separate controllers per version tend to age better for larger APIs since each version's code stays isolated. Each can be deleted cleanly once retired without touching the logic of other versions.

![Separate controllers per version compared to a single controller with a path variable version](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222399202-275931281.png)

---

## 10. Practical / Real-World Usage

A common real world case is reshaping a response. For example a flat price field in v1 might move to a nested price object with currency and amount in v2 each served from its own versioned path.

![api v1 products with a flat price field alongside api v2 products with a nested price shape](../images/spring-boot-microservices-a-to-z-uri-versioning/1787222400097-456963993.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| 404 on a version that should exist | Controller base path typo or missing RequestMapping prefix | Double check the version prefix matches exactly across controller and client |
| Both versions returning identical data | Service layer changes accidentally shared between versions | Confirm which service method each version controller calls |
| URL sprawl across many resources | Every resource path repeats the version prefix manually | Centralize the base path per version in one place if it grows unwieldy |
| Clients hardcode version in many places | No abstraction over the versioned base URL on the client side | Encourage clients to configure the base URL once, not per call |

> **Note**
> 
> URI Versioning is simple but resist the urge to version an endpoint that has not had a breaking change. Unnecessary versions add maintenance cost for no benefit.

---

## 12. Testing, Performance & Security

### Testing

Write integration tests against each version's actual path. Confirm v1 and v2 endpoints independently return their expected response shapes.

### Performance

URI Versioning has no runtime performance cost beyond normal path matching. It also plays well with HTTP caching since each version has a distinct cacheable URL.

### Security

Apply the same authentication and authorization rules consistently across all versions. It is easy to forget to secure an older version the same way as the newest one.

---

## 13. Best Practices

- Only introduce a new version for breaking changes
- Keep version specific code isolated so it can be removed cleanly later
- Reuse the service layer across versions wherever behavior is unchanged
- Document the differences between versions clearly for API consumers
- Apply consistent security rules across every supported version

### Key Takeaway

1. URI Versioning puts the version directly in the URL path
2. It is simple visible and cache friendly the most common strategy
3. Separate controllers per version keep code isolated and easy to retire
4. Version only what has broken and not every minor change

