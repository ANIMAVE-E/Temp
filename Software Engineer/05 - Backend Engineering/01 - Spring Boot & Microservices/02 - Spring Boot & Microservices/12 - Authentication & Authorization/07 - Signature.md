# Signature

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-signature

*The signature is the third JWT segment proving the header and payload have not been altered since the token was issued.*

![The encoded header and payload joined and passed through a signing function to produce the signature segment](../images/spring-boot-microservices-a-to-z-signature/1788000941200-927669597.png)

---

## 1. What is the Signature?

The signature is computed over the encoded header and encoded payload joined together by a dot.

It proves integrity meaning any change to the header or payload after signing will cause verification to fail.

It does not provide confidentiality since the header and payload remain fully readable to anyone.

The exact algorithm used to compute it is the same one declared in the header's alg field.

> 💡 **Definition**
> 
> The signature is a cryptographic value computed over the encoded header and payload that proves those two segments were not altered after the token was issued.

---

## 2. Why the Signature Matters

Without a signature anyone could edit a token's claims and grant themselves whatever access they wanted.

The signature is the single piece that turns a plain readable JSON structure into something a server can trust.

### What The Signature Provides

- Tamper detection for the header and payload segments
- A way for any trusted party to verify a token independently
- Confidence that claims came from the expected issuer
- The foundation that makes stateless token verification possible at all

---

## 3. Analogy: A Wax Seal On A Letter

Think of the signature like a wax seal pressed onto a letter that proves nobody opened and altered it in transit.

> 💡 **Analogy**
> 
> A recipient checks whether a wax seal is intact before trusting the letter inside it. A broken or mismatched seal immediately signals tampering. The JWT signature plays that exact same role letting a verifier detect any change to the header or payload.

![A sealed letter with a wax seal that a recipient checks before trusting its contents](../images/spring-boot-microservices-a-to-z-signature/1788000942072-957648538.png)

---

## 4. Core Concepts

Two broad signing families cover almost every JWT in production.

### 4.1 HMAC Signing

HMAC algorithms like HS256 use one shared secret for both signing and verification which means every verifier must hold that same secret.

### 4.2 RSA And Elliptic Curve Signing

Asymmetric algorithms like RS256 use a private key to sign and a separate public key to verify letting the public key be distributed freely.

### 4.3 Verification By Recomputation

A verifier never decrypts the signature. It recomputes an expected signature and compares it against the one attached to the token.

![A signing process split between HMAC with a shared secret and RSA with a private key](../images/spring-boot-microservices-a-to-z-signature/1788000942677-192874808.png)

---

## 5. How It Works

Verifying an incoming token follows the reverse of the signing process.

1. The received token is split into its three dot separated segments
2. The verifier recomputes a signature over the received header and payload
3. That recomputed signature is compared against the signature segment in the token
4. A match means the claims can be trusted as unaltered
5. A mismatch means the token is rejected outright

![A received token split recomputed and compared to decide whether the claims can be trusted or the token is rejected](../images/spring-boot-microservices-a-to-z-signature/1788000943276-40885068.png)

---

## 6. Architecture & Components

A few pieces cooperate to make signing and verification consistent across services.

- The signing key either a shared secret or an asymmetric keypair
- The signing algorithm declared in the header and enforced by the verifier
- A constant time comparison function used during verification
- Every service that needs to verify tokens independently

| Algorithm Family | Key Type | Typical Use |
|---|---|---|
| HMAC such as HS256 | One shared secret | Simple setups where every verifier is fully trusted with the secret |
| RSA such as RS256 | Private and public keypair | Multiple independent services verifying tokens from one issuer |

---

## 7. Setup & Configuration

A signing key must be generated and kept secret before any token can be issued.

**java**

```java
SecretKey secretKey = Keys.secretKeyFor(SignatureAlgorithm.HS256);
```

For RSA based signing a keypair is generated instead and only the private key stays with the issuing service.

---

## 8. Basic Implementation

Signing and later verifying a token both flow through the same library call pattern.

**java**

```java
String token = Jwts.builder().subject("alice").signWith(secretKey).compact(); Claims claims = Jwts.parser().verifyWith(secretKey).build().parseSignedClaims(token).getPayload();
```

parseSignedClaims throws a signature exception automatically when verification fails so the application never needs to compare signatures manually.

---

## 9. Advanced Concepts

Two subtler issues matter once an application takes signature verification seriously.

### 9.1 Constant Time Comparison

A naive string comparison can leak timing information about how many characters matched. Signature comparison must use a constant time algorithm to avoid this exposure.

### 9.2 Key Management Across Services

Distributing an HMAC secret to many services increases the risk of leakage while RSA lets only the public key be distributed freely.

![A naive string comparison leaking timing information replaced by a constant time comparison](../images/spring-boot-microservices-a-to-z-signature/1788000943842-680918882.png)

---

## 10. Practical / Real-World Usage

A microservice architecture with a shared signing key shows signature verification distributed across many services.

- One authentication service issues tokens signed with a shared key
- Multiple downstream services each hold that same signing key
- Every service independently verifies incoming tokens without calling the issuer
- No network round trip is needed for basic authenticity verification

![One service issuing tokens with a shared signing key that two other services use to verify independently](../images/spring-boot-microservices-a-to-z-signature/1788000944393-445070128.png)

---

## 11. Error Handling & Troubleshooting

Most signature problems come from key mismatches or algorithm confusion.

| Problem | Likely Cause | Fix |
|---|---|---|
| Signature verification always fails | The verifying service holds a different key than the issuer used | Confirm every service shares the exact correct signing or verification key |
| Verification passes for a token that was tampered with | The verifier never checked the signature before trusting claims | Always call the library's verify method and never skip this step |
| A leaked signing secret compromises every issued token | One shared HMAC secret was distributed too widely | Rotate the compromised key and consider migrating to asymmetric signing |
| Verification is unexpectedly slow under load | An inefficient custom comparison or algorithm was used | Rely on the JWT library's built in optimized verification path |

> **Note**
> 
> Never write a custom signature comparison by hand. Use the JWT library's verification call which already handles constant time comparison correctly.

---

## 12. Testing Performance & Security

### Testing

Test that a token with a modified payload or header fails verification even when the original signature segment is left unchanged.

### Performance

HMAC signing and verification is generally faster than RSA which matters at very high request volumes.

### Security

Protect signing keys with the same rigor as any other production secret and rotate them on a regular schedule.

---

## 13. Best Practices

- Always verify the signature through the JWT library rather than any custom logic
- Choose RSA when multiple independent services need to verify tokens
- Keep signing keys as tightly scoped and well protected as any other secret
- Rotate signing keys periodically and support a graceful rollover window
- Never skip signature verification even for a token that looks trustworthy

### Key Takeaway

1. The signature proves the header and payload were not altered after signing
2. It provides integrity not confidentiality for the token's contents
3. Verification works by recomputing and comparing rather than decrypting
4. HMAC suits a single trusted secret while RSA suits distributed independent verifiers

