# OAuth2 Client

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-oauth2-client

*An OAuth2 client is the role that obtains a token before calling someone else since a service calling another protected service needs its own valid token.*

![A resource server covered how a service accepts incoming tokens while an oauth2 client is the role that obtains a token before calling someone else since a service calling another protected service needs its own valid token](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327349673-286761346.png)

---

## 1. What is an OAuth2 Client?

A client registration holds credentials for one specific auth server.

The client credentials grant fits service to service calls without a user.

An obtained access token is attached to the outgoing request automatically.

> 💡 **Definition**
> 
> An OAuth2 client is a service where a client registration holds credentials for one specific auth server the client credentials grant fits service to service calls without a user and an obtained access token is attached to the outgoing request automatically.

---

## 2. Why OAuth2 Client Matters

Fetching a fresh token before every outgoing service to service call adds unnecessary latency and load on the auth server for no real benefit.

Caching the token until it is close to expiry instead reuses a valid token across many calls while staying safe from expiry.

### What Token Caching Provides

- Fewer round trips to the auth server for outgoing calls
- Lower latency on every service to service request
- Reduced load on a shared auth server during traffic spikes
- Automatic refresh handled without manual token management

---

## 3. Analogy: A Contractor Picking Up A Visitor Badge

Picture a contractor picking up a visitor badge before entering a client site where the contractor presents credentials at the front desk first and only then does security issue a badge that opens the relevant doors.

> 💡 **Analogy**
> 
> A contractor picking up a visitor badge before entering a client site has the contractor present credentials at the front desk first. Only then does security issue a badge that opens the relevant doors for that visit. An OAuth2 client plays that same role obtaining its own badge before making a call.

![A contractor picking up a visitor badge before entering a client site where the contractor presents credentials at the front desk first and only then does security issue a badge that opens the relevant doors](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327350565-172083730.png)

---

## 4. Core Concepts

A few core ideas define exactly how an OAuth2 client behaves.

### 4.1 Client Registration

A client registration holds credentials for one specific auth server.

### 4.2 The Client Credentials Grant

The client credentials grant fits service to service calls without a user.

### 4.3 Automatic Token Attachment

An obtained access token is attached to the outgoing request automatically.

![Core oauth2 client ideas including a client registration holds credentials for one specific auth server the client credentials grant fits service to service calls without a user and an obtained access token is attached to the outgoing request automatically](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327352005-308351299.png)

---

## 5. How It Works

A service acting as its own identity requests a token before it can call a protected downstream service.

1. A service needs to call another protected service on its own behalf
2. The oauth2 client requests a token from the auth server using its credentials
3. The auth server returns a short lived access token for that client
4. The client attaches the token and calls the target service directly

![Service needing to call another protected service on its own behalf the oauth2 client requesting a token from the auth server using its credentials the auth server returning a short lived access token for that client and the client attaching the token and calling the target service directly](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327353340-408985143.png)

---

## 6. Architecture & Components

The client credentials flow needs registered credentials a token endpoint and a place to cache the resulting token.

- A registered client id and secret trusted by the auth server
- A token endpoint the client calls to obtain access tokens
- A token cache that avoids refetching a still valid token
- An HTTP client wrapper that attaches the token automatically

| Token Fetching Approach | Tradeoff |
|---|---|
| Fetching a fresh token before every outgoing service to service call | Adds unnecessary latency and load on the auth server for no real benefit |
| Caching the token until it is close to expiry instead | Reuses a valid token across many calls while staying safe from expiry |

---

## 7. Setup & Configuration

Registering a service as an OAuth2 client needs only a provider entry and a registration entry in configuration.

**yaml**

```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          inventory-client:
            provider: platform
            client-id: billing-service
            client-secret: ${CLIENT_SECRET}
            authorization-grant-type: client_credentials
```

This exact configuration lets the billing service obtain tokens for calling the inventory service using its own credentials.

---

## 8. Basic Implementation

Attaching an OAuth2 authorized client to a RestClient call is a common way to make an authenticated outbound request.

**java**

```java
RestClient client = RestClient.builder()
    .requestInterceptor(oauth2ClientInterceptor)
    .build();
client.get().uri("http://inventory-service/stock").retrieve();
```

This exact call automatically attaches a cached client credentials token before the request reaches the inventory service.

---

## 9. Advanced Concepts

Choosing per call fetching versus cached tokens changes latency and load on the auth server under real traffic.

### 9.1 Per Call Fetching

Fetching a fresh token before every outgoing service to service call adds unnecessary latency and load on the auth server for no real benefit.

### 9.2 Cached Tokens

Caching the token until it is close to expiry instead reuses a valid token across many calls while staying safe from expiry.

![Fetching a fresh token before every outgoing service to service call adding unnecessary latency and load on the auth server for no real benefit compared to caching the token until it is close to expiry instead which reuses a valid token across many calls while staying safe from expiry](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327355038-979134305.png)

---

## 10. Practical / Real-World Usage

A billing service reaching into inventory data shows exactly how a cached client credentials token supports routine internal calls.

- A billing service needs inventory data from a protected inventory service
- The oauth2 client obtains a cached access token for the client credentials grant
- The inventory service accepts the token and returns the requested data
- Subsequent calls reuse the same token until it nears expiry

![Billing service needing inventory data from a protected inventory service the oauth2 client obtaining a cached access token for the client credentials grant and the inventory service accepting the token and returning the requested data](../images/spring-boot-microservices-a-to-z-oauth2-client/1788327356416-629351640.png)

---

## 11. Error Handling & Troubleshooting

Most OAuth2 client issues trace back to wrong credentials a misconfigured grant type or a token that expired mid flight.

| Problem | Likely Cause | Fix |
|---|---|---|
| The client cannot obtain any token | The client id or secret does not match the auth server registration | Verify the client credentials match what the auth server expects |
| Outgoing calls fail with an authorization error | The wrong grant type is configured for a service to service call | Use the client credentials grant for non user calls |
| Calls fail intermittently under load | The cached token expired and refresh has not completed yet | Refresh the token slightly before it expires |
| Every outgoing call is unexpectedly slow | The client is fetching a new token on every single request | Enable token caching so a valid token is reused |

> **Note**
> 
> An OAuth2 client only stays reliable when its token cache refreshes ahead of expiry rather than waiting for a request to fail first.

---

## 12. Testing Performance & Security

### Testing

Verify an outgoing call attaches a valid token and succeeds against a real resource server.

### Performance

Token caching keeps outgoing call latency low by avoiding an auth server round trip on every request.

### Security

Store client secrets outside source code and rotate them on the same schedule as other sensitive credentials.

---

## 13. Best Practices

- Cache tokens and refresh them shortly before expiry
- Use the client credentials grant for service to service calls
- Keep client secrets outside source code and rotate them regularly
- Verify grant type matches the actual calling scenario
- Monitor auth server load generated by client token requests

### Key Takeaway

1. An OAuth2 client obtains tokens before calling other services
2. The client credentials grant fits calls without a human user
3. Token caching keeps outgoing calls fast and the auth server light
4. The next topic covers dedicated service to service authentication

