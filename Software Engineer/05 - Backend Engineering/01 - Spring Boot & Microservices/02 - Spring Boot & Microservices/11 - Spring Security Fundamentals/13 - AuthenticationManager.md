# AuthenticationManager

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-authenticationmanager

*AuthenticationManager is the central interface that accepts an unauthenticated credential and returns a fully authenticated result or throws an exception.*

![An authentication filter handing an unauthenticated token to AuthenticationManager and receiving back an authenticated token](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999591317-471238427.png)

---

## 1. What is AuthenticationManager?

AuthenticationManager is a single method interface with one method called authenticate that takes an Authentication object and returns a fully populated authenticated Authentication object.

It does not itself validate credentials. Instead it coordinates one or more AuthenticationProvider implementations that do the actual validation work.

ProviderManager is the default implementation Spring Security provides out of the box and it is the one nearly every application ends up using.

A failed authentication attempt causes the manager to throw an AuthenticationException rather than returning a result.

> 💡 **Definition**
> 
> AuthenticationManager is the interface with a single authenticate method that turns an unauthenticated credential into a fully authenticated result by delegating to one or more AuthenticationProvider implementations.

---

## 2. Why AuthenticationManager Matters

Filters that read credentials from a request never need to know how those credentials get validated.

AuthenticationManager provides one stable contract that decouples where credentials come from from how they get checked.

### What AuthenticationManager Provides

- One consistent entry point every authentication filter calls into
- A place to plug in several different credential validation strategies
- A clean separation between reading credentials and validating them
- Automatic selection of whichever provider supports a given credential type

---

## 3. Analogy: A Call Center Dispatcher

Think of AuthenticationManager like a call center dispatcher who never answers a question personally but always routes the caller to the right specialist.

> 💡 **Analogy**
> 
> A caller reaches the dispatcher first. The dispatcher does not know billing details or technical fixes. It simply routes the call to whichever specialist handles that kind of question. AuthenticationManager plays that exact dispatcher role routing a credential to whichever AuthenticationProvider knows how to validate it.

![A caller reaching a dispatcher who routes the call to either a billing specialist or a technical specialist](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999591903-68909132.png)

---

## 4. Core Concepts

A small number of ideas explain how AuthenticationManager does its coordinating job.

### 4.1 The authenticate Method

authenticate takes an unauthenticated Authentication object and either returns a fully populated authenticated one or throws an AuthenticationException.

### 4.2 ProviderManager

ProviderManager is the default AuthenticationManager implementation that holds an ordered list of AuthenticationProvider instances.

### 4.3 Provider Selection

Each provider declares which Authentication subtype it supports and ProviderManager only asks providers that support the given type.

### 4.4 Parent AuthenticationManager

A ProviderManager can delegate to a parent AuthenticationManager when none of its own providers support the credential.

![ProviderManager delegating an authentication request across a DaoAuthenticationProvider and a JwtAuthenticationProvider](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999592472-340623646.png)

---

## 5. How It Works

ProviderManager walks its list of providers in order looking for one that supports the given credential type.

1. authenticate is called with an unauthenticated Authentication object
2. ProviderManager checks each provider in order for support of that Authentication type
3. A supporting provider attempts to validate the credential
4. A successful attempt returns a fully populated authenticated Authentication
5. A failed attempt or no supporting provider results in an AuthenticationException

![ProviderManager trying each provider in turn until one supports the token and either returns success or throws an exception](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999593206-809891526.png)

---

## 6. Architecture & Components

AuthenticationManager sits between the filters that read credentials and the providers that validate them.

- AuthenticationManager the interface every filter calls into
- ProviderManager the default implementation coordinating multiple providers
- One or more AuthenticationProvider implementations doing the real validation
- An optional parent AuthenticationManager for further delegation

| Component | Role |
|---|---|
| AuthenticationManager | Interface exposing the single authenticate method |
| ProviderManager | Default implementation delegating to a list of providers |
| AuthenticationProvider | Performs the actual credential validation logic |
| Parent AuthenticationManager | Fallback used when no local provider supports the token |

---

## 7. Setup & Configuration

