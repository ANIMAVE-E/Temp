# Service-to-Service Authentication

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-service-to-service-authentication

*Service-to-service authentication protects who can call at all beyond what DTOs between services protected as data shape so every call must prove its identity before any data flows.*

![Dtos between services protected data shape already with service to service authentication protecting who can call at all so every call must prove its identity before any data flows](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163786630-683633074.png)

---

## 1. What is Service-to-Service Authentication?

Service identity is distinct from an end user's identity.

Mutual TLS verifies both sides of every connection.

Token propagation carries the original user context forward through a chain of calls.

> 💡 **Definition**
> 
> Service-to-service authentication is the practice of verifying a caller's service identity before processing a request using mechanisms such as mutual TLS or propagated tokens.

---

## 2. Why Service-to-Service Authentication Matters

Trusting an internal network alone offers no real protection since a single compromised service could otherwise impersonate anything else.

Authenticating every call regardless of its network location follows a zero trust posture.

### What Service-to-Service Authentication Provides

- Verified identity for every service making a call
- Protection against a compromised service impersonating another
- Preserved user context through propagated tokens
- A zero trust security posture across a system

---

## 3. Analogy: A Badge Check At Every Internal Door

Picture a badge check at every internal door in an office building where even employees must badge in between departments and no door is ever left open just because you are inside the building.

> 💡 **Analogy**
> 
> A badge check at every internal door in an office building has even employees badge in between departments. No door is ever left open just because you are inside the building already. Service-to-service authentication enforces that exact same internal badge check.

![A badge check at every internal door in an office building with even employees having to badge in between departments and no door ever left open just because you are inside the building](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163787308-996952154.png)

---

## 4. Core Concepts

A few core ideas define exactly how service-to-service authentication behaves.

### 4.1 Service Identity Distinct From User Identity

Service identity is distinct from an end user's identity.

### 4.2 Mutual TLS

Mutual TLS verifies both sides of every connection.

### 4.3 Token Propagation

Token propagation carries the original user context forward through a chain of calls.

![Core service authentication ideas including service identity is distinct from an end users identity mutual tls verifies both sides of every connection and token propagation carries the original user context forward](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163787958-859623259.png)

---

## 5. How It Works

A credential attached to every outgoing request is what a target service validates.

1. A caller service attaches a credential to its outgoing request
2. The target service validates that credential before processing
3. A valid credential allows the request to proceed normally
4. An invalid or missing credential rejects the request immediately

![Caller service attaching a credential to its outgoing request with target service validating that credential before processing valid credential allowing the request to proceed normally and invalid or missing credential rejecting the request immediately](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163788606-344940481.png)

---

## 6. Architecture & Components

Service-to-service authentication relies on a small set of concrete mechanisms.

- Mutual TLS as a certificate based mechanism
- Service tokens as a credential based mechanism
- Token propagation as what preserves original user context
- An identity provider issuing and validating credentials

| Trust Model | Tradeoff |
|---|---|
| Trusting the internal network alone | Offers no real protection since a compromised service can impersonate anything else inside |
| Zero trust between services instead | Every call is authenticated regardless of network location |

---

## 7. Setup & Configuration

A service can be configured to require a valid client credential on every incoming request.

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: http://auth-server:8080
```

This exact configuration requires every request to carry a valid JWT issued by the trusted auth server.

---

## 8. Basic Implementation

A caller attaches its service token to every outgoing REST call.

**java**

```java
public boolean checkStock(String productId) { return inventoryClient.get().uri("/inventory/{id}", productId).header("Authorization", "Bearer " + serviceTokenProvider.getToken()).retrieve().body(InventoryResponse.class).isAvailable();
}
```

This exact call attaches a service token proving order-service's identity to inventory-service.

---

## 9. Advanced Concepts

Choosing between trusting an internal network and enforcing zero trust dramatically affects a system's actual security posture.

### 9.1 Trusting The Internal Network

Trusting the internal network alone offers no real protection since a compromised service can impersonate anything else inside.

### 9.2 Zero Trust Between Services

Zero trust between services instead has every call authenticated regardless of network location.

![Trusting the internal network alone offering no real protection since a compromised service can impersonate anything else inside compared to zero trust between services instead having every call authenticated regardless of network location](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163789221-706651233.png)

---

## 10. Practical / Real-World Usage

Order service calling inventory service with a service token shows exactly why this discipline matters.

- Order service calls inventory service with a service token
- Inventory service validates the token before reserving stock
- A forged request from outside the cluster is rejected immediately
- No implicit trust is ever granted based on network location alone

![Order service calling inventory service with a service token with inventory service validating the token before reserving stock so a forged request from outside the cluster is rejected immediately](../images/spring-boot-microservices-a-to-z-service-to-service-authentication/1788163789790-968032373.png)

---

## 11. Error Handling & Troubleshooting

Most service-to-service authentication related issues trace back to a missing or expired credential.

| Problem | Likely Cause | Fix |
|---|---|---|
| A legitimate service call is unexpectedly rejected | The service token expired or was configured incorrectly | Verify token issuance and refresh logic is working correctly |
| An unauthenticated request somehow reaches a service | The target service never enforced credential validation | Enforce mandatory credential validation on every incoming request |
| User context is lost across a chain of service calls | Token propagation was not implemented for downstream calls | Propagate the original token or a derived context through every call |
| Certificate errors under mutual TLS | Expired or misconfigured certificates between services | Rotate and correctly configure certificates for every service |

> **Note**
> 
> An internal network boundary alone is never a substitute for genuine service-to-service authentication.

---

## 12. Testing Performance & Security

### Testing

Verify a request without a valid credential is rejected by every service enforcing authentication.

### Performance

Credential validation adds a small overhead per call that is essential for genuine security.

### Security

Service-to-service authentication is a core pillar of a zero trust microservices architecture.

---

## 13. Best Practices

- Never trust an internal network boundary alone as sufficient security
- Enforce credential validation on every service's incoming requests
- Propagate user context through every downstream call where relevant
- Rotate credentials and certificates regularly
- Adopt a zero trust posture across the whole system

### Key Takeaway

1. Service-to-service authentication verifies caller identity before processing
2. Mutual TLS and service tokens are common concrete mechanisms
3. Token propagation preserves original user context across call chains
4. A zero trust posture authenticates every call regardless of network location

