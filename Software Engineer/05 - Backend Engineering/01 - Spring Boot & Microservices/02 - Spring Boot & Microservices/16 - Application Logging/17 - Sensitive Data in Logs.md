# Sensitive Data in Logs

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-sensitive-data-in-logs

*Sensitive data in logs is a recurring risk across every logging practice covered earlier in this module and demands deliberate masking before any value reaches a log statement.*

![A raw sensitive value with masking applied before logging producing a safe redacted log entry](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104797521-143753022.png)

---

## 1. What is Sensitive Data in Logs?

Sensitive data in logs refers to passwords tokens personal identifying information and financial details that accidentally end up in log output.

This risk was flagged repeatedly across earlier topics in this module including exception logging HTTP request logging and database operation logging.

Once sensitive data reaches a log entry it typically persists in log storage far longer and far more broadly than the original request ever did.

Preventing this requires deliberate masking rather than trusting that sensitive fields will simply never appear by accident.

> 💡 **Definition**
> 
> Sensitive data in logs refers to passwords tokens personal information or financial details that unintentionally appear in log output and must be masked before logging.

---

## 2. Why Sensitive Data in Logs Matters

Log storage is often accessible to a much wider group of people than the original request data ever was.

A single accidental log line can turn a minor implementation detail into a genuine data exposure incident.

### Why This Deserves Deliberate Attention

- Log storage often has broader access than production databases
- Logs frequently get exported forwarded and retained far longer than expected
- A single accidental log line can expose data across every environment it touches
- Compliance requirements around personal and financial data apply to logs too

---

## 3. Analogy: A Redacted Government Document

Think of masking sensitive log data like preparing a classified government document for public release where black bars cover the sensitive sections while the rest of the document stays fully readable.

> 💡 **Analogy**
> 
> A document released without redaction exposes everything including details that were never meant to be public. A properly redacted document keeps the useful context readable while hiding only the sensitive parts. Log masking plays that exact same role.

![A classified document prepared for public release with black bars covering sensitive sections while the rest stays readable](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104798090-789932950.png)

---

## 4. Core Concepts

A handful of categories account for most sensitive data risk in logs.

### 4.1 Credentials

Passwords tokens and API keys must never appear in plain text in any log entry.

### 4.2 Personal Identifying Information

Names addresses and identifiers tied to a specific individual require careful handling before logging.

### 4.3 Financial Data

Card numbers and account details carry strict compliance requirements around how they may be stored or logged.

![Common sensitive categories including credentials personal identifying information and financial data](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104798726-343900885.png)

---

## 5. How It Works

A masking converter or filter intercepts log statements before they reach final output.

1. A log statement is called somewhere in the application with an object or value
2. A masking converter or filter is applied automatically before output
3. Fields recognized as sensitive are replaced with asterisks or a fixed placeholder
4. The rest of the entry remains unchanged and fully useful for diagnosis

![A log statement passed through a masking converter that replaces sensitive fields with asterisks while the rest of the entry stays unchanged](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104799310-251015880.png)

---

## 6. Architecture & Components

Masking integrates at multiple points across the logging pipeline earlier in this module.

- A custom Logback converter that masks recognized patterns in the output
- Explicit field selection in structured logging rather than logging entire objects
- Review of bound parameters in the database operations topic
- Review of request bodies in the HTTP request logging topic

| Field Type | Recommended Handling |
|---|---|
| Password | Never logged in any form |
| Card number | Masked to only the last few digits |
| Email address | Logged only when needed for diagnosis |

---

## 7. Setup & Configuration

A custom Logback pattern converter can mask a recognized field pattern automatically.

**java**

```java
public class CardNumberMaskingConverter extends ClassicConverter { public String convert(ILoggingEvent event) { return event.getFormattedMessage().replaceAll("\\d{12}(\\d{4})", "************$1"); }
}
```

This converter automatically masks any recognized card number pattern in the formatted message before it is written to output.

---

## 8. Basic Implementation

Explicit field selection avoids logging an entire object that might contain hidden sensitive fields.

**java**

```java
log.info("Login attempt for username {}", loginRequest.getUsername());
```

This logs only the username explicitly rather than the entire login request object which would also expose the raw password field.

---

## 9. Advanced Concepts

The single most common mistake is logging an entire object rather than deliberately chosen fields.

### 9.1 The toString Trap

Logging an entire object through its default toString representation frequently exposes hidden sensitive fields the developer never intended to log.

### 9.2 Explicit Field Selection

Deliberately selecting only the fields that are safe to log avoids this trap entirely as shown in the basic implementation.

![An entire object logged via toString exposing hidden sensitive fields compared to explicit field selection logging only safe fields](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104799908-518795206.png)

---

## 10. Practical / Real-World Usage

A login request shows exactly how selective logging protects a sensitive field.

- A login request arrives containing both a username and a password field
- The password field is recognized as sensitive and never appears in any log
- The username remains visible since it is safe and useful for debugging
- The resulting log entry stays diagnostically useful without exposing the password

![A login request with the password field masked before any log statement while the username remains visible for debugging](../images/spring-boot-microservices-a-to-z-sensitive-data-in-logs/1788104800491-119758231.png)

---

## 11. Error Handling & Troubleshooting

Most sensitive data leaks come from convenience shortcuts taken under time pressure.

| Problem | Likely Cause | Fix |
|---|---|---|
| A password appears in plain text in the logs | An entire request object was logged via toString | Use explicit field selection as shown earlier |
| A card number appears unmasked | No masking converter was applied to that log path | Add a masking converter as covered in the setup section |
| Bound query parameters expose sensitive data | Database operation logging was enabled without reviewing parameters | Review parameters as covered in the database operations topic |
| A new sensitive field leaks after a schema change | No process reviews new fields for sensitivity before logging | Review new fields against the sensitive categories covered earlier |

> **Note**
> 
> Never log an entire object through its default toString representation. Explicitly choose only the fields that are safe to log.

---

## 12. Testing Performance & Security

### Testing

Deliberately test with realistic sensitive values to verify masking rules catch them before output.

### Performance

Masking a small number of recognized fields adds negligible overhead compared to the risk it prevents.

### Security

This entire topic is fundamentally a security practice tying together every logging topic covered earlier in this module.

---

## 13. Best Practices

- Never log passwords tokens or API keys in any form
- Prefer explicit field selection over logging entire objects
- Mask card numbers and other financial identifiers before logging
- Review database operation and HTTP request logging for hidden sensitive data
- Treat any new field as sensitive until deliberately reviewed and cleared

### Key Takeaway

1. Sensitive data in logs is a recurring risk across nearly every logging practice
2. Explicit field selection avoids accidentally logging an entire sensitive object
3. Masking converters and filters catch recognized sensitive patterns automatically
4. This discipline ties directly back to every earlier topic in this module

