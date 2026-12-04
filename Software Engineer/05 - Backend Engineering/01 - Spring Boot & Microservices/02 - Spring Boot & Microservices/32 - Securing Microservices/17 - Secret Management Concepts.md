# Secret Management Concepts

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-secret-management-concepts

*Secret management protects the passwords and keys services depend on since a config file committed to source control never stays private for long.*

![Secure headers covered browser enforced protection rules while secret management protects the passwords and keys services depend on since a config file committed to source control never stays private for long](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415861089-798575084.png)

---

## 1. What is Secret Management?

A secret store holds passwords keys and tokens separate from code.

Services fetch secrets at startup or runtime rather than reading source files.

Access to the secret store is itself authenticated and audited.

> 💡 **Definition**
> 
> Secret management is the practice where a secret store holds passwords keys and tokens separate from code services fetch secrets at startup or runtime rather than reading source files and access to the secret store is itself authenticated and audited.

---

## 2. Why Secret Management Matters

Hardcoding secrets directly into configuration files in source control exposes every secret to anyone with repository access past or present.

Storing secrets in a dedicated secret manager instead keeps secrets out of source control entirely and audits every access.

### What A Dedicated Secret Manager Provides

- Secrets kept completely out of source control history
- An audit trail of every read and write against a secret
- Centralized rotation without touching application code
- Fine grained access control over which service can read which secret

---

## 3. Analogy: A Household Safe

Picture a household safe that holds spare keys instead of leaving them under the mat where anyone can check under a welcome mat within seconds and a real safe requires its own combination known to only a few people.

> 💡 **Analogy**
> 
> A household safe that holds spare keys instead of leaving them under the mat has anyone check under a welcome mat within seconds. A real safe requires its own combination known to only a few people before it opens. A secret manager gives an organization that same safe instead of leaving credentials under a metaphorical mat.

![A household safe that holds spare keys instead of leaving them under the mat where anyone can check under a welcome mat within seconds and a real safe requires its own combination known to only a few people](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415861812-813953725.png)

---

## 4. Core Concepts

A few core ideas define exactly how secret management behaves.

### 4.1 A Separate Secret Store

A secret store holds passwords keys and tokens separate from code.

### 4.2 Fetching Not Embedding

Services fetch secrets at startup or runtime rather than reading source files.

### 4.3 Authenticated Access

Access to the secret store is itself authenticated and audited.

![Core secret management ideas including a secret store holds passwords keys and tokens separate from code services fetch secrets at startup or runtime rather than reading source files and access to the secret store is itself authenticated and audited](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415862395-620892466.png)

---

## 5. How It Works

A service authenticates to the secret store itself before it can read any of the credentials it needs to run.

1. A secret such as a database password is written into a secret store
2. A service starts up and authenticates to the secret store itself
3. The service fetches only the secrets it is authorized to read
4. The secret is used in memory and never written to any config file

![Secret such as a database password being written into a secret store a service starting up and authenticating to the secret store itself the service fetching only the secrets it is authorized to read and the secret being used in memory and never written to any config file](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415863057-494515561.png)

---

## 6. Architecture & Components

A secret manager sits between services and their credentials as a controlled access point.

- A centralized secret store such as Vault or a cloud provider equivalent
- Per service identities used to authenticate to the secret store
- Fine grained access policies scoping which secrets each service can read
- An audit log recording every access to every secret

| Secret Storage Choice | Tradeoff |
|---|---|
| Hardcoding secrets directly into configuration files in source control | Exposes every secret to anyone with repository access past or present |
| Storing secrets in a dedicated secret manager instead | Keeps secrets out of source control entirely and audits every access |

---

## 7. Setup & Configuration

Fetching a secret from Vault at startup needs only a URI pointing Spring Cloud Vault at the secret store.

**yaml**

```yaml
spring:
  cloud:
    vault:
      uri: https://vault.internal:8200
      authentication: token
```

This exact configuration lets the service fetch secrets from Vault at startup rather than reading them from a local file.

---

## 8. Basic Implementation

Referencing a fetched secret in application configuration is a common way to consume a database password without hardcoding it.

**yaml**

```yaml
spring:
  datasource:
    password: ${secret/database/password}
```

This exact reference pulls the database password from the secret store at startup rather than storing it directly in configuration.

---

## 9. Advanced Concepts

Choosing hardcoded secrets versus a dedicated secret manager changes how exposed credentials are if source control is ever compromised.

### 9.1 Hardcoded Secrets

Hardcoding secrets directly into configuration files in source control exposes every secret to anyone with repository access past or present.

### 9.2 A Dedicated Secret Manager

Storing secrets in a dedicated secret manager instead keeps secrets out of source control entirely and audits every access.

![Hardcoding secrets directly into configuration files in source control exposing every secret to anyone with repository access past or present compared to storing secrets in a dedicated secret manager instead which keeps secrets out of source control entirely and audits every access](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415863697-261443929.png)

---

## 10. Practical / Real-World Usage

Rotating a password after an employee departure shows exactly how centralized secret management avoids touching every service individually.

- A database password needs to rotate after an employee offboarding
- An admin updates the secret once inside the central secret manager
- Every service that reads the secret picks up the new value automatically
- No service code or deployment had to change for the rotation

![Database password needing to rotate after an employee offboarding an admin updating the secret once inside the central secret manager and every service that reads the secret picking up the new value automatically](../images/spring-boot-microservices-a-to-z-secret-management-concepts/1788415864327-216306811.png)

---

## 11. Error Handling & Troubleshooting

Most secret management issues trace back to missing access policies a stale cached secret or a service still reading a local config file.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service cannot start because it cannot fetch a secret | The service lacks an access policy for that secret path | Grant the service an access policy for the needed secret |
| A rotated secret does not take effect for a running service | The service cached the old secret value at startup only | Support secret refresh or restart the service after rotation |
| A secret was found hardcoded in a configuration file | An old configuration predates the secret manager migration | Migrate the hardcoded value into the secret manager and remove it |
| Audit logs show unexpected access to a sensitive secret | An access policy is broader than the service needs | Narrow the access policy to only the paths that service needs |

> **Note**
> 
> Secret management only protects credentials when every service is fully migrated off hardcoded configuration values.

---

## 12. Testing Performance & Security

### Testing

Verify a service without the correct access policy cannot fetch a secret it should not have access to.

### Performance

Fetching secrets once at startup and caching them in memory keeps runtime overhead minimal.

### Security

Never log secret values even for debugging since logs are often retained and searched far more broadly than expected.

---

## 13. Best Practices

- Keep secrets out of source control entirely without exception
- Grant access policies narrowly scoped to what each service needs
- Rotate secrets regularly and after any personnel change
- Never log secret values even during debugging
- Audit secret access regularly to catch unexpected broad access

### Key Takeaway

1. Secret management keeps credentials out of source control
2. A dedicated secret manager centralizes rotation and access control
3. Every access to a secret should be authenticated and audited
4. The next topic covers certificate based authentication in detail

