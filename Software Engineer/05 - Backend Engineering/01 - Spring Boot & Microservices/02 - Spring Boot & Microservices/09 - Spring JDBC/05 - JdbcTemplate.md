# JdbcTemplate

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-jdbctemplate

*JdbcTemplate wraps raw JDBC boilerplate into a handful of simple methods that open run and close everything automatically.*

![A repository call reaching JdbcTemplate which borrows a connection prepares and executes then closes everything](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943773381-540855365.png)

---

## 1. What is JdbcTemplate?

JdbcTemplate is a Spring class that wraps raw JDBC calls into a small set of simple reusable methods.

It handles opening a connection preparing a statement running it and closing every resource automatically.

A developer only supplies the SQL the parameters and how a row should map to an object.

It has been Spring's core JDBC abstraction since the very first release of the framework.

> 💡 **Definition**
> 
> JdbcTemplate is a Spring class that removes JDBC boilerplate by managing connections statements and resource cleanup automatically.

---

## 2. Why JdbcTemplate Matters

Raw JDBC code repeats the exact same open prepare execute close pattern in nearly every method.

That repetition is exactly where forgotten closes and leaked connections tend to creep in.

### What JdbcTemplate Removes

- Manual connection opening and closing on every single call
- Manual try catch finally blocks around every JDBC statement
- Repetitive ResultSet iteration code copied across many methods
- Vendor specific SQLException handling scattered through the codebase

---

## 3. Analogy: A Rice Cooker Instead Of Cooking By Hand

Think of JdbcTemplate like a rice cooker replacing every manual step of cooking rice on a stove.

> 💡 **Analogy**
> 
> Cooking rice by hand means watching the heat timing and water level constantly. A rice cooker handles every one of those steps internally and just asks for rice and water. JdbcTemplate plays that exact same role around raw JDBC.

![A cook choosing between cooking every step by hand or simply using a rice cooker to reach the same finished meal](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943774897-936536993.png)

---

## 4. Core Concepts

A handful of methods on JdbcTemplate cover almost every data access need.

### 4.1 query And queryForObject

query returns a list of mapped rows while queryForObject returns exactly one expected result.

### 4.2 update

update runs an insert update or delete statement and returns the number of affected rows.

### 4.3 batchUpdate

batchUpdate runs the same statement repeatedly with different parameter sets in one efficient round trip.

### 4.4 execute

execute runs arbitrary SQL including DDL statements that do not fit the query or update shape.

| Method | Typical Use |
|---|---|
| query | Fetching a list of rows mapped to objects |
| queryForObject | Fetching exactly one expected row |
| update | Running an insert update or delete statement |
| batchUpdate | Running many similar statements efficiently |

![JdbcTemplate exposing query queryForObject update and batchUpdate all reaching the same database](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943775647-81340008.png)

---

## 5. How It Works

Every JdbcTemplate method follows the identical lifecycle underneath regardless of which one is called.

That consistency is exactly what lets a developer stop thinking about resource management entirely.

1. JdbcTemplate borrows a Connection from the configured DataSource
2. It prepares a PreparedStatement and binds the supplied parameters
3. It executes the statement and maps any resulting rows to objects
4. It closes the statement connection and result set automatically

![A query call opening a connection preparing a statement executing it mapping rows and closing resources](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943776397-71740974.png)

---

## 6. Architecture & Components

JdbcTemplate sits directly on top of the DataSource interface covered earlier in this module.

It never bypasses that interface and instead relies entirely on it to obtain connections.

- The JdbcTemplate bean itself wrapping the configured DataSource
- A RowMapper describing how one row becomes one object
- The SQLExceptionTranslator converting vendor errors into Spring exceptions
- The underlying DataSource supplying pooled connections

---

## 7. Setup & Configuration

The spring-boot-starter-jdbc dependency brings JdbcTemplate onto the classpath and autoconfigures it as a bean.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

Spring Boot builds the JdbcTemplate bean automatically from the same DataSource already configured for the application.

