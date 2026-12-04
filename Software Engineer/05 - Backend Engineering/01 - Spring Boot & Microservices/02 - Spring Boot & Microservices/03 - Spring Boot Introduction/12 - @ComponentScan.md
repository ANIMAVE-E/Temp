# @ComponentScan

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-componentscan-m3

*An earlier module ComponentScan's general mechanics on its own without ever tying it to the specific way SpringBootApplication activates it in practice. This revisit covers exactly that Spring Boot specific angle including the real bug that trips up nearly every multi module project.*

![The main class package as the implicit scan root with everything nested underneath getting swept and a sibling package outside that root never being discovered by default](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774239-553883294.png)

---

## 1. What is @ComponentScan in a Spring Boot Context?

In a Spring Boot application ComponentScan almost never gets written out explicitly since SpringBootApplication already bundles it using the main class's own package as the default scan root.

Everything nested underneath that root package gets discovered automatically while any sibling package sitting outside it stays completely invisible unless explicitly told otherwise.

A multi module Maven project where a shared common module's components live in a package the main application never scans until scanBasePackages explicitly lists it is a realistic picture of this Spring Boot specific behaviour.

Nothing about the shared module's own code needed to change once scanBasePackages was added since the components themselves were always correct.

> 💡 **Definition**
> 
> In a Spring Boot application ComponentScan almost never gets written explicitly since SpringBootApplication already bundles it using the main class's own package as the default scan root.

---

## 2. Why Do We Need To Understand This Specifically?

A component that silently never gets discovered is one of the most confusing problems a Spring Boot developer can run into without understanding this exact default.

This confusion often wastes far more time than the eventual fix itself once the real cause finally gets identified.

### 2.1 What Understanding This Makes Possible

- Predicting exactly which components a Spring Boot application will discover before running it
- Diagnosing a missing bean quickly by checking package placement first
- Structuring a multi module project so every component gets discovered correctly
- Knowing exactly when an explicit ComponentScan or scanBasePackages is truly required

### 2.2 What Would Be Lost Without It

Without understanding this default a developer might spend a long time debugging a missing bean without ever suspecting a simple package placement issue.

| Without Understanding This Default | With Understanding This Default |
|---|---|
| A missing bean triggers a long confusing debugging session | Package placement is checked first as the likely cause |
| A multi module project's components silently go undiscovered | scanBasePackages gets added deliberately from the very start |
| The main class's location feels like an arbitrary choice | The main class's location is chosen deliberately as the scan root |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Metal Detector Sweeping Only The Room It Was Placed In**
> 
> A security metal detector placed in one specific room sweeps that entire room including every closet and alcove tucked inside it. It never sweeps a completely separate room down the hall no matter how important that other room might be unless someone deliberately points a second detector there. Spring Boot's bundled ComponentScan behaves exactly like that one detector. Placing the main class in a package sweeps that package and everything nested underneath it automatically but a sibling package sitting elsewhere stays completely unswept until scanBasePackages deliberately points scanning there.

