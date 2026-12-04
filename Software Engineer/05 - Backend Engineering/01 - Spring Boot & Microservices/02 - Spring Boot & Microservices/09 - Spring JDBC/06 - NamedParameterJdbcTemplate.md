# NamedParameterJdbcTemplate

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-namedparameterjdbctemplate

*NamedParameterJdbcTemplate lets a query use readable named placeholders instead of positional question mark placeholders.*

![A repository call reaching NamedParameterJdbcTemplate which translates named parameters before delegating to JdbcTemplate](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943872948-347626012.png)

---

## 1. What is NamedParameterJdbcTemplate?

NamedParameterJdbcTemplate lets a query use readable named placeholders instead of positional question mark placeholders.

It wraps a regular JdbcTemplate internally and simply translates those named placeholders before delegating to it.

Parameters are supplied through a SqlParameterSource instead of a plain ordered argument list.

It becomes especially useful once a query grows past two or three parameters where position becomes easy to get wrong.

> 💡 **Definition**
> 
> NamedParameterJdbcTemplate is a JdbcTemplate variant that binds SQL parameters by readable name instead of by their position in the argument list.

---

## 2. Why NamedParameterJdbcTemplate Matters

Positional parameters silently break the moment their order in the SQL and the order in the argument list drift apart.

Named parameters remove that entire class of ordering mistake by binding values through their name instead.

### What Named Parameters Improve

- Readability of SQL containing many bound parameters
- Safety against parameters silently binding to the wrong position
- Reuse of the same parameter name multiple times inside one query
- Mapping directly from a bean's properties without manual list building

---

## 3. Analogy: A Labeled Form Instead Of A Blank Ordered Sheet

Think of named parameters like filling out a form with clearly labeled fields instead of a blank sheet where every answer must land in the exact right order.

> 💡 **Analogy**
> 
> A labeled form asks for name age and email by name so nothing gets confused. A blank ordered sheet depends entirely on remembering the exact sequence expected. NamedParameterJdbcTemplate gives SQL that same labeled form experience.

![An applicant filling a form with labeled fields or a blank ordered sheet and both ending in a correctly filled form](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943874477-47751445.png)

---

## 4. Core Concepts

A small set of pieces work together to make named binding possible.

### 4.1 Named Placeholders

A named placeholder looks like a colon followed by a name such as colon productId placed directly inside the SQL string.

### 4.2 MapSqlParameterSource

MapSqlParameterSource supplies parameter values as simple name to value pairs built up manually.

### 4.3 BeanPropertySqlParameterSource

BeanPropertySqlParameterSource reads parameter values directly from a Java bean's getter methods by matching property names.

### 4.4 Delegation To JdbcTemplate

Every named query is translated back into a standard positional query before it ever reaches the underlying JdbcTemplate.

| SqlParameterSource | Source Of Values |
|---|---|
| MapSqlParameterSource | Manually built name to value pairs |
| BeanPropertySqlParameterSource | A Java bean's getter methods |

![A SqlParameterSource supplying values through a map source or a bean property source into named parameter binding](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943875278-558590275.png)

---

## 5. How It Works

A named query goes through one extra translation step compared to a plain JdbcTemplate call.

That translation happens entirely inside NamedParameterJdbcTemplate before the real JDBC call ever runs.

1. The named SQL string is parsed and every colon prefixed name is located
2. Each name is replaced with a standard question mark placeholder
3. Values are pulled from the SqlParameterSource in the matching order
4. The translated query is delegated to the wrapped JdbcTemplate to run

![A named query call parsing placeholders converting them to positional form and delegating to JdbcTemplate](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943875977-169655879.png)

---

## 6. Architecture & Components

NamedParameterJdbcTemplate does not talk to the database directly on its own.

It exists purely as a translation layer sitting in front of a standard JdbcTemplate.

- The NamedParameterJdbcTemplate bean exposing the named parameter API
- The internal JdbcTemplate it delegates every translated call to
- A SqlParameterSource supplying the actual bound values
- The NamedParameterUtils class performing the placeholder translation

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used for JdbcTemplate.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

