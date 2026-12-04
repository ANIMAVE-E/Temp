# ResultSetExtractor

*Spring Boot & Microservices › Spring JDBC*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-9-spring-jdbc/spring-boot-microservices-a-to-z-resultsetextractor

*ResultSetExtractor gives complete control over an entire ResultSet at once instead of mapping it one row at a time.*

![A query call handing the whole ResultSet to a ResultSetExtractor that assembles it into one object](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980590745-840555462.png)

---

## 1. What is ResultSetExtractor?

ResultSetExtractor is a functional interface that receives an entire ResultSet and returns exactly one object built from it.

Unlike RowMapper it is called only once per query rather than once per row.

The implementation is responsible for iterating the cursor itself instead of letting JdbcTemplate drive that loop.

It exists specifically for cases where several rows need to collapse into one combined result.

> 💡 **Definition**
> 
> ResultSetExtractor is the interface used when an entire ResultSet must be processed together to build a single result rather than one object per row.

---

## 2. Why ResultSetExtractor Matters

A joined query returning a parent with many children produces one row per child rather than one row per parent.

RowMapper alone cannot collapse those repeated rows back into a single parent object with a populated child list.

### What ResultSetExtractor Solves

- Collapsing a one to many joined result into a single parent object
- Building an aggregate value that depends on seeing every row together
- Streaming through a very large result without materializing every row as an object
- Full manual control over exactly how the cursor is walked

---

## 3. Analogy: A Film Editor Assembling One Finished Film

Think of ResultSetExtractor like a film editor working through an entire reel of raw footage to produce one finished film.

> 💡 **Analogy**
> 
> The editor does not treat each clip as a separate finished product. Every clip contributes to one single assembled result. ResultSetExtractor treats an entire ResultSet the exact same way.

![A film editor combining scene one and scene two clips from a raw footage reel into one finished film](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980592042-880079782.png)

---

## 4. Core Concepts

ResultSetExtractor differs from RowMapper in exactly one important way even though both convert database rows into objects.

### 4.1 One Call Versus Many Calls

extractData is invoked exactly once per query while mapRow is invoked once per row.

### 4.2 Manual Cursor Control

The implementation must call next on the ResultSet itself since JdbcTemplate no longer drives that loop automatically.

### 4.3 Grouping Related Rows

A common use groups consecutive rows sharing the same parent key into one object with a populated collection.

### 4.4 When To Choose It Over RowMapper

Choose ResultSetExtractor whenever the shape of the final result does not match one row producing one object.

| Interface | Calls Per Query | Best Suited For |
|---|---|---|
| RowMapper | Once per row | A flat list where each row is one independent object |
| ResultSetExtractor | Once per query | A single result assembled from many related rows |

![RowMapper producing a list of objects compared to ResultSetExtractor producing one combined object](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980592823-966499776.png)

---

## 5. How It Works

JdbcTemplate hands the raw ResultSet straight to extractData and simply returns whatever comes back.

Everything about walking the cursor and building the final object is left entirely to the implementation.

1. The statement executes and opens a ResultSet cursor
2. extractData is called exactly once with that entire ResultSet
3. The implementation manually loops through every row using next
4. It returns one fully assembled object built from every row it saw

![A ResultSet cursor opening and extractData manually looping through every row to assemble one object](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980593758-971754781.png)

---

## 6. Architecture & Components

ResultSetExtractor sits at exactly the same layer as RowMapper inside JdbcTemplate's query methods.

The only difference is which one JdbcTemplate hands the ResultSet to.

- The ResultSetExtractor functional interface exposing extractData
- The raw ResultSet passed in whole rather than one row at a time
- JdbcTemplate's query overload that accepts an extractor instead of a mapper
- The single assembled object returned back to the caller

---

## 7. Setup & Configuration

