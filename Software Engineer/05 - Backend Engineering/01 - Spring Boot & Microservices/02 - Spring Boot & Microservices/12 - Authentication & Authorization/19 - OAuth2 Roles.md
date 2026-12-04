# OAuth2 Roles

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-oauth2-roles

*OAuth2 defines four distinct roles that cooperate together in every flow to safely delegate limited access to a protected resource.*

![A resource owner client authorization server and resource server cooperating in the OAuth2 role model](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001855664-902143670.png)

---

## 1. What are the OAuth2 Roles?

OAuth2 names four participants that appear in every flow no matter which specific grant type is used.

The resource owner is typically the actual end user who owns the protected data.

The client is the application requesting access on the resource owner's behalf.

The authorization server issues tokens while the resource server enforces them and hosts the actual data.

> 💡 **Definition**
> 
> The OAuth2 roles are the resource owner the client the authorization server and the resource server each with a distinct responsibility in every delegated access flow.

---

## 2. Why OAuth2 Roles Matter

Understanding which role each system component plays makes every later OAuth2 topic far easier to follow.

Confusing two roles is one of the most common sources of misconfigured OAuth2 integrations in real projects.

### What Understanding These Roles Provides

- A clear mental map for reasoning through any OAuth2 flow diagram
- Clarity on which system needs to trust which other system
- A foundation the next four topics build on individually
- Fewer configuration mistakes from mixing up responsibilities

---

## 3. Analogy: Four Distinct Roles In A Theater Production

Think of the four OAuth2 roles like four distinct participants around a theater performance.

> 💡 **Analogy**
> 
> A ticket holder decides who may attend on their behalf. The box office issues the actual tickets after confirming that decision. An usher checks each ticket at the door. The theater hall is where the show happens. Each participant has one clear job and none of them do each other's work.

![A ticket holder a box office an usher and a theater hall each playing a distinct role](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001856415-40634681.png)

---

## 4. Core Concepts

Each of the four roles has one clear well defined job.

### 4.1 Resource Owner

This is the entity that owns the data and grants or denies consent for access.

### 4.2 Client

This is the application requesting delegated access on the resource owner's behalf.

### 4.3 Authorization Server

This is the system that authenticates the resource owner and issues scoped tokens after consent.

### 4.4 Resource Server

This is the system hosting the protected data and enforcing whatever scope the presented token carries.

![Four roles each with a distinct responsibility: resource owner client authorization server and resource server](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001857169-277673444.png)

---

## 5. How It Works

All four roles cooperate in a consistent order across nearly every OAuth2 flow.

1. The resource owner grants consent for the client to access specific data
2. The client requests a token from the authorization server reflecting that consent
3. The authorization server validates the consent and issues a scoped token
4. The client presents that token to the resource server
5. The resource server validates the token and returns data within its granted scope

![A resource owner granting consent a client requesting a token an authorization server issuing it and a resource server honoring it](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001858052-358086239.png)

---

## 6. Architecture & Components

Real systems map these four abstract roles onto concrete deployed components.

- A mobile or web application typically plays the client role
- A dedicated identity provider such as Keycloak often plays the authorization server role
- One or more backend microservices typically play the resource server role
- The actual end user always plays the resource owner role

| Role | Typical Real World Component |
|---|---|
| Resource Owner | The application's end user |
| Client | A web mobile or backend application requesting access |
| Authorization Server | A dedicated identity provider like Keycloak or Auth0 |
| Resource Server | A backend API or microservice hosting protected data |

---

## 7. Setup & Configuration

A Spring Boot application configures itself for the resource server role most commonly in this course.

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: https://auth.example.com/realms/main
```

issuer-uri tells the resource server exactly which authorization server it should trust for token verification.

---

## 8. Basic Implementation

A resource server verifies every incoming request's token against the configured authorization server.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.anyRequest().authenticated()).oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults())); return http.build();
}
```

Spring Boot automatically discovers the signing keys from the configured issuer to verify tokens without any manual key management.

---

## 9. Advanced Concepts

A single deployed service sometimes plays more than one role at once.

### 9.1 One Service Playing Multiple Roles

A smaller system might combine the authorization server and resource server responsibilities into one Spring Boot application rather than deploying them separately.

### 9.2 Trust Between Roles

A resource server must explicitly trust a specific authorization server through configuration. It never blindly trusts every token regardless of issuer.

![A single Spring Boot service playing both the authorization server role and the resource server role at once](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001858825-689595899.png)

---

## 10. Practical / Real-World Usage

A typical enterprise deployment maps these roles onto four distinct systems.

- The end user is the resource owner interacting through a mobile app
- The mobile app itself is the client requesting access
- Keycloak deployed separately acts as the authorization server
- An orders microservice acts as the resource server trusting tokens from Keycloak

![An app user through a mobile client authenticating against Keycloak to access an orders resource server](../images/spring-boot-microservices-a-to-z-oauth2-roles/1788001859476-608059339.png)

---

## 11. Error Handling & Troubleshooting

Most role related confusion comes from a resource server misconfigured about which authorization server to trust.

| Problem | Likely Cause | Fix |
|---|---|---|
| A resource server rejects every token | issuer-uri points to the wrong authorization server | Confirm the issuer configuration matches the actual token issuer |
| A client cannot obtain a token at all | The client was never registered with the authorization server | Register the client explicitly with the authorization server |
| Two teams disagree on which system owns token issuance | Roles were never clearly assigned during system design | Document explicitly which deployed component plays each role |
| A resource server trusts an unintended authorization server | Overly permissive issuer trust configuration | Restrict trusted issuers to only the intended authorization server |

> **Note**
> 
> Explicitly document which deployed system plays each OAuth2 role. Ambiguity here is a common source of avoidable integration bugs.

---

## 12. Testing Performance & Security

### Testing

Test a resource server against tokens from both a trusted and an untrusted authorization server to confirm correct rejection behavior.

### Performance

Discovering signing keys from the authorization server typically happens once and is cached rather than on every single request.

### Security

A resource server should only ever trust an explicitly configured authorization server rather than accepting tokens from any issuer.

---

## 13. Best Practices

- Clearly document which deployed component plays each of the four roles
- Restrict a resource server to trust only its intended authorization server
- Keep client registration information tightly controlled at the authorization server
- Avoid combining roles unnecessarily unless the system benefits from it
- Review role assignments whenever a new integration is added to the system

### Key Takeaway

1. OAuth2 defines resource owner client authorization server and resource server roles
2. Each role has one clear well defined responsibility
3. Real systems map these abstract roles onto concrete deployed components
4. A resource server must explicitly trust its authorization server through configuration

