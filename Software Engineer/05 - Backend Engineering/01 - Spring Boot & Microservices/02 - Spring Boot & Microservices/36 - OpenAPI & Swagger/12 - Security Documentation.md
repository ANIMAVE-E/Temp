# Security Documentation

*Spring Boot & Microservices › OpenAPI & Swagger*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-36-openapi-swagger/spring-boot-microservices-a-to-z-security-documentation

*Security documentation tells a caller exactly how to authenticate against a protected endpoint before they ever attempt a real request.*

![A secured endpoint referencing a declared security scheme showing a lock icon in the UI with an authorize flow available](../images/spring-boot-microservices-a-to-z-security-documentation/1788501496087-981273665.png)

---

## 1. What is Security Documentation?

Security documentation describes what authentication mechanism a protected endpoint requires such as a bearer token or an API key.

It is declared once as a named security scheme and referenced by every endpoint that requires it.

Swagger UI shows a lock icon on protected endpoints and provides an authorize dialog for entering credentials.

> 💡 **Definition**
> 
> Security documentation describes the authentication mechanisms an API requires and which endpoints need them. A security scheme is declared once specifying its type such as HTTP bearer or API key. Endpoints reference that scheme by name letting generated documentation show exactly which calls require authentication and how to provide it.

---

## 2. Why Security Documentation Matters

A caller who does not know an endpoint requires authentication wastes time debugging confusing unauthorized responses.

Clear security documentation tells them upfront exactly what credential format to provide before making a single call.

### What Clear Security Documentation Prevents

- Confusing unauthorized errors from callers who did not know authentication was required
- Guessing at the correct header name or token format for authentication
- Accidentally exposing sensitive endpoints that should have been marked protected
- Repeated support questions about how to authenticate against the API

---

## 3. Analogy: The Secure Building Entrance

A secure building has a badge reader at the entrance with a sign explaining what is required. A visitor knows what to bring beforehand.

> 💡 **Analogy**
> 
> A secure office building does not let visitors discover the badge requirement only after being turned away at the door. A clear sign at the entrance explains exactly what credential is needed letting a visitor prepare beforehand. Security documentation gives an API the same courtesy. A caller knows exactly what credential to bring before attempting a protected call.

![A secure building with a badge reader and a sign explaining the badge requirement letting a visitor know what to bring beforehand](../images/spring-boot-microservices-a-to-z-security-documentation/1788501498142-32689837.png)

---

## 4. Core Concepts

OpenAPI supports several distinct security scheme types depending on how an API authenticates.

### 4.1 Bearer And API Key Schemes

An HTTP bearer scheme documents a JWT style Authorization header while an API key scheme documents a custom header or query parameter carrying a key.

### 4.2 OAuth2 Schemes

An OAuth2 scheme documents the specific flows an API supports such as client credentials or authorization code along with their token endpoints.

![A security scheme type split between HTTP bearer with JWT format API key in header and OAuth2 with defined flows all leading to a token entered in the authorize dialog](../images/spring-boot-microservices-a-to-z-security-documentation/1788501499163-938357474.png)

---

## 5. How It Works

A security scheme is declared once and then referenced by name across many endpoints.

1. A SecurityScheme is defined once on the OpenAPI bean and given a name
2. Endpoints requiring authentication reference that scheme by name
3. Swagger UI renders a lock icon on every endpoint referencing that scheme
4. A user clicks authorize once and the entered credential applies to every subsequent request

![A SecurityScheme defined on the OpenAPI bean given a name referenced by endpoints showing a lock icon with authorize applying to every subsequent request](../images/spring-boot-microservices-a-to-z-security-documentation/1788501501086-970561504.png)

---

## 6. Architecture & Components

Security documentation ties together a scheme definition and per endpoint references to it.

- The SecurityScheme definition specifying type format and location
- A SecurityRequirement reference on each protected endpoint naming which scheme applies
- The global security list applying a default scheme across the whole API when appropriate
- Swagger UI's authorize dialog collecting and applying the credential

| Scheme Type | Typical Use |
|---|---|
| http bearer | JWT based authentication in an Authorization header |
| apiKey | A static key sent in a header or query parameter |
| oauth2 | Delegated authentication through an authorization server |

