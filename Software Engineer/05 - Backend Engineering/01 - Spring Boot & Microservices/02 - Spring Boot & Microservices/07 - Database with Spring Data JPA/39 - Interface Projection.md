# Interface Projection

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-interface-projection

*Interface Projection declares only getter methods and lets Spring generate a proxy implementation with zero code written by hand.*

![Interface projection getter methods only spring generates a proxy](../images/spring-boot-microservices-a-to-z-interface-projection/1787574914884-914541927.png)

---

## 1. What is an Interface Projection?

An interface projection is simply a plain Java interface declaring getter methods matching the fields to project.

No implementing class is ever written. Spring generates a runtime proxy backing every declared getter.

This makes it the simplest projection style for straightforward flat field selections.

> 💡 **Definition**
> 
> An Interface Projection is a getter only interface Spring backs with a generated proxy at query execution time.

---

## 2. Why Interface Projection Matters

For many simple field selections no custom class or constructor logic is needed.

### What Interface Projection gives you

- Zero implementation code required for the simplest cases
- A minimal declaration expressing exactly which fields matter
- Automatic proxy generation handled entirely by Spring
- Support for both closed and open projection styles
- Nested interface support for traversing relationships

---

## 3. Analogy: The Contract Listing Requirements

Think of an interface projection like a contract listing requirements with no implementation provided. Someone else fulfills it.

> 💡 **Analogy**
> 
> The contract only states what is required. Spring plays the role of the party that fulfills every requirement listed.

![Contract listing requirements no implementation provided someone else fulfills it](../images/spring-boot-microservices-a-to-z-interface-projection/1787574915535-967157926.png)

---

## 4. Core Concepts

Interface projections come in two distinct flavors.

- Closed projections whose getters map directly to entity fields
- Open projections using SpEL expressions for computed values
- No constructor ever needed for either style
- Nested interfaces for projecting related entity data

![Closed projection open projection with spel no constructor needed](../images/spring-boot-microservices-a-to-z-interface-projection/1787574915775-715107759.png)

---

## 5. How It Works

A repository method declares the projection interface as its return type.

At runtime Spring builds a dynamic proxy where each getter call reads directly from the underlying query result row.

![Interface declared as return type spring builds a proxy at runtime getters backed by query results](../images/spring-boot-microservices-a-to-z-interface-projection/1787574915863-833320687.png)

---

## 6. Architecture & Components

Interface projections rely entirely on runtime proxy generation rather than any hand written class.

- The declared getter only interface itself
- The generated proxy implementing that interface at runtime
- The underlying query result row backing each getter
- Optional SpEL expressions for open projection computed getters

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

A simple closed interface projection with two getters.

**java**

```java
public interface UserView { String getName(); String getEmail();
} public interface UserRepository extends JpaRepository<User, Long> { List<UserView> findByActiveTrue();
}
```

---

## 9. Advanced Concepts

Interface projections support nesting where a getter returns another projection interface for a related entity.

This lets a projection traverse relationships cleanly without ever pulling in the full related entity.

![Nested interface projections supported traverse relationships through getters](../images/spring-boot-microservices-a-to-z-interface-projection/1787574916056-515822637.png)

---

## 10. Practical / Real-World Usage

A UserView interface with getName and getEmail requiring no hand written class while the proxy handles everything is the standard everyday pattern.

![UserView interface no class written by hand proxy handles everything](../images/spring-boot-microservices-a-to-z-interface-projection/1787574916472-968518573.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Projection getter returns null | Getter name does not match the entity property name | Align getter names exactly with entity property names |
| Nested projection getter fails | Nested interface not properly declared as a projection type | Declare the nested type as its own getter only interface |
| Open projection SpEL fails to evaluate | Value annotation expression referencing a wrong property | Correct the SpEL expression to reference a valid property |
| Unexpected performance cost from open projections | SpEL expressions bypassing query level field selection | Prefer closed projections when custom logic is unnecessary |

> **Note**
> 
> Closed projections are generally more efficient since Spring can optimize the underlying query to select only the needed columns.

---

## 12. Testing, Performance & Security

### Testing

Test interface projections confirming every getter returns the expected value against real query results.

### Performance

Closed interface projections allow the most efficient query generation among all the available projection styles.

### Security

An interface projection naturally limits exposed fields to only those getters declared.

---

## 13. Best Practices

- Prefer closed projections for the simplest flat field cases
- Use open projections sparingly and only for genuine computed values
- Keep getter names aligned exactly with entity property names
- Nest projection interfaces to traverse relationships cleanly
- Switch to a DTO projection when logic outgrows a simple interface

### Key Takeaway

1. Interface projections declare only getter methods with no implementation
2. Spring generates a proxy backing them at query execution time
3. Closed and open styles cover flat fields and computed values
4. Nested interfaces support projecting related entity data cleanly

