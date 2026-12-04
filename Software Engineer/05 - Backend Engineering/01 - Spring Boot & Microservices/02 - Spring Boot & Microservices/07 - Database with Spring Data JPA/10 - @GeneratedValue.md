# @GeneratedValue

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-generatedvalue

*@GeneratedValue tells JPA to automatically produce the primary key value instead of the developer setting it by hand.*

![Generated value annotation automates id creation placed beside id](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389237-198130099.png)

---

## 1. What is @GeneratedValue?

@GeneratedValue is placed directly alongside @Id on the same field. It hands id generation over to the persistence provider.

Without it every entity would need its primary key value assigned manually before every single save call.

It supports several generation strategies each suited to a different database and workload pattern.

> 💡 **Definition**
> 
> @GeneratedValue is the annotation that delegates primary key generation to the JPA provider or the underlying database.

---

## 2. Why @GeneratedValue Matters

Manually tracking the next available id across concurrent requests is error prone and simply does not scale.

### What @GeneratedValue gives you

- Automatic id assignment with zero manual tracking
- Safe behavior under concurrent inserts from multiple requests
- A choice of strategies matching different database engines
- One less field to populate before every save call
- Consistent id generation across the entire application

---

## 3. Analogy: The Ticket Dispenser

Think of @GeneratedValue like a ticket dispenser at a counter. Every visitor pulls a ticket and the next number comes out automatically.

> 💡 **Analogy**
> 
> Nobody manually counts and assigns ticket numbers. The dispenser handles it and no two visitors ever get the same number.

![Ticket dispenser next number issued no manual counting](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389590-437346889.png)

---

## 4. Core Concepts

The strategy attribute controls exactly how the generated value gets produced.

- IDENTITY strategy relying on a database auto increment column
- SEQUENCE strategy pulling values from a database sequence
- AUTO strategy letting the provider pick a suitable default
- TABLE strategy simulating a sequence using a regular table

![Identity strategy sequence strategy auto strategy](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389750-539577465.png)

---

## 5. How It Works

When save is called on an entity with no id value already set the provider recognizes the field as generated.

Based on the chosen strategy it fetches or produces a new value before the insert. That value is assigned back onto the entity.

![Save called without id provider generates value assigned before insert](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389810-663256561.png)

---

## 6. Architecture & Components

@GeneratedValue interacts closely with both the @Id field and the underlying database's own generation features.

- The strategy attribute selecting the generation approach
- The database's auto increment column or sequence object
- The persistence provider coordinating the actual fetch
- The @Id field that receives the final generated value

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

A common example pairing @Id with the IDENTITY strategy.

**java**

```java
@Entity
public class Invoice { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; private Double amount; // getters and setters
}
```

---

## 9. Advanced Concepts

SEQUENCE backed generation lets Hibernate fetch a block of ids upfront rather than one at a time.

This makes it noticeably better suited to batch insert heavy workloads compared to the IDENTITY strategy.

![Sequence backed generation better for batch inserts](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389870-307747534.png)

---

## 10. Practical / Real-World Usage

Using the IDENTITY strategy against a MySQL auto increment column with the id available immediately after save is a standard real world setup.

![Identity strategy on MySQL auto increment column id available after save](../images/spring-boot-microservices-a-to-z-generatedvalue/1787291389927-862120418.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Id remains null after save | No @GeneratedValue present alongside @Id | Add @GeneratedValue with an appropriate strategy |
| Batch inserts perform poorly | IDENTITY strategy disabling batching internally | Switch to SEQUENCE strategy for better batch performance |
| Sequence not found error at startup | Database sequence object does not exist | Create the sequence or let schema generation create it |
| Duplicate key violation on insert | Manually set id conflicting with the generated sequence | Let the strategy fully own id generation without manual overrides |

> **Note**
> 
> IDENTITY strategy disables JDBC batching in Hibernate since each insert must return its generated value immediately.

---

## 12. Testing, Performance & Security

### Testing

Save several entities in sequence and confirm each receives a distinct non null generated id value.

### Performance

SEQUENCE generally outperforms IDENTITY under heavy insert load because it supports batching while IDENTITY does not.

### Security

Sequential generated ids can leak information about record counts so avoid exposing them directly in public APIs.

---

## 13. Best Practices

- Always pair @GeneratedValue with @Id on the same field
- Prefer SEQUENCE over IDENTITY for high volume batch inserts
- Match the strategy to what the target database supports
- Avoid manually setting an id value the strategy already manages
- Use AUTO only during early development and pick an explicit strategy for production

### Key Takeaway

1. @GeneratedValue automates primary key generation for an entity
2. It always works together with an @Id field
3. The strategy attribute controls exactly how values are produced
4. IDENTITY and SEQUENCE are the two most commonly used strategies

