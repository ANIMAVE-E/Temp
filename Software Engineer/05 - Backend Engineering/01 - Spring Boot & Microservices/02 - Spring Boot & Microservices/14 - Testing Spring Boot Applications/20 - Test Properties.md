# Test Properties

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-test-properties

*Test properties override individual configuration values directly on a test class without needing a whole separate profile or file.*

![Base application configuration overridden by a test specific property producing the final value used in a test](../images/spring-boot-microservices-a-to-z-test-properties/1788093864956-537110244.png)

---

## 1. What is Test Properties?

Test property overrides let a test change one or a handful of specific configuration values without creating an entirely new profile for the purpose.

The properties attribute on SpringBootTest accepts key value pairs applied directly and inline right on the test class.

TestPropertySource offers a similar override either inline or by pointing to a dedicated properties file.

This differs from the test profiles topic covered previously which switches an entire named environment rather than overriding a handful of specific values.

> 💡 **Definition**
> 
> Test properties override specific individual configuration values directly on a test class through the properties attribute or TestPropertySource without requiring a whole separate profile.

---

## 2. Why Test Properties Matter

Creating an entire new profile just to change one property value for a single test class is often unnecessary overhead.

Inline property overrides let a test change exactly what it needs directly at the point of use.

### What Test Properties Provide

- A lightweight way to override one or a few specific values for a single test
- No need to create an entirely new profile for a small targeted change
- Clear visibility of the override directly alongside the test class itself
- A predictable precedence order determining which value ultimately wins

---

## 3. Analogy: A Sticky Note Override On A Printed Manual

Think of test properties like writing a sticky note override on top of a printed manual for just today's rehearsal rather than reprinting the entire manual.

> 💡 **Analogy**
> 
> A director might stick a small note over one instruction in a printed manual just for today's rehearsal rather than reprinting the whole manual for one small change. The rest of the manual stays exactly as it was. Test property overrides work that same lightweight way changing exactly one value without touching the rest of the configuration.

![A sticky note override placed on a printed manual for a single rehearsal without reprinting the entire manual](../images/spring-boot-microservices-a-to-z-test-properties/1788093865642-746928600.png)

---

## 4. Core Concepts

A few mechanisms cover the different ways to override a specific property value for a test.

### 4.1 The properties Attribute

SpringBootTest accepts a properties attribute directly listing key value pairs to override inline on the test class.

### 4.2 TestPropertySource

This annotation offers a similar override either inline or by pointing to a dedicated test specific properties file.

### 4.3 A Predictable Precedence Order

Inline overrides take priority over a TestPropertySource file which in turn takes priority over an active profile file and finally the base configuration file.

![Test property override mechanisms including the inline properties attribute TestPropertySource and a dedicated test properties file](../images/spring-boot-microservices-a-to-z-test-properties/1788093866259-666024758.png)

---

## 5. How It Works

Property resolution follows a strict layered order with the most specific override always winning.

1. The base application.yml loads first providing default values
2. Any active profile file loads next overriding matching values
3. A TestPropertySource file if present loads next overriding further
4. An inline properties attribute loads last and takes final priority
5. The final resolved value reflects whichever override was most specific

![Base configuration profile file TestPropertySource file and inline properties each loading in order to produce a final resolved value](../images/spring-boot-microservices-a-to-z-test-properties/1788093866875-367210781.png)

---

## 6. Architecture & Components

A few pieces cooperate to give a test precise control over specific configuration values.

- The properties attribute on SpringBootTest for inline overrides
- TestPropertySource for inline or file based overrides
- The active profile's own properties file
- The base application.yml providing shared defaults

| Precedence | Source |
|---|---|
| Highest | Inline properties attribute on the test class |
| Second | TestPropertySource file or inline values |
| Third | The active profile's own properties file |
| Lowest | The base application.yml |

---

## 7. Setup & Configuration

The properties attribute on SpringBootTest is the simplest way to override a value inline.

**java**

```java
@SpringBootTest(properties = "app.rate-limit.max-requests=3")
class RateLimitTest {
}
```

This single line overrides just this one property for this specific test class without touching any properties file at all.

---

## 8. Basic Implementation

TestPropertySource offers the same capability with a slightly different syntax.

**java**

```java
@SpringBootTest
@TestPropertySource(properties = { "app.rate-limit.max-requests=3", "app.rate-limit.window-seconds=10"
})
class RateLimitTest {
}
```

Both properties here are overridden inline giving this test a deliberately low rate limit threshold to exercise.

---

## 9. Advanced Concepts

Understanding the exact precedence order avoids confusing override conflicts.

### 9.1 The Full Precedence Order

An inline properties attribute always wins over a TestPropertySource file which always wins over an active profile file which always wins over the base configuration.

### 9.2 Combining With Test Profiles

A test can activate a profile through ActiveProfiles while still overriding one or two specific values inline giving fine control on top of the broader profile switch.

![A precedence order running from the base application yml through the active profile file and TestPropertySource file up to the inline properties attribute](../images/spring-boot-microservices-a-to-z-test-properties/1788093867476-652972380.png)

---

## 10. Practical / Real-World Usage

Testing rate limiting behavior with a deliberately low threshold shows inline property overrides in action.

- RateLimitTest overrides max-requests down to a low value like three
- This low threshold makes it easy to exercise the rate limit being exceeded
- No separate profile or properties file is needed for this narrow test specific need
- The rest of the application's configuration stays completely untouched

![A RateLimitTest overriding max-requests inline to a low threshold to exercise rate limiting behavior directly](../images/spring-boot-microservices-a-to-z-test-properties/1788093868079-113902675.png)

---

## 11. Error Handling & Troubleshooting

Most test property problems come from an unexpected precedence conflict or a typo in the property key.

| Problem | Likely Cause | Fix |
|---|---|---|
| An override never seems to take effect | A typo in the property key does not match the real configuration property name | Verify the exact property key matches what the application reads |
| Two different overrides conflict unexpectedly | The precedence order was not accounted for when combining several override sources | Trace through the full precedence order to understand which value should win |
| A test passes locally but fails in CI with different values | A properties file present locally is missing or different in CI | Ensure test property files are committed and consistent across environments |
| An inline override silently gets overridden by something else | A TestPropertySource or profile file was assumed to have lower priority than it does | Confirm the inline properties attribute is the mechanism being used |

> **Note**
> 
> Inline properties on SpringBootTest always take the highest precedence. When an override does not seem to apply verify no higher precedence source is unintentionally providing the same key.

---

## 12. Testing Performance & Security

### Testing

Use inline property overrides for small targeted configuration changes and reserve full profiles for broader environment level differences.

### Performance

Property resolution adds negligible overhead regardless of how many override sources are layered together.

### Security

Never place a real credential directly inline in a test class. Keep sensitive test values in a properly managed test properties file excluded from source control where appropriate.

---

## 13. Best Practices

- Use inline property overrides for small targeted single test changes
- Reserve full test profiles for broader environment level differences
- Understand the full precedence order before combining several override sources
- Never place a real credential directly inline in a test class
- Keep property key names consistent and verified against the real application configuration

### Key Takeaway

1. Test properties override specific individual configuration values for a test
2. The properties attribute and TestPropertySource both support this override
3. Inline overrides take the highest precedence over any file based configuration
4. This mechanism complements rather than replaces the broader test profiles approach

