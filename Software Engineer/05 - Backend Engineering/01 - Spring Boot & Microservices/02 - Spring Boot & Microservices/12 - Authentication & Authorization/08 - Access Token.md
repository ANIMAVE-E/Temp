# Access Token

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-access-token

*An access token is a short lived credential a client attaches to every API request to prove it is authorized to act on a user's behalf.*

![A login issuing a short lived access token that gets used on later API requests](../images/spring-boot-microservices-a-to-z-access-token/1788001014287-76316255.png)

---

## 1. What is an Access Token?

An access token is the credential a client presents on every API request after authenticating.

It is deliberately short lived often expiring within minutes rather than hours or days.

It commonly carries a scope claim limiting exactly which resources or actions it authorizes.

In a JWT based system the access token is usually itself a signed JWT carrying these claims directly.

> 💡 **Definition**
> 
> An access token is a short lived credential attached to API requests that authorizes specific actions and typically expires within minutes to limit exposure if leaked.

---

## 2. Why Access Token Matters

A short expiry window means a leaked access token only remains dangerous for a limited amount of time.

Scoping the token further limits the blast radius of any single leak to only the actions that specific token was ever allowed to perform.

### What Access Token Provides

- A lightweight credential attached to every authorized API call
- A short expiry window that naturally limits exposure from a leak
- Scope claims that narrow exactly what the token can be used for
- A stateless way for any resource server to verify the caller's authorization

---

## 3. Analogy: A Single Day Event Wristband

Think of an access token like a wristband handed out at an event that only works for that one day.

> 💡 **Analogy**
> 
> A single day wristband gets you into the venue today but stops working tomorrow no matter what. Losing it only matters for the rest of today rather than forever. An access token behaves the same way expiring quickly so a lost or stolen one only stays useful for a short window.

![An event attendee wearing a single day wristband that grants access for today only](../images/spring-boot-microservices-a-to-z-access-token/1788001014910-31071099.png)

---

## 4. Core Concepts

A few properties distinguish an access token from other token types covered in this module.

### 4.1 Short Expiry

Access tokens typically expire within minutes which is what makes short expiry values in the exp claim so central to their design.

### 4.2 Scope

A scope claim describes exactly what actions or resources the token authorizes such as read:orders or write:orders.

### 4.3 Carried As A Bearer Token

An access token is almost always sent through the Authorization header using the Bearer scheme on every API request.

![An access token carrying a short expiry claim a scope claim and being sent as a bearer header](../images/spring-boot-microservices-a-to-z-access-token/1788001015559-988788117.png)

---

## 5. How It Works

An access token flows from login through every subsequent API call until it expires.

1. A user authenticates successfully and receives an access token
2. That token carries a short exp claim and often a scope claim
3. The client attaches the token to every API request through a Bearer header
4. A receiving resource server verifies the token and checks it has not expired
5. A valid unexpired token allows the request while an expired one is rejected

![A login issuing an access token attached to later API requests and verified for validity and expiry](../images/spring-boot-microservices-a-to-z-access-token/1788001016366-986436847.png)

---

## 6. Architecture & Components

A few cooperating pieces make access tokens work smoothly across a system.

- The issuing authentication or authorization server
- The exp claim controlling the short validity window
- The scope claim narrowing what the token authorizes
- Every resource server that verifies the token on incoming requests

| Aspect | Access Token |
|---|---|
| Typical lifetime | Minutes |
| Primary purpose | Authorizing individual API requests |
| Carried as | Bearer Authorization header |
| Common claim | scope describing allowed actions |

---

## 7. Setup & Configuration

A short expiry is set directly when the token is built.

**java**

```java
String accessToken = Jwts.builder().subject("alice").claim("scope", "read:orders write:orders").expiration(Date.from(Instant.now().plus(Duration.ofMinutes(15)))).signWith(signingKey).compact();
```

Fifteen minutes is a common starting point though the exact value depends on the application's own risk tolerance.

---

## 8. Basic Implementation

A resource server checks both validity and scope before allowing a request through.

**java**

```java
Claims claims = Jwts.parser().verifyWith(signingKey).build().parseSignedClaims(accessToken).getPayload(); String scope = claims.get("scope", String.class);
if (!scope.contains("write:orders")) { throw new AccessDeniedException("Insufficient scope");
}
```

This kind of scope check runs alongside normal signature and expiry verification rather than replacing it.

---

## 9. Advanced Concepts

Scoping access tokens narrowly is one of the most effective ways to limit damage from a leak.

### 9.1 Narrow Versus Broad Scopes

A token scoped only to read:profile cannot be misused to modify payment data even if it leaks which is a direct security benefit over one broad unscoped token.

### 9.2 Access Token Versus ID Token

An access token authorizes API calls while an ID token from OpenID Connect describes who the user is for the client application itself. The two serve different purposes even though both are often JWTs.

![A broad unscoped token replaced by narrower scoped access tokens for reading and writing orders](../images/spring-boot-microservices-a-to-z-access-token/1788001017315-282976066.png)

---

## 10. Practical / Real-World Usage

A mobile client with a narrowly scoped token shows this design paying off directly.

- A mobile app receives an access token scoped only to read:profile
- That token successfully authorizes calls to the profile service
- The same token is correctly rejected by the payments service since it lacks the required scope
- This limits what a compromised token could be used for

![A mobile client's narrowly scoped access token succeeding against a profile service but rejected by a payments service](../images/spring-boot-microservices-a-to-z-access-token/1788001018009-202238027.png)

---

## 11. Error Handling & Troubleshooting

Most access token problems come from expiry handling or scope mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests fail shortly after login with an expired token error | The access token's short expiry window was reached | Use the refresh token flow to obtain a new access token |
| A valid token is rejected for insufficient scope | The token was issued without the scope the endpoint requires | Request the correct scope during the original authorization step |
| Clients constantly re-authenticate with full credentials | No refresh token flow was implemented alongside the short lived access token | Pair access tokens with a refresh token flow to avoid repeated logins |
| Access tokens remain valid far longer than intended | The exp claim was set with an overly generous duration | Tighten the expiry window to match the application's actual risk tolerance |

> **Note**
> 
> A short expiry alone does not eliminate risk. Combine it with narrow scopes and HTTPS everywhere the token travels.

---

## 12. Testing Performance & Security

### Testing

Test that an expired access token is rejected and that a token lacking a required scope is denied even when otherwise valid.

### Performance

Verifying a self contained access token avoids a database round trip which keeps per request overhead low.

### Security

Keep access tokens short lived and narrowly scoped so a single leaked token causes the smallest possible amount of damage.

---

## 13. Best Practices

- Keep access token lifetimes short typically measured in minutes
- Scope every access token as narrowly as the client's actual need requires
- Pair short lived access tokens with a refresh token flow
- Always require HTTPS anywhere an access token travels
- Verify both signature expiry and scope on every protected request

### Key Takeaway

1. An access token is a short lived credential authorizing individual API requests
2. Scope claims narrow exactly what a token is allowed to do
3. Short expiry limits how long a leaked token remains dangerous
4. Access tokens differ from ID tokens and refresh tokens in purpose

