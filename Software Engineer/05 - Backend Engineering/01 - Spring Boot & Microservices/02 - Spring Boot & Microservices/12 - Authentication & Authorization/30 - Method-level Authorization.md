# Method-level Authorization

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-method-level-authorization

*Method-level authorization in an OAuth2 secured application applies the annotations from earlier in this course directly against scope and role authorities derived from a verified token.*

![An OAuth2 access token's scope authority checked by a PreAuthorize expression before a service method executes](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002733716-426625490.png)

---

## 1. What is Method-level Authorization?

Method-level authorization combines two ideas separately earlier in this course.

It reuses PreAuthorize and the other method security annotations covered in the Spring Security fundamentals module.

It reuses the scope and claim based authorities produced by the OAuth2 resource server support covered throughout this module.

Together they let a service method enforce a rule based directly on what an OAuth2 access token grants.

> 💡 **Definition**
> 
> Method-level authorization in an OAuth2 context applies method security annotations against scope and role authorities derived from a verified access token.

---

## 2. Why Method-level Authorization Matters

A URL level rule alone cannot always express fine grained differences between what different scopes should be allowed to do within the same endpoint.

Applying authorization directly at the method level keeps the rule close to the actual business logic it protects.

### What Method-level Authorization Provides

- Fine grained enforcement based on exactly what a token's scope grants
- Rules expressed close to the business logic they protect
- A natural way to combine scope checks with role checks in one expression
- Consistent enforcement regardless of which controller calls into the service

---

## 3. Analogy: A Multi Zone Wristband Checked At Each Ride

Think of a token's scopes like a theme park wristband granting access to several zones each checked independently at its own ride gate.

> 💡 **Analogy**
> 
> A wristband might grant entry to the whole park but a specific roller coaster still checks whether that wristband covers this particular ride. Method-level authorization plays that same role checking a token's specific scope against the specific action being attempted rather than trusting park wide entry alone.

![A park visitor's multi zone wristband checked independently at a roller coaster gate and a water ride gate](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002734351-449271453.png)

---

## 4. Core Concepts

Three sources of authority commonly appear in an OAuth2 secured method expression.

### 4.1 SCOPE Prefixed Authorities

Spring Security exposes each entry in a token's scope claim as an authority prefixed with SCOPE_ by default.

### 4.2 ROLE Prefixed Authorities

A custom JwtAuthenticationConverter can additionally map a roles claim into ROLE_ prefixed authorities alongside the scope based ones.

### 4.3 Direct JWT Claim Access

An expression can reach into the raw token through authentication.token.claims for a check that goes beyond a simple authority match.

![Method authorization sources spanning SCOPE prefixed authorities ROLE prefixed authorities and direct JWT claim references](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002734976-756297216.png)

---

## 5. How It Works

The exact same AOP proxy mechanism from the method security topic evaluates these OAuth2 aware expressions.

1. A verified access token's scope claim is mapped into SCOPE_ prefixed authorities
2. A service method is called through the AOP proxy earlier in this course
3. The PreAuthorize expression checks hasAuthority against the expected scope
4. A matching scope allows the method body to execute
5. A missing scope throws AccessDeniedException before the method ever runs

![A service method call intercepted by an AOP proxy checking a scope authority before allowing or rejecting execution](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002735932-830133009.png)

---

## 6. Architecture & Components

This topic pulls together infrastructure from both the Spring Security fundamentals module and this module's OAuth2 coverage.

- EnableMethodSecurity turning on annotation based checks
- JwtAuthenticationConverter mapping claims into authorities
- PreAuthorize and PostAuthorize expressions evaluated against those authorities
- The AOP proxy infrastructure shared with every other method security annotation

| Expression Style | Example |
|---|---|
| Scope check | hasAuthority('SCOPE_orders.write') |
| Role check | hasRole('ADMIN') |
| Combined check | hasAuthority('SCOPE_orders.write') or hasRole('ADMIN') |
| Raw claim check | authentication.token.claims['tenant'] == #tenantId |

---

## 7. Setup & Configuration

This capability requires both method security and resource server configuration separately in this course.

**java**

```java
@Configuration
@EnableMethodSecurity
public class MethodSecurityConfig {
}
```

No additional configuration beyond this and the resource server setup covered earlier is required for scope based method expressions to work.

---

## 8. Basic Implementation

A service method enforces a scope requirement directly.

**java**

```java
@Service
public class OrderService { @PreAuthorize("hasAuthority('SCOPE_orders.write')") public void approveOrder(Long orderId) { orderRepository.approve(orderId); }
}
```

Every caller reaching this method regardless of which controller invoked it must present a token carrying the orders.write scope.

---

## 9. Advanced Concepts

More expressive checks combine scope role and raw claim data together.

### 9.1 Combining Scope And Role Checks

**java**

```java
@PreAuthorize("hasAuthority('SCOPE_orders.write') or hasRole('ADMIN')")
public void approveOrder(Long orderId) { orderRepository.approve(orderId);
}
```

### 9.2 Referencing Raw JWT Claims

**java**

```java
@PreAuthorize("authentication.token.claims['tenant'] == #tenantId")
public List<Order> listOrdersForTenant(String tenantId) { return orderRepository.findByTenant(tenantId);
}
```

authentication.token gives the expression access to the underlying Jwt object exposing any claim by name.

![A combined expression checking either a role or a scope authority before allowing access](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002736924-112868791.png)

---

## 10. Practical / Real-World Usage

A partner integration with a narrowly scoped token shows this enforcement paying off directly.

- A partner integration authenticates with a token carrying only orders.read scope
- A controller endpoint accepts the request and calls into OrderService.approveOrder
- The service method's PreAuthorize check rejects the call for lacking orders.write scope
- The partner receives a 403 response even though the controller itself accepted the request

![A partner integration's read only scoped token accepted by a controller but rejected by the service method's scope check](../images/spring-boot-microservices-a-to-z-method-level-authorization/1788002737708-634605338.png)

---

## 11. Error Handling & Troubleshooting

Most problems here come from a scope name mismatch or an unconfigured converter.

| Problem | Likely Cause | Fix |
|---|---|---|
| A properly scoped token is still denied | The expected authority string omits or misspells the SCOPE_ prefix | Match the exact SCOPE_ prefixed authority name Spring Security produces |
| A custom roles claim never becomes an authority | JwtAuthenticationConverter was never configured for that claim | Register a converter mapping the actual claim name into authorities |
| A raw claim expression throws an exception | The claim referenced does not exist on every token | Guard the expression against a missing claim or validate token issuance |
| Two teams disagree on which scope guards which action | Scope naming was never documented consistently | Document the exact scope required for each protected method |

> **Note**
> 
> Document every scope a service method requires. Undocumented scope requirements are a common source of confusing integration failures for partner teams.

---

## 12. Testing Performance & Security

### Testing

Use mockJwt with different scope and role combinations to test every branch of a method's authorization expression.

### Performance

Evaluating a scope based expression is as fast as any other SpEL authority check with negligible overhead.

### Security

Enforce scope at the method level for any sensitive operation rather than trusting that the controller alone provides sufficient protection.

---

## 13. Best Practices

- Apply scope checks directly on service methods that perform sensitive operations
- Document the exact scope or role each protected method requires
- Combine scope and role checks deliberately rather than by accident
- Test every authorization branch with mockJwt covering different claim combinations
- Keep expressions readable even when combining several authorization sources together

### Key Takeaway

1. Method-level authorization applies familiar annotations against OAuth2 derived authorities
2. SCOPE_ prefixed authorities come from a token's scope claim by default
3. Expressions can combine scope role and raw claim checks together
4. Enforcing this at the service layer protects business logic regardless of the calling controller

