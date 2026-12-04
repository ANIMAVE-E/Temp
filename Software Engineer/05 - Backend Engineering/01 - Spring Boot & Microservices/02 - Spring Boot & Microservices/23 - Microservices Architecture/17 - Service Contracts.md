# Service Contracts

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-service-contracts

*Service contracts define exactly what services agree to exchange since the contract matters regardless of which communication style inter-service communication chose.*

![Inter service communication chose how services talk with service contracts defining exactly what they agree to exchange since the contract matters regardless of rest or messaging style](../images/spring-boot-microservices-a-to-z-service-contracts/1788163431741-628713613.png)

---

## 1. What are Service Contracts?

A service contract defines the exact shape of requests and responses.

It acts as the stable boundary between independent services.

It must evolve carefully to avoid breaking consumers.

> 💡 **Definition**
> 
> A service contract is the explicitly defined shape of requests and responses that acts as the stable boundary independent services rely on to communicate correctly.

---

## 2. Why Service Contracts Matter

Without a clear contract consumers are forced to guess at a service's actual behavior by reading its responses.

A well defined contract lets the owning service change its internals freely as long as the contract itself stays stable.

### What Service Contracts Provide

- A stable interface decoupled from internal implementation
- Clear expectations for both producer and consumer
- A reviewable artifact before any breaking change ships
- The foundation for the API contracts and DTOs topics covered next

---

## 3. Analogy: A Signed Agreement Between Business Partners

Picture a signed agreement between two business partners where both sides know exactly what to expect from each other and changes to the agreement require both parties to agree.

> 💡 **Analogy**
> 
> A signed agreement between two business partners means both sides know exactly what to expect from each other. Changes to the agreement require both parties to agree rather than one side changing terms silently. A service contract protects service integrations the exact same way.

![A signed agreement between two business partners with both sides knowing exactly what to expect from each other and changes to the agreement requiring both parties to agree](../images/spring-boot-microservices-a-to-z-service-contracts/1788163432785-919476962.png)

---

## 4. Core Concepts

A few core ideas define exactly how service contracts behave.

### 4.1 Defines The Exact Shape

A service contract defines the exact shape of requests and responses.

### 4.2 Acts As A Stable Boundary

It acts as the stable boundary between independent services.

### 4.3 Must Evolve Carefully

It must evolve carefully to avoid breaking consumers relying on it.

![Core service contract ideas including defines the exact shape of requests and responses acts as the stable boundary between independent services and must evolve carefully to avoid breaking consumers](../images/spring-boot-microservices-a-to-z-service-contracts/1788163433714-496709848.png)

---

## 5. How It Works

A published contract lets an owning service change internals freely without disrupting consumers.

1. A team defines a request and response shape for an operation
2. That shape is published as the service's official contract
3. Consumers build against that contract rather than internals
4. The owning service can change its internals freely

![Team defining a request and response shape for an operation with that shape published as the services official contract consumers building against that contract rather than internals and the owning service able to change its internals freely](../images/spring-boot-microservices-a-to-z-service-contracts/1788163434376-174763885.png)

---

## 6. Architecture & Components

A service contract is expressed through concrete artifacts depending on the communication style chosen.

- OpenAPI specification for REST contracts
- Message schema for messaging contracts
- DTOs as the concrete shape in code
- Version numbers signaling compatibility across a contract's evolution

| Contract Approach | Tradeoff |
|---|---|
| Implicit contracts | Only discovered by reading responses being fragile and easy to break without anyone noticing |
| Explicit documented contracts instead | Reviewable and versioned before any breaking change ships |

---

## 7. Setup & Configuration

A REST contract is often expressed through an OpenAPI specification generated from controller annotations.

**yaml**

```yaml
springdoc: api-docs: path: /v3/api-docs swagger-ui: path: /swagger-ui.html
```

This exact configuration exposes an OpenAPI specification documenting the service's actual contract automatically.

---

## 8. Basic Implementation

A stable DTO class represents the contract's concrete shape in code.

**java**

```java
public class InventoryResponse { private String productId; private boolean isAvailable;
}
```

This exact DTO defines the exact contract that consumers can rely on for this specific operation.

---

## 9. Advanced Concepts

Choosing implicit versus explicit contracts dramatically affects how safely a service can evolve.

### 9.1 Implicit Contracts

Implicit contracts are only discovered by reading responses being fragile and easy to break without anyone noticing.

### 9.2 Explicit Documented Contracts

Explicit documented contracts instead are reviewable and versioned before any breaking change ships.

![Implicit contracts being only discovered by reading responses being fragile and easy to break without anyone noticing compared to explicit documented contracts instead being reviewable and versioned before any breaking change ships](../images/spring-boot-microservices-a-to-z-service-contracts/1788163435074-474599501.png)

---

## 10. Practical / Real-World Usage

Inventory service publishing an OpenAPI contract shows exactly why explicit contracts matter at scale.

- Inventory service publishes an OpenAPI contract
- Other teams generate clients directly from that contract
- No team ever guesses at inventory service's response shape
- Contract changes are reviewed before they ever reach production

![Inventory service publishing an openapi contract with other teams generating clients directly from that contract so no team ever guesses at inventory services response shape](../images/spring-boot-microservices-a-to-z-service-contracts/1788163436185-406361609.png)

---

## 11. Error Handling & Troubleshooting

Most service contract related issues trace back to a contract that was never documented explicitly.

| Problem | Likely Cause | Fix |
|---|---|---|
| A consumer breaks after an unrelated internal change | The consumer was built against undocumented implementation details | Publish an explicit contract and require consumers build only against it |
| Teams constantly ask each other how an API behaves | No documented contract exists for that service | Publish an OpenAPI specification or equivalent documentation |
| A breaking change ships unnoticed | No contract review process exists before deployment | Add automated contract compatibility checks to the pipeline |
| Different teams implement inconsistent DTOs for the same concept | No shared contract definition was agreed upon | Establish and share a single authoritative contract definition |

> **Note**
> 
> A service contract that only exists implicitly inside response payloads offers no real protection against accidental breaking changes.

---

## 12. Testing Performance & Security

### Testing

Verify actual responses continue to match the published contract through automated contract testing.

### Performance

A stable contract introduces no runtime overhead itself it is purely a design and documentation discipline.

### Security

A contract should never expose more fields than a consumer needs avoiding unnecessary data exposure.

---

## 13. Best Practices

- Publish explicit documented contracts for every service's public operations
- Version contracts deliberately following schema evolution principles
- Add automated contract testing to catch breaking changes early
- Never expose more fields than a consumer needs
- Review contract changes with the same rigor as code changes

### Key Takeaway

1. A service contract defines the exact shape of an interaction
2. It acts as the stable boundary protecting independent services
3. Explicit documented contracts are far safer than implicit ones
4. Careful evolution of a contract protects existing consumers from breakage