---

## 8. Basic Implementation

A repository fetching a single product by id.

**java**

```java
@Repository
public class ProductJdbcRepository { private final JdbcTemplate jdbcTemplate; public ProductJdbcRepository(JdbcTemplate jdbcTemplate) { this.jdbcTemplate = jdbcTemplate; } public Product findById(Long id) { String sql = "SELECT id, name, price FROM product WHERE id =?"; return jdbcTemplate.queryForObject(sql, this::mapRow, id); } private Product mapRow(ResultSet rs, int rowNum) throws SQLException { return new Product(rs.getLong("id"), rs.getString("name"), rs.getBigDecimal("price")); }
}
```

An update call inserting a new row and returning the affected row count.

**java**

```java
public int save(Product product) { String sql = "INSERT INTO product (name, price) VALUES (?,?)"; return jdbcTemplate.update(sql, product.getName(), product.getPrice());
}
```

---

## 9. Advanced Concepts

JdbcTemplate translates every vendor specific SQLException into one of Spring's own unchecked DataAccessException subclasses.

That translation is what lets calling code catch a single consistent exception type regardless of which database sits underneath.

### 9.1 Exception Translation

A DuplicateKeyException or DataIntegrityViolationException means the same thing no matter which JDBC driver threw the original error.

![A vendor specific SQLException passing through SQLExceptionTranslator and becoming a Spring DataAccessException](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943777063-453070576.png)

### 9.2 KeyHolder For Generated Keys

A GeneratedKeyHolder can capture an auto generated primary key right after an insert without a separate follow up query.

---

## 10. Practical / Real-World Usage

JdbcTemplate remains a common choice for teams that want SQL control without the full weight of JPA.

- Reporting queries that need precise hand written SQL for performance
- Simple CRUD repositories in services that do not need entity relationships
- Legacy schemas that map poorly onto a typical JPA entity model

![A reporting endpoint calling a JdbcTemplate backed repository that runs an aggregate query against the database](../images/spring-boot-microservices-a-to-z-jdbctemplate/1787943777763-371028930.png)

---

## 11. Error Handling & Troubleshooting

Most JdbcTemplate problems trace back to SQL mismatches or a RowMapper that does not match the query's columns.

| Problem | Likely Cause | Fix |
|---|---|---|
| IncorrectResultSizeDataAccessException thrown | queryForObject received zero or more than one matching row | Use query instead when zero or many rows are possible |
| Column not found error inside the RowMapper | The mapper references a column name the SQL never selected | Match the RowMapper column names against the actual select list |
| Parameters bound in the wrong order | Positional placeholders were supplied out of sequence | Match each argument's position exactly to its placeholder |
| Unexpected DataAccessException subtype caught | A vendor error got translated to a less specific exception type | Log the underlying cause and check the exact translated subtype |

> **Note**
> 
> queryForObject throws when a query returns anything other than exactly one row. Use query and check the list size when zero results are possible.

---

## 12. Testing Performance & Security

### Testing

Test JdbcTemplate repositories against a real or embedded database rather than mocking the JdbcTemplate itself.

### Performance

JdbcTemplate adds negligible overhead beyond raw JDBC since it is a thin wrapper rather than a heavy abstraction layer.

### Security

Always pass parameters through the bound argument list rather than concatenating them into the SQL string directly.

---

## 13. Best Practices

- Always bind parameters instead of concatenating values into SQL strings
- Prefer query over queryForObject whenever zero results are possible
- Keep RowMapper implementations small and focused on one entity shape
- Catch Spring's DataAccessException subclasses instead of raw SQLException
- Reach for JPA instead once relationship mapping becomes complex

### Key Takeaway

1. JdbcTemplate removes JDBC boilerplate while keeping full control over SQL
2. query queryForObject update and batchUpdate cover almost every use case
3. It translates vendor exceptions into Spring's consistent exception hierarchy
4. It remains a solid choice whenever direct SQL control matters more than entity mapping

