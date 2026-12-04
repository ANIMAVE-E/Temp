# Bean Scopes

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-bean-scopes

*Every bean discussed so far in this course has quietly assumed a single shared instance existed for the entire application without ever questioning that assumption. Bean Scopes is where that assumption finally gets examined. This topic introduces the full set of lifetimes a bean can have setting up the six dedicated deep dive topics that follow right after it.*

![A single class definition branching into different scopes including a singleton with one shared instance a prototype with a fresh instance each time and web aware scopes](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169225754-809722773.png)

---

## 1. What is Bean Scope?

Bean scope is the setting that decides how many instances of a bean exist and how long each instance lives inside the Spring container.

A single class definition can produce wildly different behaviour depending purely on which scope is attached to it from one shared instance for the whole application to a fresh instance every single time.

Every Service and Repository referenced throughout this course has been using the default scope without that default ever being named directly until now.

Naming that default scope explicitly here fills in a gap this course has quietly left open since the very first topic introduced Component and its stereotypes.

> 💡 **Definition**
> 
> Bean scope is the setting on a bean definition that controls how many instances of that bean exist and how long each instance lives inside the Spring container.

---

## 2. Why Do We Need It?

Not every object should be shared. A shopping cart belonging to one customer should never be handed out to a completely different customer by accident.

This single observation is the entire reason bean scope exists as a concept rather than every bean simply defaulting to one universal lifetime.

### 2.1 What Bean Scope Makes Possible

- Sharing one instance across the whole application when that is truly appropriate
- Creating a fresh instance whenever a bean needs to avoid shared mutable state
- Tying a bean's life to a single web request or a single user session
- Choosing the right lifetime for each specific kind of object an application needs

### 2.2 What Would Be Lost Without It

Without configurable scope every bean would be forced into the exact same lifetime whether or not that lifetime fit the object being managed.

| Without Bean Scopes | With Bean Scopes |
|---|---|
| Every bean forced into one fixed lifetime | Each bean can choose the lifetime that truly fits it |
| Shared mutable state risks leaking between users | Request and session scopes isolate state cleanly |
| No way to get a fresh instance on demand | Prototype scope creates a new instance every time |

Choosing between these lifetimes deliberately rather than by default is what separates a carefully designed application from one that discovers a data leak only in production.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Office Printer**
> 
> An office keeps one master copy of its policy handbook locked inside a shared cabinet. Everyone who needs to check a policy reads that exact same copy rather than being handed a personal one. The same office also has a printer that produces a brand new sheet of paper every single time someone presses print never handing out the same physical sheet twice. Bean scope decides which of these two behaviours a particular bean follows. A singleton scoped bean behaves like the locked cabinet copy shared by everyone. A prototype scoped bean behaves like the printer producing a fresh instance on every single request instead of reusing anything.

Neither behaviour is inherently better than the other. A shared policy handbook makes sense for company wide rules while a fresh printed sheet makes sense for a personal note.

![A master copy locked in a cabinet shared by everyone compared to a printer producing a fresh copy on every request mirroring singleton scope versus prototype scope](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169226174-417362648.png)

---

## 4. Core Concepts

A handful of rules explain exactly how scope gets declared and what it controls.

### 4.1 Declared Through The Scope Annotation

A developer attaches the Scope annotation directly to a bean's class or Bean method to declare exactly which lifetime that bean should follow.

Placing this annotation is a small deliberate act that immediately changes how many instances of that specific bean the container will ever create.

### 4.2 Singleton Is The Default Scope

Every bean covered earlier in this course without an explicit Scope annotation was automatically treated as singleton the moment it was registered.

### 4.3 Six Total Scopes Available

Spring ships with singleton prototype request session application and websocket each covered fully in its own dedicated topic immediately following this one.

Covering all six in one place here would overwhelm this introduction which is exactly why each one earns its own focused topic immediately following this overview.

### 4.4 Scope Decides Instance Count And Lifetime

Every one of these six scopes ultimately answers the exact same two questions of how many instances exist and how long each one is allowed to live.

### 4.5 Two Categories Of Scope

Singleton and prototype apply everywhere while request session application and websocket only make sense inside a running web application which the dedicated topics ahead explain in full.

![Bean scope declared through the Scope annotation with singleton as the default among six total scopes each deciding instance count and lifetime](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169226263-123987285.png)

---

## 5. How It Works

The container follows a short and predictable check whenever a bean is requested.

1. Spring container reads the bean definition
2. It checks the scope declared on that definition
3. For singleton it returns the one cached instance
4. For prototype it creates a brand new instance instead

![Spring container reading a bean definition checking its declared scope and either returning the one cached singleton instance or creating a brand new prototype instance](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169226345-165989682.png)

---

## 6. Architecture & Components

Looking at how Scope is declared shows it carries a single string identifying exactly which of the six scopes applies.

**java**

```java
@Target({ElementType.TYPE, ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
public @interface Scope { String value() default "";
}
```

This single value directly names the scope whether that is the literal word singleton prototype or one of the web aware scopes covered in the topics ahead.

