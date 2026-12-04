# Secure Headers

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-secure-headers

*Secure headers add browser enforced rules on top of csrf and cors defenses since a response header can tell the browser to block whole classes of attack.*

![Csrf protection covered defending state changing requests while secure headers add browser enforced rules on top of that defense since a response header can tell the browser to block whole classes of attack](../images/spring-boot-microservices-a-to-z-secure-headers/1788415701919-463878956.png)

---

## 1. What are Secure Headers?

A content security policy header restricts where scripts may load from.

A frame options header stops the site from being embedded in a hidden frame.

A strict transport security header forces every future visit over https.

> 💡 **Definition**
> 
> Secure headers are response headers where a content security policy header restricts where scripts may load from a frame options header stops the site from being embedded in a hidden frame and a strict transport security header forces every future visit over https.

---

## 2. Why Secure Headers Matter

Leaving default framework headers unreviewed and unchanged misses protections the framework never enabled out of the box.

Explicitly reviewing and setting each security header instead closes gaps that default configuration never covered in the first place.

### What Explicit Header Configuration Provides

- Coverage for browser enforced protections beyond framework defaults
- A defense that costs nothing at runtime beyond setting a header
- Clearer results on external security scans and audits
- Protection against script injection framing and downgrade attacks

---

## 3. Analogy: A Building With Posted Rules

Picture a building with posted rules rather than just a locked front door where a sign saying no outside vendors allowed inside stops a whole category of risk and the lock alone never covered that specific situation on its own.

> 💡 **Analogy**
> 
> A building with posted rules rather than just a locked front door has a sign saying no outside vendors allowed inside stop a whole category of risk. The lock alone never covered that specific situation on its own no matter how strong it was. Secure headers give a website that same posted rule layered on top of the basic lock.

![A building with posted rules rather than just a locked front door where a sign saying no outside vendors allowed inside stops a whole category of risk and the lock alone never covered that specific situation on its own](../images/spring-boot-microservices-a-to-z-secure-headers/1788415702592-772758380.png)

---

## 4. Core Concepts

A few core ideas define exactly how secure headers behave.

### 4.1 Content Security Policy

A content security policy header restricts where scripts may load from.

### 4.2 Frame Options

A frame options header stops the site from being embedded in a hidden frame.

### 4.3 Strict Transport Security

A strict transport security header forces every future visit over https.

![Core secure header ideas including a content security policy header restricts where scripts may load from a frame options header stops the site from being embedded in a hidden frame and a strict transport security header forces every future visit over https](../images/spring-boot-microservices-a-to-z-secure-headers/1788415703196-514991902.png)

---

## 5. How It Works

Headers attached to every response tell the browser what to enforce before it even renders the page content.

1. A server attaches a set of security headers to every outgoing response
2. The browser reads those headers before rendering or executing anything
3. The browser enforces each rule for the rest of that page lifetime
4. An attempt to violate a header rule is blocked locally in the browser

![Server attaching a set of security headers to every outgoing response the browser reading those headers before rendering or executing anything the browser enforcing each rule for the rest of that page lifetime and an attempt to violate a header rule being blocked locally in the browser](../images/spring-boot-microservices-a-to-z-secure-headers/1788415703850-852180554.png)

---

## 6. Architecture & Components

Secure headers are typically applied once through a shared filter rather than repeated per endpoint.

- A shared response filter that attaches headers to every request
- A content security policy tuned to the sites actual script sources
- Frame and content type options set to safe restrictive defaults
- A strict transport security policy with an appropriate max age

| Header Configuration Choice | Tradeoff |
|---|---|
| Leaving default framework headers unreviewed and unchanged | Misses protections the framework never enabled out of the box |
| Explicitly reviewing and setting each security header instead | Closes gaps that default configuration never covered in the first place |

---

## 7. Setup & Configuration

Setting core security headers needs only a small headers block inside the Spring Security configuration.

**java**

```java
http.headers(headers -> headers
    .contentSecurityPolicy(csp -> csp.policyDirectives("default-src 'self'"))
    .frameOptions(frame -> frame.deny())
);
```

This exact configuration restricts scripts to the sites own origin and blocks the page from being embedded in any frame.

---

## 8. Basic Implementation

Enabling strict transport security forces browsers to remember to always use https for future visits.

**java**

```java
http.headers(headers -> headers
    .httpStrictTransportSecurity(hsts -> hsts.maxAgeInSeconds(31536000))
);
```

This exact configuration tells browsers to enforce https automatically for a full year after the first visit.

---

## 9. Advanced Concepts

Choosing default framework headers versus explicit configuration changes how many gaps remain uncovered.

### 9.1 Default Framework Headers

Leaving default framework headers unreviewed and unchanged misses protections the framework never enabled out of the box.

### 9.2 Explicit Header Configuration

Explicitly reviewing and setting each security header instead closes gaps that default configuration never covered in the first place.

![Leaving default framework headers unreviewed and unchanged missing protections the framework never enabled out of the box compared to explicitly reviewing and setting each security header instead which closes gaps that default configuration never covered in the first place](../images/spring-boot-microservices-a-to-z-secure-headers/1788415704473-885591833.png)

---

## 10. Practical / Real-World Usage

Responding to a security scan finding shows exactly how a single header addition closes a specific reported gap.

- A security scan flags a missing content security policy on a public page
- The team adds a strict policy restricting scripts to their own domain
- A follow up scan now shows that specific finding fully resolved
- The fix required no code changes beyond the header configuration

![Security scan flagging a missing content security policy on a public page the team adding a strict policy restricting scripts to their own domain and a follow up scan now showing that specific finding fully resolved](../images/spring-boot-microservices-a-to-z-secure-headers/1788415705056-229254128.png)

---

## 11. Error Handling & Troubleshooting

Most secure header issues trace back to a policy that is too strict for legitimate resources or a header left at an insecure default.

| Problem | Likely Cause | Fix |
|---|---|---|
| Legitimate scripts are blocked after enabling a content security policy | The policy does not list a source the page needs | Add the needed source to the content security policy directive |
| A security scan still flags a missing header | The header was configured for one route but not applied globally | Apply security headers through a shared filter covering every route |
| Strict transport security causes issues during local development | The policy applies even to local non https testing environments | Scope strict transport security enforcement to production only |
| Frame options block a legitimate internal embedding use case | The frame policy is set to deny for a page that needs limited embedding | Use a same origin frame policy instead of a full deny where needed |

> **Note**
> 
> Secure headers only protect users when they are applied consistently across every route rather than a handful of pages.

---

## 12. Testing Performance & Security

### Testing

Verify every response carries the expected security headers using an automated scan in the build pipeline.

### Performance

Security headers add a small fixed size to every response with no measurable processing cost.

### Security

Review header policies periodically since a policy tuned for an old page layout can quietly become too permissive or too strict.

---

## 13. Best Practices

- Apply security headers through one shared filter for every route
- Tune the content security policy to the sites real script sources
- Enable strict transport security with an appropriate max age
- Automate header checks as part of the build pipeline
- Review header policies periodically as the application evolves

### Key Takeaway

1. Secure headers add browser enforced protection beyond csrf and cors
2. Explicit configuration closes gaps that framework defaults miss
3. Headers applied consistently protect every route not just a few
4. The next topic covers secret management concepts across services

