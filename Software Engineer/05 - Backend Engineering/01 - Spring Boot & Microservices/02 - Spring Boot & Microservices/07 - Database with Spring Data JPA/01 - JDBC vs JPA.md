# JDBC vs JPA

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-jdbc-vs-jpa

*JDBC and JPA are both ways to talk to a database from Java. JDBC works at the raw SQL level while JPA lets you work with objects instead.*

![JDBC using manual SQL and JPA using object mapping both talking to the database](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258435902-524033915.png)

---

## 1. What is JDBC vs JPA?

JDBC is the low level Java API for connecting to a database executing SQL statements directly and manually mapping result sets into Java objects.

JPA is a higher level specification letting you define Java classes as entities and interact with the database through those objects while an implementation generates the actual SQL for you.

JPA is not a replacement for JDBC. It is built on top of it. Every JPA operation eventually becomes a JDBC call underneath.

> 💡 **Definition**
> 
> JDBC is the low level API for raw SQL access while JPA is a higher level specification for working with the database through Java objects.

---

## 2. Why the JDBC vs JPA Distinction Matters

Choosing between them affects how much boilerplate you write how much control you retain and how quickly you can build typical CRUD functionality.

### What understanding both gives you

- The ability to choose the right tool for a given situation
- A clear mental model of what JPA is doing underneath
- Confidence dropping to JDBC when full control is needed
- Faster development for typical CRUD heavy application code
- Better debugging since JPA generated SQL is not magic

---

## 3. Analogy: Driving a Car

Think of JDBC like driving a manual transmission car. You control every gear shift yourself. JPA is like driving an automatic where the transmission handles the details.

> 💡 **Analogy**
> 
> Both cars reach the same destination. One just requires more direct control over every step along the way.

![Driving a car manual transmission JDBC and automatic transmission JPA](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258436500-620343412.png)

---

## 4. Core Concepts

A few facts define exactly how JDBC and JPA relate to each other.

- JDBC means writing raw SQL and manually mapping results
- JPA means defining entities and letting SQL be generated automatically
- JPA is built directly on top of JDBC underneath
- Hibernate is the most common JPA implementation in Spring Boot

![Raw SQL and manual mapping versus entities with auto generated SQL built on JDBC](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258436835-386574325.png)

---

## 5. How It Works

When you call a JPA method Hibernate or another provider translates that call into the equivalent SQL statement for your database.

That generated SQL is then executed through JDBC exactly the same way a hand written JDBC statement would be executed.

![JPA method called Hibernate translates to SQL JDBC executes against the database](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258436915-567882350.png)

---

## 6. Architecture & Components

JDBC sits at the bottom of the stack with JPA and its implementation layered directly on top of it.

- JDBC driver providing the actual database connection
- JDBC API for executing statements and reading results
- JPA specification defining the entity based programming model
- Hibernate or another provider implementing that specification

---

## 7. Setup & Configuration

Spring Data JPA brings in Hibernate and the JDBC driver together through one starter dependency.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

The same query expressed with raw JDBC versus a JPA repository method.

**java**

```java
// JDBC
String sql = "SELECT * FROM users WHERE id =?";
PreparedStatement stmt = connection.prepareStatement(sql);
stmt.setLong(1, id);
ResultSet rs = stmt.executeQuery(); // JPA
public interface UserRepository extends JpaRepository<User, Long> {
}
User user = userRepository.findById(id).orElseThrow();
```

---

## 9. Advanced Concepts

JPA does not lock you out of JDBC. Native queries and JdbcTemplate remain available for cases where generated SQL is not efficient enough or the query is too complex to express cleanly through entities.

Many real applications use JPA for the majority of straightforward CRUD work while reaching for raw SQL through JdbcTemplate for a handful of complex reporting queries.

![JPA by default with the option to drop to native SQL when needed](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258436999-692439230.png)

---

## 10. Practical / Real-World Usage

A typical application uses JPA repositories for everyday CRUD operations while writing a complex multi table reporting query directly in native SQL for performance.

![CRUD operations through JPA repositories and a complex report query using native SQL](../images/spring-boot-microservices-a-to-z-jdbc-vs-jpa/1787258437074-390248688.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Generated SQL is inefficient | JPA relationship mapping causing an unexpected extra query | Inspect the generated SQL and adjust fetch strategy or write a native query |
| Confusion about what JPA is doing | No visibility into the actual SQL being executed | Enable SQL logging to see exactly what Hibernate generates |
| Complex query hard to express through JPA | Query involves logic beyond what entity mapping expresses cleanly | Use a native query or JdbcTemplate for that specific case |
| Team defaults to JDBC everywhere out of habit | Unfamiliarity with what JPA saves in boilerplate | Use JPA for standard CRUD and reserve JDBC for genuine exceptions |

> **Note**
> 
> JPA is not magic. Every operation still becomes SQL executed through JDBC. Enabling SQL logging makes that relationship visible immediately.

---

## 12. Testing, Performance & Security

### Testing

Test JPA repository methods against a real or embedded database confirming the generated queries produce the expected results.

### Performance

JPA generated SQL is usually fine for typical CRUD but can require tuning for complex queries where hand written JDBC may still perform better.

### Security

Both JDBC and JPA are safe from SQL injection when used correctly through prepared statements or parameterized JPA queries. Never concatenate raw input into SQL either way.

---

## 13. Best Practices

- Default to JPA for standard CRUD heavy application code
- Drop to native SQL or JdbcTemplate only when needed
- Enable SQL logging during development to see what JPA generates
- Never concatenate raw input into SQL regardless of which approach is used
- Understand that JPA sits on top of JDBC rather than replacing it

### Key Takeaway

1. JDBC is the low level raw SQL API for database access
2. JPA is a higher level object based specification built on JDBC
3. JPA speeds up typical CRUD while JDBC remains available for complex cases
4. Choosing the right tool per situation beats picking only one everywhere

