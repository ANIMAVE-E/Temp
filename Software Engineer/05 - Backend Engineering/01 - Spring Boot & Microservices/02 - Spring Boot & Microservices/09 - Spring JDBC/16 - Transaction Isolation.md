# Transaction Isolation

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-transaction-isolation-m9

*Over JdbcTemplate calls isolation is applied by DataSourceTransactionManager calling setTransactionIsolation directly on the JDBC Connection.*

![DataSourceTransactionManager setting isolation on a connection running JdbcTemplate calls then resetting the level before the connection returns to the pool](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981354186-418421983.png)

---

## 1. What is Transaction Isolation?

Over JdbcTemplate calls isolation still controls how much of a concurrent transaction's changes are visible but now it maps directly onto the JDBC Connection API.

DataSourceTransactionManager calls setTransactionIsolation directly on the underlying Connection before any JdbcTemplate call runs.

Spring's Isolation enum values map one to one onto the TRANSACTION constants already defined on java.sql.Connection.

That direct mapping makes isolation behavior here more predictable than it sometimes is when a JPA provider sits in between.

> 💡 **Definition**
> 
> Over JdbcTemplate calls isolation is applied by DataSourceTransactionManager calling setTransactionIsolation directly on the JDBC Connection before the transaction's statements run.

---

## 2. Why Transaction Isolation Matters

A pooled connection is reused by many different callers over its lifetime.

An isolation level left set on a returned connection could silently affect the very next unrelated caller that borrows it.

### What Matters Here

- Isolation is applied directly to the physical JDBC connection for this specific transaction
- It must be reset before that connection returns to the pool for reuse
- The mapping between Spring's Isolation enum and JDBC constants is exact
- Not every database or driver supports every isolation level requested

---

## 3. Analogy: Resetting A Rental Car Before The Next Driver

Think of connection level isolation like adjusting a rental car's seat and mirrors for one driver and resetting them before the next driver gets in.

> 💡 **Analogy**
> 
> One driver's exact seat position works perfectly for their own trip. Leaving it unchanged for the next driver would be confusing and wrong. A connection pool resets isolation the exact same way once a transaction finishes.

