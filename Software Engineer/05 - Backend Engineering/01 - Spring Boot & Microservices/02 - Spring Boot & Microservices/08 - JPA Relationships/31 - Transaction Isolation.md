# Transaction Isolation

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-transaction-isolation

*Transaction isolation controls how much of one transaction's in-progress changes another concurrently running transaction is allowed to see.*

![Two concurrent transactions checked against an isolation level before a shared row becomes visible](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943106722-500977061.png)

---

## 1. What is Transaction Isolation?

Transaction isolation controls how much of one transaction's in-progress changes another concurrently running transaction is allowed to see.

Every transaction runs at an isolation level even when that level is never set explicitly by the developer.

Spring exposes this setting through the Isolation enum passed to the Transactional annotation.

READ_COMMITTED is the isolation level most relational databases apply by default when nothing else is configured.

> 💡 **Definition**
> 
> Transaction isolation decides how visible an uncommitted or concurrently changing row is to other transactions running at the same time.

---

## 2. Why Transaction Isolation Matters

Multiple transactions reading and writing the same rows at the same time can produce results that look correct individually but are wrong together.

Isolation levels exist to control exactly which of those concurrency anomalies a transaction is protected against.

### What Isolation Prevents

- Dirty reads where a transaction sees another transaction's uncommitted changes
- Non repeatable reads where a row read twice inside one transaction returns two different values
- Phantom reads where a range query repeated inside one transaction returns a different row set
- Lost updates where two transactions write the same row and one write silently disappears

---

## 3. Analogy: Peeking Into A Room Being Cleaned

Think of transaction isolation like how much of a hotel room clean in progress a guest is allowed to see.

> 💡 **Analogy**
> 
> A guest who peeks through an open door mid clean sees a messy half finished room. A guest who waits for the door to close and reopen only sees the finished result. Isolation levels decide which guest experience a transaction gets.

![A guest peeking through a door either catching a mid clean view or waiting for the finished room](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943107868-106270671.png)

---

## 4. Core Concepts

Spring's Isolation enum maps directly onto the four standard SQL isolation levels every relational database understands.

### 4.1 READ_UNCOMMITTED

READ_UNCOMMITTED is the loosest level. It allows a transaction to read rows another transaction has changed but not yet committed.

### 4.2 READ_COMMITTED

READ_COMMITTED blocks dirty reads entirely. A transaction only ever sees rows some other transaction has already committed.

### 4.3 REPEATABLE_READ

REPEATABLE_READ adds a guarantee that a row read once returns the exact same value if read again inside that same transaction.

### 4.4 SERIALIZABLE

SERIALIZABLE is the strictest level. It forces concurrently running transactions to behave as though they executed one after another in sequence.

| Level | Dirty Reads | Non Repeatable Reads | Phantom Reads |
|---|---|---|---|
| READ_UNCOMMITTED | Possible | Possible | Possible |
| READ_COMMITTED | Prevented | Possible | Possible |
| REPEATABLE_READ | Prevented | Prevented | Possible |
| SERIALIZABLE | Prevented | Prevented | Prevented |

![Isolation levels ordered from read uncommitted as least strict to serializable as most strict](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943108635-835618890.png)

---

## 5. How It Works

The isolation value on Transactional only takes effect the moment a brand new transaction starts.

Spring's transaction proxy reads that value and passes it down to the underlying database connection before any query runs.

1. The proxy intercepts the call and checks the configured isolation value
2. It opens a new connection or reuses one tied to the current transaction
3. It calls setTransactionIsolation on that connection with the configured level
4. Every query inside the method now runs under that isolation guarantee

![A proxy reading the isolation value and setting it on the connection before queries run](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943109404-575767680.png)

---

## 6. Architecture & Components

A handful of moving pieces cooperate to apply an isolation level to a running transaction.

None of them are visible in application code beyond the single Isolation value set on the annotation.

- The Isolation enum wrapping the standard SQL isolation constants
- The TransactionDefinition interface carrying the isolation value through Spring
- The PlatformTransactionManager translating that value into a database call
- The JDBC Connection applying the isolation level for its lifetime

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter already used for transactions.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

