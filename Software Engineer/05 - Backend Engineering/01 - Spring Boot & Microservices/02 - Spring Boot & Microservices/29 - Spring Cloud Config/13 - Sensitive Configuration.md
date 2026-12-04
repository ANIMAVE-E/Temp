# Sensitive Configuration

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-sensitive-configuration

*Sensitive configuration focuses on values that need protection on their own since a password or api key deserves more care than a port number even inside an already secured configuration source.*

![Configuration security covered protecting the server and transport while sensitive configuration focuses on values that need protection on their own since a password or api key deserves more care than a port number](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242588623-180971138.png)

---

## 1. What is Sensitive Configuration?

Secrets can be encrypted before ever entering the repository.

Config Server can decrypt values on the way out to authorized clients.

A dedicated secrets store can replace repository storage entirely.

> 💡 **Definition**
> 
> Sensitive configuration is the subset of settings such as passwords and api keys that get extra protection through encryption before storage or through a dedicated secrets store rather than sitting alongside ordinary settings in plain text.

---

## 2. Why Sensitive Configuration Matters

Storing passwords and api keys as plain text in the repository leaves secrets exposed to anyone with repository read access.

Encrypting secrets or using a dedicated secrets store instead keeps the raw values hidden even from those who can read the repository.

### What Protecting Sensitive Values Provides

- Secrets that stay hidden even from repository readers
- A smaller blast radius if repository access is ever compromised
- Compliance with common security requirements around secret storage
- Clear separation between ordinary settings and values needing extra care

---

## 3. Analogy: A Sealed Envelope In A Locked Cabinet

Picture a sealed envelope inside an already locked filing cabinet where the cabinet alone is not considered enough for the most sensitive documents and those documents get an extra sealed envelope inside the cabinet.

> 💡 **Analogy**
> 
> A sealed envelope inside an already locked filing cabinet has the cabinet alone not considered enough for the most sensitive documents. Those documents get an extra sealed envelope inside the cabinet for another layer of protection. Sensitive configuration adds that same extra layer on top of a secured repository.

![A sealed envelope inside an already locked filing cabinet where the cabinet alone is not considered enough for the most sensitive documents and those documents get an extra sealed envelope inside the cabinet](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242589182-820764493.png)

---

## 4. Core Concepts

A few core ideas define exactly how sensitive configuration gets extra protection.

### 4.1 Encryption Before Storage

Secrets can be encrypted before ever entering the repository.

### 4.2 Decryption On The Way Out

Config Server can decrypt values on the way out to authorized clients.

### 4.3 Dedicated Secrets Stores

A dedicated secrets store can replace repository storage entirely.

![Core sensitive configuration ideas including secrets can be encrypted before ever entering the repository config server can decrypt values on the way out to authorized clients and a dedicated secrets store can replace repository storage entirely](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242589754-74283950.png)

---

## 5. How It Works

Encryption and decryption bracket the secret's entire lifecycle in the configuration flow.

1. A secret is encrypted using Config Server's encrypt endpoint
2. The encrypted value is committed to the repository instead of plain text
3. Config Server decrypts it automatically when serving an authorized request
4. The consuming service receives the real value over an encrypted connection

![Secret being encrypted using config server's encrypt endpoint the encrypted value being committed to the repository instead of plain text config server decrypting it automatically when serving an authorized request and the consuming service receiving the real value over an encrypted connection](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242590336-309117503.png)

---

## 6. Architecture & Components

Sensitive configuration adds an encryption layer or an alternative store on top of standard repository based settings.

- An encryption key held by Config Server for encrypt and decrypt operations
- Encrypted value markers stored in place of plain text secrets
- Optional integration with a dedicated secrets manager such as Vault
- Access controls limiting who can trigger encryption or decryption

| Secret Storage | Tradeoff |
|---|---|
| Storing passwords and api keys as plain text in the repository | Leaves secrets exposed to anyone with repository read access |
| Encrypting secrets or using a dedicated secrets store instead | Keeps the raw values hidden even from those who can read the repository |

---

## 7. Setup & Configuration

An encryption key configured on Config Server enables the encrypt and decrypt endpoints.

**yaml**

```yaml
encrypt:
  key: '${CONFIG_SERVER_ENCRYPT_KEY}'
```

This exact configuration lets Config Server encrypt values before storage and decrypt them automatically for authorized clients.

---

## 8. Basic Implementation

An encrypted value stored in the repository is marked with a recognizable prefix.

**yaml**

```yaml
database:
  password: '{cipher}AQBx8kL9...encryptedvaluehere'
```

This exact entry never exposes the plain text password since Config Server only decrypts it when serving an authorized request.

---

## 9. Advanced Concepts

Choosing plain text secrets versus encrypted or vault backed secrets dramatically affects exposure if repository access is ever compromised.

### 9.1 Plain Text Secrets

Storing passwords and api keys as plain text in the repository leaves secrets exposed to anyone with repository read access.

### 9.2 Encrypted Or Vault Backed Secrets

Encrypting secrets or using a dedicated secrets store instead keeps the raw values hidden even from those who can read the repository.

![Storing passwords and api keys as plain text in the repository leaving secrets exposed to anyone with repository read access compared to encrypting secrets or using a dedicated secrets store instead keeping the raw values hidden even from those who can read the repository](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242590918-399533299.png)

---

## 10. Practical / Real-World Usage

A database password needing to live in the repository shows exactly how encryption protects it in place.

- A database password needs to live in the shared configuration repository
- The team encrypts it through Config Server before committing the file
- Anyone browsing the repository sees only cipher text never the password
- Only Config Server with the correct key can decrypt it for real use

![Database password needing to live in the shared configuration repository with the team encrypting it through config server before committing the file so anyone browsing the repository sees only cipher text never the password](../images/spring-boot-microservices-a-to-z-sensitive-configuration/1788242591481-328908740.png)

---

## 11. Error Handling & Troubleshooting

Most sensitive configuration issues trace back to a missing encryption key or a secret committed before encryption.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service receives cipher text instead of the real value | The encryption key was missing or mismatched on Config Server | Verify the same encryption key is configured consistently |
| A plain text secret was committed by mistake | Encryption was skipped before the value entered the repository | Rotate the exposed secret and re-encrypt it before recommitting |
| Decryption fails intermittently | Multiple Config Server instances use different encryption keys | Ensure every Config Server instance shares the same encryption key |
| A secrets store integration fails to resolve values | Credentials for the secrets store are missing or expired | Verify and refresh credentials used to reach the secrets store |

> **Note**
> 
> Sensitive configuration only protects a secret when encryption happens before the value ever reaches the repository rather than being added as an afterthought.

---

## 12. Testing Performance & Security

### Testing

Verify an encrypted value in the repository decrypts correctly for an authorized client and stays unreadable otherwise.

### Performance

Encryption and decryption add a small per request cost that is well worth the protection secrets receive in return.

### Security

The encryption key itself becomes a sensitive value and needs protection at least as strong as the secrets it guards.

---

## 13. Best Practices

- Encrypt every secret before it ever enters the configuration repository
- Protect the encryption key with the same rigor as the secrets it guards
- Consider a dedicated secrets store for high value credentials
- Rotate any secret that was ever accidentally committed in plain text
- Audit the repository periodically for unencrypted sensitive values

### Key Takeaway

1. Sensitive configuration protects secrets beyond general configuration security
2. Encryption before storage keeps repository readers from seeing raw values
3. A dedicated secrets store is a valid alternative to repository based encryption
4. The next topic on high availability protects the config source itself from downtime

