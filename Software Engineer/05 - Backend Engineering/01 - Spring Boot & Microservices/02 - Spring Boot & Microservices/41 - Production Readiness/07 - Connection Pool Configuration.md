# Connection Pool Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-connection-pool-configuration

*A connection pool keeps a small set of ready database connections on hand so an application never has to open one from scratch on every request.*

![A request needing a connection which the pool lends out and which is returned after use](../images/spring-boot-microservices-a-to-z-connection-pool-configuration/1788694572664-246571457.png)

---

## 1. What is Connection Pool Configuration?

Opening a fresh database connection is a slow operation involving a network handshake and authentication.

A connection pool avoids that cost by keeping a fixed set of connections open and reusing them across requests.

Spring Boot uses HikariCP as its default pool implementation.

Connection pool configuration is the set of properties that control how many connections exist and how they behave.

Getting this sizing right matters just as much as the production configuration and profile setup covered earlier in this module.

> 💡 **Definition**
> 
> Connection pool configuration is the set of HikariCP properties that control how many database connections a Spring Boot application keeps open and how it manages them over time.

---

## 2. Why Connection Pool Configuration Matters

A pool sized too small causes requests to queue up waiting for a free connection under real load.

A pool sized too large can overwhelm the database itself or waste memory on idle connections.

### What Connection Pool Configuration Provides

- Fast connection reuse instead of repeated expensive handshakes
- A hard ceiling that protects the database from too many simultaneous connections
- Detection of connections that are held too long through leak detection
- Predictable behavior under load once the pool is sized correctly

---

## 3. Analogy: A Car Rental Lot With A Fixed Fleet

Think of a connection pool like a car rental counter that only owns a fixed number of cars.

> 💡 **Analogy**
> 
> A rental counter does not buy a brand new car every time a customer walks in. A fixed fleet sits ready in the lot and each customer borrows one for their trip. When the trip ends the car comes back and waits for the next customer. If every car is currently rented the next customer simply waits until one returns. HikariCP manages a database connection pool with that exact same fixed fleet mindset.

![A customer arriving and checking for an available car then either renting one or waiting](../images/spring-boot-microservices-a-to-z-connection-pool-configuration/1788694573295-735725386.png)

---

## 4. Core Concepts

A handful of HikariCP properties control the entire behavior of the pool.

### 4.1 maximum-pool-size

This caps the total number of connections the pool will ever open at once.

### 4.2 minimum-idle

This keeps a baseline number of idle connections ready even during quiet periods.

### 4.3 connection-timeout

This bounds how long a request waits for a free connection before giving up with an error.

### 4.4 max-lifetime And idle-timeout

These retire connections after a set age or after sitting idle too long so stale connections never linger.

### 4.5 leak-detection-threshold

This logs a warning when a connection is held far longer than expected which usually points to a forgotten close call.

---

## 5. How It Works

HikariCP manages every connection through a consistent borrow and return cycle.

1. The application requests a connection from the pool
2. HikariCP hands over an idle connection if one is available
3. If none is available and the pool has room a new connection gets opened
4. If the pool is already at maximum-pool-size the request waits up to connection-timeout
5. The application returns the connection to the pool once its work is done

---

## 6. Architecture & Components

A connection pool sits directly between an application and its database.

- HikariDataSource as the pool implementation Spring Boot wires in by default
- The underlying JDBC driver responsible for actually opening connections
- The database itself which has its own limit on total simultaneous connections
- Application code borrowing and returning connections through the DataSource

| Property | Effect | Common Pitfall |
|---|---|---|
| maximum-pool-size | Caps total connections | Set far higher than the database can actually support |
| minimum-idle | Keeps a warm baseline ready | Set equal to maximum-pool-size wasting idle connections |
| connection-timeout | Bounds the wait for a free connection | Set so high that failures surface far too slowly |

---

## 7. Setup & Configuration

HikariCP properties live directly under the datasource configuration block.

**yaml**

```yaml
spring:
  datasource:
    url: jdbc:postgresql://db:5432/orders
    username: orders_app
    password: ${DB_PASSWORD}
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      connection-timeout: 3000
      idle-timeout: 600000
      max-lifetime: 1800000
      leak-detection-threshold: 60000
```

---

## 8. Basic Implementation

Most applications never touch HikariCP directly in code and rely entirely on properties.

**java**

```java
@Configuration
public class DataSourceHealthConfig {

    @Bean
    public HikariDataSource dataSource(HikariConfig config) {
        return new HikariDataSource(config);
    }
}
```

Spring Boot autoconfigures this bean from the properties automatically in the vast majority of applications so this level of manual setup is rarely needed.

---

## 9. Advanced Concepts

Two refinements matter once a pool serves a busy production workload.

### 9.1 Sizing The Pool Correctly

A common starting formula is a small multiple of the available CPU cores rather than an arbitrarily large number. Oversized pools frequently perform worse than smaller correctly sized ones.

### 9.2 Multiple Pools Per Service

A service talking to more than one database needs a separate pool per data source each sized independently for its own workload.

---

## 10. Practical / Real-World Usage

An order service tunes its pool after noticing request timeouts under peak load.

- Metrics show connection wait time spiking during checkout hours
- The team raises maximum-pool-size modestly after confirming the database can handle it
- leak-detection-threshold flags a repository method that forgets to close a connection
- Fixing that leak resolves most of the wait time without raising the pool size any further

---

## 11. Error Handling & Troubleshooting

Pool related failures usually surface as timeouts rather than obvious errors.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests time out waiting for a connection | The pool is undersized for current load | Raise maximum-pool-size after confirming database capacity |
| The database rejects new connections entirely | Combined pool sizes across instances exceed the database limit | Lower per instance pool size or raise the database connection limit |
| Connections stay checked out far too long | A code path never closes or releases a connection | Use leak-detection-threshold to locate the offending call |

> **Note**
> 
> Leak detection is not just a debugging tool. Leave it enabled at a reasonable threshold in production since a slow leak is far easier to catch early than to diagnose after an outage.

---

## 12. Testing Performance & Security

### Testing

Run a load test that intentionally exceeds the configured pool size and confirm the timeout behavior matches expectations.

### Performance

Pool sizing directly shapes throughput under load so treat it as a tuning target rather than a value chosen once and forgotten.

### Security

Keep database credentials for the pool out of source control. Secrets handling covered later in this module addresses this directly.

---

## 13. Best Practices

- Size the pool based on actual measured load rather than a guess
- Always set connection-timeout so failures surface quickly instead of hanging
- Enable leak-detection-threshold in every environment including production
- Give each data source its own independently sized pool
- Monitor pool metrics continuously rather than only during an incident

### Key Takeaway

1. A connection pool reuses a fixed set of database connections instead of opening new ones constantly
2. HikariCP is the default pool implementation Spring Boot wires in automatically
3. maximum-pool-size and connection-timeout together shape behavior under load
4. Leak detection catches forgotten connections before they cause a real outage

