# Parameters

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-parameters

*Parameters are the values safely bound into a JPQL or native query at execution time using either a positional or named style.*

![Query parameters values bound safely into a query named or positional style](../images/spring-boot-microservices-a-to-z-parameters/1787573087685-756553856.png)

---

## 1. What are Query Parameters?

A query parameter is a placeholder inside a JPQL or native query string that gets filled with an actual value at runtime.

JPA supports two binding styles for this. Positional and named are both fully supported.

Both styles keep values separate from the query text itself. That separation is exactly what makes them safe against injection.

> 💡 **Definition**
> 
> Query Parameters are placeholders in a query bound to actual values at runtime using positional or named binding.

---

## 2. Why Parameters Matter

Building a query by concatenating raw values directly into the string is a serious security risk.

### What proper parameter binding gives you

- Protection against SQL and JPQL injection attacks
- Query plan reuse across multiple executions with different values
- Cleaner more readable query text separate from actual data
- Type safe conversion handled automatically by the provider
- A consistent pattern across JPQL and native queries alike

---

## 3. Analogy: The Fill In The Blank Form

Think of query parameters like a fill in the blank form. Slots are reserved ahead of time and values get inserted into them safely.

> 💡 **Analogy**
> 
> The form structure never changes no matter what gets written in the blanks. A parameterized query behaves exactly the same way.

![Fill in the blank form slots reserved for values values inserted safely](../images/spring-boot-microservices-a-to-z-parameters/1787573088366-787167459.png)

---

## 4. Core Concepts

Two binding styles cover essentially every parameter use case.

- Positional parameters written as?1?2 and so on
- Named parameters written as:email or similar
- Method arguments bound in declaration order for positional style
- Method arguments bound by matching name for named style

![Positional parameters named parameters bound in order or by name](../images/spring-boot-microservices-a-to-z-parameters/1787573088470-648676238.png)

---

## 5. How It Works

A placeholder is written directly inside the query string at the point where a value is needed.

At call time the supplied value gets bound safely to that placeholder before the query is executed.

![Placeholder written in query value supplied at call time bound safely before execution](../images/spring-boot-microservices-a-to-z-parameters/1787573088558-212387246.png)

---

## 6. Architecture & Components

Parameter binding sits between the method call and the actual query execution step.

- The placeholder syntax written inside the query string
- The method argument supplying the actual runtime value
- The binding mechanism matching argument to placeholder
- The prepared statement executed with bound values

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

Named and positional parameter binding shown side by side.

**java**

```java
@Query("SELECT u FROM User u WHERE u.email =:email")
Optional<User> findByEmailNamed(@Param("email") String email); @Query("SELECT u FROM User u WHERE u.email =?1")
Optional<User> findByEmailPositional(String email);
```

---

## 9. Advanced Concepts

Named parameters read more clearly at the call site since the name itself documents what value is expected.

Positional parameters are more fragile. Reordering method arguments silently breaks the binding without any compile time warning.

![Named parameters more readable positional parameters more fragile](../images/spring-boot-microservices-a-to-z-parameters/1787573088651-98820631.png)

---

## 10. Practical / Real-World Usage

A findByStatus method bound to a named:status placeholder that stays clear and readable at the call site is a common real world pattern.

![Find by status bound to status readable named binding clear at the call site](../images/spring-boot-microservices-a-to-z-parameters/1787573088882-336538729.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Parameter not bound exception | Missing Param annotation on a named parameter argument | Add Param with the exact matching name |
| Wrong value bound after refactor | Positional parameter order changed without updating the query | Switch to named parameters to avoid this fragility |
| Type mismatch exception at runtime | Parameter type does not match the entity field type | Align the method argument type with the field type |
| SQL injection vulnerability found in review | Query built through string concatenation instead of binding | Replace concatenation with proper parameter binding |

> **Note**
> 
> Named parameters are generally preferred in real projects since they stay resilient to method signature changes.

---

## 12. Testing, Performance & Security

### Testing

Test parameterized queries with a range of input values confirming correct binding across edge cases.

### Performance

Parameterized queries allow the database to reuse cached execution plans across multiple calls with different values.

### Security

Proper parameter binding is the primary defense against injection attacks in both JPQL and native queries.

---

## 13. Best Practices

- Prefer named parameters over positional for readability and safety
- Never build query strings through raw concatenation
- Keep parameter names descriptive and consistent with method arguments
- Validate input before binding it as a query parameter
- Review positional parameter order carefully after any method signature change

### Key Takeaway

1. Query parameters bind values safely into a query at runtime
2. Positional and named styles are the two supported binding approaches
3. Named parameters are generally more readable and less fragile
4. Proper binding is essential protection against injection

