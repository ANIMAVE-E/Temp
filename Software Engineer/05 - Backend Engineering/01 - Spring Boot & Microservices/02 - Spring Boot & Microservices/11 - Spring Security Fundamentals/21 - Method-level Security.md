# Method-level Security

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-method-level-security

*Method-level security enforces access rules directly on individual methods rather than only at the request URL level.*

![A caller intercepted by an AOP security proxy that checks authorization before allowing the actual method body to run](../images/spring-boot-microservices-a-to-z-method-level-security/1788000162912-145137892.png)

---

## 1. What is Method-level Security?

Method-level security places an access rule directly on a service or repository method using an annotation.

Spring Security implements this using AOP proxies that intercept a method call before it ever reaches the real implementation.

@EnableMethodSecurity turns this feature on for an application and several annotation styles can then be used on individual methods.

This complements URL based security by protecting logic that might be called from more than one entry point.

> 💡 **Definition**
> 
> Method-level security is an AOP proxy based mechanism that checks an authorization rule attached directly to a method before allowing that method's real body to execute.

---

## 2. Why Method-level Security Matters

URL based rules only protect a request path but a service method can sometimes be reached through more than one controller or even a scheduled job.

Attaching the rule directly to the method guarantees protection no matter how that method gets called.

### What Method-level Security Provides

- Protection that follows the method itself rather than a specific URL
- Fine grained rules expressed close to the business logic they guard
- Consistent enforcement across controllers scheduled jobs and message listeners
- Support for expressions that reference method arguments and return values

---

## 3. Analogy: Guards At Every Room Not Just The Front Door

Think of method-level security like a building that stations a guard at every sensitive room in addition to the guard at the front entrance.

> 💡 **Analogy**
> 
> A front door guard only checks people entering the building. A server room and a finance office each need their own guard checking a different requirement regardless of how someone reached that hallway. Method-level security adds that same room by room protection layered on top of the building's front entrance check.

![A building with a front door guard plus separate guards stationed at a server room and a finance office](../images/spring-boot-microservices-a-to-z-method-level-security/1788000163565-525338782.png)

---

## 4. Core Concepts

One enabling annotation and a set of feature flags control which annotation styles are active.

### 4.1 @EnableMethodSecurity

This class level annotation turns on method-level security for the whole application.

### 4.2 prePostEnabled

This flag enables the modern @PreAuthorize and @PostAuthorize annotations and defaults to true.

### 4.3 securedEnabled And jsr250Enabled

These flags separately enable the older @Secured annotation and the standard @RolesAllowed annotation.

![EnableMethodSecurity controlling prePostEnabled securedEnabled and jsr250Enabled feature flags](../images/spring-boot-microservices-a-to-z-method-level-security/1788000164132-152917685.png)

---

## 5. How It Works

A proxy wraps every bean that has a secured method and intercepts calls made from outside that bean.

1. A caller invokes a method on what looks like the original bean
2. The call reaches an AOP proxy wrapping that bean first
3. The proxy evaluates the annotation's rule against the current Authentication
4. A passing rule lets the call proceed into the real method body
5. A failing rule throws AccessDeniedException before the real method ever runs

![A proxy intercepting a method call evaluating an annotation rule and either delegating to the real method or throwing AccessDeniedException](../images/spring-boot-microservices-a-to-z-method-level-security/1788000164748-918052350.png)

---

## 6. Architecture & Components

A few cooperating pieces implement method-level security under the hood.

- @EnableMethodSecurity turning the feature on
- An AOP proxy generated for each bean containing a secured method
- A method interceptor evaluating the specific annotation on each call
- AuthorizationManager the same infrastructure URL based rules already rely on

| Piece | Role |
|---|---|
| @EnableMethodSecurity | Turns on method-level security for the application |
| AOP proxy | Wraps a bean to intercept external calls to its methods |
| Method interceptor | Evaluates the annotation's rule on each intercepted call |
| AuthorizationManager | Shared infrastructure that makes the actual allow or deny decision |

---

## 7. Setup & Configuration

A single annotation on a configuration class turns on method-level security.

**java**

```java
@Configuration
@EnableMethodSecurity
public class MethodSecurityConfig {
}
```

prePostEnabled defaults to true so @PreAuthorize and @PostAuthorize work immediately without any extra flag.

---

## 8. Basic Implementation

A rule attached directly to a service method is enough to protect it regardless of caller.

**java**

```java
@Service
public class PayrollService { @PreAuthorize("hasRole('HR')") public Salary calculateSalary(Long employeeId) { return salaryRepository.compute(employeeId); }
}
```

Every external call into calculateSalary now passes through the security proxy before the real computation runs.

---

## 9. Advanced Concepts

The proxy based mechanism has one important limitation worth understanding early.

### 9.1 The Self Invocation Limitation

A method calling another secured method on the same object through this bypasses the proxy entirely since the call never leaves the bean.

### 9.2 Combining With URL Security

Many applications use URL based rules as a coarse first layer and method-level rules as a finer second layer applied to the underlying service logic.

![A self invocation call through this bypassing the AOP proxy and skipping the security check](../images/spring-boot-microservices-a-to-z-method-level-security/1788000165315-350646566.png)

---

## 10. Practical / Real-World Usage

A payroll service commonly attaches different rules to different sensitive methods.

- calculateSalary requires the HR role
- approvePayroll requires the more restrictive FINANCE_MANAGER role
- Both rules apply no matter which controller or scheduled job calls into the service

![A PayrollService with calculateSalary requiring the HR role and approvePayroll requiring the FINANCE_MANAGER role](../images/spring-boot-microservices-a-to-z-method-level-security/1788000165867-756969625.png)

---

## 11. Error Handling & Troubleshooting

Most method-level security problems come from the self invocation limitation or a missing enabling annotation.

| Problem | Likely Cause | Fix |
|---|---|---|
| A secured method runs without any check | @EnableMethodSecurity was never added to any configuration class | Add the annotation to a configuration class |
| A rule appears to be ignored entirely | The call happened through self invocation bypassing the proxy | Refactor the call through a separate injected bean instead |
| @Secured or @RolesAllowed silently does nothing | The matching feature flag was never enabled | Enable securedEnabled or jsr250Enabled explicitly |
| AccessDeniedException is thrown for a caller that should be allowed | The SpEL expression references the wrong role or authority name | Verify the exact authority string matches what is granted |

> **Note**
> 
> Split logic that needs to call itself with a secured rule into a separate collaborating bean so the AOP proxy gets invoked.

---

## 12. Testing Performance & Security

### Testing

Use @WithMockUser in a Spring test context to call a secured method with different roles and confirm the expected allow or deny outcome.

### Performance

The proxy interception adds negligible overhead compared to the actual business logic each method performs.

### Security

Do not rely on method-level security alone for logic reachable from an unauthenticated public endpoint. Combine it with a proper URL based rule.

---

## 13. Best Practices

- Layer method-level rules on top of URL based rules rather than relying on just one
- Avoid self invocation for any method that carries a security annotation
- Keep expressions simple and readable rather than deeply nested SpEL logic
- Write a test for every distinct role outcome a secured method can produce
- Enable only the annotation styles an application uses

### Key Takeaway

1. Method-level security attaches an access rule directly to a method
2. @EnableMethodSecurity turns the feature on through configurable feature flags
3. An AOP proxy intercepts external calls to enforce the attached rule
4. Self invocation through this bypasses the proxy and skips the check