No extra dependency is required beyond the same spring-boot-starter-jdbc already used for JdbcTemplate.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jdbc</artifactId>
</dependency>
```

ResultSetExtractor requires no configuration beyond supplying an implementation to the query call.

---

## 8. Basic Implementation

A ResultSetExtractor collapsing a joined order and item query into one order with a populated item list.

**java**

```java
public Order findOrderWithItems(Long orderId) { String sql = "SELECT o.id, o.status, i.id AS item_id, i.name FROM orders o " + "JOIN order_item i ON i.order_id = o.id WHERE o.id =?"; return jdbcTemplate.query(sql, (ResultSetExtractor<Order>) rs -> { Order order = null; while (rs.next()) { if (order == null) { order = new Order(rs.getLong("id"), rs.getString("status")); } order.addItem(new OrderItem(rs.getLong("item_id"), rs.getString("name"))); } return order; }, orderId);
}
```

A ResultSetExtractor building a simple total from every row instead of a list of objects.

**java**

```java
public BigDecimal sumAllOrderTotals() { String sql = "SELECT total FROM orders"; return jdbcTemplate.query(sql, (ResultSetExtractor<BigDecimal>) rs -> { BigDecimal sum = BigDecimal.ZERO; while (rs.next()) { sum = sum.add(rs.getBigDecimal("total")); } return sum; });
}
```

---

## 9. Advanced Concepts

Grouping rows by a repeated parent key is the single most common real use of ResultSetExtractor.

That grouping logic must handle the parent key changing between rows correctly rather than assuming every row belongs to the same parent.

### 9.1 Grouping Rows By Parent Key

A LinkedHashMap keyed by the parent id is a common way to collect several parents each with their own child list from one query.

![Order rows sharing a repeated order id grouped into one order header with every item row attached](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980594622-421570109.png)

### 9.2 Streaming Very Large Results

A ResultSetExtractor can process rows one at a time without ever building the full list in memory which suits very large exports.

---

## 10. Practical / Real-World Usage

ResultSetExtractor appears wherever a single joined query needs to become one richly populated object graph.

- Order detail endpoints combining an order with its line items in one query
- Reporting endpoints computing an aggregate across every returned row
- Export jobs streaming a very large result without holding it all in memory

![An order detail endpoint calling a repository that runs a joined query with an extractor against the database](../images/spring-boot-microservices-a-to-z-resultsetextractor/1787980595405-645563151.png)

---

## 11. Error Handling & Troubleshooting

Most ResultSetExtractor bugs come from mishandling the manual loop rather than from the query itself.

| Problem | Likely Cause | Fix |
|---|---|---|
| Only the first child row ever gets attached | The parent object is being rebuilt inside the loop on every row | Build the parent object once and only attach children afterward |
| Extractor returns null unexpectedly | The ResultSet had zero rows and the loop never ran | Handle the zero row case explicitly and return an appropriate default |
| Rows from a second parent leak into the first parent's children | Grouping logic never checks whether the parent key changed | Compare the parent key on every row before attaching a child |
| Infinite loop or resource exhaustion | The required call to ResultSet next was omitted or misplaced | Always advance the cursor with next inside the loop condition |

> **Note**
> 
> Unlike RowMapper a ResultSetExtractor must call ResultSet next itself. Forgetting it produces a loop that never advances past the first row.

---

## 12. Testing Performance & Security

### Testing

Test a ResultSetExtractor against a real joined result set covering both a single parent case and a multi parent case.

### Performance

Collapsing a join in one query with an extractor is usually far faster than running a separate query per child collection.

### Security

ResultSetExtractor only reads already fetched data so it introduces no additional injection risk beyond the query itself.

---

## 13. Best Practices

- Reach for ResultSetExtractor only when RowMapper cannot express the shape needed
- Always advance the cursor explicitly inside the manual loop
- Group rows by parent key carefully when collapsing a one to many join
- Keep extractor implementations focused on one specific result shape
- Prefer RowMapper for the common case of one row producing one object

### Key Takeaway

1. ResultSetExtractor processes an entire ResultSet in a single call
2. It is best suited to collapsing joined rows into one combined object
3. Its implementation must manually advance the ResultSet cursor
4. RowMapper remains the right default for a plain one row one object mapping

