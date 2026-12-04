# Token Relay

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-token-relay

*Token relay is Spring Cloud Gateways built in feature for forwarding identity since it removes the need to write manual header forwarding code at the gateway.*

![Token propagation covered the general idea of forwarding identity while token relay is spring cloud gateways built in feature for that exact job since it removes the need to write manual header forwarding code at the gateway](../images/spring-boot-microservices-a-to-z-token-relay/1788414859276-366001297.png)

---

## 1. What is Token Relay?

The token relay filter is built into Spring Cloud Gateway.

Enabling it requires only a filter entry on the relevant route.

The gateway then forwards the access token automatically on every matched call.

> 💡 **Definition**
> 
> Token relay is a built in Spring Cloud Gateway feature where the token relay filter is built into Spring Cloud Gateway enabling it requires only a filter entry on the relevant route and the gateway then forwards the access token automatically on every matched call.

---

## 2. Why Token Relay Matters

Writing a custom filter to copy the token onto outgoing requests by hand duplicates logic that Spring Cloud Gateway already provides and tests.

Using the built in token relay filter instead relies on a well tested feature rather than custom forwarding code.

### What The Token Relay Filter Provides

- Automatic token forwarding without writing any custom filter code
- Well tested behavior maintained by the Spring Cloud Gateway project
- Consistent propagation behavior across every route that enables it
- Faster onboarding for new routes that need authenticated calls

---

## 3. Analogy: An Automatic Badge Stapler

Picture a front desk that automatically staples a visitors badge to every internal memo where no staff member has to remember to attach the badge themselves and the process just happens automatically as part of handling the visit.

> 💡 **Analogy**
> 
> A front desk that automatically staples a visitors badge to every internal memo has no staff member remember to attach the badge themselves. The process just happens automatically as part of handling the visit without extra effort. Token relay gives the gateway that same automatic behavior for outgoing calls.

![A front desk that automatically staples a visitors badge to every internal memo where no staff member has to remember to attach the badge themselves and the process just happens automatically as part of handling the visit](../images/spring-boot-microservices-a-to-z-token-relay/1788414859893-355200022.png)

---

## 4. Core Concepts

A few core ideas define exactly how token relay behaves.

### 4.1 A Built In Filter

The token relay filter is built into Spring Cloud Gateway.

### 4.2 Simple Route Configuration

Enabling it requires only a filter entry on the relevant route.

### 4.3 Automatic Forwarding

The gateway then forwards the access token automatically on every matched call.

![Core token relay ideas including the token relay filter is built into spring cloud gateway enabling it requires only a filter entry on the relevant route and the gateway then forwards the access token automatically on every matched call](../images/spring-boot-microservices-a-to-z-token-relay/1788414860511-343150653.png)

---

## 5. How It Works

A session held at the gateway supplies the token that the relay filter attaches to every proxied request automatically.

1. A client authenticates at the gateway and receives a session
2. The gateway holds the access token linked to that session
3. A matched route triggers the token relay filter automatically
4. The filter attaches the access token to the outgoing proxy request

![Client authenticating at the gateway and receiving a session the gateway holding the access token linked to that session a matched route triggering the token relay filter automatically and the filter attaching the access token to the outgoing proxy request](../images/spring-boot-microservices-a-to-z-token-relay/1788414861167-370695034.png)

---

## 6. Architecture & Components

Token relay depends on the gateway holding an authenticated session with an associated access token.

- An authenticated gateway session carrying an access token
- A route configuration enabling the token relay filter
- A proxy call that attaches the token before forwarding
- A downstream resource server that validates the relayed token

| Implementation Choice | Tradeoff |
|---|---|
| Writing a custom filter to copy the token onto outgoing requests by hand | Duplicates logic that Spring Cloud Gateway already provides and tests |
| Using the built in token relay filter instead | Relies on a well tested feature rather than custom forwarding code |

---

## 7. Setup & Configuration

Enabling token relay on a route needs only a single filter name added to the route definition.

**yaml**

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: notifications-route
          uri: lb://notifications-service
          predicates:
            - Path=/notifications/**
          filters:
            - TokenRelay
```

This exact configuration attaches the gateway session's access token to every request routed to the notifications service.

---

## 8. Basic Implementation

Confirming a relayed token arrived correctly is a common first check when wiring up a new route.

**java**

```java
@GetMapping("/alerts")
public String alerts(@AuthenticationPrincipal Jwt jwt) {
    return jwt.getClaimAsString("sub");
}
```

This exact endpoint reads the subject claim off the relayed token confirming token relay delivered the original identity intact.

---

## 9. Advanced Concepts

Choosing custom forwarding code versus the built in filter changes how much maintenance burden falls on the platform team.

### 9.1 Custom Forwarding Code

Writing a custom filter to copy the token onto outgoing requests by hand duplicates logic that Spring Cloud Gateway already provides and tests.

### 9.2 The Built In Filter

Using the built in token relay filter instead relies on a well tested feature rather than custom forwarding code.

![Writing a custom filter to copy the token onto outgoing requests by hand duplicating logic that spring cloud gateway already provides and tests compared to using the built in token relay filter instead which relies on a well tested feature rather than custom forwarding code](../images/spring-boot-microservices-a-to-z-token-relay/1788414861793-940717933.png)

---

## 10. Practical / Real-World Usage

Wiring up a brand new service shows exactly how quickly token relay delivers authenticated traffic without custom effort.

- A team adds a new route for a recently built notifications service
- They enable the token relay filter on that route instead of writing custom code
- The new service receives authenticated requests within minutes
- No manual token forwarding code was ever written for the route

![Team adding a new route for a recently built notifications service them enabling the token relay filter on that route instead of writing custom code and the new service receiving authenticated requests within minutes](../images/spring-boot-microservices-a-to-z-token-relay/1788414862396-574347048.png)

---

## 11. Error Handling & Troubleshooting

Most token relay issues trace back to a missing filter entry a session without a token or a route bypassing the gateway session.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream service never receives a token | The route is missing the token relay filter entry | Add the token relay filter to the route configuration |
| The relayed token is missing even with the filter enabled | The gateway session was never associated with an access token | Verify the login flow stores an access token in the session |
| Relay works on some routes but not others | The filter was added inconsistently across route definitions | Apply the token relay filter consistently to every relevant route |
| The relayed token is expired by the time it is used | The gateway session outlived the underlying token lifetime | Align session lifetime with the access token expiry |

> **Note**
> 
> Token relay only forwards a token that the gateway session holds so the underlying login flow must obtain one first.

---

## 12. Testing Performance & Security

### Testing

Verify a route with the token relay filter delivers a valid token to the downstream service.

### Performance

Token relay adds no measurable overhead since it reuses a token the gateway already holds in session.

### Security

Keep gateway session storage secure since it now holds access tokens capable of calling downstream services.

---

## 13. Best Practices

- Use the built in token relay filter instead of custom forwarding code
- Apply the filter consistently across every relevant route
- Align gateway session lifetime with access token expiry
- Secure gateway session storage since it now holds live tokens
- Verify relayed tokens arrive correctly whenever a new route is added

### Key Takeaway

1. Token relay automatically forwards a gateway session's access token
2. It replaces custom forwarding code with a well tested built in filter
3. Session and token lifetimes must stay aligned for it to work reliably
4. The next topic covers role based authorization decisions in detail

