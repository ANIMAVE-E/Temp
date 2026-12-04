# Criteria API

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-criteria-api

*The Criteria API builds queries through type safe Java method calls instead of writing any JPQL or SQL string by hand.*

![Criteria API type safe query building in java no jpql string written](../images/spring-boot-microservices-a-to-z-criteria-api/1787575216990-705082511.png)

---

## 1. What is the Criteria API?

The Criteria API is a programmatic alternative to writing query strings directly.

Every part of a query gets constructed through actual Java objects and method calls checked at compile time.

Specifications in Spring Data JPA are built directly on top of this same underlying API.

> 💡 **Definition**
> 
> The Criteria API is JPA's programmatic query building interface constructing queries through type checked Java code.

---

## 2. Why the Criteria API Matters

String based queries offer no compile time protection against a misspelled field name or malformed syntax.

### What the Criteria API gives you

- Compile time checking of field references and types
- A foundation Specifications are built directly on top of
- Fine grained programmatic control over query construction
- Safety from typos that would only surface at runtime otherwise
- A natural fit for highly dynamic or generated query logic

---

## 3. Analogy: Assembling Furniture Piece By Piece

Think of the Criteria API like assembling furniture piece by piece. Each part fits a specific slot and mistakes get caught immediately.

> 💡 **Analogy**
> 
> A missing or wrong piece stands out immediately during assembly. A misspelled query string often only fails much later at runtime.

![Assembling furniture piece by piece each part fits a specific slot compiler checks every piece](../images/spring-boot-microservices-a-to-z-criteria-api/1787575217537-432404896.png)

---

## 4. Core Concepts

A small set of core classes make up the Criteria API.

- CriteriaBuilder as the entry point for constructing queries
- CriteriaQuery representing the overall query being built
- Root representing the entity being queried from
- Predicate objects representing individual filter conditions

![Criteria builder entry point criteria query and root predicate objects for conditions](../images/spring-boot-microservices-a-to-z-criteria-api/1787575217708-328239269.png)

---

## 5. How It Works

A query gets assembled through chained Java method calls on CriteriaBuilder CriteriaQuery and Root objects.

The resulting CriteriaQuery is compiled and executed by the persistence provider exactly like any other query.

![Query built through java method calls compiled into a criteria query executed like any other query](../images/spring-boot-microservices-a-to-z-criteria-api/1787575217808-679016065.png)

---

## 6. Architecture & Components

The Criteria API sits as a lower level building block underneath friendlier abstractions like Specification.

- CriteriaBuilder producing predicates and expressions
- CriteriaQuery holding the overall query structure
- Root and Path objects referencing entity fields
- The metamodel providing generated type safe field references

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

A simple query built directly with the Criteria API.

**java**

```java
CriteriaBuilder cb = entityManager.getCriteriaBuilder();
CriteriaQuery<User> query = cb.createQuery(User.class);
Root<User> root = query.from(User.class);
query.select(root).where(cb.equal(root.get("active"), true)); List<User> users = entityManager.createQuery(query).getResultList();
```

---

## 9. Advanced Concepts

The generated JPA metamodel provides static field references replacing raw string based property names entirely.

This makes every field reference in a Criteria query fully type safe and refactor friendly instead of relying on string literals.

![Metamodel generated classes fully type safe field references](../images/spring-boot-microservices-a-to-z-criteria-api/1787575218054-488662424.png)

---

## 10. Practical / Real-World Usage

Every Specification implementation ultimately builds its toPredicate result using CriteriaBuilder underneath. This powers dynamic filtering in real applications.

![Specification built on criteria to predicate uses criteria builder powers dynamic filtering underneath](../images/spring-boot-microservices-a-to-z-criteria-api/1787575218159-575018438.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| IllegalArgumentException on root.get | String field name does not match the actual entity property | Correct the field name or switch to metamodel based references |
| Query returns unexpected type | Wrong generic type used when creating the CriteriaQuery | Match the CriteriaQuery generic type to the intended result |
| ClassCastException on results | Return type mismatch between query and result handling code | Align the query select type with how results are consumed |
| Verbose code hard to maintain | Complex Criteria logic scattered across the codebase | Wrap common patterns inside reusable Specification helpers |

> **Note**
> 
> The metamodel classes generated at build time offer stronger type safety than plain string based field references.

---

## 12. Testing, Performance & Security

### Testing

Test Criteria API queries the same way as any other query confirming exact expected results against real data.

### Performance

Criteria API queries compile down to the same underlying SQL as equivalent JPQL with no inherent performance penalty.

### Security

Criteria API predicates bind values safely without ever concatenating raw strings into a query.

---

## 13. Best Practices

- Prefer metamodel field references over raw string literals
- Wrap complex Criteria logic inside reusable Specification helpers
- Reserve raw Criteria API usage for dynamic query needs
- Keep Criteria based query building code well organized and tested
- Prefer JPQL or derived queries when dynamic construction is unnecessary

### Key Takeaway

1. The Criteria API builds queries through type safe Java code
2. CriteriaBuilder CriteriaQuery Root and Predicate are its core pieces
3. Specification is built directly on top of this same API
4. The generated metamodel adds compile time field safety

