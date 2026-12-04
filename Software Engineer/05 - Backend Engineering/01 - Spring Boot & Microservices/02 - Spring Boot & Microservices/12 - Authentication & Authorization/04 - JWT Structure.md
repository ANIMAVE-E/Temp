# JWT Structure

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-jwt-structure

*JWT structure is the exact three segment layout of base64url encoded text joined by dots that makes a token both compact and easy to parse.*

![A header segment a payload segment and a signature segment joined together by dot separators](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000733791-634554551.png)

---

## 1. What is JWT Structure?

A JWT always follows the exact same layout of three segments joined by two dot characters.

The first segment is the header the second is the payload and the third is the signature.

Both the header and payload are plain JSON objects that get base64url encoded before being placed into the token.

This predictable structure is what lets every JWT library parse a token the exact same way regardless of what claims it carries.

> 💡 **Definition**
> 
> JWT structure is the fixed header dot payload dot signature layout where the header and payload are base64url encoded JSON and the signature is a base64url encoded cryptographic value.

---

## 2. Why JWT Structure Matters

A predictable structure means any JWT library in any language can parse a token without needing to know its specific claims in advance.

It also makes a JWT trivially inspectable which helps enormously during debugging and integration work.

### What This Structure Provides

- A universal three segment shape every JWT library understands
- Easy splitting on the dot character to isolate each part
- A compact URL and header safe encoding that avoids special character issues
- Straightforward inspection of claims without needing the signing key

---

## 3. Analogy: A Concert Ticket With Three Stamped Sections

Think of JWT structure like a concert ticket divided into three clearly stamped sections rather than one unstructured slip of paper.

> 💡 **Analogy**
> 
> A concert ticket often has a seat section a price section and a security hologram section each in a fixed predictable place. Anyone reading the ticket instantly knows where to look for each piece of information. JWT structure gives every token that same predictable three part layout.

![A concert ticket divided into a seat section a price section and a security hologram section](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000734347-442315025.png)

---

## 4. Core Concepts

Base64url encoding is the single most important detail to understand about JWT structure.

### 4.1 Base64url Encoding

Base64url is a variant of standard base64 that replaces characters unsafe in URLs and typically omits padding.

### 4.2 Readable Not Encrypted

Base64url encoding is fully reversible by anyone which means a JWT payload is readable and never confidential on its own.

### 4.3 The Dot Separator

The single dot character between each segment gives every parser a simple reliable way to split the token into its three parts.

![Base64url encoding described as no padding url and header safe and readable rather than encrypted](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000734911-686323582.png)

---

## 5. How It Works

Building the final token string follows the same short sequence every time.

1. The header JSON object is base64url encoded into its own segment
2. The payload JSON object is base64url encoded into its own segment
3. A signature is computed and base64url encoded into the third segment
4. The three segments are joined together separated by dot characters
5. The resulting string is the complete JWT

![A JSON object base64url encoded into a segment repeated for each part and joined with dots into a final JWT](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000735544-178981060.png)

---

## 6. Architecture & Components

A few pieces cooperate to produce and later parse a JWT's structure.

- A base64url encoder and decoder built into the JWT library
- The header segment describing the algorithm and token type
- The payload segment carrying the actual claims
- The signature segment proving the first two segments were not altered

| Segment | Content |
|---|---|
| Header | A small JSON object describing the algorithm and token type |
| Payload | A JSON object carrying the claims about the subject |
| Signature | A cryptographic value proving the header and payload are unaltered |

---

## 7. Setup & Configuration

No special configuration is needed beyond the same JWT library dependency covered in the previous topic.

**xml**

```xml
<dependency> <groupId>io.jsonwebtoken</groupId> <artifactId>jjwt-api</artifactId> <version>0.12.6</version>
</dependency>
```

The library handles the base64url encoding and segment joining automatically so application code rarely touches this layer directly.

---

## 8. Basic Implementation

Splitting a token manually shows the three part structure directly.

**java**

```java
String[] parts = token.split("\\.");
String headerJson = new String(Base64.getUrlDecoder().decode(parts[0]));
String payloadJson = new String(Base64.getUrlDecoder().decode(parts[1]));
System.out.println(headerJson);
System.out.println(payloadJson);
```

This decodes the header and payload without verifying the signature which is why signature verification must always happen separately before trusting the claims.

---

## 9. Advanced Concepts

Understanding why base64url differs from standard base64 avoids a common source of confusion.

### 9.1 Why Base64url Instead Of Base64

Standard base64 uses plus and slash characters that carry special meaning inside a URL. Base64url replaces them with characters safe for URLs and HTTP headers.

### 9.2 No Padding Characters

JWT segments typically omit the trailing equals sign padding standard base64 normally uses since it is unnecessary for correct decoding here.

![Standard base64 causing URL issues with plus and slash characters replaced by a URL safe base64url alphabet](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000736110-886779115.png)

---

## 10. Practical / Real-World Usage

Inspecting a received JWT during debugging relies directly on this structure.

- A developer splits the received token string on its dot characters
- The header segment is decoded to check the signing algorithm
- The payload segment is decoded to inspect the claims it carries
- The signature is left untouched until it is verified through the proper library call

![A received JWT split on dots with its header and payload segments decoded to reveal readable claims](../images/spring-boot-microservices-a-to-z-jwt-structure/1788000736710-111939886.png)

---

## 11. Error Handling & Troubleshooting

Most structural problems come from a token that was manually edited or transmitted incorrectly.

| Problem | Likely Cause | Fix |
|---|---|---|
| Decoding fails with a malformed token error | The token was truncated or a segment was accidentally modified | Ensure the complete unmodified token string is transmitted |
| A token appears to have more than three segments | An encrypted JWE token was mistaken for a signed JWT | Confirm which JWT variant the application expects |
| Decoded payload contains unexpected characters | Standard base64 decoding was used instead of base64url | Use a base64url decoder specifically for JWT segments |
| A developer assumes the payload is hidden from users | Confusing base64url encoding with actual encryption | Treat every claim in a signed JWT as fully readable by anyone |

> **Note**
> 
> Base64url encoding is not encryption. Never place a secret value directly inside a signed JWT payload expecting it to stay hidden.

---

## 12. Testing Performance & Security

### Testing

Test that a manually crafted malformed token with the wrong number of segments is rejected cleanly rather than causing an unhandled exception.

### Performance

Splitting and decoding three short segments is an extremely fast operation with negligible overhead.

### Security

Never rely on the structural encoding for confidentiality. Only signature verification and short expiry protect a JWT's integrity and usefulness window.

---

## 13. Best Practices

- Treat every JWT payload as fully readable regardless of how it is transmitted
- Use a proper JWT library for parsing rather than hand rolled string splitting in production code
- Always verify the signature before trusting any decoded claim
- Reject any token that does not have exactly three dot separated segments
- Never place secret information inside a signed only JWT payload

### Key Takeaway

1. A JWT always has exactly three dot separated segments
2. The header and payload are base64url encoded JSON and fully readable
3. Base64url differs from standard base64 to stay safe inside URLs and headers
4. Encoding is not encryption so signature verification remains essential

