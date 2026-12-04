# RowMapper

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-rowmapper

*RowMapper defines exactly how one row of a ResultSet gets converted into one Java object.*

![A query call producing a ResultSet row passed through a RowMapper into a Java object collected into a list](../images/spring-boot-microservices-a-to-z-rowmapper/1787980510529-516696490.png)

---

## 1. What is RowMapper?

RowMapper is a functional interface that converts one row of a ResultSet into one Java object.

JdbcTemplate calls it once for every row a query returns and collects the results into a list.

It carries a single mapRow method taking the ResultSet and the current row number.

Because it is a functional interface it can be written as a lambda a method reference or a standalone class.

> 💡 **Definition**
> 
> RowMapper is the interface responsible for converting one ResultSet row into one Java object during a JdbcTemplate query.

---

## 2. Why RowMapper Matters

Manually pulling column values out of a raw ResultSet is repetitive and error prone across many methods.

RowMapper centralizes that mapping logic in one focused reusable place.

### What RowMapper Provides

- A single reusable place defining how a row becomes an object
- Automatic invocation once per row without any manual loop
- Clean separation between SQL execution and object construction
- Reuse of the exact same mapping logic across several different queries

---

## 3. Analogy: An Assembly Line Building One Product Per Part Set

Think of RowMapper like an assembly line station that takes a fixed set of parts and builds exactly one finished product.

> 💡 **Analogy**
> 
> Every station takes the exact same input columns and produces the exact same shaped output. Nothing is left to guesswork about which part goes where. RowMapper is that assembly station for a single database row.

![An assembly line taking two columns as parts and producing one finished object](../images/spring-boot-microservices-a-to-z-rowmapper/1787980512125-124051626.png)

---

## 4. Core Concepts

RowMapper can be written in a few different styles depending on how much reuse a mapping needs.

### 4.1 Lambda RowMapper

A lambda RowMapper is defined inline right where the query is run and suits a one off mapping.

### 4.2 Standalone RowMapper Class

A standalone class implementing RowMapper is reused across several different queries returning the same entity.

### 4.3 BeanPropertyRowMapper

BeanPropertyRowMapper maps columns to bean properties automatically by matching names without any hand written code.

### 4.4 Choosing A Style

Lambdas suit simple queries while a standalone class suits mapping logic reused across a whole repository.

| Style | Best Suited For |
|---|---|
| Lambda RowMapper | A single one off query |
| Standalone RowMapper class | Mapping logic reused across several queries |
| BeanPropertyRowMapper | Simple entities whose columns match property names directly |

![Lambda class based and BeanPropertyRowMapper styles all producing the same mapped object](../images/spring-boot-microservices-a-to-z-rowmapper/1787980513289-555030833.png)

---

## 5. How It Works

JdbcTemplate drives the entire row iteration loop internally so calling code never touches the ResultSet cursor directly.

mapRow is invoked once for each row until the cursor is exhausted.

1. The query executes and opens a ResultSet cursor over the matching rows
2. JdbcTemplate advances the cursor to the next available row
3. mapRow is called with that row and the current row number
4. The returned object is added to the final list handed back to the caller

![A ResultSet cursor looping over rows calling mapRow per row until a final list is returned](../images/spring-boot-microservices-a-to-z-rowmapper/1787980514223-55591181.png)

---

## 6. Architecture & Components

RowMapper sits entirely inside the query call and never needs its own Spring bean definition.

It cooperates directly with JdbcTemplate's internal row iteration mechanism.

- The RowMapper functional interface exposing a single mapRow method
- The ResultSet supplying raw column values for the current row
- JdbcTemplate driving the loop that calls mapRow once per row
- The final List collecting every object mapRow returns

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used for JdbcTemplate.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

RowMapper requires no configuration beyond supplying an implementation to a query call.

---

## 8. Basic Implementation

A RowMapper written as a lambda directly at the query call site.

**java**

```java
public List<Product> findAll() { String sql = "SELECT id, name, price FROM product"; return jdbcTemplate.query(sql, (rs, rowNum) -> new Product(rs.getLong("id"), rs.getString("name"), rs.getBigDecimal("price")));
}
```

A standalone RowMapper class reused across multiple queries.

**java**

```java
public class ProductRowMapper implements RowMapper<Product> { @Override public Product mapRow(ResultSet rs, int rowNum) throws SQLException { return new Product(rs.getLong("id"), rs.getString("name"), rs.getBigDecimal("price")); }
}
```

---

## 9. Advanced Concepts

A join query returning columns from more than one table needs a RowMapper that builds a nested object graph.

The mapping logic in that case pulls each table's columns into its own nested object before assembling the final result.

### 9.1 Mapping A Join Into Nested Objects

A RowMapper for an order and its items reads the order columns once and the item columns into a separate nested object.

![A joined query's order columns and order item columns mapped by a custom RowMapper into a nested object graph](../images/spring-boot-microservices-a-to-z-rowmapper/1787980514995-920640638.png)

### 9.2 RowMapper Versus ResultSetExtractor

RowMapper handles one row at a time while collapsing many joined rows into fewer objects needs the ResultSetExtractor interface instead.

---

## 10. Practical / Real-World Usage

RowMapper is used on nearly every JdbcTemplate query that returns anything beyond a single scalar value.

- Listing endpoints mapping many rows into a list of domain objects
- Single record lookups mapping exactly one row into one object
- Reporting queries mapping aggregated rows into summary objects

![A list products endpoint calling a repository that runs a query with a RowMapper against the database](../images/spring-boot-microservices-a-to-z-rowmapper/1787980515906-716590801.png)

---

## 11. Error Handling & Troubleshooting

Most RowMapper problems trace back to a mismatch between the query's actual columns and what the mapper expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| SQLException for an unknown column name | The RowMapper references a column the query never selected | Match the mapper's column names to the select list exactly |
| NullPointerException while mapping a row | A nullable column was read with a primitive getter | Use the boxed getter or check for null before unboxing |
| Wrong values landing in the wrong fields | Columns were read in an order that does not match the constructor | Read columns by name rather than relying on position |
| Duplicate rows appearing for a joined query | A one to many join produced multiple rows per parent entity | Switch to ResultSetExtractor to collapse the joined rows correctly |

> **Note**
> 
> Always read ResultSet columns by name rather than by index. Column order in a query can change in ways that silently break positional reads.

---

## 12. Testing Performance & Security

### Testing

Test a RowMapper directly by feeding it a real ResultSet from a test database rather than mocking column values by hand.

### Performance

Mapping overhead is negligible compared to the actual database round trip for nearly every realistic query size.

### Security

RowMapper only reads data it never constructs SQL so it carries no injection risk of its own.

---

## 13. Best Practices

- Read ResultSet columns by name rather than by position
- Extract a standalone RowMapper class once mapping logic is reused
- Reach for BeanPropertyRowMapper only when columns match property names directly
- Handle nullable columns explicitly instead of assuming every value is present
- Switch to ResultSetExtractor when a join needs row collapsing

### Key Takeaway

1. RowMapper converts one ResultSet row into one Java object
2. JdbcTemplate calls it once per row and collects the returned objects
3. It can be written as a lambda a standalone class or BeanPropertyRowMapper
4. Reading columns by name keeps mapping resilient to query changes

