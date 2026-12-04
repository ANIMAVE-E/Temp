# Entity Lifecycle

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-entity-lifecycle

*Entity Lifecycle describes the four states an entity instance moves through from creation to eventual removal from persistence.*

![Entity lifecycle states transient to managed to detached governs persistence behavior](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292217939-937177819.png)

---

## 1. What is the Entity Lifecycle?

Every entity instance exists in exactly one of four defined states at any given moment.

The state determines whether JPA is actively tracking changes to that instance and whether those changes reach the database.

Understanding these states explains a lot of behavior that otherwise looks confusing or unpredictable.

> 💡 **Definition**
> 
> The Entity Lifecycle is the set of states an entity moves through over its lifetime. Those states are new managed detached and removed.

---

## 2. Why the Entity Lifecycle Matters

Many confusing JPA bugs trace directly back to a misunderstanding of which state an entity is in.

### What understanding the lifecycle gives you

- Clarity on when changes reach the database
- Understanding of why detached entities behave differently
- Confidence debugging lazy loading exceptions
- Insight into what save and merge do internally
- A foundation for understanding transactions correctly

---

## 3. Analogy: Employee Onboarding Stages

Think of the lifecycle like stages of employment. A new hire an active employee and a departed employee all follow different rules.

> 💡 **Analogy**
> 
> An active employee shows up on the payroll system automatically. A departed employee no longer does even though their record still exists.

![Employee onboarding stages new hire to active to departed different rules per stage](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292218295-677756254.png)

---

## 4. Core Concepts

Four distinct states define the entire entity lifecycle.

- New or Transient an object never associated with persistence
- Managed or Persistent an object actively tracked in a session
- Detached a previously managed object no longer tracked
- Removed an object scheduled for deletion

![New transient managed persistent detached removed](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292218386-876594857.png)

---

## 5. How It Works

A freshly created object starts in the transient state existing only in application memory.

Calling persist makes it managed. Committing a transaction or closing the session later moves it toward detached depending on the operation.

![Entity created in memory persist makes it managed commit or detach changes state](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292218522-103698533.png)

---

## 6. Architecture & Components

The persistence context is the component responsible for tracking every managed entity's state.

- The persistence context tracking managed entity instances
- The transient state existing entirely outside that tracking
- The detached state representing a previously tracked object
- The removed state marking an entity for deletion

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

A simple flow showing an entity moving from transient to managed.

**java**

```java
User user = new User(); // transient
user.setName("Alice"); userRepository.save(user); // now managed / persisted
```

---

## 9. Advanced Concepts

JPA exposes lifecycle callback annotations that fire automatically at specific transition points.

PrePersist PostLoad PreUpdate and PreRemove let entity code react to exactly the moment a state transition happens.

![Lifecycle callbacks available pre persist post load and more](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292218584-141743048.png)

---

## 10. Practical / Real-World Usage

A new User object becomes managed after save and later becomes detached once the session or request completes. This is the everyday flow behind most CRUD operations.

![New user object saved becomes managed session closes becomes detached](../images/spring-boot-microservices-a-to-z-entity-lifecycle/1787292218640-656267236.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| LazyInitializationException thrown | Accessing lazy data on a detached entity outside a session | Fetch the needed data before the session closes |
| Duplicate row created unexpectedly | Transient entity saved again instead of merging a detached one | Use merge for detached entities carrying an existing id |
| Changes silently not saved | Modifications made to a detached rather than managed instance | Reattach the entity or reload it as managed first |
| Entity still exists after a delete call | Remove called on a detached rather than managed reference | Merge the entity into the context before removing it |

> **Note**
> 
> Only managed entities have their changes automatically tracked and flushed to the database at commit time.

---

## 12. Testing, Performance & Security

### Testing

Verify that changes to a managed entity persist automatically while changes to a detached one require an explicit merge.

### Performance

A large persistence context tracking too many managed entities can slow down flush operations noticeably.

### Security

Detached entities crossing layer boundaries should be treated carefully to avoid accidentally persisting untrusted changes.

---

## 13. Best Practices

- Keep the persistence context scope tight around a single transaction
- Fetch needed lazy data before an entity becomes detached
- Use merge deliberately rather than accidentally on detached entities
- Avoid holding managed entities across long running operations
- Understand which state an entity is in before debugging save issues

### Key Takeaway

1. Every entity exists in one of four lifecycle states
2. Only managed entities are automatically tracked for changes
3. Detached entities require merge to rejoin the persistence context
4. Lifecycle callbacks let code react to specific state transitions

