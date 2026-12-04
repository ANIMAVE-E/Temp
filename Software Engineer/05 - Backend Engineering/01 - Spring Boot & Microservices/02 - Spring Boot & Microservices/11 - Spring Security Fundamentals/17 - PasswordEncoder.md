# PasswordEncoder

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-passwordencoder

*PasswordEncoder is the interface responsible for turning a raw password into a stored hash and later checking a submitted password against that hash.*

![A raw password turned into a stored hash by PasswordEncoder and a submitted password later checked against it](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999869133-961196917.png)

---

## 1. What is PasswordEncoder?

PasswordEncoder exposes two methods called encode and matches.

encode turns a raw password into a one way hash suitable for storage.

matches checks a raw submitted password against a previously stored hash without ever reversing that hash back into plain text.

Spring Security never stores or compares plain text passwords directly. Every comparison goes through this interface.

> 💡 **Definition**
> 
> PasswordEncoder is the interface exposing encode to hash a raw password for storage and matches to verify a submitted password against a stored hash.

---

## 2. Why PasswordEncoder Matters

Storing plain text passwords is one of the most damaging mistakes an application can make if its database is ever exposed.

A proper one way hash means even a full database leak does not directly reveal user passwords.

### What PasswordEncoder Provides

- One way hashing that never stores or exposes a plain text password
- A pluggable algorithm choice through a single consistent interface
- A safe comparison method that avoids ever decrypting a stored hash
- A path to upgrade hashing algorithms over time without breaking old accounts

---

## 3. Analogy: A Paper Shredder

Think of PasswordEncoder like a paper shredder that turns a document into shreds nobody can reassemble back into the original.

> 💡 **Analogy**
> 
> A shredder destroys a document in a way that cannot be reversed. To verify a document matches the shreds you would shred a copy the same way and compare the resulting piles rather than trying to reconstruct the original. PasswordEncoder works through that exact same one way comparison.

![A document fed into a paper shredder producing irreversible shreds](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999869752-293726313.png)

---

## 4. Core Concepts

Two methods and one delegating implementation cover almost every real use case.

### 4.1 encode

encode takes a raw password and returns a hash suitable for long term storage.

### 4.2 matches

matches takes a raw submitted password and a stored hash and returns whether they correspond to the same original password.

### 4.3 DelegatingPasswordEncoder

DelegatingPasswordEncoder is the default encoder Spring Boot configures and it stores an algorithm identifier prefix alongside each hash so multiple algorithms can coexist.

![The PasswordEncoder interface exposing encode and matches](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999870370-646379363.png)

---

## 5. How It Works

DelegatingPasswordEncoder reads a prefix like bcrypt from the stored hash to know which concrete encoder should perform the comparison.

1. A stored hash carries an algorithm identifier prefix such as bcrypt
2. DelegatingPasswordEncoder reads that prefix during a matches call
3. It selects the correct concrete encoder implementation for that prefix
4. The selected encoder performs the actual comparison against the submitted password
5. A mismatch results in BadCredentialsException from DaoAuthenticationProvider

![DelegatingPasswordEncoder reading a stored prefix to select BCryptPasswordEncoder and comparing the submitted password](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999871036-873070740.png)

---

## 6. Architecture & Components

Several concrete encoders exist behind the shared PasswordEncoder interface.

- BCryptPasswordEncoder the most widely used default choice
- Pbkdf2PasswordEncoder an alternative approved for certain compliance requirements
- Argon2PasswordEncoder a newer memory hard algorithm
- NoOpPasswordEncoder which stores plain text and should never be used in production

| Encoder | Notes |
|---|---|
| BCryptPasswordEncoder | Widely used adaptive hashing algorithm with a configurable cost factor |
| Pbkdf2PasswordEncoder | Standardized algorithm sometimes required for compliance |
| Argon2PasswordEncoder | Modern memory hard algorithm resistant to hardware acceleration |
| NoOpPasswordEncoder | Stores plain text and exists only for legacy demonstration purposes |

