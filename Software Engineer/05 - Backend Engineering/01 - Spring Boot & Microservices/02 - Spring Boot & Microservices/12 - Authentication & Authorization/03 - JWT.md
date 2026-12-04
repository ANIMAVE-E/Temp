# JWT

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-jwt

*JWT is a compact self contained token format that carries verifiable claims about a user directly inside the token itself.*

![A header part a payload part and a signature part combined into one complete JWT string](../images/spring-boot-microservices-a-to-z-jwt/1788000659983-699691380.png)

---

## 1. What is JWT?

JWT stands for JSON Web Token and it is an open standard for representing claims as a compact URL safe string.

A JWT is made of three parts separated by dots called the header the payload and the signature.

Because the signature is computed over the header and payload any receiving server can verify the token was not tampered with.

This self contained design is exactly what allows JWT to power stateless token based authentication.

> 💡 **Definition**
> 
> JWT is a compact signed string made of a header a payload and a signature that lets any server verify the claims it carries without a database lookup.

---

## 2. Why JWT Matters

JWT became the dominant token format because it works across languages platforms and services with almost no extra coordination.

A JWT issued by one service can be verified by a completely different service as long as both trust the same signing key.

### What JWT Provides

- A compact URL safe representation that fits easily in a header
- Built in tamper detection through its cryptographic signature
- A standard set of claims recognized across many libraries and platforms
- No need for a server side lookup to verify basic authenticity

---

## 3. Analogy: A Notarized Document

Think of a JWT like a notarized document carrying a seal that proves it has not been altered since it was signed.

> 💡 **Analogy**
> 
> A notarized document lets anyone verify its authenticity just by checking the notary's seal without calling the notary directly. A JWT works the same way. Its signature lets any server confirm the claims are genuine without contacting the server that originally issued the token.

![A notarized document with content and a notary seal that anyone can use to verify authenticity](../images/spring-boot-microservices-a-to-z-jwt/1788000661045-594997508.png)

---

## 4. Core Concepts

A short list of standard claims covers what a typical JWT carries.

### 4.1 The Three Part Structure

A JWT is always structured as header dot payload dot signature and the following topics in this module cover each part individually.

### 4.2 Standard Claims

Common standard claims include iss for issuer sub for subject exp for expiration and iat for issued at time.

### 4.3 Custom Claims

Beyond the standard set an application can add its own custom claims such as roles or a tenant identifier.

![A JWT's standard claims including issuer subject and expiration](../images/spring-boot-microservices-a-to-z-jwt/1788000661679-752658000.png)

---

## 5. How It Works

Building a JWT follows a short well defined sequence.

1. The server decides which claims to include such as subject and expiration
2. The header and payload are each base64url encoded
3. A signature is computed over the encoded header and payload using a secret or private key
4. The three parts are joined together with dots into one final string
5. That complete JWT string is issued to the client

![A server building claims encoding them computing a signature and joining the three parts into a final JWT](../images/spring-boot-microservices-a-to-z-jwt/1788000662277-737338768.png)

---

## 6. Architecture & Components

A few pieces work together whenever an application issues and verifies JWTs.

- A signing key either a shared secret or an asymmetric keypair
- A JWT library responsible for encoding decoding and signature verification
- The issuing endpoint that builds and signs a new token
- Every downstream service that verifies the token independently

| Claim | Meaning |
|---|---|
| iss | Identifies who issued the token |
| sub | Identifies the subject the token represents |
| exp | The timestamp after which the token is no longer valid |
| iat | The timestamp the token was originally issued |

---

## 7. Setup & Configuration

A JWT library needs to be added before an application can issue or verify tokens.

**xml**

```xml
<dependency> <groupId>io.jsonwebtoken</groupId> <artifactId>jjwt-api</artifactId> <version>0.12.6</version>
</dependency>
```

Spring Security also ships its own JWT support built on the Nimbus JOSE library for resource server scenarios covered later in this module.

---

## 8. Basic Implementation

Building a simple signed token is a short amount of code with a library like jjwt.

**java**

```java
String token = Jwts.builder().subject("alice").issuedAt(new Date()).expiration(Date.from(Instant.now().plus(Duration.ofMinutes(15)))).signWith(secretKey).compact();
```

compact produces the final three part dot separated JWT string ready to send to the client.

---

## 9. Advanced Concepts

Choosing the right signing algorithm is one of the more consequential JWT decisions a team makes early on.

### 9.1 HMAC Versus RSA Signing

HS256 uses one shared secret that both signs and verifies while RS256 uses a private key to sign and a separate public key to verify allowing safe key distribution.

### 9.2 Encryption Versus Signing

A signed JWT proves authenticity but its payload remains readable to anyone. An encrypted JWT hides the payload content entirely and is used far less often than the signed style.

![A signing algorithm choice between HMAC with a shared secret and RSA with a public private keypair](../images/spring-boot-microservices-a-to-z-jwt/1788000662886-655773742.png)

---

## 10. Practical / Real-World Usage

A single issued JWT commonly serves several different client types at once.

- A user logs in successfully and the server issues one JWT
- A mobile app uses that same token to call backend services
- A web app uses the identical token format for its own API calls
- A partner integration verifies the same JWT independently using the shared public key

![A single issued JWT reused across a mobile app a web app and a partner integration](../images/spring-boot-microservices-a-to-z-jwt/1788000663906-703327976.png)

---

## 11. Error Handling & Troubleshooting

Most JWT problems come from signature mismatches or expiry handling mistakes.

| Problem | Likely Cause | Fix |
|---|---|---|
| Signature verification always fails | The verifying service uses a different key than the issuing service | Ensure every service shares the correct signing or verification key |
| A token appears valid despite being tampered with | The application never verifies the signature before trusting claims | Always verify the signature before reading any claim |
| Tokens expire faster than expected | The exp claim was set using the wrong time unit | Confirm exp is expressed in seconds since epoch as the standard requires |
| Sensitive data leaks from a JWT payload | A signed but unencrypted JWT was used to carry secret information | Never place secret data in a signed only JWT payload |

> **Note**
> 
> A signed JWT is tamper evident but not confidential. Anyone who intercepts it can read its payload even without the signing key.

---

## 12. Testing Performance & Security

### Testing

Test signature verification with a valid token an expired token and a token signed with the wrong key to confirm each is handled correctly.

### Performance

Signature verification is fast and involves no database lookup which is one of JWT's key performance advantages.

### Security

Never trust an unverified JWT. Always validate the signature and expiration before reading any claim from the payload.

---

## 13. Best Practices

- Always verify the signature before trusting any claim in the payload
- Keep access token lifetimes short to limit exposure from a leaked token
- Prefer RS256 over HS256 when multiple services need to verify tokens independently
- Never place secret or sensitive data inside an unencrypted JWT payload
- Rotate signing keys periodically and support graceful key rollover

### Key Takeaway

1. JWT is a compact three part signed token carrying verifiable claims
2. Standard claims like iss sub and exp describe the token's identity and validity window
3. A signature lets any trusted server verify a JWT without a database lookup
4. A signed JWT is tamper evident but its payload remains readable unless separately encrypted

