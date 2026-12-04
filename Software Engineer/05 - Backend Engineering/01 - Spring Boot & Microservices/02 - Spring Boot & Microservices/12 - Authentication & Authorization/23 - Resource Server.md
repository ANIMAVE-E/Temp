# Resource Server

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-resource-server

*A resource server hosts protected data and independently verifies every incoming token without ever issuing tokens itself.*

![A resource server verifying a presented token independently before returning protected data](../images/spring-boot-microservices-a-to-z-resource-server/1788002135676-281008060.png)

---

## 1. What is a Resource Server?

A resource server is the system hosting the actual protected data a client wants to access.

It never authenticates the resource owner and never issues tokens. That responsibility belongs entirely to the authorization server.

Its job is to independently verify a presented token and enforce whatever scope that token carries.

In a typical Spring Boot microservices setup nearly every backend API plays this resource server role.

> 💡 **Definition**
> 
> A resource server is the system hosting protected data that independently verifies presented tokens and enforces their scope without ever issuing tokens itself.

---

## 2. Why Resource Server Matters

Every backend API in an OAuth2 secured system needs a clear consistent way to decide whether to honor a request.

Understanding this role cleanly separates data hosting concerns from identity and consent concerns handled elsewhere.

### What The Resource Server Role Provides

- A clean separation between hosting data and issuing credentials
- Independent stateless token verification with no shared session store
- Consistent scope enforcement across every protected endpoint
- A pattern that scales cleanly to many separate backend services

---

## 3. Analogy: A Records Room That Checks Badges Rather Than Issuing Them

Think of a resource server like a locked records room that only checks a visitor's badge at the door rather than being the office that issued that badge in the first place.

> 💡 **Analogy**
> 
> The records room clerk never hands out badges. That happens somewhere else entirely. The clerk's only job is checking whether a presented badge is genuine and whether it covers this specific room. A resource server plays that exact same narrow role checking tokens rather than issuing them.

![A locked records room checking a visitor's badge at the door before allowing access to filed documents](../images/spring-boot-microservices-a-to-z-resource-server/1788002136235-930717623.png)

---

## 4. Core Concepts

Four responsibilities together define what a resource server does.

### 4.1 Hosting Protected Data

The resource server owns the actual data or functionality being protected.

### 4.2 Validating Tokens Independently

It verifies a presented token's signature and claims on its own using published keys rather than calling back to the authorization server for every request.

### 4.3 Enforcing Scope

It checks that the token's granted scope covers the specific action being requested.

### 4.4 Never Issuing Tokens

Token issuance always remains the authorization server's job never the resource server's.

![A resource server hosting data validating tokens independently enforcing scope and never issuing tokens itself](../images/spring-boot-microservices-a-to-z-resource-server/1788002136805-917679460.png)

---

## 5. How It Works

Every protected request follows the same short verification sequence.

1. A request arrives carrying a bearer token
2. The resource server fetches or uses cached public keys from the authorization server's JWKS endpoint
3. The token's signature is verified against those keys
4. The token's scope is checked against what the requested action requires
5. A sufficient scope allows the request while an insufficient one is rejected

![A request's token verified against published keys and checked for sufficient scope before data is served or denied](../images/spring-boot-microservices-a-to-z-resource-server/1788002137455-290120638.png)

---

## 6. Architecture & Components

A resource server relies on a small set of pieces elsewhere in this module.

- A configured trust relationship with a specific authorization server
- Cached public keys fetched from that server's JWKS endpoint
- Scope based authorization rules applied to each endpoint
- No local session store since verification is entirely stateless

| Role | Resource Server's Relationship |
|---|---|
| Authorization server | Trusted issuer whose tokens this server verifies |
| Client | Presents tokens on behalf of the resource owner |
| Resource owner | Never interacts with the resource server directly for authentication |

---

## 7. Setup & Configuration

The resource server starter dependency equips a Spring Boot application for this exact role.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
</dependency>
```

This dependency and its accompanying issuer-uri configuration are covered in full depth in the dedicated Spring Security OAuth2 Resource Server topic later in this module.

---

## 8. Basic Implementation

A basic resource server enforces scope through method security once tokens are validated.

**java**

```java
@GetMapping("/orders")
@PreAuthorize("hasAuthority('SCOPE_orders.read')")
List<Order> listOrders() { return orderRepository.findAll();
}
```

SCOPE_ is the conventional prefix Spring Security applies to a JWT's scope claim entries when exposing them as authorities.

---

## 9. Advanced Concepts

Several resource servers commonly share trust in the exact same authorization server.

### 9.1 Multiple Resource Servers One Authorization Server

Many independent backend services can each trust the same central authorization server without duplicating any authentication logic among themselves.

### 9.2 Scope Versus Role

OAuth2 scope describes what a client application was authorized to do while a role more often describes what the underlying user is permitted to do. A well designed resource server may check both together.

![One authorization server trusted independently by both an orders resource server and a payments resource server](../images/spring-boot-microservices-a-to-z-resource-server/1788002138020-769486712.png)

---

## 10. Practical / Real-World Usage

A read only mobile integration shows scope enforcement working exactly as intended.

- A mobile app receives a token scoped only to orders.read
- A GET request to list orders succeeds since it matches that granted scope
- A DELETE request to remove an order is rejected since the token lacks a write scope
- The resource server enforces this boundary without ever contacting the authorization server for this specific decision

![A mobile app's read only scoped token allowing a GET request but being rejected on a DELETE request](../images/spring-boot-microservices-a-to-z-resource-server/1788002138589-420198666.png)

---

## 11. Error Handling & Troubleshooting

Most resource server problems come from scope confusion or a broken trust relationship.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every request is rejected despite a valid token | The resource server does not trust the token's actual issuer | Verify the issuer-uri matches the authorization server that issued the token |
| A properly scoped token is still denied | The expected authority string does not match the SCOPE_ prefix convention | Confirm the exact authority name including the SCOPE_ prefix |
| A resource server accidentally tries to issue its own tokens | Token issuance logic was mistakenly added to a resource server | Remove token issuance and delegate that responsibility to the authorization server |
| Scope enforcement is inconsistent across endpoints | Some endpoints check scope while others forgot to | Apply scope checks consistently across every protected endpoint |

> **Note**
> 
> A resource server should never issue tokens. If token issuance logic appears inside a resource server the architecture has likely drifted from the intended role separation.

---

## 12. Testing Performance & Security

### Testing

Test each endpoint with tokens carrying sufficient and insufficient scope to confirm consistent enforcement.

### Performance

Cached JWKS keys mean signature verification adds negligible latency once the initial key fetch has completed.

### Security

Enforce scope on every protected endpoint rather than relying only on broad authentication without checking the actual granted permissions.

---

## 13. Best Practices

- Keep resource servers focused purely on hosting data and verifying tokens
- Never let token issuance logic creep into a resource server
- Apply scope checks consistently across every protected endpoint
- Cache JWKS keys appropriately rather than fetching them on every request
- Document exactly which authorization server each resource server trusts

### Key Takeaway

1. A resource server hosts protected data and verifies tokens independently
2. It never authenticates users or issues tokens itself
3. Scope enforcement decides exactly what an already valid token is allowed to do
4. Many resource servers commonly share trust in one central authorization server