---

## 7. Setup & Configuration

Exposing a PasswordEncoder bean is the only setup step required.

**java**

```java
@Bean
PasswordEncoder passwordEncoder() { return PasswordEncoderFactories.createDelegatingPasswordEncoder();
}
```

createDelegatingPasswordEncoder returns a DelegatingPasswordEncoder preconfigured with bcrypt as the default encoding algorithm.

---

## 8. Basic Implementation

Encoding a password during registration and checking it during login both flow through the same bean.

**java**

```java
@Service
public class RegistrationService { private final PasswordEncoder passwordEncoder; RegistrationService(PasswordEncoder passwordEncoder) { this.passwordEncoder = passwordEncoder; } void register(String username, String rawPassword) { String hashed = passwordEncoder.encode(rawPassword); userRepository.save(new UserAccount(username, hashed)); }
}
```

DaoAuthenticationProvider automatically calls matches internally so login code rarely calls PasswordEncoder directly.

---

## 9. Advanced Concepts

DelegatingPasswordEncoder makes migrating between algorithms possible without breaking existing accounts.

### 9.1 Migrating Algorithms

Existing bcrypt hashes keep working while new registrations can be configured to use a newer algorithm identified by its own prefix.

### 9.2 Upgrade Detection

PasswordEncoder exposes an upgradeEncoding check some applications use to silently re-encode a password with a stronger algorithm the next time a user logs in successfully.

![DelegatingPasswordEncoder correctly verifying both a legacy bcrypt hash and a newer argon2 hash](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999871738-201831733.png)

---

## 10. Practical / Real-World Usage

A registration flow is the most common place PasswordEncoder gets used directly.

- A user submits a plain text password through a signup form
- The application calls encode before ever persisting anything
- Only the resulting hash is written to the users table
- The plain text password is discarded immediately after encoding

![A signup form's plain text password encoded before being written to the users table](../images/spring-boot-microservices-a-to-z-passwordencoder/1787999872440-914860967.png)

---

## 11. Error Handling & Troubleshooting

Most PasswordEncoder problems come from a mismatched algorithm or an accidental plain text comparison.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every login fails even with the correct password | A plain text password was compared directly instead of using matches | Always compare through PasswordEncoder rather than equals |
| Stored hashes have no algorithm prefix | A raw BCryptPasswordEncoder was used instead of DelegatingPasswordEncoder | Switch to createDelegatingPasswordEncoder for new applications |
| Old accounts fail to authenticate after an algorithm change | The identifier prefix for the legacy algorithm was removed from configuration | Keep the old encoder registered under its original prefix |
| Passwords appear stored in plain text | NoOpPasswordEncoder is still configured | Replace it with DelegatingPasswordEncoder immediately |

> **Note**
> 
> Never call equals or a manual string comparison on passwords. Always route the comparison through PasswordEncoder.matches.

---

## 12. Testing Performance & Security

### Testing

Test that encode never returns the raw input and that matches correctly accepts the right password and rejects a wrong one.

### Performance

Adaptive algorithms like bcrypt are intentionally slow so avoid calling encode or matches more often than needed.

### Security

Never log a raw password anywhere including debug logs even temporarily during development.

---

## 13. Best Practices

- Always expose PasswordEncoder as a Spring bean rather than instantiating it manually everywhere
- Use DelegatingPasswordEncoder so future algorithm migrations stay possible
- Never use NoOpPasswordEncoder outside of a throwaway demo
- Discard the plain text password from memory as soon as encoding completes
- Never log or expose a raw password in any application layer

### Key Takeaway

1. PasswordEncoder exposes encode and matches for one way password hashing
2. DelegatingPasswordEncoder is the default and supports multiple algorithms through a prefix
3. DaoAuthenticationProvider calls matches internally during authentication
4. NoOpPasswordEncoder should never be used outside of a demo

