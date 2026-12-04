# URL Mapping

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-url-mapping

*Every mapping annotation covered so far in this module matched on HTTP method together with a path. This topic zooms into that path half specifically and covers exactly how flexible a URL pattern can be.*

![An orders id pattern matched against an incoming request selecting the correct handler](../images/spring-boot-microservices-a-to-z-url-mapping/1787211912832-120776185.png)

---

## 1. What is URL Mapping?

URL mapping is the pattern language Spring MVC uses to match an incoming request path against a controller method's declared path supporting exact segments variable segments and wildcards together.

> 💡 **Definition**
> 
> URL mapping is the pattern matching mechanism behind every path a mapping annotation declares supporting exact literal segments named path variables single segment wildcards and multi segment wildcards all in the same pattern.

---

## 2. Why Do We Need Flexible URL Mapping?

A real API rarely maps every single URL to its own exact string. Identifiers vary resource hierarchies nest and static content lives at arbitrary depths which all demand a pattern language rather than plain string equality.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Stencil With A Blank**
> 
> A stencil with one blank space lets any word fill that specific spot while every other letter around it still has to match exactly. Nothing else about the stencil bends. A URL pattern with a path variable works the same way. The rest of the path has to match exactly while that one placeholder happily accepts whatever value the actual request carries in that spot.

![A stencil with one blank accepting any word while the rest must match exactly](../images/spring-boot-microservices-a-to-z-url-mapping/1787211913152-450534877.png)

---

## 4. Core Concepts

- An exact literal path segment must match character for character
- A path variable segment written as curly braces around a name captures whatever value sits in that position
- A single asterisk matches exactly one path segment of any content
- A double asterisk matches any number of remaining path segments including zero

![An exact path a path variable a single segment wildcard and a multi segment wildcard shown together](../images/spring-boot-microservices-a-to-z-url-mapping/1787211913210-960139107.png)

---

## 5. How It Works

An incoming request path gets split into individual segments and compared against a candidate pattern segment by segment rather than as one single opaque string.

![A request path split into segments each compared to a pattern before all segments matching selects the handler](../images/spring-boot-microservices-a-to-z-url-mapping/1787211913266-882393647.png)

---

## 6. Architecture & Components

PathPatternParser pre-parses every registered pattern into an efficient internal representation once at startup rather than re-parsing the raw pattern string on every single incoming request.

![PathPatternParser pre-parsing every pattern at startup for fast matching at request time](../images/spring-boot-microservices-a-to-z-url-mapping/1787211913322-626930678.png)

---

## 7. Setup & Configuration

No extra setup is required. URL mapping is active automatically as part of spring-boot-starter-web covered in Module 3.

---

## 8. Basic Implementation

**java**

```java
@GetMapping("/orders/{id}")
public Order getOrder(@PathVariable Long id) { } @GetMapping("/orders/{id}/items/{itemId}")
public Item getItem(@PathVariable Long id, @PathVariable Long itemId) { }
```

---

## 9. Advanced Concepts

### 9.1 Regex Constrained Variables

**java**

```java
@GetMapping("/orders/{id:[0-9]+}")
```

Adding a regular expression after a colon inside the braces restricts exactly what content that variable will accept which is useful for disambiguating a numeric identifier from another mapping using a non numeric segment in the same position.

### 9.2 Specificity Wins Over Wildcards

A more specific pattern always wins over a more general wildcard pattern when both technically match the same request which keeps routing predictable even as patterns start to overlap.

---

## 10. Practical / Real-World Usage

![A files wildcard pattern matching any depth of sub path to serve static resources](../images/spring-boot-microservices-a-to-z-url-mapping/1787211913378-617636069.png)

Static resource handling commonly relies on a multi segment wildcard pattern so any file at any depth under a given folder resolves through one single mapping rather than needing a separate mapping per file.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 despite a pattern that looks correct | A trailing slash mismatch between the pattern and the actual request path |
| Wrong handler matches an ambiguous request | Two overlapping patterns exist and specificity rules picked the unexpected one |
| Path variable captures the wrong value | A regex constraint is missing and a wildcard elsewhere is consuming more of the path than intended |
| Static resource never found through a wildcard mapping | The wildcard pattern does not cover the folder depth the resource lives at |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc requests against several representative paths confirm a pattern matches exactly the set of URLs it was intended to cover.

### 12.2 Performance

Pre-parsed patterns through PathPatternParser keep matching fast even as the total number of registered mappings grows across a large application.

### 12.3 Security

An overly broad wildcard pattern can accidentally expose a path never meant to be reachable which is worth double checking on anything serving files or forwarding to internal resources.

---

## 13. Best Practices

- Constrain a path variable with a regex whenever ambiguity with another mapping is a genuine risk
- Keep wildcard patterns as narrow as the actual use case requires
- Test a handful of representative URLs against every pattern rather than assuming it behaves as expected
- Prefer explicit path variables over wildcards whenever the exact shape of a path is already known

### Key Takeaway

1. URL mapping supports exact segments path variables and both wildcard forms together
2. A single asterisk matches one segment while a double asterisk matches any remaining depth
3. PathPatternParser pre-parses every pattern once at startup for fast request time matching
4. A more specific pattern always wins over a more general one when both technically match

