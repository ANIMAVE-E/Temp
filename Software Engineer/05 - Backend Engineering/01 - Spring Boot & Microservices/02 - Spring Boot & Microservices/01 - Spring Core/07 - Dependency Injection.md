# Dependency Injection

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-dependency-injection

*The last topic introduced Inversion of Control as a broad principle covering several different techniques. This topic zooms into the single technique that matters the most across this entire course. Dependency Injection is the specific mechanism Spring uses to put Inversion of Control into practice every single day in every real project. Everything about beans and the container that felt slightly abstract until now becomes concrete the moment you see dependency injection working end to end.*

![Class A declaring a need to the container and the container injecting a ready made Class B instance in return](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204057843-915039378.png)

---

## 1. What is Dependency Injection?

Dependency Injection is a pattern where an object receives the other objects it depends on from an outside source instead of creating them itself. Those other objects are called dependencies and the act of handing them over is called injection.

Keep this exact sentence in mind while reading the next three topics. Every detail about constructor setter and field injection is simply a different answer to the same question of how that outside source hands the object over.

This is narrower than Inversion of Control. IoC is the general principle covering many techniques. Dependency Injection is one specific technique that achieves IoC by supplying dependencies from outside rather than the object building them internally.

Keeping this distinction clear matters because interviewers and documentation often use the two terms interchangeably even though they are not identical. IoC is the destination and Dependency Injection is one specific road that gets you there.

Spring supports three concrete ways to perform this injection. A dependency can arrive through a constructor parameter through a setter method or directly into a field. Each style gets its own dedicated topic right after this one so this topic focuses on what all three share in common.

> 💡 **Definition**
> 
> Dependency Injection is the specific technique where a class receives the objects it depends on from an outside source such as the Spring Container instead of creating those objects itself.

---

## 2. Why Do We Need It?

A class that creates its own dependencies is locked to one specific implementation the moment it is written. Every place that class gets used inherits that same fixed choice and changing it later means editing the class itself rather than simply changing configuration.

Dependency Injection breaks this lock. A class declares what type of dependency it needs and stays completely unaware of which concrete implementation gets supplied. The same class can work with a real payment gateway in production and a fake one during a test without a single line of that class ever changing.

### 2.1 The Core Problem DI Solves

- Classes were tightly bound to one specific concrete implementation of every dependency
- Swapping an implementation meant editing the class that used it directly
- Unit tests could not easily substitute a fake dependency without real infrastructure
- Shared dependencies like a database connection had no single place to be configured once

Every one of these problems traces back to the same root cause. A class was doing two jobs at once by using a dependency and also deciding which concrete version of that dependency to use. Dependency Injection splits those two jobs apart.

| Without Dependency Injection | With Dependency Injection |
|---|---|
| A class builds its own dependency with new | A class receives its dependency from outside |
| Swapping implementations means editing the class | Swapping implementations means changing configuration |
| Testing requires real dependencies or manual wiring | Testing simply passes in a mock or fake dependency |
| Shared objects get duplicated across the codebase | One container manages a single shared instance |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An IV Drip In A Hospital**
> 
> A patient in a hospital does not get up walk to a pharmacy and prepare their own medicine. A nurse prepares the correct dose and delivers it directly through an IV line straight into the bloodstream. The patient receives exactly what they need without ever handling the preparation themselves. Dependency Injection works the same way. Your class is the patient. The dependency it needs is the medicine. The Spring Container plays the nurse and prepares the correct object and delivers it directly into your class through a constructor a setter or a field. Your class never goes looking for what it needs. It simply receives it already prepared and ready to use.

![A nurse preparing medicine and delivering it through an IV line directly into a patient mirroring the Spring Container preparing a dependency and delivering it directly into a class](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204058307-11900779.png)

---

## 4. Core Concepts

Spring offers three distinct ways to receive an injected dependency and every one of them achieves the exact same outcome through a different mechanical path.

### 4.1 Constructor Injection

Dependencies arrive as parameters to the class constructor. This is the style Spring itself recommends by default because it makes every dependency visible in one place and lets a class be built only once every dependency is available.

### 4.2 Setter Injection

