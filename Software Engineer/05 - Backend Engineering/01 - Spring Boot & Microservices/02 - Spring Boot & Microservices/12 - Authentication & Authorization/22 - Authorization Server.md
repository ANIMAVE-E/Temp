# Authorization Server

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-authorization-server

*An authorization server authenticates the resource owner obtains their consent and issues the tokens every other party in an OAuth2 flow relies on.*

![An authorization server exposing an authorization endpoint a token endpoint and a JWKS endpoint](../images/spring-boot-microservices-a-to-z-authorization-server/1788002067079-24551907.png)

---

## 1. What is an Authorization Server?

An authorization server is the system responsible for authenticating the resource owner and issuing tokens on their behalf.

It exposes a small set of well known endpoints that every client and resource server interact with.

It also publishes its public signing keys so resource servers can verify tokens independently.

Popular implementations include Keycloak Okta Auth0 and the Spring Authorization Server project itself.

> 💡 **Definition**
> 
> An authorization server is the system that authenticates the resource owner obtains consent and issues signed tokens that clients and resource servers rely on.

---

## 2. Why Authorization Server Matters

Centralizing authentication and token issuance in one trusted system is what lets many separate resource servers avoid duplicating credential validation logic.

Choosing the right authorization server strategy shapes an entire platform's identity architecture for years.

### What The Authorization Server Provides

- One trusted place where resource owner authentication happens
- Consistent token issuance every downstream resource server can rely on
- Published signing keys enabling independent stateless verification
- A single point for managing client registrations and revocation

---

## 3. Analogy: A Passport Issuing Office

Think of an authorization server like a passport office that verifies identity issues the actual document and publishes how border agents can check authenticity.

> 💡 **Analogy**
> 
> A passport office does three things. It verifies who you are. It issues the physical passport. It also maintains the security features border agents around the world use to verify authenticity without calling the office directly. An authorization server plays that exact same three part role.

![A passport office verifying identity issuing a passport and publishing an authenticity check](../images/spring-boot-microservices-a-to-z-authorization-server/1788002067688-694852290.png)

---

## 4. Core Concepts

Three responsibilities and a matching set of endpoints define an authorization server.

### 4.1 The Authorization Endpoint

This endpoint is where the resource owner authenticates and grants consent before an authorization code or token is issued.

### 4.2 The Token Endpoint

This endpoint exchanges an authorization code or other grant for an actual access token.

### 4.3 The JWKS Endpoint

This endpoint publishes the public keys resource servers use to verify token signatures independently.

![Authorization server responsibilities covering authenticating the resource owner obtaining consent and issuing signed tokens](../images/spring-boot-microservices-a-to-z-authorization-server/1788002068253-537944227.png)

---

## 5. How It Works

A typical authorization code flow shows every endpoint working together.

1. The client redirects the resource owner to the authorization endpoint
2. The resource owner authenticates directly with the authorization server
3. The resource owner reviews and grants consent for the requested scope
4. An authorization code is issued and the client exchanges it at the token endpoint
5. The token endpoint returns a signed access token the client can now use

![A client redirecting to the authorization endpoint through login and consent to an issued code exchanged at the token endpoint](../images/spring-boot-microservices-a-to-z-authorization-server/1788002068854-408630409.png)

---

## 6. Architecture & Components

A production authorization server bundles several cooperating pieces behind these public endpoints.

- A user store or identity directory backing authentication
- A consent management system tracking what each client has been granted
- A signing key management system supporting rotation
- A client registry tracking every registered application

| Endpoint | Purpose |
|---|---|
| Authorization endpoint | Authenticates the resource owner and obtains consent |
| Token endpoint | Exchanges a grant for an actual access token |
| JWKS endpoint | Publishes public keys for independent token verification |

---

## 7. Setup & Configuration

A resource server configures the authorization server's issuer to automatically discover its endpoints and keys.

**yaml**

```yaml
spring: security: oauth2: resourceserver: jwt: issuer-uri: https://auth.example.com/realms/main
```

Spring Boot automatically fetches the JWKS from this issuer's well known configuration to verify incoming tokens.

---

## 8. Basic Implementation

The Spring Authorization Server project lets a team run its own authorization server directly within a Spring Boot application.

**java**

```java
@Bean
RegisteredClientRepository registeredClientRepository() { RegisteredClient client = RegisteredClient.withId(UUID.randomUUID().toString()).clientId("orders-service").clientSecret("{noop}secret").authorizationGrantType(AuthorizationGrantType.CLIENT_CREDENTIALS).scope("orders.read").build(); return new InMemoryRegisteredClientRepository(client);
}
```

This bean registers a client directly with a self hosted Spring Authorization Server instance.

---

## 9. Advanced Concepts

Teams generally choose between a managed provider and a self hosted authorization server.

### 9.1 Managed Providers Versus Self Hosting

Keycloak Okta and Auth0 offer managed or self manageable identity platforms while the Spring Authorization Server project lets a team build a fully custom server directly in Spring Boot.

### 9.2 Key Rotation Through JWKS

A well run authorization server rotates its signing keys periodically publishing both old and new keys through JWKS during the transition window.

![A build or buy decision between a managed provider and the self hosted Spring Authorization Server project](../images/spring-boot-microservices-a-to-z-authorization-server/1788002069406-397207083.png)

---

## 10. Practical / Real-World Usage

A microservices platform commonly centralizes on one shared authorization server.

- A single authorization server is deployed for the whole platform
- The orders service configures its issuer-uri to trust that authorization server
- The payments service does exactly the same independently
- Neither service needs to implement its own credential validation logic

![A microservices platform with orders and payments services both trusting one central authorization server](../images/spring-boot-microservices-a-to-z-authorization-server/1788002070016-993955487.png)

---

## 11. Error Handling & Troubleshooting

Most authorization server related problems come from key rotation or endpoint misconfiguration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tokens suddenly fail verification after a key rotation | The old signing key was removed too early from JWKS | Keep both old and new keys published during a rotation overlap window |
| A resource server cannot reach the authorization server | Network connectivity or an incorrect issuer-uri | Verify the issuer-uri and network access from the resource server |
| Consent screens never appear for a new client | The client was registered without the correct scopes configured | Register the client with the exact scopes it needs |
| A self hosted authorization server becomes a single point of failure | No redundancy was built into the deployment | Deploy the authorization server with proper redundancy and monitoring |

> **Note**
> 
> Treat the authorization server as critical shared infrastructure. Every resource server across the platform depends on its availability and correctness.

---

## 12. Testing Performance & Security

### Testing

Test token issuance for every supported grant type and confirm JWKS correctly serves both current and recently rotated keys during a transition.

### Performance

Resource servers typically cache the JWKS response so signing key lookups do not add latency to every single request.

### Security

Protect the authorization server itself rigorously since a compromise there undermines every downstream resource server's trust.

---

## 13. Best Practices

- Centralize on one well maintained authorization server rather than duplicating credential logic
- Rotate signing keys on a predictable schedule with a safe overlap window
- Choose a managed provider unless the team needs the control a self hosted server provides
- Monitor authorization server availability closely since it is critical shared infrastructure
- Keep client registrations and their scopes tightly reviewed

### Key Takeaway

1. An authorization server authenticates the resource owner and issues tokens
2. It exposes an authorization endpoint token endpoint and JWKS endpoint
3. Resource servers verify tokens independently using published signing keys
4. Teams choose between managed providers and self hosting like the Spring Authorization Server project

