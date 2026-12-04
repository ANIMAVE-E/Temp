# Bidirectional Relationship

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-bidirectional-relationship

*A Bidirectional Relationship lets both related entities navigate to each other while still relying on a single underlying database link.*

![Bidirectional relationship both sides navigate each other owning and inverse together](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578339622-515998778.png)

---

## 1. What is a Bidirectional Relationship?

A bidirectional relationship exposes navigation from both entities involved rather than just one direction.

It is built from the same owning and inverse sides separately for each relationship type.

Only one physical link exists in the database. Both Java sides simply provide a way to traverse it.

> 💡 **Definition**
> 
> A Bidirectional Relationship allows navigation from both related entities while relying on a single owning side link underneath.

---

## 2. Why Bidirectional Relationships Matter

Some real world code needs to navigate a relationship from either direction.

### What bidirectional relationships give you

- Navigation from either side of a relationship in code
- A natural fit for parent child style object graphs
- Convenience when both directions are used often
- A single source of truth still enforced at the database level
- Flexibility that a unidirectional relationship cannot offer

---

## 3. Analogy: The Two Way Street

Think of a bidirectional relationship like a two way street. Traffic flows in both directions while it remains one road underneath.

> 💡 **Analogy**
> 
> A two way street is still a single physical road. Bidirectional navigation still relies on that same single underlying link.

![Two way street traffic flows both directions one road still underneath](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578340259-94776118.png)

---

## 4. Core Concepts

A handful of ideas describe how a bidirectional relationship stays consistent.

- The owning side holding the actual physical foreign key
- The inverse side using mappedBy to reference it
- Helper methods keeping both in memory sides synchronized
- Only the owning side's changes reaching the database

![Owning side holds the key inverse side uses mapped by helper methods keep both synced](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578340666-841334020.png)

---

## 5. How It Works

A change made through the owning side is what persists to the database.

The inverse side then correctly reflects that change once the entity is reloaded. Both directions remain navigable in memory throughout.

![Change made on owning side inverse side reflects it on reload both navigable in memory](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578340859-888435861.png)

---

## 6. Architecture & Components

A bidirectional relationship combines everything for owning and inverse sides.

- The owning entity's field carrying the actual foreign key
- The inverse entity's field using mappedBy to reference it
- Helper methods maintaining consistency between the two
- The single physical database link both sides ultimately share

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

An Order and OrderItem pair with a helper method keeping both sides synchronized.

**java**

```java
@Entity
public class Order { @OneToMany(mappedBy = "order", cascade = CascadeType.ALL) private List<OrderItem> items = new ArrayList<>(); public void addItem(OrderItem item) { items.add(item); item.setOrder(this); }
} @Entity
public class OrderItem { @ManyToOne @JoinColumn(name = "order_id") private Order order;
}
```

---

## 9. Advanced Concepts

Bidirectional relationships create a real risk of infinite loops during serialization like toString or JSON conversion.

Each side referencing the other can recurse endlessly unless the cycle is explicitly broken on one direction.

![Infinite loop risk in json break the cycle explicitly](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578340993-555142012.png)

---

## 10. Practical / Real-World Usage

An Order and OrderItem pair where both sides are navigable and an addItem helper keeps them in sync is the standard bidirectional pattern used everywhere.

![Order and order item both navigable add item helper syncs both sides standard bidirectional pattern](../images/spring-boot-microservices-a-to-z-bidirectional-relationship/1787578341116-823408812.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Change not persisted | Only the inverse side updated instead of the owning side | Always update the owning side to persist the change |
| StackOverflowError during serialization | Both sides serialized causing an infinite recursive loop | Add JsonIgnore or a similar exclusion on one direction |
| Sides fall out of sync in memory | Direct field manipulation instead of using a helper method | Always use a helper method updating both sides together |
| Duplicate database writes | Both sides accidentally treated as owning with separate JoinColumns | Keep exactly one side owning with the other using mappedBy |

> **Note**
> 
> Always use a helper method to update both sides of a bidirectional relationship together. Never update just one side directly.

---

## 12. Testing, Performance & Security

### Testing

Test that both directions of a bidirectional relationship correctly resolve after a fresh reload from the database.

### Performance

Bidirectional relationships carry no inherent extra performance cost beyond the underlying fetch type already chosen.

### Security

Break serialization cycles carefully to avoid accidentally exposing more data than intended through the reverse direction.

---

## 13. Best Practices

- Always update the owning side to persist changes
- Use helper methods to keep both sides consistently synchronized
- Break serialization cycles explicitly with JsonIgnore or similar tools
- Prefer unidirectional relationships when reverse navigation is unnecessary
- Keep exactly one side owning with the other using mappedBy

### Key Takeaway

1. Bidirectional relationships allow navigation from both sides
2. Only the owning side's changes persist to the database
3. Helper methods keep both in memory sides properly synchronized
4. Serialization cycles need to be explicitly broken to avoid infinite loops