Dependencies arrive through a public setter method after the object has already been constructed. This style allows dependencies to be optional or changed after creation at the cost of a class briefly existing in a partially wired state.

### 4.3 Field Injection

Dependencies are injected directly into a private field using an annotation and this skips constructors and setters entirely. This looks the shortest to write but hides a class's real dependencies and makes plain unit testing noticeably harder.

### 4.4 A Quick Side By Side

| Style | Dependency Visible In Signature | Easy To Unit Test |
|---|---|---|
| Constructor Injection | Yes | Yes |
| Setter Injection | Partially | Yes |
| Field Injection | No | Harder |

Each of these three styles gets a full dedicated topic immediately after this one covering exactly when to reach for it and what tradeoffs come with that choice.

![Dependency Injection branching into its three concrete styles constructor injection setter injection and field injection](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204058372-654090918.png)

---

## 5. How It Works

Regardless of which injection style a class uses the container follows the same resolution process underneath every single time.

1. The container scans the class and notices it declares a dependency of some type
2. The container looks through its registry for beans matching that exact type
3. If exactly one bean matches that bean gets injected immediately
4. If more than one bean matches the container looks for a Qualifier or a Primary bean to break the tie
5. The resolved dependency is handed over through whichever injection style the class used

![The container scanning for a dependency resolving matching beans by type checking for a qualifier when more than one match exists and finally injecting the resolved dependency](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204058434-22780374.png)

---

## 6. Architecture & Components

Type based matching is the default resolution strategy but Spring gives you several tools to control it precisely when more than one bean can satisfy the same dependency.

| Tool | What It Does |
|---|---|
| Qualifier | Picks a specific bean by name when several beans share the same type |
| Primary | Marks one bean as the default choice among several matching candidates |
| Profile | Activates a different concrete bean depending on which environment is running |
| ConditionalOnProperty | Registers a bean only when a specific configuration property is present |

Together these tools mean a dependency does not have to resolve to the same concrete object in every environment. The class asking for it never has to know or care which one it receives.

### 6.1 Why Type Matters More Than Name

Spring resolves dependencies primarily by type rather than by field name or variable name. Two fields named differently but typed to the same interface still compete for the exact same bean and that is exactly why Qualifier and Primary exist as tie breakers.

---

## 7. Setup & Configuration

Dependency Injection needs no separate setup beyond having beans registered in the container since the mechanism itself is baked directly into how Spring creates every bean.

**java**

```java
public interface PaymentGateway { void charge();
} @Service
public class StripePaymentGateway implements PaymentGateway { public void charge() { System.out.println("Charging through Stripe"); }
}
```

**java**

```java
@Service
public class OrderService { private final PaymentGateway paymentGateway; public OrderService(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; }
}
```

Marking StripePaymentGateway with Service is enough for the container to register it as a candidate bean. The moment OrderService declares a PaymentGateway parameter the container resolves and injects that exact bean automatically.

This is the entire point worth sitting with. OrderService never imported StripePaymentGateway directly anywhere in its own source code. It only knew about the PaymentGateway interface and that single fact is what makes the class safe to reuse against any future implementation.

---

## 8. Basic Implementation

A complete runnable example ties every piece together in one place.

**java**

```java
public class Main { public static void main(String[] args) { ApplicationContext context = new AnnotationConfigApplicationContext("com.example"); OrderService orderService = context.getBean(OrderService.class); orderService.checkout(); }
} @Service
public class OrderService { private final PaymentGateway paymentGateway; public OrderService(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; } public void checkout() { paymentGateway.charge(); }
}
```

Nothing in Main or OrderService ever wrote new StripePaymentGateway anywhere. The container found the single matching PaymentGateway bean and injected it automatically before OrderService was ever used and that is dependency injection working exactly as intended.

---

## 9. Advanced Concepts

Real projects rarely stop at a single implementation of a dependency and Spring gives you clean ways to handle that growth.

### 9.1 Switching Implementations By Profile

A common pattern registers a real PaymentGateway for production and a fake or sandbox one for testing and each is tagged with a different Profile. Activating a profile at startup decides which concrete bean gets injected without touching OrderService at all.