![A metal detector placed in one room sweeping that room and its closets while a separate room down the hall never gets swept unless pointed to mirroring the main class's package as the default scan root](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774515-678146037.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this default behaves inside a Spring Boot application.

### 4.1 Bundled ComponentScan Uses The Main Class's Own Package

The ComponentScan bundled inside SpringBootApplication defaults to the exact package the main class lives in as its starting point for discovery.

### 4.2 A Multi Module Project Can Have Components Elsewhere

A project split across several modules often has components living in a completely different package than the one the main application module's main class occupies.

### 4.3 scanBasePackages Extends Beyond The Default Root

Setting scanBasePackages explicitly on SpringBootApplication lets scanning reach into one or more additional packages beyond the default root.

### 4.4 Filters Still Work Exactly As They Would Standalone

Every includeFilters and excludeFilters capability for the standalone annotation still works identically when ComponentScan arrives bundled through SpringBootApplication.

### 4.5 An Explicit ComponentScan Can Sit Alongside SpringBootApplication

A developer can still add an explicit ComponentScan annotation directly on the main class letting its attributes work together with the bundled default scan root.

![Bundled ComponentScan using the main class's own package a multi module project having components elsewhere scanBasePackages extending beyond the default root and filters still working exactly as they would standalone](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774603-104691533.png)

---

## 5. How It Works

A short sequence explains exactly how this default scan root gets applied during startup.

1. Startup begins with SpringBootApplication on the main class
2. Its bundled ComponentScan uses the main class's own package as the scan root
3. Every component sitting under that root gets discovered automatically
4. Anything outside that root stays invisible unless scanBasePackages says otherwise

![Startup beginning bundled ComponentScan using the main class's package as root every component under that root being discovered and anything outside staying invisible unless told otherwise](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774688-302342174.png)

---

## 6. Architecture & Components

A typical single module project shows exactly why this default usually works without any extra configuration at all.

**text**

```text
com.company.orders OrdersServiceApplication.java controller/ service/ repository/
```

Placing the main class at this exact root level guarantees every sub package underneath it gets scanned automatically with zero extra configuration needed.

**text**

```text
com.company.orders controller/OrderController.java service/OrderService.java repository/OrderRepository.java
```

Every one of these three classes gets discovered automatically purely because each sits somewhere underneath the main class's own package.

---

## 7. Setup & Configuration

A multi module layout shows exactly the situation where this default alone falls short.

**text**

```text
com.company.orders (main application module)
com.company.common (shared library module)
```

Since common sits as a sibling to orders rather than underneath it the default scan root established by the main class never reaches into it at all.

This exact structure is one of the most common ways a growing project first discovers this limitation the hard way.

This exact scenario is one of the most common reasons a growing project first reaches for scanBasePackages at all.

---

## 8. Basic Implementation

Adding scanBasePackages explicitly solves exactly this multi module gap.

**java**

```java
@SpringBootApplication(scanBasePackages = {"com.company.orders", "com.company.common"})
public class OrdersServiceApplication {
}
```

Listing both packages explicitly guarantees components from the shared common module now get discovered alongside the main application's own components.

This same fix scales cleanly to a project with several shared modules simply by listing every additional package needed.

This simple first check of package placement resolves the majority of missing bean questions faster than any other troubleshooting step.

---

## 9. Advanced Concepts

One very real and very common bug is worth understanding clearly before it costs a team real debugging time.

### 9.1 A Sibling Package Never Gets Scanned Silently

When the main class sits as a sibling to another module's package rather than an ancestor of it those components never get scanned and no error ever announces this fact.

![The main class being a sibling to another module's package causing those components to never get scanned silently with no error just a missing bean appearing later](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774750-771841236.png)

### 9.2 The Fix Is Restructuring Or Explicit Scanning

Fixing this problem means either moving the main class to a true ancestor package or adding an explicit scanBasePackages listing every package that needs coverage.

Choosing between these two fixes usually comes down to whether a project's package structure can still be reorganized without too much disruption.

This restructuring often pays for itself the moment a new module joins the project without needing another scanBasePackages update.

---

## 10. Practical / Real-World Usage

Real multi module projects run into this exact default constantly as they grow beyond a single module.

- A shared common module's utility beans needing an explicit scanBasePackages entry
- A team restructuring packages so the main class becomes a true ancestor of everything
- Debugging a missing bean by checking package placement before anything else
- Documenting scanBasePackages clearly so a new module does not repeat the same mistake

![A main app at com.company.orders and a shared module at com.company.common with scanBasePackages listing both roots letting both sets of beans get discovered](../images/spring-boot-microservices-a-to-z-componentscan-m3/1787201774806-181817013.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to this default usually trace back to package placement rather than anything wrong with the component itself.

| Symptom | What It Usually Means |
|---|---|
| A Component bean never registers despite the class looking correct | It lives in a package outside the default or configured scan root |
| A shared module's beans work in one project but not another | That other project never added the shared module's package to scanBasePackages |
| Moving the main class breaks previously working component discovery | The main class moved to a package that is no longer an ancestor of everything |
| scanBasePackages seems to have no effect on a specific package | That package name string does not exactly match the real package structure |

Comparing the exact string against the real package declaration inside that module's own source files usually reveals a small typo.

A short comment near the scanBasePackages attribute explaining why each package was added saves the next engineer from having to rediscover the reasoning.

> **Debugging Tip**
> 
> A Component bean that never registers despite looking completely correct almost always means it lives in a package the default or configured scan root never reaches.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test slicing annotation can narrow component scanning down to just the specific package a focused test needs to load.

This narrower scanning keeps a focused test fast even inside a large multi module project with many unrelated components.

### 12.2 Performance

Scanning a wider set of packages through scanBasePackages adds only a small measurable amount to overall startup time even for a fairly large multi module project.

This small cost stays predictable and easy to track as a project adds more modules over time.

### 12.3 Security

A shared module contributing security related components deserves the same scrutiny during review as any component living directly inside the main application module.

A reviewer should never assume a shared module's components are automatically safe just because they live outside the main application's own package.

---

## 13. Best Practices

- Place the main class at the true root of a project's package structure whenever possible
- Add scanBasePackages deliberately the moment a multi module structure is introduced
- Check package placement first whenever a component seems to be missing unexpectedly
- Document every entry in scanBasePackages clearly for the next engineer joining the project
- Review a project's package structure periodically as it grows across several modules

### Key Takeaway

1. SpringBootApplication's bundled ComponentScan defaults to the main class's own package
2. A sibling package outside that root never gets discovered without explicit configuration
3. scanBasePackages extends discovery to one or more additional packages deliberately
4. A missing bean in a multi module project usually traces back to this exact package placement issue

