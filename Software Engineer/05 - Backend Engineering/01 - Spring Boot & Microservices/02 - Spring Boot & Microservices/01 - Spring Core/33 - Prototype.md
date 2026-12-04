# Prototype

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-prototype

*Singleton just covered the scope every earlier topic quietly relied on where one shared instance serves the entire application. Prototype is its complete opposite. This topic covers the scope that hands out a brand new instance every single time and also finally resolves the singleton injecting prototype problem mentioned in both of the last two topics.*

![A bean requested twice from the container producing two completely separate freshly constructed instances instead of one shared instance](../images/spring-boot-microservices-a-to-z-prototype/1787169390079-951883555.png)

---

## 1. What is Prototype?

Prototype is a bean scope where the container constructs a brand new instance every single time that bean is requested rather than sharing one instance across the whole application.

Unlike singleton the container hands off a prototype instance and then largely stops tracking it leaving that instance to be managed by whatever code requested it.

A ReportBuilder or ShoppingCartBuilder needing fresh internal state for every single use is exactly the kind of class prototype scope was designed for.

Both names deliberately echo the examples used across the previous two topics tying this deep dive directly back to the exact same singleton injecting prototype problem raised earlier.

> 💡 **Definition**
> 
> Prototype is a bean scope where the Spring container constructs a completely new instance every time that bean is requested instead of reusing one shared instance across the application.

---

## 2. Why Do We Need It?

A class that accumulates state across a single operation such as building up a report step by step cannot safely be shared as a singleton without one operation corrupting another.

This exact scenario is precisely why singleton scope which every earlier topic favoured by default suddenly becomes the wrong choice for this particular kind of class.

### 2.1 What Prototype Makes Possible

- Getting a completely fresh instance with no leftover state from a previous use
- Safely accumulating mutable state during a single operation without a concurrency risk
- Building a new object step by step without worrying about another caller interfering
- Matching the natural lifetime of a builder or a short lived helper class

### 2.2 What Would Be Lost Without It

Without Prototype scope a developer would need to manually call new every time a fresh instance was needed losing every benefit dependency injection normally provides.

| Without Prototype Scope | With Prototype Scope |
|---|---|
| Fresh instances require manual construction with new | The container constructs a fresh instance automatically |
| Dependency injection is lost for manually constructed objects | Every prototype instance still receives full dependency injection |
| Mutable builder style classes risk unsafe sharing | Each builder gets its own isolated instance safely |

This isolation is precisely what makes prototype scope the natural counterpart to singleton rather than a competing default meant to replace it everywhere.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Disposable Cup Dispenser**
> 
> A water cooler with a stack of disposable cups does not hand every visitor the exact same cup. Each visitor pulls a brand new cup from the dispenser fills it up and once finished that cup is theirs to deal with since nobody automatically comes to collect it afterward. A prototype bean works exactly like that dispenser. Every request for the bean produces a fresh instance rather than the same shared object used by singleton scope. Once that instance is handed over the container moves on just like the dispenser does leaving whoever requested it responsible for what happens to it next.

This is exactly why PreDestroy cannot be relied upon here. The dispenser does not track which cup went where and neither does the container track a prototype instance after handoff.

![A disposable cup dispenser handing a fresh cup to each visitor with each visitor responsible for their own cup afterward mirroring prototype scope handing out a fresh bean instance every request](../images/spring-boot-microservices-a-to-z-prototype/1787169390446-875907270.png)

---

## 4. Core Concepts

A handful of rules explain exactly how prototype scope differs from the singleton default covered in the previous topic.

### 4.1 A Fresh Instance On Every Single Request

Every single call asking the container for a prototype bean produces a completely separate object with its own independent state.

No two of these separate objects ever share a single field between them which is the entire point of choosing this scope over the shared singleton default.

### 4.2 PostConstruct Still Runs For Each

Just like a singleton bean every prototype instance still goes through the exact same initialization sequence covered in the PostConstruct topic before being handed over.

This consistency means a developer never needs to think differently about writing a PostConstruct method depending on which scope the surrounding bean happens to use.

### 4.3 Container Stops Tracking After Handoff

Once a prototype instance is created and handed to the requester the container largely stops keeping a reference to it letting normal garbage collection reclaim it eventually.

### 4.4 PreDestroy Is Not Called Automatically

Because the container stops tracking a prototype instance it cannot reliably call PreDestroy on it the way it does for a singleton bean during shutdown.

### 4.5 Whoever Requests It Owns Cleanup

Any cleanup a prototype instance needs must be triggered manually by the code that requested it since the container has no reliable way to know when that instance is truly finished being used.

![Prototype scope producing a fresh instance on every single request still running PostConstruct for each one while the container stops tracking it after handoff and never calls PreDestroy automatically](../images/spring-boot-microservices-a-to-z-prototype/1787169390529-215679067.png)

---

## 5. How It Works

The container follows a slightly longer sequence for a prototype bean compared to the cached lookup singleton uses.

1. A bean is requested from the container
2. The container constructs a brand new instance
3. Dependencies are injected and the PostConstruct callback runs
4. The instance is handed to the requester and the container stops tracking it

![The container constructing a new instance for every prototype request injecting dependencies running PostConstruct handing off the instance and then stopping tracking of it](../images/spring-boot-microservices-a-to-z-prototype/1787169390665-681960639.png)

---

## 6. Architecture & Components

