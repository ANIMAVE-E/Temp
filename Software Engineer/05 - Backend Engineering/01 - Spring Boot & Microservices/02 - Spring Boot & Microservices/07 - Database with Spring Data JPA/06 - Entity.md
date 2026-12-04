# Entity

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-entity

*An Entity is a Java class annotated with @Entity that JPA registers as a mapping between that class and a database table.*

![Entity class registered with JPA maps to a table](../images/spring-boot-microservices-a-to-z-entity/1787290965480-476701427.png)

---

## 1. What is an Entity?

An entity is a plain Java class marked with the @Entity annotation. JPA treats it as a template for rows in a database table.

Each field on the class typically maps to a column. Each instance of the class represents one row in that table.

Hibernate reads the annotations on the class at startup and builds the actual table mapping behind the scenes.

> 💡 **Definition**
> 
> An Entity is a Java class annotated with @Entity representing a persistent record mapped to a database table.

---

## 2. Why Entities Matter

Without entities every database row would need to be handled as raw column values scattered across the code.

### What entities give you

- A single Java class representing a full database row
- Type safe fields instead of raw column values
- Automatic table creation from the class definition
- A natural place to attach JPA relationships between tables
- A foundation every Spring Data JPA repository builds on

---

## 3. Analogy: The House Blueprint

Think of an entity class like a house blueprint. One blueprint describes the structure and many actual houses get built from it.

> 💡 **Analogy**
> 
> The entity class is the blueprint. Every row saved to the table is one actual house built from that same blueprint.

![One blueprint produces many actual houses](../images/spring-boot-microservices-a-to-z-entity/1787290965936-896595694.png)

---

## 4. Core Concepts

A few rules define what makes a class a valid JPA entity.

- The @Entity annotation marking the class as persistent
- A no argument constructor required by JPA internally
- An @Id annotated field identifying the primary key
- Fields mapped to columns using their names by default

![Entity annotation no arg constructor and an Id field required](../images/spring-boot-microservices-a-to-z-entity/1787290966105-253015980.png)

---

## 5. How It Works

When the application starts Hibernate scans every class annotated with @Entity.

For each one it registers the mapping and derives a table name and column names directly from the class and its fields.

![Class annotated Hibernate registers it table mapped from fields](../images/spring-boot-microservices-a-to-z-entity/1787290966190-9401638.png)

---

## 6. Architecture & Components

An entity class is made up of a small set of building blocks that together define the mapping.

- The class itself annotated with @Entity
- An @Id field marking the primary key column
- Regular fields mapped automatically to matching columns
- Optional @Table and @Column annotations for custom naming

---

## 7. Setup & Configuration

No extra dependency is needed beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A minimal entity class with an id field and two regular fields.

**java**

```java
@Entity
public class Product { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String name; private Double price; // getters and setters
}
```

---

## 9. Advanced Concepts

The default table and column names come straight from the class and field names but that default can always be overridden.

The @Table annotation renames the table and the @Column annotation renames or customizes an individual field mapping.

![Table custom name and Column custom mapping annotations](../images/spring-boot-microservices-a-to-z-entity/1787290966306-448851369.png)

---

## 10. Practical / Real-World Usage

A Product entity mapped to a products table with a custom column name for price is a common real world pattern.

![Product entity with custom column names mapped to a products table](../images/spring-boot-microservices-a-to-z-entity/1787290966365-685959205.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Table not created at startup | Class missing the @Entity annotation | Add @Entity above the class declaration |
| No primary key error | Missing @Id annotation on a field | Mark exactly one field as @Id |
| Column name mismatch with existing table | Default naming does not match the real column | Add an explicit @Column with the correct name |
| Instantiation exception thrown by Hibernate | No no argument constructor present | Add a public or protected no arg constructor |

> **Note**
> 
> Every entity needs exactly one @Id field. Missing it is one of the most common startup failures with JPA.

---

## 12. Testing, Performance & Security

### Testing

Save and retrieve an entity against a real or embedded database confirming every field round trips correctly.

### Performance

Entities themselves add no runtime overhead beyond the normal JPA persistence lifecycle already in place.

### Security

Entities should never be exposed directly to clients. A DTO layer keeps internal fields separate from the API contract.

---

## 13. Best Practices

- Always give an entity a single clearly defined @Id field
- Keep entity classes focused on persistence not business logic
- Use @Table and @Column when the defaults do not fit
- Never expose entity classes directly through API responses
- Provide a no argument constructor as JPA requires

### Key Takeaway

1. An entity is a class annotated with @Entity mapped to a table
2. Every entity needs exactly one @Id field
3. Hibernate derives table and column names automatically by default
4. Table and Column annotations override those defaults when needed

