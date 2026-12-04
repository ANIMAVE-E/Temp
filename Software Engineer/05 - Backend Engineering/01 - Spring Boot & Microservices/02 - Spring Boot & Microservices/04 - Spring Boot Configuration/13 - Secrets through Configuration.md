# Secrets through Configuration

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-secrets-through-configuration

*Both the custom properties and environment variables topics ended with the same warning that plain configuration is a poor home for anything sensitive. This topic covers the proper way to hand a database password an API key or any other secret to a Spring Boot application.*

![A secret manager supplying a value to the application at runtime without that value ever appearing in git](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347124-961916246.png)

---

## 1. What is Secrets through Configuration?

Secrets through configuration is the set of patterns used to supply sensitive values like passwords tokens and keys to an application without ever writing them directly into a properties file that gets committed to source control.

The same PropertySource and Environment mechanics covered throughout this module still apply here. What changes is where the raw secret value lives before it ever reaches that Environment.

> 💡 **Definition**
> 
> Secrets through configuration means supplying sensitive values to an application at runtime through a mechanism such as a mounted secret file or an external secret manager rather than a plain properties file that could end up committed to source control.

---

## 2. Why Do We Need This?

A password sitting in application.properties looks harmless right up until that file gets committed accidentally or a repository turns out to be less private than everyone assumed.

### 2.1 What Goes Wrong Without This

- A secret committed to git history stays recoverable forever even after the file is later deleted
- Anyone with repository access gains that same secret whether they needed it or not
- A leaked credential often cannot simply be changed since dozens of services might already depend on the old value
- Compliance requirements in many industries explicitly forbid secrets living in plain source controlled files

### 2.2 The Core Principle

A secret should exist in as few places as possible and none of those places should be a source repository. Every pattern in this topic exists purely to serve that one principle.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Desk Drawer Versus A Bank Vault**
> 
> A desk drawer holds valuables but anyone walking past the desk can open it. Nothing stops unauthorized access beyond simple convenience. A bank vault holds the exact same kind of valuables but only under controlled access with logging and real restrictions. A plain properties file is that desk drawer. A dedicated secret manager is the vault every sensitive value deserves.

![A desk drawer anyone can open compared to a bank vault with controlled access only](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347428-321692880.png)

---

## 4. Core Concepts

### 4.1 Plain Environment Variables

Better than a committed file but still visible to anything able to inspect the running process or its environment which makes this an improvement rather than a complete solution.

### 4.2 Mounted Secret Files

Kubernetes and similar platforms can mount a secret as a file inside the container with filesystem permissions controlling exactly who can read it rather than relying on process visibility alone.

### 4.3 External Secret Managers

A dedicated tool like Vault or a cloud provider's secret manager can issue short lived credentials that rotate automatically rather than a single static value that never changes.

| Approach | Where The Secret Lives |
|---|---|
| Committed properties file | Inside source control forever |
| Plain environment variable | In the process environment only |
| Mounted secret file | On a restricted filesystem path |
| External secret manager | Outside the application entirely issued on demand |

![A plain environment variable visible in the process list compared to a mounted secret file with filesystem permissions and a vault issuing dynamic rotated credentials](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347480-121090499.png)

---

## 5. How It Works

Spring Boot has a dedicated way to read secrets mounted as individual files rather than forcing everything through a single properties file or environment variable.

1. Kubernetes mounts a Secret resource as a directory with one file per key
2. spring.config.import with a configtree prefix points Spring Boot at that directory
3. Each file name becomes a property key and each file's content becomes that property's value
4. The resolved property flows into the same Environment as everything else covered in this module

![A Kubernetes Secret mounted as a volume read through spring config import configtree and landing on a bean field](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347625-189850031.png)

---

## 6. Architecture & Components

ConfigTreePropertySource is the concrete implementation behind the configtree import mechanism reading each file in a directory as one property.

An external secret manager sits entirely outside this mechanism and typically issues a short lived credential the application fetches directly through a client library rather than through the Environment at all.

![An application requesting a short lived credential from a vault that automatically expires](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347681-240915427.png)

---

## 7. Setup & Configuration

**properties**

```properties
spring.config.import=optional:configtree:/etc/secrets/
```

A file at /etc/secrets/database-password becomes the property database-password automatically once this import line is present.

---

## 8. Basic Implementation

**java**

```java
@ConfigurationProperties(prefix = "database")
public class DatabaseSecrets { private String password; public void setPassword(String password) { this.password = password; }
}
```

This class binds exactly the same way it would against any other property source. The only difference is that the value behind it came from a mounted file rather than a properties file shipped in the jar.

---

## 9. Advanced Concepts

### 9.1 Dynamic Secret Rotation

A tool like Vault can issue a database credential that automatically expires after a short window forcing the application to fetch a fresh one periodically rather than relying on one value forever.

### 9.2 Encrypted Properties As A Middle Ground

Libraries like Jasypt can store an encrypted value directly inside a properties file with only the decryption key supplied separately which is a reasonable middle ground when a full secret manager is not yet available.

---

## 10. Practical / Real-World Usage

![A database password supplied through a secret manager never committed to git and rotated automatically](../images/spring-boot-microservices-a-to-z-secrets-through-configuration/1787206347813-627632460.png)

- A database password mounted as a Kubernetes Secret rather than baked into a container image
- A third party API key fetched from a cloud secret manager at startup
- A signing key for JWT tokens rotated automatically by a dedicated secrets platform
- A shared credential for a message broker injected the same way across every microservice that needs it

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Application fails to start with a missing property error | The configtree path does not exist or the Secret was never mounted |
| Password contains a trailing newline | A file based secret often carries a newline character that needs trimming |
| Works in one cluster but not another | The Secret resource was never created in the second cluster |
| Credential suddenly stops working | A short lived credential from a vault expired and was never refreshed |

> **Debugging Tip**
> 
> Marking a configtree import as optional avoids a hard startup failure in local development where no mounted secret directory exists while still working correctly once deployed to a real cluster.

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests should use clearly fake throwaway secret values rather than pointing at any real secret manager which keeps test runs fast and avoids any accidental dependency on production credentials.

### 12.2 Performance

Reading a mounted secret file costs one filesystem read at startup. Fetching from an external secret manager adds a network call which is usually cached rather than repeated on every single use.

### 12.3 Security

This entire topic exists purely as a security concern. Restricting who can read a mounted secret file and rotating credentials regularly both meaningfully reduce the damage a single leaked value can cause.

---

## 13. Best Practices

- Never commit a real secret to source control under any circumstance even temporarily
- Prefer a mounted secret file or external secret manager over a plain environment variable when the platform supports it
- Mark configtree imports as optional so local development never breaks without a mounted secret present
- Rotate credentials regularly and prefer a platform that supports short lived dynamic secrets when possible

### Key Takeaway

1. A committed properties file is the worst place a secret can live
2. Mounted secret files and external secret managers both keep the raw value out of source control
3. configtree lets Spring Boot read a mounted secret directory the same way it reads any other property source
4. External secret managers add rotation and access control a static file alone cannot provide

