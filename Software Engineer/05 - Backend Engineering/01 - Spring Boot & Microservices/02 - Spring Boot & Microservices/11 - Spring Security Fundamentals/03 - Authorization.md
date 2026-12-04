# Authorization

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-authorization

*Authorization is the process of deciding what an already authenticated caller is allowed to do.*

![An authenticated request checked against granted authorities producing either access granted or access denied](../images/spring-boot-microservices-a-to-z-authorization/1787983568611-293248309.png)

---

## 1. What is Authorization?

Authorization is the process of deciding what an already authenticated caller is allowed to do.

It relies entirely on the granted authorities already attached to that caller's Authentication object.

Spring Security can apply authorization both at the request level and directly on individual methods.

It only ever runs after authentication has already confirmed who is making the request.

> 💡 **Definition**
> 
> Authorization is the process that decides what an already authenticated caller is allowed to access based on their granted authorities.

---

## 2. Why Authorization Matters

Confirming someone's identity says nothing on its own about what they should be allowed to touch.

Authorization is the specific layer that turns a verified identity into an actual access decision.

### What Authorization Decides

- Whether a specific caller may access a specific endpoint or resource
- Which granted authorities a decision checks against
- Whether a decision applies at the whole request level or down at one method
- What response a caller receives when access is correctly denied

---

## 3. Analogy: A Customs Officer Deciding What You Can Bring Through

Think of authorization like a customs officer deciding exactly what an already identity verified traveler may bring through the border.

> 💡 **Analogy**
> 
> The passport check already confirmed exactly who this traveler is. The customs officer's separate job is deciding what that specific traveler is allowed to carry through based on their own particular circumstances. Authorization plays that exact same separate downstream role.

![A customs officer checking what an already identity verified traveler is carrying and deciding what passes through](../images/spring-boot-microservices-a-to-z-authorization/1787983570037-590322358.png)

---

## 4. Core Concepts

Authorization in Spring Security applies at two distinct levels that often work together.

### 4.1 Request Level Authorization

Request level authorization decides access based on the URL pattern and HTTP method of an incoming request.

### 4.2 Method Level Authorization

Method level authorization applies access decisions directly on individual service or controller methods.

### 4.3 Granted Authorities As The Basis

Every authorization decision ultimately checks the granted authorities already present on the caller's Authentication object.

### 4.4 AuthorizationManager

AuthorizationManager is the modern interface Spring Security uses to evaluate whether a specific access attempt should be granted.

| Authorization Level | Applies To |
|---|---|
| Request level | An entire URL pattern and HTTP method combination |
| Method level | One specific service or controller method |

![Request level and method level authorization both feeding into an overall access scope](../images/spring-boot-microservices-a-to-z-authorization/1787983570878-146808144.png)

---

## 5. How It Works

Every authorization check follows the exact same short evaluation regardless of whether it applies at the request or method level.

That evaluation always starts from the granted authorities authentication already established.

1. An already authenticated request reaches an authorization check
2. That check reads the granted authorities already present on the Authentication object
3. It evaluates those authorities against the rule configured for the requested resource
4. It grants access or denies it with an appropriate response

![An already authenticated request reaching an authorization check reading authorities evaluating rules and reaching a grant or deny outcome](../images/spring-boot-microservices-a-to-z-authorization/1787983571556-461806270.png)

---

## 6. Architecture & Components

Authorization builds entirely on top of the authentication result already established earlier in the request.

Its own configuration lives separately at both the request and method levels.

- The already authenticated Authentication object supplying granted authorities
- The AuthorizationManager evaluating each individual access attempt
- Request level rules configured through the SecurityFilterChain
- Method level rules configured through annotations covered later in this module

---

## 7. Setup & Configuration

No extra dependency is required beyond the spring-boot-starter-security earlier in this module.

**java**

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/admin/**").hasRole("ADMIN").requestMatchers("/public/**").permitAll().anyRequest().authenticated()); return http.build();
}
```

Rules are evaluated in the order they are declared so the first matching pattern wins.

---

## 8. Basic Implementation

Request level authorization rules configured on a SecurityFilterChain.

**java**

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/admin/**").hasRole("ADMIN").requestMatchers("/public/**").permitAll().anyRequest().authenticated()); return http.build();
}
```

A method level authorization rule using an annotation covered in more depth later in this module.

**java**

```java
@PreAuthorize("hasRole('ADMIN')")
public void deleteProduct(Long productId) { productRepository.deleteById(productId);
}
```

---

## 9. Advanced Concepts

Real applications frequently combine a broad request level rule with a narrower method level check for extra precision.

Denied access is also handled through its own dedicated path separate from a failed authentication attempt.

### 9.1 Combining Request And Method Level Rules

A project often layers a broad request level rule with a narrower method level rule for extra precision on specific operations.

![A broad request level rule and a narrow method level rule both contributing to one layered authorization outcome](../images/spring-boot-microservices-a-to-z-authorization/1787983572255-220257452.png)

### 9.2 Access Denied Handling

A denied authorization attempt is handled separately from a failed authentication attempt through its own dedicated exception and handler.

---

## 10. Practical / Real-World Usage

Authorization rules appear across nearly every layer of a typical Spring Security protected application.

- Admin only endpoints restricted through a simple request level role check
- Fine grained per method checks protecting individual sensitive operations
- Public endpoints explicitly excluded from any authorization requirement

![An admin caller reaching an admin endpoint passing a hasRole ADMIN check and being granted access](../images/spring-boot-microservices-a-to-z-authorization/1787983572986-576040490.png)

---

## 11. Error Handling & Troubleshooting

Most authorization problems trace back to a mismatch between a caller's actual authorities and what a rule expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| An authenticated caller still receives 403 forbidden | The caller's granted authorities do not match the configured rule | Verify the caller holds the specific authority the rule requires |
| A public endpoint unexpectedly requires authorization | permitAll was never configured for that specific pattern | Add an explicit permitAll rule for the intended public paths |
| A method level annotation appears to have no effect | Method security was never enabled in the application configuration | Enable method security explicitly through the appropriate configuration |
| Request level and method level rules conflict | Two layered rules disagree about who should have access | Align both rules deliberately rather than leaving them inconsistent |

> **Note**
> 
> The order authorizeHttpRequests rules are declared in matters directly. The first matching pattern wins so a broad rule declared too early can silently override a more specific one.

---

## 12. Testing Performance & Security

### Testing

Test each protected endpoint with both an authorized and an unauthorized caller.

### Performance

Authorization checks are lightweight comparisons against already loaded granted authorities.

### Security

Default to denying access and explicitly permit only what is meant to be public.

---

## 13. Best Practices

- Default to denying access and explicitly permit only intended public paths
- Order request level rules from most specific to most general
- Layer method level checks on top of broad request level rules where precision matters
- Test both authorized and unauthorized cases for every protected endpoint
- Keep authorization rules readable and centrally reviewable

### Key Takeaway

1. Authorization decides what an already authenticated caller may access
2. It checks the granted authorities already established during authentication
3. It applies at both the request level and the individual method level
4. Deny by default remains the safest starting posture for any application

