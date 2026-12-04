# Actuator Security

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-actuator-security

*Actuator security restricts sensitive endpoints like env and heapdump to authenticated authorized callers while safe endpoints like health can remain open.*

![Sensitive Actuator endpoints protected by the Spring Security filter chain requiring authentication while public endpoints stay open](../images/spring-boot-microservices-a-to-z-actuator-security/1788101123478-680495145.png)

---

## 1. What is Actuator Security?

Actuator security applies the exact same Spring Security infrastructure covered extensively earlier in this course to protect sensitive Actuator endpoints.

Endpoints like env heapdump threaddump beans and mappings all reveal significant internal detail and deserve real protection.

A safe endpoint like health can often remain open since load balancers and orchestrators need to reach it without authentication.

Leaving every Actuator endpoint wide open in production is one of the most common and dangerous Spring Boot misconfigurations.

> 💡 **Definition**
> 
> Actuator security applies Spring Security to restrict sensitive Actuator endpoints to authenticated authorized callers while leaving safe endpoints like health openly reachable.

---

## 2. Why Actuator Security Matters

Endpoints like env and heapdump can reveal credentials internal architecture and even data held in memory to anyone who can reach them.

Proper security configuration is what keeps these powerful diagnostic tools from becoming an attacker's easiest entry point.

### What Actuator Security Provides

- Protection for sensitive endpoints from unauthorized access
- Continued open access for safe endpoints load balancers need
- Integration with the same Spring Security infrastructure
- A configurable per endpoint approach matching each endpoint's actual sensitivity

---

## 3. Analogy: A Control Room Requiring A Badge While The Lobby Stays Open

Think of Actuator security like a building's control room requiring a badge to enter while the public lobby stays open to everyone.

> 💡 **Analogy**
> 
> A building's public lobby welcomes anyone walking in off the street. The control room deep inside holding sensitive equipment and controls requires a badge before the door even opens. Actuator security draws that exact same line between openly reachable endpoints like health and sensitive ones deserving real protection.

![A public lobby open to everyone contrasted with a control room requiring a badge to enter](../images/spring-boot-microservices-a-to-z-actuator-security/1788101124045-152364027.png)

---

## 4. Core Concepts

A few approaches together cover most real world Actuator security configurations.

### 4.1 requestMatchers For Actuator Paths

Spring Security's requestMatchers earlier in this course can target Actuator paths specifically applying different rules to different endpoints.

### 4.2 Role Based Restriction Per Endpoint

A specific administrative role can be required for the most sensitive endpoints while a broader authenticated role suffices for less sensitive ones.

### 4.3 A Separate Management Port

Actuator can be configured to run on an entirely separate port making network level isolation possible in addition to application level security.

![Actuator security approaches including requestMatchers for actuator paths role based restriction and a separate management port](../images/spring-boot-microservices-a-to-z-actuator-security/1788101124812-671631233.png)

---

## 5. How It Works

The security filter chain evaluates each Actuator path against configured rules exactly like any other endpoint.

1. A request arrives targeting a specific Actuator path
2. The security filter chain checks which rule applies to that exact path
3. A sensitive endpoint's rule requires authentication and often a specific role
4. A safe endpoint's rule may permit the request without any authentication
5. The request proceeds or is rejected based on that matched rule

![The security filter chain checking each Actuator path against its configured rule requiring authentication for sensitive endpoints](../images/spring-boot-microservices-a-to-z-actuator-security/1788101125422-964661536.png)

---

## 6. Architecture & Components

Actuator security reuses nearly every piece of Spring Security infrastructure.

- The same SecurityFilterChain configuration extensively in this course
- requestMatchers targeting Actuator specific paths
- Role based authorization rules in earlier security topics
- Optional network level isolation through a separate management port

| Endpoint | Typical Protection Level |
|---|---|
| health | Often left open for load balancers |
| info | Often left open with limited detail |
| env heapdump threaddump beans mappings | Restricted to authenticated administrators |

