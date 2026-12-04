# Database Transactions

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-database-transactions

*A database transaction groups one or more SQL operations into one atomic unit that either all commit together or all roll back together.*

![A connection with auto commit turned off running two statements before a single commit or rollback decision](../images/spring-boot-microservices-a-to-z-database-transactions/1787980849969-193940826.png)

---

## 1. What is Database Transactions?

A database transaction is a group of one or more SQL operations executed together as one single logical unit of work.

Either every operation inside that unit succeeds and commits or none of them do.

JDBC connections default to auto commit mode where each statement is its own separate transaction.

Turning auto commit off is what lets several statements be grouped into one transaction.

> 💡 **Definition**
> 
> A database transaction is a group of operations that either all commit together or all roll back together as one atomic unit.

---

## 2. Why Database Transactions Matter

Some operations only make sense as a group. A money transfer that debits one account must also credit another.

Without transactions a failure partway through such a group could leave the database in an inconsistent state.

### What Transactions Guarantee

- All operations in the group commit together or none of them do
- The database moves from one valid state directly to another valid state
- Concurrent transactions do not corrupt each other's in progress work
- Once committed a transaction's changes survive even a crash right afterward

---

## 3. Analogy: Signing A Multi Page Contract As One Bundle

Think of a database transaction like signing every page of a multi page contract together as one bundle.

> 💡 **Analogy**
> 
> A contract only becomes binding once every single page is signed. A single missing signature voids the entire bundle rather than leaving it partially valid. A database transaction treats its grouped operations the exact same way.

![A contract bundle either fully signed and binding or missing one page and voided entirely](../images/spring-boot-microservices-a-to-z-database-transactions/1787980851074-929639916.png)

---

## 4. Core Concepts

Four properties known together as ACID describe what a real database transaction guarantees.

### 4.1 Atomicity

Atomicity guarantees every operation in the transaction succeeds together or none of them are applied at all.

### 4.2 Consistency

Consistency guarantees a transaction only ever moves the database from one valid state to another valid state.

### 4.3 Isolation

Isolation guarantees concurrently running transactions do not see each other's incomplete work.

### 4.4 Durability

Durability guarantees a committed transaction's changes survive even if the database crashes immediately afterward.

| Property | Guarantee |
|---|---|
| Atomicity | All operations succeed together or none are applied |
| Consistency | The database only moves between valid states |
| Isolation | Concurrent transactions cannot see each other's incomplete work |
| Durability | Committed changes survive even a crash right afterward |

![Atomicity consistency isolation and durability together forming a reliable transaction guarantee](../images/spring-boot-microservices-a-to-z-database-transactions/1787980851920-276586247.png)

---

## 5. How It Works

A raw JDBC connection starts in auto commit mode where every single statement commits immediately on its own.

Turning auto commit off is the first step toward grouping several statements into one real transaction.

1. Auto commit is turned off on the connection before any statements run
2. Several SQL statements execute using that same connection
3. The application checks whether every statement succeeded
4. It calls commit to save everything or rollback to undo it all

![Auto commit turned off before several statements run followed by a commit or rollback decision](../images/spring-boot-microservices-a-to-z-database-transactions/1787980852687-939111514.png)

---

## 6. Architecture & Components

A database transaction is ultimately a feature of the database engine itself rather than of any particular Java API.

JDBC and Spring both simply provide a way to control that underlying database feature from application code.

- The Connection object whose auto commit mode controls transaction boundaries
- The database engine's own transaction log used to guarantee durability
- The commit and rollback calls that finalize or undo a transaction
- The isolation level controlling how concurrent transactions interact

---

## 7. Setup & Configuration

No extra dependency is required beyond the same JDBC driver earlier in this module.

**xml**

```xml
<dependency> <groupId>org.postgresql</groupId> <artifactId>postgresql</artifactId>
</dependency>
```

Auto commit mode is controlled entirely through the Connection API rather than through any external configuration.

---

## 8. Basic Implementation

A raw JDBC transaction grouping two updates manually.

**java**

```java
Connection connection = dataSource.getConnection();
try { connection.setAutoCommit(false); connection.createStatement().executeUpdate("UPDATE account SET balance = balance - 100 WHERE id = 1"); connection.createStatement().executeUpdate("UPDATE account SET balance = balance + 100 WHERE id = 2"); connection.commit();
} catch (SQLException e) { connection.rollback(); throw new RuntimeException(e);
} finally { connection.setAutoCommit(true); connection.close();
}
```

The same transfer expressed through Spring's Transactional annotation instead.

**java**

```java
@Transactional
public void transfer(Long fromId, Long toId, BigDecimal amount) { accountRepository.debit(fromId, amount); accountRepository.credit(toId, amount);
}
```

---

## 9. Advanced Concepts

Spring's Transactional annotation automates exactly the same auto commit off commit and rollback sequence shown above.

It exists specifically so developers never have to write that manual sequence by hand in everyday application code.

### 9.1 Manual JDBC Transactions Versus Spring

The two approaches ultimately drive the exact same underlying database transaction through different levels of abstraction.

![A manual JDBC transaction and a Spring managed transaction both driving the same underlying database transaction](../images/spring-boot-microservices-a-to-z-database-transactions/1787980853454-598745845.png)

### 9.2 Transaction Logs And Crash Recovery

The database's own transaction log is what allows a committed transaction's changes to survive a crash immediately after commit.

---

## 10. Practical / Real-World Usage

Database transactions underpin nearly every multi step write across a typical application.

- Fund transfers that must debit and credit two accounts together
- Order placement flows that save an order and reserve inventory together
- Batch jobs that must apply many related changes as one atomic unit

![A fund transfer request debiting and crediting two accounts before committing or rolling back together](../images/spring-boot-microservices-a-to-z-database-transactions/1787980854173-257537622.png)

---

## 11. Error Handling & Troubleshooting

Transaction related failures usually surface as partially applied data when the grouping was missed entirely.

| Problem | Likely Cause | Fix |
|---|---|---|
| One update commits while a related update is lost | Two statements ran without ever being grouped into one transaction | Wrap both statements inside one transaction boundary |
| Rollback call throws an exception of its own | The connection was already closed before rollback was attempted | Call rollback before closing the connection in the finally block |
| Auto commit accidentally left on | setAutoCommit false was never called before running the statements | Explicitly disable auto commit at the start of the transaction |
| Deadlock error under concurrent load | Two transactions acquired the same locks in a conflicting order | Access shared rows in a consistent order across all transactions |

> **Note**
> 
> Always restore auto commit back to true before returning a pooled connection. A connection stuck in manual commit mode can corrupt the next borrower's behavior.

---

## 12. Testing Performance & Security

### Testing

Test that a failure partway through a grouped transaction correctly rolls back every earlier operation in that same group.

### Performance

Grouping related writes into one transaction is usually faster than committing each one separately due to reduced log flushing.

### Security

Correct transaction boundaries stop a failed multi step sensitive operation from leaving a partially applied and exploitable state.

---

## 13. Best Practices

- Let Spring's Transactional annotation manage transactions rather than writing raw JDBC commit and rollback by hand
- Always restore auto commit before returning a connection to the pool
- Keep transactions as short as correctness allows
- Access shared rows in a consistent order to reduce deadlock risk
- Test rollback behavior explicitly rather than assuming it from the code alone

### Key Takeaway

1. A database transaction groups operations into one atomic unit of work
2. ACID properties define exactly what a reliable transaction guarantees
3. Raw JDBC controls transactions through auto commit commit and rollback
4. Spring's Transactional annotation automates that exact same underlying mechanism

