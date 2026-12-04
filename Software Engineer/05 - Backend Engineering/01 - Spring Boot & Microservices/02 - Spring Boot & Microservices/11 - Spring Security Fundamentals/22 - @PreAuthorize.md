# @PreAuthorize

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-preauthorize

*PreAuthorize evaluates a SpEL expression before a method runs and blocks the call entirely when that expression returns false.*

![A caller checked against a PreAuthorize expression that either allows the method body to run or throws AccessDeniedException](../images/spring-boot-microservices-a-to-z-preauthorize/1788000234768-899183780.png)

---

## 1. What is PreAuthorize?

PreAuthorize is a method annotation that takes a SpEL expression and evaluates it before the annotated method ever executes.

A false result throws AccessDeniedException and the real method body never runs at all.

The expression can reference roles authorities method parameters and the current principal.

It is the most commonly used method security annotation because of how expressive its SpEL support is.

> 💡 **Definition**
> 
> PreAuthorize is a method annotation that evaluates a SpEL expression before invocation and prevents the method from running at all when that expression evaluates to false.

---

## 2. Why PreAuthorize Matters

Checking access before a method runs prevents any partial side effect from happening on an unauthorized call.

SpEL expressions let a rule reference the actual method arguments rather than only a static role name.

### What PreAuthorize Provides

- A guarantee that the method body never runs when the expression fails
- Access to method parameters directly inside the expression
- Support for combining several conditions with SpEL logical operators
- A natural place to express ownership checks close to the business logic

---

## 3. Analogy: A Bouncer Checking ID Before The Door Opens

Think of PreAuthorize like a bouncer who checks an ID before ever opening the door rather than letting someone in and checking afterward.

> 💡 **Analogy**
> 
> A bouncer inspects an ID at the door and only opens it once the requirement is met. Nobody ever steps inside without first passing that check. PreAuthorize enforces that exact same before the fact guarantee on a method call.

![A bouncer checking an ID before opening the door either allowing entry or turning the visitor away](../images/spring-boot-microservices-a-to-z-preauthorize/1788000235568-155864841.png)

---

## 4. Core Concepts

A handful of SpEL building blocks cover most PreAuthorize expressions.

### 4.1 hasRole And hasAuthority

These functions check whether the current Authentication carries a specific role or authority.

### 4.2 Referencing Method Parameters

A method parameter can be referenced directly inside the expression using its name prefixed with a hash symbol.

### 4.3 Referencing The Principal

The keyword principal gives the expression direct access to the currently authenticated UserDetails or custom principal object.

![A SpEL expression built from hasRole hasAuthority a method parameter reference and a principal reference](../images/spring-boot-microservices-a-to-z-preauthorize/1788000236196-15406341.png)

---

## 5. How It Works

The proxy resolves method arguments into the expression context before evaluating the rule.

1. A caller invokes the annotated method through the AOP proxy
2. The proxy binds method arguments into the SpEL evaluation context
3. The expression is evaluated against the current Authentication and bound arguments
4. A true result lets the call proceed into the real method body
5. A false result throws AccessDeniedException before the real method ever runs

![A proxy binding method arguments then evaluating an expression that either proceeds to the real method or throws an exception](../images/spring-boot-microservices-a-to-z-preauthorize/1788000236930-872932074.png)

---

## 6. Architecture & Components

PreAuthorize sits on top of the same infrastructure the rest of method-level security relies on.

- The PreAuthorize annotation itself carrying the SpEL expression
- A MethodSecurityExpressionHandler that resolves the expression context
- AuthorizationManager making the final allow or deny decision
- The AOP proxy intercepting the call before it reaches the real method

| Piece | Role |
|---|---|
| PreAuthorize | Carries the SpEL expression evaluated before invocation |
| MethodSecurityExpressionHandler | Resolves the expression evaluation context |
| AuthorizationManager | Makes the final allow or deny decision |
| AOP proxy | Intercepts the call before the real method runs |

---

## 7. Setup & Configuration

PreAuthorize works automatically once method-level security is enabled since prePostEnabled defaults to true.

**java**

```java
@Configuration
@EnableMethodSecurity
public class MethodSecurityConfig {
}
```

No further setup is needed before annotating a method with PreAuthorize.

---

## 8. Basic Implementation

A simple role based check is the most common starting point.

**java**

```java
@PreAuthorize("hasRole('ADMIN')")
public void deleteAccount(Long accountId) { accountRepository.deleteById(accountId);
}
```

This expression allows the call only when the current caller carries the ADMIN role.

---

## 9. Advanced Concepts

Expressions can reference method parameters directly to build ownership style checks.

### 9.1 Ownership Checks Using Parameters

**java**

```java
@PreAuthorize("hasRole('ADMIN') or #accountId == principal.accountId")
public Account getAccount(Long accountId) { return accountRepository.findById(accountId).orElseThrow();
}
```

### 9.2 Combining Multiple Conditions

SpEL logical operators such as and or and not let a single expression combine several role and ownership checks together.

![An expression referencing a method parameter to compare against the authenticated principal's account id](../images/spring-boot-microservices-a-to-z-preauthorize/1788000237664-755162253.png)

---

## 10. Practical / Real-World Usage

An order update endpoint often needs to allow either an admin or the actual order owner.

- hasRole checks whether the caller is an administrator
- An ownership comparison checks whether the caller placed the order themselves
- Either condition being true allows the update to proceed
- Every other caller receives a 403 response translated from AccessDeniedException

![An updateOrder method checking hasRole ADMIN or ownership before allowing the update or returning 403 Forbidden](../images/spring-boot-microservices-a-to-z-preauthorize/1788000238265-251910730.png)

---

## 11. Error Handling & Troubleshooting

Most PreAuthorize problems come from a subtle SpEL mistake or a missing configuration flag.

| Problem | Likely Cause | Fix |
|---|---|---|
| The annotation appears to be ignored entirely | EnableMethodSecurity was never added to any configuration class | Add the annotation to enable method-level security |
| A parameter reference fails to resolve | The parameter name was stripped during compilation without debug info | Compile with parameter names retained or use an explicit paramName attribute |
| An expression always evaluates to false unexpectedly | A typo in the role or authority string does not match what is granted | Verify the exact string used matches the granted authority |
| AccessDeniedException is not translated into a clean 403 response | No handler is registered for AccessDeniedException | Add an AccessDeniedHandler or exception handler for that type |

> **Note**
> 
> Keep expressions short and readable. A long tangled SpEL expression is much harder to review for a subtle security mistake than a short clear one.

---

## 12. Testing Performance & Security

### Testing

Use @WithMockUser with different roles and different method arguments to exercise every branch of a PreAuthorize expression.

### Performance

SpEL evaluation is fast for typical expressions and adds negligible overhead compared to the method's own work.

### Security

Never rely on a client supplied value alone inside an expression without also verifying it against server side authenticated data.

---

## 13. Best Practices

- Keep expressions short and easy to review at a glance
- Prefer hasRole and hasAuthority over hardcoded string comparisons
- Use parameter references for ownership checks rather than a separate lookup in the method body
- Combine conditions with clear SpEL operators rather than deeply nested logic
- Write a test for every distinct outcome an expression can produce

### Key Takeaway

1. PreAuthorize evaluates a SpEL expression before the method runs
2. A false result blocks the call entirely and throws AccessDeniedException
3. Expressions can reference roles authorities method parameters and the principal
4. Method-level security must be enabled for PreAuthorize to take effect

