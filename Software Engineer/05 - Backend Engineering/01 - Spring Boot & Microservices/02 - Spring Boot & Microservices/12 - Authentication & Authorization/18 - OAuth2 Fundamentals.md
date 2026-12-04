# OAuth2 Fundamentals

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-oauth2-fundamentals

*OAuth2 is an authorization framework that lets one application access a resource on a user's behalf without ever seeing that user's password.*

![A resource owner authorizing a third party app to access a protected resource through an authorization server](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001777277-977997582.png)

---

## 1. What is OAuth2?

OAuth2 is a widely adopted framework for delegated authorization rather than authentication itself.

It solves a specific problem where one application needs limited access to a resource that belongs to a user on a different system.

The user's actual password never gets shared with the requesting application at any point in the process.

OAuth2 defines several distinct flows called grant types each suited to a different kind of application covered individually later in this module.

> 💡 **Definition**
> 
> OAuth2 is an authorization framework letting one application access a resource on a user's behalf through a scoped token without ever handling the user's actual password.

---

## 2. Why OAuth2 Matters

Before OAuth2 the only practical way to let a third party app access another service was to hand it your actual password directly.

That approach gave the third party unlimited access and no easy way to revoke it later without changing the underlying password.

### What OAuth2 Provides

- Delegated access without ever exposing the user's actual credentials
- Fine grained scopes limiting exactly what a third party can do
- The ability to revoke access independently without changing a password
- A standardized approach adopted broadly across the industry

---

## 3. Analogy: A Valet Key With Limited Powers

Think of OAuth2 like handing a valet a special key that starts the car and opens the driver door but physically cannot open the trunk or glove compartment.

> 💡 **Analogy**
> 
> A car owner never hands over their full house key set. The valet key is purpose built with narrower capability. It does exactly what a valet needs and nothing more. OAuth2 issues that same kind of limited purpose built key instead of handing over full account access.

![A car owner handing a valet a limited valet key that cannot open the trunk](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001777872-630566623.png)

---

## 4. Core Concepts

A few foundational ideas shape everything else covered in the rest of this module.

### 4.1 Authorization Not Authentication

OAuth2 answers what an app is allowed to do rather than proving who a user is which is a distinction covered further when OpenID Connect comes up later.

### 4.2 Delegated Access

Access is granted on the user's behalf through their explicit consent rather than by sharing their actual login credentials.

### 4.3 Multiple Grant Types

OAuth2 defines several distinct flows each suited to a different kind of client such as a web app a mobile app or a machine to machine integration.

![OAuth2 described as an authorization framework providing delegated scoped access through multiple grant type flows](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001778527-664750927.png)

---

## 5. How It Works

Every OAuth2 flow follows the same broad shape even though the details vary by grant type.

1. A third party app requests access to a resource the user owns
2. The user is shown exactly what access is being requested and grants consent
3. The authorization server issues a scoped access token reflecting that consent
4. The third party app uses that token to access the resource within its granted scope
5. The resource server honors only the specific scope the token was issued for

![A user granting consent through an authorization server that issues a scoped token limiting the third party app's access](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001779122-339925451.png)

---

## 6. Architecture & Components

Four named roles appear across every OAuth2 flow and get their own dedicated topics later in this module.

- The resource owner who owns the protected data
- The client the third party application requesting access
- The authorization server issuing scoped tokens after consent
- The resource server hosting the actual protected data

| Role | Responsibility |
|---|---|
| Resource Owner | Owns the data and grants or denies consent |
| Client | The application requesting delegated access |
| Authorization Server | Issues scoped tokens after obtaining consent |
| Resource Server | Hosts the protected data and honors token scope |

---

## 7. Setup & Configuration

Spring Security's OAuth2 support requires a dedicated starter dependency covered more fully in the resource server topic later in this module.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
</dependency>
```

This dependency equips an application to validate incoming OAuth2 tokens issued by a separate authorization server.

---

## 8. Basic Implementation

A minimal resource server configuration accepts and validates OAuth2 tokens.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.anyRequest().authenticated()).oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults())); return http.build();
}
```

This configuration expects incoming requests to carry a JWT issued by a trusted OAuth2 authorization server rather than validating credentials locally.

---

## 9. Advanced Concepts

A couple of common misconceptions are worth addressing directly.

### 9.1 OAuth2 Versus OpenID Connect

OAuth2 alone says nothing about user identity. OpenID Connect builds an identity layer directly on top of OAuth2 which is covered in its own dedicated topic later in this module.

### 9.2 OAuth2 Does Not Mandate JWT

OAuth2 does not require access tokens to be JWTs at all. Many implementations do choose JWT for its self contained verification benefits but opaque tokens are equally valid under the specification.

![OAuth2 as the core authorization framework extended by OpenID Connect as a separate identity layer](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001779672-811303758.png)

---

## 10. Practical / Real-World Usage

A photo printing app requesting limited access to a user's cloud storage shows delegated authorization in its most familiar form.

- A user connects their cloud storage account to a photo printing app
- The consent screen shows exactly which folder access is being requested
- The app receives a token scoped only to that specific photos folder
- The app can never read other files or change the user's password

![A user granting a photo printing app limited access to only their photos folder in cloud storage](../images/spring-boot-microservices-a-to-z-oauth2-fundamentals/1788001780239-398493051.png)

---

## 11. Error Handling & Troubleshooting

Most fundamental OAuth2 confusion comes from mixing up authentication and authorization.

| Problem | Likely Cause | Fix |
|---|---|---|
| A team tries to use OAuth2 alone to prove user identity | OAuth2 was mistaken for an authentication protocol | Add OpenID Connect on top when identity verification is needed |
| An integration requests far broader scope than it needs | Scopes were never designed narrowly during planning | Request only the specific scopes the integration requires |
| A revoked integration still seems to have access | Access was granted through a shared credential rather than a token | Migrate to token based delegated access which is independently revocable |
| Developers assume every OAuth2 token is a JWT | A common but incorrect assumption about the specification | Confirm the actual token format the specific authorization server issues |

> **Note**
> 
> OAuth2 answers what an app can do. It does not by itself answer who the user is. Keep that distinction clear when designing a system.

---

## 12. Testing Performance & Security

### Testing

Test that a token scoped to one permission cannot access a resource requiring a different scope.

### Performance

Token based delegated access avoids repeated credential sharing which reduces both risk and unnecessary coupling between systems.

### Security

Always request the narrowest scope an integration needs rather than a broad catch all permission.

---

## 13. Best Practices

- Treat OAuth2 as authorization and layer OpenID Connect on top for identity
- Request the narrowest scope an integration requires
- Never share a user's actual password with a third party application
- Design consent screens that clearly communicate exactly what access is being granted
- Confirm the specific token format an authorization server issues rather than assuming JWT

### Key Takeaway

1. OAuth2 is a delegated authorization framework not an authentication protocol
2. Access is granted through scoped tokens rather than shared passwords
3. Four named roles cooperate across every OAuth2 flow
4. OAuth2 does not mandate any specific token format such as JWT

