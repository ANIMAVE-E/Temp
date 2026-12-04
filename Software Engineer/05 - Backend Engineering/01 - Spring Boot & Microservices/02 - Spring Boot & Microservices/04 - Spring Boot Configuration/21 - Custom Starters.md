# Custom Starters

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-custom-starters

*Starter Dependencies and Custom Auto Configuration both explained the two halves of this idea separately. This final topic in the module puts them together and walks through building a real custom starter from scratch.*

![A custom starter combining an autoconfigure module and a library jar into one dependency line](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785237-796723218.png)

---

## 1. What is a Custom Starter?

A custom starter is a project's own reusable pairing of an empty dependency descriptor and a dedicated auto configuration module built the exact same way every official Spring Boot starter is built.

Nothing about the mechanism differs from the built in starters covered throughout this course. The only difference is that a team writes and maintains this one rather than the Spring Boot project itself.

> 💡 **Definition**
> 
> A custom starter is a two module pairing consisting of an empty starter dependency and a companion autoconfigure module carrying auto configuration classes that a team builds to give its own reusable functionality the exact same one dependency line experience as any official starter.

---

## 2. Why Do We Need Custom Starters?

Any organisation with more than a handful of Spring Boot services eventually accumulates shared wiring logic that every service copies and pastes independently unless something better exists.

### 2.1 What A Custom Starter Solves

- A shared internal HTTP client configured identically across every microservice
- A common logging or tracing setup every team would otherwise wire by hand
- A standardised security configuration a platform team wants every service to inherit automatically
- Any reusable integration a team maintains once and every consuming project simply gets for free

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Flat Pack Furniture Box**
> 
> A flat pack furniture box contains both the actual parts and the instructions needed to assemble them correctly bundled together as one purchase. Nobody buys the parts and the instructions from two separate places. A custom starter is exactly that box. The starter dependency and its autoconfigure module ship together as one purchase so a consuming project gets both the parts and the assembly instructions in a single dependency line.

![A flat pack box containing both furniture parts and instructions ready to assemble mirroring a starter bundling its dependencies and configuration together](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785617-624911385.png)

---

## 4. Core Concepts

### 4.1 Two Module Structure

A proper custom starter splits into an autoconfigure module carrying the actual auto configuration classes and a thin starter module carrying nothing but dependencies on that autoconfigure module and whatever library it wires.

### 4.2 Naming Convention

The spring-boot-starter prefix is reserved for official Spring Boot starters. A custom starter should place its own name first such as acme-spring-boot-starter to avoid any confusion with an official artifact.

![acme-spring-boot-starter paired with acme-spring-boot-autoconfigure never using the spring-boot-starter prefix](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785677-664671659.png)

---

## 5. How It Works

1. A consuming application adds just the starter dependency
2. That starter transitively pulls in both the autoconfigure module and the underlying library
3. The autoconfigure module's imports file registers its classes into the same mechanism covered earlier in this module
4. Conditions on those classes evaluate and matching beans register exactly like any built in starter

![An app adding the starter pulling in autoconfigure and library registering through the imports file and having conditions evaluated before beans register](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785735-722466654.png)

---

## 6. Architecture & Components

The starter jar stays deliberately empty of code. It exists purely as a dependency aggregator pointing at the autoconfigure jar which in turn depends on the actual library jar doing the real work.

![An empty starter jar depending on an autoconfigure jar which depends on the real library jar](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785793-558872535.png)

---

## 7. Setup & Configuration

**text**

```text
acme-spring-boot-starter/ pom.xml (depends only on autoconfigure and the library) acme-spring-boot-autoconfigure/ pom.xml src/main/java/.../AcmeAutoConfiguration.java src/main/java/.../AcmeProperties.java src/main/resources/META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports
```

---

## 8. Basic Implementation

**java**

```java
@ConfigurationProperties(prefix = "acme.client")
public class AcmeProperties { private String baseUrl = "https://api.acme.internal"; private Duration timeout = Duration.ofSeconds(5);
} @AutoConfiguration
@EnableConfigurationProperties(AcmeProperties.class)
@ConditionalOnClass(AcmeClient.class)
public class AcmeAutoConfiguration { @Bean @ConditionalOnMissingBean public AcmeClient acmeClient(AcmeProperties properties) { return new AcmeClient(properties.getBaseUrl(), properties.getTimeout()); }
}
```

Any consuming application gets a fully configured AcmeClient bean the moment it adds the starter dependency with zero configuration required beyond an optional property override.

---

## 9. Advanced Concepts

### 9.1 Independent Versioning

Splitting the autoconfigure module from the starter lets the underlying library version and the autoconfigure module version evolve independently which matters once a starter gets widely adopted across many teams.

### 9.2 Testing With ApplicationContextRunner

ApplicationContextRunner lets the autoconfigure module verify its own conditional logic in isolation without needing a full consuming application to test against.

---

## 10. Practical / Real-World Usage

![A company internal starter for a shared HTTP client used across every microservice](../images/spring-boot-microservices-a-to-z-custom-starters/1787209785851-234060174.png)

- A shared HTTP client starter every microservice at a company depends on identically
- A standardised logging and tracing starter enforced across an entire platform
- An internal security starter every service inherits automatically without repeating setup
- A published open source starter wrapping a third party library with Spring Boot friendly defaults

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Starter added but nothing gets configured | The imports file entry is missing or misspelled |
| Bean never registers despite the starter being present | A ConditionalOnClass guard failed because the underlying library jar is missing |
| Consumer cannot override a default | ConditionalOnMissingBean was left off the provided bean method |
| Two different services see inconsistent behaviour | They depend on different versions of the same custom starter |

> **Debugging Tip**
> 
> The debug startup flag covered earlier in this module works exactly the same way against a custom starter as it does against any official one making it the fastest way to confirm why a custom auto configuration class did or did not apply.

---

## 12. Testing Performance & Security

### 12.1 Testing

A dedicated test module inside the autoconfigure project using ApplicationContextRunner gives fast focused coverage without requiring every consuming team to write their own integration tests just to trust the starter works.

### 12.2 Performance

A well written custom starter adds no measurable overhead beyond the conditions and beans it registers which is the exact same cost profile as any official starter covered earlier in this course.

### 12.3 Security

A widely adopted internal starter becomes a single point every consuming service trusts implicitly which makes reviewing its defaults and dependencies carefully worth the same rigor as any shared platform component.

---

## 13. Best Practices

- Split every custom starter into a thin starter module and a real autoconfigure module
- Never use the spring-boot-starter prefix reserved for official Spring Boot artifacts
- Guard every bean with ConditionalOnMissingBean so a consuming team can always override a default
- Test the autoconfigure module directly with ApplicationContextRunner rather than only through consumer integration tests

### Key Takeaway

1. A custom starter pairs an empty starter module with a real autoconfigure module
2. It uses the exact same imports file and condition mechanism as every official starter
3. Naming should clearly avoid the reserved spring-boot-starter prefix
4. ApplicationContextRunner gives fast isolated testing without a full consuming application