Declaring prototype scope only requires the exact same Scope annotation covered in the earlier Bean Scopes topic with a different value.

**java**

```java
@Service
@Scope("prototype")
public class ReportBuilder {
}
```

This one small change tells the container ReportBuilder should never be cached the way a singleton would be no matter how many times it gets requested.

| Scope Value | Caching Behaviour |
|---|---|
| singleton | One instance cached and reused forever |
| prototype | A new instance created and never cached |

---

## 7. Setup & Configuration

A minimal prototype bean needs nothing beyond the Scope annotation and its own accumulating internal state.

**java**

```java
@Service
@Scope("prototype")
public class ShoppingCartBuilder { private final List<String> items = new ArrayList<>(); public void addItem(String item) { items.add(item); }
}
```

Every request for ShoppingCartBuilder returns a fresh instance with its own empty items list so two different callers never accidentally share the same growing cart.

Two completely unrelated checkout flows running at the same time never risk seeing each other's items precisely because neither one shares the same underlying list.

---

## 8. Basic Implementation

A slightly larger example finally resolves the singleton injecting prototype problem mentioned in both of the previous two topics.

**java**

```java
@Service
public class OrderService { @Lookup public ReportBuilder createReportBuilder() { return null; // Spring overrides this method at runtime }
}
```

The Lookup annotation tells Spring to override this method so every call to createReportBuilder returns a brand new ReportBuilder even though OrderService itself remains a singleton.

Spring generates the real implementation of createReportBuilder at runtime which is why the method body itself can simply return null without ever running at all.

---

## 9. Advanced Concepts

Two approaches solve the singleton injecting prototype problem in slightly different ways.

### 9.1 Injecting A Prototype Directly Is Risky

A singleton resolves its dependencies exactly once during its own construction so a prototype dependency injected the normal way only ever gets resolved that single time.

![A singleton directly injecting a prototype getting it resolved only once and reused incorrectly compared to a singleton injecting a scoped proxy that fetches a fresh prototype on every actual call](../images/spring-boot-microservices-a-to-z-prototype/1787169390748-406810515.png)

### 9.2 The Scoped Proxy Alternative

Adding proxyMode to the Scope annotation on the prototype bean creates a lightweight proxy that fetches a truly fresh instance on every real method call letting normal field injection work correctly.

This proxy approach tends to feel more natural to most developers than Lookup since it lets a prototype dependency be declared as a normal injected field rather than a special method.

---

## 10. Practical / Real-World Usage

Real applications reach for prototype scope whenever a class accumulates state that must never leak between separate uses.

- ReportBuilder producing one independent report at a time
- ShoppingCartBuilder accumulating items for exactly one cart
- A short lived parser object holding partial results during a single parsing pass
- Any builder style class where shared mutable state would cause real bugs

Every one of these examples shares the same underlying need for isolated mutable state that would otherwise cause exactly the kind of bug singleton scope is unsuited to prevent.

![ReportBuilder and ShoppingCartBuilder both getting a fresh instance per use with no shared mutable state between separate operations](../images/spring-boot-microservices-a-to-z-prototype/1787169390832-903568880.png)

---

## 11. Error Handling & Troubleshooting

Prototype related problems usually trace back to the singleton injection pitfall or an assumption that cleanup runs automatically.

| Symptom | What It Usually Means |
|---|---|
| A prototype bean seems to never refresh inside a singleton | It was injected directly instead of through Lookup or a scoped proxy |
| Resources on a prototype bean never get released | PreDestroy was expected to run automatically but never does for this scope |
| Memory usage grows steadily under heavy load | Too many prototype instances are being created and referenced indefinitely |
| Unexpected shared state between two operations | A bean that should be prototype scoped was left at the singleton default |

> **Debugging Tip**
> 
> When a prototype bean injected into a singleton never seems to refresh check whether it was injected directly rather than through a Lookup method or a scoped proxy.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can request the same prototype bean twice from the application context and confirm the two returned objects are different instances entirely.

Seeing two distinct object references confirms prototype scope is behaving correctly while seeing the same reference twice would reveal a scope misconfiguration immediately.

### 12.2 Performance

Prototype scope trades a small ongoing construction cost for proper isolation making it more expensive than singleton but still cheap for anything short lived and lightweight.

This tradeoff is almost always worth it for a class that truly needs isolated state since the alternative of unsafe sharing tends to cost far more in debugging time later.

### 12.3 Security

Prototype scope is a natural fit for any object accumulating sensitive per operation data since no instance is ever shared or reused across unrelated operations.

A short lived object that never outlives its single operation is inherently harder to accidentally leak compared to a long lived singleton holding the exact same kind of data.

---

## 13. Best Practices

- Reserve prototype scope for truly stateful short lived classes
- Use Lookup or a scoped proxy whenever a prototype bean must be injected into a singleton
- Handle any cleanup manually since PreDestroy is not called automatically for this scope
- Keep prototype beans lightweight to avoid unnecessary construction overhead
- Test prototype behaviour directly by comparing object identity across two requests

Following these practices keeps prototype scoped classes doing exactly what they were designed for without accidentally reintroducing the same sharing problems singleton scope avoids.

### Key Takeaway

1. Prototype scope creates a completely fresh bean instance on every single request
2. The container still runs PostConstruct but stops tracking the instance after handoff
3. PreDestroy is never called automatically making manual cleanup the developer's responsibility
4. Lookup and scoped proxies are the two standard ways to safely inject a prototype into a singleton

