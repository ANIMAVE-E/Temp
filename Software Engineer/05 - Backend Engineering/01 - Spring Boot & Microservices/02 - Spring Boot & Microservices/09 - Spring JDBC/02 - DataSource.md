# DataSource

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-datasource

*DataSource is the standard interface Spring applications use to obtain a database connection instead of calling DriverManager directly.*

![Application code asking a DataSource for a connection which is served from an underlying connection pool](../images/spring-boot-microservices-a-to-z-datasource/1787943532403-60525292.png)

---

## 1. What is DataSource?

DataSource is the standard javax.sql interface applications use to obtain a database Connection.

It replaces DriverManager as the preferred way to get a connection in any real application.

Spring Boot configures a DataSource bean automatically from properties supplied in the application configuration.

Nearly every data access tool in Spring including JdbcTemplate and JPA is built on top of this exact interface.

> 💡 **Definition**
> 
> DataSource is the standard interface a Spring application uses to request a database connection without knowing how that connection is produced.

---

## 2. Why DataSource Matters

DriverManager creates a brand new physical connection on every single call which does not scale under real traffic.

DataSource hides that detail and lets a pooled or routed implementation sit behind the same simple interface.

### What DataSource Enables

- Swapping DriverManager for a pooled connection implementation transparently
- Configuring connection details once in application properties
- Routing reads and writes to different databases behind one interface
- Testing against an embedded database without changing application code

---

## 3. Analogy: A Hotel Front Desk Handing Out Keys

Think of DataSource like a hotel front desk handing a guest a room key.

> 💡 **Analogy**
> 
> A well run front desk hands over an already prepared key from a ready set of rooms. A poorly run one builds a brand new room from scratch for every guest. DataSource is the front desk deciding which experience an application gets.

![A hotel front desk either handing over a ready key or building an entirely new room for a guest](../images/spring-boot-microservices-a-to-z-datasource/1787943534185-669570556.png)

---

## 4. Core Concepts

A DataSource bean is configured once and then injected wherever a connection is needed.

### 4.1 DriverManagerDataSource

DriverManagerDataSource is the simplest implementation and opens a fresh connection every time which makes it useful only for quick tests.

### 4.2 Pooled DataSource

A pooled implementation such as HikariCP keeps a set of already open connections ready to hand out immediately.

### 4.3 Routing DataSource

AbstractRoutingDataSource picks between multiple underlying DataSource instances at runtime based on a lookup key.

### 4.4 Embedded DataSource

An embedded database like H2 can back a DataSource entirely in memory which is common in automated tests.

| Implementation | Typical Use |
|---|---|
| DriverManagerDataSource | Quick tests with no pooling |
| HikariDataSource | Production applications needing pooled connections |
| AbstractRoutingDataSource | Applications reading from one database and writing to another |
| Embedded H2 DataSource | Automated tests that need no external database |

![A DataSource bean built from a JDBC URL credentials and pool size settings producing a connection](../images/spring-boot-microservices-a-to-z-datasource/1787943535098-219398333.png)

---

## 5. How It Works

Application code never calls DriverManager directly once a DataSource bean exists.

It simply calls getConnection on the injected DataSource and lets the implementation decide how that connection is produced.

1. A repository or template calls getConnection on the injected DataSource
2. A pooled implementation checks whether a free connection is already available
3. It either reuses an idle pooled connection or opens a new physical one
4. The connection is returned to the caller ready to run a query

![A repository call asking a DataSource for a connection which is reused from the pool or newly opened](../images/spring-boot-microservices-a-to-z-datasource/1787943536174-541942489.png)

---

## 6. Architecture & Components

A small set of pieces work together behind the single DataSource interface.

Application code depends only on that interface and never on any specific implementation directly.

- The DataSource interface exposing a single getConnection method
- A concrete implementation such as HikariDataSource doing the real work
- Spring Boot's autoconfiguration wiring that implementation from properties
- The underlying JDBC driver the implementation ultimately relies on

