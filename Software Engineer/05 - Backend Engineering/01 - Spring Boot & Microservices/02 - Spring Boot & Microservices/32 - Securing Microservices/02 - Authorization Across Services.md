# Authorization Across Services

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-authorization-across-services

*Authorization across services decides what a verified identity can do since knowing who someone is does not alone determine what they should access.*

![Authentication confirmed who is making each request while authorization across services decides what that verified identity can do since knowing who someone is does not alone determine what they should access](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327066654-203175872.png)

---

## 1. What is Authorization Across Services?

A verified identity carries roles or scopes along with it.

Each service checks those roles or scopes against the requested action.

A request is allowed only when the identity holds the required permission.

> 💡 **Definition**
> 
> Authorization across services is the practice where a verified identity carries roles or scopes along with it each service checks those roles or scopes against the requested action and a request is allowed only when the identity holds the required permission.

---

## 2. Why Authorization Across Services Matters

Checking authorization only once at the gateway for the whole chain lets any downstream service be called freely once the perimeter is passed.

Checking authorization independently inside each service instead keeps fine grained control even if a request reaches a service unexpectedly.

### What Per Service Authorization Provides

- Fine grained control that survives an unexpected internal call
- Protection even when a gateway rule has a gap or a bug
- A clear least privilege boundary for every identity in the system
- Confidence that role checks apply consistently everywhere

---

## 3. Analogy: A Hotel Keycard

Picture a hotel keycard that opens only the guests own room and the gym where the front desk already confirmed who the guest is at check in and the keycard still wont open the manager office or other guests rooms.

> 💡 **Analogy**
> 
> A hotel keycard that opens only the guests own room and the gym has the front desk already confirm who the guest is at check in. The keycard still wont open the manager office or other guests rooms even after that confirmation. Authorization gives a verified identity that same limited set of doors it can open.

![A hotel keycard that opens only the guests own room and the gym where the front desk already confirmed who the guest is at check in and the keycard still wont open the manager office or other guests rooms](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327067257-876150168.png)

---

## 4. Core Concepts

A few core ideas define exactly how authorization across services behaves.

### 4.1 Roles And Scopes

A verified identity carries roles or scopes along with it.

### 4.2 Per Service Checks

Each service checks those roles or scopes against the requested action.

### 4.3 Allow Or Deny

A request is allowed only when the identity holds the required permission.

![Core authorization ideas including a verified identity carries roles or scopes along with it each service checks those roles or scopes against the requested action and a request is allowed only when the identity holds the required permission](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327067828-554936809.png)

---

## 5. How It Works

Role claims embedded in a verified token drive a simple allow or deny decision at each service.

1. A verified token arrives at a service carrying role claims
2. The service extracts the roles from the token claims
3. An authorization rule compares the roles against the requested endpoint
4. The request proceeds only if a required role is present

![Verified token arriving at a service carrying role claims the service extracting the roles from the token claims an authorization rule comparing the roles against the requested endpoint and the request proceeding only if a required role is present](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327068411-383831983.png)

---

## 6. Architecture & Components

Authorization sits just past authentication inside each service as a distinct decision step.

- A token carrying role or scope claims established at login
- Per endpoint authorization rules defined inside each service
- A shared role naming convention understood across the platform
- Audit logging that records every denied authorization attempt

| Enforcement Point Choice | Tradeoff |
|---|---|
| Checking authorization only once at the gateway for the whole chain | Lets any downstream service be called freely once the perimeter is passed |
| Checking authorization independently inside each service instead | Keeps fine grained control even if a request reaches a service unexpectedly |

---

## 7. Setup & Configuration

Restricting an endpoint to a specific role needs only a matcher rule inside the security filter chain.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers("/refunds/**").hasRole("FINANCE")
    .anyRequest().authenticated()
);
```

This exact configuration restricts refund endpoints to identities carrying the finance role regardless of how the request arrived.

---

## 8. Basic Implementation

Annotating a method with a role check is a common way to enforce authorization directly at the business logic level.

**java**

```java
@PreAuthorize("hasRole('FINANCE')")
public Refund processRefund(String orderId) {
    return refundService.process(orderId);
}
```

This exact annotation blocks the method from executing unless the calling identity carries the finance role.

---

## 9. Advanced Concepts

Choosing gateway only checks versus per service checks changes how much protection survives an unexpected internal call.

### 9.1 Gateway Only Authorization

Checking authorization only once at the gateway for the whole chain lets any downstream service be called freely once the perimeter is passed.

### 9.2 Per Service Authorization

Checking authorization independently inside each service instead keeps fine grained control even if a request reaches a service unexpectedly.

![Checking authorization only once at the gateway for the whole chain letting any downstream service be called freely once the perimeter is passed compared to checking authorization independently inside each service instead which keeps fine grained control even if a request reaches a service unexpectedly](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327068990-210606915.png)

---

## 10. Practical / Real-World Usage

A support agent reaching for a refund endpoint shows exactly how per service role checks stop overreach in practice.

- A support agent account holds a read only role across the system
- The agent attempts to call a refund endpoint while investigating a ticket
- The refund service rejects the call since the role lacks write permission
- The attempt is logged for later review without exposing any data

![Support agent account holding a read only role across the system the agent attempting to call a refund endpoint while investigating a ticket and the refund service rejecting the call since the role lacks write permission](../images/spring-boot-microservices-a-to-z-authorization-across-services/1788327069539-444920319.png)

---

## 11. Error Handling & Troubleshooting

Most authorization issues trace back to a missing role claim a stale token or a rule defined on the wrong endpoint.

| Problem | Likely Cause | Fix |
|---|---|---|
| A valid user is denied access unexpectedly | The token lacks the role claim the service is checking for | Verify the identity provider issues the expected role claim |
| An unauthorized call succeeds when it should fail | The service is missing a per endpoint authorization rule | Add an explicit rule restricting that endpoint by role |
| Role checks pass locally but fail after a token refresh | The refreshed token carries stale or missing role claims | Verify the refresh flow preserves the same role claims |
| Authorization denies every request including valid ones | The role naming convention does not match between services | Align role naming across the identity provider and every service |

> **Note**
> 
> Authorization across services only stays effective when every service enforces its own rules rather than relying on the gateway alone.

---

## 12. Testing Performance & Security

### Testing

Verify a token with the wrong role is rejected by the target service even if it passed the gateway.

### Performance

Role checks against claims already present in a verified token add negligible overhead per request.

### Security

Never assume a request reaching a service has already been authorized somewhere upstream.

---

## 13. Best Practices

- Enforce authorization independently inside every service
- Define explicit rules for every sensitive endpoint
- Keep role naming consistent across the whole platform
- Log every denied authorization attempt for later review
- Apply least privilege by granting only the roles an identity needs

### Key Takeaway

1. Authorization across services decides what a verified identity can do
2. Roles and scopes carried on a token drive per service decisions
3. Per service checks protect the system beyond the gateway perimeter
4. The next topic covers passing identity as a JWT between services

