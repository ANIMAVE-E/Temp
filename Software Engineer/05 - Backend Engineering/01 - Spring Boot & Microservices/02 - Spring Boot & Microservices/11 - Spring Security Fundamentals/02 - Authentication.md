# Authentication

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-authentication

*Authentication is the specific process of verifying that a caller is who they claim to be.*

![Raw credentials passed to an AuthenticationManager verified by a provider and stored as an authenticated result in the SecurityContext](../images/spring-boot-microservices-a-to-z-authentication/1787983470759-271100110.png)

---

## 1. What is Authentication?

Authentication is the specific process of verifying that a caller is who they claim to be.

Spring Security represents the result of that process as an Authentication object holding a principal credentials and a set of granted authorities.

An AuthenticationManager receives raw credentials and returns a fully populated Authentication object once identity is confirmed.

Only after authentication succeeds does Spring Security move on to deciding what that now known caller is allowed to do.

> 💡 **Definition**
> 
> Authentication is the process that confirms a caller's claimed identity and produces an Authentication object representing that verified identity.

---

## 2. Why Authentication Matters

Every authorization decision downstream assumes the caller's identity has already been verified correctly.

A mistake at the authentication stage undermines every single security decision built on top of it.

### What Authentication Establishes

- Confirmation that a caller is who they claim to be
- A principal object representing that verified identity for the rest of the request
- The set of granted authorities that authorization checks will later rely on
- A clear boundary between identity verification and access decisions

---

## 3. Analogy: Verifying A Passport At Immigration

Think of authentication like an immigration officer checking a passport to confirm exactly who a traveler is.

> 💡 **Analogy**
> 
> The immigration officer's only job is confirming the passport is genuine and belongs to the person holding it. Deciding what that traveler can bring through customs is an entirely separate step handled later by someone else. Authentication plays that exact same narrow identity confirming role.

![An immigration officer verifying a traveler's passport is genuine and confirming their identity](../images/spring-boot-microservices-a-to-z-authentication/1787983472077-117567824.png)

---

## 4. Core Concepts

A small set of specific pieces make up everything Spring Security's authentication process touches.

### 4.1 The Authentication Interface

The Authentication interface holds a principal credentials and a collection of granted authorities representing one verified caller.

### 4.2 AuthenticationManager

AuthenticationManager exposes one method authenticate that accepts unverified credentials and returns a fully authenticated result.

### 4.3 Authenticated Versus Unauthenticated

An Authentication object's authenticated flag distinguishes a request still awaiting verification from one already confirmed.

### 4.4 Storing The Result

Once authentication succeeds the resulting Authentication object is stored in the SecurityContext for the rest of the request.

| Authentication Field | Holds |
|---|---|
| principal | The identity being authenticated such as a username |
| credentials | The secret used to prove that identity such as a password |
| authorities | The granted authorities assigned once verification succeeds |

![An Authentication object's principal credentials and authorities fields all together representing one verified caller](../images/spring-boot-microservices-a-to-z-authentication/1787983473623-322052960.png)

---

## 5. How It Works

Every authentication attempt follows the exact same short sequence regardless of which specific mechanism triggered it.

That consistent sequence is what lets form login JWT and OAuth2 all share the same underlying machinery.

1. Raw credentials arrive as an unauthenticated Authentication object
2. AuthenticationManager passes them to a matching AuthenticationProvider
3. That provider verifies the credentials against a trusted source of truth
4. A fully populated authenticated Authentication object is returned and stored

![An unauthenticated request passed to the manager verified by a provider then returned and stored in the security context](../images/spring-boot-microservices-a-to-z-authentication/1787983474525-717236159.png)

---

## 6. Architecture & Components

The authentication process leans on a small consistent set of interfaces regardless of which mechanism is in play.

Everything downstream in an application ultimately reads from the same SecurityContext this process fills in.

- The Authentication interface representing both unverified and verified callers
- AuthenticationManager coordinating the overall verification attempt
- One or more AuthenticationProvider implementations doing the actual verification
- The SecurityContext holding the final authenticated result for the request

---

## 7. Setup & Configuration

No extra dependency is required beyond the spring-boot-starter-security.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

AuthenticationManager and a default provider are autoconfigured automatically once that starter is present.

---

## 8. Basic Implementation

Manually authenticating a set of credentials through AuthenticationManager.

**java**

```java
Authentication request = new UsernamePasswordAuthenticationToken(username, password);
Authentication result = authenticationManager.authenticate(request);
SecurityContextHolder.getContext().setAuthentication(result);
```

Reading the currently authenticated caller from the SecurityContext afterward.

**java**

```java
Authentication current = SecurityContextHolder.getContext().getAuthentication();
String username = current.getName();
```

---

## 9. Advanced Concepts

A single application often needs to support more than one way of proving identity at the same time.

AuthenticationManager handles that by trying every registered provider until one applies.

### 9.1 Multiple Authentication Providers

AuthenticationManager can consult several AuthenticationProvider implementations trying each until one successfully verifies the credentials.

![An AuthenticationManager trying a first unsupported provider then a second provider that supports and verifies the credentials](../images/spring-boot-microservices-a-to-z-authentication/1787983475375-717913547.png)

### 9.2 Authentication Failure Handling

A failed verification attempt throws an AuthenticationException rather than returning an unauthenticated result.

---

## 10. Practical / Real-World Usage

Authentication underpins every single login flow regardless of which specific mechanism a project chooses.

- Form login authenticating a username and password against a UserDetailsService
- JWT filters authenticating a bearer token on every incoming request
- OAuth2 flows authenticating a caller through an external identity provider

![A login request authenticated through form login checked against a UserDetailsService producing an authenticated session](../images/spring-boot-microservices-a-to-z-authentication/1787983476093-594879221.png)

---

## 11. Error Handling & Troubleshooting

Most authentication problems come from a mismatch somewhere between what was supplied and what the trusted source expected.

| Problem | Likely Cause | Fix |
|---|---|---|
| An authenticate call throws BadCredentialsException | The supplied password did not match the stored credentials | Return a generic login failure without revealing which field was wrong |
| The SecurityContext appears empty after a successful authenticate call | The resulting Authentication was never stored in the context | Explicitly set the result on SecurityContextHolder after authenticate succeeds |
| Authentication succeeds but authorities are empty | The AuthenticationProvider never populated granted authorities on the result | Verify the provider assigns authorities before returning |
| An authenticate call never returns a result | No AuthenticationProvider supports the given Authentication type | Register a provider that supports that authentication type |

> **Note**
> 
> Never log raw credentials anywhere including error messages and stack traces. A logged password is a security incident waiting to happen.

---

## 12. Testing Performance & Security

### Testing

Test that both correct and incorrect credentials produce the expected authenticated or failed outcome.

### Performance

Password verification is intentionally slow through algorithms like BCrypt and that cost is expected rather than a bug.

### Security

Never log raw credentials anywhere including error messages and stack traces.

---

## 13. Best Practices

- Keep authentication failure messages generic rather than revealing which field was wrong
- Never log raw passwords or tokens anywhere in the application
- Store the authenticated result in the SecurityContext immediately after success
- Register every AuthenticationProvider a project needs explicitly
- Treat authentication and authorization as two distinct steps

### Key Takeaway

1. Authentication verifies a caller's claimed identity before anything else happens
2. AuthenticationManager delegates the actual check to one or more providers
3. A successful result becomes an authenticated Authentication object in the SecurityContext
4. Authorization only begins once authentication has already succeeded

