# @Value

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-value-m2

*Module 1 introduced Value for reading a single field level property with a simple default. Now that this module has covered properties files YAML environment variables system properties and precedence this revisit goes past that basic usage into constructor injection SpEL expressions and list binding.*

![Value on a constructor parameter Value with a SpEL expression and Value with a comma separated list all wiring into one bean](../images/spring-boot-microservices-a-to-z-value-m2/1787198494710-447714315.png)

---

## 1. What is @Value in This Deeper Context?

Beyond a simple field level property read Value also supports constructor parameter injection SpEL expressions for computed defaults and binding a comma separated string directly into a list.

A bean whose constructor accepts a computed timeout value derived from two separate properties combined through a SpEL expression is a realistic picture of this deeper usage.

This capability builds directly on Environment Variables and System Properties covered earlier in this module since any of those sources can feed straight into one of these richer Value forms.

Nothing about the source of a value changes here since a comma separated list or a SpEL expression can come from a properties file a YAML file an environment variable or a system property equally well.

> 💡 **Definition**
> 
> Beyond a basic field read Value also supports constructor parameter injection a SpEL expression for a computed default and binding a comma separated string directly into a list.

---

## 2. Why Do We Need This Deeper Usage?

A field level Value with a plain default covers most everyday cases but a handful of real situations call for something more expressive.

Recognizing exactly when a plain placeholder stops being enough is the main skill this deeper usage builds on top of the basics from Module 1.

### 2.1 What This Deeper Usage Makes Possible

- Injecting a configured value through a constructor for a more testable class
- Computing a default from an expression rather than a single fixed literal
- Binding a comma separated environment variable directly into a list without manual splitting
- Nesting one property's value inside another property's default

### 2.2 What Would Be Lost Without It

Without these richer forms a developer would need extra boilerplate code just to split a comma separated string or compute a value from two separate properties.

| Without Deeper Value Usage | With Deeper Value Usage |
|---|---|
| A list must be split and parsed manually in code | A comma separated value binds directly into a list |
| A computed default needs extra logic in a method body | A SpEL expression computes the default declaratively |
| A field only class is harder to test in isolation | A constructor injected class can be tested with plain values |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Calculator Watch's Two Modes**
> 
> A calculator watch can work in two different modes at once. Basic Time Mode simply displays whatever the current time already is nothing gets computed it just shows the value directly. Calculator Mode instead lets someone type in an expression like twenty three times two plus tax and the watch computes a result on the spot before showing it. Value offers this exact same choice. A plain placeholder like server dot port behaves like Basic Time Mode simply showing whatever value already exists while a SpEL expression behaves like Calculator Mode computing a result from several pieces before the value ever reaches the field or constructor parameter it feeds.

![A calculator watch showing 12 colon 45 directly in Basic Time Mode next to the same watch computing 23 times 2 plus tax in Calculator Mode mirroring a plain Value placeholder against a SpEL expression](../images/spring-boot-microservices-a-to-z-value-m2/1787198495150-703724754.png)

---

## 4. Core Concepts

A handful of rules explain exactly what this deeper form of Value can do.

### 4.1 A Constructor Parameter Can Carry Value

Placing Value directly on a constructor parameter lets a class receive a configured value at construction time rather than through field injection.

### 4.2 Hash Curly Brace Marks A SpEL Expression

A value beginning with hash and curly brace tells Spring to evaluate everything inside as a SpEL expression rather than a plain placeholder.

### 4.3 A Comma Separated String Binds To A List

A property containing several comma separated entries binds directly into a List of String or a similar collection type without any manual parsing.

### 4.4 Dollar Curly Brace Can Nest Inside Another Default

A default value can itself reference another property key letting one property's fallback depend on a completely different property.

### 4.5 A Nested Default In Practice

A property like feature dot timeout could fall back to a shared default dot timeout value letting one common setting cover several features at once.

This layering mirrors how the profile specific and plain application files already interact through configuration precedence covered earlier in this module.

![A constructor parameter carrying Value hash curly brace marking a SpEL expression a comma separated string binding to a list and dollar curly brace nesting inside another default as the core concepts](../images/spring-boot-microservices-a-to-z-value-m2/1787198495238-456879460.png)

---

## 5. How It Works

A short sequence explains exactly how the container decides which of these forms applies.

1. The container resolves the raw value string for a given Value annotation
2. It checks whether that string starts with hash and curly brace
3. A match gets evaluated as a SpEL expression while anything else resolves as a plain placeholder
4. The final result binds into the target type whether that is a field a constructor parameter or a list

![The container resolving the value string checking whether it starts with hash curly brace evaluating a SpEL expression or resolving a plain placeholder and binding the result into the target type](../images/spring-boot-microservices-a-to-z-value-m2/1787198495364-504986674.png)

---

## 6. Architecture & Components

A constructor accepting a Value annotated parameter shows this pattern in its simplest realistic form.

**java**

```java
@Service
public class NotificationService { private final int retryCount; public NotificationService(@Value("${notification.retry-count:3}") int retryCount) { this.retryCount = retryCount; }
}
```

