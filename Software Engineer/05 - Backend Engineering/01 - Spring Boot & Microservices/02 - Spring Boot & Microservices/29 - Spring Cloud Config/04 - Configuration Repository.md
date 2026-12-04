# Configuration Repository

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-configuration-repository

*The configuration repository is where all of those settings physically live and Config Server reads directly from that backing store instead of holding any configuration data itself.*

![Config client covered how a single service fetches its own settings while the configuration repository is where all of those settings physically live since config server reads directly from that backing store](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241527115-419274616.png)

---

## 1. What is a Configuration Repository?

Files are organized by application name and profile.

A naming convention lets Config Server match requests to files.

The repository can live on git a vault or even a local filesystem.

> 💡 **Definition**
> 
> A configuration repository is the backing store organized by application name and profile that Config Server reads from and can be a git repository a secrets vault or a plain local filesystem.

---

## 2. Why Configuration Repository Structure Matters

Scattering settings across files with no consistent naming pattern makes it hard for Config Server or humans to find the right file.

Following the standard application name profile convention instead lets both Config Server and humans locate settings predictably.

### What A Well Organized Repository Provides

- Predictable file lookup for Config Server on every request
- Easy navigation for engineers reviewing or editing settings
- A clean separation between shared defaults and per profile overrides
- Fewer mistakes from files that are hard to locate or match

---

## 3. Analogy: A Filing Cabinet

Picture a filing cabinet holding every department's official forms where each drawer is organized by department and form type and staff pull exactly the form they need without searching everywhere.

> 💡 **Analogy**
> 
> A filing cabinet holding every department's official forms has each drawer organized by department and form type. Staff pull exactly the form they need without searching everywhere in the building. A configuration repository organizes settings that same predictable way.

![A filing cabinet holding every department's official forms where each drawer is organized by department and form type and staff pull exactly the form they need without searching everywhere](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241527685-782781584.png)

---

## 4. Core Concepts

A few core ideas define exactly how a configuration repository is structured.

### 4.1 Organization By Name And Profile

Files are organized by application name and profile.

### 4.2 Naming Conventions

A naming convention lets Config Server match requests to files.

### 4.3 Flexible Backing Stores

The repository can live on git a vault or even a local filesystem.

![Core configuration repository ideas including files are organized by application name and profile a naming convention lets config server match requests to files and the repository can live on git a vault or even a local filesystem](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241528258-502790110.png)

---

## 5. How It Works

File matching and merging happen on every request Config Server receives.

1. A Config Server receives a request for an application and profile
2. It looks for files matching that naming pattern in the repository
3. Matching files are read and merged in defined priority order
4. The merged result is returned as the service's full configuration

![Config server receiving a request for an application and profile it looking for files matching that naming pattern in the repository matching files being read and merged in defined priority order and the merged result being returned as the service's full configuration](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241528819-746922847.png)

---

## 6. Architecture & Components

A configuration repository follows a standard layout Config Server expects by default.

- A base file named after the application holding shared defaults
- Profile specific files layered on top of that base file
- A shared application file holding settings common to every service
- A defined merge priority when multiple matching files exist

| Repository Organization | Tradeoff |
|---|---|
| Scattering settings across files with no consistent naming pattern | Makes it hard for Config Server or humans to find the right file |
| Following the standard application name profile convention instead | Lets both Config Server and humans locate settings predictably |

---

## 7. Setup & Configuration

A base file and a profile specific file together demonstrate the standard naming convention.

**yaml**

```yaml
# order-service.yaml
server:
  port: 8081
database:
  pool-size: 10
```

This exact file holds defaults for order-service that every profile inherits unless a profile specific file overrides them.

---

## 8. Basic Implementation

A production specific file overrides selected values from the base file.

**yaml**

```yaml
# order-service-prod.yaml
database:
  pool-size: 50
```

This exact file raises the connection pool size for production while every other setting still comes from the base file.

---

## 9. Advanced Concepts

Choosing scattered files versus a consistent naming convention dramatically affects how maintainable a growing repository stays.

### 9.1 Scattered Files

Scattering settings across files with no consistent naming pattern makes it hard for Config Server or humans to find the right file.

### 9.2 A Consistent Convention

Following the standard application name profile convention instead lets both Config Server and humans locate settings predictably.

![Scattering settings across files with no consistent naming pattern making it hard for config server or humans to find the right file compared to following the standard application name profile convention instead letting both config server and humans locate settings predictably](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241529402-787601466.png)

---

## 10. Practical / Real-World Usage

A platform separating base and production files shows exactly how layered configuration files work together.

- A platform stores order-service.yaml and order-service-prod.yaml
- The base file holds shared defaults and the profile file holds overrides
- Production instances automatically receive the merged result of both
- Non production profiles simply skip the production specific overrides

![Platform storing order service yaml and order service prod yaml with the base file holding shared defaults and the profile file holding overrides so production instances automatically receive the merged result of both](../images/spring-boot-microservices-a-to-z-configuration-repository/1788241529952-576627004.png)

---

## 11. Error Handling & Troubleshooting

Most configuration repository issues trace back to naming that does not match what Config Server expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service receives no settings at all | No file in the repository matches its application name | Verify the file naming matches the exact application name |
| Profile specific overrides never apply | The profile file name does not match the active profile | Confirm the profile file suffix matches the active profile exactly |
| Two files unexpectedly conflict | Merge priority between shared and application specific files was misunderstood | Review the documented merge priority for overlapping settings |
| A newly added file is never picked up | The repository has not been refreshed or the change was not committed | Verify the change was committed and the repository was refreshed |

> **Note**
> 
> A configuration repository stays useful only when its naming convention is followed consistently across every application added to the platform.

---

## 12. Testing Performance & Security

### Testing

Verify a request for a given application and profile returns the correctly merged set of settings.

### Performance

Repository reads happen only when Config Server processes a request so file organization has little runtime performance impact.

### Security

Access to the configuration repository should be restricted since it can hold connection strings and other sensitive values.

---

## 13. Best Practices

- Follow the standard application name and profile naming convention
- Keep shared defaults separate from profile specific overrides
- Document the repository layout for engineers who add new services
- Restrict repository access to trusted operators and services
- Review merge priority carefully when overlapping files are involved

### Key Takeaway

1. The configuration repository is the physical backing store Config Server reads from
2. Consistent naming by application name and profile keeps it predictable
3. Base and profile specific files merge together to form the final settings
4. It is the foundation every later topic in this module about profiles and refresh builds on

