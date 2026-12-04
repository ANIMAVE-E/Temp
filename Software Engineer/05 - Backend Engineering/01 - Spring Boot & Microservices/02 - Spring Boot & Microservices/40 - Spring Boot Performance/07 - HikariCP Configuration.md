# HikariCP Configuration

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-hikaricp-configuration

*HikariCP is the default connection pool in Spring Boot and its configuration directly shapes database throughput.*

![HikariConfig properties feeding a HikariDataSource that manages pooled connections used by application queries](../images/spring-boot-microservices-a-to-z-hikaricp-configuration/1788694671695-519269407.png)

---

## 1. What is HikariCP Configuration?

HikariCP configuration is the set of properties controlling pool size timeouts and connection lifecycle behavior.

HikariCP has been Spring Boot's default connection pool since Spring Boot 2 due to its low overhead design.

The previous topic in this module introduced connection pooling in general terms.

This topic focuses specifically on the real properties available to tune HikariCP correctly.

Getting these values right often matters more than any other single database configuration decision.

> 💡 **Definition**
> 
> HikariCP configuration is the set of tunable properties controlling how HikariCP sizes manages and recycles its pool of database connections.

---

## 2. Why HikariCP Configuration Matters

Default settings work fine for small applications but rarely match the real concurrency of a busy production service.

Misconfigured pool settings show up as timeouts wasted database load or unnecessarily slow requests.

### What Correct Configuration Provides

- A pool sized to match real concurrent request volume
- Fast detection of leaked or stuck connections
- Predictable behavior when the pool is temporarily exhausted
- Protection against stale connections that a database has silently closed

---

## 3. Analogy: A Valet Stand With A Fixed Number Of Spots

A valet stand only has so many parking spots no matter how many cars show up at once.

> 💡 **Analogy**
> 
> A valet stand keeps a fixed number of parking spots reserved near the entrance. Cars that arrive get parked quickly as long as a spot is free. Once every spot fills new arrivals wait in a short line rather than being turned away outright. If a car sits abandoned too long the stand eventually reclaims that spot for a different driver. HikariCP configuration decides exactly how many spots exist how long a wait is tolerated and how quickly an abandoned connection gets reclaimed.

![Cars arriving at a valet stand and either getting parked immediately or waiting in line when every spot is full](../images/spring-boot-microservices-a-to-z-hikaricp-configuration/1788694672361-719994573.png)

---

## 4. Core Concepts

A small set of properties account for almost every meaningful HikariCP tuning decision.

### 4.1 maximum-pool-size

This sets the hard ceiling on how many connections the pool will ever open at once.

### 4.2 minimum-idle

This sets how many idle connections HikariCP tries to keep ready even during quiet periods.

### 4.3 connection-timeout

This is how long a request will wait for a connection before HikariCP gives up and throws an exception.

### 4.4 idle-timeout and max-lifetime

These control how long an idle connection stays open and the absolute maximum age of any connection before it gets recycled.

### 4.5 leak-detection-threshold

This logs a warning whenever a connection is held checked out for longer than the configured threshold which usually points to a leak.

---

## 5. How It Works

HikariCP applies these properties continuously as the pool operates.

1. At startup HikariCP opens connections up to minimum-idle
2. As demand grows the pool opens additional connections up to maximum-pool-size
3. A request waiting longer than connection-timeout receives a clear timeout exception
4. Idle connections beyond minimum-idle are closed after idle-timeout elapses
5. Every connection is retired once it reaches max-lifetime regardless of activity
6. A connection checked out longer than leak-detection-threshold logs a warning for investigation

---

## 6. Architecture & Components

HikariCP exposes its behavior almost entirely through configuration properties rather than code.

- HikariConfig holding every tunable property
- HikariDataSource the actual pool implementation used by the application
- HikariPoolMXBean exposing live pool metrics through JMX
- Micrometer integration surfacing pool metrics through Actuator

