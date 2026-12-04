# Modular Monolith

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-modular-monolith

*A modular monolith adds disciplined internal boundaries on top of what a plain monolith can otherwise drift into tangled code staying one deployable artifact but far better organized.*

![Monolith can drift into tangled code with modular monolith adding disciplined internal boundaries so it stays one deployable artifact but far better organized](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162088158-236632126.png)

---

## 1. What is a Modular Monolith?

A modular monolith is a monolith where each module exposes an explicit public API only.

Internal implementation details stay hidden from other modules rather than being freely accessible.

It still deploys as one single artifact like a plain monolith while gaining stronger internal discipline.

> 💡 **Definition**
> 
> A modular monolith is a monolith organized into logical modules each exposing only an explicit public API while hiding internal implementation details from every other module.

---

## 2. Why Modular Monoliths Matter

A plain monolith has no enforced boundaries letting code tangle freely over time as a codebase grows.

A modular monolith catches boundary violations early giving many of microservices's organizational benefits without the operational complexity.

### What A Modular Monolith Provides

- Enforced module boundaries within a single codebase
- A clear public API per module hiding internal details
- An easier future path toward splitting into real microservices
- Better long term maintainability than an unstructured monolith

---

## 3. Analogy: An Apartment Building

Picture an apartment building with clearly separated units where each unit has its own locked door and utilities and yet the whole building is still one structure.

> 💡 **Analogy**
> 
> An apartment building with clearly separated units has each unit have its own locked door and utilities. Yet the whole building is still one structure sharing a foundation and roof. A modular monolith organizes code the exact same disciplined way.

![An apartment building with clearly separated units with each unit having its own locked door and utilities and yet the whole building still being one structure](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162088841-216917565.png)

---

## 4. Core Concepts

A few core ideas define exactly how a modular monolith behaves.

### 4.1 Explicit Public API

Each module exposes an explicit public API only rather than allowing free access to internal classes.

### 4.2 Hidden Internal Details

Internal implementation details stay hidden from other modules protecting encapsulation.

### 4.3 Still One Artifact

It still deploys as one single artifact like a plain monolith gaining organization without new deployment complexity.

![Core modular monolith ideas including each module exposes an explicit public api only internal implementation details stay hidden from other modules and still deploys as one single artifact like a plain monolith](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162089850-584382846.png)

---

## 5. How It Works

Build tooling enforces module boundaries at compile time rather than relying purely on convention.

1. The domain is split into logical modules within one codebase
2. Each module defines a public API package boundary
3. Other modules can only call through that public API
4. Build tooling enforces the boundary at compile time

![Domain split into logical modules within one codebase with each module defining a public api package boundary other modules only able to call through that public api and build tooling enforcing the boundary at compile time](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162090800-469253522.png)

---

## 6. Architecture & Components

A modular monolith relies on package structure and tooling to enforce discipline.

- Public API package as the only accessible entry point per module
- Internal package as what stays hidden from other modules
- Build tooling such as Spring Modulith for enforcing boundaries automatically
- One shared deployable artifact across every module

| Monolith Style | Tradeoff |
|---|---|
| Plain monolith | Has no enforced boundaries so code can tangle freely over time without discipline |
| Modular monolith instead | Compile time checks catch boundary violations early |

---

## 7. Setup & Configuration

A tool such as Spring Modulith can enforce module boundaries automatically against a project's package structure.

**java**

```java
@ApplicationModule
package com.orderplatform.order; import org.springframework.modulith.ApplicationModule;
```

This exact package info file declares the order package as its own module boundary enforced by Spring Modulith.

---

## 8. Basic Implementation

Cross module calls only ever go through an explicitly exposed public service interface.

**java**

```java
package com.orderplatform.inventory.api; public interface InventoryService { void reserveStock(String productId);
}
```

This exact interface lives in an api package representing the only entry point other modules are allowed to call.

---

## 9. Advanced Concepts

Choosing between a plain monolith and a modular monolith shapes exactly how well a codebase ages over time.

### 9.1 Plain Monolith

A plain monolith has no enforced boundaries so code can tangle freely over time without discipline.

### 9.2 Modular Monolith

A modular monolith instead has compile time checks catch boundary violations early before they become deeply embedded.

![Plain monolith having no enforced boundaries so code can tangle freely over time without discipline compared to modular monolith instead having compile time checks catch boundary violations early](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162091586-870901012.png)

---

## 10. Practical / Real-World Usage

The order platform organizing into order inventory and payment modules shows exactly how this discipline pays off.

- The order platform organizes into order inventory and payment modules
- Each module exposes only its public service interface
- A future split into real microservices becomes much easier
- No accidental tight coupling forms between unrelated modules

![Order platform organizing into order inventory and payment modules with each module exposing only its public service interface so future split into real microservices becomes much easier](../images/spring-boot-microservices-a-to-z-modular-monolith/1788162092538-244707775.png)

---

## 11. Error Handling & Troubleshooting

Most modular monolith related issues trace back to boundary violations slipping through unnoticed.

| Problem | Likely Cause | Fix |
|---|---|---|
| A module directly accesses another module's internal classes | No enforced boundary tooling in place | Adopt a module enforcement tool such as Spring Modulith |
| Modules still feel tightly coupled despite package separation | Package boundaries exist but are not enforced at build time | Add compile time or build time boundary checks |
| Splitting into microservices later still proves difficult | Public APIs were never clearly defined between modules | Define and document explicit public APIs for every module |
| Circular dependencies form between modules | No dependency direction rules enforced between modules | Establish and enforce clear dependency direction rules |

> **Note**
> 
> A modular monolith's benefit only materializes when boundaries are enforced not merely suggested by convention.

---

## 12. Testing Performance & Security

### Testing

Verify module boundary enforcement catches an intentional violation attempt during a build.

### Performance

A modular monolith retains the exact same in process performance advantage a plain monolith has.

### Security

Clear module boundaries also make it easier to reason about where sensitive data flows within a codebase.

---

## 13. Best Practices

- Define explicit public APIs for every module from the start
- Adopt automated boundary enforcement tooling rather than relying on convention alone
- Establish clear dependency direction rules between modules
- Document module boundaries clearly for team wide understanding
- Treat a modular monolith as a genuine stepping stone toward microservices if truly needed later

### Key Takeaway

1. A modular monolith enforces explicit module boundaries within one codebase
2. It hides internal implementation details behind a public API per module
3. It still deploys as one artifact avoiding microservices's operational complexity
4. It makes a future split into real services significantly easier if that ever becomes necessary

