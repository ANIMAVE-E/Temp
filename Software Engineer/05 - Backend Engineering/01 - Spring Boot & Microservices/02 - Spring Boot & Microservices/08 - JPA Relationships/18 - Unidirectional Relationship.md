# Unidirectional Relationship

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-unidirectional-relationship

*A Unidirectional Relationship exposes navigation from only one entity toward the other with no reverse reference at all.*

![Unidirectional relationship only one side navigates simpler mapping](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578487507-476243263.png)

---

## 1. What is a Unidirectional Relationship?

A unidirectional relationship declares a reference on just one entity toward another with no matching field back.

The related entity has no idea it is even referenced by anything else.

This is often the simpler and preferred default whenever reverse navigation is not needed.

> 💡 **Definition**
> 
> A Unidirectional Relationship exposes navigation from only one entity toward another with no reverse reference field.

---

## 2. Why Unidirectional Relationships Matter

Not every relationship needs to be navigated from both directions in real application code.

### What unidirectional relationships give you

- A simpler mapping with no mappedBy or synchronization needed
- No risk of infinite serialization loops from a reverse reference
- Less code to maintain when reverse navigation is unnecessary
- A clean default choice absent a genuine need for both directions
- Reduced coupling between the two related entity classes

---

## 3. Analogy: The One Way Street

Think of a unidirectional relationship like a one way street. Traffic flows in one direction only with no path back.

> 💡 **Analogy**
> 
> A one way street is simpler to manage than a two way one. A unidirectional relationship is simpler to maintain the same way.

![One way street traffic flows one direction only no path back](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578487992-311403694.png)

---

## 4. Core Concepts

A handful of ideas describe what makes a relationship unidirectional.

- No mappedBy needed since there is no inverse side at all
- The referencing entity automatically acting as the owning side
- The referenced entity carrying no field pointing back
- A simpler mapping overall compared to a bidirectional one

![No mapped by needed owning side only other entity has no reference back](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578488184-226547845.png)

---

## 5. How It Works

A single field on one entity references the related entity type.

The other entity has no corresponding collection or reference field. This makes it the simplest possible relationship mapping to declare.

![Single field references related entity no collection on the other side simplest possible mapping](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578488438-603302708.png)

---

## 6. Architecture & Components

A unidirectional relationship involves only a single side's mapping annotation.

- The referencing entity's field carrying the relationship annotation
- The physical foreign key column implementing the link
- The referenced entity remaining unaware of that link
- No inverse side mapping code needed at all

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

A Book entity referencing an Author with no field pointing back.

**java**

```java
@Entity
public class Book { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @ManyToOne @JoinColumn(name = "author_id") private Author author;
} @Entity
public class Author { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; // no reference back to Book at all
}
```

---

## 9. Advanced Concepts

Finding books written by a given author requires an actual repository query rather than direct navigation.

There is simply no direct in memory path from Author back to its Book instances in a unidirectional mapping.

![Query needed to find reverse link no direct navigation available](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578488767-27269798.png)

---

## 10. Practical / Real-World Usage

A Book referencing Author with no back reference at all on the Author side is the common default choice absent a genuine reverse navigation need.

![Book references author author has no books field common default choice](../images/spring-boot-microservices-a-to-z-unidirectional-relationship/1787578489021-204587538.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Cannot navigate from the referenced side | Relationship intentionally declared unidirectional | Add a query method instead of expecting direct navigation |
| Unnecessary reverse reference added later | Bidirectional mapping added without a genuine need | Keep it unidirectional unless reverse navigation is required |
| Confusion about which side is owning | Team unfamiliar with the one directional nature of the mapping | Document that the referencing side is always the owning side here |
| Duplicate query logic across the codebase | Repeated manual lookups replacing what a proper query method should do | Add a dedicated repository query method for the reverse lookup |

> **Note**
> 
> Unidirectional relationships avoid mappedBy entirely since there is no inverse side to point back to anything.

---

## 12. Testing, Performance & Security

### Testing

Test that the referencing entity correctly resolves its related entity through the single available direction.

### Performance

Unidirectional relationships carry no extra overhead and are often simpler to reason about for query planning.

### Security

Fewer navigable paths mean fewer accidental ways sensitive related data could be exposed unintentionally.

---

## 13. Best Practices

- Default to unidirectional unless reverse navigation is needed
- Add a proper query method rather than forcing bidirectional navigation
- Keep the referencing entity clearly documented as the owning side
- Avoid adding an unused reverse reference just for convenience
- Reconsider adding bidirectionality only when a real use case demands it

### Key Takeaway

1. Unidirectional relationships navigate from only one entity
2. The referenced entity carries no field pointing back at all
3. They are simpler to maintain than bidirectional relationships
4. A repository query replaces direct navigation from the other side

