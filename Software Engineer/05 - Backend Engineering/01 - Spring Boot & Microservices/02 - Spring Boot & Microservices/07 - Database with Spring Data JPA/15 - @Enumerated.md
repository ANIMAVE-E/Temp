# @Enumerated

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-enumerated

*@Enumerated controls how a Java enum field gets stored in the database either as a number or as text.*

![Enumerated annotation maps java enum to a column value](../images/spring-boot-microservices-a-to-z-enumerated/1787291986586-780879318.png)

---

## 1. What is @Enumerated?

Java enums are not a native database type so JPA needs explicit instruction on how to store them.

@Enumerated is placed on the enum field and tells the provider exactly which storage representation to use.

Without it JPA still stores the enum but silently falls back to a default that is not always the best choice.

> 💡 **Definition**
> 
> @Enumerated is the annotation controlling whether a Java enum field is persisted as an ordinal number or as its name string.

---

## 2. Why @Enumerated Matters

The default storage representation for enums is fragile in ways that surprise many developers.

### What @Enumerated gives you

- Explicit control over enum storage representation
- Protection against silent data corruption from reordering
- Human readable values when using the STRING option
- A more compact column when using the ORDINAL option
- Predictable behavior instead of relying on hidden defaults

---

## 3. Analogy: Traffic Light Colors

Think of enum storage like naming traffic light colors. Calling a state red is far clearer than calling it state two.

> 💡 **Analogy**
> 
> A number carries no meaning on its own. A name like red or green is immediately understood by anyone looking at it.

![Traffic light colors named states not numbers clear meaning for everyone](../images/spring-boot-microservices-a-to-z-enumerated/1787291986886-326808212.png)

---

## 4. Core Concepts

The EnumType enum offers exactly two storage options for @Enumerated.

- EnumType.ORDINAL storing the enum's position as an integer
- EnumType.STRING storing the enum's actual name as text
- ORDINAL being the silent default when unspecified
- STRING generally being the safer long term choice

![EnumType ordinal EnumType string default is ordinal](../images/spring-boot-microservices-a-to-z-enumerated/1787291986949-241302569.png)

---

## 5. How It Works

When the provider maps an enum field it checks for an @Enumerated annotation and reads its EnumType value.

Based on that value it stores either the integer position or the exact name string every time the entity is saved.

![Enum field annotated provider reads enum type value stored accordingly](../images/spring-boot-microservices-a-to-z-enumerated/1787291987012-6625108.png)

---

## 6. Architecture & Components

@Enumerated sits between the Java enum type and the actual database column it maps to.

- The Java enum type declared with its ordered constants
- The EnumType value chosen through the annotation
- The generated column storing either an integer or text
- The conversion logic applied automatically on every read and write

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

An OrderStatus enum field stored using STRING representation.

**java**

```java
public enum OrderStatus { PENDING, SHIPPED, DELIVERED, CANCELLED
} @Entity
public class Order { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @Enumerated(EnumType.STRING) private OrderStatus status; // getters and setters
}
```

---

## 9. Advanced Concepts

ORDINAL storage silently breaks the moment enum constants get reordered or a new one gets inserted in the middle.

STRING storage avoids that entire class of bug since renaming or reordering constants does not shift what gets stored for existing rows.

![Ordinal breaks on reorder string is safer long term](../images/spring-boot-microservices-a-to-z-enumerated/1787291987074-266979154.png)

---

## 10. Practical / Real-World Usage

Storing an OrderStatus enum as STRING so the raw database value stays directly readable is a very common real world choice.

![OrderStatus enum stored as string readable directly in database](../images/spring-boot-microservices-a-to-z-enumerated/1787291987135-748519180.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Wrong status appears after a code change | New enum constant inserted in the middle shifting ordinals | Switch to EnumType.STRING to avoid ordinal dependence |
| Column value looks like a meaningless number | ORDINAL used without realizing the default was in effect | Add explicit EnumType.STRING for readability |
| Enum constant not found exception on read | Database contains a name no longer defined in the enum | Add the missing constant back or migrate the stored data |
| Column too small for the enum name | Length attribute on Column left too small for STRING storage | Increase the length attribute to fit the longest constant name |

> **Note**
> 
> Without an explicit @Enumerated annotation JPA silently falls back to ORDINAL which is rarely what a team wants.

---

## 12. Testing, Performance & Security

### Testing

Save an entity with every enum constant and confirm each one round trips correctly after a fresh reload.

### Performance

ORDINAL storage uses less space per row but the difference rarely matters compared to the safety STRING provides.

### Security

Enum values are internal application state so no special sanitization is typically needed beyond normal input validation.

---

## 13. Best Practices

- Always specify EnumType.STRING explicitly rather than relying on the default
- Never reorder existing enum constants once data has been persisted
- Size the backing column generously for future constant names
- Keep enum constant names stable once used in production data
- Document any enum used across multiple entities consistently

### Key Takeaway

1. @Enumerated controls how a Java enum is stored in the database
2. ORDINAL stores a fragile integer position by default
3. STRING stores the readable name and is generally safer
4. Explicit STRING should be the default choice in most projects

