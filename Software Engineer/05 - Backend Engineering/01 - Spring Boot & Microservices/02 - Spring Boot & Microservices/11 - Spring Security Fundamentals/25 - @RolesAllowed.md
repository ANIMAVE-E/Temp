# @RolesAllowed

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-rolesallowed

*RolesAllowed is the standard JSR-250 annotation that restricts a method to callers holding at least one of a listed set of roles.*

![A caller checked against a RolesAllowed list that either allows the method body to run or throws AccessDeniedException](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000446574-24591568.png)

---

## 1. What is RolesAllowed?

RolesAllowed comes from the jakarta.annotation.security package rather than from Spring Security itself.

It is part of JSR-250 a standard originally defined for Java EE and later carried forward into Jakarta EE.

Spring Security automatically applies the ROLE_ prefix to each listed value the same way hasRole does inside a SpEL expression.

Because it is a standard annotation the exact same code can in principle run under other containers that also understand JSR-250.

> 💡 **Definition**
> 
> RolesAllowed is the standard JSR-250 annotation listing role names that Spring Security automatically prefixes with ROLE_ when checking the current caller.

---

## 2. Why RolesAllowed Matters

Some teams prefer a vendor neutral standard annotation over a Spring specific one for portability reasons.

RolesAllowed offers that portability while still integrating cleanly with the rest of Spring Security's method security infrastructure.

### What RolesAllowed Provides

- A standard annotation defined outside of Spring Security itself
- Automatic ROLE_ prefixing unlike the older Secured annotation
- Compatibility with codebases that value standard Java annotations
- A simple OR relationship across every listed role

---

## 3. Analogy: A Universal Access Badge Standard

Think of RolesAllowed like a universal employee badge format recognized across many different office buildings rather than one proprietary card system.

> 💡 **Analogy**
> 
> A proprietary badge only works in the one building that issued it. A universal badge standard works across many different buildings because every reader understands the same format. RolesAllowed plays that same standardizing role letting the same annotation style work across different containers that support JSR-250.

