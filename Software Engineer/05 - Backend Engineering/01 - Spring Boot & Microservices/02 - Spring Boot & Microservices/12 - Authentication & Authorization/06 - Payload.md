# Payload

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-payload

*The payload is the second JWT segment carrying the actual claims that describe who the token represents and what it allows.*

![A JWT payload made up of registered claims public claims and private custom claims](../images/spring-boot-microservices-a-to-z-payload/1788000870436-280988724.png)

---

## 1. What is the Payload?

The payload is a JSON object holding a set of key value pairs called claims.

It becomes the second base64url encoded segment of the final JWT string.

Claims fall into three broad categories called registered public and private claims.

Unlike the header the payload is where the actual business relevant identity data lives.

> 💡 **Definition**
> 
> The payload is the second JWT segment containing the actual claims describing the subject issuer expiration and any application specific data the token carries.

---

## 2. Why the Payload Matters

The payload is what makes a JWT useful since it is where identity and authorization relevant data lives.

A well designed payload lets downstream services make decisions without ever calling back to the issuing service.

### What The Payload Provides

- A standard place to carry identity information like the subject
- Expiration and issuance timestamps that control the token's validity window
- Room for application specific custom claims such as roles or a tenant id
- Everything a downstream service needs without an extra round trip

---

## 3. Analogy: The Letter Inside The Envelope

Think of the payload like the actual letter sealed inside an envelope while the header is more like the outside handling label.

> 💡 **Analogy**
> 
> The envelope's outside label tells a handler how to route it but the letter inside is what the recipient cares about. The JWT payload plays that letter role carrying the real message about who this token represents and what it grants.

![A sealed envelope containing a letter with the actual written message inside](../images/spring-boot-microservices-a-to-z-payload/1788000870978-130282168.png)

---

## 4. Core Concepts

Three categories of claims describe everything a payload typically contains.

### 4.1 Registered Claims

Registered claims like iss sub exp and iat are standardized names with well defined meanings recognized broadly across JWT tooling.

### 4.2 Public Claims

Public claims are names an organization defines and publishes so different systems can agree on their meaning without collision.

### 4.3 Private Custom Claims

Private claims are application specific names such as roles or tenantId meaningful only within a particular system.

![Payload claim categories including issuer subject expiration and a custom roles claim](../images/spring-boot-microservices-a-to-z-payload/1788000871562-374714878.png)

---

## 5. How It Works

Building a payload follows a short well defined sequence when a token is issued.

1. The server assembles a claims map for this specific token
2. Registered claims such as sub exp and iat are added first
3. Any needed custom claims such as roles are added next
4. The full claims map is serialized into JSON
5. That JSON is base64url encoded to form the second segment

![A server building a claims map adding registered and custom claims then serializing and encoding it into the second segment](../images/spring-boot-microservices-a-to-z-payload/1788000872114-502357840.png)

---

## 6. Architecture & Components

A handful of standard claim names cover most of what a payload needs.

- iss identifying who issued the token
- sub identifying the subject the token represents
- exp and iat controlling the token's validity window
- Custom claims like roles or tenantId specific to the application

| Claim | Category | Meaning |
|---|---|---|
| iss | Registered | Who issued the token |
| sub | Registered | Who or what the token represents |
| exp | Registered | When the token stops being valid |
| roles | Private custom | Application specific authority information |

---

## 7. Setup & Configuration

No special configuration is needed beyond the JWT library earlier in this module.

**java**

```java
String token = Jwts.builder().subject("alice").issuer("auth-service").expiration(Date.from(Instant.now().plus(Duration.ofMinutes(15)))).signWith(secretKey).compact();
```

The library's fluent builder methods map directly onto the standard registered claim names.

---

## 8. Basic Implementation

Adding a custom claim is just as simple as setting a registered one.

**java**

```java
String token = Jwts.builder().subject("alice").claim("roles", List.of("ADMIN", "USER")).claim("tenantId", "acme-corp").expiration(Date.from(Instant.now().plus(Duration.ofMinutes(15)))).signWith(secretKey).compact();
```

roles and tenantId here are private custom claims specific to this application's own authorization model.

---

## 9. Advanced Concepts

Keeping the payload lean matters more as a token gets sent on every single request.

### 9.1 Payload Size Discipline

A bloated payload with many claims adds real bandwidth overhead since the token travels on every request. Keep only what downstream services need.

### 9.2 Avoiding Sensitive Data

Because the payload is only encoded not encrypted it should never carry a password a secret key or any data that must stay confidential.

![A bloated payload sent on every request contrasted with a lean payload keeping the token small](../images/spring-boot-microservices-a-to-z-payload/1788000872677-596401606.png)

---

## 10. Practical / Real-World Usage

An API gateway commonly reads payload claims directly to make routing decisions.

- A successful login sets sub roles and tenantId as claims
- The issued JWT is presented on later requests to an API gateway
- The gateway reads those claims directly without a database lookup
- The request is routed and authorized using exactly that claim data

![A login setting claims into a JWT that an API gateway later reads to route a request with the right context](../images/spring-boot-microservices-a-to-z-payload/1788000873244-246080297.png)

---

## 11. Error Handling & Troubleshooting

Most payload related problems come from missing claims or an oversized token.

| Problem | Likely Cause | Fix |
|---|---|---|
| A downstream service cannot find an expected claim | The claim was never added when the token was issued | Ensure every consumer's required claims are set at issuance time |
| Tokens grow unexpectedly large | Too much data was added into the payload as custom claims | Move large or rarely needed data out of the token entirely |
| Sensitive data appears readable inside a decoded token | Confidential information was mistakenly placed in the payload | Remove sensitive data and rely on a server side lookup instead |
| A claim's value type does not match what a consumer expects | Inconsistent claim typing between the issuer and consumer | Standardize claim types and document them clearly across services |

> **Note**
> 
> Remember the payload is readable by anyone who has the token. Never place a password an API secret or other confidential data inside it.

---

## 12. Testing Performance & Security

### Testing

Test that every consuming service correctly reads the claims it depends on and handles a missing optional claim gracefully.

### Performance

A smaller payload means a smaller token which reduces bandwidth on every single request that carries it.

### Security

Treat every payload claim as visible to anyone holding the token and never include information that must remain private.

---

## 13. Best Practices

- Include only the claims downstream services need
- Use registered claim names for their standard purpose rather than repurposing them
- Prefix or namespace custom claims to avoid collisions across services
- Never place sensitive or secret data inside the payload
- Keep the payload lean since it travels on every single request

### Key Takeaway

1. The payload carries the actual claims describing the token's subject and validity
2. Registered public and private claims each serve a different purpose
3. The payload is readable by anyone so it must never hold secret data
4. A lean payload keeps token size and bandwidth overhead under control

