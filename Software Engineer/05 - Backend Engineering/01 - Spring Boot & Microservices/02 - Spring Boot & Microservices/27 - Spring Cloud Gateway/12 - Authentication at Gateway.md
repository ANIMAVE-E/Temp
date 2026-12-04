# Authentication at Gateway

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-authentication-at-gateway

*Authentication at Gateway verifies who is calling before anything else so only verified requests ever reach any internal service instead of every service independently checking credentials.*

![Header manipulation covered trusting verified headers internally while authentication at gateway verifies who is calling before anything else since only verified requests ever reach any internal service](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181265076-601733319.png)

---

## 1. What is Authentication at Gateway?

An authentication filter inspects the incoming credential.

Invalid or missing credentials are rejected immediately.

Verified identity is passed downstream as a trusted header.

> 💡 **Definition**
> 
> Authentication at gateway is the practice of validating a caller's credential at the gateway boundary before forwarding so internal services only ever receive requests carrying an already verified identity.

---

## 2. Why Authentication at Gateway Matters

Authenticating separately inside every downstream service duplicates token validation logic and risks inconsistency.

Authenticating once at the gateway instead lets every downstream service trust an already verified identity.

### What Gateway Authentication Provides

- One consistent authentication policy applied to every request
- No duplicated token validation logic scattered across services
- Faster rejection of invalid requests before they burden internal services
- A trusted identity header services can rely on without re verifying

---

## 3. Analogy: A Guarded Building Lobby

Picture a guarded building lobby that checks id before the elevators where no visitor reaches any floor without signing in at the front desk and every floor trusts that whoever arrived was already verified.

> 💡 **Analogy**
> 
> A guarded building lobby that checks id before the elevators has no visitor reach any floor without signing in at the front desk. Every floor trusts that whoever arrived was already verified rather than checking id again. Authentication at gateway verifies a request that exact same way before anything downstream.

![A guarded building lobby that checks id before the elevators where no visitor reaches any floor without signing in at the front desk and every floor trusts that whoever arrived was already verified](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181265982-295571704.png)

---

## 4. Core Concepts

A few core ideas define exactly how authentication at the gateway behaves.

### 4.1 Credential Inspection

An authentication filter inspects the incoming credential.

### 4.2 Immediate Rejection

Invalid or missing credentials are rejected immediately.

### 4.3 Trusted Identity Forwarding

Verified identity is passed downstream as a trusted header.

![Core gateway authentication ideas including an authentication filter inspects the incoming credential invalid or missing credentials are rejected immediately and verified identity is passed downstream as a trusted header](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181266768-658819970.png)

---

## 5. How It Works

Every request is validated once at the gateway before it ever reaches an internal service.

1. A request arrives carrying a bearer token or session credential
2. An authentication filter validates that credential
3. An invalid credential is rejected with an unauthorized response
4. A valid credential lets the request continue with identity attached

![Request arriving carrying a bearer token or session credential an authentication filter validating that credential an invalid credential being rejected with an unauthorized response and a valid credential letting the request continue with identity attached](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181267704-84878917.png)

---

## 6. Architecture & Components

Gateway authentication combines a filter a validation mechanism and identity propagation into one boundary layer.

- An authentication filter running early in the filter chain
- A token validation mechanism such as JWT signature verification
- Header manipulation to attach verified identity downstream
- Immediate short circuit rejection for invalid credentials

| Authentication Placement | Tradeoff |
|---|---|
| Authenticating separately inside every downstream service | Duplicates token validation logic and risks inconsistency |
| Authenticating once at the gateway instead | Lets every downstream service trust an already verified identity |

---

## 7. Setup & Configuration

Spring Security integration on the gateway validates a bearer token before any route forwards a request.

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: https://auth.example.com
```

This exact configuration validates incoming JWT tokens against the configured issuer before the gateway forwards any request.

---

## 8. Basic Implementation

A global filter can extract and forward the verified identity as a trusted header.

**java**

```java
@Component
public class IdentityForwardingFilter implements GlobalFilter, Ordered { public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) { return exchange.getPrincipal().flatMap(principal -> { exchange.getRequest().mutate().header("X-Verified-User", principal.getName()); return chain.filter(exchange); }); } public int getOrder() { return 0; }
}
```

This exact filter forwards the authenticated principal's name as a trusted header once Spring Security has already verified the token.

---

## 9. Advanced Concepts

Choosing per service authentication versus gateway level authentication dramatically affects consistency and performance.

### 9.1 Per Service Authentication

Authenticating separately inside every downstream service duplicates token validation logic and risks inconsistency.

### 9.2 Gateway Level Authentication

Authenticating once at the gateway instead lets every downstream service trust an already verified identity.

![Authenticating separately inside every downstream service duplicating token validation logic and risking inconsistency compared to authenticating once at the gateway instead letting every downstream service trust an already verified identity](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181268399-298636310.png)

---

## 10. Practical / Real-World Usage

A mobile app sending an expired token shows exactly how gateway rejection protects internal services.

- A mobile app sends a request with an expired access token
- The gateway rejects it immediately with an unauthorized response
- No internal service ever sees or processes that expired request
- Downstream services never spend resources on invalid traffic

![Mobile app sending a request with an expired access token with the gateway rejecting it immediately with an unauthorized response so no internal service ever sees or processes that expired request](../images/spring-boot-microservices-a-to-z-authentication-at-gateway/1788181269091-719621287.png)

---

## 11. Error Handling & Troubleshooting

Most gateway authentication issues trace back to token validation configuration or identity propagation gaps.

| Problem | Likely Cause | Fix |
|---|---|---|
| Valid tokens are rejected unexpectedly | The issuer or signing key configuration does not match the token source | Verify issuer uri and signing key configuration against the actual token issuer |
| Internal services cannot see who made the request | Identity was never forwarded as a header after authentication | Add identity forwarding logic after successful authentication |
| An expired token is accepted incorrectly | Expiration validation was not properly enabled | Confirm token expiration is actively checked during validation |
| Authentication adds noticeable latency | Token validation performs an expensive remote call on every request | Cache issuer keys locally rather than fetching them per request |

> **Note**
> 
> Authentication at the gateway only protects a platform when every route requires it consistently rather than leaving some routes unintentionally open.

---

## 12. Testing Performance & Security

### Testing

Verify both valid and invalid credentials produce exactly the expected accept or reject behavior at the gateway.

### Performance

Caching signing keys locally avoids an expensive remote call on every single authenticated request.

### Security

Gateway authentication is only as strong as the token validation logic behind it so signature and expiration checks must be thorough.

---

## 13. Best Practices

- Authenticate consistently at the gateway rather than per service
- Cache signing keys locally to avoid per request remote calls
- Forward verified identity as a trusted header for downstream use
- Ensure every route requires authentication unless deliberately public
- Monitor rejection rates for signs of credential related issues

### Key Takeaway

1. Authentication at the gateway verifies identity before any internal service is reached
2. It removes the need for every service to duplicate token validation logic
3. Verified identity is forwarded downstream as a trusted header
4. It sets up the authorization checks covered in the very next topic

