# Logging Database Operations

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-logging-database-operations

*Logging database operations records the SQL a service executes giving diagnostic visibility into data access that application level logs alone cannot provide.*

![A SQL query executing against the database with the query and timing logged for diagnostic visibility](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104718044-951026253.png)

---

## 1. What is Logging Database Operations?

Logging database operations captures the raw SQL executed by a service along with its bound parameters and execution time.

This is typically enabled at the DEBUG level earlier in this module since the resulting volume is far higher than routine INFO output.

It gives a level of detail that application level business event logging simply cannot provide.

This detail is invaluable during development and targeted investigation but rarely appropriate to leave enabled continuously in production.

> 💡 **Definition**
> 
> Logging database operations is the practice of recording the raw SQL bound parameters and execution time for queries a service runs.

---

## 2. Why Logging Database Operations Matters

A slow endpoint can hide an inefficient data access pattern that no amount of application level logging would reveal.

Seeing the actual SQL and its timing exposes exactly what the persistence layer is doing under the hood.

### What Logging Database Operations Provides

- Visibility into the exact SQL a repository method triggers
- Timing data that exposes slow individual queries
- A way to spot inefficient patterns like repeated similar queries
- Detail invaluable during development that DEBUG supports well

---

## 3. Analogy: A Mechanic's Service Log

Think of database operation logging like a mechanic logging every tool used and every minute spent during a car service useful for internal diagnosis but not something normally shown directly to the customer.

> 💡 **Analogy**
> 
> A customer only cares that the car runs well afterward. The mechanic's detailed internal log of every tool and step is what helps diagnose a problem. Database operation logging plays that exact same internal diagnostic role.

![A car brought in for service with the mechanic logging every tool and time used for internal diagnosis not shown to the customer](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104718662-587756164.png)

---

## 4. Core Concepts

A few pieces of detail make database operation logs useful.

### 4.1 Raw SQL Text

Seeing the exact SQL text executed reveals precisely what the persistence layer generated.

### 4.2 Bound Parameter Values

Seeing the actual parameter values bound to the query helps confirm the query ran with the expected input.

### 4.3 Execution Time Per Query

Recording how long each individual query took pinpoints exactly which query is responsible for slowness.

![Core database logging ideas including raw SQL text bound parameter values and execution time per query](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104719231-328492903.png)

---

## 5. How It Works

The JDBC layer sits between repository code and the actual database connection.

1. A repository method triggers a query through the persistence layer
2. The JDBC layer logs the SQL text and timing as it executes
3. The resulting log entry is written at DEBUG level as
4. This happens transparently without any change to the repository code itself

![A repository method triggering a query with the JDBC layer logging SQL and timing written at DEBUG level](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104719826-917716641.png)

---

## 6. Architecture & Components

Database operation logging integrates with the persistence stack rather than application code directly.

- The JDBC driver or a wrapping library that intercepts and logs SQL execution
- The DEBUG level controlling this typically verbose output
- Structured logging making duration a queryable field
- The sensitive data topic later in this module governing what parameters are safe to log

| Environment | Typical Setting |
|---|---|
| Local development | Enabled for full query visibility |
| Production | Disabled or sampled to avoid volume and exposure |

---

## 7. Setup & Configuration

Enabling SQL logging typically means raising a specific package to DEBUG.

**yaml**

```yaml
logging: level: org.hibernate.SQL: DEBUG org.hibernate.orm.jdbc.bind: TRACE
```

This raises the SQL statement logging to DEBUG and the bound parameter logging to TRACE for maximum visibility during investigation.

---

## 8. Basic Implementation

A repository method runs normally while the underlying SQL is captured transparently.

**java**

```java
public Optional<Order> findByCustomerId(Long customerId) { return orderRepository.findByCustomerId(customerId);
}
```

No logging code needs to be added to the repository method itself since the SQL logging happens transparently at the JDBC layer.

---

## 9. Advanced Concepts

Leaving query logging permanently enabled in production carries real risk.

### 9.1 Volume In Production

Leaving SQL logging enabled continuously in production produces an enormous volume of low value entries very quickly.

### 9.2 Sensitive Parameters

Bound parameter values can include sensitive data which the dedicated sensitive data topic later in this module addresses directly.

![Query logging left enabled in production causing huge log volume and sensitive bound parameters leaking](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104720394-396462900.png)

---

## 10. Practical / Real-World Usage

A slow endpoint investigation shows exactly why this level of detail matters.

- An order lookup endpoint feels unusually slow under load
- Query logging is enabled temporarily in a test environment
- The logs reveal a repeated similar query executed once per item in a loop
- This N plus one query pattern is fixed once it becomes visible in the logs

![A slow order lookup endpoint investigated by temporarily enabling query logging revealing an N plus one query pattern](../images/spring-boot-microservices-a-to-z-logging-database-operations/1788104720976-972952659.png)

---

## 11. Error Handling & Troubleshooting

Most database operation logging problems come from leaving it enabled too broadly or too long.

| Problem | Likely Cause | Fix |
|---|---|---|
| Production logs grow unmanageably large | SQL logging was left enabled continuously in production | Enable it temporarily and narrowly for investigation only |
| Sensitive values appear in query logs | Bound parameter logging captured sensitive fields directly | Review and mask sensitive fields as covered in the next topic |
| A slow query cannot be identified | Execution timing was not captured alongside the SQL text | Enable timing logging as covered in the setup section |
| An N plus one pattern goes unnoticed | Query logging was never enabled during investigation | Temporarily enable query logging as shown in the practical usage |

> **Note**
> 
> Enable database operation logging narrowly and temporarily for investigation. Leaving it on continuously in production creates both a volume and a data exposure problem.

---

## 12. Testing Performance & Security

### Testing

Verify SQL logging captures the expected queries and timing when enabled in a local or test environment.

### Performance

SQL logging itself adds measurable overhead at high query volume which is another reason to avoid leaving it enabled continuously.

### Security

Bound parameter values are one of the highest risk sources of accidental sensitive data exposure covered fully in the next topic.

---

## 13. Best Practices

- Enable full SQL logging in local development for visibility
- Enable it only temporarily and narrowly in production for investigation
- Watch execution time per query to catch slow queries early
- Review bound parameters for sensitive data before enabling broadly
- Disable it again once an investigation is complete

### Key Takeaway

1. Database operation logging exposes the raw SQL a service executes
2. It typically runs at DEBUG level given its high verbosity
3. It is invaluable for development and targeted investigation
4. It should rarely be left enabled continuously in production

