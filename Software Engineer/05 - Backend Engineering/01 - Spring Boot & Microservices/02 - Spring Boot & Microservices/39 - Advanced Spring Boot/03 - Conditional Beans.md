# Conditional Beans

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-conditional-beans-m39

*A conditional bean only gets registered into the application context when a specific condition evaluates to true at startup.*

![A bean definition evaluated against a condition and either registered or skipped based on the result](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507589519-493961171.png)

---

## 1. What are Conditional Beans?

A conditional bean is a normal Spring bean guarded by an annotation that decides whether it gets created at all.

Spring evaluates the condition during the bean definition phase before any instantiation happens.

A bean whose condition fails never gets created and never appears in the application context at all.

> 💡 **Definition**
> 
> A conditional bean is a bean definition paired with a condition that Spring checks before deciding whether to register it. Conditional and its family of annotations such as ConditionalOnProperty let a bean activate only when a specific property profile or custom check passes. A bean whose condition fails is skipped entirely rather than created and then discarded.

---

## 2. Why Conditional Beans Matter

Different environments and features often need a different bean implementation for the exact same interface.

Conditional beans let one codebase declare every variant while only the right one activates at runtime.

### What Conditional Beans Enable

- Swapping an implementation between local development and production without branching code
- Feature flagged beans that only activate when a property explicitly turns them on
- Environment specific wiring without scattering if statements through business logic
- Clean separation between what a bean does and when it should exist at all

---

## 3. Analogy: The Weather-Activated Sign

A weather activated road sign only lights up when its rain sensor detects rain and stays dark the rest of the time.

> 💡 **Analogy**
> 
> A road sign wired to a rain sensor only lights up its warning message while rain is falling. On a dry day the sign stays completely dark using no power and showing no message. A conditional bean behaves the same way inside a Spring application. It only comes to life when its condition is satisfied and stays entirely absent from the context otherwise.

![A weather activated sign lighting up when rain is detected and staying off when conditions are dry](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507590476-16310657.png)

---

## 4. Core Concepts

Spring offers ready made conditional annotations alongside the ability to write a fully custom one.

### 4.1 Built In Conditional Annotations

ConditionalOnProperty Profile and ConditionalOnExpression each activate a bean based on a property a profile name or a SpEL expression.

### 4.2 Writing A Custom Condition

Implementing the Condition interface directly allows arbitrary logic such as checking an environment variable or the operating system.

![Built in conditional annotations and a custom condition class both feeding into the final bean registration decision](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507591210-341134569.png)

---

## 5. How It Works

Condition evaluation happens as part of the context refresh process before any bean is created.

1. The application context begins its refresh process at startup
2. Every candidate bean definition is scanned for an attached condition
3. Spring calls the condition's matches method to evaluate it
4. A bean is instantiated only if its condition returned true otherwise its definition is excluded

![The context refresh scanning bean definitions and instantiating only those whose condition matches method returns true](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507591925-180204807.png)

---

## 6. Architecture & Components

A custom Condition implementation gives full access to the application context during evaluation.

- The Condition interface exposing one matches method receiving the current context and metadata
- ConditionContext giving access to the environment bean factory and resource loader during evaluation
- AnnotatedTypeMetadata describing the annotated class or method being evaluated
- Multiple conditions combined on one bean requiring every one of them to pass

| Annotation | Activates When |
|---|---|
| @ConditionalOnProperty | A specified property matches an expected value |
| @Profile | A specified Spring profile is currently active |
| @ConditionalOnExpression | A SpEL expression evaluates to true |
| @Conditional(CustomCondition.class) | A custom matches method returns true |

---

## 7. Setup & Configuration

A configuration class can define two competing beans each guarded by a different property value.

**java**

```java
@Configuration
public class PaymentGatewayConfig {

    @Bean
    @ConditionalOnProperty(name = "payment.gateway", havingValue = "mock")
    public PaymentGateway mockGateway() {
        return new MockPaymentGateway();
    }

    @Bean
    @ConditionalOnProperty(name = "payment.gateway", havingValue = "stripe")
    public PaymentGateway stripeGateway() {
        return new StripePaymentGateway();
    }
}
```

Only one of these two beans ever registers depending on the value configured for payment.gateway.

---

## 8. Basic Implementation

A fully custom condition can check anything reachable from the evaluation context such as an operating system property.

**java**

```java
public class LinuxCondition implements Condition {

    @Override
    public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
        String os = System.getProperty("os.name").toLowerCase();
        return os.contains("linux");
    }
}

@Bean
@Conditional(LinuxCondition.class)
public FileWatcher linuxFileWatcher() {
    return new LinuxFileWatcher();
}
```

linuxFileWatcher only registers when the application is running on a Linux host.

---

## 9. Advanced Concepts

Conditions can be combined and expressed with more flexibility than a single simple check.

### 9.1 Combining Multiple Conditions

Listing several condition classes together on one bean requires every one of them to pass before the bean registers.

### 9.2 SpEL Based Conditions

ConditionalOnExpression evaluates a full SpEL expression giving more flexibility than a simple property equality check.

![A candidate bean checked against two conditions in sequence and only accepted once both conditions are satisfied](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507592675-699893330.png)

---

## 10. Practical / Real-World Usage

Conditional beans commonly separate environment specific and feature specific wiring cleanly.

- A mock payment gateway active during local development and a real one active in production
- A feature flagged bean that only activates once a rollout property is explicitly enabled
- A cloud provider specific bean chosen based on which environment property is set
- A debug only bean that adds verbose logging active only under a development profile

![An application choosing between a mock and a real payment gateway plus a feature flagged bean across local and production profiles](../images/spring-boot-microservices-a-to-z-conditional-beans-m39/1788507593342-335714672.png)

---

## 11. Error Handling & Troubleshooting

Most conditional bean bugs come from a condition that silently never matches or two conditions that both match unexpectedly.

| Problem | Likely Cause | Fix |
|---|---|---|
| A required bean is missing at runtime with no clear error | Its condition silently never matched under the current configuration | Enable the debug auto configuration report or add logging inside the condition |
| Two competing beans both register causing ambiguity | Their conditions were not mutually exclusive for the given configuration | Review the condition values to guarantee only one can match at a time |
| A custom condition throws an exception during evaluation | It tried accessing a bean or resource not yet available this early in startup | Access only the environment and metadata rather than other beans inside a condition |
| A conditional bean activates in the wrong environment | The guarding property or profile was misconfigured for that environment | Double check the exact property name and value expected by the condition |

> **Note**
> 
> A Condition implementation runs very early during context startup. Trying to inject or look up another bean from inside matches can fail since that other bean may not exist yet at this point in the startup sequence.

---

## 12. Testing Performance & Security

### Testing

Test each conditional bean under every relevant property or profile combination using ApplicationContextRunner.

### Performance

Condition evaluation adds negligible overhead since it runs once per bean definition during startup rather than on every request.

### Security

Ensure a security sensitive bean's condition cannot be satisfied unintentionally in a production environment through a misconfigured property.

---

## 13. Best Practices

- Make competing conditions mutually exclusive so exactly one bean ever wins
- Prefer a built in conditional annotation over a custom Condition whenever it fits the need
- Keep a custom Condition implementation limited to environment and metadata checks
- Document what property or profile each conditional bean depends on
- Test every meaningful combination of conditions rather than only the default configuration

### Key Takeaway

1. A conditional bean only registers when its attached condition evaluates to true at startup
2. Built in annotations cover common cases while a custom Condition covers anything else
3. Condition evaluation happens early during context refresh before any bean instantiation
4. Well designed conditions stay mutually exclusive to avoid ambiguity between competing beans