The isolation attribute defaults to Isolation.DEFAULT which simply defers to whatever the underlying database uses.

---

## 8. Basic Implementation

A balance lookup that must never see another transfer's uncommitted change.

**java**

```java
@Service
public class AccountService { @Transactional(isolation = Isolation.READ_COMMITTED) public BigDecimal getBalance(Long accountId) { return accountRepository.findById(accountId).map(Account::getBalance).orElseThrow(); }
}
```

A reconciliation method that reads the same row twice and needs both reads to match.

**java**

```java
@Transactional(isolation = Isolation.REPEATABLE_READ)
public void reconcileBalance(Long accountId) { BigDecimal first = accountRepository.findBalance(accountId); runExternalCheck(); BigDecimal second = accountRepository.findBalance(accountId); if (!first.equals(second)) { throw new IllegalStateException("Balance changed mid reconciliation"); }
}
```

---

## 9. Advanced Concepts

Not every database supports every isolation level the same way.

Postgres silently upgrades a READ_UNCOMMITTED request to READ_COMMITTED since it never implements the looser level.

### 9.1 Isolation Level Support Across Databases

MySQL's InnoDB engine supports all four standard levels and even prevents most phantom reads under REPEATABLE_READ through next key locking.

![Isolation level requests routed through PostgreSQL MySQL InnoDB and Oracle down to row versions](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943110204-457530880.png)

### 9.2 Isolation And Locking Behavior

Higher isolation levels are usually implemented through either row locking or multi version snapshots depending on the database engine.

---

## 10. Practical / Real-World Usage

Most everyday CRUD services run comfortably on the default READ_COMMITTED level without ever touching the isolation attribute.

- Financial reconciliation jobs that need a stable snapshot across several reads
- Reporting queries that must not see partially written batch updates
- Inventory checks that require a consistent count across a short transaction

![A reporting job reading a balance twice inside a repeatable read transaction to get matching totals](../images/spring-boot-microservices-a-to-z-transaction-isolation/1787943110988-651204378.png)

---

## 11. Error Handling & Troubleshooting

Isolation related failures usually surface as unexpected data rather than as a thrown exception.

| Problem | Likely Cause | Fix |
|---|---|---|
| Report shows a half updated total | Isolation left at READ_COMMITTED for a multi read report | Raise the method to REPEATABLE_READ or SERIALIZABLE |
| Isolation attribute seems to have no effect | The method joined an already running transaction instead of starting one | Move the call to a fresh top level transactional method |
| Unsupported isolation level exception on startup | The configured level is not supported by the underlying database driver | Pick a level the target database supports |
| Frequent serialization failures under load | SERIALIZABLE used on a high traffic write heavy method | Drop to REPEATABLE_READ or add explicit retry handling |

> **Note**
> 
> Isolation only applies the moment a new transaction begins. A method joining an existing transaction silently keeps that transaction's isolation level instead.

---

## 12. Testing Performance & Security

### Testing

Test isolation behavior by running two threads against the same row and asserting which changes each one is allowed to see.

### Performance

Stricter isolation levels reduce concurrency by holding more locks or checking more row versions for longer.

### Security

Correct isolation stops one transaction from leaking another transaction's uncommitted sensitive data through a dirty read.

---

## 13. Best Practices

- Leave isolation at the database default unless a specific anomaly must be prevented
- Document the exact reason whenever a stricter level is chosen
- Test isolation behavior under real concurrent load rather than assuming it
- Prefer REPEATABLE_READ over SERIALIZABLE when only stable reads are needed
- Never use isolation level changes to paper over a genuine logic bug

### Key Takeaway

1. Transaction isolation controls how visible concurrent changes are between transactions
2. The four standard levels trade concurrency for increasingly strong consistency guarantees
3. Isolation only takes effect the moment a new transaction starts
4. READ_COMMITTED covers most everyday needs while stricter levels solve specific anomalies

