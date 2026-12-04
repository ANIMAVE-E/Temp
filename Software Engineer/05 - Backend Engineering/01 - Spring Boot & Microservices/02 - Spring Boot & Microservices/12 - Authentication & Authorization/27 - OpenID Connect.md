# OpenID Connect

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-openid-connect

*OpenID Connect adds a genuine identity layer on top of OAuth2 by introducing a signed id_token that proves who the user is.*

![OpenID Connect adding an id_token on top of the OAuth2 authorization layer to provide verified user identity](../images/spring-boot-microservices-a-to-z-openid-connect/1788002507662-698321467.png)

---

## 1. What is OpenID Connect?

OpenID Connect is an identity layer built directly on top of OAuth2 rather than a completely separate protocol.

It introduces a new token type called id_token which is always a signed JWT describing exactly who authenticated.

A client requests this behavior by including openid among the requested scopes.

This directly resolves the gap noted earlier in this module where plain OAuth2 alone says nothing about user identity.

> 💡 **Definition**
> 
> OpenID Connect is an identity layer on top of OAuth2 that introduces a signed id_token proving exactly who authenticated during a given flow.

---

## 2. Why OpenID Connect Matters

Applications very commonly need to know who a user is not just what an application is authorized to do on their behalf.

OpenID Connect standardizes exactly how that identity information gets communicated and verified.

### What OpenID Connect Provides

- A signed verifiable statement of who authenticated through id_token
- Standard identity claims such as sub name and email
- A discovery document making integration with a new provider straightforward
- The foundation behind widely used sign in with Google or Microsoft style buttons

---

## 3. Analogy: An Identity Card Stapled On Top Of An Access Badge

Think of OpenID Connect like stapling a notarized identity card directly on top of a plain building access badge.

> 💡 **Analogy**
> 
> A plain access badge only proves someone can open a door. It never proves who that person is. Stapling a notarized identity card on top adds exactly that missing piece. OpenID Connect adds this same verified identity layer directly on top of OAuth2's access badge.

![A notarized identity card stapled directly on top of a building access badge confirming both access and identity](../images/spring-boot-microservices-a-to-z-openid-connect/1788002508215-542447191.png)

---

## 4. Core Concepts

A handful of specific additions distinguish OpenID Connect from plain OAuth2.

### 4.1 id_token

This signed JWT carries claims like sub name and email describing exactly who authenticated.

### 4.2 The openid Scope

Including openid in the requested scope is what triggers an authorization server to issue an id_token alongside the usual access token.

### 4.3 The userinfo Endpoint

This endpoint lets a client fetch additional profile details using the access token when the id_token alone is not enough.

### 4.4 The Discovery Document

A well known configuration document published at a predictable URL lets a client automatically discover every endpoint and key an OpenID Connect provider exposes.

![OpenID Connect core built from id_token the openid scope the userinfo endpoint and a discovery document](../images/spring-boot-microservices-a-to-z-openid-connect/1788002508782-176333795.png)

---

## 5. How It Works

Requesting the openid scope alongside a normal OAuth2 flow triggers the identity behavior.

1. A client includes openid among its requested scopes
2. The resource owner authenticates directly with the authorization server
3. The authorization server issues both an access_token and an id_token
4. The client verifies the id_token's signature just like any other JWT
5. The verified claims inside id_token establish exactly who the user is

![A client requesting the openid scope authenticating a resource owner and receiving both an access token and an id_token](../images/spring-boot-microservices-a-to-z-openid-connect/1788002509365-478583677.png)

---

## 6. Architecture & Components

OpenID Connect layers cleanly on top of the OAuth2 infrastructure.

- id_token the signed JWT describing the authenticated user
- The userinfo endpoint for fetching additional profile claims
- The discovery document simplifying integration with a new provider
- The exact same authorization and token endpoints already used by plain OAuth2

| Token | Purpose |
|---|---|
| access_token | Authorizes calls to a protected resource server |
| id_token | Proves who authenticated and describes their identity |
| refresh_token | Obtains new access and id tokens without a full login |

---

## 7. Setup & Configuration

Requesting openid among the client's scopes is the primary configuration step.

**yaml**

```yaml
spring: security: oauth2: client: registration: google: client-id: ${GOOGLE_CLIENT_ID} client-secret: ${GOOGLE_CLIENT_SECRET} scope: openid,profile,email
```

Including openid here signals to Google's authorization server that this client wants an id_token issued alongside the access token.

---

## 8. Basic Implementation

Spring Security exposes the parsed OidcUser directly once authentication succeeds.

**java**

```java
@GetMapping("/profile")
ResponseEntity<String> profile(@AuthenticationPrincipal OidcUser oidcUser) { String email = oidcUser.getEmail(); String name = oidcUser.getFullName(); return ResponseEntity.ok("Signed in as " + name + " (" + email + ")");
}
```

OidcUser wraps the verified id_token claims directly making identity data available without any manual JWT parsing.

---

## 9. Advanced Concepts

Two subtler details matter once a team relies on OpenID Connect seriously.

### 9.1 id_token Versus access_token

id_token proves identity and should never be used to authorize API calls. access_token authorizes API calls and should never be assumed to prove identity on its own.

### 9.2 The nonce Parameter

A client generated nonce included in the original request and echoed back inside id_token protects against a replay attack reusing a previously issued token.

![access_token used for calling APIs contrasted with id_token used specifically to prove who signed in](../images/spring-boot-microservices-a-to-z-openid-connect/1788002509914-853709763.png)

---

## 10. Practical / Real-World Usage

A familiar sign in with Google button demonstrates OpenID Connect end to end.

- A user clicks sign in with Google on a third party site
- Google authenticates the user and returns an id_token
- The application reads the sub and email claims from that verified id_token
- A matching or newly created local profile is linked to that verified identity

![A user signing in through Google as an OpenID Connect provider with the app reading sub and email claims from the returned id_token](../images/spring-boot-microservices-a-to-z-openid-connect/1788002510480-474979383.png)

---

## 11. Error Handling & Troubleshooting

Most OpenID Connect problems come from confusing id_token with access_token.

| Problem | Likely Cause | Fix |
|---|---|---|
| An API rejects a request using id_token as the bearer credential | id_token was mistakenly used where access_token belonged | Use access_token for API authorization and id_token only for identity |
| No id_token is returned at all | The openid scope was never requested | Include openid explicitly among the client's requested scopes |
| A replayed id_token is accepted unexpectedly | No nonce was included and verified in the flow | Generate and verify a nonce on every authentication request |
| Profile claims like email are missing | The profile or email scope was not requested alongside openid | Request the specific additional scopes the application needs |

> **Note**
> 
> Never use id_token as a bearer credential to call a protected API. It exists to prove identity not to authorize resource access.

---

## 12. Testing Performance & Security

### Testing

Test that id_token signature verification correctly rejects a tampered token and that the nonce check rejects a replayed one.

### Performance

Fetching the discovery document and JWKS typically happens once and is cached rather than on every single sign in.

### Security

Always verify id_token's signature audience and nonce rather than trusting its claims blindly.

---

## 13. Best Practices

- Keep id_token and access_token strictly separated by purpose
- Always include and verify a nonce to prevent replay attacks
- Use the discovery document rather than hardcoding provider specific endpoints
- Request only the specific additional scopes like profile or email that are needed
- Verify id_token fully including signature audience and expiry before trusting its claims

### Key Takeaway

1. OpenID Connect adds a verified identity layer on top of OAuth2
2. id_token is a signed JWT proving who authenticated
3. The openid scope triggers this identity behavior explicitly
4. id_token and access_token serve distinct purposes and should never be interchanged

