# Token-based Authentication

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-token-based-authentication

*Token-based authentication issues a client a portable token that proves identity on every later request without any server side session lookup.*

![A login issuing a self contained token that the client stores and attaches to later requests through an Authorization header](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000593671-458657527.png)

---

## 1. What is Token-based Authentication?

Token-based authentication issues a token once during login and expects the client to attach that token to every later request.

The token is most commonly sent through an Authorization header using the Bearer scheme.

Unlike session-based authentication the server does not need to keep a session store to remember who this client is.

A token can be opaque and require a database lookup or self contained like JWT carrying its own verifiable claims.

> 💡 **Definition**
> 
> Token-based authentication issues a portable token during login that the client attaches to every later request typically through a Bearer Authorization header.

---

## 2. Why Token-based Authentication Matters

Modern applications often span multiple services and multiple client types such as web mobile and third party integrations.

A portable token works consistently across all of them without depending on cookies or a shared session store.

### What Token-based Authentication Provides

- A credential that travels naturally across different client platforms
- No dependency on server side session storage for basic verification
- Straightforward horizontal scaling since any server can verify a self contained token
- A natural fit for stateless REST APIs and microservice architectures

---

## 3. Analogy: A Sealed Passport Instead Of A Coat Check Ticket

Think of token-based authentication like a sealed passport a traveler carries themselves rather than a coat check ticket tied to one cloakroom.

> 💡 **Analogy**
> 
> A coat check ticket only means something at the one cloakroom that issued it. A sealed passport is different. Any border checkpoint can verify it directly using its own seal without calling back to the office that issued it. Token-based authentication works the same way letting any server verify the token directly.

![A traveler carrying one sealed passport verified independently at two different border checkpoints](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000594231-488962359.png)

---

## 4. Core Concepts

A few core ideas describe how tokens carry identity across requests.

### 4.1 Bearer Tokens

A bearer token grants access to whoever presents it which is why it must always travel over an encrypted connection.

### 4.2 Opaque Versus Self Contained Tokens

An opaque token requires a server side lookup to resolve while a self contained token like JWT carries its own verifiable claims.

### 4.3 Statelessness

A self contained token lets a server verify a request without querying any shared session store at all.

![A bearer token split into an opaque reference style and a self contained style with no server side session required](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000594890-382637073.png)

---

## 5. How It Works

A token is issued once and then reused across many independent requests.

1. A user submits valid login credentials
2. The server issues a token representing that authenticated identity
3. The client stores the token and returns it on every later request
4. Each request attaches the token through a Bearer Authorization header
5. The server verifies the token and processes the request accordingly

![A login issuing a token that the client stores and later attaches as a bearer header for the server to verify](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000595494-374832781.png)

---

## 6. Architecture & Components

A handful of moving pieces make up a typical token based scheme.

- A token issuing endpoint typically reached through login
- The Authorization header carrying the token on every request
- A verification step performed independently by any receiving server
- An optional token store only needed for opaque tokens or revocation

| Aspect | Session-based | Token-based |
|---|---|---|
| Server state | Requires a session store | Can be fully stateless |
| Scaling | Needs sticky sessions or a shared store | Any server can verify independently |
| Revocation | Simple session invalidation | Harder for self contained tokens |
| Typical carrier | Cookie sent automatically | Authorization header set explicitly |

---

## 7. Setup & Configuration

A stateless configuration typically disables session creation entirely.

**java**

```java
http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
```

STATELESS tells Spring Security never to create or use an HttpSession for authentication state.

---

## 8. Basic Implementation

A minimal filter reads a token from the Authorization header on every request.

**java**

```java
String header = request.getHeader("Authorization");
if (header!= null && header.startsWith("Bearer ")) { String token = header.substring(7); // verify token and populate SecurityContext
}
```

The exact verification logic depends entirely on which token format the application chooses such as JWT covered in the next few topics.

---

## 9. Advanced Concepts

Revocation is the single hardest problem token based schemes need to solve.

### 9.1 The Revocation Challenge

A self contained token remains valid until it expires even if the server wants to revoke it early which forces teams toward short expiry windows or a server side blocklist.

### 9.2 Combining Short Expiry With Refresh Tokens

A short lived access token paired with a longer lived refresh token limits exposure while still avoiding constant re login.

![A token issued with an expiry facing a revocation need addressed through a blocklist check or a short expiry window](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000596060-139594092.png)

---

## 10. Practical / Real-World Usage

A mobile app talking to several backend services shows token based authentication at its most natural.

- The mobile app authenticates once and receives a single token
- That same token is reused across the orders payments and notifications services
- Each service verifies the token independently without a shared session store
- No cookies or sticky routing are required anywhere in this flow

![A mobile app reusing the same bearer token across an orders service a payments service and a notifications service](../images/spring-boot-microservices-a-to-z-token-based-authentication/1788000596658-231852326.png)

---

## 11. Error Handling & Troubleshooting

Most token based problems come from expiry handling or an inconsistent verification step.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests fail right after a token should still be valid | Clock drift between issuing and verifying servers | Synchronize server clocks and allow a small expiry tolerance |
| A revoked token still grants access | The token is self contained with no revocation check in place | Add a short expiry or a blocklist check for sensitive tokens |
| Tokens leak through browser history or logs | The token was placed in a URL query parameter instead of a header | Always send tokens through the Authorization header never a URL |
| Different services disagree on whether a token is valid | Inconsistent verification logic across services | Centralize verification logic or share the same verification library |

> **Note**
> 
> Never place a bearer token inside a URL. Query parameters end up in server logs browser history and referrer headers far too easily.

---

## 12. Testing Performance & Security

### Testing

Test token issuance token verification and expiry handling with both valid and deliberately expired or tampered tokens.

### Performance

Self contained token verification avoids a database round trip which is one of the main performance advantages over session lookups.

### Security

Always require HTTPS for any endpoint accepting a bearer token since anyone who intercepts it can impersonate the original client.

---

## 13. Best Practices

- Always transmit tokens through the Authorization header never a URL
- Keep access token lifetimes short and pair them with a refresh token
- Enforce HTTPS everywhere a bearer token could be intercepted
- Choose self contained tokens for stateless scaling or opaque tokens when easy revocation matters more
- Centralize token verification logic across services rather than duplicating it

### Key Takeaway

1. Token-based authentication issues a portable token instead of a server side session
2. Bearer tokens travel through the Authorization header on every request
3. Self contained tokens avoid a database lookup but complicate revocation
4. Short expiry windows paired with refresh tokens balance security and convenience