This class never exposes a setter for retryCount and stays fully testable by simply passing a plain integer into the constructor during a unit test.

**java**

```java
NotificationService service = new NotificationService(5);
```

A unit test written this way never needs to start the Spring container at all which keeps the test fast and focused purely on the class under test.

---

## 7. Setup & Configuration

A SpEL expression can reach into system properties or another bean entirely rather than only reading a plain property key.

**java**

```java
@Value("#{systemProperties['user.timezone']?: 'UTC'}")
private String timezone;
```

This expression reads a JVM system property directly and falls back to a literal default when that system property was never set at all.

The Elvis operator used here works exactly the way it would in plain Java code providing a clean fallback in a single short expression.

---

## 8. Basic Implementation

Binding a comma separated environment variable into a list needs nothing beyond the collection type on the field itself.

**java**

```java
@Value("${allowed-origins}")
private List<String> allowedOrigins;
```

An environment variable set to a comma separated string of domains resolves directly into a usable list without any manual splitting logic anywhere in the class.

Adding a new allowed domain later only ever means updating the environment variable rather than touching any code inside this class.

A short comment near the Value annotation explaining the expected format of that comma separated string helps the next developer avoid a formatting mistake.

The same list binding approach works equally well for a list of retry delays or a list of supported currency codes.

---

## 9. Advanced Concepts

Two subtle behaviours are worth understanding clearly before relying heavily on SpEL inside Value.

### 9.1 A SpEL Expression Runs Once At Bean Creation

The expression only evaluates the single time the bean gets created and never automatically re-evaluates later even if the underlying property changes at runtime.

![A SpEL expression running once at bean creation never re-evaluating later compared to referencing at beanName inside SpEL requiring that bean to already exist at that moment](../images/spring-boot-microservices-a-to-z-value-m2/1787198495453-280629003.png)

### 9.2 Referencing Another Bean Requires It To Already Exist

A SpEL expression that reaches into another bean by name only works if that referenced bean has already been created by the time this expression runs.

Checking a bean's creation order carefully before referencing it inside a SpEL expression avoids a confusing startup failure.

A pricing service computing a discounted rate this way keeps the calculation visible right at the point of configuration rather than buried inside a method.

---

## 10. Practical / Real-World Usage

Real projects reach for these deeper Value forms whenever a plain single value placeholder is not quite enough.

- A comma separated list of allowed origins read directly into a CORS configuration
- A constructor injected timeout value that keeps a service class easy to unit test
- A computed default combining a base value with a percentage adjustment through SpEL
- A nested default that falls back to a shared property when a specific one is missing

![An ALLOWED_ORIGINS environment variable as a comma separated string with Value binding it directly to a List of String read by a CORS configuration](../images/spring-boot-microservices-a-to-z-value-m2/1787198495540-495098081.png)

---

## 11. Error Handling & Troubleshooting

Problems with this deeper usage usually trace back to a missing referenced bean or a malformed expression.

| Symptom | What It Usually Means |
|---|---|
| A SpEL expression fails to evaluate at startup | The expression syntax is malformed or references something unavailable |
| A referenced bean throws a not found error inside SpEL | That bean has not been created yet at the point this expression runs |
| A list ends up with only one entry | The source value never contained a comma separated string |
| A constructor injected value stays stuck at its default | The expected property key does not match what was configured |

Double checking the exact property key spelling used inside the Value annotation usually resolves this kind of mismatch quickly.

> **Debugging Tip**
> 
> A SpEL expression referencing another bean that fails with a not found error almost always means that bean has not been created yet at the point this expression runs.

---

## 12. Testing Performance & Security

### 12.1 Testing

A constructor injected class tests far more easily since a unit test can simply pass a plain value into the constructor without needing the Spring container at all.

This testing advantage alone is often enough reason for a team to prefer constructor injection over field injection across an entire codebase.

### 12.2 Performance

A SpEL expression costs slightly more to evaluate than a plain placeholder but that cost only happens once during bean creation making it negligible in practice.

Even a project with dozens of SpEL expressions across its beans rarely notices any measurable difference in overall startup time.

### 12.3 Security

A SpEL expression that reads a system property or an environment variable deserves the same care as any other configuration source since it can still expose a sensitive value if logged carelessly.

A team reviewing its startup logs carefully avoids accidentally printing a resolved SpEL expression that happens to carry a sensitive value.

---

## 13. Best Practices

- Prefer constructor injection through Value for a class that benefits from easier testing
- Keep a SpEL expression short and readable rather than cramming complex logic into it
- Use a comma separated list binding instead of manually splitting a string in code
- Document any SpEL expression that references another bean clearly for the next engineer
- Fall back to a plain placeholder whenever an expression would not add real value

### Key Takeaway

1. Value supports constructor parameter injection in addition to field level injection
2. A value starting with hash curly brace evaluates as a SpEL expression
3. A comma separated property binds directly into a list without manual parsing
4. A SpEL expression evaluates once at bean creation and never re-evaluates automatically

