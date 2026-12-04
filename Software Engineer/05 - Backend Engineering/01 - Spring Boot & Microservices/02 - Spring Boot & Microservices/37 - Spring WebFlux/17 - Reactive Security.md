# Reactive Security

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-security

*Reactive security secures a WebFlux application through a non blocking filter chain and a SecurityContext carried through Reactor Context instead of a thread local variable.*

![An incoming request passing through a reactive WebFilterChain checking authentication and authorization reactively before reaching the handler](../images/spring-boot-microservices-a-to-z-reactive-security/1788503639496-8433287.png)

---

## 1. What is Reactive Security?

Reactive security is Spring Security's support for securing WebFlux applications using non blocking authentication and authorization.

It replaces the traditional servlet filter chain with a SecurityWebFilterChain built from reactive WebFilter components.

The authenticated SecurityContext travels through Reactor's Context instead of a thread local variable since reactive execution can switch threads mid pipeline.

> 💡 **Definition**
> 
> Reactive security is Spring Security's WebFlux specific model built around a SecurityWebFilterChain and ReactiveAuthenticationManager. Authentication and authorization decisions are expressed as Mono based operations rather than blocking calls. The resulting SecurityContext is carried through Reactor's Context so it remains correctly accessible throughout an asynchronous request.

---

## 2. Why Reactive Security Matters

Traditional Spring Security relies on a thread local SecurityContextHolder which silently breaks the moment reactive execution moves work to a different thread.

Reactive security was built specifically to solve this problem so authentication state stays correct throughout an entire WebFlux request.

### What Reactive Security Provides

- Correct security context propagation across a multi threaded reactive execution
- A non blocking filter chain that fits naturally into a WebFlux application
- Method level security annotations that work reactively on Mono and Flux returning methods
- The same underlying Spring Security concepts developers already know from servlet applications

---

## 3. Analogy: The Nightclub Wristband

A bouncer checks identification at the door once. A wristband lets a guest roam freely inside without rechecking at every room.

> 💡 **Analogy**
> 
> A nightclub does not check identification again every time a guest walks between rooms. A bouncer verifies identity once at the door and a wristband proves that verification everywhere inside. Reactive security's SecurityContext works the same way. It is established once at the entry filter and carried correctly through every step of the request afterward.

![A nightclub bouncer checking identification at the door and giving a wristband that lets a guest roam freely inside without rechecking](../images/spring-boot-microservices-a-to-z-reactive-security/1788503640425-649573027.png)

---

## 4. Core Concepts

The core technical shift in reactive security is how the authenticated context is carried through a request.

### 4.1 Thread Local In Servlet Security

Traditional servlet based Spring Security stores the SecurityContext in a thread local variable which becomes unsafe once execution can hop threads.

### 4.2 Reactor Context In WebFlux Security

Reactive security instead stores the SecurityContext in Reactor's Context which travels safely through the entire reactive operator chain regardless of thread.

![A security context carrier split between thread local in servlet security being unsafe across threads and Reactor context in WebFlux security being safe across the whole reactive chain](../images/spring-boot-microservices-a-to-z-reactive-security/1788503641142-448730450.png)

---

## 5. How It Works

A request passes through the SecurityWebFilterChain before ever reaching application code.

1. A request hits the SecurityWebFilterChain
2. ReactiveAuthenticationManager is called to authenticate the request
3. On success the SecurityContext is populated into Reactor Context for the rest of the pipeline
4. The authorized handler is invoked or an appropriate 401 or 403 response is returned instead

![A request hitting the security filter chain calling ReactiveAuthenticationManager populating the SecurityContext on success and either invoking the authorized handler or returning a rejection](../images/spring-boot-microservices-a-to-z-reactive-security/1788503641857-836021186.png)

---

## 6. Architecture & Components

Reactive security mirrors traditional Spring Security's concepts with reactive equivalents throughout.

- SecurityWebFilterChain as the reactive equivalent of the servlet filter chain
- ReactiveAuthenticationManager for non blocking authentication decisions
- ReactiveUserDetailsService for loading user details without blocking
- ReactiveSecurityContextHolder for accessing the current SecurityContext from Reactor Context

| Servlet Security | Reactive Security |
|---|---|
| SecurityFilterChain | SecurityWebFilterChain |
| AuthenticationManager | ReactiveAuthenticationManager |
| SecurityContextHolder | ReactiveSecurityContextHolder |

---

## 7. Setup & Configuration

