# Refresh Token Flow

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-refresh-token-flow-m12

*The OAuth2 refresh token grant is the standardized token endpoint request that exchanges a refresh token for a new access token under the official specification.*

![A client sending a grant_type refresh_token request to the token endpoint and receiving new tokens back](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002439289-11558719.png)

---

## 1. What is the OAuth2 Refresh Token Grant?

The refresh token grant is one of the standard grant types defined directly in the OAuth2 specification.

It reuses the exact same token endpoint every other grant type in this module already uses.

A client sets grant_type to refresh_token and presents the previously issued refresh token to receive a fresh access token.

This standardized shape is what lets Spring Security and other OAuth2 libraries automate the entire refresh process without custom endpoints.

> 💡 **Definition**
> 
> The refresh token grant is the standardized OAuth2 request that exchanges a refresh token for a new access token through the same token endpoint used by every other grant type.

---

## 2. Why the Refresh Token Grant Matters

Standardization means any OAuth2 compliant library already knows exactly how to perform a refresh without custom integration work.

This is a meaningfully different starting point from the fully custom refresh implementation covered earlier in this module for plain JWT based systems.

### What The Standard Grant Provides

- A well defined request and response shape every OAuth2 library understands
- Automatic handling by frameworks like Spring Security with no custom endpoint needed
- A formal scope narrowing rule preventing privilege escalation during refresh
- Interoperability across authorization servers from different vendors

---

## 3. Analogy: A Formal Renewal Request Through The Same Official Channel

Think of the OAuth2 refresh grant like submitting an official renewal form through the exact same membership office that handled the original application.

> 💡 **Analogy**
> 
> A formal renewal form follows a standard layout every office branch recognizes the same way. It goes through the same office as the original application rather than some separate side channel. The OAuth2 refresh grant works through that same standardized official channel rather than a custom bespoke process.

![A member submitting an official renewal form through the same membership office that handled the original application](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002439865-335836183.png)

---

## 4. Core Concepts

A short set of rules from the specification cover how this grant behaves.

### 4.1 The grant_type Parameter

Setting grant_type to refresh_token tells the token endpoint exactly which flow this specific request represents.

### 4.2 Standard Request And Response Shape

The request carries the refresh token and client credentials while the response returns a fresh access token following the same shape every grant type uses.

### 4.3 Scope Cannot Widen

The specification forbids a refresh request from being granted a broader scope than the original token carried.

![The refresh grant defined by a standard request shape a standard response shape and a rule that scope cannot widen](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002440449-916066496.png)

---

## 5. How It Works

The refresh grant follows the exact request response pattern the specification defines.

1. A client's access token expires or is about to expire
2. The client sends a POST request to the token endpoint with grant_type refresh_token
3. The authorization server validates the presented refresh token
4. A valid token results in a new access token and often a rotated refresh token
5. An invalid or expired refresh token results in a standard invalid_grant error

![An expired access token triggering a refresh grant request validated by the authorization server before issuing new tokens](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002441035-955307400.png)

---

## 6. Architecture & Components

This grant reuses infrastructure for other OAuth2 flows in this module.

- The same token endpoint used by the authorization code and client credentials flows
- The client's registered credentials presented alongside the refresh token
- The authorization server's refresh token store validating and rotating tokens
- Client libraries like Spring Security's OAuth2 client support automating the call

| Parameter | Purpose |
|---|---|
| grant_type | Set to refresh_token to select this specific flow |
| refresh_token | The previously issued refresh token being exchanged |
| scope | Optional narrower scope than the original grant |
| client_id and client_secret | Identify and authenticate the requesting client |

---

## 7. Setup & Configuration

Spring Security's OAuth2 client support handles this grant automatically once a client is registered for authorization_code or another interactive grant.

**yaml**

```yaml
spring: security: oauth2: client: registration: keycloak: client-id: web-app client-secret: ${OAUTH_CLIENT_SECRET} authorization-grant-type: authorization_code scope: openid,profile,offline_access
```

