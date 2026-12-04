# JWT Between Services

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-jwt-between-services

*JWT between services is the concrete token format carrying both identity and permissions since a service only needs the signing key to verify a JWT without calling anyone.*

![Authentication and authorization covered who and what they can do while jwt between services is the concrete token format carrying both since a service only needs the signing key to verify a jwt without calling anyone](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327161995-921379053.png)

---

## 1. What is a JWT Between Services?

A header describes the signing algorithm used for the token.

A payload carries claims such as subject roles and expiry.

A signature lets any holder of the public key verify integrity.

> 💡 **Definition**
> 
> A JWT used between services is a signed token where a header describes the signing algorithm used for the token a payload carries claims such as subject roles and expiry and a signature lets any holder of the public key verify integrity.

---

## 2. Why JWT Between Services Matters

Calling the auth server on every request to check token validity adds a latency hop and a critical dependency to every call.

Verifying the JWT signature locally using a cached public key instead removes the extra hop while still detecting any tampered token.

### What Local Jwt Verification Provides

- No extra network hop on the path of every single request
- Resilience when the auth server is briefly unavailable
- Fast verification using only a cached public key
- A self contained token that proves its own integrity

---

## 3. Analogy: A Sealed Tamper Evident Envelope

Picture a sealed tamper evident envelope carrying a written id card where anyone can read the card inside without calling the issuing office and the seal alone proves the card was not altered after it was issued.

> 💡 **Analogy**
> 
> A sealed tamper evident envelope carrying a written id card lets anyone read the card inside without calling the issuing office. The seal alone proves the card was not altered after it was issued. A JWT gives services that same self proving envelope for identity claims.

![A sealed tamper evident envelope carrying a written id card where anyone can read the card inside without calling the issuing office and the seal alone proves the card was not altered after it was issued](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327162595-534798786.png)

---

## 4. Core Concepts

A few core ideas define exactly how a JWT behaves.

### 4.1 The Header

A header describes the signing algorithm used for the token.

### 4.2 The Payload

A payload carries claims such as subject roles and expiry.

### 4.3 The Signature

A signature lets any holder of the public key verify integrity.

![Core jwt ideas including a header describes the signing algorithm used for the token a payload carries claims such as subject roles and expiry and a signature lets any holder of the public key verify integrity](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327163164-686845994.png)

---

## 5. How It Works

Signing happens once at login and verification happens independently at every service that later receives the token.

1. An auth server signs a jwt using its private key after login
2. The client attaches the signed jwt to every outgoing request
3. A receiving service fetches the public key to verify the signature
4. A valid signature lets the service trust the claims inside the token

![Auth server signing a jwt using its private key after login the client attaching the signed jwt to every outgoing request a receiving service fetching the public key to verify the signature and a valid signature letting the service trust the claims inside the token](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327163797-891035886.png)

---

## 6. Architecture & Components

A JWT deployment needs a signer a verification key source and a consistent claim schema across services.

- An auth server holding the private signing key
- A public key endpoint services fetch and cache locally
- A consistent claim schema shared across every service
- A short expiry window limiting how long a leaked token stays useful

| Verification Approach | Tradeoff |
|---|---|
| Calling the auth server on every request to check token validity | Adds a latency hop and a critical dependency to every call |
| Verifying the jwt signature locally using a cached public key instead | Removes the extra hop while still detecting any tampered token |

---

## 7. Setup & Configuration

Pointing a resource server at the public key endpoint needs only a single jwk set uri property.

**yaml**

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          jwk-set-uri: https://auth-server/.well-known/jwks.json
```

This exact configuration lets the service fetch and cache the public key needed to verify every incoming JWT locally.

---

## 8. Basic Implementation

Reading claims off a verified JWT inside a controller is a common way to access the calling identity's details.

**java**

```java
@GetMapping("/profile")
public String profile(@AuthenticationPrincipal Jwt jwt) {
    return jwt.getClaimAsString("sub");
}
```

This exact endpoint reads the subject claim off the verified token confirming which identity made the request.

---

## 9. Advanced Concepts

Choosing remote validation versus local verification changes latency and resilience characteristics for every call.

### 9.1 Remote Validation

Calling the auth server on every request to check token validity adds a latency hop and a critical dependency to every call.

### 9.2 Local Verification

Verifying the jwt signature locally using a cached public key instead removes the extra hop while still detecting any tampered token.

![Calling the auth server on every request to check token validity adding a latency hop and a critical dependency to every call compared to verifying the jwt signature locally using a cached public key instead which removes the extra hop while still detecting any tampered token](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327164427-168532774.png)

---

## 10. Practical / Real-World Usage

An auth server outage during maintenance shows exactly why local verification keeps a platform running.

- An auth server goes down during a short maintenance window
- Services keep verifying already issued jwts using cached public keys
- Existing sessions keep working while only new logins are affected
- The outage causes minimal disruption to already authenticated traffic

![Auth server going down during a short maintenance window services keeping verifying already issued jwts using cached public keys and existing sessions keeping working while only new logins are affected](../images/spring-boot-microservices-a-to-z-jwt-between-services/1788327165011-552315028.png)

---

## 11. Error Handling & Troubleshooting

Most JWT issues trace back to a stale cached key an expired token or a claim schema mismatch between services.

| Problem | Likely Cause | Fix |
|---|---|---|
| Verification fails after a key rotation | The service is using a stale cached public key | Refresh the key cache or reduce the cache expiry window |
| Tokens are rejected as expired too quickly | The token lifetime is shorter than the actual request duration | Adjust token expiry to match realistic request patterns |
| One service cannot read an expected claim | The auth server changed the claim schema without notice | Coordinate claim schema changes across every consuming service |
| Verification succeeds but authorization still fails | Role claims are present but named differently than expected | Align role claim naming between the issuer and the consumer |

> **Note**
> 
> A JWT only stays trustworthy when its signature is checked and expiry is enforced on every single request.

---

## 12. Testing Performance & Security

### Testing

Verify a tampered token with an altered claim is rejected by signature verification.

### Performance

Local signature verification using a cached key is fast enough to run on every request without a noticeable cost.

### Security

Keep JWT expiry short and never store sensitive secrets inside the payload since it is only signed not encrypted.

---

## 13. Best Practices

- Verify signatures locally using a cached public key
- Keep token expiry short to limit exposure if leaked
- Never place sensitive secrets inside the JWT payload
- Coordinate claim schema changes across every service
- Rotate signing keys periodically and support graceful overlap

### Key Takeaway

1. A JWT is a self contained signed token carrying identity claims
2. Local signature verification removes a network hop per request
3. Short expiry and careful payload content limit exposure risk
4. The next topic covers configuring an OAuth2 resource server

