# Transaction Propagation

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-transaction-propagation-m9

*Over JdbcTemplate calls propagation decides whether a method reuses the Connection already bound to the thread or has DataSourceTransactionManager open a separate one.*

![An outer method sharing one bound connection while an inner REQUIRES_NEW method borrows a second connection against the database](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981244734-56126846.png)

---

## 1. What is Transaction Propagation?

Over JdbcTemplate calls propagation still decides whether a method joins the connection already bound to the thread or opens a second one.

DataSourceTransactionManager is what performs that joining suspending or opening behavior underneath.

The propagation values themselves are exactly the same REQUIRED REQUIRES_NEW NESTED and the rest earlier in this course.

What changes here is that the thing being joined or suspended is a raw JDBC Connection rather than a JPA EntityManager.

> 💡 **Definition**
> 
> Over JdbcTemplate calls propagation decides whether a method reuses the Connection already bound to the thread or has DataSourceTransactionManager open a separate one.

---

## 2. Why Transaction Propagation Matters

REQUIRES_NEW over JdbcTemplate calls means two physical connections are held from the pool at the same time.

That extra connection usage can matter far more here than it does with a shared JPA persistence context.

### What Propagation Affects Here

- How many pooled connections a single call chain consumes
- Whether an inner JdbcTemplate call can commit independently of the outer one
- Whether a NESTED call can roll back to a savepoint without undoing the outer work
- How long each connection stays checked out of the pool

---

## 3. Analogy: Putting One Call On Hold To Take A Second Line

Think of REQUIRES_NEW over JdbcTemplate calls like putting one phone call on hold to pick up an entirely separate second line.

> 💡 **Analogy**
> 
> The first call does not hang up. It simply waits on hold while a second independent call happens on another line. Both lines stay occupied at once until the second call finishes and the first one resumes.

![A caller putting the first call on hold to answer a second line before the first call resumes](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981246707-586884185.png)

---

## 4. Core Concepts

The same propagation values covered earlier map onto raw JDBC connections in slightly different ways.

### 4.1 REQUIRED Over JdbcTemplate

REQUIRED reuses the connection already bound to the thread if one exists or opens a fresh one otherwise.

### 4.2 REQUIRES_NEW Over JdbcTemplate

REQUIRES_NEW suspends the currently bound connection and borrows a second one from the pool for the inner call.

### 4.3 NESTED Over JdbcTemplate

NESTED runs inside the same connection using a JDBC Savepoint that the inner call can roll back to independently.

### 4.4 Pool Impact

Every REQUIRES_NEW call chain effectively doubles the number of pooled connections that specific request path can consume.

| Propagation | Connections Used |
|---|---|
| REQUIRED | One shared connection |
| REQUIRES_NEW | Two concurrent connections |
| NESTED | One connection with a savepoint |

![REQUIRED REQUIRES_NEW and NESTED each using a different number of connections from the same pool](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981248014-368798348.png)

---

## 5. How It Works

The proxy behind an inner call still reads the propagation value the exact same way it would for a JPA method.

What it does with a raw JDBC connection differs slightly from what it would do with an EntityManager.

1. The proxy reads the propagation value configured on the inner method
2. For REQUIRED it checks for and reuses a connection already bound to the thread
3. For REQUIRES_NEW it suspends that connection and borrows a fresh one
4. For NESTED it creates a savepoint on the same already bound connection

![A proxy checking the propagation value then reusing suspending and borrowing or creating a savepoint before reaching the database](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981249231-46344967.png)

---

## 6. Architecture & Components

The pieces involved here mirror the JPA case closely with the connection pool now playing a more visible role.

REQUIRES_NEW in particular puts direct pressure on that pool that the JPA equivalent does not always show as clearly.

- The Transactional annotation's propagation attribute on the inner method
- DataSourceTransactionManager evaluating and applying that value
- The connection pool supplying a second connection when REQUIRES_NEW is used
- The JDBC Savepoint API backing NESTED propagation

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used throughout this module.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

