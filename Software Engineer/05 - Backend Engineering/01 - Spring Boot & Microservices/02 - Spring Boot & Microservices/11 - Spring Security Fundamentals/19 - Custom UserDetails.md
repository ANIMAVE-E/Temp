# Custom UserDetails

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-custom-userdetails

*A custom UserDetails implementation wraps an application's own domain entity so extra business fields ride along with the authenticated principal.*

![A UserAccount domain entity wrapped by a custom UserDetails implementation that also exposes extra fields](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000006534-741379171.png)

---

## 1. What is a Custom UserDetails?

A custom UserDetails is a class an application writes itself that implements the UserDetails interface around its own domain data.

Unlike the built in User class it can expose extra fields such as an email address a display name or a tenant identifier alongside the required security fields.

The most common pattern is a dedicated wrapper class rather than making the JPA entity itself implement UserDetails directly.

This wrapper is what ends up as the principal on the Authentication object once a user successfully logs in.

> 💡 **Definition**
> 
> A custom UserDetails is an application defined class implementing UserDetails that carries the required security fields alongside whatever extra domain data the application needs during a request.

---

## 2. Why Custom UserDetails Matters

The built in User class only exposes username password authorities and status flags.

Real applications almost always need more such as a user id an email address or a tenant identifier available right where the request is being handled.

### What Custom UserDetails Provides

- Direct access to domain specific fields from inside a controller or service
- A clean separation between persistence concerns and security concerns
- The ability to expose derived values computed from stored entity data
- A natural home for domain aware equals and toString behavior

---

## 3. Analogy: A Universal Travel Adapter

Think of a custom UserDetails like a universal travel adapter that lets a foreign plug fit into a standard wall socket.

> 💡 **Analogy**
> 
> A domain entity has its own shape just like a foreign plug has its own pin layout. The adapter does not change the plug. It simply presents a standard interface the wall socket already understands. A custom UserDetails plays that same adapting role between a domain entity and what Spring Security expects.

![A foreign power plug fitted through a universal adapter into a standard wall socket](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000007101-786380296.png)

---

## 4. Core Concepts

A custom UserDetails needs to satisfy the interface while still exposing its own domain shape.

### 4.1 Required Interface Methods

Every custom implementation still must implement getUsername getPassword getAuthorities and the four status flag methods.

### 4.2 Extra Domain Methods

Beyond the required methods the class is free to expose any additional getter such as getEmail or getTenantId.

### 4.3 Wrapping Versus Direct Implementation

A dedicated wrapper class keeps the JPA entity free of security concerns while a direct implementation on the entity itself couples the two together.

![Domain entity fields split between the required UserDetails methods and extra domain specific methods](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000007684-929823947.png)

---

## 5. How It Works

The wrapper is created inside UserDetailsService and later retrieved wherever the authenticated principal is needed.

1. loadUserByUsername fetches the domain entity from the database
2. The entity is wrapped inside a CustomUserDetails instance
3. That wrapper is returned as the UserDetails result
4. DaoAuthenticationProvider stores it as the principal on a successful Authentication
5. Application code later casts the principal back to CustomUserDetails to read extra fields

![A domain entity fetched wrapped and returned as UserDetails then later cast back to read extra domain fields](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000008306-540600142.png)

---

## 6. Architecture & Components

A handful of pieces cooperate to make a custom UserDetails useful throughout the request.

- The domain entity holding the actual persisted account data
- A wrapper class implementing UserDetails around that entity
- UserDetailsService responsible for constructing the wrapper
- @AuthenticationPrincipal for retrieving the wrapper directly in a controller

| Piece | Role |
|---|---|
| Domain entity | Holds the actual persisted account data |
| CustomUserDetails wrapper | Implements UserDetails around the domain entity |
| UserDetailsService | Constructs the wrapper during authentication |
| @AuthenticationPrincipal | Injects the wrapper directly into a controller method |

---

## 7. Setup & Configuration

No special configuration beyond a standard UserDetailsService bean is required.

**java**

```java
@Bean
UserDetailsService userDetailsService(UserRepository userRepository) { return username -> userRepository.findByUsername(username).map(CustomUserDetails::new).orElseThrow(() -> new UsernameNotFoundException("User not found"));
}
```

The wrapping happens directly inside the lambda passed to InMemoryUserDetailsManager or a custom UserDetailsService bean.

