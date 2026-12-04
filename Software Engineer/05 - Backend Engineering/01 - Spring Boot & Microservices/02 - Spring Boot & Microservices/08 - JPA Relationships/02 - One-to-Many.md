# One-to-Many

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-one-to-many

*@OneToMany links a single entity instance to a collection of related entity instances such as one author owning many books.*

![One to many relationship one row links to many rows one to many annotation](../images/spring-boot-microservices-a-to-z-one-to-many/1787575495995-38216163.png)

---

## 1. What is a One-to-Many Relationship?

A one to many relationship connects one entity instance to a collection of related entity instances.

It is declared using @OneToMany on a collection field. That field is typically a List or Set.

The many side almost always owns the actual foreign key referencing back to the one side.

> 💡 **Definition**
> 
> A One-to-Many relationship links a single entity to a collection of related entities on the other side.

---

## 2. Why One-to-Many Matters

Parent child style data is one of the most common relationship patterns in real applications.

### What One-to-Many gives you

- Natural modeling of parent child style data relationships
- Direct navigation from a parent to all its related children
- A collection field reflecting the actual related rows
- A foundation for cascading operations across the relationship
- Support for both unidirectional and bidirectional mapping styles

---

## 3. Analogy: The Author And Their Books

Think of a one to many relationship like an author and their books. One author writes many books and each book has exactly one author.

> 💡 **Analogy**
> 
> The author sits on the one side while every book sits on the many side. Each book still points back to exactly one author.

![Author and their books one author many books each book one author](../images/spring-boot-microservices-a-to-z-one-to-many/1787575496599-842708140.png)

---

## 4. Core Concepts

A handful of ideas define how a one to many relationship is declared.

- A collection field declared on the one side of the relationship
- mappedBy on that collection pointing to the many side's field
- The many side owning the actual foreign key column
- Optional cascade and orphan removal settings on the collection

![Collection field on one side mapped by points to many side many side owns foreign key](../images/spring-boot-microservices-a-to-z-one-to-many/1787575496696-921899700.png)

---

## 5. How It Works

The one side declares a collection field annotated with @OneToMany and mappedBy.

The many side holds the actual foreign key column and the collection on the one side gets populated by a query joining on that key.

![One entity holds a collection many entity holds foreign key collection populated by query](../images/spring-boot-microservices-a-to-z-one-to-many/1787575496980-752776144.png)

---

## 6. Architecture & Components

A one to many relationship touches both entity classes and the shared foreign key column.

- The one side entity with its collection field
- The many side entity holding the actual foreign key
- The mappedBy attribute linking the two together
- Optional cascade settings propagating operations across it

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

An Author entity holding a collection of Book entities.

**java**

```java
@Entity
public class Author { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @OneToMany(mappedBy = "author") private List<Book> books = new ArrayList<>();
} @Entity
public class Book { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @ManyToOne @JoinColumn(name = "author_id") private Author author;
}
```

---

## 9. Advanced Concepts

In a bidirectional relationship both sides need to stay synchronized whenever the relationship changes.

Helper methods on the one side that add to the collection and set the back reference together keep both sides consistently in sync.

![Bidirectional needs both sides synced helper methods keep both in sync](../images/spring-boot-microservices-a-to-z-one-to-many/1787575497147-833518145.png)

---

## 10. Practical / Real-World Usage

An Author with a List of Book using mappedBy author on the Book side is the standard everyday parent child relationship pattern.

![Author with list of book mapped by author on book standard parent child pattern](../images/spring-boot-microservices-a-to-z-one-to-many/1787575497259-201260465.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Collection out of sync with database | Only one side updated without keeping the other consistent | Add helper methods keeping both sides synchronized |
| N plus one query problem on collections | Collection fetched eagerly for every parent row individually | Use fetch join or batch fetching to reduce query count |
| Orphaned child rows remaining after removal | orphanRemoval not enabled on the collection mapping | Enable orphanRemoval when children should not outlive the parent |
| Duplicate rows appearing in collection | Missing distinct on a join query returning duplicated parent rows | Add distinct to the query fetching the collection |

> **Note**
> 
> The many side almost always owns the foreign key in a one to many relationship. The one side itself never does.

---

## 12. Testing, Performance & Security

### Testing

Save and reload a parent with several children confirming the collection populates correctly and stays consistent.

### Performance

Watch for the classic N plus one query problem when loading many parents each with their own collection.

### Security

Be careful exposing full collections directly in API responses without pagination or filtering for large parent child sets.

---

## 13. Best Practices

- Let the many side own the foreign key in almost every case
- Use helper methods to keep both sides of a bidirectional link in sync
- Enable orphanRemoval when children should never outlive the parent
- Watch for and address the N plus one query problem early
- Paginate large collections rather than returning them fully unbounded

### Key Takeaway

1. @OneToMany links one entity to a collection of related entities
2. The many side almost always owns the actual foreign key
3. Bidirectional relationships need both sides kept in sync
4. Watch closely for N plus one query issues with collections