Propagation is configured per method through the exact same annotation attribute used anywhere else in Spring.

---

## 8. Basic Implementation

An audit log write that must survive even if the outer order save later rolls back.

**java**

```java
@Transactional(propagation = Propagation.REQUIRES_NEW)
public void recordAuditEntry(String message) { jdbcTemplate.update("INSERT INTO audit_log (message) VALUES (?)", message);
}
```

The outer method calling it from a separate bean so the proxy applies.

**java**

```java
@Transactional
public void placeOrder(Order order) { jdbcTemplate.update("INSERT INTO orders (id, status) VALUES (?,?)", order.getId(), "PLACED"); auditService.recordAuditEntry("Order placed: " + order.getId());
}
```

---

## 9. Advanced Concepts

A high traffic code path calling REQUIRES_NEW frequently puts real pressure on the connection pool in a way that is easy to underestimate.

Every one of those calls holds two connections simultaneously for however long the inner and outer work take together.

### 9.1 Pool Exhaustion Risk With REQUIRES_NEW

A hot path using REQUIRES_NEW liberally can exhaust the connection pool roughly twice as fast as an equivalent REQUIRED path.

![A high traffic path calling REQUIRES_NEW frequently roughly doubling pool usage and exhausting the pool faster](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981250322-724847546.png)

### 9.2 Savepoint Support Varies By Driver

NESTED propagation over JdbcTemplate only works when the underlying JDBC driver supports savepoints.

---

## 10. Practical / Real-World Usage

These propagation patterns appear constantly in services that mix a primary write with a secondary independent one.

- Audit logging that must commit independently of the operation it is logging
- Retry logic isolating one risky step behind its own REQUIRES_NEW boundary
- Partial rollback of one risky JdbcTemplate call using NESTED savepoints

![Placing an order saving it under REQUIRED and logging it under REQUIRES_NEW both reaching the database](../images/spring-boot-microservices-a-to-z-transaction-propagation-m9/1787981251203-416076403.png)

---

## 11. Error Handling & Troubleshooting

Most propagation problems here trace back to pool sizing or driver support rather than the propagation logic itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| Pool exhausted under moderate load | REQUIRES_NEW used too broadly across a hot path | Limit REQUIRES_NEW to independent operations |
| UnsupportedOperationException on a NESTED call | The JDBC driver in use lacks savepoint support | Switch to REQUIRES_NEW or a driver that supports savepoints |
| Inner REQUIRES_NEW call deadlocks against the outer one | Both connections are locking the same row at once | Avoid touching the same row from both connections simultaneously |
| Audit write disappears along with the outer rollback | REQUIRED was used instead of REQUIRES_NEW for the audit call | Switch the audit call's propagation to REQUIRES_NEW |

> **Note**
> 
> Size the connection pool with REQUIRES_NEW usage in mind. A hot path calling it frequently needs roughly double the pool capacity a REQUIRED equivalent would need.

---

## 12. Testing Performance & Security

### Testing

Test that a REQUIRES_NEW call commits independently even when the outer transaction is forced to roll back.

### Performance

Every REQUIRES_NEW call chain costs real pool capacity so measure that impact rather than assuming it is negligible.

### Security

Keeping sensitive audit writes on REQUIRES_NEW ensures they persist even when the operation they are logging ultimately fails.

---

## 13. Best Practices

- Use REQUIRES_NEW sparingly and only for independent work
- Size the connection pool with REQUIRES_NEW usage explicitly accounted for
- Confirm the JDBC driver supports savepoints before relying on NESTED
- Keep REQUIRES_NEW calls short so the second connection is held briefly
- Prefer REQUIRED as the default and reach for the others only with a clear reason

### Key Takeaway

1. Propagation over JdbcTemplate governs how a raw connection is reused or suspended
2. REQUIRES_NEW borrows a second connection and doubles pool pressure
3. NESTED relies on a JDBC savepoint that not every driver supports
4. Connection pool sizing must account for propagation choices under real load

