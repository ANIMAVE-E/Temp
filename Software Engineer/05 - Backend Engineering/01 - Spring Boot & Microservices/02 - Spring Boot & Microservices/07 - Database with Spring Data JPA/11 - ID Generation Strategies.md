# ID Generation Strategies

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-id-generation-strategies

*ID Generation Strategies are the four different ways JPA can produce a primary key value on behalf of an entity.*

![Multiple strategies available each suited differently chosen per use case](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291522514-79649735.png)

---

## 1. What are ID Generation Strategies?

JPA defines a GenerationType enum with four options. Each one describes a different technique for producing primary key values.

The strategy is set through the strategy attribute of @GeneratedValue. It directly controls how and when a new id gets created.

Choosing the right one depends heavily on the target database and how the application inserts data.

> 💡 **Definition**
> 
> ID Generation Strategies are the GenerationType options IDENTITY SEQUENCE TABLE and AUTO used with @GeneratedValue.

---

## 2. Why ID Generation Strategies Matter

Picking the wrong strategy can quietly hurt insert performance or break compatibility with a particular database engine.

### What understanding strategies gives you

- The ability to pick the right fit for a target database
- Better insert performance through informed strategy choice
- Portability across databases when using AUTO deliberately
- Awareness of batching tradeoffs tied to each strategy
- Confidence debugging id related startup errors

---

## 3. Analogy: Different Queue Systems

Think of the strategies like different queue systems at different offices. Each one hands out numbers using its own method.

> 💡 **Analogy**
> 
> Every queue system achieves the same goal of ordering visitors. The method behind each one is different.

![Different queue systems each handles numbers differently same goal different method](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291522874-330386661.png)

---

## 4. Core Concepts

Four GenerationType values cover every strategy JPA supports.

- IDENTITY relying entirely on a database auto increment column
- SEQUENCE pulling values from a dedicated database sequence
- TABLE simulating a sequence using an ordinary database table
- AUTO letting the persistence provider choose automatically

![Identity sequence table auto](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291522965-266337278.png)

---

## 5. How It Works

The strategy is fixed at mapping time through the @GeneratedValue annotation on the entity's id field.

At save time the provider follows whichever path that strategy defines and produces the id accordingly before the actual insert.

![Strategy selected at mapping time provider follows that path id produced accordingly](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291523023-352144038.png)

---

## 6. Architecture & Components

Each strategy interacts with a different piece of database infrastructure underneath the JPA layer.

- IDENTITY depending on the database's native auto increment feature
- SEQUENCE depending on a real database sequence object
- TABLE depending on a plain table simulating sequence behavior
- AUTO delegating the actual choice to the provider itself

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

Comparing IDENTITY and SEQUENCE side by side on two similar entities.

**java**

```java
@Entity
public class Invoice { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
} @Entity
public class Payment { @Id @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "payment_seq") @SequenceGenerator(name = "payment_seq", sequenceName = "payment_seq", allocationSize = 50) private Long id;
}
```

---

## 9. Advanced Concepts

The allocationSize on a SequenceGenerator controls how many ids Hibernate reserves from the sequence in one round trip.

A larger allocation size reduces database round trips significantly. Batch heavy applications benefit the most from tuning this value.

![Sequence allocation size tuning reduces round trips to database](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291523083-902950641.png)

---

## 10. Practical / Real-World Usage

Teams commonly choose SEQUENCE on PostgreSQL. IDENTITY fits MySQL better. AUTO suits database agnostic library code instead.

![PostgreSQL uses sequence MySQL uses identity portable code uses auto](../images/spring-boot-microservices-a-to-z-id-generation-strategies/1787291523140-724722984.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Sequence not found at startup | SEQUENCE strategy used without an existing sequence | Create the sequence or configure schema generation to create it |
| Batching silently disabled | IDENTITY strategy used under heavy batch insert load | Switch to SEQUENCE with a tuned allocation size |
| Slow inserts under concurrency | Allocation size left at the default of one | Increase allocationSize to reduce round trips |
| Strategy behaves differently across environments | AUTO resolving differently per database dialect | Pin an explicit strategy instead of relying on AUTO in production |

> **Note**
> 
> AUTO is convenient for prototyping but production systems usually pin an explicit strategy for predictable behavior.

---

## 12. Testing, Performance & Security

### Testing

Insert several entities under load and confirm ids remain unique with no collisions across concurrent transactions.

### Performance

SEQUENCE with a tuned allocation size generally outperforms IDENTITY for high volume batch inserts.

### Security

Sequential ids from any strategy can reveal record counts so avoid exposing raw values in public APIs.

---

## 13. Best Practices

- Pin an explicit strategy for production rather than relying on AUTO
- Prefer SEQUENCE with a tuned allocation size for batch heavy workloads
- Use IDENTITY only when the target database lacks sequence support
- Reserve TABLE strategy for legacy databases with no other option
- Benchmark insert throughput before committing to a strategy at scale

### Key Takeaway

1. Four GenerationType strategies exist named IDENTITY SEQUENCE TABLE and AUTO
2. The right choice depends on the target database and insert volume
3. SEQUENCE generally offers the best batch insert performance
4. Production systems should pin an explicit strategy over AUTO

