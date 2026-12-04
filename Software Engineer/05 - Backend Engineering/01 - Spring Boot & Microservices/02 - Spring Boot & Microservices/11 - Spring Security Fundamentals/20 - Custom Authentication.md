# Custom Authentication

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-custom-authentication

*Custom authentication combines a custom token class a custom filter and a custom provider to support a credential scheme Spring Security does not ship out of the box.*

![A custom filter extracting a token that a custom AuthenticationProvider validates before populating the SecurityContext](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000075343-751849761.png)

---

## 1. What is Custom Authentication?

Custom authentication is the practice of building an entire authentication mechanism from the three familiar building blocks covered earlier in this module.

It always starts with a custom Authentication implementation representing the unauthenticated and authenticated forms of the credential.

A custom filter extracts the raw credential from the request and builds that token.

A custom AuthenticationProvider then performs the real validation and returns a fully authenticated version of the token.

> 💡 **Definition**
> 
> Custom authentication is a complete hand built scheme made of a custom Authentication token a custom filter that extracts credentials and a custom AuthenticationProvider that validates them.

---

## 2. Why Custom Authentication Matters

Not every application authenticates users with a plain username and password.

API keys signed requests one time codes and partner specific handshake schemes all need their own dedicated authentication path.

### What Custom Authentication Provides

- Support for credential schemes the built in filters and providers never anticipated
- Full reuse of the existing filter chain and AuthenticationManager infrastructure
- A consistent SecurityContext outcome regardless of how validation happened
- The ability to combine several custom schemes side by side in one application

---

## 3. Analogy: A Custom Built Turnstile

Think of custom authentication like a venue building its own turnstile instead of using a generic ticket scanner.

> 💡 **Analogy**
> 
> A generic turnstile only reads a standard printed ticket. A venue running a QR code based entry system needs a turnstile built specifically to scan that code. The overall entry process still follows the same pattern of scan then verify then allow through. Custom authentication builds that same kind of purpose built entry mechanism for a credential type Spring Security never anticipated.

![A venue offering both a standard turnstile and a custom built turnstile that scans a QR code](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000075923-477639352.png)

---

## 4. Core Concepts

Three cooperating pieces make up any custom authentication scheme.

### 4.1 A Custom Authentication Token

A class extending AbstractAuthenticationToken represents both the unauthenticated request and the authenticated result.

### 4.2 A Custom Filter

A OncePerRequestFilter subclass reads the raw credential from the request and constructs the unauthenticated token.

### 4.3 A Custom Provider

An AuthenticationProvider implementation performs the actual validation and returns the authenticated version of the token.

![A custom authentication token class connected to a custom provider and a custom filter](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000076684-69267353.png)

---

## 5. How It Works

All three pieces cooperate through the same AuthenticationManager infrastructure earlier in this module.

1. The custom filter extracts the raw credential from the incoming request
2. It builds an unauthenticated instance of the custom Authentication token
3. AuthenticationManager delegates that token to the custom provider whose supports check matches
4. The custom provider validates the credential and returns an authenticated token or throws an exception
5. The filter stores a successful result in SecurityContextHolder and continues the chain

![A request extracting a credential building a token delegating to a custom provider and either storing the result or being rejected](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000077452-98064476.png)

---

## 6. Architecture & Components

Custom authentication reuses nearly every piece.

- AbstractAuthenticationToken as the base for the custom token class
- OncePerRequestFilter as the base for the custom filter
- AuthenticationProvider for the actual validation logic
- The existing SecurityFilterChain and AuthenticationManager infrastructure

| Piece | Role |
|---|---|
| Custom token | Represents the unauthenticated and authenticated credential |
| Custom filter | Extracts the raw credential and builds the token |
| Custom provider | Validates the token and returns an authenticated result |
| SecurityFilterChain | Registers the custom filter at the correct position |

---

## 7. Setup & Configuration

The custom filter needs to be registered explicitly into the chain since it has no built in default position.

