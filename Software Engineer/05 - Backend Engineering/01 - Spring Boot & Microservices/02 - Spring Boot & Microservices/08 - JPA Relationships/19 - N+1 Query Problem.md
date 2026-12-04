# N+1 Query Problem

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-n-1-query-problem

*The N+1 Query Problem happens when one parent query turns into many extra queries. One extra query fires for every single related row fetched afterward.*

![N plus one query problem one query becomes many each row triggers another query](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578637350-123636028.png)

---

## 1. What is the N+1 Query Problem?

The N plus one problem occurs when a single query fetches N parent rows.

Then accessing a lazy relationship on each of those N rows triggers N separate additional queries.

The total ends up being one original query plus N extra queries. That is exactly where the name comes from.

> 💡 **Definition**
> 
> The N+1 Problem occurs when one query for N rows leads to N additional queries fetching related data individually.

---

## 2. Why the N+1 Problem Matters

It is one of the single most common real world JPA performance issues found in production applications.

### What understanding it gives you

- The ability to spot it immediately in application logs
- Knowledge of concrete fixes like fetch joins and batch fetching
- Confidence explaining unexpectedly slow list endpoints
- A habit of reviewing query counts during code review
- A real appreciation for why LAZY defaults exist where they do

---

## 3. Analogy: Asking One Question Per Person

Think of the N plus one problem like asking one question to each person individually instead of asking the whole group once together.

> 💡 **Analogy**
> 
> Asking a hundred people the same question one at a time wastes enormous time. Asking the whole room together takes a fraction of that.

![Asking one question per person instead of one question for everyone wastes enormous time](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578637887-373617604.png)

---

## 4. Core Concepts

A handful of ideas describe exactly how the query count grows.

- The parent query running exactly once for N rows
- Each related lazy access running as its own separate query
- The total query count equaling N plus that original one
- Query count scaling linearly with the number of parent rows

![Parent query runs once each related access runs separately total queries equal n plus one](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578638137-295016413.png)

---

## 5. How It Works

A list of parent entities gets fetched through one initial query.

As code then loops through that list and accesses a lazy field on each one a fresh query fires individually for every single row.

![Parent list fetched lazy field accessed per row one extra query per row fired](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578638242-353990591.png)

---

## 6. Architecture & Components

The N plus one pattern emerges from the interaction between lazy loading and naive iteration code.

- The original parent fetching query
- The lazy proxy on each individual parent row
- The loop or iteration code accessing that proxy
- The resulting flood of individual additional queries

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A fetch join fixing the classic N plus one pattern in a single combined query.

**java**

```java
// Problematic: triggers one extra query per order
List<Order> orders = orderRepository.findAll();
orders.forEach(o -> o.getCustomer().getName()); // Fixed: single query using a fetch join
@Query("SELECT o FROM Order o JOIN FETCH o.customer")
List<Order> findAllWithCustomer();
```

---

## 9. Advanced Concepts

A JPQL fetch join solves the problem entirely by loading parent and related data together in one single combined query.

Batch fetching offers an alternative fix. It groups multiple individual lazy loads into a smaller number of batched queries instead of one query per row.

![Fetch join solves it in one query batch fetching as an alternative fix](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578638342-454764175.png)

---

## 10. Practical / Real-World Usage

Listing one hundred orders each lazily accessing its customer produces one hundred extra queries. That totals one hundred and one queries instead of just one and is a very common real world example.

![100 orders listed 100 extra queries for customer 101 total queries instead of 1](../images/spring-boot-microservices-a-to-z-n-1-query-problem/1787578638433-850924726.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Query log shows an explosion of similar queries | Naive iteration triggering lazy loads one row at a time | Use a fetch join to combine everything into a single query |
| Slow listing endpoint at scale | N plus one pattern scaling linearly with row count | Consolidate related data fetching through a fetch join or batch fetching |
| Fetch join returns duplicate rows | One to many fetch join producing a cartesian style multiplication | Add distinct to the query alongside the fetch join |
| Batch fetching not reducing query count | Batch size not configured for the relevant entity or collection | Set an explicit BatchSize annotation or Hibernate batch fetch property |

> **Note**
> 
> Query logging tools that count and display executed SQL are the fastest way to spot the N plus one problem in practice.

---

## 12. Testing, Performance & Security

### Testing

Assert on the actual executed query count in tests to catch N plus one regressions before they reach production.

### Performance

The N plus one problem is one of the highest impact performance issues to fix in any real JPA based application.

### Security

No direct security implication exists here beyond the general risk of degraded availability under heavy load.

---

## 13. Best Practices

- Watch query logs closely for repeated similar query patterns
- Use fetch joins deliberately for known list plus relation access patterns
- Consider batch fetching for cases a fetch join does not fit well
- Add distinct alongside a fetch join on one to many collections
- Write tests asserting on actual query counts for critical endpoints

### Key Takeaway

1. The N plus one problem turns one query into N additional ones
2. It comes from naive lazy access inside a loop over parent rows
3. Fetch joins solve it by combining everything into one query
4. Batch fetching offers an alternative fix for harder to join cases

