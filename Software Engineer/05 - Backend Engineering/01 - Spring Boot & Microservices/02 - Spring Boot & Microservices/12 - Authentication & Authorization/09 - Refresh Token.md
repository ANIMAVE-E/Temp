# Refresh Token

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-refresh-token

*A refresh token is a longer lived credential used only to obtain a fresh access token rather than being sent on every API request.*

![A login issuing a short lived access token alongside a longer lived refresh token stored securely](../images/spring-boot-microservices-a-to-z-refresh-token/1788001090468-622955174.png)

---

## 1. What is a Refresh Token?

A refresh token is issued alongside an access token during login but serves a very different purpose.

It is never sent to a resource server on a normal API call. It is only ever sent to the token issuing endpoint.

It typically lives much longer than an access token often measured in days or weeks rather than minutes.

Unlike a self contained access token a refresh token is commonly opaque and stored server side so it can be revoked directly.

> 💡 **Definition**
> 
> A refresh token is a longer lived credential used only to obtain a new access token without requiring the user to log in again with their original credentials.

---

## 2. Why Refresh Token Matters

Short lived access tokens limit exposure but would force constant re login without some longer lived credential to renew them.

A refresh token solves exactly that problem by letting a client silently obtain a new access token in the background.

### What Refresh Token Provides

- A way to keep a user signed in without repeatedly asking for a password
- A revocable credential since it is typically stored server side
- A narrow use case limited to the token issuing endpoint alone
- A natural boundary that keeps short lived access tokens truly short lived

---

## 3. Analogy: A Renewal Card Kept In A Safe

Think of a refresh token like a gym membership renewal card kept safely at home rather than a day pass carried everywhere.

> 💡 **Analogy**
> 
> A day pass gets shown at every turnstile all day long. A renewal card stays locked away and only comes out once to get a fresh day pass at the front desk. A refresh token plays that same limited role only ever presented to the one place that issues new access tokens.

