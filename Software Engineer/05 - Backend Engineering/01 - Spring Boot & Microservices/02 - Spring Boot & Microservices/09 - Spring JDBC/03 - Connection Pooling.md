# Connection Pooling

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-connection-pooling

*Connection pooling keeps a set of already open database connections ready to reuse instead of opening a new one for every request.*

![Two concurrent requests borrowing idle connections from a shared connection pool backed by the database](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943612074-365898100.png)

---

## 1. What is Connection Pooling?

Connection pooling is the practice of keeping a set of already open database connections ready to hand out on demand.

A request borrows a connection from that ready set instead of paying the cost of opening a brand new one.

Once the request finishes the connection is returned to the pool rather than being closed.

Every production grade DataSource implementation used in Spring applications is a pooled implementation.

> 💡 **Definition**
> 
> Connection pooling is the technique of reusing a small set of already open database connections instead of opening and closing one per request.

---

## 2. Why Connection Pooling Matters

Opening a physical database connection involves a network handshake and authentication that takes real measurable time.

Paying that cost on every single query would collapse throughput the moment real concurrent traffic arrives.

### What Pooling Solves

- The repeated cost of opening and closing a physical connection per request
- Unbounded connection growth overwhelming the database under load
- Wasted idle connections sitting open when traffic is low
- Slow response times caused by connection setup on the hot path

---

## 3. Analogy: A Restaurant Table Rack

Think of connection pooling like a restaurant keeping a rack of already set tables ready near the entrance.

> 💡 **Analogy**
> 
> A diner seated at an already set table gets served immediately. A diner forced to wait while staff builds a brand new table waits far longer for no good reason. Connection pooling keeps that rack of ready tables stocked at all times.

![A diner seated at an already set table from the rack instead of waiting for staff to build a new one](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943613382-813052221.png)

---

## 4. Core Concepts

A handful of tunable settings define exactly how a connection pool behaves under load.

### 4.1 Pool Size

Maximum pool size caps how many physical connections the pool will ever open at once.

### 4.2 Minimum Idle

Minimum idle keeps a baseline number of connections ready even when traffic momentarily drops to zero.

### 4.3 Connection Timeout

Connection timeout controls how long a request waits for a free connection before it fails outright.

### 4.4 Idle And Max Lifetime

Idle and max lifetime settings retire connections that have sat unused too long or lived too long overall.

| Setting | Purpose |
|---|---|
| maximumPoolSize | Caps the total number of open connections |
| minimumIdle | Keeps a baseline of ready connections available |
| connectionTimeout | Bounds how long a caller waits for a free connection |
| maxLifetime | Forces old connections to be retired and replaced |

![A connection pool shaped by minimum idle maximum pool size and connection timeout settings](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943614766-2941674.png)

---

## 5. How It Works

Every call to the database follows the exact same borrow use and return cycle once pooling is in place.

That cycle is what delivers the performance benefit pooling is known for.

1. A repository or template borrows a connection from the pool
2. The connection runs whatever query or statement the caller needs
3. The connection is returned to the pool rather than being physically closed
4. The pool marks that connection idle and ready for the next caller

![A repository call borrowing a connection running a query then returning it to the pool for reuse](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943615566-85545155.png)

---

## 6. Architecture & Components

A pooled DataSource sits between application code and the physical database connections themselves.

It manages that entire lifecycle without any of that detail leaking into calling code.

- The pooled DataSource implementation such as HikariDataSource
- The internal set of physical connections it currently owns
- The wait queue holding requests when every connection is busy
- The background eviction logic retiring old or idle connections

---

## 7. Setup & Configuration

Spring Boot wires up a pooled DataSource automatically once connection properties are supplied.

**properties**

```properties
spring.datasource.hikari.maximum-pool-size=20
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.connection-timeout=30000
```

These properties tune the pool without requiring a single line of custom configuration code.

---

## 8. Basic Implementation

A repository that simply borrows a pooled connection through the standard DataSource interface.

**java**

```java
@Repository
public class OrderJdbcRepository { private final DataSource dataSource; public OrderJdbcRepository(DataSource dataSource) { this.dataSource = dataSource; } public int countOrders() throws SQLException { try (Connection connection = dataSource.getConnection(); Statement statement = connection.createStatement(); ResultSet resultSet = statement.executeQuery("SELECT COUNT(*) FROM orders")) { resultSet.next(); return resultSet.getInt(1); } }
}
```

A HikariCP pool built explicitly with custom sizing for a specific service.

**java**

```java
@Bean
public DataSource dataSource() { HikariConfig config = new HikariConfig(); config.setJdbcUrl("jdbc:postgresql://localhost:5432/mydb"); config.setMaximumPoolSize(20); config.setMinimumIdle(5); return new HikariDataSource(config);
}
```

---

## 9. Advanced Concepts

A leaked connection that never gets returned slowly shrinks the effective size of the pool over time.

Enough leaks eventually exhaust the pool entirely and every new request starts timing out waiting for a free connection.

### 9.1 Connection Leaks

Most modern pools including HikariCP log a leak warning once a borrowed connection is held far longer than expected.

![A pool that leaks connections slowly shrinking toward exhaustion compared to one that returns connections promptly](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943616583-396062546.png)

### 9.2 Sizing The Pool

A pool sized far larger than the database itself can serve just moves the bottleneck rather than removing it.

---

## 10. Practical / Real-World Usage

Connection pooling underpins essentially every Spring application that talks to a relational database in production.

- A shared pool serving every concurrent request in a typical microservice
- Separate pools sized independently for services with very different traffic patterns
- Pool metrics feeding directly into dashboards used for capacity planning

![Concurrent requests sharing one connection pool that serves database traffic for an order service](../images/spring-boot-microservices-a-to-z-connection-pooling/1787943617353-252187990.png)

---

## 11. Error Handling & Troubleshooting

Pool related failures almost always show up as timeouts rather than as an obvious configuration error.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests time out waiting for a connection under load | The pool's maximum size is too small for real concurrency | Increase maximumPoolSize after measuring actual load |
| Pool slowly exhausts itself over time | Connections are being borrowed but never returned | Fix the leak and always release connections with try with resources |
| Startup fails waiting on the pool | The configured database is unreachable at startup | Verify the database is running and reachable at the configured URL |
| High latency despite a large pool size | The database itself cannot serve that many concurrent connections | Right size the pool against what the database can handle |

> **Note**
> 
> A larger pool is not automatically a faster pool. Size it against what the database can serve rather than against traffic alone.

---

## 12. Testing Performance & Security

### Testing

Load test with realistic concurrency to confirm the pool size matches production traffic patterns.

### Performance

A well tuned pool is often the single biggest lever available for improving database facing throughput.

### Security

Pooled connections should always be returned promptly so a compromised or stuck request cannot starve every other caller.

---

## 13. Best Practices

- Always use a pooled DataSource in any real deployment
- Size the pool from measured concurrency rather than an arbitrary guess
- Always release borrowed connections with try with resources
- Monitor pool metrics like active and idle connection counts
- Set a sensible connection timeout so failures surface quickly rather than hanging

### Key Takeaway

1. Connection pooling reuses a fixed set of open connections instead of opening one per request
2. Pool size minimum idle and timeout settings shape its behavior under load
3. Leaked connections that are never returned eventually exhaust the pool
4. Correct pool sizing is one of the highest impact performance decisions available

