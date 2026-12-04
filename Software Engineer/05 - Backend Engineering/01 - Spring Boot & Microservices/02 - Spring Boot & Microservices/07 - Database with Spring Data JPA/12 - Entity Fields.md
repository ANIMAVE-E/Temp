# Entity Fields

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-entity-fields

*Entity Fields are the regular Java fields declared inside an entity class that JPA automatically maps to database columns.*

![Regular class fields mapped to columns no extra annotation needed](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652044-106753972.png)

---

## 1. What are Entity Fields?

Every plain field declared inside an entity class becomes part of its persistent state by default.

No annotation is required for a basic field to be mapped. JPA maps it automatically using sensible naming and type conventions.

Only fields marked static or transient are skipped. Everything else participates in the table mapping.

> 💡 **Definition**
> 
> Entity Fields are the persistent Java fields of an entity class that JPA maps to table columns by default.

---

## 2. Why Entity Fields Matter

Understanding how fields get mapped by default helps avoid surprises when the generated schema does not match expectations.

### What understanding entity fields gives you

- A clear picture of what gets persisted
- Fewer surprises around generated column names and types
- Knowledge of which fields silently get skipped
- A foundation for later customizing individual mappings
- Confidence reading and debugging generated DDL output

---

## 3. Analogy: The Form With Blank Lines

Think of an entity class like a form with several blank lines. Each line holds one piece of information for a single record.

> 💡 **Analogy**
> 
> A blank line for a signature that never gets stored would not belong on the form. That is exactly what transient fields represent.

![Form with blank lines each line one piece of info filled in per record](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652438-601488863.png)

---

## 4. Core Concepts

A handful of default rules describe how ordinary fields become columns.

- The column name defaulting directly to the field name
- The Java field type mapping to a matching SQL column type
- Field access happening through standard getters and setters
- Only non static non transient fields being persisted

![Default column name from field field type maps to SQL type access via getters and setters](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652564-763283879.png)

---

## 5. How It Works

During startup the provider inspects every declared field on an entity class one at a time.

For each eligible field it reads the Java type and creates a matching column with a compatible SQL type.

![Field declared on class provider reads its type column created to match](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652620-210390500.png)

---

## 6. Architecture & Components

Entity fields sit at the base of the mapping model every other JPA annotation builds on.

- The field declaration itself inside the entity class
- The default naming convention used absent an override
- The type mapping table used to pick a SQL column type
- Optional annotations like @Column layered on top when needed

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

A User entity with two plain fields mapped without any extra annotations.

**java**

```java
@Entity
public class User { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private String name; private String email; // getters and setters
}
```

---

## 9. Advanced Concepts

Fields marked static never participate in mapping since they belong to the class itself rather than any single instance.

Fields marked with @Transient are deliberately excluded as well. Only persistent state ends up mapped to a column.

![Static and transient fields ignored only persistent state mapped](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652677-934646142.png)

---

## 10. Practical / Real-World Usage

A User class with name and email fields producing exactly two matching columns is the standard everyday example.

![User class with name and email two fields two columns standard row layout](../images/spring-boot-microservices-a-to-z-entity-fields/1787291652739-556736508.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Field missing from generated table | Field accidentally marked static or transient | Remove the modifier or the Transient annotation if persistence is intended |
| Column type does not match expectations | Java field type maps to an unexpected default SQL type | Add an explicit @Column with a columnDefinition override |
| Unexpected column name in the schema | Default naming convention does not match team expectations | Add an explicit @Column with the desired name |
| NullPointerException reading a field | Getter or setter missing or broken for that field | Ensure a working getter and setter pair exists |

> **Note**
> 
> Fields are private by convention while getters and setters provide the access JPA and application code both rely on.

---

## 12. Testing, Performance & Security

### Testing

Save and reload an entity confirming every expected field round trips correctly through the database.

### Performance

Extra unused fields on a large entity slightly increase the size of every fetched row so keep entities focused.

### Security

Sensitive fields like passwords should never be mapped directly without careful thought about serialization exposure.

---

## 13. Best Practices

- Keep entity fields focused on persistent state
- Mark truly derived or computed fields as @Transient
- Rely on default naming unless a real reason exists to override it
- Always provide matching getters and setters for every field
- Avoid mixing unrelated concerns inside a single entity class

### Key Takeaway

1. Plain fields become columns automatically with no annotation
2. Static and @Transient fields are excluded from mapping
3. Default column names and types come from the field itself
4. Getters and setters provide the standard access pattern

