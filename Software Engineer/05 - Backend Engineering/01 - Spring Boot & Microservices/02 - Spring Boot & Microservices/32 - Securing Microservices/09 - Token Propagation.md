# Token Propagation

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-token-propagation

*Token propagation carries the original identity into downstream calls since without it each downstream service would lose track of who started the request.*

![Gateway authorization covered controlling access at the edge alone while token propagation carries the original identity into downstream calls since without it each downstream service would lose track of who started the request](../images/spring-boot-microservices-a-to-z-token-propagation/1788327726643-161545038.png)

---

## 1. What is Token Propagation?

The original token received at the edge is forwarded on outgoing calls.

Each downstream service sees the same identity the gateway validated.

No downstream service needs to re authenticate the original caller.

> 💡 **Definition**
> 
> Token propagation is the practice where the original token received at the edge is forwarded on outgoing calls each downstream service sees the same identity the gateway validated and no downstream service needs to re authenticate the original caller.

---

## 2. Why Token Propagation Matters

Dropping the original token after gateway validation succeeds leaves downstream services with no idea who the original caller was.

Forwarding the validated token to every downstream call instead preserves the original caller identity across the entire request chain.

### What Token Propagation Provides

- A consistent caller identity visible at every service in the chain
- No need for downstream services to re establish who is calling
- Correct enforcement of ownership rules such as viewing only your own data
- A foundation that supports both authorization and audit logging

---

## 3. Analogy: A Visitor Badge Through A Tour

Picture a visitor badge that stays clipped on through every room of a tour where the guide does not issue a new badge at each doorway along the way and every room can see exactly who is walking through at a glance.

> 💡 **Analogy**
> 
> A visitor badge that stays clipped on through every room of a tour has the guide not issue a new badge at each doorway along the way. Every room can see exactly who is walking through at a glance without asking again. Token propagation carries that same badge from the gateway all the way through the request chain.

![A visitor badge that stays clipped on through every room of a tour where the guide does not issue a new badge at each doorway along the way and every room can see exactly who is walking through at a glance](../images/spring-boot-microservices-a-to-z-token-propagation/1788327727476-73836418.png)

---

## 4. Core Concepts

A few core ideas define exactly how token propagation behaves.

### 4.1 Forwarding The Original Token

The original token received at the edge is forwarded on outgoing calls.

### 4.2 A Consistent Identity View

Each downstream service sees the same identity the gateway validated.

### 4.3 No Re Authentication Needed

No downstream service needs to re authenticate the original caller.

![Core token propagation ideas including the original token received at the edge is forwarded on outgoing calls each downstream service sees the same identity the gateway validated and no downstream service needs to re authenticate the original caller](../images/spring-boot-microservices-a-to-z-token-propagation/1788327728108-968337273.png)

---

## 5. How It Works

The same token that entered at the gateway travels unchanged through every subsequent service to service call.

1. A client sends a request carrying its bearer token to the gateway
2. The gateway validates the token and routes the request onward
3. The original token is forwarded unchanged to Service A
4. Service A forwards the same token when it calls Service B

![Client sending a request carrying its bearer token to the gateway the gateway validating the token and routing the request onward the original token being forwarded unchanged to service a and service a forwarding the same token when it calls service b](../images/spring-boot-microservices-a-to-z-token-propagation/1788327728743-952128063.png)

---

## 6. Architecture & Components

Propagation relies on a shared HTTP client convention that forwards incoming headers onto outgoing calls.

- A shared HTTP client that forwards the authorization header automatically
- A convention every service follows for outgoing internal calls
- A gateway route that preserves the original header rather than stripping it
- Consistent token validation at every hop in the chain

| Token Handling Choice | Tradeoff |
|---|---|
| Dropping the original token after gateway validation succeeds | Leaves downstream services with no idea who the original caller was |
| Forwarding the validated token to every downstream call instead | Preserves the original caller identity across the entire request chain |

---

## 7. Setup & Configuration

Preserving the authorization header on a Spring Cloud Gateway route needs no special filter since headers pass through by default.

**yaml**

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: order-route
          uri: lb://order-service
          predicates:
            - Path=/orders/**
```

This exact route configuration forwards the incoming authorization header to the order service without any extra propagation logic.

---

## 8. Basic Implementation

Forwarding the current request's token on an outgoing WebClient call is a common way to propagate identity between services.

**java**

```java
String token = request.getHeader("Authorization");
webClient.get()
    .uri("http://billing-service/records")
    .header("Authorization", token)
    .retrieve();
```

This exact call attaches the original caller's token to the outgoing request preserving identity across the service boundary.

---

## 9. Advanced Concepts

Choosing to drop the token versus forward it changes whether downstream services can see who originally made the request.

### 9.1 Dropping The Token

Dropping the original token after gateway validation succeeds leaves downstream services with no idea who the original caller was.

### 9.2 Forwarding The Token

Forwarding the validated token to every downstream call instead preserves the original caller identity across the entire request chain.

![Dropping the original token after gateway validation succeeds leaving downstream services with no idea who the original caller was compared to forwarding the validated token to every downstream call instead which preserves the original caller identity across the entire request chain](../images/spring-boot-microservices-a-to-z-token-propagation/1788327729866-686792454.png)

---

## 10. Practical / Real-World Usage

Fetching a user's order history shows exactly how propagated identity keeps ownership rules correct across two services.

- A user requests their own order history through the gateway
- The order service calls the billing service while forwarding the same token
- The billing service returns only records belonging to that same user
- No extra authentication step is required at the billing service

![User requesting their own order history through the gateway the order service calling the billing service while forwarding the same token and the billing service returning only records belonging to that same user](../images/spring-boot-microservices-a-to-z-token-propagation/1788327730593-21086257.png)

---

## 11. Error Handling & Troubleshooting

Most token propagation issues trace back to a header stripped in transit or a client that forgets to forward it.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream call fails with an authentication error | The calling service never forwarded the original token | Update the outgoing client to forward the authorization header |
| A proxy strips the authorization header in transit | An intermediate proxy is configured to drop unknown headers | Configure the proxy to preserve the authorization header |
| Downstream services see the wrong caller identity | A service is minting its own token instead of forwarding the original | Forward the original token rather than issuing a new one |
| Propagation works locally but fails in production | Production routing includes a hop that is not preserving headers | Audit every hop in production for header preservation |

> **Note**
> 
> Token propagation only keeps identity consistent when every hop in the chain forwards the same token rather than dropping or replacing it.

---

## 12. Testing Performance & Security

### Testing

Verify a multi service request shows the same caller identity at every service it touches.

### Performance

Forwarding an existing header adds no measurable overhead compared to re authenticating at every service.

### Security

Only forward tokens over trusted internal network paths since a leaked forwarded token grants the same access as the original.

---

## 13. Best Practices

- Forward the original token consistently across every service call
- Verify proxies and gateways preserve the authorization header
- Never mint a replacement token when forwarding would work
- Restrict token propagation to trusted internal network paths
- Audit every hop in production for consistent header handling

### Key Takeaway

1. Token propagation carries the original identity across every service
2. Forwarding avoids the need for downstream re authentication
3. A single dropped header anywhere breaks identity for the rest of the chain
4. The next topic covers token relay as a related propagation pattern

