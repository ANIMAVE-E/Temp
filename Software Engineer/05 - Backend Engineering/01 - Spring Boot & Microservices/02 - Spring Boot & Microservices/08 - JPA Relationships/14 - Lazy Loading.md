# Lazy Loading

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-lazy-loading

*Lazy Loading defers fetching related data until the exact moment it is accessed rather than loading it upfront.*

![Lazy loading data fetched on first access proxy stands in until then](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577828329-411649313.png)

---

## 1. What is Lazy Loading?

Lazy loading is the mechanism behind FetchType.LAZY that defers fetching related data.

Instead of the real related entity a lightweight proxy object gets returned in its place.

That proxy only triggers a real database query the moment one of its methods is called.

> 💡 **Definition**
> 
> Lazy Loading defers fetching related data until it is first accessed. A proxy object acts as a placeholder until then.

---

## 2. Why Lazy Loading Matters

Loading every related entity eagerly regardless of whether it is needed wastes real resources.

### What understanding lazy loading gives you

- Reduced unnecessary data transfer for relationships rarely used
- A clear mental model for why some fields fail outside a session
- The ability to reason about proxy behavior confidently
- Insight into a very common real world exception type
- A foundation for tuning performance across large object graphs

---

## 3. Analogy: Streaming Instead Of Downloading

Think of lazy loading like streaming a video instead of downloading the whole file first. Content loads as it is watched.

> 💡 **Analogy**
> 
> A full download wastes bandwidth on parts never watched. Streaming loads exactly what gets consumed and nothing more.

![Streaming instead of downloading content loads as you watch nothing wasted upfront](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577828907-639730289.png)

---

## 4. Core Concepts

A handful of ideas describe the actual mechanics behind lazy loading.

- A Hibernate proxy object standing in for the real entity
- An active persistence context session required to resolve it
- LazyInitializationException thrown once that session is closed
- Real data loaded and cached the first time it is accessed

![Hibernate proxy object session must stay open lazy initialization exception if closed](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577829143-451377359.png)

---

## 5. How It Works

When a lazy relationship is loaded a proxy object is returned instead of the actual related entity.

The first genuine method call on that proxy triggers the real query. From then on the loaded data is cached on the proxy itself.

![Proxy returned instead of real object first method call triggers query real data loaded then cached](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577829240-1829840.png)

---

## 6. Architecture & Components

Lazy loading depends entirely on an active persistence context to resolve a proxy.

- The proxy object generated for the lazy relationship
- The active session or persistence context resolving it
- The triggered query fired on first real access
- The cached loaded value stored on the resolved proxy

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

Accessing a lazy relationship correctly inside an active transaction.

**java**

```java
@Transactional
public String getDepartmentName(Long employeeId) { Employee employee = employeeRepository.findById(employeeId).orElseThrow(); return employee.getDepartment().getName(); // triggers the lazy load here
}
```

---

## 9. Advanced Concepts

The open session in view pattern extends the session lifetime through the entire web response cycle.

This lets lazy relationships be accessed safely even inside a view layer rendering step long after the original transaction ended.

![Open session in view pattern extends session through the response](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577829387-481482271.png)

---

## 10. Practical / Real-World Usage

A controller accessing a lazy field after the session already closed producing the classic LazyInitializationException is one of the most common real world JPA errors.

![Controller accesses lazy field session already closed classic lazy initialization exception](../images/spring-boot-microservices-a-to-z-lazy-loading/1787577829484-457803375.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| LazyInitializationException thrown | Lazy field accessed after the session already closed | Fetch the needed data inside the active transaction instead |
| Unexpected extra query in the service layer | Lazy relationship silently triggered without realizing it | Use a fetch join deliberately if eager access is needed |
| Serialization failure on a lazy field | JSON library attempting to serialize an unresolved proxy | Fetch or map the needed data before returning it from the layer |
| Performance regression after switching to LAZY | Many individual lazy loads triggered instead of one combined query | Use a fetch join or batch fetching to consolidate the queries |

> **Note**
> 
> The open session in view pattern is convenient but can hide performance issues. Many teams disable it deliberately for that reason.

---

## 12. Testing, Performance & Security

### Testing

Test lazy field access both inside and outside an active transaction to confirm the expected behavior in each case.

### Performance

Lazy loading avoids unnecessary upfront data transfer but naive access patterns can quickly reintroduce the N plus one problem.

### Security

Avoid returning unresolved lazy proxies directly from a service layer where a caller might trigger unexpected additional queries.

---

## 13. Best Practices

- Access lazy fields only inside an active transaction or session
- Fetch needed lazy data explicitly before returning from a service method
- Use fetch joins deliberately rather than relying on many individual lazy loads
- Consider disabling open session in view where it hides real performance issues
- Map entities to DTOs inside the transaction to avoid serialization surprises

### Key Takeaway

1. Lazy loading defers fetching related data until first genuine access
2. A proxy object stands in for the real entity until then
3. Accessing lazy data outside an active session throws an exception
4. Naive lazy access at scale can reintroduce the N plus one problem

