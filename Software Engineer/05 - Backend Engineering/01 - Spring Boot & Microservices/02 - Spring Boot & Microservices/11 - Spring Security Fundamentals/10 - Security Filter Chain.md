# Security Filter Chain

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-security-filter-chain

*A security filter chain is the ordered sequence of servlet filters Spring Security runs against every request before it reaches application code.*

![A client request passing through DelegatingFilterProxy FilterChainProxy and ordered filters before reaching the DispatcherServlet](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999337611-421953740.png)

---

## 1. What is a Security Filter Chain?

A security filter chain is an ordered list of servlet Filter instances that Spring Security applies to an incoming HTTP request.

Each filter in the chain gets a chance to inspect the request perform some work and either pass control to the next filter or stop the request outright.

This chain sits in front of the DispatcherServlet so security decisions happen before any controller method ever runs.

Spring Security builds this chain automatically from the configuration supplied through a SecurityFilterChain bean.

> 💡 **Definition**
> 
> A security filter chain is the ordered sequence of servlet filters that a request must pass through so authentication and authorization can be enforced before the request reaches application code.

---

## 2. Why Security Filter Chain Matters

Without a filter chain every controller would need to implement its own authentication and authorization logic.

Centralizing this logic in a chain of filters means security rules apply consistently across the entire application.

### What The Chain Provides

- One consistent place where authentication and authorization run for every request
- A clear order in which security concerns get evaluated
- The ability to reject a request early before it reaches any controller
- A pluggable structure where filters can be added removed or reordered

---

## 3. Analogy: Airport Security Checkpoints

Think of a security filter chain like the sequence of checkpoints a passenger walks through before boarding a flight.

> 💡 **Analogy**
> 
> A passenger first shows a ticket then walks through a bag scan then shows an ID at the gate. Each checkpoint runs in a fixed order and any single failed checkpoint stops the passenger from going further. A security filter chain works the exact same way with each filter acting as one checkpoint a request must clear.

![A passenger moving through a ticket check a bag scan and an ID check before reaching the boarding gate](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999338261-792011495.png)

---

## 4. Core Concepts

A handful of core ideas describe how a chain of filters processes a request.

### 4.1 Chain Of Responsibility

The filter chain follows the classic chain of responsibility pattern where each filter decides whether to continue the chain or stop it.

### 4.2 Ordered Execution

Filters run in a strict predictable order so a filter that establishes context always runs before a filter that depends on that context.

### 4.3 Early Rejection

Any filter can stop the chain immediately by writing a response and never calling the next filter.

### 4.4 FilterChainProxy

FilterChainProxy is the single servlet Filter Spring Security registers with the container and it delegates to the actual ordered list of security filters.

![A request moving through a SecurityContext filter an authentication filter and an authorization filter before an access decision](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999338994-136350216.png)

---

## 5. How It Works

A request enters the chain and moves filter by filter until either every filter passes it along or one filter rejects it.

1. The servlet container hands the request to DelegatingFilterProxy
2. DelegatingFilterProxy forwards the request into the Spring managed FilterChainProxy
3. FilterChainProxy selects the matching SecurityFilterChain for that request path
4. Each filter in that chain runs in order performing its own specific job
5. A filter that fails its check writes a response and stops the chain
6. A request that clears every filter finally reaches the DispatcherServlet

![A request moving filter by filter with each filter able to reject the request early or let it continue to the DispatcherServlet](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999339642-306830961.png)

---

## 6. Architecture & Components

A few cooperating components make up the overall filter chain architecture.

- DelegatingFilterProxy the single servlet Filter registered with the container
- FilterChainProxy the Spring managed component holding the ordered filter list
- One or more SecurityFilterChain beans each matched against a request path
- Individual filters such as authentication context and authorization filters

| Component | Responsibility |
|---|---|
| DelegatingFilterProxy | Bridges the servlet container to the Spring managed security filters |
| FilterChainProxy | Holds the ordered filter list and selects the matching chain |
| SecurityFilterChain | Defines which filters apply to which request paths |
| Individual filters | Perform one specific job such as authentication or authorization |

