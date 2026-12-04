# Spring Security OAuth2 Resource Server

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server

*Spring Security's OAuth2 resource server support turns a Spring Boot application into a token verifying resource server through a small amount of declarative configuration.*

![The OAuth2 resource server starter supporting jwt and opaqueToken configuration alongside a JwtAuthenticationConverter](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002656805-670972702.png)

---

## 1. What is Spring Security OAuth2 Resource Server?

This is Spring Security's dedicated module for the resource server role covered conceptually earlier in this module.

It supports two verification modes. jwt mode for self contained tokens and opaqueToken mode for reference tokens requiring a lookup.

JwtAuthenticationConverter controls exactly how a verified token's claims become Spring Security authorities.

A single issuer-uri property is often enough to configure the entire trust relationship with an authorization server.

> 💡 **Definition**
> 
> Spring Security OAuth2 Resource Server is the module providing jwt and opaqueToken verification modes plus claim to authority mapping through JwtAuthenticationConverter.

---

## 2. Why This Module Matters

It removes almost all the boilerplate a hand rolled JWT filter from earlier in this module would otherwise require.

Automatic key discovery caching and rotation handling come built in rather than needing custom code.

### What This Module Provides

- Automatic discovery and caching of an authorization server's signing keys
- A declarative choice between jwt and opaqueToken verification modes
- A configurable converter mapping token claims into Spring Security authorities
- Rich testing support for simulating verified tokens without a real authorization server

---

## 3. Analogy: A Pre Configured Security Checkpoint Device

Think of this module like a security checkpoint device pre loaded with exactly one trusted issuer's credentials so it can scan badges without any manual setup at the door.

> 💡 **Analogy**
> 
> A checkpoint device loaded in advance with a trusted issuer's credentials can start scanning badges the moment it powers on. Nobody has to teach it what a genuine badge looks like on the spot. Spring Security's resource server support does exactly this loading trust configuration once so every request is verified automatically afterward.

