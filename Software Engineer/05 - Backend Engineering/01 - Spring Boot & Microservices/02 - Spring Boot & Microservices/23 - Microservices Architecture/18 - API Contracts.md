# API Contracts

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-api-contracts

*API contracts go deeper into versioning and automated verification beyond the general concept service contracts introduced since contract tests catch breakage before it reaches production.*

![Service contracts introduced the general concept with api contracts going deeper into versioning and automated verification since contract tests catch breakage before it reaches production](../images/spring-boot-microservices-a-to-z-api-contracts/1788163571980-185829015.png)

---

## 1. What are API Contracts?

An API contract's OpenAPI specification describes endpoints and schemas precisely.

Versioned paths or headers handle breaking changes explicitly.

Consumer driven contract tests verify real expectations rather than assumptions.

> 💡 **Definition**
> 
> An API contract is a precisely specified interface typically expressed through OpenAPI and verified through consumer driven contract tests ensuring changes never silently break existing consumers.

---

## 2. Why API Contracts Matter

Service contracts's documentation alone does not automatically catch a breaking change before deployment.

API contracts's automated verification catches those breaking changes in CI before they ever reach production.

### What API Contracts Provide

- Precise machine readable API specification
- Automated verification through contract tests
- Explicit versioning strategies for breaking changes
- Confidence before deploying independent services

---

## 3. Analogy: A Building Code Inspector

Picture a building code inspector verifying construction matches the plan where inspection happens before the building opens to their public and problems caught early cost far less than problems caught late.

> 💡 **Analogy**
> 
> A building code inspector verifying construction matches the plan has inspection happen before the building opens to their public. Problems caught early cost far less than problems caught late once tenants have already moved in. API contract testing catches problems the exact same early way.

![A building code inspector verifying construction matches the plan with inspection happening before the building opens to their public and problems caught early costing far less than problems caught late](../images/spring-boot-microservices-a-to-z-api-contracts/1788163572591-594966217.png)

---

## 4. Core Concepts

A few core ideas define exactly how API contracts behave.

### 4.1 OpenAPI Specification

An OpenAPI specification describes endpoints and schemas precisely.

### 4.2 Versioned Paths Or Headers

Versioned paths or headers handle breaking changes explicitly.

### 4.3 Consumer Driven Contract Tests

Consumer driven contract tests verify real expectations rather than assumptions.

![Core api contract ideas including open api specification describes endpoints and schemas precisely versioned paths or headers handle breaking changes explicitly and consumer driven contract tests verify real expectations](../images/spring-boot-microservices-a-to-z-api-contracts/1788163573177-380108218.png)

---

## 5. How It Works

A consumer driven contract blocks the provider from shipping a breaking change accidentally.

1. A consumer team writes a contract describing its expectations
2. That contract is shared with the providing service's pipeline
3. The provider's build runs the contract against its real implementation
4. A failing contract blocks the provider from deploying a breaking change

![Consumer team writing a contract describing its expectations with that contract shared with the providing services pipeline providers build running the contract against its real implementation and a failing contract blocking the provider from deploying a breaking change](../images/spring-boot-microservices-a-to-z-api-contracts/1788163573811-787733220.png)

---

## 6. Architecture & Components

API contracts introduce concrete tooling beyond documentation alone.

- OpenAPI specification as the machine readable description
- Pact or similar contract testing framework as the verification tool
- Version strategy such as URI or header versioning
- CI pipeline integration enforcing contract verification before deploy

| Versioning Strategy | Tradeoff |
|---|---|
| URI versioning | Puts the version directly in the path being simple and visible but clutter across many versions |
| Header versioning instead | Keeps URLs clean but less discoverable at a glance |

---

## 7. Setup & Configuration

A springdoc dependency generates an OpenAPI specification automatically from controller annotations.

**yaml**

```yaml
springdoc: api-docs: path: /v3/api-docs swagger-ui: path: /swagger-ui.html enabled: true
```

This exact configuration exposes both a machine readable API spec and a browsable UI for humans.

---

## 8. Basic Implementation

A URI version is expressed directly in the mapping path.

**java**

```java
@RestController
@RequestMapping("/v1/inventory")
public class InventoryController { @GetMapping("/{productId}") public InventoryResponse getInventory(@PathVariable String productId) { return inventoryService.getInventory(productId); }
}
```

This exact controller exposes its endpoint under an explicit v1 version prefix giving room for a future v2 without breaking existing consumers.

---

## 9. Advanced Concepts

Choosing URI versioning versus header versioning depends on how discoverable a version needs to be.

### 9.1 URI Versioning

URI versioning puts the version directly in the path being simple and visible but clutter across many versions.

### 9.2 Header Versioning

Header versioning instead keeps URLs clean but less discoverable at a glance.

![Uri versioning putting the version directly in the path being simple and visible but clutter across many versions compared to header versioning instead keeping urls clean but less discoverable at a glance](../images/spring-boot-microservices-a-to-z-api-contracts/1788163574884-717696443.png)

---

## 10. Practical / Real-World Usage

Order service writing a Pact contract for inventory shows exactly how automated verification protects a system.

- Order service writes a Pact contract for inventory
- Inventory service's pipeline verifies that contract on every build
- A breaking change is caught in CI before it ever ships
- No manual coordination between teams was needed to catch it

![Order service writing a pact contract for inventory with inventory services pipeline verifying that contract on every build so a breaking change is caught in ci before it ever ships](../images/spring-boot-microservices-a-to-z-api-contracts/1788163575650-797828757.png)

---

## 11. Error Handling & Troubleshooting

Most API contract related issues trace back to a missing automated verification step.

| Problem | Likely Cause | Fix |
|---|---|---|
| A breaking change ships without anyone noticing | No contract test running in the provider's pipeline | Add consumer driven contract tests to the CI pipeline |
| Consumers disagree about what a service returns | No published OpenAPI specification exists | Publish an OpenAPI specification as the authoritative source |
| Version proliferation becomes unmanageable | Too many URI versioned endpoints accumulated over time | Deprecate and remove old versions on a clear timeline |
| Contract tests pass locally but fail in CI | Environment mismatches between local and pipeline runs | Standardize the contract testing environment across local and CI |

> **Note**
> 
> A contract without automated verification is only documentation it offers no real protection against breaking changes.

---

## 12. Testing Performance & Security

### Testing

Verify consumer driven contract tests fail when a provider introduces a genuine breaking change.

### Performance

Contract testing adds pipeline execution time but prevents far costlier production incidents.

### Security

A published API contract should never expose internal implementation details that carry security implications.

---

## 13. Best Practices

- Publish an OpenAPI specification for every public service API
- Adopt consumer driven contract testing to catch breaking changes automatically
- Choose a versioning strategy deliberately and apply it consistently
- Deprecate old API versions on a clear published timeline
- Integrate contract verification directly into every provider's CI pipeline

### Key Takeaway

1. API contracts go deeper than service contracts with precise machine readable specification
2. Consumer driven contract tests verify real expectations automatically
3. Explicit versioning strategies handle breaking changes safely
4. Automated verification is what protects against silent breakage

