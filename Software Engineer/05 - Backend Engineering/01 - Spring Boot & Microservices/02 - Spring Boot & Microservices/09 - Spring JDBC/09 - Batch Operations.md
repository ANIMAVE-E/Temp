# Batch Operations

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-batch-operations

*Batch operations group many similar SQL statements into far fewer database round trips instead of sending one statement at a time.*

![One thousand rows inserted through one statement per row compared to one batched round trip](../images/spring-boot-microservices-a-to-z-batch-operations/1787980670927-896733023.png)

---

## 1. What is Batch Operations?

A batch operation groups many executions of the same SQL statement into one efficient round trip to the database.

JdbcTemplate exposes this through its batchUpdate family of methods.

Each row still runs its own statement on the database side but the network cost of sending them is shared.

Inserting or updating a large number of rows is the classic use case this feature targets.

> 💡 **Definition**
> 
> A batch operation is a single call that runs the same SQL statement repeatedly with different parameters in far fewer network round trips than running each one individually.

---

## 2. Why Batch Operations Matter

Sending one thousand individual insert statements means one thousand separate network round trips to the database.

A single batched call collapses that same work into a small handful of round trips instead.

### What Batching Improves

- The total number of network round trips a bulk operation requires
- Overall throughput for large insert update or delete workloads
- Driver and database level optimizations only available to batched statements
- Predictable performance for jobs that process many rows at once

---

## 3. Analogy: A Delivery Truck Carrying Every Parcel At Once

Think of batch operations like a courier loading every parcel onto one truck instead of driving out separately for each one.

> 💡 **Analogy**
> 
> A separate trip per parcel wastes enormous time on the road for no real benefit. One truckload delivers everything in a fraction of the total travel time. Batch operations give database writes that exact same truckload efficiency.

![A courier delivering parcels one trip at a time compared to loading every parcel onto one truck](../images/spring-boot-microservices-a-to-z-batch-operations/1787980672421-589706090.png)

---

## 4. Core Concepts

JdbcTemplate exposes a few different batchUpdate overloads suited to different situations.

### 4.1 batchUpdate With A SQL Array

The simplest overload accepts an array of independent SQL strings each executed as its own statement in the batch.

### 4.2 batchUpdate With BatchPreparedStatementSetter

This overload runs one prepared statement repeatedly while a callback binds a different set of parameters for each row.

### 4.3 Named Parameter batchUpdate

NamedParameterJdbcTemplate accepts an array of SqlParameterSource objects for a named parameter batch.

### 4.4 Choosing The Right Overload

BatchPreparedStatementSetter fits large uniform inserts while the named parameter form fits values already living on beans.

| Overload | Best Suited For |
|---|---|
| batchUpdate with SQL array | A small number of independent statements |
| batchUpdate with BatchPreparedStatementSetter | Many rows sharing one prepared statement shape |
| Named parameter batchUpdate | Rows already represented as beans or parameter sources |

![SQL array batching BatchPreparedStatementSetter batching and named parameter batching all reaching the same database](../images/spring-boot-microservices-a-to-z-batch-operations/1787980673270-763140164.png)

---

## 5. How It Works

A batched call still prepares one statement and executes it once per row underneath.

What changes is that every one of those executions is packaged and sent to the database together instead of individually.

1. JdbcTemplate prepares a single statement shared across the whole batch
2. It loops through every row binding that row's specific parameter values
3. The whole set of parameter bindings is sent in one network round trip
4. The database returns an array of update counts one per row executed

![A batchUpdate call preparing one statement binding parameters per row and sending the whole batch in one round trip](../images/spring-boot-microservices-a-to-z-batch-operations/1787980674070-746063342.png)

---

## 6. Architecture & Components

Batching relies on JDBC's own addBatch and executeBatch methods underneath JdbcTemplate's simpler API.

Application code never touches those lower level calls directly.

- The batchUpdate method on JdbcTemplate or NamedParameterJdbcTemplate
- A callback describing how to bind parameters for each row in the batch
- The underlying PreparedStatement addBatch and executeBatch JDBC methods
- The returned int array reporting the affected row count per statement

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used for JdbcTemplate.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

