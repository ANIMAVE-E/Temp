# Secure Internal APIs

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-secure-internal-apis

*Securing internal APIs applies authorization decisions to every hidden endpoint since internal only endpoints are not safe just because they are unpublished.*

![Role and permission rules covered how decisions get made per request while securing internal apis applies those decisions to every hidden endpoint since internal only endpoints are not safe just because they are unpublished](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415226061-514492405.png)

---

## 1. What is Securing Internal APIs?

Internal endpoints are never exposed through the public gateway.

Every internal call still carries a verifiable service identity.

Network segmentation and authentication work together not alone.

> 💡 **Definition**
> 
> Securing internal APIs is the practice where internal endpoints are never exposed through the public gateway every internal call still carries a verifiable service identity and network segmentation and authentication work together not alone.

---

## 2. Why Securing Internal APIs Matters

Trusting network isolation alone as proof a request is legitimate leaves internal endpoints wide open if network boundaries ever slip.

Combining network isolation with token validation instead keeps internal endpoints protected even if a network boundary fails.

### What Layered Internal Security Provides

- Protection that survives a single misconfigured network rule
- A consistent security posture across public and internal endpoints
- Reduced risk from lateral movement inside a compromised network
- Confidence during audits that internal apis are not silently exposed

---

## 3. Analogy: A Locked Back Office Door

Picture a back office door that still needs a lock even though it is hidden from customers where being out of public view does not mean the door cannot be found and anyone who wanders into the back hallway can try the handle anyway.

> 💡 **Analogy**
> 
> A back office door that still needs a lock even though it is hidden from customers has being out of public view not mean the door cannot be found. Anyone who wanders into the back hallway can try the handle anyway without a lock in place. Internal APIs need that same lock regardless of how hidden they are.

![A back office door that still needs a lock even though it is hidden from customers where being out of public view does not mean the door cannot be found and anyone who wanders into the back hallway can try the handle anyway](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415226766-383124683.png)

---

## 4. Core Concepts

A few core ideas define exactly how secured internal APIs behave.

### 4.1 No Public Exposure

Internal endpoints are never exposed through the public gateway.

### 4.2 Verifiable Service Identity

Every internal call still carries a verifiable service identity.

### 4.3 Layered Protection

Network segmentation and authentication work together not alone.

![Core internal api security ideas including internal endpoints are never exposed through the public gateway every internal call still carries a verifiable service identity and network segmentation and authentication work together not alone](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415227425-399208370.png)

---

## 5. How It Works

Network boundaries and token checks layer together so a single failure does not leave the endpoint exposed.

1. A service exposes an internal only endpoint for batch operations
2. Network rules keep that endpoint unreachable from outside the cluster
3. Calls that do reach it still carry a service to service token
4. The service validates that token before executing any sensitive logic

![Service exposing an internal only endpoint for batch operations network rules keeping that endpoint unreachable from outside the cluster calls that do reach it still carrying a service to service token and the service validating that token before executing any sensitive logic](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415228120-801819537.png)

---

## 6. Architecture & Components

Internal API security combines network policy with the same authentication layer used for public traffic.

- Network policies restricting internal endpoints to cluster traffic
- Service to service authentication applied to internal calls too
- Consistent authorization rules regardless of endpoint visibility
- Monitoring that flags unexpected calls to internal only routes

| Protection Strategy Choice | Tradeoff |
|---|---|
| Trusting network isolation alone as proof a request is legitimate | Leaves internal endpoints wide open if network boundaries ever slip |
| Combining network isolation with token validation instead | Keeps internal endpoints protected even if a network boundary fails |

---

## 7. Setup & Configuration

Requiring authentication on internal routes needs the same resource server configuration used for public facing services.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers("/internal/**").hasAuthority("SCOPE_internal")
    .anyRequest().authenticated()
).oauth2ResourceServer(oauth2 -> oauth2.jwt());
```

This exact configuration requires a dedicated internal scope for internal routes on top of standard authentication.

---

## 8. Basic Implementation

Combining a network policy with token validation is a common minimal setup for a batch processing endpoint.

**yaml**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: internal-only
spec:
  podSelector:
    matchLabels:
      app: batch-service
  ingress:
    - from:
        - namespaceSelector: {}
```

This exact policy restricts inbound traffic to the batch service to sources inside the same cluster namespace boundary.

---

## 9. Advanced Concepts

Choosing network isolation alone versus layered protection changes how the system behaves when one control fails.

### 9.1 Network Isolation Alone

Trusting network isolation alone as proof a request is legitimate leaves internal endpoints wide open if network boundaries ever slip.

### 9.2 Layered Protection

Combining network isolation with token validation instead keeps internal endpoints protected even if a network boundary fails.

![Trusting network isolation alone as proof a request is legitimate leaving internal endpoints wide open if network boundaries ever slip compared to combining network isolation with token validation instead which keeps internal endpoints protected even if a network boundary fails](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415228786-565580396.png)

---

## 10. Practical / Real-World Usage

A misconfigured network rule shows exactly why token validation matters even for supposedly hidden endpoints.

- A misconfigured network rule accidentally exposes an internal route
- An outside caller reaches the endpoint but still lacks a valid service token
- The endpoint rejects the call despite the network misconfiguration
- The token layer prevents what would otherwise be a serious exposure

![Misconfigured network rule accidentally exposing an internal route an outside caller reaching the endpoint but still lacking a valid service token and the endpoint rejecting the call despite the network misconfiguration](../images/spring-boot-microservices-a-to-z-secure-internal-apis/1788415229390-27068777.png)

---

## 11. Error Handling & Troubleshooting

Most internal API security issues trace back to a missing network policy an unauthenticated route or an overly permissive rule.

| Problem | Likely Cause | Fix |
|---|---|---|
| An internal route is reachable from outside the cluster | The network policy is missing or too permissive | Tighten the network policy to restrict traffic sources |
| An internal route has no authentication at all | The route was excluded from resource server configuration | Apply the same authentication rules used for public routes |
| A security audit flags an internal endpoint as exposed | The endpoint relied on obscurity rather than explicit protection | Add explicit authentication and network rules to the endpoint |
| Internal calls fail after adding token validation | The calling service lacks the required internal scope | Grant the calling service the internal scope it needs |

> **Note**
> 
> Internal API security only holds up when network isolation and authentication both apply since either one alone can fail silently.

---

## 12. Testing Performance & Security

### Testing

Verify an internal route rejects calls both from outside the network and from inside without a valid token.

### Performance

Applying the same authentication layer used publicly adds no extra overhead specific to internal routes.

### Security

Never assume network position alone proves legitimacy since internal networks can be breached like any other boundary.

---

## 13. Best Practices

- Apply authentication to internal routes just like public ones
- Restrict internal endpoints with explicit network policies
- Never rely on obscurity as the only protection for hidden routes
- Audit internal endpoints regularly for accidental exposure
- Grant internal scopes narrowly to only the services that need them

### Key Takeaway

1. Internal endpoints need the same protection as public ones
2. Network isolation and authentication work best layered together
3. Obscurity alone never counts as real protection
4. The next topic covers CORS configuration for browser based clients