---

## 7. Setup & Configuration

A basic security configuration distinguishes sensitive Actuator paths from safe ones.

**java**

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/actuator/health", "/actuator/info").permitAll().requestMatchers("/actuator/**").hasRole("ACTUATOR_ADMIN").anyRequest().authenticated()); return http.build();
}
```

This configuration leaves health and info open while requiring the ACTUATOR_ADMIN role for every other Actuator path.

---

## 8. Basic Implementation

Restricting one especially sensitive endpoint even more tightly than the rest shows finer grained control.

**java**

```java
http.authorizeHttpRequests(auth -> auth.requestMatchers("/actuator/heapdump").hasRole("SUPER_ADMIN").requestMatchers("/actuator/**").hasRole("ACTUATOR_ADMIN").anyRequest().authenticated());
```

This applies an even stricter role specifically to the heap dump endpoint given how sensitive its content is.

---

## 9. Advanced Concepts

A separate management port and careful per endpoint role assignment both add real depth to Actuator security.

### 9.1 A Separate Management Port

**yaml**

```yaml
management: server: port: 9001
```

Running Actuator on a separate port lets network infrastructure like a firewall restrict access at the network level in addition to application level authentication.

### 9.2 Careful Per Endpoint Role Assignment

Not every sensitive endpoint deserves identical protection. A thoughtful team assigns stricter roles to the most dangerous endpoints like heap dump than to moderately sensitive ones.

![The default application port upgraded to a separate management port enabling network level isolation](../images/spring-boot-microservices-a-to-z-actuator-security/1788101126139-413654710.png)

---

## 10. Practical / Real-World Usage

An unprotected env endpoint shows exactly why Actuator security matters in a real incident.

- A team leaves Actuator entirely unprotected in a production deployment
- An attacker discovers this and requests the env endpoint
- Sensitive configuration values are exposed directly to that attacker
- This exact scenario is exactly what proper Actuator security prevents

![An unprotected Actuator endpoint discovered by an attacker exposing sensitive configuration values](../images/spring-boot-microservices-a-to-z-actuator-security/1788101126726-762071056.png)

---

## 11. Error Handling & Troubleshooting

Most Actuator security problems come from an incomplete or missing security configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Sensitive endpoints are reachable without authentication | No security rule was ever configured to specifically target Actuator paths | Add explicit requestMatchers rules covering sensitive Actuator paths |
| A load balancer's health check starts failing after adding security | The health endpoint was accidentally locked behind authentication too | Explicitly permit the health endpoint while restricting the rest |
| A separate management port configuration has no effect | The application was never restarted after the configuration change | Restart the application to apply the new management port setting |
| Different endpoints need different protection levels | One single blanket rule covers every Actuator path identically | Apply more granular per endpoint rules matching each endpoint's actual sensitivity |

> **Note**
> 
> Never leave sensitive Actuator endpoints unprotected in production. This is one of the most common and most dangerous Spring Boot security misconfigurations.

---

## 12. Testing Performance & Security

### Testing

Test that sensitive Actuator endpoints correctly reject an unauthenticated request and correctly allow a properly authorized one.

### Performance

Security filter evaluation for Actuator paths adds the same negligible overhead as any other secured endpoint.

### Security

Treat Actuator security review as a mandatory production readiness checklist item rather than an optional afterthought.

---

## 13. Best Practices

- Restrict every sensitive Actuator endpoint behind proper authentication and authorization
- Leave only safe endpoints like health openly reachable
- Apply stricter roles to especially dangerous endpoints like heap dump
- Consider a separate management port for additional network level isolation
- Review Actuator security explicitly as part of every production readiness checklist

### Key Takeaway

1. Sensitive Actuator endpoints need real Spring Security protection in production
2. Safe endpoints like health can often remain open for load balancer integration
3. requestMatchers and role based rules give fine grained per endpoint control
4. A separate management port adds an additional layer of network level isolation

