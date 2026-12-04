# REST APIs Between Services

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-rest-apis-between-services

*REST APIs between services focuses on designing them properly beyond the general pattern REST communication introduced since internal APIs need different design choices than public ones.*

![Rest communication introduced the general pattern with rest apis between services focusing on designing them properly since internal apis need different design choices than public ones](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170412849-778018031.png)

---

## 1. What Makes REST APIs Between Services Different?

Internal APIs optimize for consuming services not humans reading documentation.

Leaner payloads return only what the caller needs.

Internal versioning can move faster than public API versioning.

> 💡 **Definition**
> 
> REST APIs between services are internal endpoints designed specifically for consuming services rather than human clients optimizing for lean payloads and faster internal versioning.

---

## 2. Why REST APIs Between Services Matter

Treating an internal API exactly like a public facing API wastes effort on concerns that internal consumers simply do not need.

Designing internal APIs deliberately around their consuming services' actual needs improves both performance and clarity.

### What Deliberate Internal API Design Provides

- Lean payloads shaped around an actual consumer's needs
- Faster iteration since only trusted internal teams consume them
- Reduced documentation overhead compared to public APIs
- A clear separation from a service's public facing surface

---

## 3. Analogy: A Staff Only Service Corridor

Picture a staff only service corridor behind a restaurant's dining room where staff move quickly through it without decorative polish and the dining room facing customers still gets the full experience.

> 💡 **Analogy**
> 
> A staff only service corridor behind a restaurant's dining room lets staff move quickly through it without decorative polish. The dining room facing customers still gets the full experience regardless of what the corridor looks like. Internal service APIs are designed that exact same purely functional way.

![A staff only service corridor behind a restaurants dining room with staff moving quickly through it without decorative polish and the dining room facing customers still getting the full experience](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170413633-93517070.png)

---

## 4. Core Concepts

A few core ideas define exactly how internal REST APIs should be designed.

### 4.1 Optimize For Consuming Services

Internal APIs optimize for consuming services not humans reading documentation.

### 4.2 Leaner Payloads

Leaner payloads return only what the caller needs.

### 4.3 Faster Internal Versioning

Internal versioning can move faster than public API versioning.

![Core internal rest api ideas including internal apis optimize for consuming services not humans leaner payloads return only what the caller needs and internal versioning can move faster than public api versioning](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170414257-579632791.png)

---

## 5. How It Works

An internal endpoint is designed and published specifically for another service's actual needs.

1. A team designs an endpoint specifically for another service to call
2. The payload is shaped around that consumer's actual need
3. The endpoint is published internally rather than publicly
4. Only trusted services within the cluster can reach it

![Team designing an endpoint specifically for another service to call with the payload shaped around that consumers actual need the endpoint published internally rather than publicly and only trusted services within the cluster able to reach it](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170415637-89499066.png)

---

## 6. Architecture & Components

Internal service APIs sit behind the exact same network boundary service-to-service authentication enforces.

- Internal endpoint as the actual service to service API surface
- Lean DTO as the shaped payload for that specific consumer
- Network access controls restricting the endpoint to internal callers
- A separate contract from the service's public facing API where both exist

| API Audience | Tradeoff |
|---|---|
| Public facing APIs | Must stay slow changing and broadly compatible since breaking changes require careful coordinated rollouts |
| Internal service APIs instead | Can evolve faster since only trusted teams consume them |

---

## 7. Setup & Configuration

An internal endpoint can be grouped under a dedicated internal path prefix for clarity.

**java**

```java
@RestController
@RequestMapping("/internal/inventory")
public class InternalInventoryController { @GetMapping("/{productId}/availability") public AvailabilityResponse checkAvailability(@PathVariable String productId) { return inventoryService.checkAvailability(productId); }
}
```

This exact controller lives under an internal path prefix signaling it is meant for service to service consumption only.

---

## 8. Basic Implementation

A lean response DTO returns only what the calling service needs.

**java**

```java
public class AvailabilityResponse { private boolean isAvailable;
}
```

This exact DTO contains only a single boolean field rather than the full inventory record's every attribute.

---

## 9. Advanced Concepts

Choosing to design public facing versus internal service APIs dramatically affects how fast a service can iterate.

### 9.1 Public Facing APIs

Public facing APIs must stay slow changing and broadly compatible since breaking changes require careful coordinated rollouts.

### 9.2 Internal Service APIs

Internal service APIs instead can evolve faster since only trusted teams consume them.

![Public facing apis must stay slow changing and broadly compatible since breaking changes require careful coordinated rollouts compared to internal service apis instead can evolve faster since only trusted teams consume them](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170416783-26967826.png)

---

## 10. Practical / Real-World Usage

Inventory service exposing an internal stock endpoint shows exactly how lean internal design pays off.

- Inventory service exposes an internal stock endpoint
- It returns only availability rather than full inventory details
- Order service gets exactly the lean answer it needs quickly
- The internal endpoint stays entirely separate from any public facing API

![Inventory service exposing an internal stock endpoint with it returning only availability rather than full inventory details so order service gets exactly the lean answer it needs quickly](../images/spring-boot-microservices-a-to-z-rest-apis-between-services/1788170418363-606704658.png)

---

## 11. Error Handling & Troubleshooting

Most internal REST API related issues trace back to treating it identically to a public facing API.

| Problem | Likely Cause | Fix |
|---|---|---|
| An internal endpoint returns far more data than needed | The internal API reused a public facing DTO directly | Design a dedicated lean DTO specifically for the internal consumer |
| An internal endpoint is accidentally reachable from outside the cluster | No network access controls restricted internal endpoints | Enforce network policies limiting internal endpoints to trusted callers |
| Iteration on an internal endpoint feels unnecessarily slow | Public API versioning discipline was applied unnecessarily | Apply lighter weight internal versioning appropriate for trusted internal consumers |
| Confusion about which endpoints are internal versus public | No clear naming or path convention distinguishes them | Adopt a clear path prefix convention such as internal |

> **Note**
> 
> Internal service APIs still need the exact same service-to-service authentication discussed earlier in this course.

---

## 12. Testing Performance & Security

### Testing

Verify an internal endpoint returns exactly the lean payload its consuming service expects.

### Performance

Lean internal payloads reduce network overhead and improve response times for high frequency service to service calls.

### Security

Internal endpoints should never be reachable from outside the trusted cluster boundary.

---

## 13. Best Practices

- Design dedicated lean DTOs specifically for internal consumers
- Separate internal endpoints from any public facing API surface
- Adopt a clear path prefix or naming convention marking internal endpoints
- Enforce network access controls restricting internal endpoints to trusted callers
- Iterate faster on internal APIs while still honoring genuine consumer contracts

### Key Takeaway

1. Internal service REST APIs optimize for consuming services rather than human clients
2. Leaner payloads improve performance for high frequency internal calls
3. Internal versioning can evolve faster than public facing APIs
4. Internal endpoints still need network access controls and authentication

