# Header

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-header

*The header is the first segment of a JWT and it describes how the token was signed rather than carrying any claim about the user.*

![A JWT header made up of an alg field a typ field and an optional kid field](../images/spring-boot-microservices-a-to-z-header/1788000801577-328908896.png)

---

## 1. What is the Header?

The header is a small JSON object that becomes the first base64url encoded segment of a JWT.

Its most important field is alg which names the algorithm used to produce the signature.

A typ field is also commonly present and simply identifies the token as a JWT.

Unlike the payload the header never carries information about the authenticated user themselves.

> 💡 **Definition**
> 
> The header is the first JWT segment describing metadata about the token itself such as the signing algorithm through the alg field and the token type through the typ field.

---

## 2. Why the Header Matters

A verifier needs to know which algorithm was used before it can even attempt to check the signature.

The header supplies exactly that piece of information right at the very start of the token.

### What The Header Provides

- The signing algorithm a verifier must use to check the signature
- A clear token type marker distinguishing a JWT from other formats
- An optional key identifier supporting smooth key rotation
- A small fixed shape that stays consistent across almost every JWT

---

## 3. Analogy: A Shipping Label Before You Open The Box

Think of the header like a shipping label stuck to the outside of a package describing handling instructions before anyone opens it.

> 💡 **Analogy**
> 
> A shipping label tells a handler how to treat the package before it is even opened such as fragile or this side up. It says nothing about what is inside. The JWT header plays that exact same role describing how to handle the token before anything about the actual user is examined.

![A shipped package with a shipping label describing handling instructions separate from the package contents](../images/spring-boot-microservices-a-to-z-header/1788000802148-816942612.png)

---

## 4. Core Concepts

A short list of fields covers what a typical header contains.

### 4.1 alg

alg names the signing algorithm such as HS256 or RS256 and tells a verifier exactly how to check the signature.

### 4.2 typ

typ is conventionally set to the string JWT and simply identifies the overall token format.

### 4.3 kid

kid identifies which specific signing key was used which matters greatly once an application rotates keys over time.

![A header JSON object where alg names the signing algorithm typ identifies the token type and kid identifies the signing key](../images/spring-boot-microservices-a-to-z-header/1788000802711-827362101.png)

---

## 5. How It Works

Building the header follows a short predictable sequence when a token is issued.

1. The server decides which algorithm will sign this token
2. That algorithm name is placed into the alg field
3. typ is set to JWT to mark the token format
4. The resulting JSON object is base64url encoded
5. That encoded value becomes the first segment of the final token

![A server setting the alg and typ fields then base64url encoding the header into the first token segment](../images/spring-boot-microservices-a-to-z-header/1788000803279-759529203.png)

---

## 6. Architecture & Components

The header cooperates closely with the signature verification process covered in the next topic.

- The alg field driving which verification algorithm gets used
- The typ field marking the overall token format
- An optional kid field supporting multiple signing keys
- The JWT library responsible for reading and trusting these fields correctly

| Field | Purpose |
|---|---|
| alg | Names the algorithm used to produce the signature |
| typ | Identifies the overall token format as JWT |
| kid | Identifies which signing key produced this specific token |

---

## 7. Setup & Configuration

Most JWT libraries set the header automatically once an algorithm and key are supplied.

**java**

```java
String token = Jwts.builder().header().add("kid", "key-2026-01").and().subject("alice").signWith(signingKey).compact();
```

The library fills in alg and typ automatically based on the signing key type while kid can be set explicitly as shown here.

---

## 8. Basic Implementation

Reading the header from an existing token confirms which algorithm produced it.

**java**

```java
String[] parts = token.split("\\.");
String headerJson = new String(Base64.getUrlDecoder().decode(parts[0]));
System.out.println(headerJson);
// prints something like {"alg":"HS256","typ":"JWT"}
```

This kind of inspection is useful for debugging but should never replace an actual verified decode call in application logic.

---

## 9. Advanced Concepts

A known class of attack targets applications that trust the header's alg field blindly.

### 9.1 The Algorithm Confusion Attack

An attacker can craft a token whose header claims alg is none or swaps a symmetric algorithm for an asymmetric one. A verifier that blindly trusts this field can be tricked into skipping real verification entirely.

### 9.2 Supporting Key Rotation With kid

A verifier can maintain several active signing keys and use kid to look up the exact key that matches each incoming token during a rotation window.

![An attacker setting alg to none hoping a verifier trusts the header blindly and skips signature checking](../images/spring-boot-microservices-a-to-z-header/1788000803849-466342259.png)

---

## 10. Practical / Real-World Usage

A key rotation event shows the header's kid field earning its keep.

- The team adds a brand new signing key alongside the existing one
- Newly issued tokens carry the new key's identifier in their kid field
- The verifier reads kid and looks up the matching key from its known key set
- Old tokens signed with the previous key continue verifying correctly until they naturally expire

![A key rotation event where kid in the header lets a verifier look up the correct signing key](../images/spring-boot-microservices-a-to-z-header/1788000804439-955147059.png)

---

## 11. Error Handling & Troubleshooting

Most header related problems come from trusting it without proper verification.

| Problem | Likely Cause | Fix |
|---|---|---|
| An attacker bypasses signature checking entirely | The verifier honored alg none from the header without restriction | Explicitly configure and enforce the expected algorithm on the verifier |
| Tokens fail verification right after a key rotation | The verifier never learned about the newly added signing key | Register every active key and route lookups through kid |
| A token with an unexpected algorithm is accepted | The verifier accepts whatever alg the header specifies | Restrict verification to a fixed explicit algorithm allowlist |
| kid lookups fail unexpectedly | The kid value in the header does not match any known key identifier | Confirm the key set used by the verifier matches the issuer's active keys |

> **Note**
> 
> Never let the header's alg field alone decide which algorithm your verifier uses. Configure an explicit expected algorithm and reject anything else.

---

## 12. Testing Performance & Security

### Testing

Test that a token with alg set to none or an unexpected algorithm is rejected rather than silently accepted.

### Performance

Reading a handful of small header fields adds negligible overhead compared to the rest of verification.

### Security

Always pin the expected algorithm explicitly on the verifier side rather than trusting whatever the incoming header claims.

---

## 13. Best Practices

- Pin an explicit expected algorithm on every verifier rather than trusting the header blindly
- Reject any token whose alg does not match what the application expects
- Use kid consistently once more than one signing key is in play
- Keep the header small since it exists purely to describe the token not carry claims
- Rotate signing keys on a regular schedule using kid to manage the transition

### Key Takeaway

1. The header describes how a token was signed not who it represents
2. alg names the signing algorithm and must always be verified explicitly
3. typ conventionally marks the token as JWT
4. kid supports smooth key rotation by identifying which key signed each token

