# mappedBy

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-mappedby

*mappedBy marks a relationship field as the inverse non owning side referencing the exact field name on the owning side.*

![MappedBy attribute marks the inverse side no extra column created](../images/spring-boot-microservices-a-to-z-mappedby/1787577077525-481696887.png)

---

## 1. What is mappedBy?

mappedBy is an attribute used on bidirectional relationships to designate which side is the inverse side.

Its value is a string naming the field on the owning side that holds the relationship.

The side using mappedBy never creates any extra column since it simply reflects what the owning side already maps.

> 💡 **Definition**
> 
> mappedBy marks a relationship field as inverse. It points by name to the field on the owning side that holds it.

---

## 2. Why mappedBy Matters

Every bidirectional relationship needs exactly one side clearly marked as inverse to avoid duplicate mapping.

### What understanding mappedBy gives you

- Clarity on which side owns a bidirectional relationship
- Avoidance of an accidental duplicate join table or column
- Confidence debugging why changes on one side did not save
- A correct mental model for how the database gets queried
- Fewer surprises when bidirectional relationships behave unexpectedly

---

## 3. Analogy: The Mirror Reflecting The Original

Think of mappedBy like a mirror reflecting an original object. The reflection has no real substance on its own and simply points back to the real owner.

> 💡 **Analogy**
> 
> A mirror never creates a second real object. It only shows a view pointing back to something that exists elsewhere.

![Mirror reflecting the original reflection has no substance alone points back to the real owner](../images/spring-boot-microservices-a-to-z-mappedby/1787577078057-952007389.png)

---

## 4. Core Concepts

A handful of rules define exactly how mappedBy is used.

- Its value referencing the owning side's exact field name
- Never paired together with JoinColumn on the same field
- Representing a read only view derived from the owning side
- Used on OneToOne OneToMany and ManyToMany relationships

![References owning field name never paired with join column read only from database view](../images/spring-boot-microservices-a-to-z-mappedby/1787577078261-548548939.png)

---

## 5. How It Works

When the provider encounters a field annotated with mappedBy it reads the referenced field name.

It then follows that name to the owning side and builds the query from that direction rather than expecting its own foreign key.

![Provider reads mapped by value follows it to the owning field builds query from that direction](../images/spring-boot-microservices-a-to-z-mappedby/1787577078415-314292930.png)

---

## 6. Architecture & Components

mappedBy connects the inverse side purely at the mapping metadata level.

- The inverse side field carrying the mappedBy value
- The owning side field it points to by exact name
- The provider's mapping metadata linking the two together
- No physical column ever created for the inverse side itself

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

An Author and Book pair with mappedBy referencing the exact owning field name.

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

A misspelled or renamed mappedBy value tends to break in a confusing way rather than failing immediately with a clear error.

The provider might either throw a mapping exception at startup or silently produce an unexpected mapping depending on the exact mistake.

![Wrong field name breaks silently must match exactly](../images/spring-boot-microservices-a-to-z-mappedby/1787577078691-521022719.png)

---

## 10. Practical / Real-World Usage

An Author entity using mappedBy author to reflect the owning Book side's field is the standard bidirectional relationship pattern seen everywhere.

![Author mapped by author books collection reflects owning side standard bidirectional pattern](../images/spring-boot-microservices-a-to-z-mappedby/1787577078996-721875957.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| MappingException at startup | mappedBy value referencing a field that does not exist | Correct the mappedBy value to match the real owning field name |
| Changes on the inverse side not persisted | Inverse side modified directly instead of the owning side | Update the owning side field to persist the change |
| Both sides accidentally treated as owning | JoinColumn mistakenly added alongside mappedBy on the same field | Remove JoinColumn from the side that uses mappedBy |
| Collection stays empty despite related rows existing | mappedBy value pointing to the wrong or unrelated field | Verify the mappedBy value matches the intended owning field exactly |

> **Note**
> 
> Only the owning side of a relationship persists changes. The mappedBy side is purely a read reflection of it.

---

## 12. Testing, Performance & Security

### Testing

Test that modifying the owning side correctly reflects on the mappedBy side after a fresh reload.

### Performance

mappedBy itself carries no performance cost since it only affects mapping metadata rather than actual query execution.

### Security

No special security consideration applies directly to mappedBy beyond the relationship's own access control.

---

## 13. Best Practices

- Always modify the owning side to persist a relationship change
- Double check mappedBy values match the exact owning field name
- Never pair mappedBy with JoinColumn on the same field
- Use helper methods to keep both sides consistent in bidirectional links
- Prefer unidirectional relationships when reverse navigation is unnecessary

### Key Takeaway

1. mappedBy designates the inverse side of a bidirectional relationship
2. Its value must exactly match the owning side's field name
3. It never creates a physical column of its own
4. Only the owning side persists relationship changes

