# @Value

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-value

*Every annotation covered so far in this course injects a whole bean into a class. Not everything a class needs is an object though. Sometimes a class simply needs a raw configuration value such as a port number or an external service address. Value fills exactly that gap letting a plain piece of configuration flow straight into a field or a constructor parameter without wrapping it in a bean first.*

![A raw value from application properties flowing through Value into a field or parameter where the placeholder is resolved at startup](../images/spring-boot-microservices-a-to-z-value/1787168456417-324473725.png)

---

## 1. What is @Value?

Value is an annotation that injects a single configuration value directly into a field constructor parameter or method parameter. That value usually comes from an application properties file though it can also be a literal or an expression.

Unlike Autowired which resolves a match by searching registered beans Value resolves its target by looking up a specific key inside the application's configuration sources.

This distinction matters because a raw property such as a port number was never registered as a bean in the first place and has no type of its own for Autowired to search against.

A database URL an API key or a feature toggle are all typical examples of the kind of raw configuration Value is built to inject.

None of these examples describe an object with behaviour of its own. Each one is simply a piece of data a class needs to read once and use as configuration.

> 💡 **Definition**
> 
> Value is an annotation that injects a single configuration value into a field or parameter by resolving a placeholder key against the application's configuration properties.

---

## 2. Why Do We Need It?

Hardcoding a port number or an external address directly inside Java code makes that value impossible to change without recompiling the application.

### 2.1 What Value Makes Possible

- Injecting a configuration value without hardcoding it inside the class
- Changing behaviour across environments purely through a properties file
- Supplying a sensible default when a property is not explicitly set
- Keeping configuration and code cleanly separated from each other

### 2.2 What Would Be Lost Without It

Without Value every configurable setting would need to be hardcoded or manually read from a properties file with custom lookup code scattered throughout the application.

| Without @Value | With @Value |
|---|---|
| Configuration values hardcoded directly in Java code | Configuration values injected straight from properties |
| Changing a setting requires recompiling the application | Changing a setting only requires editing a properties file |
| No built in way to supply a fallback default | A default value can be declared right inside the annotation |

This built in default support removes an entire category of null checks and manual fallback logic that would otherwise clutter a constructor or an initialization method.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Labeled Mail Slots**
> 
> A large mailroom has a wall of small slots each labeled with a specific name. Asking for the slot labeled app dot name always returns exactly whatever letter was placed there. Nobody searches through every slot hoping to find a match by type. The label itself is the entire lookup. Value works exactly the same way inside a Spring application. Instead of matching by type the way Autowired does it reads an exact label such as app dot name from the application's configuration and hands back precisely whatever content sits behind that label.

Just as a mailroom clerk never opens every slot hoping to find the right letter Spring never scans every property hoping for a match. The label alone decides the outcome.