A SecurityWebFilterChain bean configures reactive security declaratively.

**java**

```java
@Bean
public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
    return http
        .authorizeExchange(exchanges -> exchanges
            .pathMatchers("/auth/login").permitAll()
            .anyExchange().authenticated())
        .oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults()))
        .build();
}
```

This configuration permits the login endpoint publicly while requiring a valid JWT for every other request.

---

## 8. Basic Implementation

PreAuthorize works reactively on a method returning Mono exactly as it would on a blocking method.

**java**

```java
@PreAuthorize("hasRole('ADMIN')")
public Mono<Void> forceCancelOrder(Long orderId) {
    return orderRepository.findById(orderId)
        .flatMap(order -> orderRepository.save(order.cancel()))
        .then();
}
```

The current authenticated user can be retrieved reactively through ReactiveSecurityContextHolder.

**java**

```java
public Mono<String> getCurrentUsername() {
    return ReactiveSecurityContextHolder.getContext()
        .map(context -> context.getAuthentication().getName());
}
```

---

## 9. Advanced Concepts

Method level security expressions evaluate reactively without blocking the surrounding pipeline.

### 9.1 Reactive Method Security

PreAuthorize expressions are evaluated as part of the reactive chain letting the method itself remain fully non blocking end to end.

### 9.2 Custom ReactiveAuthenticationManager

A custom ReactiveAuthenticationManager can implement authentication logic against a non blocking user store or an external identity provider called through WebClient.

![Method level security with PreAuthorize evaluated reactively through a SpEL expression either allowing the method to run or signaling an access denied exception](../images/spring-boot-microservices-a-to-z-reactive-security/1788503642630-150778354.png)

---

## 10. Practical / Real-World Usage

A JWT protected order endpoint shows reactive security enforcing authorization based on token claims.

- A get order request arrives carrying a bearer JWT
- A reactive JWT filter validates the token
- Roles are extracted from the token's claims
- The request either returns the order data or a 403 forbidden response based on the authorization decision

![A get order request with a JWT validated by a reactive JWT filter extracting roles and either returning order data or a 403 forbidden response](../images/spring-boot-microservices-a-to-z-reactive-security/1788503643307-988566047.png)

---

## 11. Error Handling & Troubleshooting

Reactive security bugs often come from accidentally mixing blocking security code into a WebFlux application.

| Problem | Likely Cause | Fix |
|---|---|---|
| Authenticated user information is unexpectedly missing | Traditional SecurityContextHolder was used instead of the reactive equivalent | Use ReactiveSecurityContextHolder to access authentication in reactive code |
| A protected endpoint allows unauthenticated access | The SecurityWebFilterChain path matcher misconfigured which paths require authentication | Review authorizeExchange rules to ensure the endpoint is correctly protected |
| PreAuthorize appears to have no effect | Reactive method security was not enabled for the application | Enable EnableReactiveMethodSecurity on a configuration class |
| A custom authentication call blocks the event loop | The custom ReactiveAuthenticationManager makes a blocking call internally | Replace any blocking call inside authentication logic with a non blocking equivalent |

> **Note**
> 
> Both Spring MVC's SecurityFilterChain and WebFlux's SecurityWebFilterChain configurations must never coexist in the same application. Mixing servlet and reactive security configuration together causes confusing conflicts.

---

## 12. Testing Performance & Security

### Testing

Use WebTestClient with mutateWith(mockUser()) or mutateWith(mockJwt()) to test secured reactive endpoints without a full authentication flow.

### Performance

Reactive security adds negligible overhead beyond the authentication decision itself since it participates fully in the non blocking pipeline.

### Security

Ensure a custom ReactiveAuthenticationManager validates credentials with the same rigor as a traditional blocking implementation would.

---

## 13. Best Practices

- Use ReactiveSecurityContextHolder rather than the traditional thread local SecurityContextHolder
- Never mix servlet based and reactive security configuration in the same application
- Enable EnableReactiveMethodSecurity when using PreAuthorize on reactive methods
- Keep every custom authentication and authorization component fully non blocking
- Test secured endpoints with WebTestClient's security testing support rather than a full login flow

### Key Takeaway

1. Reactive security secures WebFlux applications through a non blocking filter chain
2. The SecurityContext is carried through Reactor Context instead of a thread local variable
3. Method level security works reactively through PreAuthorize on Mono and Flux returning methods
4. Servlet and reactive security configurations must never be mixed in one application

