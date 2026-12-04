# Stored Procedures

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-stored-procedures

*Stored procedures let a Spring application call precompiled SQL logic that already lives inside the database itself.*

![An application call reaching SimpleJdbcCall which binds input parameters runs the procedure and reads output parameters](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980750083-810992318.png)

---

## 1. What is Stored Procedures?

A stored procedure is a named block of SQL logic saved and compiled directly inside the database engine itself.

An application calls it by name instead of sending the underlying SQL statements every single time.

Spring supports calling stored procedures through JdbcTemplate's call methods and through the SimpleJdbcCall helper.

They are common in database heavy systems where certain logic is deliberately kept close to the data.

> 💡 **Definition**
> 
> A stored procedure is precompiled SQL logic stored inside the database and invoked by name rather than sent as raw SQL on every call.

---

## 2. Why Stored Procedures Matter

Some logic belongs close to the data especially when many different applications need to share the exact same behavior.

Calling a procedure keeps that shared logic in one place instead of duplicating it across every consuming service.

### What Stored Procedures Enable

- Shared business logic reused consistently across multiple applications
- Reduced network traffic when a lot of processing happens close to the data
- Database level enforcement of complex rules that span several tables
- Precompiled execution plans that can outperform repeated ad hoc SQL

---

## 3. Analogy: Handing A Form To A Trained Clerk

Think of calling a stored procedure like handing a completed form to a trained clerk instead of doing every step of the process yourself.

> 💡 **Analogy**
> 
> Filling out every step yourself risks mistakes and takes far longer. Handing the form to a clerk who already knows the exact procedure gets it done consistently every time. A stored procedure plays that trained clerk role inside the database.

![A customer either filling out every step themselves or handing the form to a trained clerk and both reaching a completed task](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980751472-91272838.png)

---

## 4. Core Concepts

Stored procedures communicate with calling code through a small set of parameter directions.

### 4.1 IN Parameters

IN parameters carry a value from the caller into the procedure and are the most common parameter direction.

### 4.2 OUT Parameters

OUT parameters carry a value the procedure computes back out to the caller.

### 4.3 INOUT Parameters

INOUT parameters carry a value in and let the procedure modify and return that same value.

### 4.4 SimpleJdbcCall

SimpleJdbcCall wraps the lower level CallableStatement API and can discover a procedure's parameters automatically from the database metadata.

| Parameter Direction | Meaning |
|---|---|
| IN | Value passed from the caller into the procedure |
| OUT | Value the procedure computes and returns to the caller |
| INOUT | Value passed in and then modified and returned |

![IN OUT and INOUT parameters all feeding into one stored procedure](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980752378-232352720.png)

---

## 5. How It Works

SimpleJdbcCall handles the underlying CallableStatement plumbing so application code deals only with named parameters.

That plumbing follows the exact same shape regardless of which specific procedure is being called.

1. SimpleJdbcCall is configured with the procedure name and declared parameters
2. Input parameters are bound through a SqlParameterSource just like a query
3. The procedure executes on the database exactly as it would from raw SQL
4. Output parameters are read back and returned to the calling code

![A SimpleJdbcCall declared bound executed on the database then output parameters extracted back](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980753306-209340107.png)

---

## 6. Architecture & Components

Calling a stored procedure sits at the same layer as a plain JdbcTemplate query but talks to a different kind of database object.

Everything about parameter binding still follows the same conventions covered earlier in this module.

- The stored procedure itself compiled and living inside the database
- SimpleJdbcCall or JdbcTemplate's call method invoking it from Spring
- SqlParameterSource supplying input values by name
- The returned Map or object carrying back any output parameters

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used for JdbcTemplate.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

The stored procedure itself must already exist inside the database before Spring can call it.

---

## 8. Basic Implementation

Calling a procedure that computes a customer's loyalty tier and returns it as an OUT parameter.

**java**

```java
public String calculateLoyaltyTier(Long customerId) { SimpleJdbcCall call = new SimpleJdbcCall(dataSource).withProcedureName("calculate_loyalty_tier"); SqlParameterSource in = new MapSqlParameterSource().addValue("customer_id", customerId); Map<String, Object> result = call.execute(in); return (String) result.get("tier");
}
```

Declaring parameters explicitly instead of relying on automatic metadata discovery.

**java**

```java
SimpleJdbcCall call = new SimpleJdbcCall(dataSource).withProcedureName("calculate_loyalty_tier").declareParameters( new SqlParameter("customer_id", Types.BIGINT), new SqlOutParameter("tier", Types.VARCHAR));
```

---

## 9. Advanced Concepts

Some procedures return an entire result set through a cursor rather than a single scalar OUT parameter.

SimpleJdbcCall can map that cursor's rows directly into a list of objects using a RowMapper.

### 9.1 Procedures Returning A Cursor

A SqlOutParameter declared with a RowMapper turns a returned cursor into a fully mapped list automatically.

![A procedure returning a cursor mapped through a RowMapper into a list of mapped objects](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980754044-151065011.png)

### 9.2 Transactions Around Procedure Calls

A procedure call can sit inside a Transactional method the same way any other JdbcTemplate call does.

---

## 10. Practical / Real-World Usage

Stored procedures appear most often in systems where the database already owns significant shared business logic.

- Nightly settlement jobs running a batch calculation entirely inside the database
- Legacy systems where existing procedures already encode critical business rules
- Reporting procedures aggregating large volumes of data close to where it lives

![A nightly settlement job calling a procedure backed repository that invokes a database procedure](../images/spring-boot-microservices-a-to-z-stored-procedures/1787980754837-655767167.png)

---

## 11. Error Handling & Troubleshooting

Most stored procedure problems trace back to a mismatch between declared parameters and what the procedure expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| Procedure not found error at call time | The procedure name or schema does not match what is configured | Verify the exact procedure name and schema in the database |
| Missing output value in the result map | The output parameter name does not match the declared name | Match the parameter name exactly to what the procedure defines |
| Automatic parameter discovery picks the wrong types | The database driver could not fully introspect the procedure metadata | Declare parameters explicitly instead of relying on discovery |
| Procedure call succeeds but no rows come back for a cursor | The output parameter was not declared with a RowMapper | Declare a SqlOutParameter configured with the correct RowMapper |

> **Note**
> 
> Automatic parameter discovery is convenient but not always reliable across every database and driver. Declare parameters explicitly whenever discovery behaves inconsistently.

---

## 12. Testing Performance & Security

### Testing

Test stored procedure calls against a real database instance since procedure logic cannot be meaningfully mocked.

### Performance

A procedure executing entirely inside the database can avoid round trips that an equivalent multi step application call would need.

### Security

Parameter binding into a procedure call follows the same safe mechanism as any other JDBC parameter and resists injection the same way.

---

## 13. Best Practices

- Declare parameters explicitly when automatic discovery proves unreliable
- Keep procedure logic focused on shared or data heavy operations
- Wrap a procedure call in a transaction whenever it must succeed or fail atomically
- Version control procedure definitions the same way application code is versioned
- Document each procedure's parameters clearly since they live outside the codebase

### Key Takeaway

1. Stored procedures run precompiled SQL logic living inside the database
2. SimpleJdbcCall provides the standard way to invoke one from Spring
3. IN OUT and INOUT parameters define how data flows in and out of a call
4. They fit best where logic needs to be shared or stay close to the data

