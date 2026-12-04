# Contract Testing

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-contract-testing

*Contract testing verifies that a service provider and its consumers agree on the exact shape of the data they exchange.*

![A shared contract leading to provider verification and a consumer stub leading to both sides agreeing](../images/spring-boot-microservices-a-to-z-contract-testing/1788695307223-990026495.png)

---

## 1. What is Contract Testing?

Instead of testing one service alone it checks the agreement between two separate services.

A contract describes the exact request and response format both sides expect.

Each side can then verify independently that it still honors that shared agreement.

This builds directly on API testing covered earlier in this module by focusing on the promise made to other services rather than just one service's own behavior.

> 💡 **Definition**
> 
> Contract testing is an automated check that verifies a service provider and its consumer both honor a shared agreement about request and response shape.

---

## 2. Why Contract Testing Matters

In a microservices system dozens of services depend on each other's APIs staying stable.

A single undocumented breaking change can silently fail every downstream consumer at once.

### What Contract Testing Provides

- Early detection of breaking API changes before deployment
- Independent verification for the provider and every consumer
- A shared source of truth for what an API actually promises
- Confidence to deploy services independently without a full end to end rehearsal

---

## 3. Analogy: A Signed Legal Contract Between Two Businesses

Think of contract testing like two companies each checking they still honor a signed agreement without needing the other company physically present.

> 💡 **Analogy**
> 
> Two businesses sign a supply agreement describing exactly what will be delivered and in what format. The supplier can check its own warehouse against that agreement without visiting the buyer. The buyer can check its own receiving process against that same agreement without visiting the supplier. Neither side has to run the other side's operation just to confirm the deal still holds. Contract testing lets a provider and a consumer verify the exact same agreement completely independently.

![A signed agreement leading a supplier to check its warehouse and a buyer to check its receiving process leading to the deal still holding](../images/spring-boot-microservices-a-to-z-contract-testing/1788695307858-303804368.png)

---

## 4. Core Concepts

A few terms describe how a contract actually gets defined and checked.

### 4.1 Provider and Consumer

The provider is the service that exposes an API. The consumer is any service that calls it and depends on its shape staying stable.

### 4.2 The Contract Itself

A contract is a concrete definition of a request and its expected response often written as a file or a small piece of code shared between teams.

### 4.3 Provider Verification

The provider runs the contract against its real implementation to confirm it still returns exactly what was promised.

### 4.4 Consumer Verification

The consumer uses the same contract to generate a stub of the provider so its own tests never depend on the provider actually running.

---

## 5. How It Works

A typical contract testing workflow follows a consistent loop.

1. A contract describing a request and response is authored and shared
2. The provider runs a verification test that plays the contract against its real controller
3. A failing verification means the provider would break that consumer if deployed
4. The consumer generates a stub from the same contract for its own tests
5. The consumer tests run against that stub without ever calling the real provider

---

## 6. Architecture & Components

Contract testing brings together a small number of moving pieces across two teams.

- A contract definition shared between the provider and the consumer
- A provider verification test that plays the contract against the real service
- A generated stub the consumer uses in place of the real provider
- A shared contract repository or artifact store where contracts live

| Aspect | Contract Testing | Full End to End Testing |
|---|---|---|
| Both services running together | No | Yes |
| Speed | Fast since each side runs independently | Slow since everything must be deployed together |
| Failure detection point | Before deployment | Only once the full system is assembled |

---

## 7. Setup & Configuration

A provider project typically declares a dependency for verifying contracts alongside its normal test dependencies.

**xml**

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-contract-verifier</artifactId>
    <scope>test</scope>
</dependency>
```

This dependency is what Spring Cloud Contract covered later in this module actually builds on to generate and run verification tests.

---

## 8. Basic Implementation

A simple contract test can also be written directly without a framework by asserting on a shared expected shape.

**java**

```java
class OrderContractTest {

    @Test
    void providerReturnsAgreedOrderShape() {
        OrderResponse response = orderController.getOrder(1L);

        assertNotNull(response.getId());
        assertNotNull(response.getStatus());
        assertTrue(response.getTotal().compareTo(BigDecimal.ZERO) >= 0);
    }
}
```

Even this simple version verifies the same idea a full contract framework automates. The response must always match the fields every consumer actually relies on.

---

## 9. Advanced Concepts

### 9.1 Consumer Driven Contracts

The next topic in this module covers a specific style where the consumer itself defines what it needs from the provider rather than the provider deciding alone.

### 9.2 Breaking Change Detection

A contract test suite should run in the provider's build pipeline so a breaking change is caught immediately rather than discovered later by an angry consumer team.

---

## 10. Practical / Real-World Usage

An inventory service team wants to rename a response field without breaking the shopping cart service that depends on it.

1. The inventory team proposes renaming a field in the contract
2. Every consumer's contract verification fails against the proposed change immediately
3. The team either keeps the old field alongside the new one or coordinates the change with consumers
4. Deployment only proceeds once every contract verification passes again

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Provider verification fails after a small refactor | A field name or type changed without updating the contract | Update the contract deliberately and confirm every consumer is aware |
| Consumer tests pass but the real integration fails | The stub used by the consumer is outdated compared to the real provider | Regenerate the stub from the latest published contract |
| Contract test suite is skipped in the build pipeline | The verification step was never wired into the build | Wire the verification task into the same pipeline stage as other tests |

> **Note**
> 
> A contract that nobody actually verifies automatically is just a comment nobody reads.

---

## 12. Testing Performance & Security

### Testing

Run provider verification and consumer stub tests in every build rather than only occasionally by hand.

### Performance

Contract tests avoid the cost of deploying every service together which keeps feedback fast even across many teams.

### Security

Never include real secrets or production data inside a shared contract file since it often lives in a shared repository.

---

## 13. Best Practices

- Treat the contract as the single source of truth between provider and consumer
- Run provider verification automatically in the build pipeline
- Regenerate consumer stubs whenever the contract changes
- Coordinate breaking changes with every affected consumer before deploying
- Keep contracts focused on the fields consumers actually rely on

### Key Takeaway

1. Contract testing verifies a shared agreement between a provider and its consumers
2. The provider verifies the contract against its real implementation
3. The consumer verifies its own code against a stub generated from that same contract
4. This approach catches breaking changes before a full deployment ever happens

