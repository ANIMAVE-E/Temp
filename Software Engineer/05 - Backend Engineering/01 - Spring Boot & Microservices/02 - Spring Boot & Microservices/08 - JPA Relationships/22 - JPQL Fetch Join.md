# JPQL Fetch Join

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-jpql-fetch-join

*A JPQL Fetch Join uses the JOIN FETCH clause to load a parent entity and its related data together in a single query.*

![Join fetch clause loads parent and related in one query written directly in jpql](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579219929-621555139.png)

---

## 1. What is a JPQL Fetch Join?

A fetch join is written directly inside a JPQL query using the JOIN FETCH keywords.

It behaves like a regular join for filtering purposes but also populates the related association eagerly for the returned entities.

This is the most direct hand written way to solve a known N plus one query pattern.

> 💡 **Definition**
> 
> A JPQL Fetch Join uses JOIN FETCH to load a parent entity together with a related association in a single query.

---

## 2. Why Fetch Joins Matter

Manual control over exactly what a query fetches is sometimes clearer than relying on annotation based configuration.

### What fetch joins give you

- A direct fix for a specific known N plus one pattern
- Full control expressed right inside the query text itself
- A single combined SQL query instead of many separate ones
- Compatibility with both derived and explicit Query methods
- A well understood standard JPQL feature every JPA developer knows

---

## 3. Analogy: The Combo Meal

Think of a fetch join like ordering a combo meal instead of separate items. Everything arrives together in one trip to the counter.

> 💡 **Analogy**
> 
> Ordering everything separately means multiple trips back to the counter. A combo meal bundles it all into a single order.

![Combo meal instead of separate orders everything arrives together one trip to the counter](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579220563-96688499.png)

---

## 4. Core Concepts

A handful of ideas cover how a fetch join is written and behaves.

- JOIN FETCH syntax placed directly inside a JPQL query
- Overriding the entity's default fetch type for that query
- DISTINCT often needed to avoid duplicated parent rows
- Available for both single reference and collection associations

![Join fetch syntax overrides the default fetch type distinct needed for collections](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579220703-366883618.png)

---

## 5. How It Works

A JPQL query is written using JOIN FETCH instead of a plain JOIN or no join at all.

The provider translates that into a single SQL join and returns the parent and its related rows together in one combined result.

![Query written with join fetch single sql join generated parent and related rows returned together](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579220806-173114349.png)

---

## 6. Architecture & Components

A fetch join sits entirely inside the JPQL query text itself.

- The JOIN FETCH clause written directly in the query
- The generated single SQL join underneath
- The optional DISTINCT keyword deduplicating parent rows
- The combined result set returned to the caller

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

A repository method using JOIN FETCH to solve a known N plus one pattern.

**java**

```java
@Query("SELECT DISTINCT o FROM Order o JOIN FETCH o.items")
List<Order> findAllWithItems();
```

---

## 9. Advanced Concepts

Fetch joining a collection association can produce a cartesian style multiplication where the parent row appears once per related row.

Adding DISTINCT to the query removes those duplicate parent rows from the final result while still fetching the full collection eagerly.

![Cartesian product on collection joins distinct removes the duplicates](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579220905-938441933.png)

---

## 10. Practical / Real-World Usage

Writing SELECT o FROM Order o JOIN FETCH o.items replaces the classic N plus one pattern with a single combined query and is a very common real world fix.

![Select o from order o join fetch o items one query replaces n plus one direct fix for the classic problem](../images/spring-boot-microservices-a-to-z-jpql-fetch-join/1787579220988-688142708.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Duplicate parent rows in the result | Collection fetch join producing a cartesian style multiplication | Add DISTINCT to the query to remove duplicates |
| MultipleBagFetchException thrown | Multiple List collections fetch joined in the same query | Fetch join only one collection or switch a collection to a Set |
| Query returns unexpected fewer results | Inner join semantics excluding parents with no related rows | Use LEFT JOIN FETCH when parents without related rows must be included |
| Pagination not working as expected | Pagination combined incorrectly with a collection fetch join | Avoid pagination directly on a query fetch joining a collection |

> **Note**
> 
> Pagination and collection fetch joins generally do not mix well since the row count no longer matches the actual parent count.

---

## 12. Testing, Performance & Security

### Testing

Test fetch join queries confirming both filtering and eager loading behave correctly with no unexpected duplicates.

### Performance

A well placed fetch join can turn many separate queries into one. This offers a substantial real world performance improvement.

### Security

Fetch join parameters bind safely the same way as any other JPQL query.

---

## 13. Best Practices

- Use fetch joins deliberately for known N plus one patterns
- Add DISTINCT whenever fetch joining a collection association
- Avoid fetch joining more than one collection in the same query
- Avoid combining pagination directly with a collection fetch join
- Use LEFT JOIN FETCH when parents without matches must still appear

### Key Takeaway

1. JOIN FETCH loads a parent and its related data in one query
2. It directly fixes a specific known N plus one query pattern
3. DISTINCT is often needed to avoid duplicated parent rows
4. It does not combine well with pagination on collection fetches