The offline_access scope shown here is a common convention some authorization servers use to signal that a refresh token should be issued alongside the access token.

---

## 8. Basic Implementation

Spring Security's OAuth2AuthorizedClientManager transparently performs this refresh grant on the application's behalf.

**java**

```java
@Bean
OAuth2AuthorizedClientManager authorizedClientManager( ClientRegistrationRepository clientRegistrationRepository, OAuth2AuthorizedClientRepository authorizedClientRepository) { OAuth2AuthorizedClientProvider provider = OAuth2AuthorizedClientProviderBuilder.builder().authorizationCode().refreshToken().build(); DefaultOAuth2AuthorizedClientManager manager = new DefaultOAuth2AuthorizedClientManager(clientRegistrationRepository, authorizedClientRepository); manager.setAuthorizedClientProvider(provider); return manager;
}
```

Chaining refreshToken alongside authorizationCode tells the manager to automatically perform this grant whenever a near expiry token is detected.

---

## 9. Advanced Concepts

Two specification level details matter once a team relies on this grant heavily.

### 9.1 Refresh Token Rotation Per Specification

The specification allows but does not require the authorization server to issue a new refresh token on every refresh call. A well run authorization server rotates refresh tokens as a security measure.

### 9.2 The Scope Narrowing Rule

A client can explicitly request a narrower scope during a refresh call but the authorization server must reject any attempt to request a broader scope than the original grant.

![A refresh request narrowing the original granted scope being allowed while a request to widen scope is rejected](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002441632-195399782.png)

---

## 10. Practical / Real-World Usage

A Spring Boot client application shows this grant working entirely behind the scenes.

- OAuth2AuthorizedClientManager detects that a stored access token is nearing expiry
- It automatically performs the refresh grant against the token endpoint
- A new access token replaces the old one transparently
- Application code calling downstream services never has to handle this refresh logic itself

![A Spring Boot application's authorized client manager automatically detecting expiry and refreshing tokens transparently](../images/spring-boot-microservices-a-to-z-refresh-token-flow-m12/1788002442206-154304490.png)

---

## 11. Error Handling & Troubleshooting

Most standardized refresh grant problems come from scope or rotation mismatches.

| Problem | Likely Cause | Fix |
|---|---|---|
| The token endpoint returns invalid_grant | The refresh token was already used revoked or has expired | Redirect the user through the full authorization code flow again |
| A refresh request is rejected for requesting broader scope | The client asked for more scope than the original grant carried | Request the same or a narrower scope than originally granted |
| Spring Security never triggers an automatic refresh | refreshToken was never added to the authorized client provider builder | Chain refreshToken alongside the other grant types in the provider |
| A rotated refresh token is discarded accidentally | Application code stored only the original refresh token and ignored the rotated one | Always persist the newest refresh token returned in each response |

> **Note**
> 
> Always persist whichever refresh token the most recent response returned. Discarding a rotated token by mistake breaks the next refresh attempt.

---

## 12. Testing Performance & Security

### Testing

Test the refresh grant with a valid token an already used rotated token and a request attempting to widen scope beyond the original grant.

### Performance

Letting a client library like Spring Security handle refresh automatically avoids redundant manual token endpoint calls scattered across application code.

### Security

Rely on the authorization server's rotation policy rather than assuming a refresh token remains valid indefinitely once issued.

---

## 13. Best Practices

- Let a well supported client library handle the refresh grant rather than hand rolling it
- Always persist the most recently returned refresh token after every response
- Request the same or narrower scope on every refresh call
- Handle invalid_grant by redirecting through the full authorization flow again
- Confirm whether the authorization server rotates refresh tokens and design around that policy

### Key Takeaway

1. The refresh token grant is a standardized OAuth2 flow using the same token endpoint
2. grant_type refresh_token selects this specific flow explicitly
3. Scope can only stay the same or narrow during a refresh never widen
4. Client libraries like Spring Security automate this grant transparently

