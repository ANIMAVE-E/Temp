# Permissions

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-permissions

*A permission is one specific fine grained capability granted to a caller rather than a broad category like a role.*

![An authenticated caller's plain permission authorities checked exactly against a hasAuthority rule to reach an access decision](../images/spring-boot-microservices-a-to-z-permissions/1787984389791-513970927.png)

---

## 1. What is Permissions?

A permission is one specific fine grained capability granted to a caller rather than a broad category like a role.

Spring Security represents a permission the exact same way it represents a role using a plain GrantedAuthority string just without the ROLE_ prefix.

hasAuthority and hasAnyAuthority are the expressions used to check a specific permission rather than hasRole.

Permissions can even apply down to one specific object instance through a PermissionEvaluator for fine grained scenarios.

> 💡 **Definition**
> 
> A permission is one specific fine grained capability represented as a plain GrantedAuthority string without the ROLE_ prefix reserved for roles.

---

## 2. Why Permissions Matter

Some access decisions need finer granularity than a broad role like ADMIN can reasonably express.

Permissions let an application grant exactly one narrow capability without bundling it into a much broader role.

### What Permissions Provide

- One narrow specific capability rather than a broad bundled category
- The ability to grant just what a caller needs and nothing more
- A natural complement layered alongside the broader roles
- Support for checking access down to one specific object instance when needed

---

## 3. Analogy: Individual Keys On A Keyring

Think of a permission like one individual key on a keyring opening exactly one specific door rather than a master key opening every door at once.

> 💡 **Analogy**
> 
> A job title tells people roughly what someone is responsible for in general. An individual key tells you exactly which one door that person can open. Permissions give an application that exact same precise door by door level of control.

![A person's keyring with one key opening one specific door and another key opening a different specific door](../images/spring-boot-microservices-a-to-z-permissions/1787984391067-383162038.png)

---

## 4. Core Concepts

A small set of specific ideas describe exactly how permissions are represented checked and combined with roles.

### 4.1 A Permission Is Also A GrantedAuthority

A permission is stored the exact same way a role is as a GrantedAuthority string simply without the ROLE_ prefix convention.

### 4.2 hasAuthority And hasAnyAuthority

hasAuthority checks for one specific permission string exactly as stored while hasAnyAuthority checks for any of several listed permissions.

### 4.3 Roles Bundling Permissions

A well designed system often maps each broad role to the specific set of permissions that role is meant to carry.

### 4.4 Object Level Permissions

A PermissionEvaluator can check a permission against one specific object instance rather than just a global capability.

| Check Style | Granularity |
|---|---|
| hasRole | A broad bundled category of capability |
| hasAuthority | One specific narrow capability |
| hasPermission with PermissionEvaluator | One capability scoped to a specific object instance |

![hasRole hasAuthority and hasPermission with PermissionEvaluator all producing a different granularity level](../images/spring-boot-microservices-a-to-z-permissions/1787984391975-478242828.png)

---

## 5. How It Works

Permission checks follow the exact same short evaluation as role checks with one key difference in how the string is compared.

No automatic prefix ever gets added to a permission string the way it does for a role.

1. A caller's specific permissions are populated as plain GrantedAuthority strings during authentication
2. An authorization rule references a permission using hasAuthority or hasAnyAuthority
3. That expression compares the exact string with no automatic prefix added
4. The comparison against the caller's authorities decides whether access is granted

![Permissions populated during authentication a hasAuthority rule comparing the exact string then deciding access](../images/spring-boot-microservices-a-to-z-permissions/1787984392941-259887022.png)

---

## 6. Architecture & Components

Permissions reuse the exact same GrantedAuthority and AuthorizationManager infrastructure roles already rely on.

The only real difference is which expression is used and whether the ROLE_ prefix convention applies.

- GrantedAuthority strings representing individual permissions without the ROLE_ prefix
- The hasAuthority and hasAnyAuthority expressions used in authorization rules
- An optional PermissionEvaluator for object instance scoped checks
- The same AuthorizationManager infrastructure roles already rely on

---

## 7. Setup & Configuration

No extra dependency is required beyond the spring-boot-starter-security earlier in this module.

**java**

```java
http.authorizeHttpRequests(auth -> auth.requestMatchers(HttpMethod.DELETE, "/orders/**").hasAuthority("DELETE_ORDER").anyRequest().authenticated());
```

The permission string here is compared exactly as stored with no automatic prefix applied.

---

## 8. Basic Implementation

Request level permission checks configured on a SecurityFilterChain.

**java**

```java
http.authorizeHttpRequests(auth -> auth.requestMatchers(HttpMethod.DELETE, "/orders/**").hasAuthority("DELETE_ORDER").requestMatchers("/reports/**").hasAnyAuthority("VIEW_REPORTS", "EXPORT_REPORTS").anyRequest().authenticated());
```

A method level permission check using an annotation covered more deeply later in this module.

**java**

```java
@PreAuthorize("hasAuthority('APPROVE_EXPENSE')")
public void approveExpense(Long expenseId) { expenseRepository.markApproved(expenseId);
}
```

---

## 9. Advanced Concepts

A real system often needs to translate a caller's broad role into the specific set of permissions that role is meant to unlock.

Some access decisions also need to consider one particular object instance rather than a capability in general.

### 9.1 Mapping Roles To Permissions

A common pattern loads a caller's role from storage and expands it into the full set of permissions that role is meant to grant.

![A loaded role expanded into its full set of individual permissions producing a complete permission set](../images/spring-boot-microservices-a-to-z-permissions/1787984394092-787214392.png)

### 9.2 Object Level Permission Checks

A custom PermissionEvaluator can decide whether a caller may edit one specific document rather than documents in general.

---

## 10. Practical / Real-World Usage

Permissions show up wherever a role alone would be either too broad or too imprecise for the actual requirement.

- Delete or approve style operations gated behind one narrow specific permission
- Reporting features split into separate view and export permissions
- Document editing restricted to specific owners through an object level permission check

![A document owner's edit request checked through a PermissionEvaluator against that specific document and allowed](../images/spring-boot-microservices-a-to-z-permissions/1787984394945-671694532.png)

---

## 11. Error Handling & Troubleshooting

Most permission related problems trace back to formatting inconsistencies or a mapping that grants more than intended.

| Problem | Likely Cause | Fix |
|---|---|---|
| A hasAuthority check never matches despite the caller appearing to have the permission | The stored authority accidentally carried a ROLE_ prefix that does not belong there | Store plain permission authorities without the ROLE_ prefix |
| A caller ends up with far more permissions than intended | A role to permission mapping accidentally granted too broad a set | Review and tighten the role to permission mapping |
| A custom PermissionEvaluator never gets invoked | It was never registered with the method security expression handler | Register the evaluator explicitly in the security configuration |
| Permission checks become unmanageably numerous across the codebase | Permissions were used for something broad enough that a role would fit better | Consolidate related permissions back under one role where appropriate |

> **Note**
> 
> Keep permission names specific and consistently formatted. A permission scheme that grows inconsistent quickly becomes harder to audit than the role model it was meant to improve on.

---

## 12. Testing Performance & Security

### Testing

Test each permission gated operation with a caller holding and a caller lacking that specific permission.

### Performance

Permission comparisons remain simple string checks with negligible overhead.

### Security

Grant only the narrowest permission a caller needs for their actual responsibilities.

---

## 13. Best Practices

- Store permission authorities as plain strings without the ROLE_ prefix
- Reach for hasAuthority and hasAnyAuthority for narrow specific checks
- Map roles to permissions deliberately rather than granting broad access by accident
- Reserve object level permission checks for scenarios that need that precision
- Grant callers only the narrowest permission their actual responsibilities require

### Key Takeaway

1. A permission is a plain GrantedAuthority string without the ROLE_ prefix
2. hasAuthority and hasAnyAuthority check permissions with an exact string comparison
3. Roles often expand into a mapped set of underlying permissions
4. Object level permission checks add precision that a plain role cannot express

