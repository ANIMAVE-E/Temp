# HikariCP

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-hikaricp

*HikariCP is the lightweight high performance connection pool Spring Boot wires up automatically as its default DataSource implementation.*

![An application reaching a HikariDataSource whose pool hands out pooled connections backed by the database](../images/spring-boot-microservices-a-to-z-hikaricp/1787943700855-464202469.png)

---

## 1. What is HikariCP?

HikariCP is a JDBC connection pool implementation built specifically for speed and low overhead.

It has shipped as the default pooling implementation inside Spring Boot since Spring Boot 2.

Adding the standard Spring Data JPA or JDBC starter pulls HikariCP onto the classpath automatically.

No other pool needs to be chosen explicitly unless a project has a specific reason to switch away from it.

> 💡 **Definition**
> 
> HikariCP is a fast lightweight JDBC connection pool that Spring Boot uses as its default pooled DataSource implementation.

---

## 2. Why HikariCP Matters

The connection pool sits directly on the hot path of every single database call an application makes.

Even small amounts of overhead there multiply quickly once real concurrent traffic arrives.

### What HikariCP Optimizes

- The speed of borrowing and returning a connection under concurrency
- Memory footprint compared to older pooling implementations
- Detection of leaked connections that are never returned
- Safe automatic retirement of connections before they go stale

---

## 3. Analogy: A Formula One Pit Crew

Think of HikariCP like a Formula One pit crew servicing a car during a race.

> 💡 **Analogy**
> 
> A well drilled pit crew swaps tires in seconds with zero wasted motion. A slow fumbling crew costs the driver precious time even though the end result looks the same. HikariCP is engineered to behave like that fast pit crew on every single connection borrow.

![A pit crew either performing a fast tire swap or a slow fumbling one before the car gets back on track](../images/spring-boot-microservices-a-to-z-hikaricp/1787943702550-661456224.png)

---

## 4. Core Concepts

A small set of HikariConfig properties cover nearly every tuning decision teams need to make.

### 4.1 maximumPoolSize

maximumPoolSize caps the total number of connections HikariCP will ever open at the same time.

### 4.2 minimumIdle

minimumIdle keeps a baseline number of connections ready even during quiet periods.

### 4.3 maxLifetime

maxLifetime forces a connection to be retired and replaced after it has lived for a configured duration.

### 4.4 leakDetectionThreshold

leakDetectionThreshold logs a warning whenever a borrowed connection is held far longer than expected.

| Property | Default | Purpose |
|---|---|---|
| maximumPoolSize | 10 | Caps total open connections |
| minimumIdle | Same as maximumPoolSize | Keeps a baseline of ready connections |
| connectionTimeout | 30000 milliseconds | Bounds how long a caller waits for a connection |
| maxLifetime | 1800000 milliseconds | Retires connections before they go stale |

![A HikariConfig producing pool behavior from maximumPoolSize minimumIdle maxLifetime and leak detection settings](../images/spring-boot-microservices-a-to-z-hikaricp/1787943703247-763290538.png)

---

## 5. How It Works

HikariCP stores its pooled connections in a data structure called a ConcurrentBag built specifically to avoid lock contention.

That design is a large part of why it consistently outperforms older pool implementations under heavy concurrency.

1. A caller invokes getConnection on the HikariDataSource
2. The ConcurrentBag looks for an already idle pooled connection first
3. It hands that connection back immediately with minimal locking
4. The connection is returned to the bag once the caller closes it

![A getConnection call served through a lock free borrow from the ConcurrentBag down to the database](../images/spring-boot-microservices-a-to-z-hikaricp/1787943704081-14247109.png)

---

## 6. Architecture & Components

HikariCP is intentionally small with very few moving parts compared to older pooling libraries.

That small surface area is itself a deliberate performance and reliability decision.

- HikariConfig holding every tunable pool setting
- HikariDataSource exposing the standard DataSource interface to callers
- HikariPool managing the actual set of open connections internally
- The housekeeper thread retiring idle and expired connections in the background

---

## 7. Setup & Configuration

