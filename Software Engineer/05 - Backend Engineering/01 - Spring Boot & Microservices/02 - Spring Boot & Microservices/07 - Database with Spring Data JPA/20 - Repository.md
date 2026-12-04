# Repository

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-repository-m7

*Repository is the design pattern that gives every entity a dedicated interface for data access hiding the underlying persistence details.*

![Repository pattern data access abstraction one interface per entity](../images/spring-boot-microservices-a-to-z-repository-m7/1787292583661-359225715.png)

---

## 1. What is a Repository?

A repository is a data access abstraction sitting between application code and the persistence layer.

In Spring Data JPA it takes the concrete form of an interface that Spring generates a working implementation for automatically.

The pattern predates Spring Data JPA itself and applies broadly across many frameworks and languages.

> 💡 **Definition**
> 
> A Repository is a dedicated data access interface abstracting persistence operations for a single entity type.

---

## 2. Why Repository Matters

Mixing raw database access directly into business logic makes code harder to test and harder to change later.

### What the Repository pattern gives you

- A clean separation between business logic and data access
- Consistent CRUD behavior reused across every entity
- Easier testing through simple interface based mocking
- A single well defined place to add custom queries
- Freedom to swap the underlying persistence technology later

---

## 3. Analogy: The Librarian At The Desk

Think of a repository like a librarian at the front desk. Visitors ask for a book and never worry about where exactly it sits on the shelves.

> 💡 **Analogy**
> 
> The librarian handles every retrieval request the same simple way. The messy details of shelving stay entirely hidden from visitors.

![Librarian at the desk handles every book request details stay hidden from visitors](../images/spring-boot-microservices-a-to-z-repository-m7/1787292584020-801171634.png)

---

## 4. Core Concepts

A handful of ideas define what makes something a proper Spring repository.

- The @Repository stereotype marking a data access component
- A dedicated data access layer separate from business logic
- Automatic exception translation into Spring's exception hierarchy
- One interface typically dedicated to a single entity type

![Repository stereotype data access layer exception translation](../images/spring-boot-microservices-a-to-z-repository-m7/1787292584117-699594635.png)

---

## 5. How It Works

A developer declares a repository interface extending one of Spring Data's base interfaces.

Spring scans for it at startup generates a working implementation and registers it as a bean ready for injection.

![Interface declared spring generates implementation bean registered automatically](../images/spring-boot-microservices-a-to-z-repository-m7/1787292584180-771304814.png)

---

## 6. Architecture & Components

Spring Data JPA provides a small hierarchy of base repository interfaces to extend from.

- Repository the root marker interface with no methods
- CrudRepository adding basic create read update delete methods
- PagingAndSortingRepository adding pagination and sorting
- JpaRepository adding JPA specific batch operations on top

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

A minimal repository interface with zero implementation code.

**java**

```java
public interface UserRepository extends JpaRepository<User, Long> { Optional<User> findByEmail(String email);
}
```

---

## 9. Advanced Concepts

The repository hierarchy is designed to be layered so each interface adds capability without forcing every project to use all of it.

Choosing CrudRepository over JpaRepository for example keeps a repository's surface smaller when the extra JPA specific methods are never needed.

![Repository hierarchy crud repository jpa repository etc](../images/spring-boot-microservices-a-to-z-repository-m7/1787292584241-655667522.png)

---

## 10. Practical / Real-World Usage

A UserRepository interface with zero implementation code injected directly into a service is the everyday real world pattern.

![UserRepository interface no implementation class written injected and used directly](../images/spring-boot-microservices-a-to-z-repository-m7/1787292584298-862278669.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Repository bean not found for injection | Repository interface outside a scanned package | Ensure the interface sits within a component scanned package |
| Unexpected exception type thrown | Raw provider exception not translated by Spring | Confirm the repository is properly recognized as a Spring bean |
| Repository has too many unused methods | Wrong base interface chosen for the actual need | Extend a narrower interface like CrudRepository instead |
| Circular dependency between repositories | Repositories referencing each other directly | Keep repositories focused and resolve relationships through entities |

> **Note**
> 
> Spring automatically translates provider specific exceptions into its own DataAccessException hierarchy for repositories.

---

## 12. Testing, Performance & Security

### Testing

Test repository methods against a real or embedded database confirming both derived and custom queries behave correctly.

### Performance

Repositories add no meaningful overhead since generated implementations call straight through to EntityManager.

### Security

Keeping data access isolated inside repositories makes it easier to audit exactly where queries touch the database.

---

## 13. Best Practices

- Keep one repository interface dedicated to each aggregate root
- Choose the narrowest base interface that fits the actual need
- Avoid leaking persistence concerns into service layer code
- Name derived query methods precisely and consistently
- Reach for EntityManager directly only when necessary

### Key Takeaway

1. Repository is a pattern abstracting data access behind an interface
2. Spring Data JPA generates a working implementation automatically
3. A small hierarchy of base interfaces offers different capability levels
4. It keeps business logic cleanly separated from persistence details