| Property | Typical Starting Value | Purpose |
|---|---|---|
| maximum-pool-size | 10 | Hard ceiling on open connections |
| minimum-idle | 5 | Ready connections during quiet periods |
| connection-timeout | 30000 | Milliseconds a request waits for a connection |
| max-lifetime | 1800000 | Milliseconds before a connection is retired |

---

## 7. Setup & Configuration

A production ready HikariCP configuration usually sets several of these properties explicitly rather than relying on defaults.

**yaml**

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/orders
    username: app_user
    password: secret
    hikari:
      pool-name: OrdersPool
      maximum-pool-size: 20
      minimum-idle: 10
      connection-timeout: 20000
      idle-timeout: 300000
      max-lifetime: 1700000
      leak-detection-threshold: 30000
```

Naming the pool with pool-name makes its metrics and log entries far easier to identify when several pools exist in the same service.

---

## 8. Basic Implementation

HikariCP can also be configured directly in code when a property file is not flexible enough.

**java**

```java
@Configuration
public class DataSourceConfig {

    @Bean
    public DataSource dataSource() {
        HikariConfig config = new HikariConfig();
        config.setJdbcUrl("jdbc:postgresql://localhost:5432/orders");
        config.setUsername("app_user");
        config.setPassword("secret");
        config.setMaximumPoolSize(20);
        config.setMinimumIdle(10);
        config.setConnectionTimeout(20000);
        return new HikariDataSource(config);
    }
}
```

This bean fully replaces Spring Boot's autoconfigured datasource with an explicitly built HikariDataSource.

---

## 9. Advanced Concepts

Two areas separate a working configuration from a well tuned one.

### 9.1 Sizing Formula

HikariCP's own guidance suggests a pool size close to twice the number of CPU cores plus the number of concurrent disk spindles as a starting point rather than a very large number.

### 9.2 Aligning With Database Limits

Every application instance opens its own pool so total connections across all instances must stay under the database's own maximum connection limit.

---

## 10. Practical / Real-World Usage

Picture a team running five instances of the same service behind a load balancer against one shared database.

- Each instance is configured with a maximum-pool-size of twenty connections
- Five instances multiplied by twenty connections could reach one hundred connections total
- The team checks the database's own maximum connection setting before finalizing pool size
- Pool size is lowered per instance so the combined total stays safely under the database limit

---

## 11. Error Handling & Troubleshooting

Most HikariCP problems trace directly back to one specific misconfigured property.

| Problem | Likely Cause | Fix |
|---|---|---|
| Connection is not available exception under load | maximum-pool-size is too small for real concurrency | Raise the pool size based on measured demand |
| Database reports too many connections | Combined pool size across all instances exceeds the database limit | Lower per instance pool size or raise the database limit |
| Leak warnings appear in logs repeatedly | Code is holding connections far longer than expected | Trace the warning back to the exact code path holding the connection |

> **Note**
> 
> Never set maximum-pool-size arbitrarily high since a huge pool can overwhelm the database rather than help it.

---

## 12. Testing Performance & Security

### Testing

Load test with realistic concurrency to find the pool size that actually matches production traffic.

### Performance

HikariCP metrics exposed through Actuator reveal wait time and active connection count directly.

### Security

Never commit real datasource credentials into a properties file checked into version control.

---

## 13. Best Practices

- Start from HikariCP's own sizing guidance rather than an arbitrary large number
- Always account for multiple application instances when sizing against a shared database
- Set leak-detection-threshold in any nontrivial application
- Name every pool with pool-name for clearer metrics and logs
- Monitor pool metrics continuously rather than only investigating during an outage

### Key Takeaway

1. HikariCP configuration controls pool size timeouts and connection lifecycle
2. maximum-pool-size and minimum-idle are the two properties with the biggest impact
3. Pool size must account for every application instance sharing the same database
4. Correct configuration here often prevents entire categories of production incidents

