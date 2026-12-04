# Client

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-client

*A client is the registered application requesting delegated access on a resource owner's behalf identified by a client_id and sometimes a client_secret.*

![An OAuth2 client identified by a client_id and split between confidential and public client types](../images/spring-boot-microservices-a-to-z-client/1788001997994-299721564.png)

---

## 1. What is a Client?

A client is any application registered with an authorization server to request delegated access on behalf of a resource owner.

Every client receives a client_id identifying it uniquely to the authorization server.

A confidential client can also securely hold a client_secret while a public client cannot safely store any secret at all.

This confidential versus public distinction directly shapes which grant type and security measures a given client should use.

> 💡 **Definition**
> 
> A client is a registered application identified by a client_id that requests delegated access on a resource owner's behalf either as a confidential or public client type.

---

## 2. Why Client Matters

Every client must be explicitly registered so an authorization server knows exactly who is requesting access on any given request.

Getting the client type right determines which security protections apply to a given application.

### What Client Registration Provides

- A verifiable identity for every application requesting access
- A registered redirect URI preventing tokens from being sent to the wrong destination
- A clear distinction between applications that can and cannot hold a secret safely
- The ability to revoke or rotate credentials for one specific client without affecting others

---

## 3. Analogy: A Registered Courier With Verified Credentials

Think of an OAuth2 client like a courier service that must be registered and show identification before a warehouse releases any package to them.

> 💡 **Analogy**
> 
> A warehouse never releases a package to just anyone claiming to be a courier. The courier company registers in advance and shows a verified badge at pickup. An OAuth2 client goes through that same registration process presenting its client_id and secret before an authorization server trusts it.

![A registered courier presenting a verified badge at a warehouse pickup desk before a package is released](../images/spring-boot-microservices-a-to-z-client/1788001998569-30295806.png)

---

## 4. Core Concepts

Two identifiers and one crucial type distinction cover most of what matters about a client.

### 4.1 client_id

This public identifier names the client uniquely to the authorization server and appears openly in requests.

### 4.2 client_secret

This confidential credential proves the client's identity and must never be exposed to end users or embedded in public code.

### 4.3 Confidential Versus Public Clients

A confidential client like a backend server can securely hold a secret while a public client like a mobile app or single page app cannot.

![Client types spanning a confidential web server app a public single page app a public mobile app and a confidential backend service](../images/spring-boot-microservices-a-to-z-client/1788001999135-609887223.png)

---

## 5. How It Works

Client registration happens once and produces the credentials every later request relies on.

1. A developer registers the application with the authorization server
2. The authorization server issues a client_id unique to that application
3. A confidential client also receives a client_secret to hold securely
4. A public client instead relies on PKCE rather than a static secret
5. Every later request from this client presents its client_id and any applicable credential

![A registered client receiving a client_id and either a client_secret or relying on PKCE depending on its type](../images/spring-boot-microservices-a-to-z-client/1788001999686-741075176.png)

---

## 6. Architecture & Components

A handful of pieces make up a client's registration with the authorization server.

- The client_id identifying the application
- An optional client_secret for confidential clients
- A registered redirect URI restricting where tokens can be delivered
- A set of allowed scopes and grant types the client is permitted to use

| Client Type | Example | Can Hold A Secret |
|---|---|---|
| Confidential | A backend server rendered web application | Yes |
| Public | A single page application running in a browser | No |
| Public | A native mobile application | No |
| Confidential | A machine to machine backend service | Yes |

---

## 7. Setup & Configuration

A confidential client's credentials are typically configured through externalized properties.

**yaml**

```yaml
spring: security: oauth2: client: registration: my-client: client-id: orders-service client-secret: ${OAUTH_CLIENT_SECRET} authorization-grant-type: client_credentials
```

The client-secret should always come from a secure external source such as an environment variable or secrets manager rather than being hardcoded.

---

## 8. Basic Implementation

A registered OAuth2Client bean lets Spring Security manage credentials and token exchange on the client's behalf.

**java**

```java
@Bean
OAuth2AuthorizedClientManager authorizedClientManager( ClientRegistrationRepository clientRegistrationRepository, OAuth2AuthorizedClientRepository authorizedClientRepository) { OAuth2AuthorizedClientProvider provider = OAuth2AuthorizedClientProviderBuilder.builder().clientCredentials().build(); DefaultOAuth2AuthorizedClientManager manager = new DefaultOAuth2AuthorizedClientManager(clientRegistrationRepository, authorizedClientRepository); manager.setAuthorizedClientProvider(provider); return manager;
}
```

This manager handles requesting and refreshing tokens on behalf of the registered client automatically.

---

## 9. Advanced Concepts

Public clients need extra protection since they cannot hold a static secret safely.

### 9.1 PKCE For Public Clients

PKCE lets a public client prove it initiated a given authorization request using a dynamically generated verifier rather than a static secret. This is covered fully in the authorization code flow topic.

### 9.2 Client Credential Rotation

A confidential client's secret should be rotated periodically and the authorization server should support a brief overlap window during rotation.

![A public client unable to store a secret safely protected instead through PKCE's verifier and challenge mechanism](../images/spring-boot-microservices-a-to-z-client/1788002000269-398762140.png)

---

## 10. Practical / Real-World Usage

Registering a new application with an authorization server is a common early integration step.

- A developer registers a new application through the authorization server's admin console
- A redirect URI is configured restricting where authorization responses can be delivered
- The authorization server issues a client_id and for a confidential client a client_secret
- These credentials are stored securely and referenced by the application's configuration

![A developer registering an application through an admin console configuring a redirect URI and receiving issued credentials](../images/spring-boot-microservices-a-to-z-client/1788002000851-164195531.png)

---

## 11. Error Handling & Troubleshooting

Most client related problems come from a leaked secret or a misconfigured redirect URI.

| Problem | Likely Cause | Fix |
|---|---|---|
| A client_secret appears in client side JavaScript | A confidential grant type was mistakenly used for a public client | Switch to a public client flow such as authorization code with PKCE |
| Authorization requests are rejected with a redirect mismatch error | The redirect URI in the request does not match the registered one exactly | Register the exact redirect URI the client uses |
| A compromised client_secret grants ongoing unauthorized access | The secret was never rotated after a suspected leak | Rotate the client_secret immediately and audit recent token issuance |
| A public client is rejected for missing a secret | The wrong grant type was configured for a client that cannot hold a secret | Configure a public client appropriate grant type with PKCE |

> **Note**
> 
> Never embed a client_secret inside a mobile app or browser based application. Only a confidential client can hold one safely.

---

## 12. Testing Performance & Security

### Testing

Test that a request presenting an incorrect client_secret is rejected and that redirect URI validation correctly blocks an unregistered URI.

### Performance

Client credential validation is a lightweight lookup against the authorization server's client registry with minimal overhead.

### Security

Store every client_secret in a secrets manager or environment variable rather than in source controlled configuration files.

---

## 13. Best Practices

- Classify every client correctly as confidential or public before choosing a grant type
- Never embed a client_secret in a public client such as a mobile app or browser application
- Register exact redirect URIs rather than broad wildcard patterns
- Rotate confidential client secrets on a regular schedule
- Store client credentials in a secrets manager rather than plain configuration files

### Key Takeaway

1. A client is a registered application identified by a client_id
2. Confidential clients can securely hold a client_secret while public clients cannot
3. Redirect URI registration prevents tokens from being delivered to the wrong destination
4. Public clients rely on PKCE rather than a static secret for protection

