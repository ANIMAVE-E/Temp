# Batch Fetching

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-batch-fetching

*Batch Fetching groups multiple individual lazy loads into a smaller number of queries instead of firing one query per row.*

![Batch fetching groups lazy loads into batches fewer queries than one per row](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579371398-234635919.png)

---

## 1. What is Batch Fetching?

Batch fetching is a Hibernate feature that groups several pending lazy loads together into a single IN based query.

Instead of one query per row it fetches a configurable batch of related rows at once.

It offers a fetch join alternative for cases where a manual join is harder to express or maintain.

> 💡 **Definition**
> 
> Batch Fetching groups multiple pending lazy loads into fewer combined queries using an IN clause instead of loading one at a time.

---

## 2. Why Batch Fetching Matters

A fetch join is not always the most convenient fix across many different code paths touching the same relationship.

### What batch fetching gives you

- A significant query count reduction with a single annotation
- Applicability across many different access patterns at once
- An alternative fix when a fetch join is awkward to apply
- Configurable batch size tuned to actual real world data patterns
- A meaningful mitigation without rewriting every query manually

---

## 3. Analogy: Grocery Pickup In Batches

Think of batch fetching like grocery pickup done in batches rather than one trip per item. Several items get grabbed per trip instead.

> 💡 **Analogy**
> 
> Making one trip per single grocery item wastes enormous time. Grabbing several items per trip gets everything done far more efficiently.

![Grocery pickup in batches not one trip per item several items per trip instead](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579371892-790289682.png)

---

## 4. Core Concepts

A handful of ideas cover how batch fetching is configured and applied.

- @BatchSize placed on an entity or a collection field
- An IN clause grouping multiple ids into a single query
- A configurable batch size number tuned per use case
- Applicable to both entity associations and collections

![Batch size annotation in clause groups multiple ids configurable batch size number](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579372077-135518531.png)

---

## 5. How It Works

As multiple lazy proxies get queued up for loading Hibernate groups them together.

Instead of individual queries it issues one IN based query per batch fetching several related rows at once with fewer total round trips.

![Multiple lazy proxies queued one in query fetches the batch fewer total round trips](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579372175-7105936.png)

---

## 6. Architecture & Components

Batch fetching operates entirely at the provider level without changing the query text itself.

- The BatchSize annotation configuring the batch grouping
- The queue of pending lazy loads Hibernate tracks internally
- The generated IN clause query fetching each batch
- The configured batch size controlling how many rows per batch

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

A Department entity configured with batch fetching applied on the referencing side.

**java**

```java
@Entity
public class Employee { @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name = "department_id") @BatchSize(size = 20) private Department department;
}
```

---

## 9. Advanced Concepts

Batch fetching does not eliminate extra queries entirely the way a fetch join can.

It still reduces their count significantly. A thousand individual queries can shrink down to a much smaller number depending on the configured batch size.

![Does not eliminate extra queries entirely reduces their count significantly](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579372279-211632977.png)

---

## 10. Practical / Real-World Usage

Setting BatchSize to 20 on Department lets twenty employee departments load together in one combined query instead of twenty separate ones.

![Batch size 20 on department 20 departments loaded in one query instead of 20 separate ones](../images/spring-boot-microservices-a-to-z-batch-fetching/1787579372371-707829656.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Batch fetching seems to have no effect | BatchSize applied to the wrong side of the relationship | Apply BatchSize on the side being lazily loaded repeatedly |
| Batch size too small for real traffic patterns | Default or arbitrary batch size not matching real usage | Tune the batch size based on actual observed access patterns |
| Query count still high despite batching | Batch size set too low relative to the number of rows loaded | Increase the batch size to better match the actual row count |
| Confusion choosing between fetch join and batch fetching | Both solve N plus one but suit different situations | Use a fetch join for one known query and batching for broad access |

> **Note**
> 
> Fetch joins fix a single specific query while batch fetching applies broadly across many different access patterns for a relationship.

---

## 12. Testing, Performance & Security

### Testing

Test with realistic data volumes confirming the actual query count drops as expected with batching enabled.

### Performance

Batch fetching offers a meaningful broad performance improvement with minimal code changes across many access patterns.

### Security

No special security consideration applies directly beyond the general performance and availability implications.

---

## 13. Best Practices

- Apply BatchSize to relationships known to be accessed repeatedly
- Tune the batch size against realistic observed traffic patterns
- Prefer a fetch join for a single well known specific query
- Prefer batch fetching for relationships touched from many code paths
- Monitor actual query counts before and after enabling batching

### Key Takeaway

1. Batch fetching groups multiple lazy loads into fewer IN queries
2. It reduces query count significantly without eliminating it entirely
3. It applies broadly across many access patterns for a relationship
4. It complements rather than replaces targeted fetch joins

