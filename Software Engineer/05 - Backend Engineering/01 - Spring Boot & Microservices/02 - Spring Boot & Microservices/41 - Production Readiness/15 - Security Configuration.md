# Security Configuration

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-security-configuration

*Security configuration defines exactly who can reach which part of a Spring Boot application and under what conditions.*

![A request arriving and being checked for allowed access before being processed](../images/spring-boot-microservices-a-to-z-security-configuration/1788694582262-839743363.png)

---

## 1. What is Security Configuration?

Spring Security controls authentication and authorization through a chain of filters wired together into a SecurityFilterChain bean.

Production security configuration usually covers authentication method CORS rules and which endpoints require which roles.

Modern Spring Boot APIs commonly configure Spring Security as an OAuth2 resource server validating JWT tokens issued elsewhere.

This topic connects to the production configuration covered earlier in this module since actuator endpoints in particular need deliberate protection.

It also sets up the secrets handling covered later in this module since credentials used here must be stored safely.

> 💡 **Definition**
> 
> Security configuration is the SecurityFilterChain based setup that defines authentication and authorization rules for every request a Spring Boot application receives.

---

## 2. Why Security Configuration Matters

An application with no deliberate security configuration is either wide open or relies on defaults that rarely fit production needs.

Getting this wrong can expose internal endpoints or sensitive actuator data to anyone on the internet.

### What Security Configuration Provides

- A clear declaration of which endpoints require authentication
- Role based access control for sensitive operations
- Protection for actuator endpoints from public access
- A single reviewable place defining the entire access model

---

## 3. Analogy: A Building's Badge Access System

Think of security configuration like a building where every door requires a badge tuned to a specific access level.

> 💡 **Analogy**
> 
> A modern office building does not leave every door unlocked for anyone to walk through. The lobby stays open to visitors while a badge is required for general office floors and an even higher clearance badge is required for the server room. Security staff review and update this access model regularly as roles change. A Spring Boot SecurityFilterChain enforces that exact same layered access model across every endpoint in an application.

![A visitor at the lobby being checked for a sufficient badge level before a door unlocks](../images/spring-boot-microservices-a-to-z-security-configuration/1788694582864-145173211.png)

---

## 4. Core Concepts

A handful of building blocks make up a typical Spring Security configuration.

### 4.1 SecurityFilterChain

This bean defines the ordered rules for which requests require authentication and which roles can access which paths.

### 4.2 OAuth2 Resource Server

This mode validates an incoming JWT against a trusted issuer rather than managing sessions or passwords directly.

### 4.3 CORS Configuration

This controls which external origins a browser is allowed to call the API from.

### 4.4 CSRF

Cross site request forgery protection is typically disabled for stateless token based APIs since it targets a cookie based session model.

---

## 5. How It Works

Every incoming request passes through the configured filter chain before it ever reaches a controller.

1. A request arrives carrying an Authorization header with a bearer token
2. The resource server filter validates the token signature and expiration against the trusted issuer
3. Spring Security extracts the granted authorities from the validated token
4. The filter chain checks those authorities against the access rule configured for the requested path
5. The request either proceeds to the controller or is rejected with a 401 or 403 response

---

## 6. Architecture & Components

Several pieces cooperate to enforce a complete security model.

- The SecurityFilterChain bean declaring path level access rules
- A JWT decoder validating tokens against a trusted issuer
- A CORS configuration source controlling allowed origins
- Actuator specific rules restricting sensitive endpoints separately from business endpoints

| Endpoint Type | Typical Rule | Reasoning |
|---|---|---|
| Public health endpoint | Permitted without authentication | Platform probes need unauthenticated access |
| Business API endpoint | Requires a valid authenticated token | Protects customer and order data |
| Sensitive actuator endpoint | Requires an admin role | Prevents exposing internal operational detail |

---

## 7. Setup & Configuration

A resource server setup typically points at the trusted issuer that signs incoming tokens.

**yaml**

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://auth.example.com
management:
  endpoints:
    web:
      exposure:
        include: health,info
```

---

## 8. Basic Implementation

A SecurityFilterChain bean declares the actual access rules for the application.

**java**

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/actuator/health").permitAll()
                .requestMatchers("/actuator/**").hasRole("ADMIN")
                .anyRequest().authenticated())
            .oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults()));
        return http.build();
    }
}
```

Every request now flows through this exact rule set before reaching a single controller method.

---

## 9. Advanced Concepts

Two refinements matter once security needs to hold up across a real production microservices system.

### 9.1 Method Level Security

@PreAuthorize on individual service methods adds a finer grained layer of authorization beyond the broad path based rules in the filter chain.

### 9.2 Separate Actuator Security

Sensitive management endpoints often warrant their own dedicated SecurityFilterChain bean bound to a separate management port entirely.

---

## 10. Practical / Real-World Usage

An order service protects customer data while keeping health checks open for its platform.

- Kubernetes readiness and liveness probes reach the health endpoints without any token
- A customer calling the order API must present a valid bearer token
- An internal admin tool calling the actuator threaddump endpoint must present an admin scoped token
- Every rejected request returns a clear 401 or 403 rather than a confusing generic error

---

## 11. Error Handling & Troubleshooting

Security misconfiguration tends to either lock out legitimate traffic or expose something that should have stayed hidden.

| Problem | Likely Cause | Fix |
|---|---|---|
| Platform health checks fail with 401 | The health path was not permitted without authentication | Add an explicit permitAll rule for the health endpoint |
| Actuator data is reachable publicly | A broad permitAll rule accidentally covers actuator paths | Scope actuator access to an admin role or a separate management port |
| A valid token still gets rejected | The issuer uri or signing key configuration does not match the token issuer | Verify the issuer uri matches exactly what issued the token |

> **Note**
> 
> Always test the exact rule ordering in a SecurityFilterChain. A broad permitAll rule declared too early can silently override a narrower rule meant to protect a sensitive path.

---

## 12. Testing Performance & Security

### Testing

Use MockMvc with a mock JWT to assert that protected endpoints reject unauthenticated requests and accept properly scoped ones.

### Performance

JWT validation adds a small consistent cost per request so cache the decoder's signing key material rather than fetching it repeatedly.

### Security

Review the full access rule list regularly since a forgotten broad rule is one of the most common ways sensitive data gets exposed.

---

## 13. Best Practices

- Default to requiring authentication and explicitly permit only what truly needs to be public
- Protect actuator endpoints separately from regular business endpoints
- Keep CORS rules as narrow as the real set of trusted origins
- Review the SecurityFilterChain rule order carefully since ordering determines precedence
- Combine path level rules with method level @PreAuthorize for sensitive operations

### Key Takeaway

1. Security configuration defines who can reach which endpoint under which conditions
2. SecurityFilterChain declares the ordered access rules for the entire application
3. OAuth2 resource server support validates JWTs against a trusted issuer
4. Actuator endpoints deserve their own deliberate protection separate from business endpoints

