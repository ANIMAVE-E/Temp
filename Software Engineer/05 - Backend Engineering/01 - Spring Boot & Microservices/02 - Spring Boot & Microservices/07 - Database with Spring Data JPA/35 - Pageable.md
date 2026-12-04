# Pageable

*Spring Boot & Microservices › Database with Spring Data JPA*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-7-database-with-spring-data-jpa/spring-boot-microservices-a-to-z-pageable

*Pageable is the Spring Data interface describing exactly which page a caller wants including its number size and sort order.*

![Pageable interface describes the request page number size and sort](../images/spring-boot-microservices-a-to-z-pageable/1787574052050-295570456.png)

---

## 1. What is Pageable?

Pageable is the request side counterpart to the Page response type.

It bundles together the page number the page size and an optional Sort into a single object passed into a repository method.

The most common concrete implementation is PageRequest constructed through its static of factory method.

> 💡 **Definition**
> 
> Pageable is the request object describing page number page size and sort order for a paginated query.

---

## 2. Why Pageable Matters

Every paginated query needs a clean way to express exactly what page is being requested.

### What Pageable gives you

- A single object bundling page number size and sort
- A consistent parameter type across every paginated method
- Easy construction through the PageRequest factory method
- Natural integration with Spring MVC controller parameters
- A clean abstraction hiding manual limit and offset math

---

## 3. Analogy: The Order Ticket At A Counter

Think of Pageable like an order ticket handed to a counter. It states exactly what is wanted and gets fulfilled precisely.

> 💡 **Analogy**
> 
> A vague request leaves room for confusion. A precise ticket removes any ambiguity about what gets served back.

![Order ticket at a counter states exactly what is wanted fulfilled precisely](../images/spring-boot-microservices-a-to-z-pageable/1787574052670-83168462.png)

---

## 4. Core Concepts

A handful of ideas cover how Pageable is typically constructed and used.

- PageRequest.of taking a page number and page size
- An optional Sort attached for ordering the results
- Passed directly as a method parameter on a repository
- Automatically resolved from HTTP requests in Spring MVC

![Page request of number size optional sort attached passed as a method parameter](../images/spring-boot-microservices-a-to-z-pageable/1787574052768-978553252.png)

---

## 5. How It Works

The caller builds a Pageable describing exactly what page is desired.

That object gets passed into a repository method and the query is shaped accordingly using its page size offset and sort details.

![Pageable built by caller passed into repository method query shaped accordingly](../images/spring-boot-microservices-a-to-z-pageable/1787574052924-229037146.png)

---

## 6. Architecture & Components

Pageable sits on the request side feeding directly into query construction.

- The Pageable interface itself describing the request
- PageRequest as its most common concrete implementation
- The attached Sort for ordering criteria
- Spring MVC's automatic Pageable resolver for controllers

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

Building a Pageable with a page size and sort combined.

**java**

```java
Pageable pageable = PageRequest.of(0, 10, Sort.by("name").ascending());
Page<Product> page = productRepository.findAll(pageable);
```

---

## 9. Advanced Concepts

Pageable.unpaged returns a special instance representing no pagination at all.

It acts as an escape hatch letting a method accept a Pageable parameter while still returning every matching row when pagination is not desired.

![Unpaged returns everything escape hatch from pagination](../images/spring-boot-microservices-a-to-z-pageable/1787574053160-761428119.png)

---

## 10. Practical / Real-World Usage

Building a first page ten item sorted request in a single line through PageRequest.of is a typical real world usage pattern.

![Page request of zero ten sort first page ten items sorted one line request object](../images/spring-boot-microservices-a-to-z-pageable/1787574053315-188441370.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| IllegalArgumentException on PageRequest | Negative page number or zero or negative page size supplied | Validate pagination input before constructing PageRequest |
| Unexpected full result set returned | Pageable.unpaged used unintentionally | Confirm the intended paged request is being constructed |
| Sort not applying inside a Pageable | Sort not attached during PageRequest construction | Pass the Sort argument directly into PageRequest.of |
| Pageable parameter not resolved in a controller | Spring MVC Pageable resolver not enabled or configured | Enable Spring Data web support for automatic resolution |

> **Note**
> 
> Spring MVC can automatically resolve a Pageable controller parameter from query string page size and sort request parameters.

---

## 12. Testing, Performance & Security

### Testing

Test repository methods with a variety of Pageable inputs confirming page content and sort order behave correctly.

### Performance

A reasonable page size keeps both query execution and payload transfer efficient for every request.

### Security

Always validate and cap client supplied page size to prevent an excessively large request.

---

## 13. Best Practices

- Cap the maximum page size accepted from any Pageable input
- Attach a Sort whenever consistent ordering is required
- Use Pageable.unpaged deliberately and rarely, never by accident
- Enable Spring Data web support for automatic controller resolution
- Keep default page size and sort consistent across similar endpoints

### Key Takeaway

1. Pageable describes the requested page number size and sort
2. PageRequest is its most commonly used concrete implementation
3. It gets passed into repository methods to shape the query
4. Pageable.unpaged offers a deliberate opt out from pagination

