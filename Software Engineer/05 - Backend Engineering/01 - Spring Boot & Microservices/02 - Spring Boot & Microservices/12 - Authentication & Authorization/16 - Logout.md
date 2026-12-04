# Logout

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-logout

*Logout ends a user's authenticated session but means something structurally different depending on whether the application is session based or token based.*

![A logout request invalidating a session in a session based app or revoking a refresh token in a token based app](../images/spring-boot-microservices-a-to-z-logout/1788001614475-85923929.png)

---

## 1. What is Logout?

Logout is the deliberate action that ends a user's currently authenticated state.

In a session based application this is straightforward since invalidating the HttpSession immediately removes the stored SecurityContext.

In a stateless JWT based application a self contained access token cannot be recalled once issued since no server side session exists to invalidate.

The practical answer for token based systems is revoking the refresh token so no further access tokens can be minted.

> 💡 **Definition**
> 
> Logout is the action that ends a user's authenticated state which means immediate session invalidation in a session based app and refresh token revocation in a token based app.

---

## 2. Why Logout Matters

A logout button that does not end access anywhere is a real security gap especially on a shared or public device.

Understanding exactly what logout does and does not immediately revoke shapes an application's overall risk profile.

### What A Correct Logout Provides

- Immediate session termination for session based applications
- Prevention of any further token renewal once the refresh token is revoked
- A clear client side cleanup of any locally stored credentials
- A predictable point where the user must fully authenticate again

---

## 3. Analogy: Returning A Key Card Versus A Wristband That Cannot Be Recalled

Think of session based logout like handing back a hotel key card that gets deactivated instantly and token based logout like a festival wristband nobody can physically remove early.

> 💡 **Analogy**
> 
> A hotel key card can be deactivated at the front desk the moment a guest checks out. A festival wristband already on someone's wrist simply keeps working until it naturally expires no matter what the venue wants. Session based logout works like the key card while a stateless access token behaves like that wristband.

![A hotel key card deactivated instantly at the front desk contrasted with a festival wristband that simply expires on its own](../images/spring-boot-microservices-a-to-z-logout/1788001615202-502600903.png)

---

## 4. Core Concepts

A short list of mechanics covers how logout behaves under each authentication style.

### 4.1 Session Invalidation

Calling HttpSession invalidate immediately removes the server side session and its stored SecurityContext.

### 4.2 Stateless Access Token Limitation

A self contained access token remains cryptographically valid until its exp claim passes regardless of any logout action.

### 4.3 Refresh Token Revocation

Revoking the stored refresh token prevents any further access tokens from being minted which is the practical logout mechanism for token based systems.

![Logout mechanics split between immediate session invalidation and refresh token revocation for stateless tokens](../images/spring-boot-microservices-a-to-z-logout/1788001615843-240827520.png)

---

## 5. How It Works

The exact steps depend on which authentication style the application uses.

1. A user requests logout through the client
2. A session based app invalidates the HttpSession and clears the SecurityContext
3. A token based app revokes the corresponding refresh token in the server side store
4. The client discards any locally stored access and refresh tokens
5. The user is returned to an unauthenticated state and must log in again

![A logout request either invalidating a session or revoking a refresh token depending on the authentication style](../images/spring-boot-microservices-a-to-z-logout/1788001617433-441401101.png)

---

## 6. Architecture & Components

A few pieces cooperate depending on the authentication approach in use.

- Spring Security's built in LogoutHandler for session based applications
- A custom logout endpoint for token based applications
- The refresh token store used to mark a token revoked
- Client side logic responsible for clearing locally stored credentials

| Style | What Logout Does |
|---|---|
| Session based | Invalidates the HttpSession immediately |
| Token based | Revokes the refresh token preventing further renewal |
| Token based access window | The current access token remains valid until its natural expiry |

---

## 7. Setup & Configuration

A session based application configures logout directly through HttpSecurity.

**java**

```java
http.logout(logout -> logout.logoutUrl("/logout").invalidateHttpSession(true).deleteCookies("JSESSIONID"));
```

This built in DSL handles session invalidation and cookie cleanup without any custom code.

---

## 8. Basic Implementation

A token based application needs its own explicit logout endpoint.

**java**

```java
@PostMapping("/logout")
ResponseEntity<Void> logout(@RequestBody LogoutRequest request) { refreshTokenRepository.findByToken(request.refreshToken()).ifPresent(rt -> { rt.setRevoked(true); refreshTokenRepository.save(rt); }); return ResponseEntity.noContent().build();
}
```

The client must still discard its locally stored access token even though this endpoint only revokes the refresh token.

---

## 9. Advanced Concepts

Applications with especially strict requirements sometimes go further than refresh token revocation alone.

### 9.1 Access Token Blocklisting

A shared denylist checked on every request can immediately reject a specific access token even before its natural expiry at the cost of reintroducing a server side lookup.

### 9.2 Logout Everywhere

Revoking every refresh token belonging to a user rather than just the current one implements a logout from all devices feature.

![A compromised access token remaining valid without a blocklist versus being immediately rejected with one configured](../images/spring-boot-microservices-a-to-z-logout/1788001618024-373822817.png)

---

## 10. Practical / Real-World Usage

A mobile app's logout button ties together the server and client sides of this flow.

- The user taps logout inside the mobile app
- The app calls the logout endpoint with its stored refresh token
- The server marks that refresh token revoked
- The app deletes its locally stored tokens and returns to the login screen

![A mobile app calling the logout endpoint revoking its refresh token and clearing local storage before returning to login](../images/spring-boot-microservices-a-to-z-logout/1788001618608-613364064.png)

---

## 11. Error Handling & Troubleshooting

Most logout related confusion comes from expecting a stateless access token to disappear instantly.

| Problem | Likely Cause | Fix |
|---|---|---|
| A user appears logged in briefly after logout | The old access token remains valid until its natural short expiry | Explain this expected window or add a blocklist for stricter needs |
| Logout does nothing on a token based app | No refresh token revocation endpoint exists at all | Implement an explicit logout endpoint that revokes the refresh token |
| A session based logout leaves the cookie behind | deleteCookies was never configured on the logout DSL | Configure deleteCookies with the exact session cookie name |
| Logging out on one device logs out every device | The logout endpoint revoked every refresh token instead of just the current one | Scope revocation to the specific refresh token unless logout everywhere is intended |

> **Note**
> 
> Set expectations clearly for stateless token based logout. A leaked access token remains technically valid until its natural expiry unless a blocklist is added.

---

## 12. Testing Performance & Security

### Testing

Test that a revoked refresh token can no longer be used to obtain a new access token while confirming the current access token still works until its expiry.

### Performance

Refresh token revocation is a single lightweight database update with negligible performance impact.

### Security

Combine short access token expiry with prompt refresh token revocation to keep the post logout exposure window as small as practical.

---

## 13. Best Practices

- Use the built in logout DSL for session based applications rather than custom code
- Always revoke the refresh token explicitly for token based logout
- Clear locally stored tokens on the client as part of every logout flow
- Keep access token expiry short so the post logout exposure window stays small
- Only add access token blocklisting when the extra server side lookup is truly justified

### Key Takeaway

1. Session based logout invalidates the HttpSession immediately
2. Token based logout revokes the refresh token rather than recalling the access token
3. A stateless access token remains valid until its natural expiry after logout
4. Blocklisting adds immediate access token revocation at the cost of statelessness

