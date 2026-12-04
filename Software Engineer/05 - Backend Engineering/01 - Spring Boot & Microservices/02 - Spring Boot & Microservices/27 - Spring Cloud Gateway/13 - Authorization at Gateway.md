# Authorization at Gateway

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-authorization-at-gateway

*Authorization at Gateway decides what that verified caller can do so a role or scope check happens before a route ever forwards a request to an internal service.*

![Authentication at gateway covered verifying who is calling while authorization at gateway decides what that verified caller can do since a role or scope check happens before a route ever forwards](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181340398-894058429.png)

---

## 1. What is Authorization at Gateway?

A route can declare which roles or scopes it requires.

The gateway compares the caller's claims against that requirement.

A mismatch is rejected with a forbidden response.

> 💡 **Definition**
> 
> Authorization at gateway is the practice of checking an already authenticated caller's roles or scopes against a route's declared requirements before forwarding rejecting any mismatch with a forbidden response.

---

## 2. Why Authorization at Gateway Matters

Treating authentication alone as enough to allow any request lets any logged in user reach routes they should never access.

Adding explicit authorization checks per route instead ensures only appropriately privileged callers reach sensitive routes.

### What Gateway Authorization Provides

- A clear separation between being logged in and being allowed to act
- Protection for sensitive routes beyond mere authentication
- Consistent enforcement of access rules at a single boundary
- Fewer chances for an internal service to accidentally skip an access check

---

## 3. Analogy: A Keycard System

Picture a keycard system with different access levels per floor where every employee is already verified at the front desk but only certain keycards open certain floors.

> 💡 **Analogy**
> 
> A keycard system with different access levels per floor has every employee already verified at the front desk. But only certain keycards open certain floors regardless of that initial verification. Authorization at gateway checks a caller's access level that exact same way after authentication.

![A keycard system with different access levels per floor where every employee is already verified at the front desk but only certain keycards open certain floors](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181340991-548708354.png)

---

## 4. Core Concepts

A few core ideas define exactly how authorization at the gateway behaves.

### 4.1 Declared Route Requirements

A route can declare which roles or scopes it requires.

### 4.2 Claim Comparison

The gateway compares the caller's claims against that requirement.

### 4.3 Rejection On Mismatch

A mismatch is rejected with a forbidden response.

![Core gateway authorization ideas including a route can declare which roles or scopes it requires the gateway compares the caller claims against that requirement and a mismatch is rejected with a forbidden response](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181341573-25505832.png)

---

## 5. How It Works

Authorization runs immediately after authentication and before any request is forwarded.

1. An already authenticated request reaches an authorization filter
2. The filter reads the caller's roles or scopes from the token
3. Those claims are compared against the route's required access
4. The request is allowed or rejected based on that comparison

![Already authenticated request reaching an authorization filter the filter reading the caller's roles or scopes from the token those claims being compared against the route's required access and the request being allowed or rejected based on that comparison](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181342173-117639134.png)

---

## 6. Architecture & Components

Gateway authorization builds directly on top of the identity authentication already establishes.

- Role or scope claims carried in the validated token
- Per route access requirement configuration
- An authorization filter comparing claims against requirements
- A forbidden response returned on any mismatch

| Access Control Approach | Tradeoff |
|---|---|
| Treating authentication alone as enough to allow any request | Lets any logged in user reach routes they should never access |
| Adding explicit authorization checks per route instead | Ensures only appropriately privileged callers reach sensitive routes |

---

## 7. Setup & Configuration

Spring Security's authorization rules can be declared directly for gateway routes.

**java**

```java
@Bean
public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) { return http.authorizeExchange(exchange -> exchange.pathMatchers("/admin/**").hasAuthority("SCOPE_admin").anyExchange().authenticated()).build();
}
```

This exact configuration requires an admin scope for any request under /admin while every other path only needs authentication.

---

## 8. Basic Implementation

A custom filter can enforce more complex authorization logic beyond simple path matching.

**java**

```java
@Component
public class RoleCheckFilterFactory extends AbstractGatewayFilterFactory<RoleCheckFilterFactory.Config> { public static class Config { public String requiredRole; } public RoleCheckFilterFactory() { super(Config.class); } public GatewayFilter apply(Config config) { return (exchange, chain) -> exchange.getPrincipal().flatMap(principal -> { if (!hasRole(principal, config.requiredRole)) { exchange.getResponse().setStatusCode(org.springframework.http.HttpStatus.FORBIDDEN); return exchange.getResponse().setComplete(); } return chain.filter(exchange); }); }
}
```

This exact filter factory lets each route declare its own required role and reject callers who do not have it.

---

## 9. Advanced Concepts

Choosing authentication only versus explicit route level authorization dramatically affects how well sensitive routes are protected.

### 9.1 Authentication Only

Treating authentication alone as enough to allow any request lets any logged in user reach routes they should never access.

### 9.2 Explicit Route Level Authorization

Adding explicit authorization checks per route instead ensures only appropriately privileged callers reach sensitive routes.

![Treating authentication alone as enough to allow any request letting any logged in user reach routes they should never access compared to adding explicit authorization checks per route instead ensuring only appropriately privileged callers reach sensitive routes](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181342756-90128787.png)

---

## 10. Practical / Real-World Usage

A regular customer account attempting an admin route shows exactly why explicit authorization matters beyond authentication.

- A regular customer account tries to call an admin only route
- The gateway sees the account lacks the required admin scope
- The request is rejected before reaching the admin service
- The admin service never has to defend against that unauthorized attempt

![Regular customer account trying to call an admin only route with the gateway seeing the account lacks the required admin scope so the request is rejected before reaching the admin service](../images/spring-boot-microservices-a-to-z-authorization-at-gateway/1788181343323-495880779.png)

---

## 11. Error Handling & Troubleshooting

Most gateway authorization issues trace back to missing route requirements or claims that never made it into the token.

| Problem | Likely Cause | Fix |
|---|---|---|
| A privileged route accepts unauthorized callers | No explicit authorization requirement was declared for it | Add an explicit role or scope requirement to that route |
| A legitimately privileged user gets rejected | The expected claim is missing or misnamed in the token | Verify the token issuer includes the exact expected claim |
| Authorization rules become hard to reason about | Rules are scattered inconsistently across many places | Centralize authorization rules in one clear configuration |
| A new route is accidentally left unprotected | Authorization was not considered when the route was added | Include an authorization review step in the route creation process |

> **Note**
> 
> Authorization at the gateway only protects sensitive routes when every such route declares its required access rather than relying on authentication alone.

---

## 12. Testing Performance & Security

### Testing

Verify both privileged and unprivileged callers receive exactly the expected allow or reject outcome for each route.

### Performance

Claim comparison is lightweight and adds negligible overhead once the token has already been validated.

### Security

Authorization must fail closed rejecting by default rather than silently allowing an unrecognized route.

---

## 13. Best Practices

- Declare explicit authorization requirements for every sensitive route
- Default to requiring authentication and appropriate scope rather than open access
- Centralize authorization rules for easier review and auditing
- Test both allowed and rejected scenarios for every protected route
- Include authorization review as part of adding any new route

### Key Takeaway

1. Authorization at the gateway checks what a verified caller is allowed to do
2. It goes beyond authentication by comparing claims against route requirements
3. Explicit per route requirements prevent accidental over exposure
4. Together with authentication it forms a complete gateway security layer

