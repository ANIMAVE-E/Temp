# PagingAndSortingRepository

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-pagingandsortingrepository

*PagingAndSortingRepository extends CrudRepository adding built in support for fetching results one page at a time in a chosen order.*

![PagingAndSortingRepository adds paging and sorting extends crud repository](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292957848-941288893.png)

---

## 1. What is PagingAndSortingRepository?

PagingAndSortingRepository sits between CrudRepository and JpaRepository in the interface hierarchy.

It adds overloaded findAll methods accepting Pageable or Sort parameters on top of the base CRUD methods.

This is the interface to reach for whenever a large result set needs to be browsed in manageable chunks.

> 💡 **Definition**
> 
> PagingAndSortingRepository extends CrudRepository with findAll overloads supporting pagination and sorting.

---

## 2. Why PagingAndSortingRepository Matters

Loading an entire large table into memory at once is rarely practical or safe.

### What PagingAndSortingRepository gives you

- Built in pagination without writing manual limit and offset logic
- Consistent sorting support across every repository method
- A Page result carrying both content and total count metadata
- Protection against accidentally loading unbounded result sets
- A clean building block for search and listing endpoints

---

## 3. Analogy: The Book Catalog With Pages

Think of it like a book catalog split into pages sorted by title or date. Nobody has to scroll through the entire collection at once.

> 💡 **Analogy**
> 
> A well organized catalog lets a visitor browse comfortably a page at a time. That is exactly what paging accomplishes for query results.

![Book catalog with pages sorted by title or date browse without overload](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292958288-760282598.png)

---

## 4. Core Concepts

A small number of methods define the entire pagination and sorting contract.

- findAll accepting a Pageable for paged results
- findAll accepting a Sort for ordered unpaged results
- A returned Page object wrapping content and metadata
- Total element and total page counts included automatically

![Find all with pageable find all with sort returns a page object](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292958352-763723486.png)

---

## 5. How It Works

A repository extending PagingAndSortingRepository gains the overloaded findAll methods automatically.

Passing a Pageable parameter into one of them returns a Page result already sliced and sorted according to that request.

![Interface extends it pageable passed as parameter page result returned](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292958496-324799457.png)

---

## 6. Architecture & Components

It works closely with the Pageable Sort and Page abstractions Spring Data provides.

- The Pageable interface describing page number and size
- The Sort object describing ordering criteria
- The Page object returned carrying content and metadata
- The underlying count query used to compute total elements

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

A ProductRepository fetching a sorted page of results.

**java**

```java
public interface ProductRepository extends PagingAndSortingRepository<Product, Long> {
} Pageable pageable = PageRequest.of(0, 20, Sort.by("price").ascending());
Page<Product> page = productRepository.findAll(pageable);
```

---

## 9. Advanced Concepts

A Page includes a total count query executed alongside the actual content query which adds extra database load.

Slice avoids that extra count query entirely and instead only checks whether a next page exists making it cheaper for simple next page navigation.

![Page includes total count slice skips the count query](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292958557-763107220.png)

---

## 10. Practical / Real-World Usage

A ProductRepository returning a paged listing with a page size of twenty sorted by price ascending is a very common real world listing pattern.

![ProductRepository paged listing page size twenty sorted by price ascending](../images/spring-boot-microservices-a-to-z-pagingandsortingrepository/1787292958613-366782403.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Slow listing endpoint under load | Extra count query running on every page request | Switch to Slice where a total count is not needed |
| Wrong sort order returned | Sort property name does not match the entity field name | Use the exact field name expected by the entity |
| Empty page returned unexpectedly | Requested page number beyond the available total pages | Validate the requested page number against total pages first |
| IllegalArgumentException on PageRequest | Negative page number or zero page size passed in | Validate pagination parameters before constructing PageRequest |

> **Note**
> 
> Page numbers in Spring Data are zero indexed so the very first page is requested as page zero.

---

## 12. Testing, Performance & Security

### Testing

Test paged results across multiple pages confirming content ordering and total counts stay accurate throughout.

### Performance

Prefer Slice over Page whenever the total count is not displayed to avoid an unnecessary extra query.

### Security

Always cap the maximum allowed page size to prevent a client from requesting an excessively large page.

---

## 13. Best Practices

- Use PagingAndSortingRepository for any endpoint listing many rows
- Cap the maximum page size accepted from client input
- Prefer Slice over Page when a total count is unnecessary
- Validate sort property names against the actual entity fields
- Keep page size and sort defaults consistent across similar endpoints

### Key Takeaway

1. PagingAndSortingRepository adds paged and sorted findAll methods
2. It returns a Page object carrying content and total metadata
3. Slice offers a cheaper alternative when a total count is unneeded
4. It sits between CrudRepository and JpaRepository in the hierarchy

