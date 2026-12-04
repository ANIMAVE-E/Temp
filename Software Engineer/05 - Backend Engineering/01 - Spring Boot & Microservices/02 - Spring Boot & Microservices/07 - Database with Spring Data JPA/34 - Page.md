# Page

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-page

*Page is the Spring Data interface wrapping a page of content together with full pagination metadata like total count.*

![Page interface content plus metadata total count included](../images/spring-boot-microservices-a-to-z-page/1787573854440-400974359.png)

---

## 1. What is Page?

Page is the return type produced by a paginated findAll call on a PagingAndSortingRepository or JpaRepository.

It carries both the actual content for the requested page and metadata describing the full result set.

That metadata includes total elements total pages and whether a next or previous page exists.

> 💡 **Definition**
> 
> Page is the Spring Data interface returning both paged content and full pagination metadata including total counts.

---

## 2. Why Page Matters

A UI showing page numbers or a total result count needs more than just the raw content for one page.

### What Page gives you

- The actual content for the requested page
- A total element count across the entire result set
- A total page count derived from size and total elements
- Convenience methods like hasNext and hasPrevious
- Everything a paginated UI typically needs in one object

---

## 3. Analogy: The Page Number Printed On A Book

Think of Page like a page number printed on a book that also tells the reader the total number of pages.

> 💡 **Analogy**
> 
> Knowing only the current page number leaves a reader without context. Knowing the total page count too gives full context at a glance.

![Page number printed on a book also says total pages full context at a glance](../images/spring-boot-microservices-a-to-z-page/1787573855417-504843723.png)

---

## 4. Core Concepts

A handful of methods make up the Page interface.

- getContent returning the actual list for the current page
- getTotalElements and getTotalPages exposing overall counts
- hasNext and hasPrevious describing navigation state
- getNumber and getSize describing the current request itself

![Get content returns the list get total elements get total pages has next has previous](../images/spring-boot-microservices-a-to-z-page/1787573855578-51264634.png)

---

## 5. How It Works

Calling findAll with a Pageable on a supporting repository triggers two queries internally.

One fetches the actual page content and another counts the total matching rows. Both results get combined into a single Page object.

![Find all returns a page count query runs alongside metadata attached to content](../images/spring-boot-microservices-a-to-z-page/1787573855679-447384714.png)

---

## 6. Architecture & Components

Page sits at the intersection of the content query and a separate count query.

- The content query fetching the actual rows for the page
- The count query calculating total matching elements
- The Page wrapper combining both results together
- Convenience metadata derived from those two query results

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

Fetching and inspecting a Page result.

**java**

```java
Page<Product> page = productRepository.findAll(PageRequest.of(0, 20));
List<Product> products = page.getContent();
long totalElements = page.getTotalElements();
int totalPages = page.getTotalPages();
```

---

## 9. Advanced Concepts

The extra count query behind every Page result adds measurable overhead especially on very large tables.

Slice avoids that overhead entirely by skipping the count query and only checking whether one more page exists beyond the current one.

![Count query adds overhead slice avoids it when unneeded](../images/spring-boot-microservices-a-to-z-page/1787573855776-950914449.png)

---

## 10. Practical / Real-World Usage

A frontend reading totalPages from a Page of Product to render page number buttons is a very common real world integration pattern.

![Page of product from listing frontend reads total pages renders page number buttons](../images/spring-boot-microservices-a-to-z-page/1787573855932-463415857.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Slow response on large tables | Count query running on every single page request | Switch to Slice when a total count is not needed |
| Total pages appear incorrect | Page size changed without recalculating expectations | Recompute expected totals against the current page size |
| Empty content on a valid page number | Underlying data changed reducing the total between requests | Handle empty content gracefully on the client side |
| NullPointerException on Page methods | Page object itself null due to a failed or skipped query | Ensure the repository call returns a Page instance |

> **Note**
> 
> getTotalPages is calculated from getTotalElements divided by the requested page size and rounded up.

---

## 12. Testing, Performance & Security

### Testing

Test Page results across several pages confirming content total elements and total pages all stay accurate.

### Performance

Prefer Slice over Page whenever the UI does not display a total count or total page number.

### Security

Cap the maximum page size accepted from clients to prevent an oversized request from straining the database.

---

## 13. Best Practices

- Use Page whenever a total count is needed
- Switch to Slice when only next page navigation matters
- Cap the maximum page size accepted from client input
- Cache total counts where accuracy tolerance allows it
- Handle empty Page content gracefully on the client side

### Key Takeaway

1. Page wraps content together with full pagination metadata
2. It runs a separate count query alongside the content query
3. Its extra overhead makes Slice a lighter alternative when unneeded
4. It remains the standard choice whenever total counts matter

