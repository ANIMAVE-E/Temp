# spring.config.import

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-spring-config-import

*The Secrets through Configuration topic used a configtree import without fully explaining the general mechanism behind it. spring.config.import is that general purpose mechanism and it can pull in far more than just a mounted secrets directory.*

![spring.config.import pulling in an extra file that merges into the Environment](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209117473-319285525.png)

---

## 1. What is spring.config.import?

spring.config.import is the property that tells Spring Boot to pull configuration from an additional location beyond the standard application.properties or application.yml file it already loads automatically.

That additional location can be another local file a directory of mounted secret files or in larger setups an entirely external configuration server.

> 💡 **Definition**
> 
> spring.config.import is the property used inside a base configuration file to pull in one or more additional configuration sources identified by a location prefix such as classpath file configtree or a config server address.

---

## 2. Why Do We Need It?

A single application.properties file works fine for a small project. Larger projects often need configuration to come from more than one place at once.

### 2.1 What Config Import Solves

- Pulling in a shared configuration file every microservice on a team relies on
- Reading a mounted secrets directory exactly as covered in the Secrets through Configuration topic
- Connecting to a centralised configuration server used across an entire organisation
- Splitting one enormous properties file into smaller focused pieces without losing anything

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Attaching An Appendix To A Book**
> 
> A main book covers its core content on its own. An appendix bound into the back adds extra material without anyone needing to rewrite the main chapters at all. spring.config.import attaches that same kind of appendix to the base configuration. The base file stays exactly as it was while the imported source contributes additional content read as one combined whole.

![A main book with an appendix attached forming one combined reading mirroring how config import attaches extra configuration](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209117712-411973176.png)

---

## 4. Core Concepts

Every import location starts with a prefix that tells Spring Boot exactly how to interpret the rest of the value.

| Prefix | What It Points At |
|---|---|
| classpath: | A file bundled inside the jar itself |
| file: | A file on the local filesystem outside the jar |
| configtree: | A directory of mounted files one property per file |
| optional: | Wraps any of the above so a missing source does not fail startup |

![classpath file and configtree prefixes all supporting an optional wrapper](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209117769-721331537.png)

---

## 5. How It Works

1. Spring Boot begins reading the base application.properties or application.yml file
2. A spring.config.import line inside that file is detected during this early reading pass
3. The named prefix is resolved and the target source is located and read
4. Every property from that imported source merges into the same Environment as the base file

![Startup reading the base file resolving an import directive and merging the imported source](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209117865-970947762.png)

---

## 6. Architecture & Components

ConfigDataLocationResolver is the interface behind every supported prefix. Each prefix maps to its own resolver implementation which is exactly why classpath file and configtree all behave differently while sharing one common import mechanism.

![ConfigDataLocationResolver resolving each prefix and loading the matching configuration data](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209117921-60124673.png)

---

## 7. Setup & Configuration

**properties**

```properties
# application.properties
spring.config.import=optional:file:./config/shared-defaults.properties
```

---

## 8. Basic Implementation

**java**

```java
@RestController
public class TeamDefaultsProbe { @Value("${team.support-channel:not-set}") private String supportChannel; @GetMapping("/support-channel") public String getSupportChannel() { return supportChannel; }
}
```

team.support-channel resolves correctly here as long as that key exists somewhere inside the imported shared-defaults.properties file even though it was never defined in the base application.properties at all.

---

## 9. Advanced Concepts

### 9.1 Importing Several Sources At Once

**properties**

```properties
spring.config.import=optional:file:./config/shared.properties,optional:configtree:/etc/secrets/
```

### 9.2 Importing From A Config Server

Larger organisations often run a dedicated configuration server. spring.config.import can point at that server's address so every microservice pulls its configuration from one central place rather than maintaining its own copy.

---

## 10. Practical / Real-World Usage

![A shared team configuration file imported by every service keeping common defaults consistent](../images/spring-boot-microservices-a-to-z-spring-config-import/1787209118037-862326523.png)

- A shared configuration file every microservice on a team imports for common defaults
- A mounted secrets directory imported exactly as covered in the Secrets through Configuration topic
- A central config server import used across dozens of services in a large organisation
- Splitting a growing properties file into smaller topic focused files imported together

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| ConfigDataResourceNotFoundException at startup | The imported location does not exist and optional was never used |
| Imported values never show up | A typo in the prefix or path prevented the resolver from finding anything |
| Local development fails but production works | A file only exists in production and optional was not used to guard it |
| Two imports conflict on the same key | Import order matters just like every other layered source covered in this module |

> **Debugging Tip**
> 
> Wrapping every environment specific import with optional keeps local development from crashing on a source that only exists in a deployed environment.

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests can point spring.config.import at a dedicated test fixture file giving a controlled predictable set of imported values completely separate from any real shared or production source.

### 12.2 Performance

Every import is resolved once during startup which means the ongoing cost during normal request handling is exactly zero regardless of how many sources were imported.

### 12.3 Security

An import pointing at an external config server needs the same access controls as any other sensitive network dependency since it can hand an application values that directly influence its behaviour.

---

## 13. Best Practices

- Use optional for any import that only exists in some environments and not others
- Prefer configtree specifically for mounted secrets as covered in the earlier dedicated topic
- Keep the number of imported sources small enough that tracing a value stays manageable
- Document what each import is expected to provide for whoever maintains the project next

### Key Takeaway

1. spring.config.import pulls configuration in from a location beyond the standard base file
2. classpath file and configtree prefixes each resolve differently through their own ConfigDataLocationResolver
3. optional prevents a missing source from failing startup in environments where it does not exist
4. Multiple sources can be imported together in one comma separated line

