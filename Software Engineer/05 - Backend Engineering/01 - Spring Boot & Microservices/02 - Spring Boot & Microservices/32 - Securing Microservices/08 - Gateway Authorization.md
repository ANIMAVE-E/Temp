# Gateway Authorization

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-gateway-authorization

*Gateway authorization decides which routes a verified client may reach since a verified identity does not automatically earn access to every route.*

![Gateway authentication covered confirming who an external client is while gateway authorization decides which routes that client may reach since a verified identity does not automatically earn access to every route](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327634768-488446836.png)

---

## 1. What is Gateway Authorization?

Route rules define which roles or scopes can reach each path.

The gateway evaluates those rules right after authentication succeeds.

A request lacking the required role is rejected before any routing happens.

> 💡 **Definition**
> 
> Gateway authorization is the practice where route rules define which roles or scopes can reach each path the gateway evaluates those rules right after authentication succeeds and a request lacking the required role is rejected before any routing happens.

---

## 2. Why Gateway Authorization Matters

Treating authentication success alone as enough to route any request lets any logged in identity reach every route regardless of role.

Adding explicit per route authorization rules instead restricts sensitive routes to only the roles that should reach them.

### What Route Level Authorization Provides

- Sensitive routes protected beyond a basic authentication check
- One central place to review which roles can reach which routes
- Reduced risk of an authenticated but unauthorized identity reaching admin routes
- A layer that complements deeper per service authorization checks

---

## 3. Analogy: A Conference Badge

Picture a conference badge that opens the main hall but not the speaker lounge where security already confirmed the badge is genuine at the entrance and the badge type still determines which rooms the holder can enter.

> 💡 **Analogy**
> 
> A conference badge that opens the main hall but not the speaker lounge has security already confirm the badge is genuine at the entrance. The badge type still determines which rooms the holder can enter beyond that entrance check. Gateway authorization plays that same role based access role for every route.

![A conference badge that opens the main hall but not the speaker lounge where security already confirmed the badge is genuine at the entrance and the badge type still determines which rooms the holder can enter](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327635819-532854591.png)

---

## 4. Core Concepts

A few core ideas define exactly how gateway authorization behaves.

### 4.1 Route Rules

Route rules define which roles or scopes can reach each path.

### 4.2 Evaluation Order

The gateway evaluates those rules right after authentication succeeds.

### 4.3 Rejection Before Routing

A request lacking the required role is rejected before any routing happens.

![Core gateway authorization ideas including route rules define which roles or scopes can reach each path the gateway evaluates those rules right after authentication succeeds and a request lacking the required role is rejected before any routing happens](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327636959-683953327.png)

---

## 5. How It Works

A role comparison against the target route decides whether an already authenticated request may proceed.

1. An authenticated request arrives targeting a specific route
2. The gateway looks up the authorization rule for that route
3. The gateway compares the request roles against the required role
4. The request is routed only when the required role is present

![Authenticated request arriving targeting a specific route the gateway looking up the authorization rule for that route the gateway comparing the request roles against the required role and the request being routed only when the required role is present](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327637726-367177782.png)

---

## 6. Architecture & Components

Route level authorization needs a rule table mapping routes to required roles evaluated after authentication.

- A route to role mapping defined alongside the gateway routing table
- An authorization filter that runs immediately after authentication
- A rejection response returned for any role mismatch
- Audit logging for denied route access attempts

| Authorization Depth Choice | Tradeoff |
|---|---|
| Treating authentication success alone as enough to route any request | Lets any logged in identity reach every route regardless of role |
| Adding explicit per route authorization rules instead | Restricts sensitive routes to only the roles that should reach them |

---

## 7. Setup & Configuration

Restricting an admin route at the gateway needs only a role matcher added to the existing security configuration.

**java**

```java
http.authorizeExchange(auth -> auth
    .pathMatchers("/admin/**").hasRole("ADMIN")
    .anyExchange().authenticated()
);
```

This exact rule restricts every admin route to identities carrying the admin role while other routes remain open to any authenticated request.

---

## 8. Basic Implementation

Grouping routes by required role keeps gateway authorization rules easy to review as the route table grows.

**java**

```java
http.authorizeExchange(auth -> auth
    .pathMatchers("/reports/**").hasAnyRole("ADMIN", "FINANCE")
    .pathMatchers("/orders/**").authenticated()
);
```

This exact configuration restricts reporting routes to two specific roles while keeping order routes open to any authenticated identity.

---

## 9. Advanced Concepts

Choosing authentication only enforcement versus explicit route rules changes how tightly sensitive routes stay protected.

### 9.1 Authentication Only

Treating authentication success alone as enough to route any request lets any logged in identity reach every route regardless of role.

### 9.2 Explicit Route Rules

Adding explicit per route authorization rules instead restricts sensitive routes to only the roles that should reach them.

![Treating authentication success alone as enough to route any request letting any logged in identity reach every route regardless of role compared to adding explicit per route authorization rules instead which restricts sensitive routes to only the roles that should reach them](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327638450-23124333.png)

---

## 10. Practical / Real-World Usage

A regular customer probing an admin route shows exactly how route level rules stop overreach beyond basic authentication.

- A regular customer account logs in and receives a valid token
- The customer attempts to call an internal admin only reporting route
- The gateway rejects the call since the customer role lacks admin access
- The attempt is logged without exposing any internal reporting data

![Regular customer account logging in and receiving a valid token the customer attempting to call an internal admin only reporting route and the gateway rejecting the call since the customer role lacks admin access](../images/spring-boot-microservices-a-to-z-gateway-authorization/1788327639114-518556221.png)

---

## 11. Error Handling & Troubleshooting

Most gateway authorization issues trace back to a missing rule a role naming mismatch or rules evaluated in the wrong order.

| Problem | Likely Cause | Fix |
|---|---|---|
| A sensitive route is reachable by any authenticated user | No explicit role rule was defined for that specific route | Add an explicit role rule restricting the sensitive route |
| A user with the correct role is still denied access | The role naming in the token does not match the rule definition | Align role naming between the identity provider and gateway rules |
| A broad rule accidentally overrides a stricter one | Rules are evaluated in an order that lets the broad rule match first | Order authorization rules from most specific to least specific |
| New routes go live without any authorization rule | The rule table is not updated alongside new route additions | Require an authorization rule review whenever a route is added |

> **Note**
> 
> Gateway authorization only protects sensitive routes when every route has an explicit rule rather than relying on a broad default.

---

## 12. Testing Performance & Security

### Testing

Verify an authenticated request without the required role is still rejected by the gateway.

### Performance

Role comparisons against already validated token claims add negligible overhead per routed request.

### Security

Order authorization rules carefully since a broad rule placed too early can silently override a stricter one.

---

## 13. Best Practices

- Define an explicit authorization rule for every sensitive route
- Order rules from most specific to least specific
- Align role naming between the identity provider and gateway rules
- Review the rule table whenever a new route is added
- Log denied authorization attempts for later review

### Key Takeaway

1. Gateway authorization decides which routes a verified identity can reach
2. Explicit per route rules stop overreach beyond basic authentication
3. Careful rule ordering prevents a broad rule from hiding a stricter one
4. The next topic covers how identity tokens propagate downstream

