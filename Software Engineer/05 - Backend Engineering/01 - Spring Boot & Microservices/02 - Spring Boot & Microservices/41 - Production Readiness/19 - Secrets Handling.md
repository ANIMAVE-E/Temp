# Secrets Handling

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-secrets-handling

*Secrets handling is the discipline of keeping passwords tokens and keys out of source control while still making them available to a running Spring Boot application.*

![A secret store injecting a value at runtime so the application never sees plaintext committed to git](../images/spring-boot-microservices-a-to-z-secrets-handling/1788694586946-42047630.png)

---

## 1. What is Secrets Handling?

A secret is any value such as a database password or an API key that would cause real harm if it leaked.

Secrets handling keeps those values out of application.yml and out of git entirely.

Instead secrets flow in through environment variables mounted files or a dedicated secrets manager at deploy time.

This builds directly on the externalized configuration covered in the previous topic since secrets are usually the one category of value that should never live alongside ordinary configuration.

It also ties back to the connection pool configuration covered earlier in this module since a database password is one of the most common secrets a service needs.

> 💡 **Definition**
> 
> Secrets handling is the practice of storing and delivering sensitive values like passwords and keys to a running application without ever committing them to source control.

---

## 2. Why Secrets Handling Matters

A secret committed to git remains recoverable from history forever even after the file is later deleted.

A leaked database password or API key can lead directly to a serious security incident.

### What Secrets Handling Provides

- A clean separation between source code and sensitive values
- Centralized rotation of a credential without touching application code
- Reduced blast radius if a single environment is compromised
- An audit trail of who accessed which secret and when

---

## 3. Analogy: A Bank Vault Key Given Only To Authorized Tellers

Think of secrets handling like a bank that never lets a vault key sit out on a public counter.

> 💡 **Analogy**
> 
> A bank does not print its vault combination in the employee handbook that sits on a shelf anyone can browse. Instead the combination lives in a controlled system and only an authorized teller receives temporary access exactly when it is needed. If a teller leaves the bank that access is revoked immediately without changing the vault itself. Secrets handling treats a database password or an API key with that exact same care instead of writing it into a file that ends up committed to source control.

![A vault combination being checked against teller authorization leading to temporary access being granted](../images/spring-boot-microservices-a-to-z-secrets-handling/1788694587578-909794282.png)

---

## 4. Core Concepts

A handful of delivery mechanisms cover the majority of real world secrets handling.

### 4.1 Environment Variables

A deployment platform can inject a secret as an environment variable that a property placeholder like ${DB_PASSWORD} then resolves.

### 4.2 Kubernetes Secrets

Kubernetes can mount a secret as a file or expose it as an environment variable to a container without it ever appearing in the container image.

### 4.3 Spring Cloud Vault

This integration pulls dynamic short lived credentials directly from HashiCorp Vault at runtime instead of relying on a static long lived value.

### 4.4 Placeholder Resolution

Spring Boot resolves a property value like ${DB_PASSWORD} from the environment automatically without any secret ever being written into a property file.

---

## 5. How It Works

A typical secrets flow keeps the sensitive value entirely outside the application's own packaged artifact.

1. A secret is stored in a dedicated system such as a Kubernetes Secret or a Vault instance
2. The deployment platform injects that secret into the container as an environment variable or a mounted file at startup
3. The application's property file references a placeholder rather than a literal value
4. Spring Boot resolves the placeholder from the environment when the property is bound
5. The application uses the resolved value without the raw secret ever touching git

---

## 6. Architecture & Components

Several pieces work together to keep a secret safe from the moment it is created to the moment it is used.

- A dedicated secrets store such as Kubernetes Secrets or HashiCorp Vault
- The deployment platform responsible for injecting secrets at container startup
- Placeholder syntax in property files referencing environment variables
- Access controls limiting exactly which services can read which secret

| Mechanism | Rotation Difficulty | Typical Use |
|---|---|---|
| Plain environment variable | Requires a redeploy to change | Simple setups with infrequent rotation |
| Kubernetes Secret | Can be updated without rebuilding the image | Standard Kubernetes deployments |
| Spring Cloud Vault | Supports automatic short lived credential rotation | Higher security requirements with dynamic secrets |

---

## 7. Setup & Configuration

A property file references only a placeholder and never a literal secret value.

**yaml**

```yaml
spring:
  datasource:
    url: jdbc:postgresql://db:5432/orders
    username: orders_app
    password: ${DB_PASSWORD}
```

---

## 8. Basic Implementation

A Kubernetes deployment manifest injects the same secret as an environment variable at container startup.

**yaml**

```yaml
env:
  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: orders-db-credentials
        key: password
```

The application never needs to know where the value came from since Spring Boot simply resolves it from the environment like any other property.

---

## 9. Advanced Concepts

Two refinements matter once secrets handling needs to scale across a real production system.

### 9.1 Dynamic Short Lived Credentials

Vault can issue a database credential that automatically expires after a short window which limits the damage from a leaked value dramatically.

### 9.2 Secret Scanning In CI

A pipeline can scan every commit for accidental secret exposure and reject the commit before it ever merges.

---

## 10. Practical / Real-World Usage

A team rotates a compromised database credential without touching a single line of application code.

- A credential is suspected of being exposed through a misconfigured log statement
- An operator rotates the value directly inside the Kubernetes Secret
- The next deployment or a controlled restart picks up the new value automatically
- The application never needed a code change since it only ever referenced a placeholder

---

## 11. Error Handling & Troubleshooting

Secrets problems tend to surface either as an authentication failure or a security incident depending on what went wrong.

| Problem | Likely Cause | Fix |
|---|---|---|
| The application fails to authenticate against the database | The injected secret value is missing or stale | Verify the Secret or Vault entry holds the current correct value |
| A secret appears in application logs | The value was accidentally logged during debugging | Remove the log statement and rotate the exposed credential immediately |
| A secret is found committed in git history | A property file with a literal value was committed at some point | Rotate the credential immediately and remove it from version control |

> **Note**
> 
> Rotation is not optional after any suspected exposure. Removing a secret from a file does nothing to protect it once it has already been committed to git history.

---

## 12. Testing Performance & Security

### Testing

Use a fake placeholder value in test environments and never point a test suite at a real production secret.

### Performance

Dynamic credential fetching from a system like Vault adds a small startup cost but negligible ongoing overhead once cached appropriately.

### Security

Never log a resolved secret value even at DEBUG level and never print it as part of a startup banner.

---

## 13. Best Practices

- Never commit a literal secret value to any property file or source file
- Reference secrets through placeholders resolved from the environment
- Prefer a dedicated secrets manager over plain environment variables where rotation matters
- Scan commits in CI for accidentally exposed secrets
- Rotate a credential immediately after any suspected exposure

### Key Takeaway

1. Secrets handling keeps sensitive values out of source control entirely
2. Environment variables Kubernetes Secrets and Vault are the common delivery mechanisms
3. Placeholder resolution lets application code stay unaware of where a value actually came from
4. Immediate rotation after any suspected exposure limits the damage of a leak