---

## 7. Setup & Configuration

Spring Boot builds a DataSource bean automatically once connection properties are supplied.

**properties**

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/mydb
spring.datasource.username=app_user
spring.datasource.password=secret
```

No manual bean definition is required for the common case since Spring Boot's autoconfiguration handles it.

---

## 8. Basic Implementation

Injecting the autoconfigured DataSource directly into a component.

**java**

```java
@Repository
public class ProductJdbcRepository { private final DataSource dataSource; public ProductJdbcRepository(DataSource dataSource) { this.dataSource = dataSource; } public Product findById(Long id) throws SQLException { try (Connection connection = dataSource.getConnection()) { return runQuery(connection, id); } }
}
```

Defining a custom DataSource bean explicitly instead of relying on autoconfiguration.

**java**

```java
@Configuration
public class DataSourceConfig { @Bean public DataSource dataSource() { HikariDataSource dataSource = new HikariDataSource(); dataSource.setJdbcUrl("jdbc:postgresql://localhost:5432/mydb"); dataSource.setUsername("app_user"); dataSource.setPassword("secret"); return dataSource; }
}
```

---

## 9. Advanced Concepts

A single application can define more than one DataSource bean when it needs to talk to more than one database.

Read and write traffic can also be routed between a primary database and a replica behind one logical DataSource.

### 9.1 Multiple DataSources

Each additional DataSource bean must be qualified explicitly since Spring cannot guess which one a given component should use.

### 9.2 Read Write Routing

AbstractRoutingDataSource can check the current transaction's read only flag and route accordingly between a primary and a replica.

![A routing data source choosing between a primary data source and a replica data source based on read or write](../images/spring-boot-microservices-a-to-z-datasource/1787943536914-6132448.png)

---

## 10. Practical / Real-World Usage

DataSource configuration is one of the first things set up in nearly every Spring Boot project.

- A single pooled DataSource backing the entire application in the common case
- Multiple DataSource beans in services that span two separate databases
- An embedded DataSource swapped in automatically for integration tests

![Spring Boot startup reading properties and building a HikariCP pool into a ready DataSource bean](../images/spring-boot-microservices-a-to-z-datasource/1787943537564-890264441.png)

---

## 11. Error Handling & Troubleshooting

DataSource problems usually surface right at application startup or under the first real burst of traffic.

| Problem | Likely Cause | Fix |
|---|---|---|
| Application fails to start with a connection error | The configured JDBC URL username or password is wrong | Verify the datasource properties against the actual database |
| Connection timeouts appear only under load | The pool size is too small for the real concurrent traffic | Increase the pool size after measuring actual concurrency needs |
| Wrong DataSource injected into a component | Two DataSource beans exist with no qualifier to disambiguate them | Add an explicit Qualifier naming the intended bean |
| Tests unexpectedly hit the real database | No embedded or test specific DataSource profile is active | Configure a separate DataSource profile for the test environment |

> **Note**
> 
> Always size a connection pool against measured concurrency rather than guessing a large number upfront.

---

## 12. Testing Performance & Security

### Testing

Swap in an embedded DataSource for integration tests so they never depend on a real external database being available.

### Performance

A correctly pooled DataSource is the single biggest factor in how quickly a Spring application can serve concurrent database requests.

### Security

Keep DataSource credentials out of source control and load them from environment variables or a secrets manager instead.

---

## 13. Best Practices

- Always inject DataSource rather than calling DriverManager directly
- Let Spring Boot autoconfigure the DataSource whenever the default setup fits
- Size the connection pool from real measured concurrency rather than a guess
- Qualify explicitly whenever more than one DataSource bean exists
- Keep credentials in environment configuration rather than in code

### Key Takeaway

1. DataSource is the standard interface applications use to obtain a connection
2. It hides pooling routing and embedded database details behind one method
3. Spring Boot autoconfigures a pooled DataSource from application properties
4. Nearly every Spring data access tool is ultimately built on top of it

