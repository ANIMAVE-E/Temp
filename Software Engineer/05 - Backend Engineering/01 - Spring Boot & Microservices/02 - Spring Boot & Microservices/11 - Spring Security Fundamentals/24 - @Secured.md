# @Secured

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-secured

*Secured is a simple method annotation that restricts a method to callers carrying at least one of a fixed list of authorities.*

![A caller checked against a Secured authority list that either allows the method body to run or throws AccessDeniedException](../images/spring-boot-microservices-a-to-z-secured/1788000372884-257135114.png)

---

## 1. What is Secured?

Secured is one of the earliest method security annotations Spring Security shipped and it predates the SpEL based PreAuthorize style.

It takes a plain array of authority strings and allows the call when the caller holds at least one of them.

Unlike hasRole inside a PreAuthorize expression Secured requires the full ROLE_ prefix to be written out explicitly.

It supports no expressions at all which makes it simple but also far less flexible than the modern alternative.

> 💡 **Definition**
> 
> Secured is a method annotation that lists one or more authority strings and allows a call whenever the caller holds at least one of them with no SpEL expression support.

---

## 2. Why Secured Matters

Plenty of existing codebases were written before PreAuthorize became the standard choice.

Understanding Secured is necessary for reading and maintaining that still common legacy style even in newer projects.

### What Secured Provides

- A simple readable list of authorities without any expression syntax to learn
- A lightweight option for a plain either or role check
- Compatibility with existing legacy codebases still using this style
- A predictable OR relationship between every listed authority

---

## 3. Analogy: A Fixed Guest List At The Door

Think of Secured like a door guard holding a fixed printed guest list rather than making any judgment call.

> 💡 **Analogy**
> 
> A guard with a printed list only checks whether a name appears anywhere on that list. There is no reasoning involved beyond a simple match. Secured works exactly the same way checking a fixed list of authority strings with no expression logic at all.

![A guest checked against a fixed printed guest list either being allowed to enter or turned away](../images/spring-boot-microservices-a-to-z-secured/1788000373464-863185277.png)

---

## 4. Core Concepts

A short list of rules covers everything Secured supports.

### 4.1 The Required ROLE Prefix

Every value listed inside Secured must include the full ROLE_ prefix since no automatic prefixing happens the way it does with hasRole.

### 4.2 An Array Of Authority Strings

The annotation accepts an array so more than one acceptable authority can be listed together.

### 4.3 OR Logic Between Values

A caller only needs to match one of the listed values and there is no way to express an AND condition using Secured alone.

![The Secured annotation requiring the ROLE prefix accepting an array of authorities with OR logic between them](../images/spring-boot-microservices-a-to-z-secured/1788000374067-504012359.png)

---

## 5. How It Works

The same AOP proxy mechanism used by PreAuthorize also enforces Secured.

1. A caller invokes the annotated method through the AOP proxy
2. The proxy reads the fixed list of authorities declared on the annotation
3. It checks whether the current Authentication holds any one of those authorities
4. A match lets the call proceed into the real method body
5. No match results in AccessDeniedException before the real method runs

![A proxy comparing the current Authentication against a Secured authority list before allowing or blocking the call](../images/spring-boot-microservices-a-to-z-secured/1788000374758-695883147.png)

---

## 6. Architecture & Components

Secured relies on the same underlying infrastructure as every other method security annotation.

- The Secured annotation itself carrying a fixed array of authorities
- The securedEnabled flag controlling whether this annotation is active
- The same AOP proxy mechanism intercepting the call
- AuthorizationManager making the final decision

| Piece | Role |
|---|---|
| Secured | Carries a fixed array of required authority strings |
| securedEnabled | Feature flag that must be true for Secured to work |
| AOP proxy | Intercepts the call before the real method runs |
| AuthorizationManager | Makes the final allow or deny decision |

---

## 7. Setup & Configuration

Secured requires an explicit flag since it is disabled by default unlike PreAuthorize.

**java**

```java
@Configuration
@EnableMethodSecurity(securedEnabled = true)
public class MethodSecurityConfig {
}
```

Without setting securedEnabled to true every Secured annotation in the codebase is silently ignored.

---

## 8. Basic Implementation

A method restricted to a single role uses a one element array.

**java**

```java
@Secured("ROLE_ADMIN")
public void suspendAccount(Long accountId) { accountRepository.suspend(accountId);
}
```

Note the full ROLE_ prefix is required here even though hasRole in a SpEL expression would not need it.

---

## 9. Advanced Concepts

Multiple acceptable roles can be listed together for an OR style check.

### 9.1 Multiple Acceptable Roles

**java**

```java
@Secured({"ROLE_ADMIN", "ROLE_BILLING"})
public void cancelSubscription(Long subscriptionId) { subscriptionRepository.cancel(subscriptionId);
}
```

### 9.2 Migrating To PreAuthorize

A team modernizing legacy code typically replaces Secured with an equivalent hasAnyRole expression under PreAuthorize once richer logic becomes necessary.

![A decision between keeping legacy Secured annotations for simple cases or migrating to PreAuthorize for expression logic](../images/spring-boot-microservices-a-to-z-secured/1788000375426-414629739.png)

---

## 10. Practical / Real-World Usage

A billing operation is a typical place a legacy codebase still uses Secured today.

- cancelSubscription is restricted to ROLE_ADMIN or ROLE_BILLING
- A caller with either role can successfully cancel a subscription
- Any other caller receives a 403 response
- No expression logic is needed since the check is a plain either or role match

![A cancelSubscription method checking Secured against ROLE_ADMIN or ROLE_BILLING before allowing or denying the request](../images/spring-boot-microservices-a-to-z-secured/1788000376028-305232237.png)

---

## 11. Error Handling & Troubleshooting

Most Secured problems come from the missing configuration flag or a forgotten prefix.

| Problem | Likely Cause | Fix |
|---|---|---|
| Secured annotations appear to do nothing | securedEnabled was never set to true | Enable securedEnabled explicitly in the method security configuration |
| A role that should match never does | The ROLE_ prefix was left off the listed authority string | Always include the full ROLE_ prefix inside Secured |
| An AND condition cannot be expressed | Secured only supports OR logic across its listed values | Switch to PreAuthorize when AND logic is required |
| Two annotation styles conflict on the same method | Both Secured and PreAuthorize were mistakenly applied together | Use exactly one method security annotation style per method |

> **Note**
> 
> Always double check the ROLE_ prefix inside Secured. It is one of the most common silent mistakes when migrating between annotation styles.

---

## 12. Testing Performance & Security

### Testing

Use WithMockUser with different authorities to confirm a Secured method allows and denies exactly as the listed roles specify.

### Performance

A Secured check is a simple list membership comparison with negligible overhead.

### Security

Keep the listed authorities tightly scoped rather than including a broad role only for temporary convenience.

---

## 13. Best Practices

- Use Secured only for a plain either or role check with no additional logic needed
- Always write out the full ROLE_ prefix explicitly
- Migrate to PreAuthorize once a check needs anything beyond simple OR logic
- Avoid mixing Secured and PreAuthorize on the same method
- Keep the listed authorities as narrow as the actual requirement allows

### Key Takeaway

1. Secured checks a fixed array of authority strings with OR logic between them
2. It requires the full ROLE_ prefix unlike hasRole in a SpEL expression
3. securedEnabled must be set to true for Secured to take effect
4. PreAuthorize is the modern replacement whenever richer expression logic is needed