No dependency needs to be added manually since the Spring Data JPA starter already pulls HikariCP in transitively.

**properties**

```properties
spring.datasource.hikari.pool-name=OrderServicePool
spring.datasource.hikari.maximum-pool-size=20
spring.datasource.hikari.max-lifetime=1700000
```

Every property is prefixed with spring.datasource.hikari and maps directly onto a HikariConfig field.

---

## 8. Basic Implementation

The default autoconfigured pool needs nothing beyond a few properties.

**properties**

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/mydb
spring.datasource.username=app_user
spring.datasource.password=secret
spring.datasource.hikari.maximum-pool-size=15
```

A HikariDataSource built explicitly for a service that needs custom tuning.

**java**

```java
@Bean
public DataSource dataSource() { HikariConfig config = new HikariConfig(); config.setJdbcUrl("jdbc:postgresql://localhost:5432/mydb"); config.setUsername("app_user"); config.setPassword("secret"); config.setMaximumPoolSize(15); config.setLeakDetectionThreshold(60000); return new HikariDataSource(config);
}
```

---

## 9. Advanced Concepts

Databases and network infrastructure often silently close connections that sit idle past their own internal timeout.

HikariCP's maxLifetime setting exists to retire connections before that silent closure happens on the database side.

### 9.1 Coordinating maxLifetime With Database Timeouts

maxLifetime should always be set a little shorter than any timeout enforced by the database or the network path between them.

![A connection retired early by HikariCP staying healthy compared to one killed by a database idle timeout going stale](../images/spring-boot-microservices-a-to-z-hikaricp/1787943704948-278897587.png)

### 9.2 Connection Validation

HikariCP relies on the JDBC4 isValid check by default rather than a separate manual validation query for compliant drivers.

---

## 10. Practical / Real-World Usage

Most Spring Boot applications use HikariCP without ever having to think about it explicitly.

- Every default Spring Boot application relying on it as the built in pool
- High throughput services tuning pool size and lifetime for real production load
- Multi datasource applications configuring a separate HikariDataSource per database

![Spring Boot detecting HikariCP on the classpath and autoconfiguring it as the default pooled DataSource bean](../images/spring-boot-microservices-a-to-z-hikaricp/1787943705614-666395537.png)

---

## 11. Error Handling & Troubleshooting

Most HikariCP issues in practice trace back to sizing or lifetime settings rather than the library itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| Connection is not available exception under load | The pool is too small for real concurrent demand | Increase maximumPoolSize after measuring actual concurrency |
| Stale connection errors appearing intermittently | maxLifetime is longer than the database or network idle timeout | Set maxLifetime shorter than the database's own timeout |
| Leak detection warnings appearing in logs | A borrowed connection is being held far longer than expected | Trace the code path and ensure the connection is always closed |
| Startup hangs waiting on the pool | The database is unreachable and initializationFailTimeout is set high | Verify database connectivity or lower the initialization timeout |

> **Note**
> 
> Always set maxLifetime shorter than any timeout enforced by the database firewall or load balancer sitting between the application and the database.

---

## 12. Testing Performance & Security

### Testing

Load test with production like concurrency to validate that the configured pool size holds up under real traffic.

### Performance

HikariCP's lock free design gives it consistently lower latency than older pools especially under high concurrency.

### Security

Keep the datasource username and password out of source control the same way any other pooled DataSource credential should be handled.

---

## 13. Best Practices

- Leave HikariCP as the default pool unless there is a specific reason to switch
- Size maximumPoolSize from measured concurrency rather than a guess
- Set maxLifetime shorter than any database or network imposed timeout
- Enable leakDetectionThreshold in non production environments to catch leaks early
- Give each pool a descriptive poolName to make metrics and logs easier to read

### Key Takeaway

1. HikariCP is Spring Boot's default fast and lightweight connection pool
2. Its ConcurrentBag design minimizes lock contention under concurrency
3. maxLifetime and leak detection settings keep the pool healthy over time
4. Correct sizing against real traffic matters far more than any exotic tuning