![An employee's standard access badge working across two different office buildings](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000447239-255286762.png)

---

## 4. Core Concepts

A small set of ideas covers everything needed to use RolesAllowed correctly.

### 4.1 The JSR-250 Standard

RolesAllowed originates from a Java standard rather than from Spring Security's own codebase.

### 4.2 Automatic ROLE Prefixing

Spring Security automatically adds the ROLE_ prefix to each listed value so RolesAllowed("ADMIN") behaves the same as hasRole('ADMIN').

### 4.3 Related Annotations

The same JSR-250 package also defines PermitAll and DenyAll for methods that should always be open or always be blocked.

![The JSR-250 standard providing automatic ROLE prefixing portability and the related PermitAll and DenyAll annotations](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000447811-980832068.png)

---

## 5. How It Works

The exact same AOP proxy mechanism used by PreAuthorize and Secured also enforces RolesAllowed.

1. A caller invokes the annotated method through the AOP proxy
2. Spring Security applies the ROLE_ prefix to each listed value automatically
3. It checks whether the current Authentication holds any one of those prefixed roles
4. A match lets the call proceed into the real method body
5. No match results in AccessDeniedException before the real method runs

![A proxy applying the ROLE prefix automatically then comparing against the current Authentication before allowing or blocking the call](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000448413-113864142.png)

---

## 6. Architecture & Components

RolesAllowed sits alongside the other three method security annotation styles covered in this module.

- RolesAllowed itself carrying a list of role names
- The jsr250Enabled flag controlling whether this annotation is active
- The same AOP proxy mechanism shared with PreAuthorize and Secured
- AuthorizationManager making the final decision

| Annotation | Style | ROLE Prefix |
|---|---|---|
| RolesAllowed | JSR-250 standard list of roles | Applied automatically |
| Secured | Spring Security list of authorities | Must be written explicitly |
| PreAuthorize | SpEL expression evaluated before invocation | Applied automatically inside hasRole |
| PostAuthorize | SpEL expression evaluated after invocation | Applied automatically inside hasRole |

---

## 7. Setup & Configuration

RolesAllowed requires its own explicit flag just like Secured does.

**java**

```java
@Configuration
@EnableMethodSecurity(jsr250Enabled = true)
public class MethodSecurityConfig {
}
```

Without setting jsr250Enabled to true every RolesAllowed annotation in the codebase is silently ignored.

---

## 8. Basic Implementation

A method restricted to a single role lists just that one value.

**java**

```java
@RolesAllowed("ADMIN")
public void archiveProject(Long projectId) { projectRepository.archive(projectId);
}
```

No ROLE_ prefix appears in the annotation itself since Spring Security applies it automatically.

---

## 9. Advanced Concepts

Multiple roles can be listed together and the related annotations round out the JSR-250 family.

### 9.1 Multiple Acceptable Roles

**java**

```java
@RolesAllowed({"SUPPORT", "MANAGER"})
public void approveRefund(Long refundId) { refundRepository.approve(refundId);
}
```

### 9.2 PermitAll And DenyAll

PermitAll explicitly marks a method as open to any authenticated caller while DenyAll blocks every caller regardless of role.

![The method security annotation family showing RolesAllowed Secured PreAuthorize and PostAuthorize side by side](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000448995-555285264.png)

---

## 10. Practical / Real-World Usage

A support ticket system commonly restricts a refund approval method to a small set of roles.

- approveRefund lists both SUPPORT and MANAGER as acceptable roles
- A caller with either role can successfully approve the refund
- Any other authenticated caller receives a 403 response
- The team chose RolesAllowed here specifically to keep the codebase container neutral

![An approveRefund method checking RolesAllowed against SUPPORT or MANAGER before allowing or denying the request](../images/spring-boot-microservices-a-to-z-rolesallowed/1788000449578-14679380.png)

---

## 11. Error Handling & Troubleshooting

Most RolesAllowed problems come from the missing configuration flag or confusion with the Secured prefix rule.

| Problem | Likely Cause | Fix |
|---|---|---|
| RolesAllowed annotations appear to do nothing | jsr250Enabled was never set to true | Enable jsr250Enabled explicitly in the method security configuration |
| A role written with ROLE_ prefix never matches | The prefix was added manually causing a double prefix mismatch | List only the bare role name and let Spring Security add the prefix |
| Team confuses RolesAllowed and Secured prefix rules | Both annotations look similar but handle the ROLE prefix differently | Document the difference clearly or standardize on one annotation style |
| A method meant to be fully open still requires authentication | PermitAll was not applied and RolesAllowed was used instead | Use PermitAll explicitly for methods with no role requirement |

> **Note**
> 
> Never write the ROLE_ prefix inside RolesAllowed. Spring Security adds it automatically and a manual prefix creates a mismatch that silently denies every caller.

---

## 12. Testing Performance & Security

### Testing

Use WithMockUser with different roles to confirm a RolesAllowed method allows and denies exactly as the listed roles specify.

### Performance

A RolesAllowed check is a simple list membership comparison with negligible overhead identical to Secured.

### Security

Keep the listed roles tightly scoped and review them the same way any other access control rule would be reviewed.

---

## 13. Best Practices

- Choose RolesAllowed when container portability or standard annotations matter to the team
- Never write the ROLE_ prefix manually inside RolesAllowed
- Use PermitAll and DenyAll explicitly rather than an empty or misleading RolesAllowed list
- Standardize on one method security annotation style across a codebase where practical
- Document the prefix difference between RolesAllowed and Secured for new team members

### Key Takeaway

1. RolesAllowed is the standard JSR-250 annotation for role based method security
2. Spring Security automatically applies the ROLE_ prefix to each listed value
3. jsr250Enabled must be set to true for RolesAllowed to take effect
4. PermitAll and DenyAll from the same package cover fully open or fully blocked methods

