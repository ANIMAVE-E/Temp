# Path Variables

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-path-variables

*URL Mapping covered the curly brace syntax that captures a value out of a path without stopping to ask what that value is meant to represent in a well designed API. This topic covers that design question directly.*

![The number 5 in orders 5 identifying one specific resource as a path variable](../images/spring-boot-microservices-a-to-z-path-variables/1787212073122-553831626.png)

---

## 1. What is a Path Variable?

A path variable is a value embedded directly inside a URL path that identifies a specific resource rather than describing an optional filter or setting.

> 💡 **Definition**
> 
> A path variable is a segment of a URL path that identifies a specific resource or a specific position in a resource hierarchy as opposed to a query parameter which conventionally filters sorts or paginates a collection.

---

## 2. Why Do We Need Them?

REST API design conventionally treats a URL as identifying a resource. A path variable is exactly how a single resource inside a larger collection gets its own addressable location.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A House Number On A Street**
> 
> A street address without a house number only narrows things down to a whole street. Adding the house number identifies exactly one specific house on that street with nothing left ambiguous. A path variable plays that exact same role. Orders alone identifies the whole collection. Orders slash five identifies exactly one specific order inside that collection.

![A street address narrowed down to one specific house by its house number mirroring a path variable identifying one resource](../images/spring-boot-microservices-a-to-z-path-variables/1787212073584-255899119.png)

---

## 4. Core Concepts

Nested path variables let a URL express an entire resource hierarchy directly rather than a flat unrelated list of identifiers.

![orders id items itemId identifying a resource hierarchy rather than acting as optional filtering](../images/spring-boot-microservices-a-to-z-path-variables/1787212073642-398001869.png)

---

## 5. How It Works

A path variable identifies a resource while a query parameter filters or sorts a collection and choosing correctly between the two is a genuine API design decision rather than an arbitrary syntax choice.

![A path variable identifying a resource compared to a query parameter filtering or sorting a collection](../images/spring-boot-microservices-a-to-z-path-variables/1787212073696-670815892.png)

---

## 6. Architecture & Components

A nested resource hierarchy expressed through multiple path variables communicates ownership directly in the URL itself which the next few topics in this module build on when binding those values in a controller method.

![customers cid orders oid expressing a nested resource hierarchy with ownership expressed directly in the path](../images/spring-boot-microservices-a-to-z-path-variables/1787212073752-646782448.png)

---

## 7. Setup & Configuration

No extra setup is required. Path variables are declared directly on a mapping annotation covered in the URL Mapping topic.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders/{id}")
public Order getOrder(@PathVariable Long id) { }
```

---

## 9. Advanced Concepts

A path variable that is optional rather than always required is usually a sign it should be a query parameter instead since a path variable is conventionally expected to always be present for a request to make sense at all.

---

## 10. Practical / Real-World Usage

![A users username path producing a readable shareable bookmarkable link](../images/spring-boot-microservices-a-to-z-path-variables/1787212073815-854548673.png)

A profile page URL built around a readable username path variable rather than an opaque internal identifier produces a link that is both shareable and immediately understandable to a human reading it.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| A filter was implemented as a path variable and now feels awkward | That value should have been a query parameter instead since it is optional |
| Nested resource URL never matches | A parent path variable segment is missing from the actual mapping pattern |
| Identifier appears twice with different meaning across endpoints | Path variable naming was not kept consistent across related endpoints |
| 404 on a resource that should exist | The captured path variable value does not correspond to any real resource |

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests should cover both a valid identifier and a unknown one to confirm the endpoint behaves correctly in both cases.

### 12.2 Performance

Path variable extraction costs nothing measurable and happens as part of the same matching process in the URL Mapping topic.

### 12.3 Security

A path variable identifying a resource must still be checked against the caller's actual permissions since a predictable identifier scheme makes it easy for a malicious caller to simply try adjacent values.

---

## 13. Best Practices

- Use a path variable for anything identifying a specific resource rather than an optional setting
- Use a query parameter for filtering sorting and pagination instead
- Keep path variable naming consistent across every related endpoint in an API
- Always authorise a path variable identified resource rather than trusting the identifier alone

### Key Takeaway

1. A path variable identifies a specific resource rather than describing an optional filter
2. Nested path variables express a resource hierarchy directly in the URL itself
3. A optional value usually belongs as a query parameter instead
4. Authorisation still applies to a resource identified through a path variable exactly like any other

