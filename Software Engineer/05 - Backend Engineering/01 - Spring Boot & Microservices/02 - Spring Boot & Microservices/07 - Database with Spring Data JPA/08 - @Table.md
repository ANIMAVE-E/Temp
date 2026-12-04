# @Table

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-table

*@Table lets you override the default table name and add extra table level configuration on top of an @Entity class.*

![Table annotation customizes table mapping placed on entity class](../images/spring-boot-microservices-a-to-z-table/1787291185718-246514334.png)

---

## 1. What is @Table?

By default JPA derives a table name straight from the entity class name. @Table exists to override that default when needed.

It is placed directly alongside @Entity on the same class. It never replaces @Entity. It only adds extra table level detail.

Beyond the table name it can also specify a schema and define unique constraints spanning multiple columns.

> 💡 **Definition**
> 
> @Table is the annotation that customizes the physical table name schema and constraints for an entity class.

---

## 2. Why @Table Matters

Real databases rarely match Java class names exactly. Reserved words legacy naming and schema conventions all get in the way.

### What @Table gives you

- Full control over the actual physical table name
- The ability to target a specific database schema
- Composite unique constraints across multiple columns
- A clean way to avoid clashing with reserved SQL words
- Alignment with an existing legacy database structure

---

## 3. Analogy: The Nameplate On A Door

Think of @Table like a nameplate on a door. The room stays exactly the same. Only the label on the outside changes.

> 💡 **Analogy**
> 
> Renaming the door does not change what happens inside the room. The entity class and its behavior stay untouched.

![Nameplate on door room renamed still the same room](../images/spring-boot-microservices-a-to-z-table/1787291186028-397312271.png)

---

## 4. Core Concepts

@Table exposes a handful of attributes that cover most real world naming needs.

- The name attribute setting the physical table name
- The schema attribute targeting a specific database schema
- The uniqueConstraints attribute for composite uniqueness
- Every attribute being fully optional with sensible defaults

![Name attribute schema attribute unique constraints attribute](../images/spring-boot-microservices-a-to-z-table/1787291186084-194184949.png)

---

## 5. How It Works

When the JPA provider scans an @Entity class it also checks for a @Table annotation right beside it.

If present the provider reads its attributes and uses them instead of the default derived table name.

![Entity annotated with table provider reads attributes table created with custom name](../images/spring-boot-microservices-a-to-z-table/1787291186145-351915366.png)

---

## 6. Architecture & Components

@Table works purely at the metadata level alongside the entity it decorates.

- The class level @Entity annotation it sits beside
- Its own name schema and uniqueConstraints attributes
- The generated DDL that reflects those attribute values
- No runtime behavior beyond schema generation itself

---

## 7. Setup & Configuration

No separate dependency is required. @Table ships as part of the same JPA API already available through Spring Data JPA.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A simple example renaming the physical table for an Order entity.

**java**

```java
@Entity
@Table(name = "customer_orders")
public class Order { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String status; // getters and setters
}
```

---

## 9. Advanced Concepts

The uniqueConstraints attribute lets multiple columns together be enforced as unique even when no single column alone is.

This is common for composite business keys such as a pairing of a tenant id and an email address that must be unique together.

![Unique constraints across columns composite uniqueness enforced](../images/spring-boot-microservices-a-to-z-table/1787291186212-866147961.png)

---

## 10. Practical / Real-World Usage

Renaming a User entity table to app_users to avoid the reserved SQL word users is one of the most common real world uses.

![Table name app_users avoids reserved word users matches existing schema](../images/spring-boot-microservices-a-to-z-table/1787291186314-670972964.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| SQL syntax error creating the table | Default table name collides with a reserved SQL word | Add @Table with a non reserved custom name |
| Table created in the wrong schema | No schema attribute specified on @Table | Add the schema attribute pointing to the correct schema |
| Duplicate row insert not rejected | No composite unique constraint defined | Add a uniqueConstraints entry covering the right columns |
| Table not found against an existing database | Name does not match the legacy table exactly | Set the name attribute to match the existing table name |

> **Note**
> 
> @Table only changes metadata. It never renames an already existing table on its own without a migration tool.

---

## 12. Testing, Performance & Security

### Testing

Verify the generated schema against a test database confirming the table name and constraints match what was configured.

### Performance

@Table has zero runtime performance impact. It only affects schema generation and query translation.

### Security

Schema and constraint values should stay static configuration rather than being built from untrusted external input.

---

## 13. Best Practices

- Use @Table whenever the default table name is not acceptable
- Avoid reserved SQL words by giving entities explicit names
- Prefer uniqueConstraints for real composite business keys
- Keep table names consistent with the team's naming convention
- Pair schema aware naming with an actual migration tool in production

### Key Takeaway

1. @Table overrides the default table name derived from the class
2. It can also target a schema and enforce composite uniqueness
3. It is optional and only needed when the defaults do not fit
4. It affects schema generation only, never runtime behavior

