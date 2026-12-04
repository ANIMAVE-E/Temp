# Authentication Propagation

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-authentication-propagation

*Authentication propagation carries the user's identity forward too beyond what headers propagation carried as tracing context since downstream services must know who the original caller is.*

![Headers propagation carried tracing context forward with authentication propagation carrying the users identity forward too since downstream services must know who the original caller is](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171335542-674897347.png)

---

## 1. What is Authentication Propagation?

An incoming JWT is extracted from the original request first.

That same token is forwarded on every downstream call.

Downstream services validate it independently before trusting it.

> 💡 **Definition**
> 
> Authentication propagation is the practice of forwarding a user's original credential such as a JWT from an incoming request onto every downstream service call letting each service independently validate and trust it.

---

## 2. Why Authentication Propagation Matters

Without propagation a downstream service would have no way of knowing which user originally initiated a request.

Propagating the original credential lets every service in the chain enforce user specific authorization rules correctly.

### What Authentication Propagation Provides

- Consistent user identity available at every hop
- Correct per user authorization enforcement downstream
- No redundant re authentication step needed at each service
- A foundation for enforcing zero trust from service-to-service authentication

---

## 3. Analogy: A Visitor Badge Across A Campus

Picture a visitor badge that works at every building on a campus where the badge identifies the same visitor at each checkpoint and no one has to re register at every building they enter.

> 💡 **Analogy**
> 
> A visitor badge that works at every building on a campus has the badge identify the same visitor at each checkpoint. No one has to re register at every building they enter since the badge itself carries their identity. Authentication propagation carries a user's identity that exact same consistent way.

![A visitor badge that works at every building on a campus with the badge identifying the same visitor at each checkpoint and no one having to re register at every building they enter](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171336330-877872997.png)

---

## 4. Core Concepts

A few core ideas define exactly how authentication propagation behaves.

### 4.1 Incoming JWT Extraction

An incoming JWT is extracted from the original request first.

### 4.2 Token Forwarding

That same token is forwarded on every downstream call.

### 4.3 Independent Downstream Validation

Downstream services validate it independently before trusting it.

![Core authentication propagation ideas including incoming jwt is extracted from the original request first that same token is forwarded on every downstream call and downstream services validate it independently before trusting it](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171337078-363644370.png)

---

## 5. How It Works

A user's original token is validated once and then forwarded consistently onward.

1. A user authenticates and receives a JWT from the gateway
2. The first service validates that token on the incoming request
3. An interceptor forwards the same token on any outgoing call
4. Every downstream service sees the exact same user identity

![User authenticating and receiving a jwt from the gateway with the first service validating that token on the incoming request an interceptor forwarding the same token on any outgoing call and every downstream service seeing the exact same user identity](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171337760-132846430.png)

---

## 6. Architecture & Components

Authentication propagation relies on the exact same interceptor pattern headers propagation used.

- Bearer token as the actual credential forwarded
- Client interceptor as what attaches the token to outgoing calls
- JWT validation logic independently applied per service
- SecurityContext as where the current request's token is held

| Propagation Strategy | Tradeoff |
|---|---|
| Forwarding the original user token unchanged | Simple and works well when every service trusts the same identity provider |
| Exchanging for a service scoped token instead | Adds complexity but limits what each downstream call can do |

---

## 7. Setup & Configuration

A client interceptor forwards the current request's bearer token on every outgoing call.

**java**

```java
@Bean
public RestClient inventoryClient(RestClient.Builder builder) { return builder.baseUrl("http://inventory-service:8082").requestInterceptor((request, body, execution) -> { String token = ((JwtAuthenticationToken) SecurityContextHolder.getContext().getAuthentication()).getToken().getTokenValue(); request.getHeaders().setBearerAuth(token); return execution.execute(request, body); }).build();
}
```

This exact interceptor forwards the current authenticated user's JWT to inventory-service automatically.

---

## 8. Basic Implementation

The downstream service independently validates the forwarded token exactly like it would for any incoming request.

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: http://auth-server:8080
```

This exact configuration lets inventory-service validate the propagated JWT against the exact same trusted issuer.

---

## 9. Advanced Concepts

Choosing to forward the original token unchanged versus exchanging for a scoped token dramatically affects what a downstream call can do.

### 9.1 Forwarding Unchanged

Forwarding the original user token unchanged is simple and works well when every service trusts the same identity provider.

### 9.2 Exchanging For A Scoped Token

Exchanging for a service scoped token instead adds complexity but limits what each downstream call can do.

![Forwarding the original user token unchanged being simple and working well when every service trusts the same identity provider compared to exchanging for a service scoped token instead adding complexity but limiting what each downstream call can do](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171338406-920699666.png)

---

## 10. Practical / Real-World Usage

Order service forwarding the user's JWT to inventory shows exactly why propagation matters for authorization.

- Order service forwards the user's JWT to inventory
- Inventory service can enforce per user authorization rules directly
- No separate re authentication step is ever needed downstream
- The user's actual identity stays consistent across every hop

![Order service forwarding the users jwt to inventory with inventory service able to enforce per user authorization rules directly so no separate re authentication step is ever needed downstream](../images/spring-boot-microservices-a-to-z-authentication-propagation/1788171338992-952371028.png)

---

## 11. Error Handling & Troubleshooting

Most authentication propagation related issues trace back to a client missing the token forwarding interceptor.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream service rejects an otherwise valid request | The calling service's client never forwarded the original token | Add a token forwarding interceptor to that client |
| A downstream service cannot identify the actual user | Only service credentials were propagated rather than the user's token | Ensure the original user token is forwarded alongside service credentials |
| Token validation fails downstream despite being valid upstream | Different services trust different issuers or configurations | Align issuer trust configuration consistently across every service |
| A user's permissions do not apply correctly downstream | Authorization logic downstream never inspected the propagated token | Ensure downstream authorization logic reads claims from the propagated token |

> **Note**
> 
> Propagating a service's own credential without also forwarding the original user token loses the actual caller's identity entirely.

---

## 12. Testing Performance & Security

### Testing

Verify a downstream service correctly enforces user specific authorization rules based on a propagated token.

### Performance

Independent token validation at every hop adds a small overhead that is essential for genuine zero trust security.

### Security

Propagated tokens must always be transmitted over encrypted connections never in plain text.

---

## 13. Best Practices

- Always forward the original user token on every downstream call
- Have every downstream service independently validate the propagated token
- Align issuer trust configuration consistently across every service
- Consider token exchange for scenarios needing tighter scope limits
- Never transmit propagated tokens over unencrypted connections

### Key Takeaway

1. Authentication propagation forwards the original user's credential across every downstream call
2. Each downstream service validates the token independently
3. It enables correct per user authorization enforcement throughout a distributed system
4. It is essential for realizing zero trust security principles

