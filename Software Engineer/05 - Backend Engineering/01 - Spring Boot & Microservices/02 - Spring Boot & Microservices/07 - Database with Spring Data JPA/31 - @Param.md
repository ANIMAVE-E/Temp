# @Param

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-param

*@Param names a repository method argument so it can be matched against a named placeholder inside a Query annotation.*

![Param annotation names a method argument matches named placeholder](../images/spring-boot-microservices-a-to-z-param/1787573310033-805874159.png)

---

## 1. What is @Param?

@Param is placed directly on a method argument to give it an explicit name for binding purposes.

That name is what matches a named placeholder like:email inside the accompanying query text.

It is required whenever named parameter style is used with an explicit Query annotation.

> 💡 **Definition**
> 
> @Param names a method argument so it matches a named placeholder used inside a JPQL or native query.

---

## 2. Why @Param Matters

Without an explicit name the provider has no reliable way to match an argument to a named placeholder.

### What @Param gives you

- An explicit reliable link between an argument and a placeholder
- Resilience against method argument reordering
- Clear self documenting method signatures
- Compatibility with named parameters in both JPQL and native queries
- A safer alternative to positional binding for most cases

---

## 3. Analogy: The Labeled Envelope

Think of @Param like a labeled envelope. Its contents get matched by the label written on it rather than by where it sits on a desk.

> 💡 **Analogy**
> 
> Moving a labeled envelope around a desk never causes confusion. The label alone always identifies it correctly.

![Labeled envelope content matched by label not by position on desk](../images/spring-boot-microservices-a-to-z-param/1787573310698-343649660.png)

---

## 4. Core Concepts

A small set of rules define how @Param is used.

- Placed directly on the method argument being named
- Its value attribute sets the explicit binding name
- That name must match a:name placeholder in the query
- Required for named style but unnecessary for positional style

![Placed on method argument value attribute sets the name matches name in query](../images/spring-boot-microservices-a-to-z-param/1787573310797-423475738.png)

---

## 5. How It Works

When a method argument is annotated with @Param its given name gets registered for binding.

At execution time the provider matches that registered name against the corresponding placeholder inside the query text.

![Argument annotated with param name registered for binding matched against query placeholder](../images/spring-boot-microservices-a-to-z-param/1787573310887-228197337.png)

---

## 6. Architecture & Components

@Param fits into the parameter binding step of the overall query execution pipeline.

- The method argument being annotated
- The value attribute holding the chosen binding name
- The named placeholder inside the accompanying query text
- The binding mechanism matching the two together at runtime

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A named parameter bound explicitly through Param.

**java**

```java
@Query("SELECT u FROM User u WHERE u.email =:email")
Optional<User> findByEmail(@Param("email") String email);
```

---

## 9. Advanced Concepts

Param is strictly required whenever named parameter style is used inside an explicit Query.

Positional parameters written with question mark syntax do not need it since their binding relies purely on argument order instead.

![Required for named parameters positional parameters do not need it](../images/spring-boot-microservices-a-to-z-param/1787573311035-395187640.png)

---

## 10. Practical / Real-World Usage

@Param(email) String email matching a:email placeholder for a clear explicit binding is the everyday real world pattern.

![Param email string email matches email in query clear explicit binding](../images/spring-boot-microservices-a-to-z-param/1787573311179-490017311.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Parameter not bound exception | Missing Param annotation on a named parameter argument | Add Param with a name matching the query placeholder exactly |
| Name mismatch at runtime | Param value differs from the placeholder name in the query | Correct one side so both names match exactly |
| Argument unused warning | Param declared but never referenced inside the query text | Remove the unused argument or reference it correctly |
| Compilation parameter name issue | Reflection based name matching failing without Param | Always supply an explicit name through Param value |

> **Note**
> 
> Explicit Param names avoid depending on compiled parameter name metadata which is not always reliably available.

---

## 12. Testing, Performance & Security

### Testing

Test named parameter queries confirming the bound value reaches the correct placeholder in every case.

### Performance

Param carries no runtime performance cost since it only affects binding resolution before query execution.

### Security

Named binding through Param provides the same injection protection as any other parameterized query.

---

## 13. Best Practices

- Always supply an explicit name through Param for named queries
- Keep the Param name and query placeholder consistent and clear
- Prefer Param backed named binding over positional for readability
- Double check placeholder names after refactoring a query
- Document non obvious parameter names for future readers

### Key Takeaway

1. @Param names a method argument for named parameter binding
2. Its name must match a placeholder used in the query text
3. It is required for named style but not for positional style
4. It keeps bindings resilient against argument reordering