| Scope Value | Typical Use |
|---|---|
| singleton | One shared instance for the whole application |
| prototype | A fresh instance every time the bean is requested |
| request session application websocket | Web aware lifetimes covered in dedicated topics ahead |

---

## 7. Setup & Configuration

Declaring a non default scope only requires adding Scope alongside the usual stereotype annotation.

**java**

```java
@Service
@Scope("prototype")
public class ReportBuilder {
}
```

Every time ReportBuilder is requested from the container from this point onward a completely fresh instance is created rather than a shared one being reused.

This single line change is often all it takes to fix a bug caused by unintentionally sharing mutable state across parts of an application that should never have touched each other.

---

## 8. Basic Implementation

A slightly larger example shows two beans declared with two different scopes side by side.

**java**

```java
@Service
public class ConfigService { // no Scope annotation so this defaults to singleton
} @Service
@Scope("prototype")
public class ShoppingCartBuilder { // a fresh builder instance for every single request
}
```

ConfigService stays shared across the entire application while ShoppingCartBuilder produces an independent instance every time it gets injected or requested.

Neither class needed any change beyond the scope declaration itself to achieve two completely different lifetimes suited to two completely different responsibilities.

---

## 9. Advanced Concepts

One especially common pitfall deserves attention before the deep dive topics ahead cover each scope in full detail.

### 9.1 Injecting A Prototype Into A Singleton

A singleton bean resolves its dependencies exactly once during its own creation which means a prototype dependency injected this way gets resolved only that single time instead of fresh on every use.

![A singleton bean injecting a prototype bean where the prototype is resolved only once causing the same instance to be reused unexpectedly unless a scoped proxy fixes this](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169226434-803568837.png)

### 9.2 The Scoped Proxy Fix

A scoped proxy solves this exact problem by injecting a lightweight stand in that fetches a fresh prototype instance on every actual method call a topic covered in full detail in the dedicated Prototype scope topic.

The Prototype scope topic immediately following this one walks through building and testing exactly this kind of scoped proxy in full detail.

---

## 10. Practical / Real-World Usage

Real applications mix several scopes together depending on exactly what each bean represents.

- ConfigService staying singleton since application configuration never changes per request
- ShoppingCart scoped to a single request so no two customers ever share one cart
- UserPreferences scoped to a session so settings persist for as long as a user stays logged in
- Most beans across a typical application staying comfortably at the singleton default

Recognising which category a new bean falls into early on saves a great deal of debugging effort later when unexpected shared state starts causing confusing behaviour.

![ConfigService using singleton scope ShoppingCart using request scope and UserPreferences using session scope each chosen to match what that bean represents](../images/spring-boot-microservices-a-to-z-bean-scopes/1787169226511-96182584.png)

---

## 11. Error Handling & Troubleshooting

Scope related problems usually trace back to a mismatch between how long a bean lives and how long it was expected to live.

| Symptom | What It Usually Means |
|---|---|
| Data appears shared unexpectedly between users | A bean meant to be request or session scoped defaulted to singleton |
| A prototype bean seems to never refresh | It was injected into a singleton without a scoped proxy |
| BeanCreationException mentioning a missing scope | A web aware scope was used outside a real web request context |
| Memory usage grows steadily during heavy traffic | Too many prototype instances are being created and never released |

> **Debugging Tip**
> 
> When data appears to leak between two different users almost always check whether the bean holding that data is still sitting at the default singleton scope instead of request or session.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can request the same bean multiple times from the application context and compare object identity to confirm whether a particular scope is behaving as expected.

Two calls returning the exact same object reference confirm singleton behaviour while two calls returning different references confirm prototype behaviour instead.

### 12.2 Performance

Singleton beans are the cheapest scope since they are created once while prototype and web aware scopes trade a small ongoing creation cost for proper isolation.

This cost difference rarely matters for a handful of beans but becomes worth measuring once an application creates a very large number of short lived prototype instances.

### 12.3 Security

Choosing the correct scope is itself a security decision since a wrongly shared singleton can leak one user's sensitive data into a completely different user's request.

A quick review of every bean touching sensitive per user data is worth doing whenever a new feature introduces a class that might have been scoped incorrectly by habit.

---

## 13. Best Practices

- Default to singleton unless a bean truly needs a different lifetime
- Use request or session scope for any bean holding per user state
- Reach for a scoped proxy whenever a shorter lived bean must be injected into a singleton
- Keep prototype scoped beans lightweight since a fresh instance is created every time
- Test scope behaviour directly rather than assuming the default is always correct

Following these practices sets up exactly the right foundation for the six dedicated scope topics that follow immediately after this one in the course.

### Key Takeaway

1. Bean scope controls how many instances of a bean exist and how long each one lives
2. Singleton is the default scope every earlier topic in this course was quietly relying on
3. Spring offers six scopes covering both simple and web aware use cases
4. Injecting a shorter lived bean into a singleton usually requires a scoped proxy to work correctly

