# Projections

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-projections

*Projections let a repository return only a subset of an entity's fields instead of always fetching the full entity.*

![Projection concept fetch only needed fields not the full entity](../images/spring-boot-microservices-a-to-z-projections/1787574597574-429290008.png)

---

## 1. What is a Projection?

A projection is a narrower return type describing only the fields a particular query needs.

Instead of loading a full entity with every field the provider selects only the requested columns.

Spring Data JPA supports several projection styles each suited to slightly different situations.

> 💡 **Definition**
> 
> A Projection is a narrower return type exposing only selected fields instead of an entity's full set of properties.

---

## 2. Why Projections Matter

Fetching every field of a wide entity when only a couple are needed wastes bandwidth and memory.

### What Projections give you

- Lighter queries selecting only the columns needed
- Smaller API response payloads for listing style endpoints
- Better performance on entities with many or large fields
- A clean way to shape output without a full manual DTO mapper
- Flexibility to choose interface class or dynamic projection styles

---

## 3. Analogy: The Order Summary Receipt

Think of a projection like an order summary receipt. Only the relevant details are shown rather than the entire order file.

> 💡 **Analogy**
> 
> A customer rarely needs the full order file. A short summary receipt covers exactly what matters to them.

![Order summary receipt only relevant details shown not the entire order file](../images/spring-boot-microservices-a-to-z-projections/1787574598064-7201569.png)

---

## 4. Core Concepts

Spring Data JPA supports three broad projection styles.

- Interface based projections declaring getter methods
- Class based DTO projections using constructor expressions
- Dynamic projections chosen through a generic method parameter
- Both closed and open variants for interface projections

![Interface based projections class based dto projections dynamic projections with generics](../images/spring-boot-microservices-a-to-z-projections/1787574598331-432467223.png)

---

## 5. How It Works

A repository method declares a narrower return type instead of the full entity type.

The provider recognizes that narrower shape and generates a lighter query selecting only the fields it requires.

![Return type declared narrower provider selects only those columns lighter query executed](../images/spring-boot-microservices-a-to-z-projections/1787574598483-480042825.png)

---

## 6. Architecture & Components

Projections sit at the query result mapping layer above the actual SQL execution.

- The projection type declared as the method return type
- The narrowed query generated behind that declaration
- The mapping logic converting raw results into the projection
- The final lightweight object handed back to the caller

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

A simple interface projection exposing only two fields.

**java**

```java
public interface UserSummary { String getName(); String getEmail();
} public interface UserRepository extends JpaRepository<User, Long> { List<UserSummary> findByActiveTrue();
}
```

---

## 9. Advanced Concepts

Projections meaningfully reduce the amount of data transferred out of the database for every query.

This effect grows especially valuable on wide entities carrying many columns or large text and binary fields.

![Reduces data transferred improves performance on wide tables](../images/spring-boot-microservices-a-to-z-projections/1787574598623-82402230.png)

---

## 10. Practical / Real-World Usage

A UserSummary exposing just name and email instead of the full User entity for a lighter listing response is a very common real world pattern.

![UserSummary name and email not the full user entity lighter response payload](../images/spring-boot-microservices-a-to-z-projections/1787574598724-213113111.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Projection returns null fields | Getter method names not matching actual entity field names | Align projection getter names with entity property names |
| Nested projection fails to populate | Nested projection interface not correctly declared | Declare a nested projection interface matching the relation |
| Constructor projection fails at startup | DTO constructor arguments not matching the query select order | Match constructor parameter order exactly to the select clause |
| Unexpected full entity still loaded | Method return type accidentally left as the full entity | Change the return type to the intended projection type |

> **Note**
> 
> Interface projections are proxy backed while class based DTO projections are real constructed objects returned directly.

---

## 12. Testing, Performance & Security

### Testing

Test projection methods confirming every exposed field is populated correctly against a real database.

### Performance

Projections reduce both database load and transferred payload size especially valuable on wide or high traffic tables.

### Security

Projections naturally help avoid accidentally exposing sensitive fields not included in the projected shape.

---

## 13. Best Practices

- Use projections for listing endpoints that never need every field
- Prefer interface projections for simple flat field selections
- Prefer class based DTOs when custom logic is needed in mapping
- Keep projection interfaces focused on exactly what a view needs
- Avoid returning full entities from public read only endpoints

### Key Takeaway

1. Projections return a narrower shape instead of a full entity
2. Spring Data JPA supports interface class and dynamic styles
3. They reduce both query cost and payload size meaningfully
4. They also help avoid exposing unnecessary sensitive fields