Some JDBC drivers need a rewriteBatchedStatements connection property enabled to get the full batching performance benefit.

---

## 8. Basic Implementation

A batched insert of a large product list using BatchPreparedStatementSetter.

**java**

```java
public int[] saveAll(List<Product> products) { String sql = "INSERT INTO product (name, price) VALUES (?,?)"; return jdbcTemplate.batchUpdate(sql, new BatchPreparedStatementSetter() { @Override public void setValues(PreparedStatement ps, int i) throws SQLException { Product product = products.get(i); ps.setString(1, product.getName()); ps.setBigDecimal(2, product.getPrice()); } @Override public int getBatchSize() { return products.size(); } });
}
```

The same batch expressed with named parameters against a list of beans.

**java**

```java
public int[] saveAllNamed(List<Product> products) { String sql = "INSERT INTO product (name, price) VALUES (:name,:price)"; SqlParameterSource[] batch = SqlParameterSourceUtils.createArrayOfArgs(products); return namedParameterJdbcTemplate.batchUpdate(sql, batch);
}
```

---

## 9. Advanced Concepts

Batching an unbounded list of rows in one call can still exhaust memory or overwhelm the database with one giant round trip.

Chunking a very large dataset into fixed size batches keeps memory and transaction size predictable.

### 9.1 Chunked Batching For Large Datasets

A common pattern splits a large list into chunks of a few hundred or thousand rows and runs batchUpdate once per chunk.

![A very large dataset split into fixed size chunks each processed as its own separate batch against the database](../images/spring-boot-microservices-a-to-z-batch-operations/1787980674790-768716064.png)

### 9.2 Batching Inside A Transaction

Wrapping a batch inside a Transactional method lets the whole batch commit or roll back together as one unit.

---

## 10. Practical / Real-World Usage

Batch operations show up wherever a service needs to write a large number of rows efficiently in one pass.

- Nightly import jobs loading thousands of records from an external file
- Bulk update endpoints applying the same change across many rows at once
- Data migration scripts moving large tables between systems

![A nightly import job calling a batch repository that runs batchUpdate across all rows against the database](../images/spring-boot-microservices-a-to-z-batch-operations/1787980675678-894483759.png)

---

## 11. Error Handling & Troubleshooting

Batch failures need careful handling since one bad row can affect how the whole batch is reported.

| Problem | Likely Cause | Fix |
|---|---|---|
| No real performance improvement over individual inserts | The JDBC driver needs rewriteBatchedStatements enabled explicitly | Add the batching property required by that specific driver |
| BatchUpdateException thrown partway through | One row in the batch violated a constraint the database enforces | Inspect the exception's update counts to find which row failed |
| Out of memory error building a huge batch | The entire dataset was loaded into one unbounded batch call | Chunk the dataset into fixed size batches instead |
| Batch appears to run but nothing is committed | The batch ran outside any transactional boundary | Wrap the batch call inside a Transactional method |

> **Note**
> 
> A BatchUpdateException still reports partial update counts for rows that succeeded before the failure. Inspect them rather than assuming the whole batch failed uniformly.

---

## 12. Testing Performance & Security

### Testing

Test batch methods against a realistic row count rather than only a handful of rows to catch chunking and memory issues early.

### Performance

Batching is one of the highest leverage changes available for any workload that writes a large number of similar rows.

### Security

Batched statements bind parameters the same safe way individual statements do and carry no additional injection risk.

---

## 13. Best Practices

- Batch any write workload processing more than a handful of similar rows
- Chunk very large datasets into fixed size batches instead of one giant call
- Wrap batches inside a transaction when partial application must be avoided
- Enable driver specific batching properties where a driver requires them
- Inspect BatchUpdateException update counts rather than assuming total failure

### Key Takeaway

1. Batch operations collapse many similar statements into far fewer round trips
2. BatchPreparedStatementSetter and named parameter batching cover most use cases
3. Chunking keeps very large batches predictable in memory and transaction size
4. Batching remains one of the most effective bulk write performance techniques available

