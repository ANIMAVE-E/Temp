# Service Versioning

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-service-versioning

*Service versioning zooms out to the whole service's release identity beyond what API contract management governed as individual contracts and this closes out Module twenty four on microservice development.*

![Api contract management governed individual contracts with service versioning zooming out to the whole services release identity and this closes out module twenty four on microservice development](../images/spring-boot-microservices-a-to-z-service-versioning/1788171865810-123865701.png)

---

## 1. What is Service Versioning?

Semantic versioning signals major minor and patch changes clearly.

A major version bump means a breaking change was introduced.

Multiple major versions can run side by side during migration.

> 💡 **Definition**
> 
> Service versioning is the practice of assigning a semantic version to an entire service's release signaling breaking versus non breaking changes and optionally running multiple major versions side by side during migration.

---

## 2. Why Service Versioning Matters

Without a clear versioning scheme consumers have no reliable way to know whether a new release is safe to adopt.

Semantic versioning gives consumers an immediate signal about exactly what kind of change a new release contains.

### What Service Versioning Provides

- A clear signal distinguishing breaking from non breaking changes
- Predictable upgrade safety for consumers
- The option to run multiple major versions side by side during migration
- A shared vocabulary for discussing release impact across teams

---

## 3. Analogy: An App Store Version Number

Picture an app store listing showing version 2.3.1 where users know exactly what changed just by reading the number and old and new versions can coexist while users gradually update.

> 💡 **Analogy**
> 
> An app store listing showing version 2.3.1 lets users know exactly what changed just by reading the number. Old and new versions can coexist while users gradually update on their own schedule. Service versioning communicates change that exact same clear way.

![An app store listing showing version two point three point one with users knowing exactly what changed just by reading the number and old and new versions able to coexist while users gradually update](../images/spring-boot-microservices-a-to-z-service-versioning/1788171866389-808624990.png)

---

## 4. Core Concepts

A few core ideas define exactly how service versioning should be applied.

### 4.1 Semantic Versioning

Semantic versioning signals major minor and patch changes clearly.

### 4.2 Major Version For Breaking Changes

A major version bump means a breaking change was introduced.

### 4.3 Side By Side Versions

Multiple major versions can run side by side during migration.

![Core service versioning ideas including semantic versioning signals major minor and patch changes clearly a major version bump means a breaking change was introduced and multiple major versions can run side by side during migration](../images/spring-boot-microservices-a-to-z-service-versioning/1788171866991-894103313.png)

---

## 5. How It Works

Honest classification of a change's impact determines exactly which version segment gets incremented.

1. A team makes a change and classifies its impact honestly
2. Patch and minor changes ship under the existing version number
3. A breaking change increments the major version instead
4. Consumers migrate on their own schedule before the old version retires

![Team making a change and classifying its impact honestly with patch and minor changes shipping under the existing version number a breaking change incrementing the major version instead and consumers migrating on their own schedule before the old version retires](../images/spring-boot-microservices-a-to-z-service-versioning/1788171867606-707791045.png)

---

## 6. Architecture & Components

Service versioning ties together API versioning from Module 23 with a whole service's release identity.

- Semantic version number as the service's release identity
- URI or header based API versioning as the concrete mechanism exposing it
- Deprecation timeline from API contract management guiding retirement
- Parallel deployments as the infrastructure supporting side by side versions

| Version Coexistence Strategy | Tradeoff |
|---|---|
| Running only one version at a time | Keeps operations simple but forces every consumer to migrate on the provider's own schedule |
| Running multiple major versions side by side instead | Lets each consumer migrate on its own schedule at higher operational cost |

---

## 7. Setup & Configuration

A service's build metadata declares its current semantic version.

**yaml**

```yaml
spring: application: name: inventory-service version: 2.0.0
```

This exact configuration declares inventory-service running its major version 2 signaling that a breaking change was introduced relative to version 1.

---

## 8. Basic Implementation

A major version is expressed directly in the API's URI path.

**java**

```java
@RestController
@RequestMapping("/v2/inventory")
public class InventoryControllerV2 { @GetMapping("/{productId}") public InventoryResponseV2 getInventory(@PathVariable String productId) { return inventoryService.getInventoryV2(productId); }
}
```

This exact controller exposes the v2 API alongside a still running v1 controller serving existing consumers.

---

## 9. Advanced Concepts

Choosing to run one version versus multiple major versions side by side shapes exactly how migration pressure is distributed.

### 9.1 One Version At A Time

Running only one version at a time keeps operations simple but forces every consumer to migrate on the provider's own schedule.

### 9.2 Multiple Versions Side By Side

Running multiple major versions side by side instead lets each consumer migrate on its own schedule at higher operational cost.

![Running only one version at a time keeping operations simple but forcing every consumer to migrate on the providers own schedule compared to running multiple major versions side by side instead letting each consumer migrate on its own schedule at higher operational cost](../images/spring-boot-microservices-a-to-z-service-versioning/1788171868224-509168008.png)

---

## 10. Practical / Real-World Usage

Inventory service shipping version 2 with a breaking change shows exactly how side by side coexistence plays out.

- Inventory service ships version 2 with a breaking change
- Version 1 keeps running alongside it for ninety days
- Every consumer migrates on their own timeline before the deadline
- No consumer is ever forced into an abrupt unplanned migration

![Inventory service shipping version two with a breaking change with version one keeping running alongside it for ninety days so every consumer migrates on their own timeline before the deadline](../images/spring-boot-microservices-a-to-z-service-versioning/1788171868787-482196366.png)

---

## 11. Error Handling & Troubleshooting

Most service versioning related issues trace back to a misclassified change's actual impact.

| Problem | Likely Cause | Fix |
|---|---|---|
| A minor version bump breaks existing consumers | A breaking change was misclassified as non breaking | Reclassify honestly and increment the major version instead |
| An old version is retired before every consumer has migrated | No adequate deprecation timeline was communicated or enforced | Extend the deprecation window and communicate clearly with remaining consumers |
| Operational cost of running multiple versions becomes unsustainable | Too many major versions were kept running simultaneously | Actively retire old versions once migration completes |
| Teams disagree about whether a change is breaking | No shared definition of breaking versus non breaking exists | Adopt the schema evolution principles from Module 21 as a shared standard |

> **Note**
> 
> Misclassifying a breaking change as non breaking is one of the most damaging versioning mistakes a team can make.

---

## 12. Testing Performance & Security

### Testing

Verify each version's API behaves as its version number promises before releasing it.

### Performance

Running multiple major versions side by side consumes additional infrastructure resources proportional to how many versions stay active.

### Security

Older retired versions should be actively decommissioned rather than left running indefinitely as an unmaintained attack surface.

---

## 13. Best Practices

- Classify every change honestly as major minor or patch
- Communicate deprecation timelines clearly with adequate notice
- Actively retire old versions once migration completes
- Reserve side by side version coexistence for necessary migration periods
- Adopt a shared definition of breaking versus non breaking changes across the team

### Key Takeaway

1. Service versioning assigns a semantic version to an entire service's release
2. A major version bump signals a breaking change
3. Multiple versions can coexist during a planned migration period
4. This closes out Module 24's coverage of practical microservice development

