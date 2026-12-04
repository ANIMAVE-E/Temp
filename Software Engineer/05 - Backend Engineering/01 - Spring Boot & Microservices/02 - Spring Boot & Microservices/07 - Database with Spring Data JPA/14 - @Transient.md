# @Transient

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-transient

*@Transient marks a field that JPA should completely ignore keeping it out of the database mapping entirely.*

![Transient annotation excludes field from mapping never persisted](../images/spring-boot-microservices-a-to-z-transient/1787291879872-817954048.png)

---

## 1. What is @Transient?

@Transient is a field level annotation that opts a specific field out of persistence entirely.

Every other field on an entity gets mapped by default. A transient field is the deliberate exception to that rule.

It behaves identically to the Java transient keyword from a JPA perspective though the annotation form is far more common.

> 💡 **Definition**
> 
> @Transient marks a field JPA should never persist keeping it entirely outside the entity's database mapping.

---

## 2. Why @Transient Matters

Not every field on a Java object represents state that belongs in the database.

### What @Transient gives you

- A clean way to keep derived values off the entity's table
- A place for runtime only helper state on an entity
- Protection against accidental unwanted schema growth
- Clear signaling to future readers about intent
- Avoidance of unnecessary columns for temporary flags

---

## 3. Analogy: The Sticky Note On A Desk

Think of a transient field like a sticky note on a desk. It helps get through the day but never goes into the filing cabinet.

> 💡 **Analogy**
> 
> The sticky note is useful in the moment. Once the task is done it gets thrown away rather than filed permanently.

![Sticky note on desk useful but not filed discarded after use](../images/spring-boot-microservices-a-to-z-transient/1787291880252-952725973.png)

---

## 4. Core Concepts

A short set of behaviors defines exactly what @Transient does.

- Placed directly on the field meant to be excluded
- That field is skipped entirely during schema generation
- Its value is lost whenever the entity is reloaded fresh
- No column is ever created for a transient field

![Placed on a field field skipped entirely value lost after reload](../images/spring-boot-microservices-a-to-z-transient/1787291880440-713099668.png)

---

## 5. How It Works

During entity scanning the provider walks through every declared field on the class.

When it encounters a field annotated @Transient it skips that field entirely. No column is generated and no data ever gets saved for it.

![Field annotated transient provider skips it no column created](../images/spring-boot-microservices-a-to-z-transient/1787291880512-730502247.png)

---

## 6. Architecture & Components

@Transient sits outside the normal persistence pipeline compared to every other mapped field.

- The annotated field itself holding runtime only state
- The schema generation step that simply skips it
- The persistence context which never tracks its value
- Application code that still reads and writes it normally in memory

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard JPA API already available through Spring Data JPA.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A computed fullName field kept out of the database entirely.

**java**

```java
@Entity
public class User { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String firstName; private String lastName; @Transient private String fullName; // getters and setters
}
```

---

## 9. Advanced Concepts

Transient fields are frequently used for values calculated from other fields on the same entity.

The value is computed fresh at runtime every time it is needed rather than being read from a stored column.

![Derived or calculated values computed at runtime not stored](../images/spring-boot-microservices-a-to-z-transient/1787291880640-401140263.png)

---

## 10. Practical / Real-World Usage

A fullName field built from firstName and lastName that is never written to the database is one of the most common real world examples.

![FullName computed field built from first and last name never written to database](../images/spring-boot-microservices-a-to-z-transient/1787291880714-601161750.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Transient value missing after reload | Value was never recomputed after fetching the entity fresh | Recompute it in a getter or an initialization block |
| Unexpected column still appears in schema | Field marked with the Java transient keyword only, missing @Transient | Use jakarta.persistence.Transient explicitly on JPA entities |
| NullPointerException reading a transient field | Field accessed before it was ever computed | Guard access or compute the value lazily on first read |
| Field unexpectedly serialized despite being transient | JSON serialization ignoring persistence transience entirely | Add a separate JsonIgnore if it should also be hidden from responses |

> **Note**
> 
> The plain Java transient keyword and the jakarta.persistence.Transient annotation both work but the annotation form is clearer and more common.

---

## 12. Testing, Performance & Security

### Testing

Save and reload an entity confirming the transient field is absent from the persisted row afterward.

### Performance

Keeping computed values transient avoids storing redundant data and keeps the table free of unnecessary columns.

### Security

Transient fields holding sensitive runtime state should still be handled carefully during serialization.

---

## 13. Best Practices

- Use @Transient for any field that is purely derived
- Prefer computing derived values inside a getter method
- Keep transient fields clearly documented for future readers
- Avoid relying on a transient field's value surviving a reload
- Pair with JsonIgnore separately if it must also stay out of API responses

### Key Takeaway

1. @Transient excludes a field entirely from persistence
2. No column is ever generated for a transient field
3. It is commonly used for values computed from other fields
4. Its value does not survive reloading the entity fresh