![A PaymentGateway interface with two separate implementations Stripe and Razorpay where the active profile decides which concrete implementation gets injected](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204058545-897240433.png)

### 9.2 Injecting Collections Of Beans

When several beans share the same type Spring can inject all of them at once into a List or a Map instead of picking just one and this is useful for patterns like a chain of validators or a set of pluggable strategies.

### 9.3 Optional Dependencies

A dependency can be marked optional so the application still starts even if no matching bean exists and falls back to a default value instead of failing outright.

### 9.4 Constructor Injection With Multiple Dependencies

Real classes usually need more than one dependency at once. Constructor injection scales naturally here since every dependency simply becomes another constructor parameter and the container resolves all of them together during the same bean creation step.

---

## 10. Practical / Real-World Usage

Dependency Injection is not an isolated technique used in one place. It chains together across every layer of a typical application.

- A Controller receives an injected Service
- That Service receives an injected Repository
- That Repository receives an injected DataSource pointing at the actual database
- Every one of these classes stays completely unaware of how the layer above or below it was built

![A Controller injected with a Service which is injected with a Repository which connects to a Database showing dependency injection chaining across every layer of a typical application](../images/spring-boot-microservices-a-to-z-dependency-injection/1787204058608-23066628.png)

---

## 11. Error Handling & Troubleshooting

Dependency Injection failures almost always happen at startup which makes them far easier to catch than a bug that only appears under specific runtime conditions.

| Error | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException | No bean matching the requested type was ever registered |
| NoUniqueBeanDefinitionException | More than one matching bean exists and no Qualifier or Primary breaks the tie |
| BeanCurrentlyInCreationException | Two beans depend on each other and the container cannot resolve the cycle |
| UnsatisfiedDependencyException | A specific constructor or setter parameter could not be resolved |

> **Debugging Tip**
> 
> When a dependency fails to resolve check whether more than one bean of that type exists before assuming the bean is missing entirely. NoUniqueBeanDefinitionException is one of the most common mistakes and it usually just needs a Qualifier or a Primary annotation to fix.

### A Habit Worth Building

- Before writing a constructor by hand check if the class truly needs every dependency it is about to accept
- When a dependency error appears count how many beans match that type before assuming the bean is missing
- Read the constructor signature of an unfamiliar class first since it tells you exactly what that class depends on

---

## 12. Testing Performance & Security

### 12.1 Testing

Dependency Injection is the single biggest reason Spring code is easy to unit test. A class that receives its dependencies through a constructor can simply be handed a mock in a test without ever starting the Spring container.

### 12.4 A Simple Test Example

A test for OrderService can build it directly with a hand written fake PaymentGateway that records whether charge was called and this entirely skips the Spring Container. This is only possible because OrderService receives its dependency through a constructor rather than constructing it internally.

### 12.2 Performance

Resolving a dependency by type has negligible runtime cost since it happens once during the refresh cycle rather than repeatedly while the application is running. The injected reference is simply reused for the lifetime of the bean afterward.

This is a good reminder that Dependency Injection is fundamentally a startup time concern rather than a request time one. Once the application is running every injected reference behaves exactly like a plain field access.

### 12.3 Security

Dependency Injection carries no security behaviour on its own but it makes security easier to apply consistently since a security related bean such as an authentication filter can be injected everywhere it is needed from a single configured source.

This pattern of one configured source feeding every consumer is worth remembering well beyond security. It applies equally to logging configuration caching and any other cross cutting piece of infrastructure a large application shares.

---

## 13. Best Practices

- Prefer constructor injection so every dependency a class needs is visible at a glance
- Depend on interfaces rather than concrete classes wherever a choice is truly useful
- Reach for Qualifier or Primary the moment more than one bean can satisfy a dependency
- Avoid field injection in classes that need straightforward unit testing
- Keep a class unaware of which concrete implementation it received

### Key Takeaway

1. Dependency Injection is the specific technique Spring uses to achieve the broader principle of Inversion of Control
2. A dependency can arrive through a constructor a setter or a field with constructor injection preferred by default
3. The container resolves dependencies by type and falls back to Qualifier or Primary when more than one match exists
4. Dependency Injection is what allows the exact same class to work correctly in production tests and every environment in between

