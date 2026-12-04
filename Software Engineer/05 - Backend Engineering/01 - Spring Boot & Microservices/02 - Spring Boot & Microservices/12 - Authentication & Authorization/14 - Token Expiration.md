# Token Expiration

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-token-expiration

*Token expiration is the deliberate time boundary encoded in a JWT's exp claim that limits exactly how long a token remains usable.*

![A token issued with an exp claim remaining usable until that time is reached and then rejected](../images/spring-boot-microservices-a-to-z-token-expiration/1788001468319-816057748.png)

---

## 1. What is Token Expiration?

Token expiration is controlled by the exp claim covered earlier which specifies exactly when a token stops being valid.

Choosing the right expiration duration is a genuine design decision balancing security against how often a client must refresh.

Access tokens and refresh tokens deliberately use very different expiration windows suited to their different roles.

A verifier checks this claim as one part of the fuller validation checklist covered earlier in this module.

> 💡 **Definition**
> 
> Token expiration is the deliberately chosen time boundary encoded in a token's exp claim controlling exactly how long that token remains valid for use.

---

## 2. Why Token Expiration Matters

A token with no expiration would remain dangerous forever if it ever leaked.

Choosing the right expiration window is one of the most direct levers an application has over its own security exposure.

### What Thoughtful Expiration Provides

- A natural limit on how long a leaked token stays dangerous
- A predictable trigger for the refresh flow earlier
- A tunable balance between security and how often users must re authenticate
- Clear separation between short lived and long lived credentials

---

## 3. Analogy: A Time Limited Parking Ticket

Think of token expiration like a parking ticket that only remains valid for the exact time window a driver paid for.

> 💡 **Analogy**
> 
> A driver pays for two hours of parking and the ticket is valid exactly that long. Once the window passes the same ticket no longer protects the car from a fine. A token behaves the same way remaining valid only through its exp claim's time window before it must be renewed.

![A parked car with a parking ticket valid within a paid time window before a fine can be issued afterward](../images/spring-boot-microservices-a-to-z-token-expiration/1788001468930-957899885.png)

---

## 4. Core Concepts

A short set of design decisions covers most of what token expiration involves.

### 4.1 Short Access Token Windows

Access tokens typically expire within minutes to limit exposure from a leak as covered in the earlier access token topic.

### 4.2 Longer Refresh Token Windows

Refresh tokens use a much longer window since they are stored more carefully and used far less frequently.

### 4.3 The Security Versus Convenience Tradeoff

A shorter window is generally safer but forces more frequent refresh calls while a longer window is more convenient but riskier if leaked.

![Expiration design balancing a short access token window against a longer refresh token window](../images/spring-boot-microservices-a-to-z-token-expiration/1788001470759-381301554.png)

---

## 5. How It Works

Checking expiration follows a simple comparison on every request.

1. An incoming request carries a token with an exp claim
2. The verifier reads that claim during validation
3. The current time is compared against the exp value
4. A current time still before exp allows the request to proceed
5. A current time past exp results in the request being rejected

![A request's exp claim compared against the current time to decide whether it proceeds or is rejected as expired](../images/spring-boot-microservices-a-to-z-token-expiration/1788001471374-990848233.png)

---

## 6. Architecture & Components

A few decisions together shape an application's overall expiration strategy.

- The exp claim itself set during token issuance
- Separate expiration durations configured for access and refresh tokens
- The verifier's comparison logic checking exp on every request
- The client side refresh trigger reacting to an expired token error

| Token Type | Typical Duration | Rationale |
|---|---|---|
| Access token | Minutes | Limits exposure from a leak on every API call |
| Refresh token | Days to weeks | Balances convenience with more careful storage |
| Password reset token | Minutes | A one time use credential with a very short useful window |

---

## 7. Setup & Configuration

Expiration durations are typically pulled from configuration rather than hardcoded.

**java**

```java
@Value("${app.jwt.access-token-minutes:15}")
private long accessTokenMinutes; @Value("${app.jwt.refresh-token-days:14}")
private long refreshTokenDays;
```

Keeping these values externally configurable makes it easy to tune them without a code change.

---

## 8. Basic Implementation

Applying the configured duration when building a token is a short direct step.

**java**

```java
String accessToken = Jwts.builder().subject(username).expiration(Date.from(Instant.now().plus(Duration.ofMinutes(accessTokenMinutes)))).signWith(signingKey).compact();
```

This same pattern applies with a different duration value when building the corresponding refresh token.

---

## 9. Advanced Concepts

A couple of refinements go beyond the simple fixed expiration model.

### 9.1 Sliding Expiration

Some systems extend a refresh token's window every time it is used rather than counting down from a fixed issuance time keeping active users signed in indefinitely.

### 9.2 Sensitive Operation Windows

A highly sensitive action like changing a password sometimes requires a freshly issued token rather than accepting one nearing its expiry.

![A fixed expiration model contrasted with a sliding expiration model that extends the window on each use](../images/spring-boot-microservices-a-to-z-token-expiration/1788001471941-315889216.png)

---

## 10. Practical / Real-World Usage

A client handling a 401 response shows expiration driving the refresh flow directly.

- An API call returns a 401 response indicating the access token expired
- The client's HTTP layer detects this specific error condition
- A silent refresh call is triggered automatically using the stored refresh token
- The original request is retried transparently once a new access token arrives

![A client detecting an expired token error triggering a silent refresh and retrying the original request](../images/spring-boot-microservices-a-to-z-token-expiration/1788001472524-276802054.png)

---

## 11. Error Handling & Troubleshooting

Most expiration related problems come from poorly chosen durations or missing client side handling.

| Problem | Likely Cause | Fix |
|---|---|---|
| Users are logged out far too often | The access token expiration window is unnecessarily short for the application's risk level | Reassess and widen the access token duration where appropriate |
| A leaked token remains dangerous for a long time | The access token expiration window is too generous | Tighten the access token duration to limit exposure |
| The client never recovers from an expired token | No automatic refresh handling exists for a 401 response | Implement a client side interceptor that triggers refresh on expiry |
| Expired tokens are sometimes still accepted | Clock skew or a missing expiration check in custom verification code | Rely on the JWT library's built in exp check rather than custom logic |

> **Note**
> 
> There is no single correct expiration duration. Choose it deliberately based on the actual sensitivity of what the token protects.

---

## 12. Testing Performance & Security

### Testing

Test with a deliberately expired token to confirm rejection and with a token just inside its window to confirm acceptance.

### Performance

Checking exp is a trivial timestamp comparison that adds no measurable overhead to request processing.

### Security

Shorter access token windows meaningfully reduce the blast radius of a leaked token even though they add slightly more refresh traffic.

---

## 13. Best Practices

- Keep access token windows short and refresh token windows longer but bounded
- Externalize expiration durations as configuration rather than hardcoding them
- Handle a 401 expired token response automatically on the client side
- Require a freshly issued token for especially sensitive operations
- Rely on the JWT library's built in expiration check rather than custom comparisons

### Key Takeaway

1. Token expiration is controlled by the exp claim set during issuance
2. Access and refresh tokens deliberately use very different expiration windows
3. Shorter windows improve security at the cost of more frequent refresh calls
4. Client side handling of expired token errors keeps the user experience smooth

