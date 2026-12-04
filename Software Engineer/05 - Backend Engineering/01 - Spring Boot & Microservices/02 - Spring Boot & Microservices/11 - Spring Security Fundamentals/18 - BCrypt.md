# BCrypt

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-bcrypt

*BCrypt is a deliberately slow adaptive hashing algorithm built specifically to resist brute force password cracking.*

![A raw password combined with a random salt and a configurable work factor to produce a final bcrypt hash](../images/spring-boot-microservices-a-to-z-bcrypt/1787999935254-750030107.png)

---

## 1. What is BCrypt?

BCrypt is a password hashing algorithm designed around a tunable cost factor that controls exactly how slow each hash computation is.

It automatically generates a random salt for every password so two identical passwords never produce the same stored hash.

BCryptPasswordEncoder is the Spring Security class that implements PasswordEncoder using this algorithm.

Spring Boot's default DelegatingPasswordEncoder uses bcrypt as its default algorithm for newly encoded passwords.

> 💡 **Definition**
> 
> BCrypt is an adaptive password hashing algorithm that embeds a random salt and a configurable cost factor directly into its output to resist brute force attacks.

---

## 2. Why BCrypt Matters

A fast hashing algorithm like plain SHA256 lets an attacker try billions of password guesses per second on modern hardware.

BCrypt intentionally slows down each single hash computation which makes large scale guessing dramatically more expensive.

### What BCrypt Provides

- A built in random salt that removes the need for an application to manage salts itself
- A tunable cost factor that can grow stronger as hardware gets faster
- Wide industry adoption and battle tested implementations
- Strong resistance against rainbow table attacks thanks to the embedded salt

---

## 3. Analogy: A Combination Lock With Many Dials

Think of BCrypt like a combination lock where the number of dials can be increased to make brute forcing dramatically slower.

> 💡 **Analogy**
> 
> A three dial lock can be brute forced quickly. A twelve dial lock takes far longer to try every combination even though each individual dial works the exact same way. BCrypt's cost factor plays that same role letting an application add more dials as computers get faster at guessing.

![A combination lock with many dials making brute force attempts deliberately slow](../images/spring-boot-microservices-a-to-z-bcrypt/1787999935884-190654392.png)

---

## 4. Core Concepts

A few structural ideas explain how a bcrypt hash is built and stored.

### 4.1 The Embedded Salt

A random salt is generated automatically for every encode call and stored directly inside the resulting hash string.

### 4.2 The Cost Factor

The cost factor determines how many rounds of internal computation run and each increment roughly doubles the total work.

### 4.3 Hash String Format

A bcrypt hash string encodes a version identifier the cost factor the salt and the hash output all in one combined string.

![A bcrypt hash format made up of a version identifier a cost factor an embedded salt and a hash output](../images/spring-boot-microservices-a-to-z-bcrypt/1787999936473-945932390.png)

---

## 5. How It Works

Every call to encode follows the same structured sequence.

1. A random salt is generated for this specific password
2. The configured cost factor determines the number of computation rounds
3. The password and salt are repeatedly processed through that many rounds
4. The version identifier cost factor salt and resulting hash are combined into one string
5. That full combined string is what gets stored and later compared

![BCrypt generating a random salt running the configured number of rounds and producing a stored hash string](../images/spring-boot-microservices-a-to-z-bcrypt/1787999937447-748184620.png)

---

## 6. Architecture & Components

BCryptPasswordEncoder is the main entry point application code interacts with.

- BCryptPasswordEncoder implementing the PasswordEncoder interface
- A configurable strength parameter representing the cost factor
- An internal salt generator producing a fresh salt per password
- DelegatingPasswordEncoder wrapping bcrypt under the bcrypt prefix by default

| Piece | Role |
|---|---|
| BCryptPasswordEncoder | Implements PasswordEncoder using the bcrypt algorithm |
| strength | The cost factor controlling how many rounds run |
| Embedded salt | A random value generated per password and stored in the hash |
| DelegatingPasswordEncoder | Wraps bcrypt behind the bcrypt prefix by default |

---

## 7. Setup & Configuration

BCryptPasswordEncoder can be constructed directly with an explicit strength value.

**java**

```java
@Bean
PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(12);
}
```

The default strength is 10 rounds and most applications only raise it when hardware headroom allows it.

---

## 8. Basic Implementation

Encoding and verifying both flow through the same simple API.

**java**

```java
BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
String hashed = encoder.encode("mySecretPassword");
boolean matches = encoder.matches("mySecretPassword", hashed);
```

Two separate encode calls on the exact same password produce two different hash strings because each call generates its own fresh salt.

---

## 9. Advanced Concepts

Raising the cost factor over time is a common way to keep pace with faster hardware.

### 9.1 Tuning The Cost Factor

A higher strength value slows down both legitimate logins and brute force attempts so the value should be chosen based on acceptable login latency.

### 9.2 Coexisting Cost Factors

Older accounts hashed at a lower strength continue to verify correctly even after new accounts start using a higher strength since the cost factor is embedded in each hash.

![Passwords hashed at different strength values both continuing to verify correctly through DelegatingPasswordEncoder](../images/spring-boot-microservices-a-to-z-bcrypt/1787999938104-271839503.png)

---

## 10. Practical / Real-World Usage

A typical signup and login flow shows bcrypt end to end.

- A new user submits a password during registration
- BCryptPasswordEncoder hashes it and the result is stored in the users table
- A later login submits the raw password again
- matches recomputes the hash using the embedded salt and cost factor and compares the result

![A user registering through BCryptPasswordEncoder and later logging in through a matches comparison](../images/spring-boot-microservices-a-to-z-bcrypt/1787999938683-861058253.png)

---

## 11. Error Handling & Troubleshooting

Most bcrypt problems come from truncated input or a misunderstanding of the length limit.

| Problem | Likely Cause | Fix |
|---|---|---|
| Very long passwords behave unexpectedly | Bcrypt only processes the first 72 bytes of input | Warn users or pre hash extremely long input before encoding |
| Login latency suddenly increased noticeably | The cost factor was raised too aggressively for the available hardware | Benchmark and choose a strength value with acceptable latency |
| Two encode calls on the same password produce different output | This is expected behavior from the random salt | Always compare through matches rather than comparing hash strings directly |
| An old hash fails to verify after switching encoders entirely | The stored hash lost its bcrypt prefix under DelegatingPasswordEncoder | Keep the original prefix intact when migrating storage |

> **Note**
> 
> Different hash output for the same password across two encode calls is normal and expected. Never compare hash strings directly for equality.

---

## 12. Testing Performance & Security

### Testing

Test that matches accepts the correct password and rejects an incorrect one across multiple encode calls.

### Performance

Each additional cost factor increment roughly doubles computation time so measure login latency carefully before raising strength in production.

### Security

Never lower the cost factor to improve login speed since that directly weakens resistance against brute force attacks.

---

## 13. Best Practices

- Use bcrypt as the default hashing algorithm unless a specific compliance requirement says otherwise
- Choose a cost factor that balances security with acceptable login latency
- Never compare bcrypt hash strings directly instead of calling matches
- Keep the algorithm prefix intact when using DelegatingPasswordEncoder
- Revisit the cost factor periodically as hardware capability grows

### Key Takeaway

1. BCrypt embeds a random salt and a tunable cost factor directly in its hash output
2. BCryptPasswordEncoder implements PasswordEncoder using this algorithm
3. A higher cost factor slows down both legitimate logins and brute force attempts
4. Bcrypt only processes the first 72 bytes of the input password

