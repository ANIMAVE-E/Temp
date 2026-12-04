# Read-only Transactions

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-read-only-transactions

*A read-only transaction is a transactional method marked readOnly true telling Spring and the underlying provider that no write ever happens inside it.*

![A method call marked read only skipping dirty checking or routing to a read replica](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943213910-32066970.png)

---

## 1. What is Read-only Transactions?

A read-only transaction is a transactional method marked with readOnly true telling Spring and the underlying provider that no write ever happens inside it.

The attribute is set directly on the Transactional annotation right alongside propagation and isolation.

Spring treats it purely as a hint passed down to whichever persistence provider and database driver are in use.

Most query heavy service methods are good candidates for this attribute.

> 💡 **Definition**
> 
> A read-only transaction is a transaction explicitly marked as containing no write operations letting the underlying provider skip work it would otherwise do to support writes.

---

## 2. Why Read-only Transactions Matter

Every write capable transaction carries overhead that a purely read oriented method never needs.

Marking a method read only lets Hibernate and the database skip that overhead entirely.

### What Read Only Enables

- Hibernate skipping dirty checking snapshots for loaded entities
- The persistence context avoiding an automatic flush before queries run
- The JDBC connection optionally switching into a read only mode
- Read traffic optionally routing to a separate read replica database

---

## 3. Analogy: A Museum Visit With A No Touching Rule

Think of a read only transaction like a museum visit under a strict no touching rule.

> 💡 **Analogy**
> 
> A visitor under that rule can look closely at every exhibit without ever changing one. Guards do not need to watch for accidental damage because the rule already guarantees nothing gets touched.

![A museum visitor looking at an exhibit under a no touching rule instead of a guard stepping in](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943215420-556182390.png)

---

## 4. Core Concepts

The readOnly attribute quietly changes several layers of behavior once it is set to true.

### 4.1 What ReadOnly Signals

It signals that the method body will only ever read data and never persist a change.

### 4.2 Hibernate Flush Mode

Hibernate switches its flush mode so it stops checking loaded entities for changes before every query.

### 4.3 Database Connection Mode

Some JDBC drivers put the underlying connection itself into a read only mode for the life of the transaction.

### 4.4 Replica Routing

A routing data source can inspect the read only flag and send that traffic to a separate read replica instead of the primary database.

| Layer | Behavior Without readOnly | Behavior With readOnly |
|---|---|---|
| Hibernate | Dirty checking runs before every query | Dirty checking is skipped entirely |
| JDBC Connection | Connection stays writable | Connection may switch to read only mode |
| Routing DataSource | Traffic goes to the primary database | Traffic can be routed to a read replica |

![A read only flag reaching Hibernate flush mode JDBC connection mode and replica routing](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943216252-213010870.png)

---

## 5. How It Works

The proxy wrapping a read only method passes that flag down before the transaction begins.

Both the persistence provider and the JDBC connection pick the flag up independently at that point.

1. The proxy intercepts the call and reads the readOnly attribute
2. It marks the new transaction as read only before opening it
3. Hibernate sets its flush mode based on that same flag
4. The JDBC connection optionally switches into read only mode too

![A proxy marking a transaction read only then setting flush mode and connection mode before a query](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943216952-825669816.png)

---

## 6. Architecture & Components

A few independent layers each react to the same single readOnly flag in their own way.

None of them require any extra configuration beyond setting the attribute itself.

- The Transactional annotation carrying the readOnly attribute
- The persistence provider adjusting its flush and dirty checking behavior
- The JDBC driver optionally applying a read only connection mode
- An optional routing data source directing read only calls to a replica

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

readOnly defaults to false so every transactional method stays writable unless the attribute is set explicitly.

---

## 8. Basic Implementation

A search method that only ever reads data.

**java**

```java
@Service
public class ProductService { @Transactional(readOnly = true) public List<Product> searchByCategory(String category) { return productRepository.findByCategory(category); }
}
```

A class level default applied once and overridden per write method.

**java**

```java
@Service
@Transactional(readOnly = true)
public class ProductService { @Transactional public Product updateStock(Long productId, int quantity) { Product product = productRepository.findById(productId).orElseThrow(); product.setStock(quantity); return product; }
}
```

---

## 9. Advanced Concepts

readOnly is only a hint. Nothing in Spring physically prevents a write statement from running inside a read only transaction.

Whether that write fails depends entirely on the persistence provider and database driver combination in use.

### 9.1 What Happens When A Write Sneaks In

Hibernate may quietly skip flushing that change so it never reaches the database at all.

![A routing data source checking read only status and sending the call to a replica or the primary database](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943217900-977336779.png)

### 9.2 Routing Reads To A Replica

A custom AbstractRoutingDataSource can check TransactionSynchronizationManager isCurrentTransactionReadOnly and pick a replica connection automatically.

---

## 10. Practical / Real-World Usage

Read only transactions show up constantly on search dashboards and reporting endpoints across a typical Spring application.

- Search and listing endpoints that never modify data
- Dashboard and reporting queries pulling large read only datasets
- Reference data lookups called from many other services

![A search endpoint calling a read only service method that queries the database and returns results](../images/spring-boot-microservices-a-to-z-read-only-transactions/1787943218620-638375585.png)

---

## 11. Error Handling & Troubleshooting

Problems here tend to look like a write silently disappearing rather than an obvious error.

| Problem | Likely Cause | Fix |
|---|---|---|
| An update inside a read only method never gets persisted | Hibernate skipped its flush because readOnly was left set to true | Remove readOnly from that specific method or move the write elsewhere |
| Read traffic never reaches the replica | No routing data source is configured to check the readOnly flag | Add a routing data source keyed on the current transaction read only state |
| Connection error about a read only transaction attempting a write | The JDBC driver enforced its read only connection mode strictly | Only mark a method readOnly when it truly performs no writes |
| Reporting query still shows dirty checking overhead in profiling | readOnly was left unset on that specific reporting method | Add readOnly true directly to that method |

> **Note**
> 
> Never rely on readOnly to block a write. Treat it purely as a performance hint and keep write logic out of any method carrying that flag.

---

## 12. Testing Performance & Security

### Testing

Test that a method marked read only never persists a change even when one is attempted inside it.

### Performance

Skipping dirty checking and flush work on every query is the single biggest performance win readOnly provides.

### Security

Marking reporting and lookup methods read only keeps sensitive read paths from accidentally gaining write access.

---

## 13. Best Practices

- Mark every purely query oriented method readOnly true
- Apply readOnly at the class level for read heavy services and override per write method
- Never place actual write logic inside a method marked readOnly
- Pair readOnly with replica routing only after confirming it helps
- Profile before and after to confirm the expected performance gain

### Key Takeaway

1. Read only transactions signal that a method performs no writes at all
2. Hibernate and JDBC drivers use that signal to skip unnecessary write related work
3. The flag is a hint rather than an enforced guarantee against writes
4. It is one of the simplest and most effective performance wins available

