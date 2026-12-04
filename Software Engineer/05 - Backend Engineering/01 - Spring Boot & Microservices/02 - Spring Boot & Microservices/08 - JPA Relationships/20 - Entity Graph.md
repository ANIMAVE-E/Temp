# Entity Graph

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-entity-graph

*@EntityGraph declares exactly which relationships to fetch eagerly on a repository method as a clean alternative to writing a fetch join.*

![Entity graph annotation declares which relations to fetch alternative to fetch joins](../images/spring-boot-microservices-a-to-z-entity-graph/1787578862051-462902158.png)

---

## 1. What is @EntityGraph?

@EntityGraph is placed on a repository method to declare which related fields should load eagerly for that specific call.

It works as a targeted alternative to writing a JPQL fetch join by hand.

The same repository can expose different methods with different entity graphs for different loading needs.

> 💡 **Definition**
> 
> @EntityGraph declares which relationships to fetch eagerly for a specific repository method as an alternative to a fetch join.

---

## 2. Why @EntityGraph Matters

Writing a separate JPQL fetch join for every loading variation adds repetitive query text across a repository.

### What @EntityGraph gives you

- A declarative way to specify fetch behavior per method
- Avoidance of writing repetitive fetch join JPQL by hand
- Reusable named entity graphs shared across multiple methods
- A clean solution to specific N plus one query problems
- Fine grained control without changing the entity's default mappings

---

## 3. Analogy: The Packing List For A Trip

Think of @EntityGraph like a packing list for a trip. It specifies exactly what to bring with nothing extra and nothing missing.

> 💡 **Analogy**
> 
> A precise packing list avoids both forgetting something needed and carrying something unnecessary. EntityGraph does the same for query data.

![Packing list for a trip specifies exactly what to bring nothing extra nothing missing](../images/spring-boot-microservices-a-to-z-entity-graph/1787578862683-760613019.png)

---

## 4. Core Concepts

A handful of ideas cover how EntityGraph is declared and used.

- attributePaths listing the exact fields that should fetch eagerly
- The type attribute choosing between FETCH and LOAD semantics
- Named entity graphs declared once and reused across methods
- Ad hoc entity graphs declared inline on a single method

![Attribute paths lists fields fetch type overrides default named entity graphs reusable](../images/spring-boot-microservices-a-to-z-entity-graph/1787578862820-896517076.png)

---

## 5. How It Works

The entity graph gets attached to a specific repository method through the EntityGraph annotation.

The provider builds one combined query for that method call loading exactly the specified relations eagerly alongside the parent.

![Graph attached to repository method provider builds one combined query specified relations loaded eagerly](../images/spring-boot-microservices-a-to-z-entity-graph/1787578862975-283176116.png)

---

## 6. Architecture & Components

EntityGraph sits as a declarative layer directly on the repository method itself.

- The EntityGraph annotation on the repository method
- Its attributePaths listing the fields to fetch eagerly
- The generated combined query respecting that specification
- Optional NamedEntityGraph declared once on the entity class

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

A repository method loading Order together with its items in one combined query.

**java**

```java
public interface OrderRepository extends JpaRepository<Order, Long> { @EntityGraph(attributePaths = "items") List<Order> findAll();
}
```

---

## 9. Advanced Concepts

EntityGraph avoids the need to write a manual JPQL fetch join for every distinct loading requirement.

It stays declarative and attached directly to the repository method it applies to rather than living as a separate query string.

![Avoids manual jpql fetch joins declarative alternative on the method](../images/spring-boot-microservices-a-to-z-entity-graph/1787578863131-394780729.png)

---

## 10. Practical / Real-World Usage

Declaring EntityGraph with attributePaths equal to items so Order and its items load together avoids the N plus one problem specifically on that access path.

![Entity graph attribute paths items order and items loaded together no n plus one on that path](../images/spring-boot-microservices-a-to-z-entity-graph/1787578863220-474362532.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| IllegalArgumentException on an attribute path | Path referencing a field that does not exist on the entity | Correct the attributePaths value to match a real field name |
| N plus one problem still occurring elsewhere | EntityGraph applied to the wrong repository method | Apply EntityGraph to the specific method being called |
| Unexpected duplicate rows returned | EntityGraph fetching a collection producing a cartesian style result | Combine with distinct handling similar to a regular fetch join |
| Named entity graph not found at startup | NamedEntityGraph name mismatched with the reference in EntityGraph | Match the referenced name exactly to the declared NamedEntityGraph |

> **Note**
> 
> EntityGraph is scoped to the specific method it decorates. A fetch type change instead affects the entity globally.

---

## 12. Testing, Performance & Security

### Testing

Test that the specified attribute paths load eagerly and confirm the expected single combined query executes.

### Performance

EntityGraph is a targeted efficient fix for known N plus one patterns on specific frequently used query methods.

### Security

No special security consideration applies beyond the normal care around exposing eagerly loaded related data.

---

## 13. Best Practices

- Use EntityGraph for known frequently accessed loading patterns
- Keep attribute paths focused on exactly what a method needs
- Prefer named entity graphs when the same shape is reused often
- Combine with distinct handling for collection heavy entity graphs
- Test each EntityGraph annotated method for the intended query shape

### Key Takeaway

1. EntityGraph declares eager fetch paths for a specific repository method
2. It offers a declarative alternative to writing manual fetch joins
3. Named entity graphs allow reuse across multiple repository methods
4. It solves specific N plus one patterns cleanly and locally