---

## 8. Basic Implementation

A wrapper class typically stores the entity as a field and delegates the required methods to it.

**java**

```java
public class CustomUserDetails implements UserDetails { private final UserAccount account; public CustomUserDetails(UserAccount account) { this.account = account; } @Override public String getUsername() { return account.getUsername(); } @Override public String getPassword() { return account.getPasswordHash(); } @Override public Collection<? extends GrantedAuthority> getAuthorities() { return account.getRoles().stream().map(role -> new SimpleGrantedAuthority("ROLE_" + role)).toList(); } @Override public boolean isEnabled() { return account.isActive(); } @Override public boolean isAccountNonLocked() { return!account.isLocked(); } @Override public boolean isAccountNonExpired() { return true; } @Override public boolean isCredentialsNonExpired() { return true; } public Long getUserId() { return account.getId(); } public String getEmail() { return account.getEmail(); }
}
```

getUserId and getEmail are extra methods beyond the interface that application code can call once the wrapper is retrieved.

---

## 9. Advanced Concepts

Retrieving a custom UserDetails cleanly inside a controller is where this pattern pays off the most.

### 9.1 Using @AuthenticationPrincipal

**java**

```java
@GetMapping("/me")
ResponseEntity<ProfileResponse> currentUser(@AuthenticationPrincipal CustomUserDetails principal) { return ResponseEntity.ok(new ProfileResponse(principal.getUserId(), principal.getEmail()));
}
```

### 9.2 Avoiding Lazy Loading Surprises

Wrapping a JPA entity that holds lazily loaded collections can throw an exception later in the request if the persistence session has already closed. Copying needed values eagerly into the wrapper avoids that risk entirely.

![AuthenticationPrincipal injecting a custom UserDetails wrapper directly into a controller method parameter](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000009657-73374446.png)

---

## 10. Practical / Real-World Usage

A multi tenant order service commonly relies on a custom UserDetails field to scope every query.

- A user logs in and their CustomUserDetails wrapper lands in the SecurityContext
- An order controller reads the wrapper's customerId field directly
- That customerId scopes the database query to only that customer's orders
- No separate lookup is needed since the value already traveled with the principal

![An order controller reading a customerId field from the authenticated principal to scope a database query](../images/spring-boot-microservices-a-to-z-custom-userdetails/1788000010270-793018142.png)

---

## 11. Error Handling & Troubleshooting

Most custom UserDetails problems trace back to serialization or lazy loading issues.

| Problem | Likely Cause | Fix |
|---|---|---|
| A ClassCastException occurs when reading the principal | The controller cast to the wrong UserDetails implementation type | Ensure UserDetailsService always returns the expected wrapper type |
| A LazyInitializationException occurs later in the request | A lazily loaded collection was accessed outside the original persistence session | Copy needed collection data eagerly into the wrapper during construction |
| Extra fields serialize unexpectedly into an API response | The wrapper was accidentally returned directly instead of a dedicated response DTO | Map the wrapper into an explicit response object before returning it |
| equals and hashCode behave inconsistently | The wrapper did not override them and relies on identity comparison | Implement equals and hashCode based on a stable identifier such as user id |

> **Note**
> 
> Never return a custom UserDetails wrapper directly from a controller. Map it into a dedicated response object first to avoid leaking the password field.

---

## 12. Testing Performance & Security

### Testing

Test the wrapper directly by constructing it around a mock entity and asserting each interface method returns the expected value.

### Performance

Wrapping an already loaded entity adds no meaningful overhead beyond the object allocation itself.

### Security

Keep getPassword returning the encoded hash only and never expose it through any getter meant for application use.

---

## 13. Best Practices

- Prefer a dedicated wrapper class over implementing UserDetails on the JPA entity directly
- Copy any lazily loaded data eagerly during wrapper construction
- Expose only the extra fields application code needs
- Never serialize the wrapper directly into an API response
- Override equals and hashCode based on a stable identifier

### Key Takeaway

1. A custom UserDetails wraps a domain entity while satisfying the interface contract
2. @AuthenticationPrincipal retrieves the wrapper directly inside a controller
3. A dedicated wrapper keeps persistence concerns separate from security concerns
4. Lazily loaded data should be copied eagerly to avoid session related errors

