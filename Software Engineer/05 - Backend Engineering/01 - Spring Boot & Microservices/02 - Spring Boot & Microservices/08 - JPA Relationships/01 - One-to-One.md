# One-to-One

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-one-to-one

*@OneToOne links two entities where exactly one row on each side belongs to exactly one row on the other side.*

![One to one relationship each row maps to exactly one one to one annotation](../images/spring-boot-microservices-a-to-z-one-to-one/1787575348091-599325331.png)

---

## 1. What is a One-to-One Relationship?

A one to one relationship links a single instance of one entity to a single instance of another.

It is declared using the @OneToOne annotation on a field referencing the related entity type.

One side owns the relationship holding the actual foreign key while the other side simply references it back.

> 💡 **Definition**
> 
> A One-to-One relationship links exactly one entity instance to exactly one instance of another entity type.

---

## 2. Why One-to-One Matters

Some data naturally belongs together in an exclusive pairing rather than being merged into one giant entity.

### What One-to-One gives you

- A clean way to split rarely accessed data into a separate table
- An exclusive pairing between exactly two related rows
- The ability to navigate between related entities directly
- Better organization for logically distinct pieces of data
- A natural fit for optional extension data on a core entity

---

## 3. Analogy: The Person And Their Passport

Think of a one to one relationship like a person and their passport. Each person has exactly one passport in an exclusive pairing.

> 💡 **Analogy**
> 
> A passport belongs to exactly one person and that person holds exactly one passport. Neither side is shared with anyone else.

![Person and passport one passport per person exclusive pairing](../images/spring-boot-microservices-a-to-z-one-to-one/1787575348719-456613814.png)

---

## 4. Core Concepts

A handful of ideas define how a one to one relationship is declared.

- @OneToOne declared on both related entity classes
- mappedBy used on the inverse non owning side
- @JoinColumn used on the owning side holding the foreign key
- Only one side ever owns the physical foreign key

![One to one on both sides mapped by on inverse side join column owns foreign key](../images/spring-boot-microservices-a-to-z-one-to-one/1787575348921-266429384.png)

---

## 5. How It Works

The owning side of the relationship carries an actual foreign key column referencing the related table.

The inverse side declares mappedBy pointing back to the owning side's field. This links a single row to a single row without duplicating the key.

![Owning side holds foreign key inverse side references mapped by single row linked to single row](../images/spring-boot-microservices-a-to-z-one-to-one/1787575349021-158478271.png)

---

## 6. Architecture & Components

A one to one relationship touches both entity classes and the underlying foreign key column.

- The owning entity class declaring @JoinColumn
- The inverse entity class declaring mappedBy
- The physical foreign key column in the owning table
- The unique constraint typically enforced on that column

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

A User entity owning a one to one relationship to a UserProfile.

**java**

```java
@Entity
public class User { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @OneToOne @JoinColumn(name = "profile_id") private UserProfile profile;
} @Entity
public class UserProfile { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @OneToOne(mappedBy = "profile") private User user;
}
```

---

## 9. Advanced Concepts

An alternative approach shares the same primary key value across both tables instead of using a separate foreign key column.

This works well when the related row's lifecycle is fully tied to the owning row and never exists independently.

![Shared primary key option alternative to a foreign key column](../images/spring-boot-microservices-a-to-z-one-to-one/1787575349129-167843017.png)

---

## 10. Practical / Real-World Usage

A User and a UserProfile with exactly one profile per user sharing a lifecycle in a separate table is a very common real world one to one example.

![User and user profile one profile per user separate table same lifecycle](../images/spring-boot-microservices-a-to-z-one-to-one/1787575349219-480664906.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Duplicate row insert allowed unexpectedly | Missing unique constraint on the foreign key column | Add a unique constraint to enforce true one to one semantics |
| Infinite loop during serialization | Both sides serialized without breaking the circular reference | Mark one side with JsonIgnore or a similar exclusion |
| Wrong side treated as owning | Both sides declared with JoinColumn instead of mappedBy | Keep exactly one side as owning with the other using mappedBy |
| LazyInitializationException accessing the related entity | Relationship accessed outside an active session | Fetch the needed data before the session closes |

> **Note**
> 
> Only the owning side of a one to one relationship should declare JoinColumn. The inverse side always uses mappedBy instead.

---

## 12. Testing, Performance & Security

### Testing

Save and reload both sides of a one to one relationship confirming the link resolves correctly from either direction.

### Performance

One to one relationships default to eager fetching so consider lazy fetching for rarely accessed related data.

### Security

Avoid exposing both sides of a one to one relationship directly in an API response without careful field selection.

---

## 13. Best Practices

- Keep exactly one side owning the relationship with a real foreign key
- Enforce a unique constraint on the foreign key column
- Consider lazy fetching for rarely accessed related data
- Break circular references carefully during JSON serialization
- Consider a shared primary key when the lifecycles are fully tied together

### Key Takeaway

1. @OneToOne links exactly one entity instance to exactly one other
2. One side owns the foreign key while the other uses mappedBy
3. A unique constraint enforces true one to one semantics
4. A shared primary key is an alternative to a foreign key column

