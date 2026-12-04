# Pagination

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-pagination-m40

*Pagination breaks a large result set into smaller pages so a single request never has to load everything at once.*

![A full result set with one page being requested and returned resulting in a fast response](../images/spring-boot-microservices-a-to-z-pagination-m40/1788694677877-757138429.png)

---

## 1. What is Pagination?

Pagination splits a large set of results into fixed size pages that a client requests one at a time.

Without it an endpoint might try to load and serialize an entire table for a single request.

The previous two topics in this module focused on writes. Pagination brings the focus back to reads at real scale.

Spring Data provides built in support for pagination through the Pageable and Page abstractions.

Choosing the right pagination style also affects database performance not just response payload size.

> 💡 **Definition**
> 
> Pagination is a technique that returns a large result set in smaller fixed size pages instead of returning every row in a single request.

---

## 2. Why Pagination Matters

A table with millions of rows would produce an enormous and unusable response without pagination.

Pagination keeps both response size and database work bounded regardless of total data volume.

### What Pagination Provides

- Predictable response size regardless of total table size
- Lower memory usage on both server and client
- Faster individual responses since only a slice of data is fetched
- A natural way for clients to browse through large result sets

---

## 3. Analogy: A Phone Book Delivered Chapter By Chapter

Handing someone the entire phone book when they only need one page wastes effort on both sides.

> 💡 **Analogy**
> 
> A massive phone book covering an entire city does not need to be handed over cover to cover for someone looking up one name. A much better approach hands over just the relevant chapter or page containing the names they actually care about right now. Pagination treats a large database table the exact same way. Instead of returning every row at once the server hands back one bounded page and lets the client ask for the next page only if it is actually needed.

![An entire phone book with one chapter requested and handed over so the reader gets exactly what they need](../images/spring-boot-microservices-a-to-z-pagination-m40/1788694678529-682035713.png)

---

## 4. Core Concepts

Spring Data pagination is built around a small set of core types.

### 4.1 Pageable

A Pageable instance describes which page to fetch how large each page should be and how results should be sorted.

### 4.2 Page And Slice

A Page includes the total count of matching rows while a Slice only knows whether a next page exists which avoids an extra counting query.

### 4.3 Offset Pagination

Offset pagination skips a number of rows before returning the next page using OFFSET and LIMIT under the hood.

### 4.4 Keyset Pagination

Keyset pagination uses the last seen value of a sorted column to fetch the next page directly without skipping any rows.

---

## 5. How It Works

A typical paginated request flows through the same general steps.

1. A client requests a specific page number and page size
2. The repository translates that request into a Pageable object
3. Spring Data builds a query applying the correct offset or keyset condition and limit
4. The database returns only the rows belonging to that one page
5. A Page or Slice wraps the results along with paging metadata
6. The client uses that metadata to request the next page when needed

---

## 6. Architecture & Components

A handful of pieces work together to implement pagination end to end.

- PagingAndSortingRepository or JpaRepository exposing paginated finder methods
- The Pageable parameter describing the requested page
- The underlying SQL LIMIT and OFFSET or keyset filter clause
- Response metadata describing total pages or whether more results exist

| Offset Pagination | Keyset Pagination |
|---|---|
| Simple to implement with built in support | Requires a stable sort key to build on |
| Gets slower on very deep pages | Stays fast regardless of how deep the page is |
| Good fit for small to medium result sets | Good fit for very large or infinite scrolling result sets |

---

## 7. Setup & Configuration

No special configuration file entry is needed since pagination support is built directly into Spring Data repositories.

**java**

```java
public interface OrderRepository extends JpaRepository<Order, Long> {
    Page<Order> findByStatus(OrderStatus status, Pageable pageable);
}
```

Any repository extending JpaRepository automatically gains this kind of paginated finder method support for free.

---

## 8. Basic Implementation

A controller method typically accepts page and size parameters directly from the request.

**java**

```java
@GetMapping("/orders")
public Page<Order> listOrders(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(defaultValue = "20") int size) {
    Pageable pageable = PageRequest.of(page, size, Sort.by("createdAt").descending());
    return orderRepository.findByStatus(OrderStatus.OPEN, pageable);
}
```

PageRequest bundles the page number size and sort order into a single Pageable that the repository method consumes directly.

---

## 9. Advanced Concepts

Two refinements matter once pagination needs to scale to very large tables.

### 9.1 Avoiding Deep Offset Pagination

A very high page number forces the database to skip an enormous number of rows before returning results which gets progressively slower.

### 9.2 Switching To Keyset Pagination

Filtering on the last seen sort value instead of an offset keeps query cost roughly constant no matter how deep a client pages.

---

## 10. Practical / Real-World Usage

Picture an admin dashboard where support staff occasionally page very deep into an old order history.

- Offset pagination works fine for the first few pages that most users actually visit
- Deep pages far into the history noticeably slow down as OFFSET grows large
- The team switches the history view to keyset pagination using the order creation timestamp
- Even very deep pages return with consistent fast response times

---

## 11. Error Handling & Troubleshooting

Pagination issues usually surface as either slow deep pages or inconsistent results.

| Problem | Likely Cause | Fix |
|---|---|---|
| Deep pages get progressively slower | Offset pagination is skipping an enormous number of rows | Switch to keyset pagination for very deep browsing |
| Duplicate or missing rows appear across pages | The sort order is not stable between requests | Sort by a unique stable column such as an id or timestamp |
| Total count query slows down every request | Page is being used when a Slice would be sufficient | Switch to Slice when the exact total count is not actually needed |

> **Note**
> 
> A missing stable sort column is the most common hidden cause of duplicate or skipped rows across pages.

---

## 12. Testing Performance & Security

### Testing

Test pagination boundaries directly including the first page the last page and an empty results scenario.

### Performance

Keyset pagination should replace offset pagination for any table expected to grow into millions of rows.

### Security

Always cap the maximum allowed page size so a client cannot request an unreasonably large page in one call.

---

## 13. Best Practices

- Always sort by a stable unique column when paginating
- Cap the maximum page size a client is allowed to request
- Prefer Slice over Page when an exact total count is unnecessary
- Switch to keyset pagination for tables expected to grow very large
- Return clear paging metadata so clients can navigate reliably

### Key Takeaway

1. Pagination bounds both response size and database work per request
2. Pageable Page and Slice give Spring Data built in pagination support
3. Offset pagination is simple but slows down on very deep pages
4. Keyset pagination stays fast for very large tables and deep browsing

