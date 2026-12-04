# Custom JWT Authentication

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-custom-jwt-authentication

*Custom JWT authentication wires a custom Authentication token together with a JWT filter so claims from the token map directly into a usable SecurityContext.*

![A JWT filter building a custom JwtAuthenticationToken from mapped claims and populating the SecurityContext](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001396502-924725915.png)

---

## 1. What is Custom JWT Authentication?

Custom JWT authentication applies the general custom authentication pattern from earlier in this course specifically to JWT tokens.

It centers on a custom Authentication implementation such as JwtAuthenticationToken that carries the resolved principal and authorities.

The JWT filter is responsible for building this token from the validated claims.

This full wiring is what turns raw JWT claims into something the rest of Spring Security's authorization layer can work with.

> 💡 **Definition**
> 
> Custom JWT authentication is the complete wiring of a custom Authentication token built from validated JWT claims and populated into the SecurityContext by a dedicated filter.

---

## 2. Why Custom JWT Authentication Matters

Off the shelf UsernamePasswordAuthenticationToken does not naturally carry JWT specific data like a tenant id or a token issued time.

A custom token type lets application code carry exactly the claims it needs all the way through to the controller layer.

### What Custom JWT Authentication Provides

- A token type shaped specifically around what a JWT payload carries
- Authorities correctly derived from a roles or scope claim
- A natural place to preserve extra claims like a tenant id for later use
- Full integration with the rest of Spring Security's authorization infrastructure

---

## 3. Analogy: An In House Printed Access Card System

Think of custom JWT authentication like a company that prints its own access cards and builds its own card readers rather than buying an off the shelf system.

> 💡 **Analogy**
> 
> A generic access card system only understands generic cards. A company that prints its own cards can encode exactly the fields it cares about such as department and clearance level and build readers that understand those exact fields. Custom JWT authentication plays that same role shaping the token type around exactly what the application's claims carry.

![A company printing its own access cards read by its own company owned card readers to unlock office doors](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001397712-76978111.png)

---

## 4. Core Concepts

A custom token class and a claim mapping step are the two central pieces.

### 4.1 JwtAuthenticationToken

This custom class extends AbstractAuthenticationToken and carries the principal derived from sub along with the resolved authorities.

### 4.2 Mapping Claims To Authorities

A roles or scope claim from the payload gets translated into a collection of GrantedAuthority instances the rest of the security infrastructure understands.

### 4.3 Preserving Extra Claims

Application specific claims like tenantId can be exposed as extra fields on the custom token for controllers to read directly.

![A JwtAuthenticationToken carrying a principal derived from sub authorities derived from roles and preserved extra claims](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001398843-732343944.png)

---

## 5. How It Works

The filter and the custom token cooperate on every incoming authenticated request.

1. The JWT filter extracts and validates the bearer token as covered previously
2. A JwtAuthenticationToken is constructed from the validated claims
3. The roles claim is mapped into a collection of GrantedAuthority instances
4. The resulting token is stored as the current Authentication
5. Controllers and method security rules downstream use this populated context directly

![A validated token building a JwtAuthenticationToken mapping claims to authorities and setting the SecurityContext](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001399696-865909512.png)

---

## 6. Architecture & Components

This topic pulls together several pieces separately earlier in the module.

- JwtAuthenticationToken the custom Authentication implementation
- The JWT filter responsible for building and setting this token
- A claim to authority mapping function
- SecurityContextHolder receiving the final populated token

| Piece | Role |
|---|---|
| JwtAuthenticationToken | Custom Authentication carrying principal and authorities from claims |
| JWT filter | Validates the token and builds the custom Authentication |
| Claim mapping | Translates a roles or scope claim into GrantedAuthority instances |
| SecurityContextHolder | Holds the resulting token for the rest of the request |

---

## 7. Setup & Configuration

The custom token type needs no special Spring configuration beyond the filter registration.

**java**

```java
http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS)).addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
```

The filter itself is where the custom token gets built so no separate bean registration is required for JwtAuthenticationToken.

---

## 8. Basic Implementation

A minimal custom token class carries a principal and authorities directly.

**java**

```java
public class JwtAuthenticationToken extends AbstractAuthenticationToken { private final String principal; private final String tenantId; public JwtAuthenticationToken(String principal, String tenantId, Collection<? extends GrantedAuthority> authorities) { super(authorities); this.principal = principal; this.tenantId = tenantId; setAuthenticated(true); } @Override public Object getCredentials() { return null; } @Override public Object getPrincipal() { return principal; } public String getTenantId() { return tenantId; }
}
```

getTenantId is an extra method beyond the base Authentication interface that application code can call once cast back to this specific type.

---

## 9. Advanced Concepts

Two common patterns exist for turning claims into a populated Authentication.

### 9.1 Filter Builds Authentication Directly

The filter itself maps claims into the token which is simpler for straightforward applications with one token format.

### 9.2 Filter Delegates To A Provider

The filter builds an unauthenticated token and hands it to AuthenticationManager which delegates to a dedicated AuthenticationProvider making the logic more testable and extensible.

![Two patterns compared: a filter building Authentication directly versus a filter delegating to an AuthenticationProvider](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001400439-455759176.png)

---

## 10. Practical / Real-World Usage

A multi tenant application shows the value of preserving extra claims on the custom token.

- A JWT carries both roles and a tenantId claim
- JwtAuthenticationToken preserves tenantId as an extra field
- An order controller reads tenantId directly from the current Authentication
- Every query is automatically scoped to the correct tenant without an extra lookup

![A JWT carrying a tenantId claim reaching an order controller through JwtAuthenticationToken to scope a query](../images/spring-boot-microservices-a-to-z-custom-jwt-authentication/1788001401192-399339415.png)

---

## 11. Error Handling & Troubleshooting

Most custom JWT authentication problems come from incomplete claim mapping.

| Problem | Likely Cause | Fix |
|---|---|---|
| A controller cannot cast the principal to the expected type | A different Authentication implementation was set somewhere in the chain | Ensure only the custom filter sets the Authentication for JWT requests |
| Authorities appear empty despite a populated roles claim | The claim mapping logic never ran or used the wrong claim name | Verify the exact claim name and mapping logic match the token's payload |
| Extra claims like tenantId are unavailable in controllers | The custom token never preserved that claim as a field | Add the needed claim as an explicit field on the custom token |
| Method security rules referencing principal fail unexpectedly | The principal type differs from what the SpEL expression assumes | Align the custom token's principal type with what expressions expect |

> **Note**
> 
> Keep the custom token's shape stable and well documented since controllers method security rules and tests all depend on its exact fields.

---

## 12. Testing Performance & Security

### Testing

Test claim to authority mapping directly with a range of representative role and scope values including an empty or missing claim.

### Performance

Building a custom token and mapping a handful of claims adds negligible overhead compared to the signature verification already performed.

### Security

Never trust a claim blindly for something security sensitive like tenantId without confirming it against a server side source when the consequences of tampering would be severe.

---

## 13. Best Practices

- Keep the custom token's shape focused on what the application needs
- Delegate to a dedicated AuthenticationProvider once mapping logic grows complex
- Document every extra field the custom token exposes beyond the base interface
- Test claim mapping thoroughly including missing or malformed claim values
- Keep the filter and the custom token's responsibilities cleanly separated

### Key Takeaway

1. Custom JWT authentication wires a custom token together with the JWT filter
2. Claims are mapped into GrantedAuthority instances for the rest of the security layer
3. Extra claims can be preserved on the custom token for controllers to use directly
4. A dedicated AuthenticationProvider adds testability once mapping logic grows

