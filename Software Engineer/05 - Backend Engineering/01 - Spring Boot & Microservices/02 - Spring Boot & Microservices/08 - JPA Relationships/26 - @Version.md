# @Version

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-version

*@Version marks the specific field the provider uses to power optimistic locking. It automatically manages that field's value on every save.*

![Version annotation marks the version field provider manages it automatically](../images/spring-boot-microservices-a-to-z-version/1787579884721-410087830.png)

---

## 1. What is @Version?

@Version is placed on a single field to designate it as the entity's optimistic locking version.

The provider reads it at load time and both compares and increments it automatically at update time.

Application code should never assign a value to this field directly under any circumstance.

> 💡 **Definition**
> 
> @Version marks the field the provider automatically manages to implement optimistic locking version checking.

---

## 2. Why @Version Matters

Optimistic locking depends entirely on having exactly one correctly managed version field per entity.

### What understanding @Version gives you

- Clarity on which field drives conflict detection
- Confidence that the provider fully manages its lifecycle
- Awareness that manual assignment breaks locking behavior
- A correct mental model separating it from ordinary entity fields
- The knowledge needed to add it correctly to any new entity

---

## 3. Analogy: The Odometer On A Car

Think of the version field like an odometer on a car. It increments with every trip and is never set by the driver directly.

> 💡 **Analogy**
> 
> A driver never manually sets the odometer reading. The version field works the exact same way under the provider's full control.

![Odometer on a car increments with every trip never set by the driver directly](../images/spring-boot-microservices-a-to-z-version/1787579885380-354425933.png)

---

## 4. Core Concepts

A handful of rules define exactly how @Version is used.

- Typically a Long Integer or Timestamp typed field
- Managed entirely and exclusively by the persistence provider
- Never set manually by application code under any circumstance
- Required to be exactly one per entity when locking is enabled

![Long integer or timestamp type managed entirely by the provider never set manually by app code](../images/spring-boot-microservices-a-to-z-version/1787579885475-333541561.png)

---

## 5. How It Works

The version field gets read automatically the moment an entity is loaded from the database.

At update time the provider compares and increments it automatically. Application code never needs to touch it at any point.

![Field read at load time compared and incremented at update application code never touches it](../images/spring-boot-microservices-a-to-z-version/1787579885625-495839410.png)

---

## 6. Architecture & Components

@Version sits entirely inside the provider's update statement generation logic.

- The annotated version field itself
- The load time read populating its current value
- The generated update statement checking and incrementing it
- The OptimisticLockException triggered on a mismatch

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

A Long typed version field on a Product entity.

**java**

```java
@Entity
public class Product { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String name; @Version private Long version; // getter only, never a setter used by application code
}
```

---

## 9. Advanced Concepts

Manually setting the version field breaks optimistic locking entirely since the provider assumes it fully controls that value.

It should be treated as fully read only from an application perspective exposing only a getter and never a public setter.

![Manually setting it breaks locking treat it as fully read only](../images/spring-boot-microservices-a-to-z-version/1787579885775-177145127.png)

---

## 10. Practical / Real-World Usage

A Long version field on Product that increments silently on every save powers conflict detection entirely behind the scenes without any application code involvement.

![Long version field on product increments silently every save powers conflict detection behind the scenes](../images/spring-boot-microservices-a-to-z-version/1787579885901-243540100.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Optimistic locking not working | No field annotated with Version present on the entity | Add a Version annotated field to the entity |
| Version field behaves unpredictably | Application code manually assigning it a value somewhere | Remove any manual assignment and treat it as read only |
| Multiple version fields declared by mistake | More than one field accidentally annotated with Version | Keep exactly one Version field per entity |
| Version type mismatch error | Unsupported field type used for the version column | Use a supported type such as Long Integer or Timestamp |

> **Note**
> 
> Never expose a public setter for a version field since that invites accidental manual assignment breaking locking guarantees.

---

## 12. Testing, Performance & Security

### Testing

Test that the version field automatically increments on every successful save without any manual code involvement.

### Performance

The version field adds negligible overhead since it is simply included in the already generated update statement.

### Security

Keeping the version field read only from application code prevents it from becoming an accidental attack surface.

---

## 13. Best Practices

- Expose only a getter for the version field, never a public setter
- Add exactly one Version field per entity using optimistic locking
- Never assign the version field manually anywhere in application code
- Choose a simple type like Long for the version field
- Document why an entity uses optimistic locking for future readers

### Key Takeaway

1. @Version marks the field powering optimistic locking
2. The provider fully manages its value automatically
3. It should be treated as strictly read only by application code
4. Manually setting it breaks optimistic locking guarantees entirely