---

## 7. Setup & Configuration

The spring-boot-starter-security dependency automatically registers DelegatingFilterProxy and FilterChainProxy without any manual setup.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

A developer only needs to define the desired SecurityFilterChain bean and Spring Boot wires it into this existing chain infrastructure.

---

## 8. Basic Implementation

A minimal SecurityFilterChain bean shows how application code plugs into this filter chain.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/public/**").permitAll().anyRequest().authenticated()).httpBasic(Customizer.withDefaults()); return http.build();
}
```

Spring Security translates this configuration into the concrete ordered list of filters that FilterChainProxy runs for every matching request.

---

## 9. Advanced Concepts

Larger applications often need more than one filter chain to handle different parts of the application differently.

### 9.1 Multiple Filter Chains

Spring Security allows several SecurityFilterChain beans each guarded by a securityMatcher and ordered relative to one another using @Order.

**java**

```java
@Bean
@Order(1)
SecurityFilterChain apiFilterChain(HttpSecurity http) throws Exception { http.securityMatcher("/api/**").authorizeHttpRequests(auth -> auth.anyRequest().authenticated()); return http.build();
} @Bean
@Order(2)
SecurityFilterChain defaultFilterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.anyRequest().permitAll()); return http.build();
}
```

### 9.2 Custom Filters In The Chain

Application code can insert its own custom filter at a specific position in the chain using addFilterBefore or addFilterAfter.

![An incoming request matched by path pattern into one of several ordered security filter chains](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999340276-129535115.png)

---

## 10. Practical / Real-World Usage

A login flow is a concrete example of a request moving through the filter chain.

- A form login request reaches UsernamePasswordAuthenticationFilter
- That filter delegates the credential check to AuthenticationManager
- A successful check populates the SecurityContext for the remainder of the chain
- Later filters and the eventual controller can now read that authenticated context

![A login request handled by UsernamePasswordAuthenticationFilter through AuthenticationManager and into the SecurityContext](../images/spring-boot-microservices-a-to-z-security-filter-chain/1787999340926-1330070.png)

---

## 11. Error Handling & Troubleshooting

Most filter chain problems trace back to ordering mistakes or a chain that never matches the request path at all.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request bypasses security entirely | No SecurityFilterChain bean matches that request path | Check securityMatcher patterns cover every path that needs protection |
| A custom filter never runs | It was never registered into the chain with addFilterBefore or addFilterAfter | Register the custom filter at the correct position explicitly |
| Authentication appears to succeed but later filters reject the request | A filter earlier in the chain runs after the filter that needs its context | Fix the filter ordering so context setting filters run first |
| Multiple chains conflict with each other | Overlapping securityMatcher patterns with an unclear @Order | Give each chain a distinct non overlapping matcher and explicit order |

> **Note**
> 
> Enable Spring Security debug logging temporarily when a chain ordering problem is hard to reason about from configuration alone.

---

## 12. Testing Performance & Security

### Testing

Test each SecurityFilterChain with requests that should pass and requests that should be rejected to confirm the matcher and rules behave as expected.

### Performance

Filter chain overhead is small since each filter typically performs a lightweight check rather than expensive work.

### Security

Keep the default deny posture and only permit the specific paths that need to skip authentication.

---

## 13. Best Practices

- Keep the number of separate filter chains as small as the application needs
- Give every chain an explicit non overlapping securityMatcher
- Order custom filters deliberately relative to the built in filters they depend on
- Default to authenticated and only permit specific paths that truly need to be open
- Log filter chain decisions during development to catch ordering mistakes early

### Key Takeaway

1. A security filter chain is the ordered list of filters every request passes through
2. FilterChainProxy selects and runs the matching SecurityFilterChain for a request
3. Any filter can reject a request early and stop the chain
4. Multiple chains can coexist each scoped to a distinct set of request paths