![A wall of labeled mail slots where requesting an exact label delivers exact content mirroring Value looking up an exact property key and injecting its resolved value](../images/spring-boot-microservices-a-to-z-value/1787168457358-549366616.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Value resolves the target it injects.

### 4.1 Injects A Raw Property Not A Bean

The target of Value is a plain piece of data such as a string a number or a boolean rather than an object managed by the container.

### 4.2 Uses Placeholder Syntax

A Value expression wraps a property key inside a dollar sign and curly braces telling Spring exactly which configuration key to resolve.

This exact same placeholder syntax is what a Spring Boot application also uses inside its own properties file whenever one property references the value of another.

### 4.3 Supports A Default Fallback Value

Adding a colon followed by a fallback inside the placeholder lets Value supply a sensible default whenever the referenced property is missing.

### 4.4 Can Also Evaluate A SpEL Expression

Wrapping an expression inside a hash sign and curly braces instead of a dollar sign lets Value evaluate a Spring Expression Language expression rather than a plain property lookup.

### 4.5 Type Conversion Happens Automatically

Spring automatically converts the resolved text into the declared field type whether that target is a String an int a boolean or another simple type.

![Value injecting a raw property rather than a bean using placeholder syntax supporting a default fallback value and able to evaluate a SpEL expression](../images/spring-boot-microservices-a-to-z-value/1787168457805-193550817.png)

---

## 5. How It Works

The container follows a short and predictable sequence once it reaches a field marked Value.

1. Spring container finds a field marked Value
2. It reads the placeholder key written inside the annotation
3. It looks up that key across the application's configuration sources
4. The resolved value is assigned directly into the field

![Spring container finding a field marked Value reading the placeholder key looking it up in application properties and assigning the resolved value](../images/spring-boot-microservices-a-to-z-value/1787168458479-130397035.png)

---

## 6. Architecture & Components

Looking at how Value is declared shows it carries a single string attribute holding the placeholder or expression itself.

**java**

```java
@Target({ElementType.FIELD, ElementType.METHOD, ElementType.PARAMETER, ElementType.ANNOTATION_TYPE})
@Retention(RetentionPolicy.RUNTIME)
public @interface Value { String value();
}
```

This single string is everything Spring needs since it fully describes both the lookup key and any optional default the developer chose to include.

| Syntax | Purpose |
|---|---|
| dollar brace key | Looks up a plain property value |
| dollar brace key colon default | Falls back to a default when the key is missing |
| hash brace expression | Evaluates a SpEL expression instead of a plain lookup |

---

## 7. Setup & Configuration

A minimal Value usage reads a single property directly from application properties into a field.

**java**

```java
@Service
public class MailService { @Value("${mail.sender.address}") private String senderAddress;
}
```

At startup Spring looks up mail dot sender dot address inside application properties and assigns whatever string it finds there into senderAddress.

Changing this value later only requires editing the properties file. MailService itself never needs to be touched or recompiled again.

---

## 8. Basic Implementation

A slightly larger example shows Value supplying a default fallback alongside constructor injection.

**java**

```java
@Service
public class RateLimiter { private final int maxRequests; public RateLimiter(@Value("${rate.limit.max:100}") int maxRequests) { this.maxRequests = maxRequests; }
}
```

If rate dot limit dot max is missing from every configuration source RateLimiter still starts up cleanly using one hundred as the fallback value.

This kind of safe default is especially valuable for a setting that most environments never bother overriding but a handful of environments truly need to adjust.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond a simple single property lookup.

### 9.1 Value With A Default Versus SpEL

A dollar sign placeholder with a colon default handles the common case of a missing property while a hash sign expression unlocks full SpEL evaluation for more complex logic.

![Value with a dollar brace key and colon default falling back cleanly when a key is missing compared to Value with a hash brace SpEL expression evaluated at startup](../images/spring-boot-microservices-a-to-z-value/1787168459109-902883049.png)

### 9.2 Injecting Collections And Arrays

Value can also inject a comma separated property directly into an array or a list letting a single configuration entry expand into multiple values inside the class.

This is especially handy for a small list of allowed values such as a set of enabled feature names without needing a more complex configuration structure.

---

## 10. Practical / Real-World Usage

Real applications use Value constantly for the small pieces of configuration every service depends on.

- MailService reading a sender address directly from application properties
- RateLimiter reading a request limit with a safe default already built in
- A feature toggle read as a boolean controlling whether new logic runs
- An external API base address kept out of source code entirely

Every one of these examples shows the same underlying pattern where a small piece of external configuration flows straight into exactly the class that needs it.

![MailService reading a sender address property and RateLimiter reading a request limit property with a default value both resolved through Value](../images/spring-boot-microservices-a-to-z-value/1787168459565-109258040.png)

---

## 11. Error Handling & Troubleshooting

Value related problems usually trace back to a missing property or a type mismatch between the resolved text and the target field.

Reading the startup error message closely almost always names the exact missing key or the exact field that failed to convert saving a long guessing session.

| Symptom | What It Usually Means |
|---|---|
| Could not resolve placeholder error at startup | No matching property exists and no default was given |
| NumberFormatException while starting the application | The resolved text cannot convert into the target numeric type |
| Field stays at its default value unexpectedly | The property key does not match the one configured in properties |
| SpEL expression fails to evaluate | The expression syntax inside the hash braces contains a mistake |

> **Debugging Tip**
> 
> A could not resolve placeholder error almost always points at a typo in the property key. Comparing the exact key against the properties file usually finds the mismatch quickly.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can override any Value backed property by supplying a different value through a test specific properties file letting behaviour be verified under different configurations.

This makes it easy to verify how a class behaves under a missing property a very large value or an unexpected format without touching the production configuration at all.

### 12.2 Performance

Resolving a Value expression happens once during bean creation so there is no repeated lookup cost while the application is busy handling requests.

This one time resolution cost stands in contrast to reading a properties file manually on every request which would repeat unnecessary work throughout the life of the application.

### 12.3 Security

Value is commonly used to inject secrets such as an API key though the actual secret should come from a secure source rather than being committed directly inside a properties file.

A dedicated secrets manager or an environment variable is a safer source for that kind of sensitive value than a plain text properties file committed to a repository.

---

## 13. Best Practices

- Always provide a sensible default for a property that is not strictly required
- Keep secret values out of version control even when injected through Value
- Prefer constructor injection with Value over injecting directly into a field
- Use clear descriptive property keys that read naturally in a properties file
- Reserve SpEL expressions for cases a plain property lookup truly cannot handle

Following these practices keeps configuration readable and predictable even as the number of externally configurable settings grows across a larger application.

### Key Takeaway

1. Value injects a single raw configuration value rather than a managed bean
2. It resolves a placeholder key against the application's configuration sources
3. A colon inside the placeholder supplies a default when the key is missing
4. A hash sign placeholder unlocks full SpEL expression evaluation instead of a plain lookup

