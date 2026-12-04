# JDBC Fundamentals

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-jdbc-fundamentals

*JDBC is the standard Java API used to connect to a relational database and run SQL statements against it.*

![A Java application going through DriverManager and a driver to reach a database and read back a result set](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943455616-499158512.png)

---

## 1. What is JDBC Fundamentals?

JDBC is the standard Java API used to connect to a relational database and run SQL statements against it.

It ships as part of the Java standard library and is implemented separately by each database vendor through a driver.

Every higher level Spring data access tool including JdbcTemplate and JPA is ultimately built directly on top of JDBC.

Understanding raw JDBC makes it far easier to reason about what those higher level tools are doing underneath.

> 💡 **Definition**
> 
> JDBC is the standard Java API that defines how an application opens a database connection and executes SQL against it.

---

## 2. Why JDBC Fundamentals Matters

Every database interaction in a Spring application eventually funnels down through this exact same low level API.

Knowing what JDBC does underneath makes debugging connection and query problems far easier.

### What JDBC Provides

- A driver based mechanism for connecting to a specific database
- Statement and PreparedStatement objects for running SQL
- A ResultSet for reading rows returned by a query
- A checked SQLException hierarchy for reporting database errors

---

## 3. Analogy: A Landline Call Dialed Directly To The Database

Think of raw JDBC like manually dialing a landline number to reach the database instead of tapping one button on a phone app.

> 💡 **Analogy**
> 
> Dialing manually means handling every digit and every busy signal yourself. A phone app remembers the number and handles retries automatically. JdbcTemplate plays that same app role on top of raw JDBC.

![A caller either dialing each digit manually or tapping one button and reaching the same connected call](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943456750-226043289.png)

---

## 4. Core Concepts

A handful of core interfaces make up the entire JDBC API surface.

### 4.1 DriverManager And Driver

DriverManager locates and loads the correct Driver implementation based on the JDBC URL supplied.

### 4.2 Connection

Connection represents one open session with the database and is the starting point for every statement executed.

### 4.3 Statement And PreparedStatement

PreparedStatement precompiles its SQL once and binds parameters safely which also protects against SQL injection.

### 4.4 ResultSet

ResultSet is the cursor a query returns letting the caller step through each row one at a time.

| Interface | Responsibility |
|---|---|
| Connection | Represents one open session with the database |
| Statement | Executes a fixed SQL string with no parameters |
| PreparedStatement | Executes precompiled SQL with bound parameters |
| ResultSet | Provides row by row access to a query's results |

![DriverManager producing a connection that creates a prepared statement running against a database and returning row data](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943457516-848969534.png)

---

## 5. How It Works

A raw JDBC call walks through the exact same handful of steps every single time.

Spring's own data access tools automate this sequence instead of leaving it to the developer.

1. DriverManager opens a Connection using a JDBC URL and credentials
2. The Connection creates a PreparedStatement carrying the SQL to run
3. Parameters are bound and the statement is executed against the database
4. The resulting ResultSet is read and every resource is closed afterward

![A connection opened then a prepared statement created bound executed and its resources closed](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943458183-418809479.png)

---

## 6. Architecture & Components

JDBC defines interfaces only. Each database vendor supplies its own driver implementing them.

That driver is the piece that translates JDBC calls into the wire protocol a specific database understands.

- The JDBC driver jar supplied by the database vendor
- The DriverManager or a DataSource used to obtain a Connection
- The Statement family used to send SQL to the database
- The ResultSet used to read back whatever the query returned

---

## 7. Setup & Configuration

A JDBC driver dependency and a JDBC URL are the two things every raw JDBC setup needs.

**xml**

```xml
<dependency> <groupId>org.postgresql</groupId> <artifactId>postgresql</artifactId>
</dependency>
```

The JDBC URL identifies the database engine host port and database name in one string.

---

## 8. Basic Implementation

A raw JDBC query written without any Spring abstraction at all.

**java**

```java
try (Connection connection = DriverManager.getConnection(url, username, password); PreparedStatement statement = connection.prepareStatement("SELECT id, name FROM product WHERE id =?")) { statement.setLong(1, productId); try (ResultSet resultSet = statement.executeQuery()) { if (resultSet.next()) { return new Product(resultSet.getLong("id"), resultSet.getString("name")); } }
}
```

Try with resources closes the connection statement and result set automatically even when an exception is thrown.

**java**

```java
Connection connection = null;
try { connection = DriverManager.getConnection(url, username, password);
} catch (SQLException e) { throw new RuntimeException(e);
} finally { if (connection!= null) { try { connection.close(); } catch (SQLException ignored) { } }
}
```

---

## 9. Advanced Concepts

Opening a brand new Connection for every single query is far too slow for a real application under load.

Connection pooling exists specifically to reuse a small set of already open connections instead of creating one per call.

### 9.1 Checked Exception Handling

SQLException is a checked exception so every JDBC call must either handle it directly or declare it on the enclosing method.

![A JDBC call inside a try block either executing successfully or throwing an SQLException that is caught or declared](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943458883-964117201.png)

### 9.2 Where JDBC Sits In Spring

Spring's JdbcTemplate and JPA providers both ultimately open a Connection and run statements through this exact same API underneath.

---

## 10. Practical / Real-World Usage

Raw JDBC rarely gets written by hand in a modern Spring codebase but it still underlies nearly every data access path.

- Legacy codebases still maintaining hand written JDBC data access code
- Custom batch jobs that need direct low level control over a connection
- Understanding stack traces that surface raw SQLException details

![A batch job using direct JDBC access to insert records and read a legacy table](../images/spring-boot-microservices-a-to-z-jdbc-fundamentals/1787943459601-470888125.png)

---

## 11. Error Handling & Troubleshooting

Most raw JDBC problems come from resource leaks or from driver and URL mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| Connection refused error on startup | The JDBC URL host or port does not match the running database | Verify the host port and database name in the JDBC URL |
| Too many open connections error under load | Connections opened per query were never pooled or closed | Introduce a connection pool instead of opening one per call |
| ClassNotFoundException for the driver | The JDBC driver dependency is missing from the classpath | Add the correct driver dependency for the target database |
| Resource leak warnings in logs | Connection or ResultSet objects were not closed on every path | Use try with resources to guarantee closing on every path |

> **Note**
> 
> Always open JDBC resources inside a try with resources block. A single missed close on an error path leaks a connection permanently.

---

## 12. Testing Performance & Security

### Testing

Test raw JDBC code against a real or embedded test database rather than mocking the Connection and ResultSet objects directly.

### Performance

Opening a new physical connection per query is one of the most expensive things a data access layer can do.

### Security

PreparedStatement parameter binding is the standard defense against SQL injection and should always replace string concatenated SQL.

---

## 13. Best Practices

- Always use PreparedStatement instead of building SQL strings by hand
- Always close connections statements and result sets with try with resources
- Never open a new connection per query in a real application
- Let a higher level tool like JdbcTemplate handle this boilerplate directly
- Read the SQLException message and vendor code before assuming the cause

### Key Takeaway

1. JDBC is the standard low level API every Java database interaction ultimately runs through
2. Connection Statement PreparedStatement and ResultSet form its core interfaces
3. Raw JDBC requires careful manual resource management on every code path
4. Spring's higher level data access tools are built directly on top of this same API

