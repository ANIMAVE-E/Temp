# @Column

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-column

*@Column lets you override the default column mapping for a single field controlling its name nullability and size.*

![Column annotation customizes field mapping placed on a field](../images/spring-boot-microservices-a-to-z-column/1787291758870-474120427.png)

---

## 1. What is @Column?

By default a field maps to a column sharing its exact name with reasonable default type and size settings.

@Column exists to override those defaults on a per field basis whenever the automatic mapping is not good enough.

It is placed directly above the field it customizes and every one of its attributes is optional.

> 💡 **Definition**
> 
> @Column is the annotation that customizes the physical column name nullability length and constraints for a single field.

---

## 2. Why @Column Matters

Real database schemas rarely accept every default JPA would otherwise choose automatically.

### What @Column gives you

- Full control over the physical column name
- The ability to enforce not null at the database level
- Custom length settings for text based columns
- Precision and scale control for exact decimal columns
- Alignment with an existing legacy schema when needed

---

## 3. Analogy: The Custom Label On A Drawer

Think of @Column like a custom label on a storage drawer. The contents stay identical only the label on the front changes.

> 💡 **Analogy**
> 
> A clearer label makes the same drawer easier to find later. A better column name makes the same field easier to query.

![Custom label on a drawer different name same contents easy to find later](../images/spring-boot-microservices-a-to-z-column/1787291759185-373406891.png)

---

## 4. Core Concepts

A handful of attributes on @Column cover the vast majority of real world customization needs.

- The name attribute overriding the physical column name
- The nullable attribute controlling a not null constraint
- The length attribute limiting text based column size
- The unique attribute enforcing a single column uniqueness rule

![Name attribute nullable attribute length attribute](../images/spring-boot-microservices-a-to-z-column/1787291759332-702405522.png)

---

## 5. How It Works

When the provider scans a field it checks for an accompanying @Column annotation right beside it.

If present the provider reads every specified attribute and applies it while generating the column definition.

![Field annotated with column provider reads the attributes column created with custom rules](../images/spring-boot-microservices-a-to-z-column/1787291759396-590885100.png)

---

## 6. Architecture & Components

@Column works purely at the schema metadata level layered directly on top of a single field.

- The annotated field it decorates
- Its individual name nullable length and unique attributes
- The generated DDL fragment that reflects those attributes
- No runtime behavior beyond schema generation and validation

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

A simple example renaming and constraining a field on the User entity.

**java**

```java
@Entity
public class User { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @Column(name = "full_name", nullable = false, length = 100) private String name; // getters and setters
}
```

---

## 9. Advanced Concepts

The unique attribute enforces a single column uniqueness constraint directly at the database level.

For decimal fields the precision and scale attributes together control exact digit count and decimal place count for financial accuracy.

![Unique attribute enforces constraint precision and scale for decimals](../images/spring-boot-microservices-a-to-z-column/1787291759486-763857949.png)

---

## 10. Practical / Real-World Usage

Renaming a name field to full_name while marking it not null to match an existing legacy schema is a very common real world case.

![Column name full_name nullable false renamed and required matches legacy schema](../images/spring-boot-microservices-a-to-z-column/1787291759551-723594061.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Insert fails with a not null violation | Field marked nullable false but left empty at save time | Populate the field or remove the nullable constraint |
| String data gets silently truncated | Value longer than the configured length attribute | Increase the length attribute or shorten the input |
| Duplicate value insert unexpectedly allowed | Missing the unique attribute on a field needing it | Add unique = true to enforce the constraint |
| Decimal values lose precision | No precision and scale specified for a decimal field | Set precision and scale explicitly for exact values |

> **Note**
> 
> @Column only affects schema generation. It never validates data at the application layer without a separate Bean Validation annotation.

---

## 12. Testing, Performance & Security

### Testing

Attempt to save invalid data such as an oversized string and confirm the database rejects it as expected.

### Performance

Reasonable length limits help the database allocate storage efficiently and can slightly improve index performance.

### Security

Length constraints on @Column act as a useful backstop against unexpectedly oversized input reaching storage.

---

## 13. Best Practices

- Use @Column whenever the default mapping is not sufficient
- Set nullable false for required fields
- Choose realistic length values rather than always maximizing them
- Use precision and scale for any field holding monetary values
- Keep naming consistent with the team's actual database convention

### Key Takeaway

1. @Column customizes a single field's column mapping
2. Its attributes cover name nullability length and uniqueness
3. It affects schema generation only not application level validation
4. All of its attributes are optional with sensible JPA defaults

