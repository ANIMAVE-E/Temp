# Header Versioning

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-header-versioning

*Header Versioning identifies which API version a client wants through a custom HTTP header instead of the URL. This keeps the resource path itself version free.*

![Header versioning using an X-API-Version header to route the same URL](../images/spring-boot-microservices-a-to-z-header-versioning/1787222192866-284719820.png)

---

## 1. What is Header Versioning?

Header Versioning is an API versioning strategy where the client sends a custom HTTP header commonly something like X-API-Version. The server routes the request based on that header's value rather than the URL path.

The URL for a resource stays identical across versions. Only the header changes which keeps the resource identity conceptually stable while its representation can still evolve.

Spring MVC supports this natively through the headers attribute on request mapping annotations. It matches a request to a handler based on header presence or value.

> 💡 **Definition**
> 
> Header Versioning identifies an API version through a custom HTTP header value leaving the URL path unchanged across versions.

---

## 2. Why Header Versioning Matters

Some teams consider embedding a version in the URL to be a violation of REST principles. A URL is supposed to identify a resource and not a representation format.

### What Header Versioning gives you

- Clean version free URLs that identify resources consistently
- A clear separation between resource identity and requested representation
- The ability to change versions without altering bookmarked or cached URLs
- Flexibility to default to a version when the header is absent
- Alignment with REST purist views on what a URL should represent

---

## 3. Analogy: The Passport Stamp

Think of Header Versioning like a passport with visa stamps. The passport itself the document identity stays the same. The visa stamp inside determines exactly how it is handled at the border though.

> 💡 **Analogy**
> 
> The passport is the URL always the same. The visa stamp is the header deciding which handling rules apply this time.

![Header versioning analogy as a passport with a visa stamp deciding handling](../images/spring-boot-microservices-a-to-z-header-versioning/1787222193531-536771423.png)

---

## 4. Core Concepts

Header Versioning trades some convenience for cleaner URLs. This is worth understanding before choosing it.

- Clean URLs since no version segment appears in the path
- Not visible in the browser address bar unlike URI versioning
- Harder to test manually since curl or a header tool is required
- Requires client discipline to always send the correct header

![Header versioning tradeoffs clean URLs not visible in browser harder to test manually](../images/spring-boot-microservices-a-to-z-header-versioning/1787222194165-500440628.png)

---

## 5. How It Works

A client sends a request to a fixed URL along with a custom header carrying the desired version value.

Spring MVC's request mapping matches that header against the headers attribute declared on candidate handler methods. It then dispatches the request to the method whose header condition matches.

![Incoming request header matched through RequestMapping headers and routed to the matching method](../images/spring-boot-microservices-a-to-z-header-versioning/1787222194879-305654082.png)

---

## 6. Architecture & Components

Two flavors of header based versioning are common. A custom header can carry just the version number or the standard Accept header can carry a versioned media type.

- Custom header approach such as X-API-Version is simple and explicit
- Accept header approach embeds version in a custom media type
- Handler methods declared with matching headers or produces conditions
- A default version applied when the header is missing if desired

![Custom header approach compared with Accept header approach for versioning](../images/spring-boot-microservices-a-to-z-header-versioning/1787222195497-714686331.png)

---

## 7. Setup & Configuration

No extra dependency is needed. Header based routing is built into Spring MVC's request mapping mechanism.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

---

## 8. Basic Implementation

Two handler methods on the same path distinguished only by the required header value.

**java**

```java
@RestController
@RequestMapping("/api/orders")
public class OrderController { @GetMapping(headers = "X-API-Version=1") public OrderV1DTO getOrderV1(@RequestParam Long id) { return orderService.findV1(id); } @GetMapping(headers = "X-API-Version=2") public OrderV2DTO getOrderV2(@RequestParam Long id) { return orderService.findV2(id); }
}
```

---

## 9. Advanced Concepts

A custom interceptor or argument resolver can centralize version detection logic. This avoids repeated headers attributes scattered across many controller methods.

Combining Header Versioning with a default value strategy keeps the API usable for clients that have not yet adopted explicit versioning. A missing header can simply be treated as the latest stable version.

---

## 10. Practical / Real-World Usage

A real world use is an orders endpoint kept at one stable URL /api/orders. The X-API-Version header determines whether the older or newer response handler runs.

![api orders with X-API-Version 2 header invoking the v2 handler](../images/spring-boot-microservices-a-to-z-header-versioning/1787222196217-308325137.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| 404 even though the endpoint exists | No handler matches the sent header value | Verify the header name and value exactly match a declared mapping |
| Client forgets to send the header | No default version configured for missing headers | Add a fallback handler or default version behavior |
| Hard to reproduce in a browser | Browsers cannot easily set custom headers | Use a tool like curl or Postman for manual testing |
| Two handlers seem to conflict | Overlapping header conditions on the same path | Make header conditions mutually exclusive and specific |

> **Note**
> 
> Document the exact header name and expected values clearly. Header versioning is invisible in the URL and easy for API consumers to miss otherwise.

---

## 12. Testing, Performance & Security

### Testing

Integration tests must explicitly set the version header for each version being tested. The URL alone no longer distinguishes them.

### Performance

Header based routing has negligible overhead compared to path based routing. Both are resolved during Spring MVC's normal request matching.

### Security

Validate the header value defensively. An unexpected or malformed version value should return a clear error rather than silently falling through to an unintended handler.

---

## 13. Best Practices

- Pick one consistent header name across the entire API
- Document the header and its accepted values clearly for consumers
- Define sensible default behavior when the header is missing
- Keep header conditions on handler methods specific and non overlapping
- Prefer URI versioning if manual browser testing is a priority for the team

### Key Takeaway

1. Header Versioning keeps URLs clean by moving the version into a header
2. Spring MVC routes requests using the headers attribute on mappings
3. It suits teams valuing strict REST URL semantics over easy browser testing
4. Clear documentation matters more here since the version is not visible in the URL

