# Connection Pooling

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-connection-pooling-m40

*Connection pooling keeps a set of database connections open and ready instead of opening a fresh one for every query.*

![A request needing the database borrowing a reused connection from the pool so the query can execute](../images/spring-boot-microservices-a-to-z-connection-pooling-m40/1788694670529-12932183.png)

---

## 1. What is Connection Pooling?

Connection pooling maintains a fixed set of open database connections that requests borrow and give back.

Opening a raw database connection involves a network handshake authentication and session setup.

Doing that for every single query would be far too slow for any real application.

The previous topic in this module described database performance in general terms.

Connection pooling is the very first concrete technique most teams reach for this problem.

> 💡 **Definition**
> 
> Connection pooling is a technique that keeps a set of database connections open and reuses them across many requests instead of creating a new connection each time.

---

## 2. Why Connection Pooling Matters

Creating and tearing down a database connection is one of the most expensive things an application can do repeatedly.

A pool removes that cost from the hot path entirely for almost every request.

### What Connection Pooling Provides

- Dramatically lower per query connection overhead
- A bounded ceiling on how many connections the database has to serve at once
- Faster response times since a connection is usually available immediately
- A single place to tune timeouts and connection health checks

---

## 3. Analogy: A Car Rental Counter With A Ready Fleet

A rental counter with cars already fueled and parked out front beats one that orders a fresh car for every customer.

> 💡 **Analogy**
> 
> A car rental agency keeps a fleet of vehicles parked and ready near the counter. A customer walks up gets handed a key to an available car and drives off within minutes. When the car comes back it gets a quick check and goes right back into the ready fleet for the next customer. A connection pool works exactly the same way for a database. A request borrows an already open connection uses it briefly and returns it to the pool for the very next request to reuse.

![A customer arriving and borrowing a car from the ready fleet before returning it for the next customer](../images/spring-boot-microservices-a-to-z-connection-pooling-m40/1788694671096-30580332.png)

---

## 4. Core Concepts

A pool is built around a small number of core ideas.

### 4.1 Pool Size

A minimum and maximum number of connections defines how large the ready fleet actually is.

### 4.2 Borrowing and Returning

Application code borrows a connection performs its work and returns it rather than closing it permanently.

### 4.3 Idle and Lifetime Limits

Connections that sit idle too long or live too long get recycled to avoid stale or broken sessions.

### 4.4 Wait Timeout

A request that cannot get a connection within a configured timeout fails fast instead of hanging forever.

---

## 5. How It Works

A pooled connection moves through a predictable cycle on every request.

1. The application asks the pool for a connection
2. The pool hands back an already open idle connection if one is available
3. If none are idle and the pool has room a new connection is opened
4. If the pool is already at its maximum size the request waits up to a timeout
5. The application uses the connection to run its query or transaction
6. The connection is returned to the pool instead of being closed

---

## 6. Architecture & Components

A handful of pieces work together inside every connection pool implementation.

- The pool itself tracking open idle and in use connections
- The JDBC driver that actually opens the underlying network connection
- A configuration layer controlling size and timeout behavior
- Health check logic that validates a connection before handing it out

| Without Pooling | With Pooling |
|---|---|
| A new connection opens per query | A connection is reused across many queries |
| High latency from repeated handshakes | Low latency from an already open connection |
| Database can be overwhelmed by connection churn | Database sees a stable bounded number of connections |

---

## 7. Setup & Configuration

Spring Boot uses HikariCP as its default connection pool starting from Spring Boot 2.

**yaml**

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/orders
    username: app_user
    password: secret
    hikari:
      maximum-pool-size: 10
      minimum-idle: 5
```

The next topic in this module goes much deeper into every one of HikariCP's tuning properties.

---

## 8. Basic Implementation

Most application code never touches the pool directly since Spring manages it through the DataSource.

**java**

```java
@Repository
public class OrderJdbcRepository {

    private final DataSource dataSource;

    public OrderJdbcRepository(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    public int countOpenOrders() throws SQLException {
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "select count(*) from orders where status = ?")) {
            statement.setString(1, "OPEN");
            try (ResultSet resultSet = statement.executeQuery()) {
                resultSet.next();
                return resultSet.getInt(1);
            }
        }
    }
}
```

The try with resources block ensures the connection is returned to the pool the moment the method finishes.

---

## 9. Advanced Concepts

Two areas deserve attention once a pool moves from default settings into real production tuning.

### 9.1 Sizing The Pool Correctly

A pool that is too small causes requests to wait. A pool that is too large can overwhelm the database with more concurrent work than it can actually handle.

### 9.2 Leaked Connections

Code that borrows a connection but never returns it slowly drains the pool until requests start timing out.

---

## 10. Practical / Real-World Usage

Picture a service that starts throwing connection timeout errors only during its busiest hour of the day.

- Metrics show the pool sitting at its maximum size during the busy window
- Thread dumps show many requests waiting to borrow a connection
- The team checks whether any code path forgets to close a connection
- After confirming no leak exists the team raises the pool size to match real concurrent demand

---

## 11. Error Handling & Troubleshooting

Connection pool problems tend to produce very specific and recognizable symptoms.

| Problem | Likely Cause | Fix |
|---|---|---|
| Connection timeout exceptions under load | The pool is too small for real concurrent demand | Increase maximum pool size to match measured concurrency |
| Pool slowly drains over time | Code is not closing connections properly | Use try with resources or ensure every borrowed connection is returned |
| Database refuses new connections | The pool maximum exceeds what the database allows | Align pool size with the database's own connection limit |

> **Note**
> 
> A connection leak often hides for weeks and only shows up once traffic finally exhausts the entire pool.

---

## 12. Testing Performance & Security

### Testing

Integration tests against a real or containerized database confirm pooled connections behave correctly under concurrent use.

### Performance

Correct pool sizing is often the single biggest database related performance lever available to a team.

### Security

Store datasource credentials outside source control using environment variables or a secrets manager.

---

## 13. Best Practices

- Always close or return connections through try with resources
- Size the pool based on measured concurrency rather than a guess
- Set a reasonable connection timeout so failures surface quickly
- Monitor pool usage metrics continuously rather than only during an incident
- Keep pool maximum size well within what the database itself can support

### Key Takeaway

1. Connection pooling avoids the heavy cost of opening a fresh connection per query
2. A pool borrows and returns connections instead of closing and reopening them
3. Correct sizing balances request wait time against database load
4. The next topic in this module covers HikariCP configuration in full detail

