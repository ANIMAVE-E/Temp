# Cascade Types

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-cascade-types

*Cascade Types are the specific JPA operations like persist or remove that can propagate automatically from a parent to its related entities.*

![Cascade type enum which operations propagate persist merge remove etc](../images/spring-boot-microservices-a-to-z-cascade-types/1787577496321-528446921.png)

---

## 1. What are Cascade Types?

CascadeType is an enum defining exactly which entity manager operations propagate across a relationship.

Without any cascade setting each related entity must be saved or removed individually and explicitly.

Choosing the right cascade types is central to correctly modeling how related entities should behave together.

> 💡 **Definition**
> 
> Cascade Types define which persistence operations automatically propagate from a parent entity to its related entities.

---

## 2. Why Cascade Types Matter

Manually saving every related child entity separately becomes tedious and error prone at any real scale.

### What understanding cascade types gives you

- Automatic propagation of the right operations to related entities
- Less repetitive manual save and delete code across relationships
- Clear control over exactly which operations cascade
- Awareness of the real risks behind overly broad cascading
- Confidence modeling true parent child ownership correctly

---

## 3. Analogy: The Power Of Attorney Document

Think of cascade types like a power of attorney document. Specific powers get granted rather than blanket unrestricted authority.

> 💡 **Analogy**
> 
> A carefully scoped power of attorney grants only what is needed. Cascade types work the same way through deliberate selection.

![Power of attorney document specific powers granted not blanket authority](../images/spring-boot-microservices-a-to-z-cascade-types/1787577496890-190172407.png)

---

## 4. Core Concepts

A handful of enum values cover every supported cascade behavior.

- PERSIST cascading new entity creation to related entities
- MERGE cascading update operations across the relationship
- REMOVE cascading deletion to related entities
- ALL combining every available cascade type together

![Persist merge remove refresh detach all combines everything](../images/spring-boot-microservices-a-to-z-cascade-types/1787577497048-111668786.png)

---

## 5. How It Works

When an operation like save or delete is called on a parent the provider checks its configured cascade types.

Any matching operation type then automatically applies to every related child entity in the relationship as well.

![Operation called on parent cascade types checked matching operations applied to children](../images/spring-boot-microservices-a-to-z-cascade-types/1787577497182-104732897.png)

---

## 6. Architecture & Components

Cascade behavior sits between the entity manager's operations and the relationship mapping itself.

- The cascade attribute declared on the relationship annotation
- The specific CascadeType values chosen for that relationship
- The entity manager operation triggering the cascade check
- The related child entities receiving the propagated operation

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

An Order cascading persist and merge to its OrderItem children.

**java**

```java
@OneToMany(mappedBy = "order", cascade = { CascadeType.PERSIST, CascadeType.MERGE })
private List<OrderItem> items = new ArrayList<>();
```

---

## 9. Advanced Concepts

CascadeType.ALL is convenient since it enables every cascade behavior with a single value.

That same convenience makes it risky because it silently includes REMOVE which can unintentionally delete entities that should have survived independently.

![All convenient but risky explicit types often safer](../images/spring-boot-microservices-a-to-z-cascade-types/1787577497324-572695563.png)

---

## 10. Practical / Real-World Usage

Configuring cascade with only PERSIST and MERGE lets saves propagate deliberately while avoiding accidental delete risk. This is a common real world selective cascading choice.

![Cascade persist merge save propagates without remove risk deliberate selective cascading](../images/spring-boot-microservices-a-to-z-cascade-types/1787577497422-86431696.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Unrelated entity deleted unexpectedly | CascadeType.REMOVE applied where a child is shared | Remove REMOVE from the cascade set for that relationship |
| Child not saved automatically | cascade attribute missing PERSIST for the intended operation | Add PERSIST to the cascade set explicitly |
| Detached entity error on save | MERGE not included for an already existing related entity | Add MERGE to the cascade set for update scenarios |
| Too much automatic behavior hard to reason about | CascadeType.ALL used without considering each operation individually | Switch to explicit cascade types matching actual intended behavior |

> **Note**
> 
> CascadeType.ALL silently includes REMOVE. Remember this before applying it to any relationship with potentially shared entities.

---

## 12. Testing, Performance & Security

### Testing

Test each configured cascade type explicitly confirming exactly which operations propagate and which do not.

### Performance

Cascading operations across a large collection can trigger many individual statements so watch for performance impact at scale.

### Security

Cascading deletes deserve careful review since they can destroy data beyond what a single explicit operation would.

---

## 13. Best Practices

- Choose cascade types deliberately rather than defaulting to ALL everywhere
- Avoid REMOVE on relationships where children might be shared
- Document why a particular cascade combination was chosen
- Test cascading behavior explicitly for every relationship using it
- Reserve CascadeType.ALL for exclusive parent child ownership

### Key Takeaway

1. Cascade types define which operations propagate across a relationship
2. PERSIST MERGE and REMOVE are the most commonly used values
3. CascadeType.ALL is convenient but silently includes REMOVE
4. Deliberate selective cascading is generally safer than defaulting to ALL

