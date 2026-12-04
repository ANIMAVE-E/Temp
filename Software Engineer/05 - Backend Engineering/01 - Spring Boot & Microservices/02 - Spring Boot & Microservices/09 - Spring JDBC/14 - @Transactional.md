# @Transactional

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-transactional-m9

*Over JdbcTemplate calls Transactional binds one shared Connection to the method so every call inside it takes part in the exact same transaction.*

![A method call binding a connection through DataSourceTransactionManager shared by two JdbcTemplate calls against the database](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981142504-254829755.png)

---

## 1. What is @Transactional?

In a JdbcTemplate based application Transactional relies on DataSourceTransactionManager rather than the JpaTransactionManager used with JPA.

It still declares one method as a transactional unit exactly the same way it does anywhere else in Spring.

The same annotation attributes propagation isolation readOnly and rollback rules all apply identically here.

What differs is purely which transaction manager bean performs the underlying commit and rollback.

> 💡 **Definition**
> 
> Over JdbcTemplate calls Transactional declares a method as a transactional unit managed by DataSourceTransactionManager binding a single connection for that method's lifetime.

---

## 2. Why @Transactional Matters

JdbcTemplate methods each borrow and return their own connection independently by default.

Without Transactional two JdbcTemplate calls in the same method could run against two entirely different pooled connections.

### What Transactional Guarantees Here

- Every JdbcTemplate call inside the method shares one single connection
- That shared connection is what makes a real database transaction possible across calls
- Automatic rollback triggered by unchecked exceptions same as anywhere else
- Consistent behavior across JdbcTemplate calls without any manual wiring

---

## 3. Analogy: One Shared Cart For A Whole Shopping Trip

Think of Transactional over JdbcTemplate calls like handing a shopper one single cart for an entire shopping trip instead of a new cart at every aisle.

> 💡 **Analogy**
> 
> A new cart per aisle means nothing collected earlier travels with the shopper to checkout. One shared cart for the whole trip means everything gets checked out together. Transactional gives a method's JdbcTemplate calls that same one shared cart.

![A shopper given a new cart every aisle compared to one shared cart carrying everything to checkout together](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981143707-894376172.png)

---

## 4. Core Concepts

A few pieces specific to JDBC based transactions matter beyond what Module Eight for JPA.

### 4.1 DataSourceTransactionManager

DataSourceTransactionManager is the transaction manager bean used when data access goes through JdbcTemplate rather than JPA.

### 4.2 Connection Binding

Spring binds one Connection to the current thread for the duration of the transaction so every JdbcTemplate call reuses it.

### 4.3 Synchronization With JdbcTemplate

JdbcTemplate automatically detects and reuses that thread bound connection instead of borrowing a fresh one from the pool.

### 4.4 Mixing JdbcTemplate And JPA

A single transaction manager cannot usually coordinate both JpaTransactionManager and DataSourceTransactionManager at once without extra configuration.

| Data Access Style | Transaction Manager |
|---|---|
| JdbcTemplate | DataSourceTransactionManager |
| JPA Spring Data | JpaTransactionManager |
| Mixed JDBC and JPA | JpaTransactionManager configured against the same DataSource |

![JdbcTemplate and JPA data access styles each backed by their own matching transaction manager](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981144572-112438407.png)

---

## 5. How It Works

The proxy behind Transactional works identically here to how it works anywhere else in Spring.

What changes underneath is that DataSourceTransactionManager binds a raw Connection rather than an EntityManager to the transaction.

1. The proxy intercepts the call and asks DataSourceTransactionManager to begin
2. A Connection is borrowed from the DataSource and bound to the current thread
3. Every JdbcTemplate call inside the method reuses that same bound connection
4. The proxy commits or rolls back that connection once the method returns or throws

![DataSourceTransactionManager beginning a transaction borrowing and binding a connection then committing or rolling back](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981145406-896884932.png)

---

## 6. Architecture & Components

The moving pieces here mirror the JPA case closely with one key substitution.

DataSourceTransactionManager replaces JpaTransactionManager as the component driving commit and rollback.

- The Transactional annotation on the JdbcTemplate backed service method
- DataSourceTransactionManager binding a Connection to the current thread
- JdbcTemplate detecting and reusing that thread bound connection
- The underlying DataSource supplying the actual pooled connection

---

## 7. Setup & Configuration