Spring Boot autoconfigures a NamedParameterJdbcTemplate bean automatically once a DataSource is present.

---

## 8. Basic Implementation

A query using a MapSqlParameterSource with two named values.

**java**

```java
@Repository
public class ProductNamedRepository { private final NamedParameterJdbcTemplate jdbcTemplate; public ProductNamedRepository(NamedParameterJdbcTemplate jdbcTemplate) { this.jdbcTemplate = jdbcTemplate; } public List<Product> findByCategoryAndMinPrice(String category, BigDecimal minPrice) { String sql = "SELECT id, name, price FROM product WHERE category =:category AND price >=:minPrice"; SqlParameterSource params = new MapSqlParameterSource().addValue("category", category).addValue("minPrice", minPrice); return jdbcTemplate.query(sql, params, this::mapRow); }
}
```

A query binding parameters straight from a bean's properties instead.

**java**

```java
public int save(Product product) { String sql = "INSERT INTO product (name, price) VALUES (:name,:price)"; SqlParameterSource params = new BeanPropertySqlParameterSource(product); return jdbcTemplate.update(sql, params);
}
```

---

## 9. Advanced Concepts

batchUpdate on NamedParameterJdbcTemplate accepts an entire array of parameter sources in one call.

That lets many rows be inserted or updated in a single efficient round trip instead of one call per row.

### 9.1 Batch Operations With Named Parameters

Each element of the SqlParameterSource array supplies the values for exactly one execution of the same named SQL statement.

![A batchUpdate call taking an array of parameter sources and running one statement per source against the database](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943876743-421968673.png)

### 9.2 Named Parameters Inside IN Clauses

A single named parameter bound to a list value automatically expands into the correct number of placeholders for an IN clause.

---

## 10. Practical / Real-World Usage

Named parameters show up constantly wherever a query has more than a couple of bound values.

- Search endpoints filtering by several optional named criteria
- Reporting queries binding many named values pulled from a request
- Repository methods built directly from a request or command bean

![A search endpoint calling a named parameter repository that runs a query with named filters against the database](../images/spring-boot-microservices-a-to-z-namedparameterjdbctemplate/1787943877510-4479322.png)

---

## 11. Error Handling & Troubleshooting

Most named parameter problems come from a mismatch between the SQL placeholders and the supplied source.

| Problem | Likely Cause | Fix |
|---|---|---|
| MissingSqlParameterValueException thrown | A named placeholder in the SQL has no matching value in the source | Add the missing name to the SqlParameterSource |
| Named parameter silently ignored | A typo in the colon prefixed name does not match the source key | Match the placeholder name exactly against the source key |
| IN clause binding fails unexpectedly | A single value was bound where a list was expected | Bind a List or array value for that named parameter instead |
| BeanPropertySqlParameterSource misses a value | The bean has no matching getter for that parameter name | Add the missing getter or fall back to MapSqlParameterSource |

> **Note**
> 
> Named parameter names must match exactly including case. A small typo produces a confusing missing value error rather than a silent wrong bind.

---

## 12. Testing Performance & Security

### Testing

Test named parameter queries the same way as plain JdbcTemplate queries against a real or embedded database.

### Performance

The translation step from named to positional placeholders adds negligible overhead compared to the actual database round trip.

### Security

Named parameters bind through the same safe mechanism as positional ones and give SQL injection identical protection.

---

## 13. Best Practices

- Prefer named parameters once a query has more than a couple of bound values
- Use BeanPropertySqlParameterSource when values already live on a bean
- Use MapSqlParameterSource for values assembled from several different sources
- Bind a List directly for IN clauses instead of building placeholders manually
- Keep parameter names consistent between the SQL and the source

### Key Takeaway

1. NamedParameterJdbcTemplate binds SQL parameters by name instead of position
2. It wraps a standard JdbcTemplate and translates placeholders before delegating
3. MapSqlParameterSource and BeanPropertySqlParameterSource supply the actual values
4. It removes the ordering mistakes that plain positional binding is prone to

