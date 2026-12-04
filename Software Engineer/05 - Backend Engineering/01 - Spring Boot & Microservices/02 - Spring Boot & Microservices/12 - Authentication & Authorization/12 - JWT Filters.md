# JWT Filters

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-jwt-filters

*A JWT filter is the servlet filter positioned early in the security filter chain that extracts and validates a bearer token on every incoming request.*

![A JWT filter extracting a bearer token validating it and populating the SecurityContext before the chain continues](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001310493-221452161.png)

---

## 1. What are JWT Filters?

A JWT filter is a custom servlet filter whose one job is reading and validating a bearer token from the Authorization header.

It typically extends OncePerRequestFilter so its logic runs exactly once per request regardless of internal forwards.

A successful validation populates SecurityContextHolder before the request continues down the rest of the chain.

A missing or invalid token simply lets the request continue unauthenticated so later filters can decide how to respond.

> 💡 **Definition**
> 
> A JWT filter is a OncePerRequestFilter subclass that reads a bearer token from the request extracts and validates it and populates the SecurityContext before the chain continues.

---

## 2. Why JWT Filters Matter

Every stateless JWT based application needs exactly one place that turns a raw token into a usable SecurityContext.

A dedicated filter keeps this logic in one focused reusable place rather than scattering token parsing across controllers.

### What A JWT Filter Provides

- One consistent place where every request's token gets validated
- A clean SecurityContext ready for the rest of the security chain to use
- Graceful handling of requests that carry no token at all
- A natural integration point with the rest of Spring Security's filter chain

---

## 3. Analogy: A Ticket Scanner At One Specific Gate

Think of a JWT filter like a ticket scanner stationed at one specific gate of a large venue with many entrances.

> 💡 **Analogy**
> 
> A scanner at one gate checks every visitor's ticket the same consistent way before letting them continue toward the venue. It does not decide what a visitor can do inside. It only confirms the ticket is genuine. A JWT filter plays that exact same narrow role validating the token before the rest of the chain decides what happens next.

![A visitor scanned at one specific gate before entering the venue](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001311059-953467818.png)

---

## 4. Core Concepts

A few structural choices define how a JWT filter is built and positioned.

### 4.1 OncePerRequestFilter

Extending this base class guarantees the filter logic executes exactly once even across internal forwards or includes.

### 4.2 Chain Positioning

A JWT filter is typically registered before UsernamePasswordAuthenticationFilter so authentication happens early in the chain.

### 4.3 Graceful Pass Through

A request with no token or an invalid one still continues down the chain unauthenticated rather than being rejected inside the filter itself.

![A JWT filter built on OncePerRequestFilter positioned before UsernamePasswordAuthenticationFilter with graceful pass through](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001311630-234936707.png)

---

## 5. How It Works

The filter runs the same short sequence on every request.

1. The filter checks whether the request carries an Authorization header
2. A missing header lets the request continue unauthenticated
3. A present header has its bearer token extracted
4. The token is validated using the checks covered in the earlier validation topic
5. A valid token results in the SecurityContext being populated before the chain continues

![A request checked for a header extracting and validating a token then either populating the SecurityContext or continuing unauthenticated](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001312230-536139876.png)

---

## 6. Architecture & Components

A JWT filter cooperates with several other pieces.

- OncePerRequestFilter as the base class guaranteeing single execution
- The JWT parsing and validation logic from earlier topics
- SecurityContextHolder receiving the populated Authentication
- The rest of the security filter chain that runs after this filter

| Piece | Role |
|---|---|
| OncePerRequestFilter | Guarantees the filter logic runs exactly once per request |
| Token extraction | Reads the bearer token from the Authorization header |
| Token validation | Confirms the token is genuine and not expired |
| SecurityContextHolder | Receives the resulting Authentication on success |

---

## 7. Setup & Configuration

A JWT filter needs to be registered explicitly into the SecurityFilterChain.

**java**

```java
http.addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
```

This registration ensures the filter runs early enough that later authorization checks can rely on an already populated SecurityContext.

---

## 8. Basic Implementation

A minimal JWT filter extracts validates and sets the context in a short doFilterInternal method.

**java**

```java
public class JwtAuthenticationFilter extends OncePerRequestFilter { @Override protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain) throws ServletException, IOException { String header = request.getHeader("Authorization"); if (header!= null && header.startsWith("Bearer ")) { String token = header.substring(7); try { Claims claims = jwtService.validate(token); Authentication auth = jwtService.buildAuthentication(claims); SecurityContextHolder.getContext().setAuthentication(auth); } catch (JwtException ignored) { // leave SecurityContext empty on an invalid token } } chain.doFilter(request, response); }
}
```

chain.doFilter is called unconditionally at the end so a missing or invalid token never blocks the request inside this filter.

---

## 9. Advanced Concepts

Real filters often add a couple of refinements beyond the minimal version.

### 9.1 Skipping Public Paths Explicitly

Overriding shouldNotFilter lets the filter skip its own logic entirely for known public paths avoiding unnecessary work.

### 9.2 Logging Without Leaking Details

A production filter typically logs a validation failure at a low level without exposing the raw token or detailed failure reason to the client.

![A public path request checked against shouldNotFilter to decide whether the filter logic runs at all](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001312793-487117027.png)

---

## 10. Practical / Real-World Usage

An orders API request shows exactly where the JWT filter sits relative to the rest of the chain.

- The JWT filter runs first and populates the SecurityContext from the bearer token
- AuthorizationFilter runs next using that now populated context to make its decision
- Only after both filters pass does the request finally reach the controller
- A missing or invalid token still reaches AuthorizationFilter which then correctly rejects it

![A JWT filter running first followed by an authorization filter before an order controller finally executes](../images/spring-boot-microservices-a-to-z-jwt-filters/1788001313360-536419807.png)

---

## 11. Error Handling & Troubleshooting

Most JWT filter problems come from ordering mistakes or a filter that rejects requests it should not.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every request fails even public endpoints | The filter rejects invalid tokens directly instead of passing through | Always call chain.doFilter regardless of token validity |
| Authenticated requests are treated as anonymous | The filter runs after UsernamePasswordAuthenticationFilter instead of before it | Register the filter with addFilterBefore at the correct position |
| The filter runs twice on one request | OncePerRequestFilter was not extended correctly | Extend OncePerRequestFilter rather than implementing Filter directly |
| Sensitive token details leak into logs | The filter logs the raw token or full exception details | Log only a generic validation failure message without sensitive data |

> **Note**
> 
> A JWT filter should never itself reject a request outright. Let downstream authorization filters make that decision based on the resulting SecurityContext.

---

## 12. Testing Performance & Security

### Testing

Test the filter directly by invoking doFilterInternal with a mock request carrying a valid token an invalid token and no token at all.

### Performance

Skipping filter logic entirely for known public paths through shouldNotFilter avoids unnecessary validation work on high traffic public endpoints.

### Security

Never let a caught exception inside the filter accidentally populate the SecurityContext with a partially built or unauthenticated Authentication.

---

## 13. Best Practices

- Extend OncePerRequestFilter rather than implementing Filter directly
- Always call chain.doFilter regardless of whether validation succeeded
- Keep the filter focused purely on extraction and validation
- Use shouldNotFilter to skip known public paths efficiently
- Log validation failures generically without leaking token contents

### Key Takeaway

1. A JWT filter extracts and validates a bearer token on every request
2. It is positioned before UsernamePasswordAuthenticationFilter in the chain
3. A missing or invalid token lets the request continue unauthenticated
4. The filter never itself rejects a request outright