Spring Boot autoconfigures a ProviderManager automatically once spring-boot-starter-security is on the classpath and a UserDetailsService bean exists.

**java**

```java
@Bean
AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception { return config.getAuthenticationManager();
}
```

Exposing AuthenticationManager as its own bean is only necessary when application code needs to call authenticate directly such as in a custom login endpoint.

---

## 8. Basic Implementation

A custom login endpoint can call AuthenticationManager directly instead of relying on the default form login filter.

**java**

```java
@RestController
public class LoginController { private final AuthenticationManager authenticationManager; LoginController(AuthenticationManager authenticationManager) { this.authenticationManager = authenticationManager; } @PostMapping("/login") ResponseEntity<String> login(@RequestBody LoginRequest request) { Authentication token = new UsernamePasswordAuthenticationToken( request.username(), request.password()); Authentication result = authenticationManager.authenticate(token); SecurityContextHolder.getContext().setAuthentication(result); return ResponseEntity.ok("Login successful"); }
}
```

An AuthenticationException thrown from authenticate should be caught and translated into a 401 response by a dedicated exception handler.

---

## 9. Advanced Concepts

Applications that support several login mechanisms often register several providers against one ProviderManager.

### 9.1 Multiple Providers

A DaoAuthenticationProvider handling username and password can coexist with a separate provider handling API keys or one time codes.

### 9.2 Parent Manager Delegation

A microservice architecture sometimes shares a common parent AuthenticationManager across several local ProviderManager instances for cross cutting credential types.

![A child ProviderManager delegating to a parent AuthenticationManager when no local provider supports the token](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999593846-35170146.png)

---

## 10. Practical / Real-World Usage

A typical form login flow shows AuthenticationManager coordinating the whole authentication step.

- UsernamePasswordAuthenticationFilter builds an unauthenticated token from the submitted form
- AuthenticationManager receives that token and delegates it to DaoAuthenticationProvider
- DaoAuthenticationProvider loads the user and checks the password
- A successful check populates the SecurityContext for the rest of the request

![A login form submission flowing through a filter into AuthenticationManager and DaoAuthenticationProvider before populating the SecurityContext](../images/spring-boot-microservices-a-to-z-authenticationmanager/1787999594485-427514871.png)

---

## 11. Error Handling & Troubleshooting

Most AuthenticationManager problems come from a missing provider or a provider that never gets registered.

| Problem | Likely Cause | Fix |
|---|---|---|
| authenticate always throws ProviderNotFoundException | No registered provider supports the given Authentication subtype | Register a provider that explicitly supports that token type |
| A custom provider never gets consulted | It was never added to the ProviderManager provider list | Register the custom provider as a bean or explicitly in configuration |
| Authentication succeeds but SecurityContext stays empty | The result from authenticate was never stored back into SecurityContextHolder | Explicitly set the authenticated result on the SecurityContext |
| A parent manager never gets consulted | No parent AuthenticationManager was configured on the ProviderManager | Wire a parent manager explicitly when delegation is required |

> **Note**
> 
> Catch AuthenticationException explicitly around a manual authenticate call so a failed login returns a clean 401 instead of an unhandled server error.

---

## 12. Testing Performance & Security

### Testing

Mock AuthenticationManager in controller tests and test each AuthenticationProvider independently with valid and invalid credentials.

### Performance

Provider selection is a simple loop over a short list so the overhead is negligible compared to the actual credential check work.

### Security

Never leak whether a username exists through different error messages between a missing user and a wrong password.

---

## 13. Best Practices

- Let Spring Boot autoconfigure ProviderManager unless a genuine custom need exists
- Register one provider per distinct credential type rather than one large provider
- Always store a successful authenticate result explicitly into SecurityContextHolder
- Return a generic failure message that never reveals whether a username exists
- Use a parent AuthenticationManager only when delegation spans multiple contexts

### Key Takeaway

1. AuthenticationManager exposes one authenticate method that validates a credential
2. ProviderManager is the default implementation delegating to a list of providers
3. Only a provider that supports the given Authentication type gets consulted
4. A failed authentication attempt always results in an AuthenticationException