---

## 7. Setup & Configuration

A bearer scheme is declared once and applied globally through the OpenAPI bean.

**java**

```java
@Bean
public OpenAPI orderServiceOpenApi() {
    return new OpenAPI()
        .components(new Components().addSecuritySchemes("bearerAuth",
            new SecurityScheme()
                .type(SecurityScheme.Type.HTTP)
                .scheme("bearer")
                .bearerFormat("JWT")))
        .addSecurityItem(new SecurityRequirement().addList("bearerAuth"));
}
```

This single bean makes every endpoint show as requiring a bearer token unless explicitly excluded.

---

## 8. Basic Implementation

A specific endpoint can override the global default when it needs a different or no authentication requirement.

**java**

```java
@SecurityRequirement(name = "bearerAuth")
@GetMapping("/{id}")
public OrderResponse getOrder(@PathVariable Long id) {
    return orderService.findById(id);
}
```

A public health check endpoint can be documented with no security requirement at all even under a global default.

**java**

```java
@SecurityRequirements
@GetMapping("/health")
public String health() {
    return "OK";
}
```

---

## 9. Advanced Concepts

Mixing public and protected endpoints in one API needs a clear documented boundary between the two.

### 9.1 Mixed Public And Protected APIs

Most real services mix truly public endpoints with protected ones and documentation should make that boundary visually obvious.

### 9.2 Multiple Security Schemes

An API supporting both API key and OAuth2 authentication can declare both schemes and let each endpoint reference whichever applies.

![An API with public endpoints showing no lock icon and protected endpoints showing a lock icon creating a clear boundary between the two](../images/spring-boot-microservices-a-to-z-security-documentation/1788501503027-745447363.png)

---

## 10. Practical / Real-World Usage

An integrating developer shows security documentation eliminating a common source of early integration friction.

- A developer opens the get order endpoint and sees a lock icon
- They read the documented bearer token format required
- They implement the correct Authorization header immediately in their client
- No trial and error against the live API is needed to get authentication working

![An integrating developer seeing a lock icon reading the required bearer token format and implementing correct authentication immediately with no trial and error](../images/spring-boot-microservices-a-to-z-security-documentation/1788501504119-601910575.png)

---

## 11. Error Handling & Troubleshooting

Security documentation problems usually mean a scheme reference is missing or misconfigured somewhere.

| Problem | Likely Cause | Fix |
|---|---|---|
| A protected endpoint shows no lock icon | The endpoint is missing a SecurityRequirement reference | Add the appropriate SecurityRequirement to the endpoint |
| A public endpoint incorrectly shows as requiring authentication | The global default applies with no explicit exclusion for that endpoint | Add an empty SecurityRequirements override on the truly public endpoints |
| Authorize dialog does not accept the token format expected | The declared bearerFormat does not match the real token type | Correct the bearerFormat to match the actual token standard in use |
| Multiple schemes confuse which one applies to an endpoint | The endpoint references an ambiguous or incorrect scheme name | Reference the exact correct scheme name for that specific endpoint |

> **Note**
> 
> A security scheme in documentation is descriptive only. It does not enforce authentication by itself. Real enforcement still happens through Spring Security configuration separately.

---

## 12. Testing Performance & Security

### Testing

Verify every endpoint requiring real authentication also shows a lock icon in the generated document as a documentation consistency check.

### Performance

Security scheme documentation adds negligible size to the generated document and no runtime overhead.

### Security

Keep documented security schemes synchronized with real Spring Security configuration since a mismatch misleads consumers about actual protection.

---

## 13. Best Practices

- Declare security schemes once and reference them by name rather than repeating definitions
- Keep documented security requirements synchronized with the real Spring Security configuration
- Explicitly document the truly public endpoints as requiring no authentication
- Use accurate bearerFormat and scheme values matching the real token standard
- Review security documentation whenever authentication requirements change

### Key Takeaway

1. Security documentation declares authentication schemes once and references them per endpoint
2. Swagger UI shows a lock icon and an authorize flow for endpoints requiring authentication
3. Documentation is descriptive only and must stay synchronized with real security configuration
4. Clear security documentation removes a major source of early integration friction

