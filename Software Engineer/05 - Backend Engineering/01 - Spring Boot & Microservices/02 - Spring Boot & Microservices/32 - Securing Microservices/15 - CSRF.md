# CSRF

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-csrf

*CSRF protection stops an attacker from riding on a users existing session since a browser automatically attaches cookies to requests regardless of origin.*

![Cors controlled which origins may call an api from a browser while csrf protection stops an attacker from riding on a users existing session since a browser automatically attaches cookies to requests regardless of origin](../images/spring-boot-microservices-a-to-z-csrf/1788415470897-800631446.png)

---

## 1. What is CSRF Protection?

A CSRF token is issued to the browser separately from the session cookie.

State changing requests must include that token explicitly in their body.

An attacker site cannot read or forge that token due to browser restrictions.

> 💡 **Definition**
> 
> CSRF protection is a defense where a csrf token is issued to the browser separately from the session cookie state changing requests must include that token explicitly in their body and an attacker site cannot read or forge that token due to browser restrictions.

---

## 2. Why CSRF Protection Matters

Disabling CSRF protection broadly because it complicates testing leaves cookie authenticated endpoints open to forged cross site requests.

Keeping CSRF protection on for cookie based sessions instead blocks forged requests while still allowing legitimate frontend calls.

### What CSRF Protection Provides

- Protection for cookie authenticated endpoints against forged requests
- Confidence that a state changing request truly came from the real frontend
- A defense that works alongside normal authentication rather than replacing it
- Coverage for a class of attack that authentication alone does not stop

---

## 3. Analogy: A Signed Cheque

Picture a signed cheque that anyone could fill in and cash if they saw it where the signature alone proves whose account it is but not who wrote this amount and a bank asks for a second confirmation code before releasing large amounts.

> 💡 **Analogy**
> 
> A signed cheque that anyone could fill in and cash if they saw it has the signature alone prove whose account it is but not who wrote this amount. A bank asks for a second confirmation code before releasing large amounts as extra proof. CSRF tokens give an api that same second confirmation beyond the session cookie alone.

![A signed cheque that anyone could fill in and cash if they saw it where the signature alone proves whose account it is but not who wrote this amount and a bank asks for a second confirmation code before releasing large amounts](../images/spring-boot-microservices-a-to-z-csrf/1788415471514-933094087.png)

---

## 4. Core Concepts

A few core ideas define exactly how CSRF protection behaves.

### 4.1 A Separate Token

A CSRF token is issued to the browser separately from the session cookie.

### 4.2 Required On State Changes

State changing requests must include that token explicitly in their body.

### 4.3 Unforgeable By Other Sites

An attacker site cannot read or forge that token due to browser restrictions.

![Core csrf ideas including a csrf token is issued to the browser separately from the session cookie state changing requests must include that token explicitly in their body and an attacker site cannot read or forge that token due to browser restrictions](../images/spring-boot-microservices-a-to-z-csrf/1788415472147-582379546.png)

---

## 5. How It Works

A token separate from the session cookie proves the request came from the real frontend rather than a forged form on another site.

1. A user logs in and the server issues a session cookie and a csrf token
2. The frontend reads the csrf token and stores it for later requests
3. A state changing request attaches the csrf token as a header
4. The server rejects any state changing request missing a valid token

![User logging in and the server issuing a session cookie and a csrf token the frontend reading the csrf token and storing it for later requests a state changing request attaching the csrf token as a header and the server rejecting any state changing request missing a valid token](../images/spring-boot-microservices-a-to-z-csrf/1788415472782-942994659.png)

---

## 6. Architecture & Components

CSRF protection is most relevant for cookie based sessions rather than bearer token based apis.

- A CSRF token generator tied to the users session
- A frontend that reads and attaches the token to state changing calls
- A server side filter that validates the token on every mutation
- Exemptions carefully scoped for endpoints that use bearer tokens instead

| Protection Choice | Tradeoff |
|---|---|
| Disabling csrf protection broadly because it complicates testing | Leaves cookie authenticated endpoints open to forged cross site requests |
| Keeping csrf protection on for cookie based sessions instead | Blocks forged requests while still allowing legitimate frontend calls |

