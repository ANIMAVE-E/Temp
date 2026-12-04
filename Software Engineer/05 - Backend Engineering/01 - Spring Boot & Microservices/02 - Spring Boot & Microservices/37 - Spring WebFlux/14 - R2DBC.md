# R2DBC

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-r2dbc

*R2DBC is the specification that brings non blocking reactive access to relational databases that JDBC was never designed to provide.*

![The R2DBC specification implemented by a vendor specific driver connecting to a relational database streaming results as Mono or Flux](../images/spring-boot-microservices-a-to-z-r2dbc/1788503304796-534090908.png)

---

## 1. What is R2DBC?

R2DBC stands for Reactive Relational Database Connectivity and defines a standard for non blocking relational database drivers.

JDBC was designed decades ago around a fundamentally blocking model that no wrapper can truly fix since the blocking happens at the socket level.

R2DBC solves this by defining a driver contract built from the ground up around asynchronous non blocking IO.

> 💡 **Definition**
> 
> R2DBC is a specification defining a standard API for reactive non blocking access to relational databases. Vendor specific drivers implement this specification for databases such as PostgreSQL MySQL and SQL Server. Spring Data R2DBC builds a familiar repository abstraction on top of these drivers matching the style of Spring Data JPA.

---

## 2. Why R2DBC Matters

JDBC's blocking nature means any WebFlux application using it still ties up a thread for every database call regardless of how reactive the rest of the code is.

R2DBC closes this gap letting relational data access participate fully in a non blocking application.

### What R2DBC Enables

- Truly non blocking access to relational databases inside a WebFlux application
- Higher concurrency for services backed by PostgreSQL MySQL or similar databases
- A familiar Spring Data repository style for developers coming from JPA
- Streaming large result sets directly through Flux without a full in memory load

---

## 3. Analogy: The Universal Deposit Slip

A standard deposit slip format works at any bank branch. A customer gets consistent service regardless of which branch they visit.

> 💡 **Analogy**
> 
> A bank customer does not need to learn a different deposit process at every branch. A standard slip format works consistently everywhere the bank operates. R2DBC gives relational database access that same consistency. The same reactive programming model works whether the underlying database is PostgreSQL MySQL or another supported vendor.

![A standard deposit slip format working at any bank branch giving a customer consistent service regardless of branch](../images/spring-boot-microservices-a-to-z-r2dbc/1788503305895-849243851.png)

---

## 4. Core Concepts

R2DBC based data access can be written through a repository abstraction or through direct SQL control.

### 4.1 Spring Data R2DBC Repositories

Extending ReactiveCrudRepository gives declarative derived query methods in the same style Spring Data JPA developers already know.

### 4.2 DatabaseClient

DatabaseClient offers direct explicit SQL control for queries too complex or specific for derived repository methods to express cleanly.

![A data access style split between Spring Data R2DBC repositories offering declarative derived queries and DatabaseClient offering explicit SQL control](../images/spring-boot-microservices-a-to-z-r2dbc/1788503306629-861388868.png)

---

## 5. How It Works

A repository method call flows through the R2DBC driver entirely without blocking.

1. A repository method is called and its query is derived from the method name or an explicit annotation
2. The R2DBC driver sends that SQL to the database using non blocking IO
3. Rows stream back from the database as they become available
4. Each row is mapped to an entity object and emitted as part of a Flux of entities

![A repository method deriving a query having the R2DBC driver send SQL non blocking streaming rows back mapped to entities and emitted as a Flux](../images/spring-boot-microservices-a-to-z-r2dbc/1788503307354-910293809.png)

---

## 6. Architecture & Components

R2DBC's ecosystem mirrors JDBC's structure while replacing the blocking core underneath.

- The R2DBC specification defining the standard driver contract
- Vendor specific implementations such as r2dbc-postgresql and r2dbc-mysql
- Spring Data R2DBC providing ReactiveCrudRepository on top of these drivers
- DatabaseClient offering a lower level fluent API for direct SQL execution

| Layer | JDBC Equivalent |
|---|---|
| R2DBC driver | JDBC driver |
| Spring Data R2DBC repository | Spring Data JPA repository |
| DatabaseClient | JdbcTemplate |

---

## 7. Setup & Configuration

