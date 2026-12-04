# UserDetails

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-userdetails

*UserDetails is the interface Spring Security uses to represent one authenticated principal along with their credentials authorities and account status.*

![UserDetailsService producing a UserDetails object exposing username password authorities and account status flags](../images/spring-boot-microservices-a-to-z-userdetails/1787999731896-840468191.png)

---

## 1. What is UserDetails?

UserDetails is a core Spring Security interface that describes exactly what the framework needs to know about a user for authentication purposes.

It exposes a username a password a collection of granted authorities and several account status flags.

Spring Security ships a ready made implementation called User that covers the common case without writing a custom class.

Application code often implements this interface directly on top of a domain entity so the entity itself can serve as the authentication principal.

> 💡 **Definition**
> 
> UserDetails is the interface exposing username password authorities and account status flags that Spring Security relies on to represent an authenticated principal.

---

## 2. Why UserDetails Matters

Spring Security needs one stable contract to represent a user no matter where that user data lives.

UserDetails provides that contract so DaoAuthenticationProvider can work with data coming from a database an LDAP directory or any other source.

### What UserDetails Provides

- One consistent shape every authentication provider can rely on
- A clear place to expose account status flags such as locked or expired
- A natural bridge between a domain user entity and Spring Security internals
- Compatibility with the built in User class for simple scenarios

---

## 3. Analogy: A Standard Format ID Card

Think of UserDetails like a standard format ID card that every security checkpoint in a building knows how to read.

> 💡 **Analogy**
> 
> Every ID card follows the same layout with a name field a photo field and an access level field no matter which company issued it. A security guard can read any card because the format never changes. UserDetails plays that same standardizing role letting Spring Security read any user object the exact same way.

![A standard format ID card with a name field a photo field an access level field and an expiry date field](../images/spring-boot-microservices-a-to-z-userdetails/1787999732491-881408065.png)

---

## 4. Core Concepts

Seven methods make up the full UserDetails contract.

### 4.1 getUsername And getPassword

These two methods expose the identifying username and the encoded password used during the credential check.

### 4.2 getAuthorities

getAuthorities returns the collection of GrantedAuthority instances representing this user's roles and permissions.

### 4.3 Account Status Flags

isEnabled isAccountNonExpired isAccountNonLocked and isCredentialsNonExpired each guard a different reason authentication might be refused.

![The UserDetails interface exposing getUsername getPassword getAuthorities and four account status flag methods](../images/spring-boot-microservices-a-to-z-userdetails/1787999733260-43467431.png)

---

## 5. How It Works

DaoAuthenticationProvider checks every status flag before it ever compares the password.

1. UserDetailsService loads a UserDetails instance for the submitted username
2. isEnabled is checked first and a disabled account is rejected immediately
3. isAccountNonExpired is checked next to catch an expired account
4. isAccountNonLocked is checked to catch a locked account
5. isCredentialsNonExpired is checked to catch an expired password
6. Only after every flag passes does the actual password comparison happen

![A loaded UserDetails checked against enabled expired locked and credentials expired flags before the password comparison proceeds](../images/spring-boot-microservices-a-to-z-userdetails/1787999733917-4686346.png)

---

## 6. Architecture & Components

A few pieces work together whenever UserDetails is used in an application.

- UserDetails the interface itself exposing the seven required methods
- User the built in implementation ready for simple scenarios
- A custom implementation wrapping a domain entity for richer scenarios
- UserDetailsService the interface responsible for loading a UserDetails instance

| Piece | Role |
|---|---|
| UserDetails | Interface describing username password authorities and status |
| User | Built in ready made implementation of UserDetails |
| Custom implementation | A domain entity implementing UserDetails directly |
| UserDetailsService | Loads a UserDetails instance by username |

---

## 7. Setup & Configuration

No special configuration is required beyond having spring-boot-starter-security on the classpath.

**java**

```java
UserDetails user = User.builder().username("alice").password(passwordEncoder.encode("secret")).roles("USER").build();
```

The User.builder factory is the quickest way to produce a UserDetails instance for simple or test scenarios.

---

## 8. Basic Implementation

The built in User class covers most applications that only need a username password and a set of roles.

**java**

```java
@Bean
UserDetailsService userDetailsService(PasswordEncoder encoder) { UserDetails admin = User.builder().username("admin").password(encoder.encode("admin123")).roles("ADMIN").build(); return new InMemoryUserDetailsManager(admin);
}
```

roles automatically applies the ROLE_ prefix internally so the stored authority ends up as ROLE_ADMIN.

---

## 9. Advanced Concepts

Real applications usually need a domain entity to double as the UserDetails implementation.

### 9.1 Wrapping A Domain Entity

A wrapper class or the entity itself can implement UserDetails so persisted account fields drive authentication directly.

### 9.2 Deriving Status Flags From Business Data

isEnabled might return a stored active flag while isAccountNonLocked might compare a stored lockedUntil timestamp against the current time.

![A domain user entity wrapped by a custom class implementing the UserDetails interface](../images/spring-boot-microservices-a-to-z-userdetails/1787999734468-832277521.png)

---

## 10. Practical / Real-World Usage

A typical application loads UserDetails straight from a database row.

- A row is fetched from the users table by username
- The row is mapped into a domain entity or a builder produces a User instance
- The resulting UserDetails is returned from UserDetailsService
- DaoAuthenticationProvider uses it for both the status checks and the password comparison

![A users table row fetched and built into a UserDetails instance using the User builder](../images/spring-boot-microservices-a-to-z-userdetails/1787999735035-248182764.png)

---

## 11. Error Handling & Troubleshooting

Most UserDetails problems trace back to a status flag returning the wrong value or a missing authority.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every login fails with a disabled account error | isEnabled always returns false by mistake | Wire isEnabled to the actual stored active flag |
| A user has no roles after login | getAuthorities returns an empty collection | Map stored roles into GrantedAuthority instances correctly |
| A locked account can still log in | isAccountNonLocked always returns true regardless of state | Compare the actual stored lock state or timestamp |
| Password comparison fails even with the correct password | getPassword returns a plain text value instead of the stored encoded hash | Return the exact encoded password stored in the database |

> **Note**
> 
> Keep every status flag backed by real stored data rather than a hardcoded true value that quietly disables the check.

---

## 12. Testing Performance & Security

### Testing

Test each status flag independently by constructing a UserDetails instance with a disabled or locked state and confirming authentication is refused.

### Performance

Loading UserDetails typically involves one simple lookup so it adds negligible overhead to the login flow.

### Security

Never expose the raw UserDetails object including the password field back to a client response.

---

## 13. Best Practices

- Wire every account status flag to real stored data rather than a constant value
- Use the built in User class for simple scenarios and a custom implementation for richer ones
- Keep getPassword returning the encoded hash never a plain text value
- Map stored roles and permissions into GrantedAuthority accurately
- Never serialize a UserDetails object directly into an API response

### Key Takeaway

1. UserDetails exposes username password authorities and account status flags
2. The built in User class covers simple scenarios without a custom implementation
3. DaoAuthenticationProvider checks every status flag before comparing the password
4. A domain entity can implement UserDetails directly for richer applications

