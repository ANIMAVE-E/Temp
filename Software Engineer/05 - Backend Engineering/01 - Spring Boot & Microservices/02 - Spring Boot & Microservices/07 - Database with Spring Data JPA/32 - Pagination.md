# Pagination

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-pagination

*Pagination splits a large result set into smaller pages fetched one at a time instead of loading everything at once.*

![Pagination concept split results into pages limit and offset underneath](../images/spring-boot-microservices-a-to-z-pagination/1787573466290-297781526.png)

---

## 1. What is Pagination?

Pagination is the general technique of breaking a large query result into fixed size chunks.

In Spring Data JPA this is expressed through a Pageable request describing a page number and page size.

Underneath it all this translates into a LIMIT and OFFSET clause on the actual SQL query.

> 💡 **Definition**
> 
> Pagination is the technique of fetching a large result set in fixed size chunks rather than all at once.

---

## 2. Why Pagination Matters

Loading thousands of rows into memory for a single request wastes resources and slows everything down.

### What pagination gives you

- Predictable memory usage regardless of total table size
- Faster response times for large result sets
- A natural fit for infinite scroll and paged UI listings
- Reduced load on both the application and the database
- A consistent pattern reused across every listing endpoint

---

## 3. Analogy: The Restaurant Menu In Sections

Think of pagination like a restaurant menu split into sections. One section is browsed comfortably at a time.

> 💡 **Analogy**
> 
> A menu printed as a single giant page would overwhelm anyone reading it. Splitting it into sections makes it far easier to digest.

![Restaurant menu in sections one section at a time easier to digest](../images/spring-boot-microservices-a-to-z-pagination/1787573466911-563391978.png)

---

## 4. Core Concepts

A handful of ideas describe how pagination works underneath.

- A page number identifying which chunk to fetch
- A page size defining how many rows each chunk contains
- A total element count often calculated alongside the content
- An offset value calculated automatically from page and size

![Page number and size total elements known offset calculated automatically](../images/spring-boot-microservices-a-to-z-pagination/1787573467082-776825679.png)

---

## 5. How It Works

A Pageable request gets passed into a repository query method.

The provider translates it into a LIMIT and OFFSET clause applied to the underlying SQL returning only the requested subset of rows.

![Pageable passed to query limit offset applied in sql subset of rows returned](../images/spring-boot-microservices-a-to-z-pagination/1787573467182-715216503.png)

---

## 6. Architecture & Components

Pagination touches several layers from the API request down to the actual SQL executed.

- The client request specifying page number and size
- The Pageable object representing that request internally
- The generated LIMIT and OFFSET clause in the SQL
- The Page response carrying content plus pagination metadata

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

A repository method fetching a specific page.

**java**

```java
Pageable pageable = PageRequest.of(2, 20);
Page<Product> page = productRepository.findAll(pageable);
```

---

## 9. Advanced Concepts

Deep offset based pagination gets slower as the page number grows since the database must still scan past every skipped row.

Keyset pagination offers an alternative approach that avoids this cost by filtering on the last seen value instead of skipping rows.

![Deep offset pagination slow keyset pagination as alternative](../images/spring-boot-microservices-a-to-z-pagination/1787573467285-31522450.png)

---

## 10. Practical / Real-World Usage

Fetching page three of a product listing with twenty items per page is a typical everyday pagination example. It skips the first sixty rows entirely.

![Product listing page three twenty items per page sixty rows skipped](../images/spring-boot-microservices-a-to-z-pagination/1787573467422-335399856.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Slow response on high page numbers | Deep offset pagination scanning past many skipped rows | Consider keyset pagination for very deep pages |
| Empty page returned unexpectedly | Requested page beyond the available total pages | Validate the page number against total pages first |
| Inconsistent results across pages | Underlying data changing between page requests | Apply a stable sort order to keep results consistent |
| Excessive load from oversized page size | Client requesting an unreasonably large page size | Cap the maximum allowed page size on the server |

> **Note**
> 
> Always apply a stable consistent sort order alongside pagination to avoid rows shifting unexpectedly between pages.

---

## 12. Testing, Performance & Security

### Testing

Test pagination across multiple pages confirming content and total counts remain accurate and consistent.

### Performance

Deep offset pagination degrades with page depth so consider keyset pagination for very large datasets.

### Security

Always cap the maximum page size accepted from client input to prevent resource exhaustion.

---

## 13. Best Practices

- Cap the maximum page size accepted from any client request
- Always apply a stable sort order alongside pagination
- Consider keyset pagination for very deep or high volume listings
- Validate requested page numbers against actual total pages
- Keep pagination defaults consistent across similar endpoints

### Key Takeaway

1. Pagination fetches results in fixed size chunks rather than all at once
2. It translates into a LIMIT and OFFSET clause under the hood
3. Deep offset pagination slows down as page depth increases
4. Keyset pagination offers a faster alternative for very deep pages

