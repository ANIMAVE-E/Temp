# Validation Groups

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-validation-groups

*Validation Groups let a single DTO carry different sets of constraints for different operations. The same class can then express different rules for creating versus updating a resource.*

![Validation groups using marker interfaces to tag constraints per group](../images/spring-boot-microservices-a-to-z-validation-groups/1787222420138-218986965.png)

---

## 1. What are Validation Groups?

Validation Groups are marker interfaces used to categorize constraints on a class. They let you activate only a specific subset of rules during a given validation pass rather than always checking everything.

Every constraint annotation has a groups attribute defaulting to the built in Default group. This is what gets checked when no group is explicitly specified.

By assigning constraints to custom group interfaces and specifying which group is active through Validated you can validate the exact same DTO differently depending on the operation being performed.

> 💡 **Definition**
> 
> Validation Groups are marker interfaces that let a single class apply different subsets of its constraints depending on which group is activated during validation.

---

## 2. Why Validation Groups Matter

Without groups a field that is required on creation but optional on update forces you to either create two separate DTOs or write manual validation logic outside of Bean Validation entirely.

### What Validation Groups give you

- One DTO reused across create and update operations with different rules
- Declarative expression of operation specific validation differences
- Less duplication than maintaining entirely separate DTOs per operation
- The ability to order validation into distinct phases with group sequences
- A standard Jakarta Validation native mechanism and not a custom workaround

---

## 3. Analogy: The Shared Question Bank

Think of Validation Groups like a shared question bank used to build two different exams. The same pool of questions exists but each exam only pulls the specific questions tagged for it.

> 💡 **Analogy**
> 
> The DTO is the question bank. Each constraint's group tag decides which exam or operation that question belongs to.

![Validation groups analogy as a shared question bank producing different exam question sets](../images/spring-boot-microservices-a-to-z-validation-groups/1787222420855-922904201.png)

---

## 4. Core Concepts

A few pieces make validation groups work together.

- groups attribute on every constraint specifies which group it belongs to
- Default group implicitly assigned when groups is not set explicitly
- Group interfaces are plain marker interfaces with no methods
- Validated's value attribute specifies which group to activate

![Validation groups core concepts groups attribute Default group group interfaces](../images/spring-boot-microservices-a-to-z-validation-groups/1787222421489-544913932.png)

---

## 5. How It Works

Each constraint on a DTO is tagged explicitly or implicitly with one or more groups. When validation runs with a specific group active only constraints tagged for that group are checked.

Passing Validated(OnCreate.class) to a controller method means only constraints tagged OnCreate plus any tagged Default if included are evaluated. Everything else is skipped for that call.

![DTO with tagged constraints Validated OnCreate class checking only tagged constraints](../images/spring-boot-microservices-a-to-z-validation-groups/1787222422125-683145617.png)

---

## 6. Architecture & Components

Validation groups fit directly into the standard validation pipeline adding a filtering step before constraints are evaluated.

- Group marker interfaces such as OnCreate and OnUpdate
- groups attribute set per constraint on the shared DTO
- Validated at the controller method parameter specifies the active group
- GroupSequence defines an explicit order across multiple groups

---

## 7. Setup & Configuration

No special configuration beyond the validation starter is required. Groups are a core part of the Jakarta Validation specification.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A UserDTO where password is required only during creation using two group interfaces.

**java**

```java
public interface OnCreate {}
public interface OnUpdate {} public class UserDTO { @NotBlank(groups = { OnCreate.class, OnUpdate.class }) private String username; @NotBlank(groups = OnCreate.class) private String password;
} @PostMapping
public void create(@Validated(OnCreate.class) @RequestBody UserDTO dto) { } @PutMapping("/{id}")
public void update(@Validated(OnUpdate.class) @RequestBody UserDTO dto) { }
```

---

## 9. Advanced Concepts

GroupSequence lets you define a strict order across multiple groups. Validation then stops at the first group with a failure rather than evaluating all groups and collecting every violation together.

This is useful when a later more expensive check like a custom database uniqueness constraint should only run if simpler earlier checks like NotBlank already passed.

![Group sequence enforcing ordered validation across multiple steps](../images/spring-boot-microservices-a-to-z-validation-groups/1787222422790-119050054.png)

---

## 10. Practical / Real-World Usage

A shared UserDTO with password required on creation but optional on update is a very common real world case. It avoids two nearly identical DTO classes for what is really one resource shape.

![UserDTO password required on create and optional on update](../images/spring-boot-microservices-a-to-z-validation-groups/1787222423516-581928389.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Constraint always runs regardless of group | Constraint left with the implicit Default group instead of a specific one | Explicitly set the groups attribute to the intended custom group |
| Validation seems to do nothing | Validated used instead of Valid, but with no group specified | Ensure the intended group class is passed to Validated explicitly |
| All groups validated together unexpectedly | No GroupSequence defined where ordering was needed | Define a GroupSequence when strict ordering between groups matters |
| Too many DTO classes for similar operations | Validation groups not used, separate classes created instead | Consider consolidating into one DTO using groups where rules overlap |

> **Note**
> 
> A constraint without an explicit groups attribute belongs to Default. Remember to include Default in a GroupSequence if those constraints should still run.

---

## 12. Testing, Performance & Security

### Testing

Test each group independently. Confirm create specific and update specific rules only trigger in their intended context and not across both operations.

### Performance

Group filtering happens before constraint evaluation and adds no measurable overhead beyond the constraints that run.

### Security

Double check that a group intended to relax a rule like making password optional on update does not accidentally weaken security relevant validation that should always apply.

---

## 13. Best Practices

- Reserve validation groups for different rule sets per operation
- Keep group interfaces small focused and clearly named
- Use GroupSequence when validation order matters
- Consider separate DTOs instead if group usage becomes too complex
- Document which group applies to which endpoint clearly

### Key Takeaway

1. Validation Groups let one DTO apply different rules per operation
2. Every constraint belongs to Default unless a group is set explicitly
3. Validated activates a specific group at the controller method level
4. GroupSequence enforces strict ordering across multiple groups