![A gym member's renewal card kept in a safe and only presented at the front desk to receive a new day pass](../images/spring-boot-microservices-a-to-z-refresh-token/1788001091062-754555907.png)

---

## 4. Core Concepts

A few properties set refresh tokens apart from access tokens.

### 4.1 Long Expiry Window

A refresh token typically remains valid for days or weeks giving the user a persistent session without repeated logins.

### 4.2 Often Opaque And Stored Server Side

Many implementations store refresh tokens as opaque references in a database rather than self contained JWTs so they can be revoked instantly.

### 4.3 Single Use With Rotation

A well designed system issues a brand new refresh token every time the old one is used and invalidates the previous one immediately.

![A refresh token characterized by a long expiry window server side storage and single use rotation](../images/spring-boot-microservices-a-to-z-refresh-token/1788001091631-604107352.png)

---

## 5. How It Works

A refresh cycle kicks in once an access token has expired.

1. The client notices the access token has expired or is about to
2. The client sends the stored refresh token to the token issuing endpoint
3. The server looks up the refresh token to confirm it is still valid
4. A new access token is issued along with a fresh rotated refresh token
5. An invalid or already used refresh token forces the user back to full login

![An expired access token triggering a refresh token lookup that either issues new tokens or forces re login](../images/spring-boot-microservices-a-to-z-refresh-token/1788001092209-623570534.png)

---

## 6. Architecture & Components

A handful of pieces cooperate to make refresh tokens work safely.

- A refresh token store typically a database table keyed by token value
- The token issuing endpoint that validates and rotates refresh tokens
- Secure client side storage such as an HttpOnly cookie
- A revocation mechanism for logging out or handling suspected theft

| Aspect | Access Token | Refresh Token |
|---|---|---|
| Typical lifetime | Minutes | Days to weeks |
| Sent to | Every protected API request | Only the token issuing endpoint |
| Format | Often self contained JWT | Often opaque server tracked value |
| Revocable instantly | Difficult if self contained | Straightforward since it is server tracked |

---

## 7. Setup & Configuration

A refresh token needs its own persistence layer separate from access token issuance.

**java**

```java
@Entity
public class RefreshToken { @Id private String token; private String username; private Instant expiresAt; private boolean revoked;
}
```

Storing refresh tokens this way makes revocation and reuse detection straightforward compared to a purely stateless approach.

---

## 8. Basic Implementation

A refresh endpoint validates the incoming token before issuing anything new.

**java**

```java
@PostMapping("/refresh")
ResponseEntity<TokenResponse> refresh(@RequestBody RefreshRequest request) { RefreshToken stored = refreshTokenRepository.findByToken(request.refreshToken()).filter(rt ->!rt.isRevoked() && rt.getExpiresAt().isAfter(Instant.now())).orElseThrow(() -> new BadCredentialsException("Invalid refresh token")); stored.setRevoked(true); refreshTokenRepository.save(stored); String newAccessToken = tokenService.issueAccessToken(stored.getUsername()); String newRefreshToken = tokenService.issueRefreshToken(stored.getUsername()); return ResponseEntity.ok(new TokenResponse(newAccessToken, newRefreshToken));
}
```

Marking the old refresh token revoked immediately is what implements the single use rotation described earlier.

---

## 9. Advanced Concepts

Rotation on its own also enables a powerful theft detection technique.

### 9.1 Reuse Detection

If a refresh token that was already rotated gets used again it strongly suggests it was stolen. A well designed system responds by revoking the entire token family immediately.

### 9.2 Storage Location Choices

An HttpOnly Secure cookie is a common safe storage choice for a web client since it cannot be read by client side script.

![A previously used refresh token being reused triggering theft detection and revocation of the entire token family](../images/spring-boot-microservices-a-to-z-refresh-token/1788001092776-708806597.png)

---

## 10. Practical / Real-World Usage

A mobile app staying signed in for weeks shows the refresh token flow working invisibly to the user.

- The app stores its refresh token in secure platform storage
- The short lived access token eventually expires during normal use
- The app silently calls the refresh endpoint without involving the user
- A new access token arrives and the user never notices anything happened

![A mobile app silently refreshing an expired access token using its securely stored refresh token](../images/spring-boot-microservices-a-to-z-refresh-token/1788001093347-111745383.png)

---

## 11. Error Handling & Troubleshooting

Most refresh token problems come from storage mistakes or incomplete rotation logic.

| Problem | Likely Cause | Fix |
|---|---|---|
| Users get logged out far more often than expected | Refresh tokens are not being rotated and stored correctly | Verify the refresh endpoint persists the new token before responding |
| A stolen refresh token grants long term access unnoticed | No reuse detection exists to flag suspicious repeated use | Implement rotation with reuse detection and family revocation |
| Refresh tokens leak through client side script | The token was stored in localStorage instead of an HttpOnly cookie | Move sensitive refresh token storage into an HttpOnly Secure cookie |
| Logout does not invalidate the refresh token | The token store was never updated to mark it revoked | Explicitly revoke the stored refresh token record on logout |

> **Note**
> 
> Never store a refresh token in plain client side accessible storage such as localStorage. Prefer an HttpOnly Secure cookie or platform secure storage.

---

## 12. Testing Performance & Security

### Testing

Test the full rotation cycle including reuse detection by attempting to reuse an already rotated refresh token.

### Performance

A refresh call happens far less often than regular API calls so the extra database lookup involved has minimal overall impact.

### Security

Treat a refresh token as more sensitive than an access token since it can be used repeatedly to mint new access tokens over a long window.

---

## 13. Best Practices

- Store refresh tokens server side so they can be revoked instantly
- Rotate every refresh token on use and detect reuse as a theft signal
- Store client side refresh tokens in HttpOnly Secure cookies or platform secure storage
- Revoke the stored refresh token explicitly on logout
- Keep refresh token lifetimes bounded rather than indefinite

### Key Takeaway

1. A refresh token exists only to obtain a new access token
2. It is longer lived and typically stored server side unlike a stateless access token
3. Rotation with reuse detection is the standard defense against refresh token theft
4. Secure storage such as an HttpOnly cookie protects the refresh token from client side script

