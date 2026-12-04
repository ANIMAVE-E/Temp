# CrudRepository

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-crudrepository

*CrudRepository is the foundational Spring Data interface providing the basic set of create read update and delete methods.*

![CrudRepository interface basic crud methods foundation of the hierarchy](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828262-713062970.png)

---

## 1. What is CrudRepository?

CrudRepository extends the root Repository marker interface adding a small focused set of standard methods.

It covers exactly what its name implies. Create read update and delete and nothing beyond that.

Both PagingAndSortingRepository and JpaRepository build additional capability on top of this same foundation.

> 💡 **Definition**
> 
> CrudRepository is the base Spring Data interface providing the standard create read update and delete operations for an entity.

---

## 2. Why CrudRepository Matters

Not every entity needs pagination sorting or JPA specific batch methods.

### What CrudRepository gives you

- A minimal focused interface for simple entities
- Every standard save find and delete operation covered
- A smaller more readable interface surface for simple lookups
- A solid base other richer interfaces extend from
- Straightforward behavior with no unused extra methods

---

## 3. Analogy: The Basic Toolkit

Think of CrudRepository like a basic toolkit. It covers everyday repairs without extra weight to carry around.

> 💡 **Analogy**
> 
> A basic toolkit handles most everyday jobs perfectly well. Extra specialized tools only matter once a specific need shows up.

![Basic toolkit covers everyday repairs no extra weight to carry](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828581-262707360.png)

---

## 4. Core Concepts

A small set of methods make up the entire CrudRepository contract.

- save for creating or updating a single entity
- findById and findAll for reading entities back
- count for retrieving the total number of rows
- deleteById and delete for removing entities

![Save and find by id find all and count delete by id](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828670-585558340.png)

---

## 5. How It Works

Extending CrudRepository pulls in exactly the standard method set with nothing extra.

Spring generates the implementation the same way it does for every other repository interface. It stays immediately ready to inject and use.

![Interface extends crud repository spring generates basic implementation core methods ready immediately](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828778-104599213.png)

---

## 6. Architecture & Components

CrudRepository sits directly beneath the root Repository marker interface in the hierarchy.

- The root Repository interface with no methods at all
- CrudRepository adding the standard CRUD method set
- PagingAndSortingRepository extending it with paging support
- JpaRepository extending further with JPA specific extras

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

A minimal TagRepository extending CrudRepository directly.

**java**

```java
public interface TagRepository extends CrudRepository<Tag, Long> { Optional<Tag> findByName(String name);
}
```

---

## 9. Advanced Concepts

CrudRepository deliberately does not include pagination or sorting support in its method signatures.

A project needing that capability should extend PagingAndSortingRepository or JpaRepository instead of adding it manually.

![No pagination support jpa repository needed for that](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828842-643454095.png)

---

## 10. Practical / Real-World Usage

A TagRepository extending CrudRepository for a simple lookup table with no extra methods needed is a common real world example.

![TagRepository extends crud repository simple lookup table no extra methods needed](../images/spring-boot-microservices-a-to-z-crudrepository/1787292828902-228166642.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Pagination method not available on repository | CrudRepository does not include paging support | Extend PagingAndSortingRepository or JpaRepository instead |
| findAll returns an Iterable not a List | CrudRepository return type differs from JpaRepository | Wrap the result or switch to JpaRepository for a List return type |
| Repository bean not found for injection | Interface declared outside a scanned package | Move the interface into a properly scanned package |
| Unexpected exception type on save | Constraint violation surfaced through the standard save call | Handle the DataAccessException or its relevant subtype |

> **Note**
> 
> CrudRepository findAll returns an Iterable while JpaRepository overrides it to return a List for convenience.

---

## 12. Testing, Performance & Security

### Testing

Test the standard save find and delete methods against a real or embedded database confirming basic CRUD correctness.

### Performance

CrudRepository carries no extra overhead since it exposes a strict subset of what JpaRepository already implements.

### Security

Standard CRUD methods still deserve authorization checks at the service layer before exposing them through an API.

---

## 13. Best Practices

- Use CrudRepository for simple entities with no pagination need
- Upgrade to JpaRepository the moment batch or paging support is needed
- Keep the interface focused rather than adding unrelated methods
- Avoid casting the Iterable return type unnecessarily
- Choose the narrowest interface that fits the use case

### Key Takeaway

1. CrudRepository provides the standard create read update delete methods
2. It sits at the base of the Spring Data repository hierarchy
3. It intentionally excludes pagination and JPA specific extras
4. Richer interfaces like JpaRepository build directly on top of it

