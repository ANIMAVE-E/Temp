# Client Credentials Flow

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-client-credentials-flow

*The client credentials flow lets one service obtain a token using only its own credentials with no resource owner involved at all.*

![A service presenting its client_id and client_secret directly to an authorization server to receive an access token](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002364111-864865281.png)

---

## 1. What is the Client Credentials Flow?

The client credentials flow authenticates the client itself rather than any human resource owner.

A confidential client presents its own client_id and client_secret directly to the token endpoint.

There is no redirect no login screen and no consent step anywhere in this flow.

It is the standard choice for machine to machine communication between backend services.

> 💡 **Definition**
> 
> The client credentials flow is the OAuth2 grant type where a confidential client exchanges its own credentials directly for a token with no resource owner involved.

---

## 2. Why the Client Credentials Flow Matters

Many backend calls happen between services with no human user present at all such as a scheduled job or an internal integration.

This flow gives those calls a properly scoped identity without inventing a fake user account to represent the service.

### What This Flow Provides

- A clean way to authenticate service to service calls with no human involved
- Scoped access limited to exactly what the calling service needs
- A simple single request exchange with no redirect or browser interaction
- A natural fit for scheduled jobs and background integrations

---

## 3. Analogy: A Delivery Vendor With Its Own Company Badge

Think of the client credentials flow like a delivery vendor entering a warehouse gate using their own company issued badge rather than needing a specific customer to vouch for them.

> 💡 **Analogy**
> 
> A delivery vendor does not need a specific customer present to enter the warehouse. Their own company badge is enough on its own. The client credentials flow works the same way letting a service authenticate purely on its own identity with no resource owner in the loop.

![A delivery vendor entering a warehouse gate directly using their own company issued badge](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002364990-356684452.png)

---

## 4. Core Concepts

A short list of properties distinguishes this flow from the authorization code flow covered earlier.

### 4.1 No Resource Owner

There is no human user in this flow at all. The client is authenticating purely on its own behalf.

### 4.2 Direct Credential Exchange

The client calls the token endpoint directly in one single request with no redirect involved.

### 4.3 Machine To Machine Access

This flow is the standard choice whenever one backend service needs to call another.

![The client credentials flow characterized by no resource owner a direct exchange and machine to machine access](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002365745-301441645.png)

---

## 5. How It Works

The entire flow happens in a single request response exchange.

1. A service needs to call another protected service
2. It sends a POST request to the token endpoint with its client_id and client_secret
3. The authorization server validates those credentials directly
4. A valid credential pair results in an access token being issued
5. The calling service uses that token as a bearer credential against the target service

![A service requesting a token directly with its credentials and either receiving a token or being rejected](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002366479-474043421.png)

---

## 6. Architecture & Components

Only two of the four OAuth2 roles are involved in this flow.

- The client authenticating with its own credentials
- The authorization server validating those credentials and issuing a token
- No resource owner role participates at all
- The resource server receiving and verifying the resulting token normally

| Aspect | Authorization Code Flow | Client Credentials Flow |
|---|---|---|
| Resource owner involved | Yes | No |
| Redirect required | Yes | No |
| Typical caller | A user facing web or mobile app | A backend service or scheduled job |
| Consent screen | Shown to the user | Never shown |

---

## 7. Setup & Configuration

Spring Security's OAuth2 client support configures this grant type declaratively just like the authorization code flow.

**yaml**

```yaml
spring: security: oauth2: client: registration: orders-service: client-id: orders-service client-secret: ${OAUTH_CLIENT_SECRET} authorization-grant-type: client_credentials scope: inventory.read
```

authorization-grant-type set to client_credentials selects this exact flow for the registered client.

---

## 8. Basic Implementation

An OAuth2AuthorizedClientManager can request a client credentials token programmatically.

**java**

```java
OAuth2AuthorizeRequest request = OAuth2AuthorizeRequest.withClientRegistrationId("orders-service").principal("orders-service").build(); OAuth2AuthorizedClient client = authorizedClientManager.authorize(request);
String token = client.getAccessToken().getTokenValue();
```

This token can now be attached as a bearer header when calling another protected service.

---

## 9. Advanced Concepts

Caching tokens correctly matters more here since calls between services can be frequent.

### 9.1 Token Caching Between Calls

Requesting a fresh token on every single outgoing call adds unnecessary overhead. Caching a token until it nears expiry and reusing it across many calls is standard practice.

### 9.2 Scoping Service Identities Narrowly

Each service should request only the specific scopes it needs when calling another service rather than one broad shared credential used everywhere.

![An orders service caching its client credentials token and reusing it across multiple calls to an inventory service](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002367157-498700892.png)

---

## 10. Practical / Real-World Usage

A nightly batch job with no human present is a textbook use case for this flow.

- A scheduled batch job runs automatically overnight
- It requests a client credentials token before calling the reporting service
- The reporting service verifies the token exactly like any other request
- A report is generated with no human ever involved in the authentication step

![A nightly batch job requesting a client credentials token and calling a reporting service to generate a report automatically](../images/spring-boot-microservices-a-to-z-client-credentials-flow/1788002367751-359554691.png)

---

## 11. Error Handling & Troubleshooting

Most client credentials problems come from credential leaks or overly broad scope requests.

| Problem | Likely Cause | Fix |
|---|---|---|
| Token requests are rejected with invalid client | The client_id or client_secret is incorrect or was rotated without updating configuration | Verify the exact credentials match what is registered with the authorization server |
| A service holds far more scope than it needs | Scopes were requested broadly rather than deliberately | Request only the specific scopes the service requires |
| Every single call requests a brand new token | No caching was implemented for the client credentials token | Cache the token until it nears expiry and reuse it across calls |
| A leaked client_secret compromises an entire service identity | The secret was stored insecurely or committed to source control | Rotate the compromised secret immediately and use a secrets manager going forward |

> **Note**
> 
> Never commit a client_secret to source control. Use a secrets manager or environment variable exclusively for this credential.

---

## 12. Testing Performance & Security

### Testing

Test that a service with an invalid client_secret is rejected and that a valid credential pair successfully obtains a properly scoped token.

### Performance

Caching the obtained token avoids unnecessary token endpoint calls on every single outgoing request.

### Security

Treat every client_secret with the same rigor as a database password since it grants direct programmatic access.

---

## 13. Best Practices

- Cache the obtained token and reuse it until it nears expiry
- Request only the narrow scopes a given service integration needs
- Store every client_secret in a secrets manager rather than plain configuration
- Rotate service credentials on a regular schedule
- Reserve this flow exclusively for genuine machine to machine scenarios

### Key Takeaway

1. The client credentials flow authenticates a service using only its own credentials
2. No resource owner or redirect is involved anywhere in this flow
3. It is the standard choice for machine to machine and scheduled job scenarios
4. Caching tokens and scoping credentials narrowly keep this flow both efficient and secure