![A pre configured checkpoint device loaded with a trusted issuer's credentials scanning badges automatically](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002657368-161642519.png)

---

## 4. Core Concepts

A handful of configuration choices define how the module behaves.

### 4.1 issuer-uri Auto Discovery

Setting this one property lets Spring Boot fetch the discovery document and signing keys automatically at startup.

### 4.2 jwt Versus opaqueToken

jwt mode verifies a self contained token locally while opaqueToken mode calls the authorization server's introspection endpoint for every request.

### 4.3 JwtAuthenticationConverter

This component controls exactly how claims such as scope or roles become Spring Security GrantedAuthority instances.

![Resource server configuration built around issuer-uri auto discovery and a choice between jwt and opaqueToken modes](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002657934-830509107.png)

---

## 5. How It Works

Startup discovery and per request verification happen in two distinct phases.

1. At startup Spring Boot fetches the discovery document from the configured issuer-uri
2. It then fetches the authorization server's public signing keys from JWKS
3. An incoming request's token is verified locally using those cached keys
4. JwtAuthenticationConverter maps the verified claims into Spring Security authorities
5. The resulting Authentication is stored in the SecurityContext for the rest of the request

![Startup discovery of keys followed by per request token verification and claim to authority conversion](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002658501-373869852.png)

---

## 6. Architecture & Components

A few Spring Security beans cooperate underneath the simple configuration surface.

- JwtDecoder responsible for the actual signature and claim verification
- JwtAuthenticationConverter mapping claims into authorities
- NimbusJwtDecoder as the default implementation backing JWT verification
- OpaqueTokenIntrospector as the equivalent component for opaque token mode

| Component | Role |
|---|---|
| JwtDecoder | Verifies a self contained token's signature and claims |
| JwtAuthenticationConverter | Maps verified claims into GrantedAuthority instances |
| OpaqueTokenIntrospector | Calls the introspection endpoint for opaque token verification |

---

## 7. Setup & Configuration

The starter dependency and issuer-uri property are typically the only setup required.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
</dependency>
```

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: https://auth.example.com/realms/main
```

This minimal configuration is enough for Spring Boot to auto configure a working resource server.

---

## 8. Basic Implementation

A custom JwtAuthenticationConverter maps a roles claim into authorities the way this course's earlier custom claim mapping topic described.

**java**

```java
@Bean
JwtAuthenticationConverter jwtAuthenticationConverter() { JwtGrantedAuthoritiesConverter authoritiesConverter = new JwtGrantedAuthoritiesConverter(); authoritiesConverter.setAuthorityPrefix("ROLE_"); authoritiesConverter.setAuthoritiesClaimName("roles"); JwtAuthenticationConverter converter = new JwtAuthenticationConverter(); converter.setJwtGrantedAuthoritiesConverter(authoritiesConverter); return converter;
}
```

Registering this bean tells Spring Security exactly which claim name and prefix to use when building authorities.

---

## 9. Advanced Concepts

Two capabilities go beyond the simple single tenant setup.

### 9.1 Multi Tenant Issuer Resolution

A single resource server can trust multiple authorization servers at once using JwtIssuerAuthenticationManagerResolver which picks the correct verification logic based on each token's own issuer claim.

### 9.2 Testing With mockJwt

Spring Security's test support offers mockJwt to inject a fake verified token directly into a MockMvc test without a real authorization server involved.

![A single resource server resolving between two different tenant issuers to verify tokens correctly](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002659050-638740439.png)

---

## 10. Practical / Real-World Usage

Integration tests rely heavily on this module's testing support.

- A test needs to verify a controller's scope enforcement logic
- mockJwt injects a fake token carrying specific claims for that test
- No real authorization server or network call is needed at all
- The test asserts the endpoint behaves correctly for that exact claim set

![An integration test using mockJwt to inject fake claims and assert endpoint behavior without a real authorization server](../images/spring-boot-microservices-a-to-z-spring-security-oauth2-resource-server/1788002659603-22679088.png)

---

## 11. Error Handling & Troubleshooting

Most problems with this module come from a misconfigured issuer or converter.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every token is rejected at startup | issuer-uri is unreachable or incorrect | Verify network access and the exact issuer-uri value |
| Authorities appear empty despite a populated claim | The default converter looks for a scope claim while the token uses a different name | Register a custom JwtAuthenticationConverter targeting the actual claim name |
| opaqueToken mode adds noticeable latency | Every single request triggers a live introspection call | Consider caching introspection results or switching to jwt mode where appropriate |
| A multi tenant setup rejects a valid token | JwtIssuerAuthenticationManagerResolver was never configured for the second issuer | Register every trusted issuer explicitly with the resolver |

> **Note**
> 
> Confirm the exact claim name an authorization server uses for roles or scope before configuring JwtAuthenticationConverter. This mismatch is one of the most common setup mistakes.

---

## 12. Testing Performance & Security

### Testing

Use mockJwt extensively to test authorization logic in isolation without depending on a live authorization server during CI.

### Performance

jwt mode avoids a per request network call while opaqueToken mode trades that performance for easier instant revocation.

### Security

Explicitly configure JwtAuthenticationConverter rather than relying on undocumented default claim name assumptions.

---

## 13. Best Practices

- Prefer issuer-uri auto discovery over manually configuring individual endpoints
- Explicitly configure JwtAuthenticationConverter rather than assuming defaults match
- Use mockJwt for fast reliable integration tests
- Choose jwt or opaqueToken mode deliberately based on the actual revocation and latency tradeoffs
- Register every trusted issuer explicitly in a multi tenant configuration

### Key Takeaway

1. Spring Security's resource server support automates key discovery and token verification
2. jwt and opaqueToken modes trade performance against easier revocation
3. JwtAuthenticationConverter controls exactly how claims become authorities
4. mockJwt enables fast reliable tests without a real authorization server

