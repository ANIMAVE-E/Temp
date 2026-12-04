# SecurityFilterChain

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-securityfilterchain

*SecurityFilterChain is the interface a developer implements through a Bean method to declare exactly which filters and rules apply to a given set of request paths.*

![A developer configuring HttpSecurity through a SecurityFilterChain bean that gets built and handed to FilterChainProxy](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999512318-363049846.png)

---

## 1. What is SecurityFilterChain?

SecurityFilterChain is a Spring Security interface representing one fully built ordered list of filters bound to a matching request pattern.

A developer never implements this interface directly. Instead a Bean method builds it by calling http.build() on a configured HttpSecurity object.

This bean based approach replaced the older WebSecurityConfigurerAdapter subclassing style starting from Spring Security 5.4.

Spring Boot automatically picks up any SecurityFilterChain bean defined in the application context and wires it into FilterChainProxy.

> 💡 **Definition**
> 
> SecurityFilterChain is the interface returned by a configuration Bean method that represents one complete built chain of security filters scoped to a specific request matcher.

---

## 2. Why SecurityFilterChain Matters

The bean based SecurityFilterChain style favors composition over subclassing and reads far closer to plain configuration than the old adapter class ever did.

Defining security as a bean also makes it trivial to declare several independent chains side by side inside the same application.

### What The Bean Approach Provides

- A plain Bean method instead of a subclass that must override protected methods
- Natural support for multiple independent chains in one application context
- Configuration that is easy to unit test since it is just a method returning an object
- A clean deprecation path away from WebSecurityConfigurerAdapter

---

## 3. Analogy: A Named Blueprint For A Building Wing

Think of a SecurityFilterChain bean like one named blueprint an architect hands over for exactly one wing of a larger building.

> 💡 **Analogy**
> 
> An architect can produce several distinct blueprints one for the office wing and another for the warehouse wing each with its own rules. A construction crew picks the correct blueprint based on which wing they are building. A SecurityFilterChain bean is exactly that kind of named blueprint scoped to one specific part of the application.

![An architect producing a named blueprint used to construct both an office wing and a warehouse wing](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999512886-495008202.png)

---

## 4. Core Concepts

A handful of building blocks come together whenever a SecurityFilterChain bean is declared.

### 4.1 HttpSecurity

HttpSecurity is the fluent builder object passed into the bean method used to configure rules and add filters.

### 4.2 securityMatcher

securityMatcher restricts which request paths this particular chain applies to when several chains coexist.

### 4.3 authorizeHttpRequests

authorizeHttpRequests declares the access rules such as permitAll authenticated or hasRole for the matched paths.

### 4.4 build

Calling build on the configured HttpSecurity produces the final immutable SecurityFilterChain instance returned from the bean method.

![HttpSecurity configured with a securityMatcher and authorization rules then built into a SecurityFilterChain instance](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999513505-312964612.png)

---

## 5. How It Works

Spring Boot collects every SecurityFilterChain bean in the application context and orders them before FilterChainProxy uses them.

1. Every SecurityFilterChain bean is discovered during application startup
2. Beans are sorted by their declared order using @Order or bean declaration order
3. FilterChainProxy stores this sorted list ready for incoming requests
4. Each request is matched against the chains in order until one matcher matches
5. The first matching chain runs its filters against that request

![Application context collecting SecurityFilterChain beans sorting them by order and matching a request to the correct chain](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999514143-254018836.png)

---

## 6. Architecture & Components

SecurityFilterChain sits at the center of how modern Spring Security configuration is expressed.

- HttpSecurity the fluent configuration builder
- One or more SecurityFilterChain beans each representing a built chain
- FilterChainProxy the runtime component that selects and runs the correct chain
- @Order controlling evaluation priority when multiple chains are present

| Piece | Role |
|---|---|
| HttpSecurity | Fluent builder used inside the bean method to configure rules |
| SecurityFilterChain | The built immutable chain returned from the bean method |
| FilterChainProxy | Selects and runs the matching chain at request time |
| @Order | Decides which chain gets checked first when several are declared |

---

## 7. Setup & Configuration

spring-boot-starter-security is the only dependency needed before declaring a SecurityFilterChain bean.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

A configuration class annotated with @Configuration hosts the bean method that builds and returns the chain.