---

## 7. Setup & Configuration

Enabling CSRF protection for cookie based sessions needs only the default Spring Security configuration left in place.

**java**

```java
http.csrf(csrf -> csrf
    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
);
```

This exact configuration stores the CSRF token in a readable cookie so the frontend can attach it to outgoing requests.

---

## 8. Basic Implementation

Attaching the CSRF token header on a state changing frontend request is a common pattern for cookie based single page apps.

**javascript**

```javascript
fetch("/orders", {
    method: "POST",
    headers: { "X-XSRF-TOKEN": getCookie("XSRF-TOKEN") },
    body: JSON.stringify(order)
});
```

This exact call reads the CSRF cookie and attaches it as a header proving the request came from the real frontend.

---

## 9. Advanced Concepts

Choosing to disable CSRF protection versus keeping it enabled changes whether cookie authenticated endpoints stay safe from forged requests.

### 9.1 Disabling CSRF Protection

Disabling CSRF protection broadly because it complicates testing leaves cookie authenticated endpoints open to forged cross site requests.

### 9.2 Keeping CSRF Protection Enabled

Keeping CSRF protection on for cookie based sessions instead blocks forged requests while still allowing legitimate frontend calls.

![Disabling csrf protection broadly because it complicates testing leaving cookie authenticated endpoints open to forged cross site requests compared to keeping csrf protection on for cookie based sessions instead which blocks forged requests while still allowing legitimate frontend calls](../images/spring-boot-microservices-a-to-z-csrf/1788415473453-431110268.png)

---

## 10. Practical / Real-World Usage

A forged bank transfer form shows exactly how a missing CSRF token stops an attack that authentication alone would not catch.

- A malicious site embeds a hidden form that submits to a bank transfer endpoint
- A victims browser attaches their session cookie but has no csrf token
- The server rejects the forged transfer since the csrf token is missing
- The victim never notices anything happened at all

![Malicious site embedding a hidden form that submits to a bank transfer endpoint a victims browser attaching their session cookie but having no csrf token and the server rejecting the forged transfer since the csrf token is missing](../images/spring-boot-microservices-a-to-z-csrf/1788415474099-342824910.png)

---

## 11. Error Handling & Troubleshooting

Most CSRF issues trace back to a missing token header a stale token or protection left disabled by accident.

| Problem | Likely Cause | Fix |
|---|---|---|
| State changing requests fail with a CSRF error | The frontend never attached the csrf token header | Update the frontend to read and attach the csrf token |
| The csrf token becomes stale after a session refresh | The frontend cached an old token past its validity | Re read the csrf cookie whenever the session refreshes |
| CSRF protection was accidentally left disabled | Configuration disabled csrf globally during earlier testing | Re enable csrf protection for cookie based session endpoints |
| Bearer token endpoints unexpectedly require a csrf token | CSRF protection was applied broadly instead of scoped to cookies | Exempt bearer token endpoints from csrf token requirements |

> **Note**
> 
> CSRF protection matters specifically for cookie based sessions since bearer tokens are not automatically attached by the browser.

---

## 12. Testing Performance & Security

### Testing

Verify a state changing request without a csrf token is rejected while one with a valid token succeeds.

### Performance

Validating a csrf token against the current session adds negligible overhead per request.

### Security

Never disable CSRF protection broadly just to simplify testing since that removes real protection in production too.

---

## 13. Best Practices

- Keep CSRF protection enabled for cookie based sessions
- Scope any CSRF exemptions narrowly to bearer token endpoints
- Re read the csrf token whenever the session refreshes
- Test both missing and valid csrf token scenarios
- Never disable CSRF protection solely to simplify local testing

### Key Takeaway

1. CSRF protection defends cookie based sessions from forged requests
2. A separate unforgeable token proves a request came from the real frontend
3. Bearer token apis need this less since browsers do not attach them automatically
4. The next topic covers secure headers that reinforce this same defense

