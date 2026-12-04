# Many-to-One

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-many-to-one

*@ManyToOne links many entity instances back to a single related entity such as many employees pointing to one department.*

![Many to one relationship many rows point to one row many to one annotation](../images/spring-boot-microservices-a-to-z-many-to-one/1787575640008-351409733.png)

---

## 1. What is a Many-to-One Relationship?

A many to one relationship is the mirror image of one to many viewed from the owning side.

It is declared using @ManyToOne on a single field referencing the related entity type.

This is by far the simplest and most commonly used relationship type in real applications.

> 💡 **Definition**
> 
> A Many-to-One relationship links many entity instances back to a single instance of another entity type.

---

## 2. Why Many-to-One Matters

Most real world foreign key relationships are naturally expressed from this direction.

### What Many-to-One gives you

- The simplest and most common way to express a relationship
- Direct navigation from a child to its single parent
- Automatic ownership of the actual foreign key column
- Straightforward mapping requiring no mappedBy at all
- A relationship that works perfectly well unidirectionally

---

## 3. Analogy: Employees And Their Department

Think of a many to one relationship like employees and their department. Many employees belong to one department and each employee belongs to exactly one.

> 💡 **Analogy**
> 
> A department has no need to individually list every employee. Each employee simply points back to the one department they belong to.

![Employees and their department many employees one department each employee one department](../images/spring-boot-microservices-a-to-z-many-to-one/1787575640756-396272460.png)

---

## 4. Core Concepts

A handful of ideas define how a many to one relationship is declared.

- The many side automatically acting as the owning side
- @JoinColumn defining the actual foreign key column
- No mappedBy needed since this side always owns the relationship
- The most commonly used relationship type across real schemas

![Owning side by default join column defines foreign key most common relationship type](../images/spring-boot-microservices-a-to-z-many-to-one/1787575640960-191122776.png)

---

## 5. How It Works

The entity on the many side holds a field referencing a single instance of the related entity.

That field maps directly to a foreign key column making this the simplest relationship type to declare and understand.

![Many side holds foreign key field references single related entity simplest relationship to map](../images/spring-boot-microservices-a-to-z-many-to-one/1787575641166-526560405.png)

---

## 6. Architecture & Components

A many to one relationship centers entirely around the owning side and its foreign key.

- The many side entity holding the reference field
- The @JoinColumn defining the physical foreign key
- The related entity being referenced on the one side
- Optional fetch type controlling loading behavior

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

An Employee entity referencing a single Department.

**java**

```java
@Entity
public class Employee { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @ManyToOne @JoinColumn(name = "department_id") private Department department;
}
```

---

## 9. Advanced Concepts

The default fetch type for @ManyToOne is eager. It loads the related entity automatically with every query.

This is often switched to lazy explicitly to avoid loading related data that is not needed for a given operation.

![Default fetch type is eager often switched to lazy explicitly](../images/spring-boot-microservices-a-to-z-many-to-one/1787575641258-418339355.png)

---

## 10. Practical / Real-World Usage

A Book entity referencing its Author using only a unidirectional many to one without a matching collection is the most common real world direction used alone.

![Book references author most common direction used alone unidirectional without collection](../images/spring-boot-microservices-a-to-z-many-to-one/1787575641353-987743386.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Every query eagerly loads the related entity | Default eager fetch type left unchanged unnecessarily | Switch fetch type to lazy where eager loading is not needed |
| ConstraintViolationException on insert | Foreign key value referencing a non existent related row | Ensure the referenced entity is saved before the owning entity |
| LazyInitializationException on the related entity | Lazy relationship accessed outside an active session | Fetch the needed data before the session closes |
| Foreign key column name mismatch | JoinColumn name not matching the actual database column | Correct the JoinColumn name to match the real column |

> **Note**
> 
> Many to one is almost always the owning side and needs no mappedBy attribute at all.

---

## 12. Testing, Performance & Security

### Testing

Save and reload a child entity confirming its reference to the parent resolves correctly.

### Performance

Switching the default eager fetch type to lazy often meaningfully improves performance for queries that never need the related entity.

### Security

Avoid exposing full related entities directly in API responses without careful field selection.

---

## 13. Best Practices

- Consider switching the default eager fetch type to lazy
- Keep this side as the owning side with the actual foreign key
- Use unidirectional mapping unless the reverse navigation is needed
- Validate referenced entities exist before saving the owning entity
- Name the JoinColumn to match the real database column exactly

### Key Takeaway

1. @ManyToOne links many entities back to a single related entity
2. It is almost always the owning side holding the foreign key
3. Its default fetch type is eager and often switched to lazy
4. It is the simplest and most commonly used relationship type