![A rental car adjusted for one driver's trip then reset before the next driver gets clean default settings](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981355567-252849158.png)

---

## 4. Core Concepts

A small set of pieces connect Spring's isolation concept directly to the raw JDBC API underneath.

### 4.1 The TRANSACTION Constants

java.sql.Connection defines TRANSACTION_READ_UNCOMMITTED TRANSACTION_READ_COMMITTED TRANSACTION_REPEATABLE_READ and TRANSACTION_SERIALIZABLE as raw integer constants.

### 4.2 Isolation To Constant Mapping

Spring's Isolation enum values map directly onto those exact same JDBC constants with no translation logic needed.

### 4.3 Applying It Through DataSourceTransactionManager

DataSourceTransactionManager calls setTransactionIsolation on the connection right after beginning the transaction and before returning control to JdbcTemplate.

### 4.4 Resetting On Cleanup

The manager restores the connection's original isolation level before it goes back to the pool once the transaction completes.

| Spring Isolation Value | JDBC Constant |
|---|---|
| Isolation.READ_COMMITTED | TRANSACTION_READ_COMMITTED |
| Isolation.REPEATABLE_READ | TRANSACTION_REPEATABLE_READ |
| Isolation.SERIALIZABLE | TRANSACTION_SERIALIZABLE |

![Spring Isolation enum values each mapping directly onto their matching JDBC connection constant](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981356300-414561421.png)

---

## 5. How It Works

The proxy behind an isolation configured method drives DataSourceTransactionManager through a small predictable sequence.

That sequence is what applies and later removes the isolation change on the underlying connection.

1. DataSourceTransactionManager begins the transaction and reads the configured isolation value
2. It calls setTransactionIsolation on the bound connection with that value
3. Every JdbcTemplate call inside the transaction runs under that isolation level
4. The manager restores the connection's original isolation level before releasing it

![A transaction beginning reading the configured isolation setting it on the connection running calls then restoring the original level](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981357133-897047855.png)

---

## 6. Architecture & Components

Isolation over JdbcTemplate calls involves a very short chain of collaborating pieces.

JdbcTemplate itself stays completely unaware that isolation was ever touched by the surrounding transaction manager.

- DataSourceTransactionManager applying and later resetting the isolation level
- The java.sql.Connection whose setTransactionIsolation method changes behavior
- The connection pool responsible for handing out a connection in a clean known state
- JdbcTemplate running its statements unaware that isolation was ever touched

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used throughout this module.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

No configuration beyond the annotation's isolation attribute is required for the common case.

---

## 8. Basic Implementation

A reconciliation method reading a balance twice under REPEATABLE_READ over JdbcTemplate.

**java**

```java
@Transactional(isolation = Isolation.REPEATABLE_READ)
public void reconcileBalance(Long accountId) { BigDecimal first = jdbcTemplate.queryForObject( "SELECT balance FROM account WHERE id =?", BigDecimal.class, accountId); runExternalCheck(); BigDecimal second = jdbcTemplate.queryForObject( "SELECT balance FROM account WHERE id =?", BigDecimal.class, accountId); if (!first.equals(second)) { throw new IllegalStateException("Balance changed mid reconciliation"); }
}
```

The default READ_COMMITTED case needing no explicit isolation attribute at all.

**java**

```java
@Transactional
public BigDecimal getBalance(Long accountId) { return jdbcTemplate.queryForObject( "SELECT balance FROM account WHERE id =?", BigDecimal.class, accountId);
}
```

---

## 9. Advanced Concepts

Not every JDBC driver honors every isolation level a Connection is asked to switch to.

Some drivers throw an exception while others silently fall back to the nearest level they support.

### 9.1 Isolation Level Support Varies By Driver

Checking a specific driver's documentation before relying on a stricter isolation level avoids a nasty runtime surprise.

![A requested isolation level supported by one driver and rejected by a legacy driver with an exception or silent fallback](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981357823-616998800.png)

### 9.2 Leaking Isolation Into The Next Borrower

A manually changed isolation level that is never reset can silently affect the very next unrelated caller of that same pooled connection.

---

## 10. Practical / Real-World Usage

This exact JDBC level isolation control shows up wherever a JdbcTemplate backed method needs a stronger consistency guarantee than the default.

- Reconciliation jobs reading a balance twice and expecting consistent results
- Reporting queries needing a stable read across several JdbcTemplate calls
- Audits verifying no other transaction concurrently altered a row

![A reconciliation job reading a balance twice inside a REPEATABLE_READ method against the database](../images/spring-boot-microservices-a-to-z-transaction-isolation-m9/1787981358600-468340047.png)

---

## 11. Error Handling & Troubleshooting

Most problems here trace back to driver support gaps or a forgotten reset rather than the isolation logic itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| SQLFeatureNotSupportedException on setTransactionIsolation | The driver does not support the requested isolation level | Choose a level the specific driver supports |
| An unrelated request sees an unexpected isolation level | A manually set isolation level was never reset on that connection | Let DataSourceTransactionManager manage isolation instead of setting it manually |
| Reconciliation still sees mismatched reads | Isolation was left at the default READ_COMMITTED for that method | Raise it to REPEATABLE_READ for that specific method |
| Performance regression under load | SERIALIZABLE was applied broadly across a hot code path | Restrict SERIALIZABLE to the few methods that truly need it |

> **Note**
> 
> Never call setTransactionIsolation directly on a pooled connection outside of a transaction manager. It will not be reset and can silently leak into the next unrelated caller.

---

## 12. Testing Performance & Security

### Testing

Test isolation behavior by running two threads against the same row through JdbcTemplate and asserting the expected visibility.

### Performance

Stricter isolation levels reduce how many concurrent JDBC connections can make progress against the same rows.

### Security

Correct isolation over JdbcTemplate calls prevents one connection from leaking another connection's uncommitted sensitive data.

---

## 13. Best Practices

- Let DataSourceTransactionManager apply and reset isolation rather than calling setTransactionIsolation manually
- Leave isolation at the database default unless a specific anomaly must be prevented
- Verify driver support before relying on a stricter isolation level
- Keep methods running under a stricter isolation level short
- Test isolation behavior under real concurrent load through JdbcTemplate

### Key Takeaway

1. Over JdbcTemplate calls isolation maps directly onto raw JDBC connection constants
2. DataSourceTransactionManager applies and later resets that level automatically
3. Driver support for stricter isolation levels varies and should be verified
4. Manual isolation changes outside the transaction manager risk leaking into the pool

