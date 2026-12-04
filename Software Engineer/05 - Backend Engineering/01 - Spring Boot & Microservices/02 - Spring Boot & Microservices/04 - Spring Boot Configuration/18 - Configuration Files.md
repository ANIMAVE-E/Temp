# Configuration Files

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-configuration-files

*application.properties and application.yml have been used throughout this entire course without ever explaining exactly where Spring Boot looks for them or why those two specific names are recognised automatically at all. This topic covers that search behaviour directly.*

![application.properties and application.yml both automatically discovered by Spring Boot](../images/spring-boot-microservices-a-to-z-configuration-files/1787209280934-673485432.png)

---

## 1. What are Configuration Files?

Configuration files are the specifically named files Spring Boot searches for automatically at startup without needing any explicit import or extra setup. application.properties and application.yml are the two most common examples covered throughout this module.

This automatic discovery is convention over configuration in its purest form. Naming a file correctly and placing it in a recognised location is the entire setup required.

> 💡 **Definition**
> 
> A configuration file is a properties or YAML file named application by convention that Spring Boot automatically discovers and loads from one of several standard search locations without needing any explicit import.

---

## 2. Why Do We Need Standard File Discovery?

Every framework needs some starting point for configuration. Standardising exactly which file names and locations get checked automatically removes an entire category of setup a project would otherwise need to write by hand.

### 2.1 What Standard Discovery Provides

- Zero setup configuration loading for the overwhelming majority of projects
- A predictable place any developer already knows to look first
- A consistent pattern every Spring Boot project in the world already follows
- Room for an operations team to override packaged defaults without touching the jar itself

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Default Parking Spot**
> 
> A driver with an assigned parking spot never has to search the whole lot every single day. The same spot gets checked first automatically out of habit and convention. Spring Boot's configuration search works the same way. application.properties and application.yml are that assigned spot checked first automatically every single startup without anyone needing to point at it explicitly.

![A driver checking their default parking spot first every time mirroring Spring Boot checking its default configuration location first](../images/spring-boot-microservices-a-to-z-configuration-files/1787209281287-601438217.png)

---

## 4. Core Concepts

Four standard locations get searched by default and every one of them is checked for both the properties and the YAML file format.

| Location | Typical Use |
|---|---|
| Classpath root | The default location most projects rely on |
| Classpath /config package | A packaged config subfolder inside the jar itself |
| Current working directory | A file placed right next to the jar at runtime |
| Current working directory /config | An external config folder an operations team can edit freely |

![Classpath root classpath config current directory and current directory config as the four standard search locations](../images/spring-boot-microservices-a-to-z-configuration-files/1787209281346-59059170.png)

---

## 5. How It Works

Every location is searched in a fixed order and a file found later in that order can override a file found earlier for the exact same key.

1. Startup begins and the standard search locations are checked in their fixed order
2. Each location is checked for both application.properties and application.yml
3. Every file found gets loaded and merged into the layered Environment
4. A later location's value for the same key overrides an earlier location's value

![Startup searching each location in order and loading whichever file is found](../images/spring-boot-microservices-a-to-z-configuration-files/1787209281407-191078383.png)

---

## 6. Architecture & Components

StandardConfigDataLocationResolver is the resolver responsible for exactly this default search behaviour and it shares the same general ConfigData infrastructure covered in the previous spring.config.import topic.

![StandardConfigDataLocationResolver reading spring.config.name to determine a custom base file name](../images/spring-boot-microservices-a-to-z-configuration-files/1787209281464-669939468.png)

---

## 7. Setup & Configuration

**bash**

```bash
java -jar app.jar --spring.config.name=myapp
```

This searches for myapp.properties or myapp.yml instead of the default application named files.

---

## 8. Basic Implementation

**yaml**

```yaml
// src/main/resources/application.yml packaged inside the jar
server: port: 8080 //./config/application.yml placed next to the running jar
server: port: 9090
```

The application starts on port 9090 since the current directory config location searches later and wins over the classpath root file packaged inside the jar.

---

## 9. Advanced Concepts

### 9.1 spring.config.location

spring.config.location replaces the default search locations entirely rather than adding to them which is useful for a non standard deployment layout.

### 9.2 spring.config.additional-location

spring.config.additional-location adds an extra location on top of the standard ones instead of replacing them entirely which fits most real customisation needs better than a full location override.

---

## 10. Practical / Real-World Usage

![Packaged defaults inside the jar being overridden by a config folder next to the jar letting an operations team edit values without rebuilding](../images/spring-boot-microservices-a-to-z-configuration-files/1787209281517-813317930.png)

- Packaged defaults inside the jar covering every value that rarely changes
- A config folder next to the running jar letting an operations team override values without a rebuild
- spring.config.name used to keep several completely different applications each with their own base file name
- spring.config.additional-location pointing at a mounted configuration volume in a container deployment

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| A value never seems to update | An external config file overrides the packaged one and was edited instead |
| No configuration loads at all | A custom spring.config.name was set but no file with that name exists anywhere |
| Works locally but not once deployed | The external config folder path assumed locally does not exist in the deployed environment |
| YAML file silently ignored | A syntax error in the file caused it to fail parsing without an obvious startup error |

> **Debugging Tip**
> 
> When a value will not change confirm exactly which of the four standard locations contains the file being edited before assuming the value itself is somehow wrong.

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests can point spring.config.location at a dedicated test configuration file giving complete isolation from whatever real configuration files happen to exist in the project.

### 12.2 Performance

Checking four fixed locations for two file extensions costs a handful of filesystem checks at startup which stays completely negligible next to the rest of the startup sequence.

### 12.3 Security

An externally editable config folder is convenient but also means anyone with write access to that folder can influence application behaviour which deserves the same access control care as any other sensitive location.

---

## 13. Best Practices

- Rely on the default application named file for the overwhelming majority of projects
- Reach for spring.config.additional-location rather than replacing every default location outright
- Keep an external config folder restricted to whoever needs to edit it
- Document any custom spring.config.name so a new teammate does not go looking for the default file name

### Key Takeaway

1. application.properties and application.yml are discovered automatically from four standard locations
2. A location searched later can override a value from a location searched earlier
3. spring.config.name changes the base file name while spring.config.location changes where it is searched
4. spring.config.additional-location adds an extra location without discarding the standard ones

