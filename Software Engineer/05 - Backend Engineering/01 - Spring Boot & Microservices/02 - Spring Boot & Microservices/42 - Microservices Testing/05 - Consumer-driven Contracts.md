# Consumer-driven Contracts

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-consumer-driven-contracts

*Consumer driven contracts flip contract testing around by letting the consumer define exactly what it needs from the provider.*

![A consumer authoring a contract that goes to a contract broker leading to the provider verifying it](../images/spring-boot-microservices-a-to-z-consumer-driven-contracts/1788695308473-375167586.png)

---

## 1. What is Consumer-driven Contracts?

Instead of the provider guessing what a consumer needs the consumer writes down its own exact expectations first.

The provider then verifies its real implementation against every consumer's stated expectations.

This is a specific style of the general contract testing idea covered earlier in this module.

It works especially well when a provider has many different consumers with slightly different needs.

> 💡 **Definition**
> 
> A consumer driven contract is a contract authored by the consuming service describing the exact request and response shape it depends on from a provider.

---

## 2. Why Consumer-driven Contracts Matters

A provider team often cannot predict every detail every consumer actually depends on.

Letting each consumer state its own expectations directly removes that guesswork entirely.

### What Consumer Driven Contracts Provide

- A precise record of what each consumer truly depends on
- Protection against a provider removing a field a consumer still needs
- A natural way to support many consumers with different needs from one provider
- Clear ownership since the consumer authors its own expectations

---

## 3. Analogy: A Custom Furniture Order

Think of a consumer driven contract like a buyer handing a carpenter exact measurements instead of hoping the carpenter guesses correctly.

> 💡 **Analogy**
> 
> A carpenter could build a table using their own best guess at size and shape. A buyer with a specific room in mind would rather hand over exact measurements and required features up front. The carpenter then builds and checks the table against those exact measurements before delivery. A consumer driven contract works the same way. The consumer states exactly what it needs and the provider checks its own work against that specification.

![A buyer giving exact measurements to a carpenter who builds a table matching the order](../images/spring-boot-microservices-a-to-z-consumer-driven-contracts/1788695309057-257425716.png)

---

## 4. Core Concepts

### 4.1 Consumer Authored Expectations

The consuming team writes a contract describing the exact fields and values it depends on rather than the provider team guessing.

### 4.2 Contract Broker

A contract broker is a shared service that stores contracts and tracks which provider version satisfies which consumer version.

### 4.3 Provider Verification Against Many Consumers

A single provider may need to satisfy several different consumer contracts at once each with slightly different expectations.

### 4.4 Can I Deploy Checks

Before deploying a provider or a consumer a compatibility check confirms every relevant contract still holds across both versions.

---

## 5. How It Works

A consumer driven workflow adds one extra step compared to a plain provider written contract.

1. The consumer team writes a contract describing exactly what it expects from the provider
2. The contract is published to a shared broker or repository
3. The provider pulls every relevant contract and verifies its real implementation against each one
4. A failing verification blocks the provider from deploying a breaking change
5. Once every contract passes the provider can deploy with confidence

---

## 6. Architecture & Components

- One or more consumer services each authoring their own contract
- A contract broker storing every published contract and its verification status
- The provider service running verification against every relevant contract
- A deployment gate that blocks release until compatibility is confirmed

| Aspect | Provider Driven | Consumer Driven |
|---|---|---|
| Who authors the contract | The provider team | Each consuming team |
| Risk of missing a real need | Higher since the provider guesses | Lower since the consumer states its own need |
| Best fit | A provider with one tightly coupled consumer | A provider with many independent consumers |

---

## 7. Setup & Configuration

A consumer project typically stores its contract expectations alongside its own test resources.

**properties**

```properties
contract.broker.url=https://contracts.internal.example.com
contract.consumer.name=shopping-cart-service
contract.provider.name=inventory-service
```

Values like these point the build toward the shared broker where every contract actually lives.

---

## 8. Basic Implementation

A consumer test written against a generated stub confirms the shopping cart service handles the inventory response correctly.

**java**

```java
@Test
void handlesInventoryResponseFromStub() {
    InventoryClient client = new InventoryClient(stubBaseUrl);

    InventoryResponse response = client.checkStock("SKU-100");

    assertTrue(response.isAvailable());
}
```

The stubBaseUrl points at a locally running stub generated from the consumer's own published contract rather than the real inventory service.

---

## 9. Advanced Concepts

### 9.1 Multiple Consumer Versions

A provider often needs to keep an older contract passing while also supporting a newer consumer version during a gradual rollout.

### 9.2 Contract Evolution

Fields should generally be added in a backward compatible way rather than removed outright so every existing consumer contract keeps passing.

---

## 10. Practical / Real-World Usage

A checkout service depends on a specific discount field from the pricing service that the pricing team did not realize mattered.

1. The checkout team authors a contract stating it depends on the discount field being present
2. The pricing team's provider verification now includes that exact expectation
3. A later refactor that would have dropped the field fails verification immediately
4. The pricing team keeps the field and the deployment proceeds safely

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Provider verification fails against an old contract | A consumer is still depending on a version the provider no longer supports | Coordinate a consumer upgrade or maintain backward compatibility |
| A new consumer contract is never verified | The provider build was not configured to pull the new contract | Confirm the provider pulls every published contract from the broker |
| Two consumers expect conflicting response shapes | Consumers were not coordinated on a shared field format | Align the consumers or version the response accordingly |

> **Note**
> 
> A consumer driven contract only protects a consumer once the provider actually runs verification against it.

---

## 12. Testing Performance & Security

### Testing

Verify every published consumer contract in the provider's own build pipeline before any deployment.

### Performance

Contract verification for many consumers still runs far faster than spinning up every consumer service for a real integration test.

### Security

Restrict who can publish a contract to the shared broker since a malicious or careless contract could block valid deployments.

---

## 13. Best Practices

- Let each consumer author its own contract rather than guessing on its behalf
- Store contracts in a shared broker accessible to every team
- Verify every relevant contract before deploying the provider
- Evolve response shapes in a backward compatible way
- Coordinate directly with consumer teams before removing a field

### Key Takeaway

1. Consumer driven contracts let the consuming service define its exact expectations
2. A contract broker stores and tracks contracts between many consumers and one provider
3. The provider verifies its real implementation against every relevant contract before deploying
4. The next topic in this module covers Spring Cloud Contract which automates much of this workflow

