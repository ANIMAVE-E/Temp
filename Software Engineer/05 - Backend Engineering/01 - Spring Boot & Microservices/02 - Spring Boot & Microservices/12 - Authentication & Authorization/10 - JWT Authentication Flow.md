# JWT Authentication Flow

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-jwt-authentication-flow

*The JWT authentication flow is the complete end to end sequence from login through token issuance token usage and eventual refresh.*

![A login request issuing tokens that the client stores and later attaches to every API request](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001164552-851814448.png)

---

## 1. What is the JWT Authentication Flow?

The JWT authentication flow ties together everything covered so far in this module into one continuous journey.

It starts with a credential check moves through token issuance and continues through every subsequent authenticated request.

It also includes what happens once the access token eventually expires and needs to be refreshed.

Understanding this full sequence is what turns the individual pieces into a coherent working system.

> 💡 **Definition**
> 
> The JWT authentication flow is the complete sequence from credential validation through token issuance token usage on API calls and eventual token refresh.

---

## 2. Why the JWT Authentication Flow Matters

Each individual piece such as the header the payload or the signature only makes sense in the context of this larger flow.

Seeing the whole picture is what helps a developer debug problems that span more than one isolated concept.

### What Understanding This Flow Provides

- A mental model connecting login token issuance and later verification
- Clarity on exactly where each earlier concept fits into the bigger picture
- A foundation for debugging problems that cross several pieces at once
- The basis for implementing a complete authentication system rather than isolated parts

---

## 3. Analogy: A Complete Airport Journey

Think of the JWT authentication flow like a traveler's full journey from check in through security to the boarding gate.

> 💡 **Analogy**
> 
> Check in verifies identity and issues a boarding pass. Security checks that pass at each checkpoint along the way. The gate does one final check before boarding. Each step depends on the one before it. The JWT authentication flow follows that same connected sequence from login through every later verified request.

![A traveler moving from check in through security to the boarding gate as one connected journey](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001165129-407027946.png)

---

## 4. Core Concepts

Four distinct phases make up the overall flow.

### 4.1 Login Phase

A user submits credentials that get validated against stored account data.

### 4.2 Issuance Phase

A successful login results in a signed access token and typically a refresh token being issued.

### 4.3 Usage Phase

The client attaches the access token to every later API request until it expires.

### 4.4 Refresh Phase

Once the access token expires the refresh token is used to obtain a new one without a full re login.

![The four phases of the JWT authentication flow: login issuance usage and refresh](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001165692-424076184.png)

---

## 5. How It Works

The complete flow follows a predictable sequence from first login through every later request.

1. A user submits credentials to the login endpoint
2. The server validates those credentials against stored account data
3. A successful validation results in a signed access token and refresh token
4. The client attaches the access token to every later request as a Bearer header
5. A JWT filter validates the token on each request and populates the SecurityContext
6. The request reaches the controller only after that validation succeeds

![Credentials validated tokens issued and later requests validated by a JWT filter before reaching the controller](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001166296-7817510.png)

---

## 6. Architecture & Components

Every earlier topic in this module contributes one piece to the overall flow.

- The login endpoint validating credentials and issuing tokens
- The access token itself carrying claims for later verification
- A custom JWT filter running early in the security filter chain
- The refresh endpoint handling token renewal once expiry hits

| Phase | What Happens |
|---|---|
| Login | Credentials are validated against stored account data |
| Issuance | Signed access and refresh tokens are generated |
| Usage | The access token authorizes every protected API call |
| Refresh | An expired access token is silently renewed using the refresh token |

---

## 7. Setup & Configuration

A stateless security configuration is the natural fit for this flow.

**java**

```java
http.csrf(AbstractHttpConfigurer::disable).sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS)).authorizeHttpRequests(auth -> auth.requestMatchers("/login", "/refresh").permitAll().anyRequest().authenticated());
```

Disabling CSRF is common here since a stateless JWT based API does not rely on cookies the way session based CSRF protection assumes.

---

## 8. Basic Implementation

A login endpoint issues both tokens together after a successful authentication.

**java**

```java
@PostMapping("/login")
ResponseEntity<TokenResponse> login(@RequestBody LoginRequest request) { Authentication auth = authenticationManager.authenticate( new UsernamePasswordAuthenticationToken(request.username(), request.password())); String accessToken = tokenService.issueAccessToken(auth); String refreshToken = tokenService.issueRefreshToken(auth); return ResponseEntity.ok(new TokenResponse(accessToken, refreshToken));
}
```

This single endpoint kicks off the entire flow that the rest of the application then relies on.

---

## 9. Advanced Concepts

This full flow is exactly what enables stateless horizontal scaling and clean logout handling.

### 9.1 Stateless Scaling Across Servers

Because each server verifies the access token independently no shared session store is needed anywhere in the flow for basic verification.

### 9.2 Handling Logout

Since access tokens are stateless a logout typically revokes only the associated refresh token and lets the still valid access token simply expire naturally.

![Three separate servers each independently verifying access tokens with no shared session store required](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001166847-610105270.png)

---

## 10. Practical / Real-World Usage

A single page application shows the full flow operating smoothly behind the scenes.

- The app calls the login endpoint once and stores both issued tokens
- An HTTP interceptor automatically attaches the access token to every outgoing call
- The access token eventually expires during normal usage
- The interceptor transparently calls the refresh endpoint and retries the original request

![A single page application storing tokens and using an HTTP interceptor to attach them to every API call](../images/spring-boot-microservices-a-to-z-jwt-authentication-flow/1788001167428-777768653.png)

---

## 11. Error Handling & Troubleshooting

Most flow level problems come from a broken handoff between two of the four phases.

| Problem | Likely Cause | Fix |
|---|---|---|
| Users get logged out unexpectedly during normal use | The refresh phase never triggers before the access token expires | Trigger a refresh proactively before the access token's expiry |
| Every request fails right after a successful login | The client never attaches the issued access token to later requests | Confirm the client sends the Bearer header on every protected call |
| Login succeeds but the JWT filter still rejects every request | A mismatch between the signing key used at login and verification | Ensure the same signing configuration is used consistently across the flow |
| Refresh calls fail even with a token that should still be valid | The refresh endpoint was not exempted from the JWT filter itself | Permit the refresh endpoint explicitly in the security configuration |

> **Note**
> 
> Test the complete flow end to end not just each phase in isolation. Integration problems often only appear at the handoff between phases.

---

## 12. Testing Performance & Security

### Testing

Write an integration test that walks through login an authenticated call token expiry and a successful refresh in one continuous scenario.

### Performance

The stateless usage phase scales extremely well since it avoids any shared session lookup on the hot request path.

### Security

Review every phase together since a weakness in any single phase such as refresh token storage can undermine the security of the whole flow.

---

## 13. Best Practices

- Design and test the complete flow rather than each phase in isolation
- Permit the login and refresh endpoints explicitly in the security configuration
- Keep access token verification stateless and free of database lookups
- Handle logout by revoking the refresh token rather than trying to invalidate access tokens directly
- Document the full flow clearly since new team members often only see one phase at a time

### Key Takeaway

1. The JWT authentication flow spans login issuance usage and refresh
2. Each phase depends on the pieces covered earlier in this module
3. Stateless verification during the usage phase is what enables horizontal scaling
4. Testing must cover the full flow to catch problems at phase handoffs

