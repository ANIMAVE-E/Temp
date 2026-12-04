# Custom Properties

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-custom-properties

*Every property discussed so far in this module either came predefined by Spring Boot itself or was bound through a dedicated ConfigurationProperties class. This topic covers the simpler everyday case of a project defining its own one off property under its own namespace and reading it directly.*

![A custom key read through Value or ConfigurationProperties and injected into a bean](../images/spring-boot-microservices-a-to-z-custom-properties/1787206053667-795229482.png)

---

## 1. What are Custom Properties?

Custom properties are configuration values a project defines for itself under its own namespace rather than one recognised by Spring Boot out of the box. A key like app.support.email is a custom property in exactly this sense.

Nothing distinguishes a custom property from a framework one at the file format level. Both sit in the same application.properties or application.yml file and both flow through the exact same layered property sources covered earlier in this module.

The only real difference is who defined the key and who reads it. A framework property is read by Spring Boot itself. A custom property is read by application code written for that specific project.

> 💡 **Definition**
> 
> A custom property is a configuration key defined by a project under its own namespace and read directly by that project's own code either through Value for a single value or through ConfigurationProperties for a related group of values.

---

## 2. Why Do We Need Custom Properties?

Every application eventually needs a value that has nothing to do with any framework feature such as a support email address a feature flag or a retry limit specific to one business process.

### 2.1 The Alternative Nobody Wants

Hardcoding that same value directly inside Java code means a rebuild and redeploy for something as small as changing a support email address. A custom property moves that value out of code entirely.

### 2.2 What Custom Properties Provide

- A value that changes per environment without touching a single line of code
- A single readable place where project specific settings live
- The exact same layered override behaviour every other property already benefits from
- A natural extension point for any setting that has nothing to do with a framework feature

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Pre Printed Form Versus A Blank Notepad**
> 
> A pre printed form only has room for the fields it was designed with. Nothing else fits no matter how much a situation calls for it. A blank notepad has no such limit. Any label a situation calls for can be written down on the spot. Framework properties are that pre printed form covering exactly the fields Spring Boot anticipated. A custom property is the blank notepad letting a project write down whatever setting its own business logic needs.

![A pre printed form limited to fixed fields compared to a blank notepad where any label can be written down](../images/spring-boot-microservices-a-to-z-custom-properties/1787206054073-617336674.png)

---

## 4. Core Concepts

### 4.1 Reading A Single Value With @Value

Value is the simplest way to pull one custom property directly into a field using a SpEL style placeholder written against the property key.

### 4.2 Reading A Group With @ConfigurationProperties

Several related custom properties sharing one prefix are better bound together onto one typed object using ConfigurationProperties exactly as covered earlier in this module.

| @Value | @ConfigurationProperties |
|---|---|
| Reads one property at a time | Binds a whole group of related properties at once |
| Quick for a single one off value | Better for anything with more than two or three related keys |
| No IDE autocomplete on the key itself | Full type safety and IDE support on the target object |
| No relaxed binding across naming styles | Full relaxed binding across naming styles |

![Value reading a single custom property compared to ConfigurationProperties binding a whole group of related values](../images/spring-boot-microservices-a-to-z-custom-properties/1787206054129-622074460.png)

---

## 5. How It Works

A custom property follows the exact same path every other property already takes through the Environment covered earlier in this module.

1. The key value pair is written into application.properties or application.yml
2. Spring Boot loads that file into the layered Environment at startup like any other source
3. Value or ConfigurationProperties reads the key back out of that same Environment
4. The resolved value lands on a field ready for the rest of the application to use

![A property written in application.yml flowing through the Environment and landing on a bean field](../images/spring-boot-microservices-a-to-z-custom-properties/1787206054178-172734997.png)

---

## 6. Architecture & Components

PropertySource is the abstraction behind every location a property can come from including files environment variables and command line arguments.

Environment is the object that layers every registered PropertySource together and answers any lookup by checking each source in priority order until a match is found. A custom property sits inside this same layering with no special treatment of its own.

![PropertySource covering a file and an environment variable both feeding into the same layered Environment](../images/spring-boot-microservices-a-to-z-custom-properties/1787206054231-224610036.png)

---

## 7. Setup & Configuration

A custom property needs nothing more than a key value line under a project specific prefix.

**properties**

```properties
app.support.email=help@example.com
app.feature.enabled=true
app.max-retries=3
```

---

## 8. Basic Implementation

**java**

```java
@Component
public class SupportInfo { @Value("${app.support.email}") private String supportEmail; @Value("${app.max-retries:5}") private int maxRetries;
}
```

The colon inside the maxRetries placeholder supplies a default value of five that only applies if app.max-retries is missing entirely from every property source.

---

## 9. Advanced Concepts

### 9.1 Binding A List Or A Map

ConfigurationProperties can bind an entire list or map of custom values directly onto a field the same way it binds a single value which Value alone cannot do cleanly.

**yaml**

```yaml
app: allowed-origins: - https://example.com - https://admin.example.com
```

### 9.2 Loading An Extra Properties File

PropertySource on a Configuration class points Spring Boot at an additional properties file beyond the standard application.properties or application.yml location.

---

## 10. Practical / Real-World Usage

![A feature enabled property read through Value acting as a feature toggle](../images/spring-boot-microservices-a-to-z-custom-properties/1787206054282-551882696.png)

- A feature flag toggled per environment without a code change
- A support contact address shown somewhere in a user facing page
- A business specific limit such as a maximum retry count for one workflow
- A list of allowed origins for CORS configuration specific to one deployment

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| IllegalArgumentException on startup | A Value placeholder has no default and the property is missing everywhere |
| Field silently stays at its Java default | A typo in the property key that Value has no way to catch at compile time |
| List or map field stays empty | ConfigurationProperties expected instead of Value for that shape of data |
| Value works locally but not in production | The property was only ever added to a local file and never to the deployed environment |

> **Debugging Tip**
> 
> A Value placeholder with no default value throws loudly at startup if the key is missing which is usually preferable to a silent null slipping through into business logic later.

---

## 12. Testing Performance & Security

### 12.1 Testing

TestPropertySource lets a test override any custom property with a fixed value without touching the real application.properties file at all.

### 12.2 Performance

Reading a custom property costs nothing measurable since the value is resolved once during bean creation rather than looked up repeatedly at runtime.

### 12.3 Security

A custom property is a poor home for anything sensitive like a password or an API key since plain properties files commonly end up committed to source control. The next topic covers the proper way to handle exactly that kind of value.

---

## 13. Best Practices

- Namespace every custom property under a project specific prefix like app to avoid clashing with a future framework key
- Reach for ConfigurationProperties once more than two or three related custom keys accumulate
- Always give a Value placeholder a sensible default unless the property truly must be present everywhere
- Never place a secret value inside a plain custom property committed to source control

### Key Takeaway

1. A custom property is simply a project defined key under its own namespace
2. Value suits a single one off value while ConfigurationProperties suits a related group
3. Custom properties flow through the exact same layered Environment as every framework property
4. Sensitive values need a different handling approach covered in the next topic

