# ORM

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-orm

*ORM stands for Object Relational Mapping. It is the general technique of automatically translating between Java objects and relational database tables.*

![Java object translated by ORM into a relational table row](../images/spring-boot-microservices-a-to-z-orm/1787258581280-6183773.png)

---

## 1. What is ORM?

ORM is a programming technique that maps object oriented classes onto relational database tables so developers can work with objects instead of writing SQL by hand.

It solves what is often called the object relational impedance mismatch. Objects naturally form graphs with references while relational tables use rows and foreign keys.

JPA is the Java standard specification for ORM and Hibernate is the most widely used implementation of that specification in Spring Boot applications.

> 💡 **Definition**
> 
> ORM is the technique of automatically mapping objects to relational database rows bridging the gap between object oriented and relational models.

---

## 2. Why ORM Matters

Without ORM every database interaction requires hand writing SQL and manually converting between result sets and Java objects.

### What ORM gives you

- Working with familiar Java objects instead of raw result sets
- Automatic SQL generation for common operations
- Relationships expressed as object references instead of manual joins
- Less repetitive boilerplate for typical CRUD operations
- A consistent programming model across different databases

---

## 3. Analogy: The Universal Translator

Think of ORM like a universal translator standing between two people who speak different languages. Objects speak one language and tables speak another.

> 💡 **Analogy**
> 
> Neither side needs to learn the other's language directly. The translator handles the conversion in both directions automatically.

![Universal translator between objects speaking one language and tables speaking another](../images/spring-boot-microservices-a-to-z-orm/1787258581756-856560528.png)

---

## 4. Core Concepts

A few ideas define how ORM bridges the two worlds.

- An object graph representing related entities in memory
- Mapping metadata usually expressed through annotations
- The impedance mismatch between objects and tables being solved automatically
- A persistence context tracking managed entity instances

![Object graph mapping metadata and the impedance mismatch solved](../images/spring-boot-microservices-a-to-z-orm/1787258581918-131702898.png)

---

## 5. How It Works

When an object is saved the ORM reads its mapping metadata to determine which table and columns correspond to that class and its fields.

Based on that mapping the ORM generates the appropriate INSERT or UPDATE statement and executes it against the database.

![Object saved fields mapped to columns SQL generated](../images/spring-boot-microservices-a-to-z-orm/1787258582087-381351662.png)

---

## 6. Architecture & Components

A typical ORM setup layers mapping metadata session management and SQL generation on top of the underlying JDBC connection.

- Entity classes annotated with mapping metadata
- A session or persistence context managing entity state
- A dialect translating generic operations into database specific SQL
- A caching layer reducing redundant database round trips

---

## 7. Setup & Configuration

Spring Data JPA brings Hibernate as the ORM implementation through one starter dependency.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple entity showing how a Java class maps directly onto a table.

**java**

```java
@Entity
@Table(name = "users")
public class User { @Id @GeneratedValue private Long id; private String name; private String email;
}
```

---

## 9. Advanced Concepts

Relationships between tables expressed as foreign keys at the database level become simple object references or collections in Java through ORM mapping.

This lets you navigate from an order to its items as a plain Java list instead of writing an explicit join query every single time.

![Foreign key in the table becoming an object reference in Java](../images/spring-boot-microservices-a-to-z-orm/1787258582188-641850101.png)

---

## 10. Practical / Real-World Usage

An Order object holding a list of OrderItem objects automatically persisted across two related tables is a very common real world ORM scenario.

![Order object with a list of OrderItem persisted across two tables](../images/spring-boot-microservices-a-to-z-orm/1787258582274-522795826.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Unexpected extra queries executed | A relationship loaded lazily and accessed outside the session | Adjust fetch strategy or access related data within the transaction |
| Object changes not saved | Entity modified outside a managed persistence context | Ensure the change happens on a managed entity within a transaction |
| Slow performance on large object graphs | Entire graph eagerly loaded when only part was needed | Switch relevant relationships to lazy loading |
| Generated SQL differs from what was expected | Mapping metadata does not match the actual table structure | Review entity annotations against the real database schema |

> **Note**
> 
> ORM removes boilerplate but does not remove the need to understand SQL. Reviewing generated queries occasionally catches real problems early.

---

## 12. Testing, Performance & Security

### Testing

Test entity persistence against a real or embedded database confirming saved objects are retrieved correctly with their relationships intact.

### Performance

ORM adds a small overhead compared to raw JDBC but usually saves far more time than it costs for typical application code.

### Security

ORM generated queries are parameterized by default protecting against SQL injection as long as raw string concatenation is avoided.

---

## 13. Best Practices

- Understand the SQL your ORM generates rather than treating it as a black box
- Choose lazy loading by default and eager loading only when needed
- Keep entity mapping metadata in sync with the actual database schema
- Perform related data access within an active transaction
- Reach for native SQL when the generated query is inefficient

### Key Takeaway

1. ORM automatically maps objects to relational database rows
2. It solves the impedance mismatch between objects and tables
3. JPA is the Java standard with Hibernate as the common implementation
4. Relationships become object references instead of manual joins

