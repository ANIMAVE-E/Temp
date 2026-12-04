# Authentication Across Services

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-authentication-across-services

*Authentication across services confirms who is making each request since a microservices system must verify identity at every hop not just the edge.*

![Module 31 traced a request as it moved through many services while authentication across services confirms who is making each request since a microservices system must verify identity at every hop not just the edge](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326914456-172003152.png)

---

## 1. What is Authentication Across Services?

A client proves its identity once at the systems entry point.

A token representing that identity is carried into downstream calls.

Each service verifies the token before trusting who made the request.

> 💡 **Definition**
> 
> Authentication across services is the practice where a client proves its identity once at the systems entry point a token representing that identity is carried into downstream calls and each service verifies the token before trusting who made the request.

---

## 2. Why Authentication Across Services Matters

Trusting any request that arrives from inside the internal network leaves the system exposed if any single service is ever compromised.

Requiring every service to verify identity on every request instead contains the blast radius even when one service is compromised.

### What Consistent Authentication Provides

- A contained blast radius when one internal service is breached
- Confidence that every request carries a verified identity
- One consistent identity model across every service boundary
- A foundation that authorization decisions can safely build on

---

## 3. Analogy: A Building With Floor Level Badge Checks

Picture a building where every floor has its own badge check at the elevator where a badge accepted in the lobby is not automatically trusted upstairs and each floor independently confirms the badge before granting entry.

> 💡 **Analogy**
> 
> A building where every floor has its own badge check at the elevator has a badge accepted in the lobby not automatically trusted upstairs. Each floor independently confirms the badge before granting entry regardless of how the visitor arrived. Services in a microservices system verify identity that same way at every internal boundary.

![A building where every floor has its own badge check at the elevator where a badge accepted in the lobby is not automatically trusted upstairs and each floor independently confirms the badge before granting entry](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326915073-547473745.png)

---

## 4. Core Concepts

A few core ideas define exactly how authentication across services behaves.

### 4.1 Proving Identity Once

A client proves its identity once at the systems entry point.

### 4.2 Carrying The Token Forward

A token representing that identity is carried into downstream calls.

### 4.3 Independent Verification

Each service verifies the token before trusting who made the request.

![Core authentication ideas including a client proves its identity once at the systems entry point a token representing that identity is carried into downstream calls and each service verifies the token before trusting who made the request](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326915664-345701929.png)

---

## 5. How It Works

An identity established at login travels with the request and gets checked again at every service boundary.

1. A user logs in and receives a signed identity token from auth server
2. The client attaches that token to every outgoing api request
3. The gateway validates the token before routing the request onward
4. Each downstream service independently revalidates the same token

![User logging in and receiving a signed identity token from auth server the client attaching that token to every outgoing api request the gateway validating the token before routing the request onward and each downstream service independently revalidating the same token](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326916261-544117733.png)

---

## 6. Architecture & Components

Consistent authentication needs a shared token format and a verification step baked into every service.

- An identity provider that issues signed tokens after login
- A gateway that performs the first layer of token validation
- A shared library each service uses to verify tokens locally
- A key distribution mechanism so every service can check signatures

| Trust Model Choice | Tradeoff |
|---|---|
| Trusting any request that arrives from inside the internal network | Leaves the system exposed if any single service is ever compromised |
| Requiring every service to verify identity on every request instead | Contains the blast radius even when one service is compromised |

---

## 7. Setup & Configuration

Enabling resource server token verification needs only the issuer address in Spring Security configuration.

**yaml**

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://auth-server/realms/platform
```

This exact configuration tells the service where to fetch signing keys used to independently verify every incoming token.

---

## 8. Basic Implementation

Requiring authentication on every endpoint by default is a common starting posture before layering fine grained rules.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .anyRequest().authenticated()
).oauth2ResourceServer(oauth2 -> oauth2.jwt());
```

This exact configuration rejects any request lacking a valid verified token before it reaches application logic.

---

## 9. Advanced Concepts

Choosing implicit network trust versus explicit per request verification changes how far a single breach can spread.

### 9.1 Implicit Network Trust

Trusting any request that arrives from inside the internal network leaves the system exposed if any single service is ever compromised.

### 9.2 Explicit Per Request Verification

Requiring every service to verify identity on every request instead contains the blast radius even when one service is compromised.

![Trusting any request that arrives from inside the internal network leaving the system exposed if any single service is ever compromised compared to requiring every service to verify identity on every request instead which contains the blast radius even when one service is compromised](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326916842-975369116.png)

---

## 10. Practical / Real-World Usage

Containing a compromised internal service shows exactly why per service verification matters beyond the network perimeter.

- An attacker compromises one low value internal service through a known bug
- They attempt to call a sensitive service using that foothold alone
- The sensitive service rejects the call since no valid token was presented
- The breach stays contained to the one compromised service

![Attacker compromising one low value internal service through a known bug them attempting to call a sensitive service using that foothold alone and the sensitive service rejecting the call since no valid token was presented](../images/spring-boot-microservices-a-to-z-authentication-across-services/1788326917408-283845452.png)

---

## 11. Error Handling & Troubleshooting

Most authentication issues trace back to an expired token a key mismatch or a service missing verification entirely.

| Problem | Likely Cause | Fix |
|---|---|---|
| Valid tokens are rejected as invalid | The service is fetching signing keys from the wrong issuer | Verify the issuer uri matches the identity provider exactly |
| Requests succeed without any token | A service was left without resource server verification enabled | Add oauth2 resource server verification to the missing service |
| Tokens expire mid request chain | Token lifetime is too short for the full call chain duration | Increase token lifetime or reduce chain length where possible |
| Downstream calls fail after the gateway succeeds | The gateway validated the token but never forwarded it onward | Ensure the gateway passes the original token to downstream calls |

> **Note**
> 
> Authentication across services only contains a breach when every service independently verifies identity rather than trusting the network alone.

---

## 12. Testing Performance & Security

### Testing

Verify a request without a token is rejected by every service not just the gateway.

### Performance

Local token verification using cached signing keys keeps authentication overhead low even under high request volume.

### Security

Never rely on network location alone as proof of identity since internal networks can be breached like any other boundary.

---

## 13. Best Practices

- Verify identity independently at every service not just the gateway
- Never trust a request based on network location alone
- Keep token lifetimes short enough to limit exposure if leaked
- Cache signing keys locally to keep verification fast
- Audit every service to confirm verification is enabled

### Key Takeaway

1. Authentication across services verifies identity at every hop
2. A signed token carries identity from login through every call
3. Per service verification contains the blast radius of a breach
4. The next topic covers authorization decisions built on that identity