**java**

```java
http.addFilterBefore(new SignatureAuthenticationFilter(authenticationManager), UsernamePasswordAuthenticationFilter.class);
```

Placing the custom filter before the default authentication filter ensures it runs while the request is still unauthenticated.

---

## 8. Basic Implementation

A minimal token class extends AbstractAuthenticationToken and carries the raw credential.

**java**

```java
public class SignatureAuthenticationToken extends AbstractAuthenticationToken { private final String signature; private final Object principal; public SignatureAuthenticationToken(String signature) { super(null); this.signature = signature; this.principal = null; setAuthenticated(false); } public SignatureAuthenticationToken(Object principal, String signature, Collection<? extends GrantedAuthority> authorities) { super(authorities); this.signature = signature; this.principal = principal; setAuthenticated(true); } @Override public Object getCredentials() { return signature; } @Override public Object getPrincipal() { return principal; }
}
```

The two constructors mirror the pattern used by UsernamePasswordAuthenticationToken with one unauthenticated form and one authenticated form.

---

## 9. Advanced Concepts

Several custom schemes can coexist behind the same AuthenticationManager.

### 9.1 Combining Multiple Custom Schemes

A gateway might support both a header based partner scheme and a signature based scheme with each having its own filter and provider registered together.

### 9.2 Custom Success And Failure Handlers

AuthenticationSuccessHandler and AuthenticationFailureHandler let a custom filter respond with a scheme specific format rather than the framework default.

![A header based custom scheme and a signature based custom scheme both registered with the same ProviderManager](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000078049-582286193.png)

---

## 10. Practical / Real-World Usage

A partner integration commonly authenticates incoming requests using a cryptographic signature instead of a password.

- A partner system signs each request with a shared secret
- SignatureAuthenticationFilter extracts the signature header and builds an unauthenticated token
- SignatureAuthenticationProvider recomputes the expected signature and compares it
- A matching signature results in an authenticated request scoped to that partner

![A partner system's signed request authenticated through a custom filter and a custom signature provider](../images/spring-boot-microservices-a-to-z-custom-authentication/1788000078653-991139226.png)

---

## 11. Error Handling & Troubleshooting

Most custom authentication problems come from ordering mistakes or an incomplete token implementation.

| Problem | Likely Cause | Fix |
|---|---|---|
| The custom filter never runs | It was never registered with addFilterBefore or addFilterAfter | Register the filter explicitly at the correct chain position |
| ProviderNotFoundException is thrown | No registered provider's supports check matches the custom token type | Register the custom provider and confirm its supports check |
| Authorities appear empty after successful authentication | The authenticated token constructor was called without the resolved authorities | Pass the correct authorities into the authenticated token constructor |
| The custom scheme conflicts with the default form login | Both filters attempt to process the same request path | Scope each filter or securityMatcher to its own distinct paths |

> **Note**
> 
> Always call setAuthenticated(false) in the unauthenticated constructor and setAuthenticated(true) only in the authenticated constructor to keep the token's state consistent.

---

## 12. Testing Performance & Security

### Testing

Test the custom provider directly with valid and invalid tokens and test the full filter chain with an integration test carrying a real request.

### Performance

Keep signature or token verification logic efficient since it runs on every single matching request.

### Security

Validate every custom credential fully including expiry and replay protection rather than trusting a single surface level check.

---

## 13. Best Practices

- Mirror the two constructor pattern of the built in tokens for consistency
- Keep the custom filter focused only on extraction never on validation logic
- Keep all real validation logic inside the custom provider
- Register the custom filter at an explicit well reasoned position in the chain
- Write integration tests that exercise the complete custom authentication path

### Key Takeaway

1. Custom authentication combines a custom token a custom filter and a custom provider
2. The custom filter only extracts credentials while the provider performs validation
3. AuthenticationManager still coordinates everything exactly as it does for built in schemes
4. Several custom schemes can coexist behind the same ProviderManager

