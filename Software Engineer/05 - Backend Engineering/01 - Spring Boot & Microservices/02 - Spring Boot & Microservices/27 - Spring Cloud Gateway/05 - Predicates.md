# Predicates

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-predicates

*Predicates zooms into the matching rule inside every route since a predicate evaluates to true or false for each incoming request deciding whether that route is even a candidate.*

![Routes covered the id predicate and destination bundle itself while predicates zooms into the matching rule inside every route since a predicate evaluates to true or false for each incoming request](../images/spring-boot-microservices-a-to-z-predicates/1788180694601-685001734.png)

---

## 1. What is a Predicate?

Path predicates match based on the request url.

Header predicates match based on request header values.

Multiple predicates on a route must all evaluate true.

> 💡 **Definition**
> 
> A predicate is a boolean condition attached to a route that examines an incoming request's path headers or other attributes to decide whether that route should handle the request.

---

## 2. Why Predicates Matter

Using one broad path predicate for every route causes ambiguous matches across unrelated routes.

Combining path with header or query predicates instead narrows matching to exactly the intended requests.

### What Predicates Provide

- Precise control over exactly which requests a route handles
- The ability to combine several conditions on one route
- A declarative way to express routing rules without custom code
- Protection against accidental route overlap and ambiguity

---

## 3. Analogy: A Bouncer At A Door

Picture a bouncer checking entry conditions at a door where the bouncer checks age dress code and guest list each visit and only people meeting every condition are let in.

> 💡 **Analogy**
> 
> A bouncer checking entry conditions at a door checks age dress code and guest list each visit. Only people meeting every condition are let in rather than passing on a single check alone. A predicate combination evaluates a request that exact same strict way.

![A bouncer checking entry conditions at a door where the bouncer checks age dress code and guest list each visit and only people meeting every condition are let in](../images/spring-boot-microservices-a-to-z-predicates/1788180695174-791900048.png)

---

## 4. Core Concepts

A few core ideas define exactly how predicates behave.

### 4.1 Path Predicates

Path predicates match based on the request url.

### 4.2 Header Predicates

Header predicates match based on request header values.

### 4.3 Combined Predicates

Multiple predicates on a route must all evaluate true.

![Core predicate ideas including path predicates match based on the request url header predicates match based on request header values and multiple predicates on a route must all evaluate true](../images/spring-boot-microservices-a-to-z-predicates/1788180695742-537363043.png)

---

## 5. How It Works

Predicate evaluation happens for every route on every incoming request until a full match is found.

1. A request arrives with a path and a set of headers
2. The gateway evaluates each route's predicate against that request
3. A predicate returning true means that route is a candidate
4. The first fully matching route is selected for forwarding

![Request arriving with a path and a set of headers the gateway evaluating each route's predicate against that request a predicate returning true meaning that route is a candidate and the first fully matching route being selected for forwarding](../images/spring-boot-microservices-a-to-z-predicates/1788180696345-259680987.png)

---

## 6. Architecture & Components

Spring Cloud Gateway ships several built in predicate factories covering common matching needs.

- A Path predicate factory matching against the request url
- A Header predicate factory matching against request headers
- A Query predicate factory matching against query parameters
- Support for combining several predicate factories on one route

| Predicate Design | Tradeoff |
|---|---|
| Using one broad path predicate for every route | Causes ambiguous matches across unrelated routes |
| Combining path with header or query predicates instead | Narrows matching to exactly the intended requests |

---

## 7. Setup & Configuration

A path predicate is the most common starting point for defining a route's matching rule.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: orders-route uri: lb://order-service predicates: - Path=/orders/**
```

This exact predicate matches any request whose path begins with /orders.

---

## 8. Basic Implementation

Combining a path predicate with a header predicate narrows a route to a specific client type.

**yaml**

```yaml
spring: cloud: gateway: routes: - id: mobile-orders-route uri: lb://order-service-mobile predicates: - Path=/orders/** - Header=X-Client-Type, mobile
```

This exact route only matches requests under /orders that also carry a mobile client type header.

---

## 9. Advanced Concepts

Choosing one broad predicate versus combined narrower predicates dramatically affects routing precision.

### 9.1 One Broad Predicate

Using one broad path predicate for every route causes ambiguous matches across unrelated routes.

### 9.2 Combined Narrower Predicates

Combining path with header or query predicates instead narrows matching to exactly the intended requests.

![Using one broad path predicate for every route causing ambiguous matches across unrelated routes compared to combining path with header or query predicates instead narrowing matching to exactly the intended requests](../images/spring-boot-microservices-a-to-z-predicates/1788180696963-858031161.png)

---

## 10. Practical / Real-World Usage

A platform separating web and mobile traffic shows exactly how header predicates enable targeted routing.

- A platform needs separate routes for web and mobile clients
- A header predicate checks a client type header on each request
- Each client type is routed to a differently optimized backend
- Both routes coexist cleanly without ambiguity

![Platform needing separate routes for web and mobile clients with a header predicate checking a client type header on each request so each client type is routed to a differently optimized backend](../images/spring-boot-microservices-a-to-z-predicates/1788180697544-418472880.png)

---

## 11. Error Handling & Troubleshooting

Most predicate issues trace back to overlapping conditions or a missing required header.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request matches an unexpected route | Two routes have overlapping predicates in the wrong order | Reorder routes or narrow predicates to remove the overlap |
| A header dependent route never matches | The expected header is missing or misspelled on requests | Verify the exact header name and value clients send |
| A path predicate matches more than intended | The wildcard pattern is broader than the intended scope | Tighten the path pattern to the actual intended prefix |
| Combined predicates never all evaluate true together | One of the combined conditions is subtly incorrect | Test each predicate individually before combining them |

> **Note**
> 
> Predicates only route accurately when their conditions are specific enough to avoid ambiguity against every other route in the table.

---

## 12. Testing Performance & Security

### Testing

Verify predicates match exactly the intended requests and correctly reject requests that should not match.

### Performance

Predicate evaluation runs on every request so overly complex predicate chains can add measurable per request overhead.

### Security

Header based predicates should never be the sole gate for a sensitive route since headers can be set by the caller.

---

## 13. Best Practices

- Combine predicates to keep routing precise rather than overly broad
- Order overlapping routes deliberately from specific to general
- Never rely on client supplied headers alone for security decisions
- Test predicate combinations against both matching and non matching requests
- Document the intent behind non obvious predicate combinations

### Key Takeaway

1. A predicate is the boolean condition deciding whether a route applies
2. Path and header predicates are the most common building blocks
3. Combining predicates narrows matching to exactly the intended requests
4. Precise predicates are what keep a growing route table unambiguous

