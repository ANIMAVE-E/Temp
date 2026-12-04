# JWT Validation

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-jwt-validation

*JWT validation is the full checklist of checks a verifier runs beyond just the signature before it can fully trust a token's claims.*

![A received token passing through signature expiration issuer and audience checks before being fully trusted](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001235273-968897350.png)

---

## 1. What is JWT Validation?

JWT validation is the complete set of checks a verifier must run before treating a token's claims as trustworthy.

Signature verification alone is not enough. A correctly signed token can still be expired meant for a different service or issued by an untrusted source.

A thorough validation checklist includes signature expiration not before time issuer and audience checks.

Skipping any one of these checks can open a real security gap even if the signature itself checks out perfectly.

> 💡 **Definition**
> 
> JWT validation is the complete checklist covering signature expiration not before time issuer and audience that a verifier must run before trusting a token's claims.

---

## 2. Why JWT Validation Matters

A token that passes signature verification is not automatically safe to trust for every purpose.

A valid token from a different service or one issued long ago could still cause real damage if the remaining checks are skipped.

### What Full Validation Provides

- Confidence that a token has not simply passed its expiration silently
- Assurance that a token was issued by a trusted issuer
- A guarantee that a token intended for one service cannot be replayed against another
- A complete defense rather than relying on signature verification alone

---

## 3. Analogy: A Multi Point Delivery Checklist

Think of JWT validation like a delivery driver running a full checklist rather than only checking that a package seal is intact.

> 💡 **Analogy**
> 
> A driver checks the seal the destination address and whether it is within the agreed delivery window before accepting a package. Checking only the seal and skipping the address would let the wrong package through. JWT validation runs that same complete checklist rather than stopping at signature verification alone.

![A delivery package checked against a seal check an address check and a delivery window check before being accepted](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001235978-372167486.png)

---

## 4. Core Concepts

A short checklist of claims covers the full validation process.

### 4.1 Signature Verification

The very first check confirms the token has not been tampered with as covered in the earlier signature topic.

### 4.2 exp And nbf

exp confirms the token has not expired while nbf confirms the token has become valid if it carries a future activation time.

### 4.3 iss And aud

iss confirms the token came from a trusted issuer and aud confirms the token was intended for this specific service.

![A validation checklist covering signature expiration not before issuer and audience checks](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001236608-303181400.png)

---

## 5. How It Works

A thorough verifier runs every check in sequence and stops at the first failure.

1. The received token is parsed into its three segments
2. The signature is verified against the expected signing key
3. exp is checked to confirm the token has not expired
4. iss is checked to confirm the token came from a trusted issuer
5. aud is checked to confirm the token was intended for this specific service
6. Only after every check passes are the token's claims trusted

![A token parsed then checked through signature expiration issuer and audience validation before being trusted](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001237536-136921548.png)

---

## 6. Architecture & Components

A validation library typically bundles these checks together into one configurable call.

- A parser configured with the expected signing key or public key
- An expected issuer value the verifier compares against iss
- An expected audience value the verifier compares against aud
- A small clock skew tolerance applied to exp and nbf comparisons

| Claim | Check Performed |
|---|---|
| Signature | Confirms the token was not tampered with |
| exp | Confirms the current time is before expiration |
| nbf | Confirms the current time is after the activation time |
| iss | Confirms the token came from a trusted issuer |
| aud | Confirms the token was intended for this service |

---

## 7. Setup & Configuration

A JWT parser can be configured with the full set of expected values up front.

**java**

```java
JwtParser parser = Jwts.parser().verifyWith(signingKey).requireIssuer("auth-service").requireAudience("orders-service").build();
```

requireIssuer and requireAudience configure the parser to reject any token that does not match these exact expected values.

---

## 8. Basic Implementation

Parsing a token with this configured parser runs the full checklist automatically.

**java**

```java
try { Claims claims = parser.parseSignedClaims(token).getPayload(); // token is fully validated at this point
} catch (JwtException e) { throw new BadCredentialsException("Invalid token", e);
}
```

A single JwtException catch block covers every failure across signature expiration issuer and audience checks.

---

## 9. Advanced Concepts

Two subtler details make validation robust in real deployments.

### 9.1 Clock Skew Tolerance

Distributed servers rarely have perfectly synchronized clocks so a small leeway window is often applied to exp and nbf comparisons to avoid false rejections.

### 9.2 Algorithm Allowlisting

A verifier should explicitly restrict which signing algorithms it accepts rather than trusting whatever the token's header claims as covered earlier in the header topic.

![A small clock skew between servers addressed with a leeway tolerance applied to expiration checks](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001238323-190744086.png)

---

## 10. Practical / Real-World Usage

The audience check earns its keep directly in a multi service architecture.

- A token is issued with aud set specifically to orders-service
- That token is correctly accepted when presented to the orders service
- The exact same token is correctly rejected if presented to the payments service
- This prevents a token meant for one service from being replayed against another

![A token scoped to orders-service accepted there but rejected when presented to the payments service](../images/spring-boot-microservices-a-to-z-jwt-validation/1788001239043-743995628.png)

---

## 11. Error Handling & Troubleshooting

Most validation problems come from a skipped check or overly strict clock handling.

| Problem | Likely Cause | Fix |
|---|---|---|
| A token from an untrusted source is accepted | The issuer check was never configured on the parser | Configure requireIssuer explicitly with the expected trusted issuer |
| A token meant for another service is accepted | The audience check was never configured on the parser | Configure requireAudience explicitly for this specific service |
| Valid tokens are randomly rejected as expired | No clock skew tolerance was applied across distributed servers | Apply a small reasonable leeway window to expiration checks |
| An algorithm confusion style attack succeeds | The verifier accepted whatever algorithm the header specified | Restrict verification to an explicit expected algorithm allowlist |

> **Note**
> 
> Signature verification alone is not full validation. Always configure issuer audience and expiration checks explicitly rather than relying on defaults.

---

## 12. Testing Performance & Security

### Testing

Test each check independently including a token with a wrong issuer a wrong audience and one that has expired.

### Performance

Running the full validation checklist adds only a small constant amount of work compared to signature verification alone.

### Security

Treat every claim check as mandatory rather than optional. A skipped check is a real security gap even if it seems unlikely to be exploited.

---

## 13. Best Practices

- Always configure issuer and audience checks explicitly rather than skipping them
- Apply a small reasonable clock skew tolerance across distributed servers
- Restrict accepted signing algorithms to an explicit allowlist
- Run the full validation checklist through a configured library rather than hand rolled checks
- Fail closed and reject the request whenever any single check fails

### Key Takeaway

1. JWT validation covers signature expiration issuer and audience checks together
2. Signature verification alone is not sufficient for full trust
3. Clock skew tolerance avoids false rejections across distributed servers
4. Audience checks prevent a token meant for one service from being replayed elsewhere

