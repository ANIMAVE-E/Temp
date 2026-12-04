# Singleton

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-singleton

*Bean Scopes introduced Singleton as the default lifetime almost every bean in this course has quietly relied on without that default ever being examined closely. This topic finally gives Singleton its own dedicated deep dive covering exactly what makes it the default what it guarantees and the one real danger every developer needs to understand before relying on it blindly.*

![A single bean definition producing one cached instance shared across every Controller Service and Repository injection point in the application](../images/spring-boot-microservices-a-to-z-singleton/1787169309492-238175227.png)

---

## 1. What is Singleton?

Singleton is the default bean scope in Spring meaning exactly one instance of a bean is created for the entire Spring container and that same instance is handed out to every single injection point that needs it.

Every OrderService PaymentGateway and Repository referenced casually throughout this entire course has been a singleton bean without that word ever being written explicitly.

Recognising this quiet default running underneath so many earlier examples is exactly what makes this topic feel less like new material and more like a name finally attached to familiar behaviour.

Being the default scope Singleton requires no annotation at all. Simply leaving off the Scope annotation covered in the previous topic is enough to get this exact behaviour.

> 💡 **Definition**
> 
> Singleton is the default bean scope where exactly one instance of a bean is created for the entire Spring container and that same shared instance is injected everywhere it is needed.

---

## 2. Why Do We Need It?

Most objects an application depends on such as a Service or a Repository hold no data specific to any one request making a single shared instance both safe and efficient.

This lack of per request data is precisely the property that makes sharing a single instance completely safe rather than something that merely happens to work by coincidence.

### 2.1 What Singleton Makes Possible

- Avoiding the cost of constructing a new object for every single request
- Sharing expensive resources like a connection pool across the whole application
- Keeping memory usage predictable since only one instance ever exists
- Matching the natural lifetime of stateless classes like a Service or a Repository

### 2.2 What Would Be Lost Without It

Without Singleton as a sensible default every bean would need an explicit scope declaration and the application would pay the cost of constructing a fresh object far more often than necessary.

| Without Singleton As Default | With Singleton As Default |
|---|---|
| Every bean needs an explicit scope written out | Most beans work correctly with zero extra annotations |
| A fresh object is built more often than needed | One instance is built once and reused everywhere |
| Shared resources are harder to manage consistently | A shared resource like a connection pool stays centralised |

This centralisation is exactly why a connection pool or a cache benefits so heavily from singleton scope rather than being rebuilt separately for every part of the application that needs one.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Office Water Cooler**
> 
> A large office building does not install a personal water cooler for every single employee. One water cooler sits in the lobby and every employee on every floor walks over to drink from that exact same cooler throughout the day. A Singleton bean behaves exactly like that shared water cooler. Only one instance exists inside the entire application and every Controller Service or Repository that needs it simply walks over to use the exact same shared object rather than each one getting a private copy of its own.

Nobody expects the water cooler to remember who drank from it last and no well designed singleton bean should try to remember anything about the specific request that last used it either.

![One water cooler placed in a building lobby shared by employees on every floor mirroring one singleton bean instance shared by every part of the application that needs it](../images/spring-boot-microservices-a-to-z-singleton/1787169309956-486705182.png)

---

## 4. Core Concepts

A handful of rules explain exactly what Singleton guarantees and what it does not.

### 4.1 The Default Scope For Every Bean

Any bean declared without an explicit Scope annotation automatically becomes a singleton the moment it is registered with the container.

### 4.2 One Instance Per Spring Container

Singleton scope applies per container rather than per entire running process which matters in the rare case an application runs more than one Spring container side by side.

Most applications only ever start one Spring container which is exactly why this distinction rarely matters in day to day development despite being technically important.

### 4.3 Created Eagerly At Startup By Default

A singleton bean is normally constructed during application startup rather than waiting for its first actual use unless lazy initialization is explicitly requested.

Eager construction also means a broken singleton fails loudly during startup rather than surprising a user much later when that bean finally gets used for the first time.

### 4.4 Mutable Instance State Risks Thread Safety

Because every request shares the exact same instance a mutable field on a singleton bean can be read and written by multiple threads at once leading to unpredictable results.

### 4.5 Lazy Initialization As An Alternative

A singleton bean can opt out of eager creation using the Lazy annotation delaying construction until the very first time that bean is requested.

![Singleton scope being the default for every bean creating one instance per Spring container eagerly at startup while mutable instance state risks thread safety](../images/spring-boot-microservices-a-to-z-singleton/1787169310037-374187365.png)

---

## 5. How It Works

The container follows a short and predictable check whenever a singleton bean is requested.

1. A bean is requested from the container
2. The container checks whether a cached instance already exists
3. If one exists it is returned directly without creating anything new
4. If none exists the instance is created once and cached for every future request

![A bean being requested the container checking for a cached instance returning it if it exists or creating and caching a brand new instance if it does not](../images/spring-boot-microservices-a-to-z-singleton/1787169310169-77220224.png)

---

## 6. Architecture & Components

Declaring Singleton explicitly looks identical to declaring any other scope even though it is rarely written out since it is already the default.

**java**

```java
@Service
@Scope("singleton")
public class ConfigService {
}
```

Writing Scope singleton here changes nothing compared to leaving the annotation off entirely since singleton is exactly what ConfigService would have received anyway.

