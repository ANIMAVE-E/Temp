# Stateless Authentication

*Spring Boot & Microservices › Authentication & Authorization*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-12-authentication-authorization/spring-boot-microservices-a-to-z-stateless-authentication

*Stateless authentication means the server keeps no per request memory at all and instead relies on each request carrying everything needed to verify it independently.*

![A request carrying a token that any one of several independent servers can verify equally well](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001688544-355393127.png)

---

## 1. What is Stateless Authentication?

Stateless authentication means no server stores any session data tied to a specific authenticated client.

Every request must carry everything a server needs to verify it entirely on its own.

This is exactly what a self contained JWT enables and it is the architectural foundation behind everything else covered in this module's JWT topics.

Spring Security expresses this design explicitly through SessionCreationPolicy.STATELESS.

> 💡 **Definition**
> 
> Stateless authentication is an architecture where the server stores no per client session data and instead every request carries everything needed to verify it independently.

---

## 2. Why Stateless Authentication Matters

Statelessness is what makes horizontal scaling simple since any server can handle any request without needing shared session state.

It also removes an entire category of infrastructure complexity around session replication and sticky load balancing.

### What Statelessness Provides

- Any server instance can handle any incoming request equally well
- No shared session store or replication infrastructure is required
- New server instances can start serving traffic immediately without warm up
- Simpler load balancer configuration without sticky session requirements

---

## 3. Analogy: A Self Contained Shipping Manifest

Think of stateless authentication like a shipping container carrying its own complete manifest rather than requiring every port to look it up in a central ledger.

> 💡 **Analogy**
> 
> A container with a self contained manifest can be processed at any port since everything needed travels with it. A container that only makes sense against one central ledger forces every port to call back to that same ledger. Stateless authentication gives every request that same self contained manifest quality.

![A shipping container carrying a self contained manifest that any port can process independently](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001689158-687380770.png)

---

## 4. Core Concepts

A few structural properties define what makes an authentication design stateless.

### 4.1 No Server Side Memory

No HttpSession or equivalent per client state is stored anywhere on the server.

### 4.2 Self Describing Requests

Each request's token carries everything needed to verify identity and authorization on its own.

### 4.3 No Sticky Routing Required

Since no server holds unique session state a load balancer can freely route any request to any server instance.

![A stateless design with no server side memory self describing requests and no sticky routing required](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001689773-339969234.png)

---

## 5. How It Works

A stateless request follows a short sequence with no session lookup anywhere.

1. A request arrives carrying a self contained token
2. No HttpSession lookup happens anywhere in the process
3. The token itself is verified independently using the checks covered earlier
4. A valid token supplies everything needed to process the request
5. No shared state is ever consulted or updated on the server side

![A request processed without any session lookup relying entirely on the token's own self describing content](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001690410-668028275.png)

---

## 6. Architecture & Components

Statelessness reshapes several infrastructure decisions compared to a session based design.

- SessionCreationPolicy.STATELESS configured explicitly on HttpSecurity
- A JWT filter verifying tokens independently on every request
- A load balancer free to use simple round robin routing
- No shared session store or cache infrastructure required for authentication

| Aspect | Session Based | Stateless |
|---|---|---|
| Server memory | Holds per client session state | Holds nothing per client |
| Load balancing | Often needs sticky sessions | Simple round robin works fine |
| New server scaling | May need session replication | Immediately ready to serve |
| Revocation | Simple session invalidation | Harder for self contained tokens |

---

## 7. Setup & Configuration

A single configuration line declares the stateless intent explicitly.

**java**

```java
http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
```

STATELESS tells Spring Security never to create or rely on an HttpSession for authentication state.

---

## 8. Basic Implementation

A complete stateless security configuration ties together several pieces.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http, JwtAuthenticationFilter jwtFilter) throws Exception { http.csrf(AbstractHttpConfigurer::disable).sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS)).authorizeHttpRequests(auth -> auth.requestMatchers("/login", "/refresh").permitAll().anyRequest().authenticated()).addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class); return http.build();
}
```

Every piece here supports the same stateless goal from CSRF being disabled to the JWT filter replacing session based authentication entirely.

---

## 9. Advanced Concepts

Statelessness has consequences worth understanding beyond just the session policy setting.

### 9.1 CSRF Becomes Unnecessary

CSRF protection exists to defend cookie based sessions from cross site forgery. A stateless bearer token design carried explicitly through headers is not vulnerable in the same way so CSRF protection is typically disabled.

### 9.2 Load Balancer Simplicity

Without sticky sessions a load balancer can freely distribute traffic across any healthy server which simplifies both configuration and failover behavior.

![A session based design requiring sticky sessions contrasted with a stateless design working fine with simple round robin routing](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001691035-489544213.png)

---

## 10. Practical / Real-World Usage

An auto scaling deployment shows statelessness paying off directly under load.

- Traffic spikes and the platform automatically adds new server instances
- Each new instance starts verifying tokens immediately with no warm up period
- No session replication or shared cache needs to catch up first
- The load balancer simply routes new requests to the newly available capacity

![An auto scaling event adding a new server instance that immediately begins verifying tokens without any warm up](../images/spring-boot-microservices-a-to-z-stateless-authentication/1788001691674-911313802.png)

---

## 11. Error Handling & Troubleshooting

Most stateless authentication problems come from accidentally reintroducing session dependent behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| Session cookies still appear despite going stateless | SessionCreationPolicy was never set to STATELESS | Explicitly configure STATELESS on the session management settings |
| CSRF errors appear on a stateless API | Default CSRF protection remained enabled unnecessarily | Disable CSRF for a stateless bearer token API |
| New server instances behave inconsistently under load | Some session dependent code slipped in elsewhere in the application | Audit for any remaining reliance on HttpSession |
| Load balancing behaves unpredictably | Sticky session routing was left configured despite a stateless design | Remove sticky session routing once the design is fully stateless |

> **Note**
> 
> Going stateless is an all or nothing architectural commitment. A single lingering session dependency can quietly reintroduce the exact problems statelessness was meant to avoid.

---

## 12. Testing Performance & Security

### Testing

Test that authentication succeeds identically regardless of which server instance handles a given request in a multi instance test environment.

### Performance

Removing session lookups eliminates a class of shared state contention entirely which generally improves throughput under high concurrency.

### Security

Ensure every piece of security relevant state truly lives in the verified token. A hidden server side assumption breaks statelessness silently.

---

## 13. Best Practices

- Set SessionCreationPolicy explicitly to STATELESS rather than leaving it implicit
- Disable CSRF protection only once the API is stateless and bearer token based
- Audit the codebase periodically for any lingering HttpSession dependency
- Design load balancer configuration around simple round robin routing
- Keep every piece of authorization relevant state inside the verified token itself

### Key Takeaway

1. Stateless authentication means no per client session data lives on the server
2. SessionCreationPolicy.STATELESS declares this design explicitly
3. Any server instance can handle any request without shared session state
4. Statelessness simplifies scaling but trades away easy instant revocation

