# Query Parameters

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-query-parameters

*Path Variables covered identifying a specific resource directly in the URL. This topic covers the other common way extra information rides along with a request without ever changing which resource is being addressed.*

![A query string carrying status and limit narrowing the returned result](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415318-861387198.png)

---

## 1. What are Query Parameters?

Query parameters are optional key value pairs appended to a URL after a question mark used to filter sort or paginate a request without changing which resource or collection the URL itself identifies.

> 💡 **Definition**
> 
> A query parameter is an optional key value pair appended to a URL after a question mark that adjusts how a request is processed such as filtering sorting or paginating without changing the underlying resource the URL addresses.

---

## 2. Why Do We Need Them?

A collection endpoint like listing orders needs a way to narrow or reshape the results without needing a separate URL for every possible combination of filters.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Store Filters**
> 
> A full store catalog holds everything in stock. Applying a size filter and a color filter narrows that same catalog down to exactly the items a shopper wants to see without changing what the store itself sells. Query parameters work the same way. The underlying collection stays exactly the same while the parameters shape which slice of it a particular request receives back.

![A full store catalog narrowed by size and color filters into a smaller selection](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415603-779503993.png)

---

## 4. Core Concepts

- Filtering narrows a collection down based on some field's value
- Sorting controls the order results come back in
- Pagination limits how many results come back at once and which page of them

![Filtering sorting and pagination all being optional query parameter use cases](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415662-449278761.png)

---

## 5. How It Works

The portion of a URL after the question mark is the query string which gets split first on ampersands into individual pairs and then on equals signs into a key and a value.

![A query string split on ampersand and then on equals into key value pairs](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415719-470911359.png)

---

## 6. Architecture & Components

Because query parameters never change resource identity two requests to the exact same path with different query parameters are still considered the same resource shaped differently rather than two entirely different resources.

![Query parameters never changing resource identity leaving the same resource with a different view](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415780-542315663.png)

---

## 7. Setup & Configuration

No extra setup is required. Query parameters are read through RequestParam covered directly in the next topic of this module.

---

## 8. Basic Implementation

**text**

```text
GET /orders?status=shipped&page=2
```

---

## 9. Advanced Concepts

The same key can appear more than once in a query string to represent a multi value filter such as status appearing twice to match either of two different statuses at once which the next topic covers how to bind correctly.

---

## 10. Practical / Real-World Usage

![A query string filtering by status and paginating to page 2 of shipped orders](../images/spring-boot-microservices-a-to-z-query-parameters/1787212415838-662038011.png)

Nearly every real collection endpoint in a production API relies on a combination of filtering sorting and pagination query parameters exactly like this example.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Query parameter appears to have no effect | No RequestParam was declared to read it in the controller method |
| Special characters break the query string | The value was not properly URL encoded before being appended |
| Only the last value of a repeated key is used | The parameter was bound to a single value type instead of a collection |
| Filter behaves inconsistently between environments | Different default values were assumed on the client and server sides |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests can attach query parameters directly to verify filtering sorting and pagination all behave correctly together.

### 12.2 Performance

A well designed pagination query parameter prevents an endpoint from ever returning an unbounded result set which is a genuine performance safeguard for any collection that can grow large.

### 12.3 Security

A filter query parameter feeding directly into a database query without proper handling risks injection exactly like any other untrusted input and deserves the same care covered in the earlier Validated topic.

---

## 13. Best Practices

- Use query parameters for anything optional that shapes rather than identifies a resource
- Always enforce a sensible default and maximum for any pagination limit parameter
- Document every supported query parameter clearly for API consumers
- Validate filter values the same way any other user supplied input is validated

### Key Takeaway

1. Query parameters filter sort and paginate without changing resource identity
2. A query string splits first on ampersands and then on equals into key value pairs
3. The same key can repeat to represent a multi value filter
4. Pagination limits protect an endpoint from ever returning an unbounded result set