| Style | Behaviour |
|---|---|
| No Scope annotation | Defaults to singleton automatically |
| Scope singleton written explicitly | Identical behaviour to the default |

---

## 7. Setup & Configuration

The simplest way to get a singleton bean is to do absolutely nothing extra beyond a normal stereotype annotation.

**java**

```java
@Service
public class ObjectMapperService { private final ObjectMapper objectMapper = new ObjectMapper(); public String toJson(Object value) { return objectMapper.writeValueAsString(value); }
}
```

ObjectMapperService is automatically a singleton and its single ObjectMapper instance is created once and reused safely across every call since neither object holds any mutable per request state.

Neither ObjectMapperService nor the ObjectMapper it wraps changes internal state between calls which is exactly the property that makes sharing one instance completely safe.

---

## 8. Basic Implementation

A slightly larger example shows why a naive mutable field on a singleton is dangerous.

**java**

```java
@Service
public class RequestCounter { private int count = 0; public void increment() { count++; } public int getCount() { return count; }
}
```

Because RequestCounter is a singleton every thread handling a request shares the exact same count field meaning increment can lose updates when two threads run it at the same time.

A safer version of this same class would use an atomic integer or a proper lock around the shared field rather than a plain int that offers no protection against concurrent updates.

---

## 9. Advanced Concepts

Two deeper points round out what a developer truly needs to know before relying on Singleton scope.

### 9.1 Spring Singleton Versus The Classic Design Pattern

A Spring singleton scopes its single instance to one container rather than to the entire Java virtual machine and it never enforces a private constructor the way the classic Gang Of Four singleton pattern does.

![A Spring singleton scoping one instance per container compared to the classic singleton design pattern scoping one instance per entire virtual machine alongside a stateless bean being thread safe versus a bean with a mutable field being risky](../images/spring-boot-microservices-a-to-z-singleton/1787169310247-943319647.png)

### 9.2 Safe Versus Risky Singleton Design

A stateless singleton holding only injected dependencies is always safe to share while a singleton holding mutable instance fields needs careful synchronization or should avoid that mutable state entirely.

This exact distinction is worth checking on every new class before it becomes a singleton since an easy pattern to follow rarely survives contact with an inherited mutable field added later.

---

## 10. Practical / Real-World Usage

Real applications lean on Singleton scope for the overwhelming majority of their beans without a second thought.

- ObjectMapper and PasswordEncoder staying singleton since neither holds per request state
- Every typical Service and Repository across this course remaining singleton by default
- A shared connection pool bean benefiting from existing exactly once
- A naive counter bean serving as a cautionary example of unsafe mutable singleton state

Every one of these examples reinforces the same underlying rule that a singleton is only as safe as the state it chooses to hold onto between requests.

![ObjectMapper and PasswordEncoder as safe stateless singletons compared to a naive counter bean holding a shared mutable field across threads](../images/spring-boot-microservices-a-to-z-singleton/1787169310331-472110105.png)

---

## 11. Error Handling & Troubleshooting

Singleton related problems usually trace back to unexpected shared state rather than a scope misconfiguration.

| Symptom | What It Usually Means |
|---|---|
| A value seems to leak between unrelated requests | A mutable field on a singleton bean is being shared across threads |
| Inconsistent counts or totals under load | Concurrent threads are modifying a singleton field without synchronization |
| Bean created earlier than expected during startup | Eager singleton initialization is running before a dependency is ready |
| Two singleton instances appear to exist unexpectedly | Two separate Spring containers were started in the same application |

> **Debugging Tip**
> 
> When a value seems to randomly change between unrelated requests check whether the responsible bean is a singleton holding a mutable field instead of relying purely on injected dependencies.

---

## 12. Testing Performance & Security

### 12.1 Testing

A concurrency focused test can call a singleton bean's method from multiple threads at once to reveal a race condition that a single threaded test would never catch.

Catching this kind of bug early during testing is far cheaper than discovering it later through an inconsistent count reported by a confused user in production.

### 12.2 Performance

Singleton is the cheapest possible scope since a bean is constructed exactly once making it the natural default for the vast majority of classes in a typical application.

This is exactly why Spring picked it as the default rather than prototype since the vast majority of beans in a typical application benefit far more from sharing than from isolation.

### 12.3 Security

A singleton bean must never store sensitive per user data in a mutable field since that data would otherwise become visible to every other user sharing that exact same instance.

A quick review of every singleton field touching personal or financial data is worth doing regularly since a single oversight here can expose one user's information to every other user.

---

## 13. Best Practices

- Keep singleton beans stateless whenever possible
- Store any request specific data in a local variable rather than an instance field
- Reach for request or session scope instead of a mutable singleton field for per user data
- Synchronize carefully around any singleton field that truly must be mutable
- Rely on the singleton default rather than declaring it explicitly unless clarity demands it

Following these practices keeps the overwhelming majority of an application's beans simple predictable and safe to share without ever needing to think about thread safety at all.

### Key Takeaway

1. Singleton is the default scope creating exactly one shared instance per Spring container
2. It matches the natural lifetime of stateless classes like most Services and Repositories
3. A mutable field on a singleton bean is shared across every thread and every request
4. Keeping singleton beans stateless is the simplest way to avoid subtle concurrency bugs