---

## 8. Basic Implementation

A minimal single chain configuration covers most simple applications.

**java**

```java
@Configuration
public class SecurityConfig { @Bean SecurityFilterChain filterChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.requestMatchers("/public/**").permitAll().anyRequest().authenticated()).formLogin(Customizer.withDefaults()); return http.build(); }
}
```

This single bean is enough for Spring Boot to fully wire up authentication and authorization for the whole application.

---

## 9. Advanced Concepts

Larger applications often split configuration across several ordered chains each scoped with securityMatcher.

### 9.1 Multiple Ordered Chains

**java**

```java
@Bean
@Order(1)
SecurityFilterChain apiChain(HttpSecurity http) throws Exception { http.securityMatcher("/api/**").authorizeHttpRequests(auth -> auth.anyRequest().authenticated()).oauth2ResourceServer(oauth2 -> oauth2.jwt(Customizer.withDefaults())); return http.build();
} @Bean
@Order(2)
SecurityFilterChain adminChain(HttpSecurity http) throws Exception { http.securityMatcher("/admin/**").authorizeHttpRequests(auth -> auth.anyRequest().hasRole("ADMIN")); return http.build();
} @Bean
@Order(3)
SecurityFilterChain defaultChain(HttpSecurity http) throws Exception { http.authorizeHttpRequests(auth -> auth.anyRequest().permitAll()); return http.build();
}
```

### 9.2 Migration From WebSecurityConfigurerAdapter

Code that once overrode configure inside a WebSecurityConfigurerAdapter subclass now moves directly into the body of a bean method taking HttpSecurity as a parameter.

![A request checked against three ordered SecurityFilterChain beans until a matching path resolves to the correct chain](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999514769-134432578.png)

---

## 10. Practical / Real-World Usage

A gateway service commonly splits its public and internal endpoints into two distinct chains.

- A public chain covering health checks and documentation endpoints with permitAll
- An internal chain covering business endpoints that require full authentication
- Each chain configured independently without either affecting the other

![A gateway service configured with a separate public endpoints chain and internal endpoints chain each with its own rules](../images/spring-boot-microservices-a-to-z-securityfilterchain/1787999515368-793400843.png)

---

## 11. Error Handling & Troubleshooting

Multiple chain setups are the most common source of confusing configuration bugs.

| Problem | Likely Cause | Fix |
|---|---|---|
| A request unexpectedly hits the wrong chain | Overlapping securityMatcher patterns evaluated in the wrong order | Give each matcher a distinct pattern and an explicit @Order |
| No chain matches a request at all | Every chain declared a narrow securityMatcher with no catch all default | Add a final unordered or highest ordered chain matching anyRequest |
| Spring Boot autoconfiguration conflicts with a custom chain | A custom bean was declared without disabling the default security autoconfiguration expectations | Ensure exactly one bean governs each request path with no ambiguity |
| Old WebSecurityConfigurerAdapter code no longer compiles | The class was removed in newer Spring Security versions | Migrate the override body into a SecurityFilterChain bean method |

> **Note**
> 
> Declare an explicit @Order on every chain once more than one bean exists so the evaluation sequence never depends on incidental bean registration order.

---

## 12. Testing Performance & Security

### Testing

Use MockMvc with a fully loaded Spring context to verify each chain enforces its intended rules against representative request paths.

### Performance

Matching a request against several chains adds negligible overhead since each securityMatcher check is a simple path comparison.

### Security

Always include a final default deny chain so a request that matches none of the narrower chains never reaches application code unauthenticated.

---

## 13. Best Practices

- Prefer one SecurityFilterChain bean per distinct security concern rather than one giant chain
- Give every chain an explicit securityMatcher and an explicit @Order
- Always include a catch all default chain as the lowest priority fallback
- Keep bean methods small and readable rather than one long fluent chain
- Migrate any remaining WebSecurityConfigurerAdapter code to this bean based style

### Key Takeaway

1. SecurityFilterChain is the built chain returned from a configuration Bean method
2. HttpSecurity is the fluent builder used to configure that chain before calling build
3. Multiple ordered chains can each be scoped to different request paths
4. This bean based style replaced the older WebSecurityConfigurerAdapter subclassing approach

