# JWT Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-jwt-documentation

*JWT documentation goes beyond declaring a bearer scheme by explaining exactly what claims a token carries and how long it stays valid.*

![A bearer scheme with JWT format showing a sample authorization header documented claims and expiry behavior producing a client built without guessing](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501605009-107109251.png)

---

## 1. What is JWT Documentation?

JWT documentation describes the structure of a JSON Web Token an API expects including its claims and expiration behavior.

It builds on a basic bearer security scheme by adding a description of what fields the token carries.

This extra detail matters because a bearer scheme alone only says a token is required not what is inside it.

> 💡 **Definition**
> 
> JWT documentation is a security scheme description enriched with details about a token's expected claims and expiration policy. It typically extends an HTTP bearer scheme with bearerFormat set to JWT and a description explaining the meaningful claims. This lets a consuming team understand not just that a token is required but what that token should contain.

---

## 2. Why JWT Documentation Matters

A bare bearer scheme tells a caller a token is required but says nothing about what claims to expect or how to interpret them.

Consuming teams that need to read a role or subject claim out of the token have to guess or dig through source code without proper documentation.

### What JWT Documentation Clarifies

- Which claims the token carries and what each one means
- How long a token stays valid before it must be refreshed
- Whether roles or scopes are embedded directly in the token
- How to obtain a token in the first place through the login or token endpoint

---

## 3. Analogy: The Passport

A passport's photo page shows identity. Visa stamps show granted access with an expiry date printed clearly for a border agent to verify at a glance.

> 💡 **Analogy**
> 
> A border agent does not need to interrogate every traveler at length. A passport's photo page proves identity while visa stamps show exactly what access was granted and until when. A JWT plays the same role for an API request. Its claims prove identity and access while its expiry tells a server exactly how long to trust it.

![A passport photo page proving identity with visa stamps showing granted access and an expiry date a border agent verifies at a glance](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501606186-246755828.png)

---

## 4. Core Concepts

A well documented JWT explains the meaning of its most important claims.

### 4.1 Subject And Roles Claims

The subject claim typically identifies the authenticated user while a roles or scope claim documents what access that user's token grants.

### 4.2 Expiration Claim

The expiration claim documents exactly how long a token remains valid so a client knows when it must refresh or re authenticate.

![JWT documentation parts covering a subject claim a roles or scope claim and an expiration claim all producing a known token shape for the client](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501607071-499157948.png)

---

## 5. How It Works

JWT documentation is layered on top of a standard bearer scheme through its description and format fields.

1. A security scheme is declared with bearerFormat set to JWT
2. A description field lists the meaningful claims the token carries
3. An example token is optionally provided for reference in the documentation
4. Swagger UI renders this guidance in the authorize dialog letting a developer paste a real token confidently

![A bearer format set to JWT with a description listing expected claims and an example token rendered in the authorize dialog with guidance](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501607987-416445037.png)

---

## 6. Architecture & Components

JWT documentation combines a standard security scheme with extra descriptive detail.

- The HTTP bearer scheme type with bearerFormat set to JWT
- A description field explaining the token's structure and key claims
- Documentation of how a client obtains a token in the first place such as a login endpoint
- Guidance on token expiry and how the refresh flow works if one exists

| Claim | Typical Meaning |
|---|---|
| sub | Identifies the authenticated subject such as a user id |
| roles or scope | Lists the permissions granted to this token |
| exp | Unix timestamp after which the token is no longer valid |

---

## 7. Setup & Configuration

A JWT aware bearer scheme is declared with a description explaining the claims a consumer should expect.

**java**

```java
@Bean
public OpenAPI orderServiceOpenApi() {
    return new OpenAPI()
        .components(new Components().addSecuritySchemes("bearerAuth",
            new SecurityScheme()
                .type(SecurityScheme.Type.HTTP)
                .scheme("bearer")
                .bearerFormat("JWT")
                .description("JWT with sub roles and exp claims. Obtain a token from POST /auth/login. Tokens expire after 30 minutes.")))
        .addSecurityItem(new SecurityRequirement().addList("bearerAuth"));
}
```

This description alone gives a consuming team most of what they need before writing any authentication code.

---

## 8. Basic Implementation

The login endpoint returning the JWT should itself be clearly documented as the token's source.

**java**

```java
@Operation(summary = "Authenticate and receive a JWT", description = "Returns a bearer token valid for 30 minutes carrying sub and roles claims")
@PostMapping("/auth/login")
public TokenResponse login(@RequestBody LoginRequest request) {
    return authService.authenticate(request);
}
```

Documenting the login endpoint and the security scheme together gives a consumer the complete picture from obtaining a token to using it.

---

## 9. Advanced Concepts

APIs using short lived access tokens alongside refresh tokens need both documented clearly.

### 9.1 Access And Refresh Token Pairs

Documenting a short lived access token alongside a longer lived refresh token tells a client exactly which one to use for API calls and which one to use for renewal.

### 9.2 Example Tokens For Reference

A safely constructed example token with placeholder values helps a developer understand the expected structure without exposing a real credential.

![A token refresh flow documenting a short lived access token and a longer lived refresh token so a client knows when and how to renew](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501608835-566562357.png)

---

## 10. Practical / Real-World Usage

A mobile team implementing login shows JWT documentation preventing a common session handling bug.

- The mobile team reads the documented claims and thirty minute expiry
- They implement a refresh call scheduled well before the token expires
- Users experience a seamless session with no unexpected forced logouts
- No trial and error was needed to discover the correct expiry handling behavior

![A mobile team reading documented claims and expiry implementing refresh before expiry resulting in a seamless session without forced logouts](../images/spring-boot-microservices-a-to-z-jwt-documentation/1788501609666-459502882.png)

---

## 11. Error Handling & Troubleshooting

Most JWT documentation problems trace back to a description that never mentions expiry or claim meaning.

| Problem | Likely Cause | Fix |
|---|---|---|
| Clients repeatedly hit unexpected token expiry errors | Documentation never states the actual token expiry duration | Add the exact expiry duration to the security scheme description |
| Consumers cannot find how to obtain a token | The login endpoint is not clearly linked from the security scheme description | Reference the exact login endpoint path in the scheme description |
| A client reads the wrong claim for role checks | Claim names in documentation do not match the real token structure | Correct the documented claim names to match actual token output |
| Refresh flow is implemented incorrectly by a consuming team | No documentation distinguishes access tokens from refresh tokens | Document both token types and their distinct purposes clearly |

> **Note**
> 
> A JWT's claims are only documentation until they are enforced by real validation logic on the server. Keep the documented claims synchronized with what the token validator checks.

---

## 12. Testing Performance & Security

### Testing

Verify the documented expiry duration matches the real token generation configuration through an automated check.

### Performance

JWT documentation adds no runtime cost since it is purely descriptive text within the generated document.

### Security

Never include a real working token as an example value even for demonstration purposes since it could be misused if copied.

---

## 13. Best Practices

- State the exact token expiry duration in the security scheme description
- Document meaningful claims such as subject and roles clearly
- Link directly to the endpoint that issues a token from the security scheme description
- Distinguish access tokens from refresh tokens when both exist
- Never use a real functioning token as a documentation example

### Key Takeaway

1. JWT documentation extends a bearer scheme with details about claims and expiry
2. A clear description tells consumers what a token contains and where to obtain one
3. Access and refresh token pairs need to be documented as distinct concepts
4. Documented claims must stay synchronized with the real server side validation logic

