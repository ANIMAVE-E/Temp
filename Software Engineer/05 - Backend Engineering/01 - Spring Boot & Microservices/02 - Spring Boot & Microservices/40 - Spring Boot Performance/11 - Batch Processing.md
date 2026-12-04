# Batch Processing

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-batch-processing

*Batch processing groups many database writes into fewer round trips instead of sending one statement at a time.*

![Many individual inserts being grouped into batches resulting in fewer round trips and faster writes](../images/spring-boot-microservices-a-to-z-batch-processing/1788694676695-907300149.png)

---

## 1. What is Batch Processing?

Batch processing sends multiple database statements together in one round trip instead of one at a time.

A loop performing a thousand separate inserts pays network and transaction overhead a thousand separate times.

The exact same thousand inserts sent as grouped batches pay that overhead only a handful of times.

The previous few topics in this module focused on reads. This topic shifts attention to write heavy workloads.

Batch processing is especially valuable for bulk imports data migrations and any bulk update job.

> 💡 **Definition**
> 
> Batch processing is a technique that groups multiple database write statements into fewer round trips instead of sending each statement individually.

---

## 2. Why Batch Processing Matters

Write heavy workloads like imports and migrations can be dominated entirely by round trip overhead rather than actual database work.

Batching turns that overhead from the dominant cost into a small fraction of total time.

### What Batch Processing Provides

- Dramatically fewer network round trips for bulk writes
- Lower transaction overhead per row written
- Much faster bulk imports and migrations
- Reduced load on the database connection during large write jobs

---

## 3. Analogy: A Bakery Baking Full Trays

Baking one loaf at a time in a giant oven wastes almost the entire capacity of every single bake.

> 💡 **Analogy**
> 
> A bakery with a large oven could bake one loaf at a time by opening and closing the oven door for every single loaf. That approach wastes most of the oven's capacity and burns enormous time on the door alone. A smart bakery lines up a full tray of loaves and bakes them together in one pass. Batch processing does the exact same thing for database writes. Instead of opening a costly round trip for every single row many rows get grouped onto one tray and sent through together.

![One loaf baked at a time wasting oven capacity compared with a full tray loaded for one efficient bake](../images/spring-boot-microservices-a-to-z-batch-processing/1788694677279-321470121.png)

---

## 4. Core Concepts

A few Hibernate and JDBC settings control most real batching behavior.

### 4.1 JDBC Batch Size

The hibernate.jdbc.batch_size property controls how many statements Hibernate groups into a single batch before sending them.

### 4.2 Ordering Inserts And Updates

hibernate.order_inserts and hibernate.order_updates group statements of the same shape together so batching works efficiently.

### 4.3 Identity Generation Conflicts

A primary key strategy that requires a round trip per row such as IDENTITY prevents true insert batching regardless of configuration.

### 4.4 Driver Level Rewriting

Some JDBC drivers such as the MySQL driver need an explicit rewriteBatchedStatements flag to actually batch statements at the wire protocol level.

---

## 5. How It Works

Hibernate builds batches according to a predictable process.

1. Application code performs many save or update calls inside one transaction
2. Hibernate holds pending statements instead of sending each one immediately
3. Once the configured batch size is reached Hibernate sends that group together
4. Ordering settings ensure statements with the same shape get grouped correctly
5. The database processes the batch as a small number of grouped operations
6. The transaction commits once all batches for that unit of work have been sent

---

## 6. Architecture & Components

Several layers need to cooperate correctly for batching to actually take effect.

- Hibernate's session managing pending write statements
- JDBC batch settings controlling group size and ordering
- The JDBC driver translating batches into the real wire protocol
- The primary key generation strategy chosen for each entity

| Without Batching | With Batching |
|---|---|
| One round trip per row | One round trip per batch of rows |
| Bulk import of ten thousand rows is very slow | Same import completes in a fraction of the time |
| High transaction overhead per row | Transaction overhead spread across many rows |

---

## 7. Setup & Configuration

A typical batching configuration touches both Hibernate settings and driver specific flags.

**yaml**

```yaml
spring:
  jpa:
    properties:
      hibernate:
        jdbc:
          batch_size: 50
        order_inserts: true
        order_updates: true
  datasource:
    url: jdbc:mysql://localhost:3306/orders?rewriteBatchedStatements=true
```

The rewriteBatchedStatements flag is specific to the MySQL driver and is required there for real batching to occur at the wire level.

---

## 8. Basic Implementation

Saving many entities inside one transaction lets Hibernate group them into batches automatically.

**java**

```java
@Transactional
public void importOrders(List<Order> orders) {
    int batchSize = 50;
    for (int i = 0; i < orders.size(); i++) {
        entityManager.persist(orders.get(i));
        if (i % batchSize == 0 && i > 0) {
            entityManager.flush();
            entityManager.clear();
        }
    }
}
```

Flushing and clearing the persistence context periodically prevents memory from growing unbounded while still letting Hibernate batch each group.

---

## 9. Advanced Concepts

Two nuances often trip up teams who enable batching for the first time.

### 9.1 The IDENTITY Generation Trap

An entity mapped with GenerationType.IDENTITY forces Hibernate to insert one row at a time to learn each generated key which quietly disables insert batching.

### 9.2 Memory Growth Without Clearing

Persisting many entities without periodically clearing the persistence context can grow memory usage significantly during a large import.

---

## 10. Practical / Real-World Usage

Picture a nightly job importing fifty thousand orders from an external file into the database.

- The job originally saves each order individually inside its own small transaction
- The import takes over an hour to complete every single night
- The team switches the primary key strategy away from IDENTITY and enables batch settings
- Flushing and clearing every fifty entities keeps memory stable
- The same fifty thousand row import now finishes in a few minutes

---

## 11. Error Handling & Troubleshooting

Batching problems usually come down to a setting that silently prevents real batching from happening.

| Problem | Likely Cause | Fix |
|---|---|---|
| Batch size setting has no visible effect | The entity uses IDENTITY key generation | Switch to a sequence or table based generator that supports batching |
| Large import causes an out of memory error | The persistence context is never cleared during the loop | Flush and clear periodically at the configured batch size |
| MySQL batching setting seems ignored | rewriteBatchedStatements was never added to the JDBC URL | Add the flag directly to the datasource URL |

> **Note**
> 
> Always verify real batching with SQL logging since a silently ignored setting looks identical to a correctly configured one.

---

## 12. Testing Performance & Security

### Testing

Test bulk import logic against a realistic row count rather than a handful of sample records.

### Performance

Batch processing often turns an hours long bulk job into a job measured in minutes.

### Security

Validate every row in a bulk import the same way a single row would be validated before it reaches the database.

---

## 13. Best Practices

- Avoid IDENTITY key generation on entities that need real insert batching
- Flush and clear the persistence context periodically during large imports
- Enable ordered inserts and updates alongside a batch size setting
- Add driver specific batching flags where the driver requires them
- Confirm real batching behavior with SQL logging rather than assuming a setting worked

### Key Takeaway

1. Batch processing groups many writes into far fewer database round trips
2. Key generation strategy and persistence context management both affect whether batching actually works
3. Driver specific flags are sometimes required for true wire level batching
4. This technique matters most for bulk imports migrations and large update jobs

