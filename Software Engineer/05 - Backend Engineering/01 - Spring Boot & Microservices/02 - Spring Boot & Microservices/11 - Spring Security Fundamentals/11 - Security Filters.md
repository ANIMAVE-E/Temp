# Security Filters

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-security-filters

*Security filters are the individual servlet Filter classes that each handle one specific job inside the overall security filter chain.*

![A request moving through a context filter an authentication filter an exception filter and an authorization filter](../images/spring-boot-microservices-a-to-z-security-filters/1787999424701-243290446.png)

---

## 1. What are Security Filters?

A security filter is one narrow single purpose servlet Filter that Spring Security places at a specific position inside the chain.

Rather than one large filter doing everything Spring Security splits the work across many small filters each with one clear job.

Common examples include a filter that establishes the security context a filter that authenticates a login form and a filter that makes the final authorization decision.

Every filter implements the standard javax or jakarta Filter interface and decides whether to call the next filter in the chain.

> 💡 **Definition**
> 
> A security filter is one small single purpose servlet Filter registered at a specific position in the security filter chain such as establishing context authenticating a caller or making the final access decision.

---

## 2. Why Security Filters Matter

Splitting security logic into small focused filters keeps each piece of logic easy to understand test and replace.

A team can swap out one filter such as the authentication filter without touching how authorization or exception handling works.

### What Individual Filters Provide

- A single clear responsibility per filter rather than one large tangled class
- The ability to add remove or reorder one specific concern independently
- Reusable building blocks shared across many different chain configurations
- A predictable place to insert custom logic such as a JWT check

---

## 3. Analogy: A Building Lobby With Specialized Staff

Think of security filters like a lobby staffed by several specialists rather than one person doing every job.

> 💡 **Analogy**
> 
> A front desk greeter checks who you are. A badge checker verifies your credentials. A floor guard confirms you are allowed on that specific floor. Each staff member has exactly one job and a visitor moves through all of them in order. Security filters split a request through that same kind of specialized handoff.

![A guest moving through a front desk greeter a badge checker and a floor guard before reaching a meeting room](../images/spring-boot-microservices-a-to-z-security-filters/1787999425459-853260494.png)

---

## 4. Core Concepts

A small set of well known filters cover most of what the default security configuration needs.

### 4.1 SecurityContextHolderFilter

This filter loads any existing security context at the start of the chain and clears it once the request finishes.

### 4.2 UsernamePasswordAuthenticationFilter

This filter intercepts a form login submission and hands the username and password to AuthenticationManager.

### 4.3 BasicAuthenticationFilter

This filter reads credentials from an Authorization header using the HTTP Basic scheme.

### 4.4 ExceptionTranslationFilter

This filter catches AuthenticationException and AccessDeniedException thrown further down the chain and converts them into the appropriate HTTP response.

### 4.5 AuthorizationFilter

This filter runs last among the security filters and makes the final decision on whether the request may proceed.

![A request moving through a context filter an authentication filter an authorization filter and an exception filter](../images/spring-boot-microservices-a-to-z-security-filters/1787999426092-938059697.png)

---

## 5. How It Works

Each filter runs in a fixed order and only calls the next filter once its own job is satisfied.

1. SecurityContextHolderFilter establishes or clears the security context for the request
2. A credential presenting filter checks whether the request carries a username and password or a token
3. AuthenticationManager verifies those credentials and populates an Authentication object
4. AuthorizationFilter evaluates the configured access rules against the authenticated caller
5. ExceptionTranslationFilter converts any authentication or access denial into the correct HTTP status

![A request establishing context checking credentials authenticating and reaching an authorization decision that allows or rejects it](../images/spring-boot-microservices-a-to-z-security-filters/1787999426777-575963583.png)

---

## 6. Architecture & Components

Every filter cooperates through the same shared SecurityContext and the same AuthenticationManager.

- SecurityContextHolderFilter for establishing and clearing context
- Credential presenting filters such as UsernamePasswordAuthenticationFilter and BasicAuthenticationFilter
- ExceptionTranslationFilter for converting thrown security exceptions into responses
- AuthorizationFilter for the final access decision

