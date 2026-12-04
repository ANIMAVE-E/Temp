# Path Rewrite

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-path-rewrite

*Path rewrite focuses on one specific filter that changes the url so the external path and the internal path can differ on purpose rather than always staying identical.*

![Request routing covered the full match filter forward flow while path rewrite focuses on one specific filter that changes the url since the external path and the internal path can differ on purpose](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181081199-256739708.png)

---

## 1. What is Path Rewrite?

A regex captures part of the incoming path.

A replacement template builds the new outgoing path.

The destination service never sees the original external path.

> 💡 **Definition**
> 
> Path rewrite is a gateway filter that uses a regex pattern to capture part of an incoming path and builds a new outgoing path from a replacement template before forwarding the request.

---

## 2. Why Path Rewrite Matters

Forcing internal services to match whatever external path clients use ties internal url structure to external api design decisions.

Rewriting the path at the gateway instead lets internal services keep their own independent url structure.

### What Path Rewrite Provides

- Freedom for internal services to keep their own url conventions
- A stable external api surface independent of internal structure
- The ability to evolve internal paths without breaking external clients
- A single centralized place to define path translation rules

---

## 3. Analogy: A Mail Forwarding Service

Picture a mail forwarding service that rewrites the delivery address where the sender writes one address on the envelope and the service quietly delivers it to a different actual address.

> 💡 **Analogy**
> 
> A mail forwarding service that rewrites the delivery address has the sender write one address on the envelope. The service quietly delivers it to a different actual address without the sender needing to know. Path rewrite translates a request's path that exact same quiet way.

![A mail forwarding service that rewrites the delivery address where the sender writes one address on the envelope and the service quietly delivers it to a different actual address](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181081776-360640645.png)

---

## 4. Core Concepts

A few core ideas define exactly how path rewrite behaves.

### 4.1 Regex Capture

A regex captures part of the incoming path.

### 4.2 Replacement Template

A replacement template builds the new outgoing path.

### 4.3 Hidden From The Destination

The destination service never sees the original external path.

![Core path rewrite ideas including a regex captures part of the incoming path a replacement template builds the new outgoing path and the destination service never sees the original external path](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181082359-923366301.png)

---

## 5. How It Works

A regex match and replacement template together transform every matching request's path.

1. A request arrives with an external facing path
2. The RewritePath filter applies its configured regex pattern
3. A captured segment is inserted into the replacement template
4. The request is forwarded using the newly rewritten path

![Request arriving with an external facing path the rewrite path filter applying its configured regex pattern a captured segment being inserted into the replacement template and the request being forwarded using the newly rewritten path](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181082958-469107959.png)

---

## 6. Architecture & Components

Path rewrite is implemented as a built in filter that any route can attach.

- The RewritePath built in filter factory
- A regex pattern with named or numbered capture groups
- A replacement template referencing those captured groups
- The route's destination uri receiving the rewritten path

| Path Strategy | Tradeoff |
|---|---|
| Forcing internal services to match whatever external path clients use | Ties internal url structure to external api design decisions |
| Rewriting the path at the gateway instead | Lets internal services keep their own independent url structure |

---

## 7. Setup & Configuration

The RewritePath filter accepts a regex and a replacement template directly in route configuration.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/api/v1/orders/** filters: - RewritePath=/api/v1/orders/(?<segment>.*), /orders/${segment}
```

This exact filter turns an external /api/v1/orders path into a simpler internal /orders path before forwarding.

---

## 8. Basic Implementation

A programmatic route definition can express the same rewrite using the RouteLocatorBuilder api.

**java**

```java
@Bean
public RouteLocator routes(RouteLocatorBuilder builder) { return builder.routes().route("orders", r -> r.path("/api/v1/orders/**").filters(f -> f.rewritePath("/api/v1/orders/(?<segment>.*)", "/orders/${segment}")).uri("lb://order-service")).build();
}
```

This exact bean produces the identical path rewrite behavior using the programmatic api instead of yaml.

---

## 9. Advanced Concepts

Choosing forced path alignment versus gateway level rewriting dramatically affects internal service independence.

### 9.1 Forced Path Alignment

Forcing internal services to match whatever external path clients use ties internal url structure to external api design decisions.

### 9.2 Gateway Level Rewriting

Rewriting the path at the gateway instead lets internal services keep their own independent url structure.

![Forcing internal services to match whatever external path clients use tying internal url structure to external api design decisions compared to rewriting the path at the gateway instead letting internal services keep their own independent url structure](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181083540-283663614.png)

---

## 10. Practical / Real-World Usage

Public clients calling versioned paths shows exactly how path rewrite decouples external and internal structure.

- Public clients call paths under /api/v1
- The gateway rewrites that prefix before forwarding internally
- Internal services keep their own simpler path structure
- A future v2 external prefix could map to the same internal paths

![Public clients calling paths under slash api slash v1 with the gateway rewriting that prefix before forwarding internally so internal services keep their own simpler path structure](../images/spring-boot-microservices-a-to-z-path-rewrite/1788181084107-909768563.png)

---

## 11. Error Handling & Troubleshooting

Most path rewrite issues trace back to an incorrect regex or a mismatched replacement template.

| Problem | Likely Cause | Fix |
|---|---|---|
| The rewritten path is missing an expected segment | The regex capture group does not align with the replacement template | Test the regex and template together against sample paths |
| A request returns not found after rewriting | The rewritten path does not match anything the destination expects | Verify the destination service's actual path structure |
| Rewrite only works for some request paths | The regex pattern does not account for all valid path shapes | Broaden or adjust the regex to cover every valid input |
| Special characters in the path break the rewrite | The regex was not designed to handle encoded or special characters | Test rewrite behavior against paths containing special characters |

> **Note**
> 
> Path rewrite only stays reliable when its regex and replacement template are tested against the full range of paths clients send.

---

## 12. Testing Performance & Security

### Testing

Verify the rewritten path exactly matches what the destination service expects for a range of representative inputs.

### Performance

Regex evaluation on every matching request adds negligible overhead compared to typical network latency.

### Security

A poorly designed regex could unintentionally allow path traversal so patterns should be validated carefully.

---

## 13. Best Practices

- Test rewrite regex and templates against real world path samples
- Keep internal path structure independent of external api versioning
- Document the mapping between external and internal paths clearly
- Validate that rewrite patterns cannot be abused for path traversal
- Prefer path rewrite over forcing internal services to mirror external paths

### Key Takeaway

1. Path rewrite translates external paths into different internal paths
2. It decouples internal service url structure from external api design
3. Regex capture groups and replacement templates drive the transformation
4. It is one of the most commonly used built in gateway filters in practice

