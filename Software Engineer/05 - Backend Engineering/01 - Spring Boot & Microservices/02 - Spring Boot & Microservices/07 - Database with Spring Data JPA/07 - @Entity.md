# @Entity

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-entity-m7

*@Entity is the specific annotation that marks a Java class as persistent letting JPA register it as a table mapping.*

![Entity annotation marks class persistent JPA provider registers it](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086140-71106044.png)

---

## 1. What is @Entity?

@Entity is a class level annotation from the jakarta.persistence package. Placing it above a class tells JPA that class is persistent.

Without this annotation JPA simply ignores the class completely. It never becomes part of the persistence model.

The annotation itself carries very little configuration. Its main optional element is a custom name used inside JPQL queries.

> 💡 **Definition**
> 
> @Entity is the jakarta.persistence annotation that registers a Java class as a JPA managed persistent entity.

---

## 2. Why @Entity Matters

JPA needs an explicit signal to know which classes represent database rows and which are ordinary helper classes.

### What @Entity gives you

- A clear explicit signal that a class is persistent
- Automatic registration with the JPA metadata model
- The starting point every table mapping depends on
- An optional custom name usable inside JPQL queries
- A required foundation before any other JPA annotation works

---

## 3. Analogy: The Official Stamp

Think of @Entity like an official stamp placed on a document. The stamp is what makes the document recognized as valid.

> 💡 **Analogy**
> 
> A document without the stamp is just paper. A class without @Entity is just a plain Java object JPA never looks at.

![Official stamp on a document makes it recognized as valid](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086475-254210764.png)

---

## 4. Core Concepts

A small set of rules govern how @Entity is used on a class.

- Placed directly above the class declaration
- An optional name attribute for the JPQL entity name
- Always paired with an @Id field on the same class
- Requires a no argument constructor to exist

![Class level annotation optional name attribute requires an id field](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086569-940137105.png)

---

## 5. How It Works

At application startup the JPA provider scans the classpath for every class carrying the @Entity annotation.

For each match it builds an internal metadata model. That model is what everything else including Hibernate proxies gets generated from.

![Annotation processed at startup metadata model built proxy created](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086697-74582533.png)

---

## 6. Architecture & Components

@Entity sits at the very top of the JPA annotation stack that every mapped class relies on.

- The annotation itself declared on the class
- Its optional name element for JPQL references
- The metadata model built from it at startup
- Downstream annotations like @Id and @Column depending on it

---

## 7. Setup & Configuration

The annotation ships as part of the same Spring Data JPA starter already used for every entity class.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

The plain form of @Entity with no attributes applied to a simple class.

**java**

```java
@Entity
public class Order { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String status; // getters and setters
}
```

---

## 9. Advanced Concepts

The name attribute on @Entity overrides the default JPQL entity name which otherwise matches the class name exactly.

This matters when the class name collides with another entity in a different package or when a shorter JPQL alias is preferred.

![Name attribute overrides default used inside JPQL queries](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086763-712804715.png)

---

## 10. Practical / Real-World Usage

A class named User annotated as @Entity(name = AppUser) to avoid clashing with a security framework class of the same name is a common real world case.

![Entity name AppUser distinct from class name referenced in JPQL](../images/spring-boot-microservices-a-to-z-entity-m7/1787291086822-981900140.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Class treated as a plain object | @Entity annotation missing entirely | Add @Entity directly above the class |
| Ambiguous entity name error at startup | Two entities share the same default name | Give one of them an explicit name attribute |
| JPQL query fails to find the entity | Query references the class name not the custom name | Use the name attribute value inside the JPQL query |
| Instantiation failure during startup | No no argument constructor on the class | Add a public or protected no arg constructor |

> **Note**
> 
> The name attribute only affects JPQL and has no effect on the actual database table name.

---

## 12. Testing, Performance & Security

### Testing

Confirm the entity loads correctly at startup and that JPQL queries referencing its name resolve without error.

### Performance

The annotation itself adds no runtime cost. All the actual work happens once during startup metadata scanning.

### Security

@Entity classes should stay internal to the persistence layer and never be returned directly from a controller.

---

## 13. Best Practices

- Always pair @Entity with exactly one @Id field
- Use the name attribute only when a real naming conflict exists
- Keep entity classes focused purely on persistence concerns
- Provide a no argument constructor on every entity class
- Never confuse the JPQL name with the actual table name

### Key Takeaway

1. @Entity marks a class as persistent and JPA managed
2. It must be paired with an @Id field to be valid
3. Its optional name attribute only affects JPQL not the table
4. The JPA provider scans for it once at application startup