| Filter | Job |
|---|---|
| SecurityContextHolderFilter | Loads and clears the SecurityContext for the request |
| UsernamePasswordAuthenticationFilter | Handles form login credential submission |
| BasicAuthenticationFilter | Handles HTTP Basic authentication headers |
| ExceptionTranslationFilter | Converts security exceptions into HTTP responses |
| AuthorizationFilter | Makes the final allow or deny decision |

---

## 7. Setup & Configuration

The default filters are added automatically whenever a feature like httpBasic or formLogin is enabled on HttpSecurity.

**java**

```java
http.formLogin(Customizer.withDefaults()).httpBasic(Customizer.withDefaults());
```

Enabling either of these features quietly adds the matching filter into the chain at the correct position.

---

## 8. Basic Implementation

A custom filter can be inserted at an explicit position relative to a well known filter.

**java**

```java
public class RequestLoggingFilter extends OncePerRequestFilter { @Override protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain) throws ServletException, IOException { log.info("Incoming request {}", req.getRequestURI()); chain.doFilter(req, res); }
}
```

**java**

```java
http.addFilterBefore(new RequestLoggingFilter(), UsernamePasswordAuthenticationFilter.class);
```

OncePerRequestFilter guarantees the custom logic runs exactly once per request even across an internal forward.

---

## 9. Advanced Concepts

Custom filters often replace or sit alongside the built in credential filters for schemes like JWT.

### 9.1 Replacing The Default Authentication Filter

A JWT based application typically adds a custom filter before UsernamePasswordAuthenticationFilter that reads and validates a bearer token instead of a form submission.

### 9.2 addFilterBefore addFilterAfter And addFilterAt

These three HttpSecurity methods control exactly where a custom filter lands relative to an existing filter class.

![A custom header filter inserted before an existing filter chain at a chosen position](../images/spring-boot-microservices-a-to-z-security-filters/1787999427460-177292741.png)

---

## 10. Practical / Real-World Usage

A stateless REST API commonly relies on a single custom filter to validate a bearer token on every request.

- A JWT filter reads the Authorization header and validates the token signature
- A valid token populates the SecurityContext with the resolved Authentication
- An invalid or missing token lets the chain continue and AuthorizationFilter later rejects the request
- No session or form login filters are needed at all in this stateless setup

![An API request checked by a JWT authentication filter that either populates the SecurityContext or is rejected with 401](../images/spring-boot-microservices-a-to-z-security-filters/1787999428109-326278678.png)

---

## 11. Error Handling & Troubleshooting

Filter related problems usually come down to ordering or a custom filter never being registered at all.

| Problem | Likely Cause | Fix |
|---|---|---|
| A custom filter never runs | It was never added to HttpSecurity with addFilterBefore or addFilterAfter | Register the filter explicitly at the intended position |
| Authentication appears to work but the SecurityContext is empty later | A custom filter forgot to call chain.doFilter and return control | Always call the filter chain unless deliberately stopping the request |
| A JWT filter runs on every single request including public paths | The filter did not skip paths that should remain unauthenticated | Add a shouldNotFilter check or match only the intended paths |
| Two filters conflict handling the same header | A custom filter and a built in filter both try to process the same credential | Remove or disable the unused built in filter explicitly |

> **Note**
> 
> Always call chain.doFilter inside a custom filter unless the intent is truly to stop the request right there.

---

## 12. Testing Performance & Security

### Testing

Test a custom filter in isolation by invoking doFilterInternal directly with mocked request and response objects.

### Performance

Keep filter logic lightweight since every filter runs on every matching request regardless of the outcome.

### Security

Never trust a header or token without validating it inside the filter before populating the SecurityContext.

---

## 13. Best Practices

- Give each custom filter exactly one clear responsibility
- Extend OncePerRequestFilter for custom filters instead of implementing Filter directly
- Always call chain.doFilter unless deliberately stopping the request
- Register custom filters at an explicit position relative to a known built in filter
- Skip authentication filters entirely for paths that are meant to stay public

### Key Takeaway

1. Security filters are small single purpose classes each handling one job in the chain
2. Built in filters cover context authentication exception translation and authorization
3. Custom filters plug in using addFilterBefore addFilterAfter or addFilterAt
4. OncePerRequestFilter is the standard base class for a custom security filter