DataSourceTransactionManager is autoconfigured automatically once Spring Boot detects JdbcTemplate on the classpath without JPA.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

No manual bean definition is required for the common single DataSource case.

---

## 8. Basic Implementation

A JdbcTemplate backed service method sharing one connection across two repository calls.

**java**

```java
@Service
public class OrderJdbcService { private final JdbcTemplate jdbcTemplate; public OrderJdbcService(JdbcTemplate jdbcTemplate) { this.jdbcTemplate = jdbcTemplate; } @Transactional public void placeOrder(Order order) { jdbcTemplate.update("INSERT INTO orders (id, status) VALUES (?,?)", order.getId(), "PLACED"); jdbcTemplate.update("UPDATE inventory SET quantity = quantity -? WHERE product_id =?", order.getQuantity(), order.getProductId()); }
}
```

Without Transactional those two calls could each grab a different pooled connection with no shared transaction at all.

**java**

```java
public void placeOrderUnsafe(Order order) { jdbcTemplate.update("INSERT INTO orders (id, status) VALUES (?,?)", order.getId(), "PLACED"); jdbcTemplate.update("UPDATE inventory SET quantity = quantity -? WHERE product_id =?", order.getQuantity(), order.getProductId());
}
```

---

## 9. Advanced Concepts

Mixing JdbcTemplate calls and JPA repository calls inside the same Transactional method needs a single transaction manager both can share.

JpaTransactionManager can usually manage a plain JDBC connection too since it is built on top of the same DataSource.

### 9.1 Sharing One Transaction Manager Across JDBC And JPA

Configuring JpaTransactionManager as the single transaction manager lets both JdbcTemplate and JPA participate in one shared transaction.

![A Transactional method making both a JdbcTemplate call and a JPA repository call through one shared transaction manager](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981146139-656592049.png)

### 9.2 Read Only JdbcTemplate Transactions

readOnly true still applies the same way here letting the connection optionally switch into a read only mode.

---

## 10. Practical / Real-World Usage

This exact combination shows up constantly in services that use JdbcTemplate directly rather than JPA.

- Legacy services built entirely on JdbcTemplate needing multi statement consistency
- Performance sensitive repositories bypassing JPA but still needing real transactions
- Batch jobs combining several JdbcTemplate calls into one atomic unit

![A batch job calling a JdbcTemplate service that runs several calls together as one atomic batch](../images/spring-boot-microservices-a-to-z-transactional-m9/1787981146805-421758670.png)

---

## 11. Error Handling & Troubleshooting

Most problems here come from assuming a shared connection exists when it does not.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two JdbcTemplate calls seem to run in separate transactions | No Transactional annotation wraps the method containing both calls | Add Transactional to the enclosing service method |
| NoTransactionManager bean found at startup | No DataSourceTransactionManager or JpaTransactionManager bean was configured | Ensure a transaction manager bean exists for the active DataSource |
| JdbcTemplate and JPA changes do not roll back together | Two separate transaction managers are each managing their own transaction | Configure one shared transaction manager for both access styles |
| Connection leak warnings appear under load | A thread bound connection was never released back to the pool | Verify the transaction proxy is completing normally on every path |

> **Note**
> 
> JdbcTemplate silently reuses whatever connection is already bound to the current thread. Without Transactional there is no bound connection at all so each call gets its own.

---

## 12. Testing Performance & Security

### Testing

Test that a failure in the second of two JdbcTemplate calls correctly rolls back the first one as well.

### Performance

Sharing one connection across several JdbcTemplate calls avoids the overhead of borrowing several separate pooled connections.

### Security

Consistent Transactional boundaries stop a JdbcTemplate backed multi step operation from ever committing in a partially applied state.

---

## 13. Best Practices

- Wrap any service method making more than one related JdbcTemplate call in Transactional
- Use one shared transaction manager when mixing JdbcTemplate and JPA in the same application
- Keep JdbcTemplate backed transactional methods at the service layer
- Set readOnly true on purely query oriented JdbcTemplate service methods
- Verify DataSourceTransactionManager or JpaTransactionManager is configured before relying on Transactional

### Key Takeaway

1. Transactional works identically over JdbcTemplate calls as it does over JPA calls
2. DataSourceTransactionManager binds one connection to the method for JdbcTemplate access
3. Without it separate JdbcTemplate calls may silently use separate connections
4. Mixing JdbcTemplate and JPA safely requires one shared transaction manager