A reactive PostgreSQL setup needs the Spring Data R2DBC starter plus the vendor specific driver.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-r2dbc</artifactId>
</dependency>
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>r2dbc-postgresql</artifactId>
</dependency>
```

**yaml**

```yaml
spring:
  r2dbc:
    url: r2dbc:postgresql://localhost:5432/orders
    username: orders_app
    password: secret
```

---

## 8. Basic Implementation

A repository interface extending ReactiveCrudRepository provides reactive CRUD operations with no implementation code.

**java**

```java
public interface OrderRepository extends ReactiveCrudRepository<Order, Long> {
    Flux<Order> findByCustomerId(Long customerId);
}
```

DatabaseClient handles a case needing more explicit SQL control.

**java**

```java
public Flux<Order> findRecentHighValueOrders() {
    return databaseClient.sql("SELECT * FROM orders WHERE amount > 1000 AND created_at > NOW() - INTERVAL '7 days'")
        .map((row, meta) -> new Order(row.get("id", Long.class), row.get("amount", BigDecimal.class)))
        .all();
}
```

---

## 9. Advanced Concepts

R2DBC intentionally omits certain JPA features that do not fit a reactive model cleanly.

### 9.1 No Lazy Loading

R2DBC has no concept of lazy loaded relationships so related data must be fetched explicitly through separate queries or joins.

### 9.2 No Automatic Dirty Checking

Unlike JPA's persistence context R2DBC requires an explicit save call to persist any change since there is no background dirty checking mechanism.

![No lazy loading requiring explicit joins or multiple queries and no automatic dirty checking requiring an explicit save call both reflecting a different mindset from JPA](../images/spring-boot-microservices-a-to-z-r2dbc/1788503308198-239311818.png)

---

## 10. Practical / Real-World Usage

A high volume inventory query shows R2DBC sustaining low latency under heavy concurrent load.

- An inventory service runs a high volume of concurrent stock level queries
- Each query goes through an R2DBC backed repository
- The PostgreSQL R2DBC driver streams rows back as they arrive
- The service maintains low latency responses even under heavy concurrency

![A high volume inventory query using an R2DBC backed repository with the PostgreSQL driver streaming rows for a low latency response under heavy concurrency](../images/spring-boot-microservices-a-to-z-r2dbc/1788503310230-124053215.png)

---

## 11. Error Handling & Troubleshooting

R2DBC issues often trace back to missing driver dependencies or assumptions carried over from JPA.

| Problem | Likely Cause | Fix |
|---|---|---|
| Application fails to start with no R2DBC connection factory found | The vendor specific R2DBC driver dependency is missing | Add the correct r2dbc driver artifact for the database in use |
| Related entity fields are always null | R2DBC has no lazy loading so relationships are never populated automatically | Fetch related data explicitly through a join query or a separate repository call |
| Changes to an entity never persist | No explicit save call was made after modifying the entity | Call save explicitly since R2DBC has no automatic dirty checking |
| Schema does not exist on a fresh database | R2DBC has no automatic DDL generation the way some JPA setups provide | Manage schema through a migration tool such as Flyway or Liquibase |

> **Note**
> 
> R2DBC deliberately does not replicate every JPA feature. Its simpler model trades some convenience for a truly non blocking foundation.

---

## 12. Testing Performance & Security

### Testing

Use a containerized real database with Testcontainers to test R2DBC repositories against genuine driver behavior.

### Performance

R2DBC's real performance benefit shows up under high concurrency where a blocking JDBC connection pool would otherwise become a bottleneck.

### Security

DatabaseClient's sql method still requires parameterized bindings to avoid SQL injection just as JdbcTemplate does.

---

## 13. Best Practices

- Use Spring Data R2DBC repositories for straightforward CRUD and derived queries
- Reach for DatabaseClient when a query needs explicit SQL control
- Manage schema through a migration tool rather than relying on automatic DDL generation
- Fetch related data explicitly since R2DBC has no lazy loading support
- Always call save explicitly since there is no automatic dirty checking

### Key Takeaway

1. R2DBC is a specification for truly non blocking access to relational databases
2. Spring Data R2DBC repositories offer a familiar declarative style built on top of R2DBC drivers
3. R2DBC omits lazy loading and automatic dirty checking compared to JPA
4. Schema management requires an explicit migration tool since R2DBC has no automatic DDL generation

