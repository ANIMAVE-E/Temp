# OAuth2 Resource Server

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-oauth2-resource-server

*An OAuth2 resource server is the role that accepts and verifies a bearer token since every Spring Boot service holding protected data plays this role.*

![Jwt between services covered the signed token format itself while an oauth2 resource server is the role that accepts and verifies that token since every spring boot service holding protected data plays this role](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327249096-79650505.png)

---

## 1. What is an OAuth2 Resource Server?

A resource server never issues tokens it only accepts them.

Incoming tokens are validated against an issuer and signing key.

Validated claims become the authentication used for authorization rules.

> 💡 **Definition**
> 
> An OAuth2 resource server is a service where a resource server never issues tokens it only accepts them incoming tokens are validated against an issuer and signing key and validated claims become the authentication used for authorization rules.

---

## 2. Why OAuth2 Resource Server Matters

Writing custom token parsing and validation logic by hand risks subtle bugs in signature or expiry checks that are hard to spot.

Using the built in resource server starter instead relies on well tested library code for every validation step.

### What The Resource Server Starter Provides

- Well tested signature and expiry validation out of the box
- A consistent security filter chain across every service
- Automatic security context population from validated claims
- Less custom code that could hide a subtle security bug

---

## 3. Analogy: A Museum Ticket Scanner

Picture a museum ticket booth scanner that checks each ticket at the door where the scanner does not sell tickets it only verifies ones already issued and a valid scan lets the visitor in without any call back to the ticket office.

> 💡 **Analogy**
> 
> A museum ticket booth scanner that checks each ticket at the door does not sell tickets it only verifies ones already issued. A valid scan lets the visitor in without any call back to the ticket office. A resource server plays that same scanner role for every incoming request.

![A museum ticket booth scanner that checks each ticket at the door where the scanner does not sell tickets it only verifies ones already issued and a valid scan lets the visitor in without any call back to the ticket office](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327249730-196831736.png)

---

## 4. Core Concepts

A few core ideas define exactly how an OAuth2 resource server behaves.

### 4.1 Accepting Not Issuing

A resource server never issues tokens it only accepts them.

### 4.2 Issuer And Key Validation

Incoming tokens are validated against an issuer and signing key.

### 4.3 Populating Authentication

Validated claims become the authentication used for authorization rules.

![Core resource server ideas including a resource server never issues tokens it only accepts them incoming tokens are validated against an issuer and signing key and validated claims become the authentication used for authorization rules](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327250313-815155144.png)

---

## 5. How It Works

A single filter intercepts every request and turns a valid bearer token into a usable authentication object.

1. A request arrives carrying a bearer token in the authorization header
2. The resource server filter extracts and parses the token
3. The filter validates issuer signature and expiry together
4. A valid token populates the security context for downstream checks

![Request arriving carrying a bearer token in the authorization header the resource server filter extracting and parsing the token the filter validating issuer signature and expiry together and a valid token populating the security context for downstream checks](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327250945-318659389.png)

---

## 6. Architecture & Components

The resource server starter wires a filter chain that runs before any application controller code.

- A bearer token filter that extracts tokens from the authorization header
- A JWT decoder that validates signature and standard claims
- An issuer check confirming the token came from the expected authority
- A security context populated for use by authorization rules downstream

| Validation Approach | Tradeoff |
|---|---|
| Writing custom token parsing and validation logic by hand | Risks subtle bugs in signature or expiry checks that are hard to spot |
| Using the built in resource server starter instead | Relies on well tested library code for every validation step |

---

## 7. Setup & Configuration

Turning a Spring Boot service into a resource server needs only the starter dependency and an issuer property.

**yaml**

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: https://auth-server/realms/platform
```

This exact configuration enables automatic bearer token validation for every incoming request to the service.

---

## 8. Basic Implementation

Requiring authentication by default while allowing a health check endpoint is a common minimal starting configuration.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers("/actuator/health").permitAll()
    .anyRequest().authenticated()
).oauth2ResourceServer(oauth2 -> oauth2.jwt());
```

This exact configuration protects every endpoint except the health check behind bearer token validation.

---

## 9. Advanced Concepts

Choosing hand written validation versus the built in starter changes how much trust rests on custom security code.

### 9.1 Hand Written Validation

Writing custom token parsing and validation logic by hand risks subtle bugs in signature or expiry checks that are hard to spot.

### 9.2 Built In Starter Validation

Using the built in resource server starter instead relies on well tested library code for every validation step.

![Writing custom token parsing and validation logic by hand risking subtle bugs in signature or expiry checks that are hard to spot compared to using the built in resource server starter instead which relies on well tested library code for every validation step](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327251612-469099995.png)

---

## 10. Practical / Real-World Usage

An expired token hitting an order service shows exactly how the resource server rejects it before any business logic runs.

- An order service receives a request with an expired bearer token
- The resource server filter rejects it before any controller code runs
- The client receives a clear 401 and refreshes its token before retrying
- No expired identity ever reaches business logic inside the service

![Order service receiving a request with an expired bearer token the resource server filter rejecting it before any controller code runs and the client receiving a clear 401 and refreshing its token before retrying](../images/spring-boot-microservices-a-to-z-oauth2-resource-server/1788327252194-662038029.png)

---

## 11. Error Handling & Troubleshooting

Most resource server issues trace back to a wrong issuer uri a clock skew problem or a missing security dependency.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every token is rejected as invalid | The issuer uri does not match the token issuer claim exactly | Verify the configured issuer uri matches the auth server exactly |
| Tokens fail validation right at the expiry boundary | Clock skew between the auth server and the resource server | Allow a small clock skew tolerance in the validation configuration |
| The resource server starter has no effect at all | The security starter dependency is missing from the build | Add the spring boot starter oauth2 resource server dependency |
| Valid tokens are accepted but roles are missing | The claim mapping does not extract roles into granted authorities | Configure a JWT authentication converter that maps role claims |

> **Note**
> 
> A resource server only protects a service when every endpoint is explicitly covered by the authorization rules configured alongside it.

---

## 12. Testing Performance & Security

### Testing

Verify a request with an expired or tampered token is rejected before it reaches controller code.

### Performance

Local token validation using a cached public key keeps resource server overhead low per request.

### Security

Keep the issuer uri and audience checks strict so a token meant for a different system cannot be reused here.

---

## 13. Best Practices

- Use the built in resource server starter rather than custom code
- Verify issuer and audience claims strictly on every token
- Allow only a small clock skew tolerance during validation
- Explicitly cover every endpoint with an authorization rule
- Test rejection behavior for expired and tampered tokens

### Key Takeaway

1. A resource server accepts and verifies tokens it never issues
2. The built in starter handles signature issuer and expiry checks
3. Explicit authorization rules must still cover every endpoint
4. The next topic covers configuring an OAuth2 client for outbound calls

