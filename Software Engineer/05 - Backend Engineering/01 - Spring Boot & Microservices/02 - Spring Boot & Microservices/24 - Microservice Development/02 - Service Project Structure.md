# Service Project Structure

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-service-project-structure

*Service project structure organizes what goes inside the empty project creating independent services gave since a consistent layout makes every service instantly familiar.*

![Creating independent services gave the empty project with service project structure organizing what goes inside it so consistent layout makes every service instantly familiar](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170054231-90342046.png)

---

## 1. What is Service Project Structure?

Package by feature groups related classes together.

Controller service repository layers stay clearly separated.

Configuration classes live in a dedicated config package.

> 💡 **Definition**
> 
> Service project structure is the deliberate package organization a service follows typically grouping by feature while keeping controller service repository and configuration concerns distinctly separated.

---

## 2. Why Service Project Structure Matters

An inconsistent structure forces every developer to relearn a new layout each time they move between services.

A consistent structure lets developers navigate any service instantly speeding up onboarding and code review.

### What Consistent Structure Provides

- Instant familiarity when moving between services
- Faster onboarding for new team members
- Clearer code review since reviewers already know where things live
- A scalable organization as a service's feature set grows

---

## 3. Analogy: Franchise Stores With The Same Floor Plan

Picture franchise stores that all share the exact same floor plan where any employee can walk into any location and find things and the consistent layout speeds up training across every store.

> 💡 **Analogy**
> 
> Franchise stores that all share the exact same floor plan let any employee walk into any location and find things. The consistent layout speeds up training across every store since nothing needs relearning. A consistent service project structure gives developers that exact same familiarity.

![Franchise stores that all share the exact same floor plan with any employee able to walk into any location and find things and the consistent layout speeding up training across every store](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170054903-665083947.png)

---

## 4. Core Concepts

A few core ideas define exactly how a well organized service project structure looks.

### 4.1 Package By Feature

Package by feature groups related classes together rather than scattering them across global layers.

### 4.2 Layers Stay Separated

Controller service repository layers stay clearly separated within each feature package.

### 4.3 Dedicated Config Package

Configuration classes live in a dedicated config package separate from feature code.

![Core service project structure ideas including package by feature groups related classes together controller service repository layers stay clearly separated and configuration classes live in a dedicated config package](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170055493-992089540.png)

---

## 5. How It Works

A shared structural convention agreed upfront pays off across every future service a team creates.

1. A team agrees on a standard package layout upfront
2. Every new service applies that exact same structure
3. Developers moving between services find things immediately
4. Onboarding and code review become noticeably faster

![Team agreeing on a standard package layout upfront with every new service applying that exact same structure developers moving between services finding things immediately and onboarding and code review becoming noticeably faster](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170056153-243403603.png)

---

## 6. Architecture & Components

A well organized service typically follows a small set of consistent package conventions.

- Feature package as the grouping unit for related classes
- Controller service repository sub packages within each feature
- A dedicated config package for cross cutting configuration
- A dedicated dto package for the service's public contract shapes

| Organization Style | Tradeoff |
|---|---|
| Package by layer | Groups all controllers together globally being familiar but getting unwieldy as a service grows larger |
| Package by feature instead | Keeps each feature's full vertical slice together |

---

## 7. Setup & Configuration

A service's root package is organized into feature specific sub packages from the start.

**text**

```text
com.orderplatform.inventory stock StockController.java StockService.java StockRepository.java reservation ReservationController.java ReservationService.java config KafkaConfig.java SecurityConfig.java
```

This exact layout groups stock and reservation as their own vertical slices separate from cross cutting configuration.

---

## 8. Basic Implementation

A feature package contains its own tightly related classes rather than scattering them globally.

**java**

```java
package com.orderplatform.inventory.stock; @RestController
@RequestMapping("/stock")
public class StockController { private final StockService stockService; public StockController(StockService stockService) { this.stockService = stockService; }
}
```

This exact controller lives directly inside the stock feature package alongside its own StockService and StockRepository.

---

## 9. Advanced Concepts

Choosing package by layer versus package by feature shapes exactly how a service's structure scales as it grows.

### 9.1 Package By Layer

Package by layer groups all controllers together globally being familiar but getting unwieldy as a service grows larger.

### 9.2 Package By Feature

Package by feature instead keeps each feature's full vertical slice together.

![Package by layer grouping all controllers together globally being familiar but getting unwieldy as a service grows larger compared to package by feature instead keeping each features full vertical slice together](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170056772-206832882.png)

---

## 10. Practical / Real-World Usage

Inventory service organizing by feature packages shows exactly why this structure pays off in practice.

- Inventory service organizes by feature packages
- Stock management and reservation each get their own package
- New developers find related code without hunting across layers
- Adding a new feature means simply adding a new package

![Inventory service organizing by feature packages with stock management and reservation each getting their own package so new developers find related code without hunting across layers](../images/spring-boot-microservices-a-to-z-service-project-structure/1788170057403-457253039.png)

---

## 11. Error Handling & Troubleshooting

Most service project structure related issues trace back to inconsistency across services.

| Problem | Likely Cause | Fix |
|---|---|---|
| Different services follow completely different layouts | No documented structural convention shared across teams | Document and enforce a shared package structure convention |
| A service's package structure becomes unnavigable as it grows | Package by layer organization was used for a large service | Migrate to package by feature organization for the growing feature set |
| Configuration classes scattered randomly throughout the codebase | No dedicated config package convention was established | Consolidate configuration classes into a dedicated config package |
| New developers struggle to find related code | Related classes are scattered across unrelated global layers | Reorganize around package by feature for better cohesion |

> **Note**
> 
> A consistent structural convention shared across every service pays dividends far beyond any single project's lifetime.

---

## 12. Testing Performance & Security

### Testing

Verify a new service's structure matches the team's agreed convention before merging.

### Performance

Package structure itself introduces no runtime overhead it is purely an organizational discipline.

### Security

A clear structure makes it easier to audit exactly where sensitive logic such as authentication lives within a service.

---

## 13. Best Practices

- Agree on a shared structural convention across every service
- Prefer package by feature organization for growing services
- Keep configuration classes in a dedicated config package
- Document the chosen convention explicitly for new team members
- Reorganize deliberately when a service's structure stops scaling well

### Key Takeaway

1. Service project structure organizes a codebase's internal layout
2. Package by feature generally scales better than package by layer
3. A consistent structure across services speeds up onboarding and code review
4. Configuration classes deserve their own dedicated package

