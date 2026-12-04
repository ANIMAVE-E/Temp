# Application Properties

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-application-properties

*An earlier module Environment and @Value as the general Spring mechanisms for reading external configuration. This topic looks specifically at how Spring Boot layers several different property sources together into the one merged set of values an application reads from in practice.*

![Command line arguments operating system environment variables an application properties or application yml file and built in framework defaults all feeding into a single merged set of application properties that the running application reads from](../images/spring-boot-microservices-a-to-z-application-properties/1787202551771-476970813.png)

---

## 1. What are Application Properties?

Application properties are the external key value settings a Spring Boot application reads at startup instead of hardcoding those same values directly into source code.

This separation between code and configuration is one of the oldest and most widely accepted principles in application design.

Twelve factor application design in particular treats this exact separation as one of its foundational recommendations.

Spring Boot pulls these values from several different sources at once and merges them into the one Environment a developer already learned about in an earlier module.

This merging happens once during startup so the rest of an application's code never needs to know which specific source a value came from.

Business logic classes stay completely unaware of this merging process which keeps them focused purely on their own responsibilities.

> 💡 **Definition**
> 
> Application properties are the external key value settings a Spring Boot application reads at startup instead of hardcoding those same values directly into source code.

---

## 2. Why Layer Several Property Sources Together?

A single fixed configuration file cannot serve development staging and production equally well since each environment needs slightly different values.

A database connection string alone is often enough on its own to prove why one fixed file could never serve every environment equally well.

A production database and a local development database almost never share the same host credentials or connection details.

### 2.1 What Layering Property Sources Provides

- A local developer overriding one value temporarily without editing a shared file
- A deployment pipeline injecting environment specific values through variables
- A sensible built in default for any value nobody bothers to override
- One consistent merged view of configuration regardless of where each value came from

### 2.2 What Would Be Lost With Only One Source

Relying on a single property source would force every environment specific difference back into application code or into separate builds per environment.

Maintaining separate builds per environment quickly becomes its own maintenance burden completely independent from the application's actual business logic.

| With Only One Property Source | With Several Layered Property Sources |
|---|---|
| Every environment difference needs a separate build or code branch | The same build runs everywhere with different values supplied externally |
| A quick local override means editing a file everyone shares | A quick local override needs only a command line flag |
| Missing values have no sensible fallback | A built in default quietly covers any value nobody overrides |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Company Wide Policy Overridden By A Department Handbook Overridden By A Local Team Memo**
> 
> A company wide policy sets the baseline rule for everyone across the organisation. A department handbook can override that baseline wherever the department has its own specific need. A local team memo can override both of those whenever the team itself needs to speak directly on a matter. Spring Boot's layered property sources work through this exact same override structure. Built in framework defaults set the baseline the way company policy does an application properties file overrides that baseline the way a department handbook does and command line arguments override everything else the way a local team memo does.

![A company wide policy setting the baseline rule a department handbook overriding it where the two disagree and a local team memo overriding both whenever it speaks directly mirroring how Spring Boot layers its property sources](../images/spring-boot-microservices-a-to-z-application-properties/1787202552085-922403137.png)

---

## 4. Core Concepts

A handful of rules explain exactly how Spring Boot decides which value wins when several sources disagree.

### 4.1 Every Source Ranks At A Fixed Precedence Level

Spring Boot assigns every property source a fixed precedence level so the merging behaviour stays predictable across every application.

This predictability is exactly what lets a developer reason confidently about which value will win before ever running the application.

A well documented precedence order also shortens onboarding time for any new developer joining an existing project.

### 4.2 A Higher Ranked Source Always Wins

Whenever two sources set the same key the source ranked higher always overrides the one ranked lower without exception.

This rule holds true regardless of how many total property sources happen to be active during a given application run.

### 4.3 Relaxed Binding Accepts Several Naming Styles

Relaxed binding lets a property be written in more than one naming style while still resolving to the exact same underlying value.

This flexibility matters because environment variables and file based properties traditionally favour different naming conventions.

![Every property source ranking at a fixed precedence level a higher ranked source always overriding a lower ranked one relaxed binding letting several naming styles reach the same property and external configuration always winning over a hardcoded default](../images/spring-boot-microservices-a-to-z-application-properties/1787202552143-40522648.png)

---

## 5. How It Works

A short sequence explains exactly which property sources Spring Boot checks first during a normal application startup.

1. Command line arguments are read first with the highest priority
2. Operating system environment variables are read next
3. The application properties or application yml file is read after that
4. Any value still missing falls back to a built in default

![Application startup beginning command line arguments being read first with the highest priority operating system environment variables being read next the application properties or application yml file being read after that and any value still missing falling back to a built in default](../images/spring-boot-microservices-a-to-z-application-properties/1787202552232-68550583.png)

---

## 6. Architecture & Components

Reading a resolved property value from code still goes through the same Environment interface in an earlier module.

**java**

```java
@Autowired
private Environment environment; public String getServerPort() { return environment.getProperty("server.port");
}
```

This lookup returns whatever value the precedence chain resolved regardless of which specific source that value came from in the end.

A developer reading this code never needs to know or care which layer ultimately supplied the value being returned.

---

## 7. Setup & Configuration

A command line argument overrides any file based property using the standard double dash syntax.

**bash**

```bash
java -jar app.jar --server.port=9090
```

This single flag overrides whatever port value an application properties file might otherwise set thanks to command line arguments ranking higher.

This same override technique works for any property key not just the port giving a developer a quick way to test one value temporarily.

---

## 8. Basic Implementation

Injecting one resolved property directly into a field still works through the same @Value annotation in an earlier module.

**java**

```java
@Value("${server.port:8080}")
private int serverPort;
```

The colon default shown here only applies once every layered property source has already been checked and none of them supplied a value.

Leaving out this default entirely would cause startup to fail outright if no layered source ever supplied a value for that property.

---

## 9. Advanced Concepts

Two details matter once a project's configuration grows beyond a handful of simple values.

### 9.1 Relaxed Binding Covers Several Naming Styles

A property written as max-threads maxThreads or MAX_THREADS all bind to the exact same underlying value thanks to relaxed binding.

Environment variables in particular almost always favour the uppercase underscore style since many shells restrict which characters a variable name can contain.

![max-threads maxThreads and MAX THREADS all binding to the same underlying property compared to two sources setting the same key differently where the higher ranked source silently wins without any warning](../images/spring-boot-microservices-a-to-z-application-properties/1787202552289-462140611.png)

### 9.2 Silent Overrides Can Surprise A New Developer

Two sources setting the same key differently produces no warning at all since the higher ranked source simply wins silently every time.

This silence is exactly why teams benefit from documenting precedence expectations rather than relying on every developer remembering the rule.

---

## 10. Practical / Real-World Usage

Real teams depend on this layering to run one build across every environment without branching code per environment.

- The same application jar running in development staging and production without any code change
- A CI pipeline injecting a database password through an environment variable rather than a file
- A developer overriding one property temporarily through a command line flag during debugging
- A platform team documenting which precedence level owns which category of setting

![The same application jar running in development staging and production environments with each environment supplying its own property values without any code change](../images/spring-boot-microservices-a-to-z-application-properties/1787202552346-820144619.png)

---

## 11. Error Handling & Troubleshooting

Most property related confusion traces back to an unexpected source silently overriding the value a developer thought they had set.

Printing the fully resolved value at startup is a simple diagnostic step that quickly narrows down where a surprising value originated.

| Symptom | What It Usually Means |
|---|---|
| A property change in a file has no visible effect | A higher ranked source such as an environment variable already sets that key |
| A value differs between a developer's machine and CI | An environment variable or command line flag differs between the two |
| A relaxed binding naming style does not resolve as expected | The property key does not match any of the accepted relaxed naming forms |
| A default value never applies even though nothing overrides it | The property key in the default does not exactly match the one being read |

> **Debugging Tip**
> 
> A file based property change with no visible effect almost always means a higher ranked source such as an environment variable is already setting that same key.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can override any property through a command line style argument passed directly into the test context without touching the shared configuration file at all.

This same isolation keeps one test's property overrides from ever leaking into a completely unrelated test running elsewhere in the suite.

### 12.2 Performance

Resolving properties happens once during startup so the layered precedence chain adds no measurable overhead once the application is already running.

This one time cost is negligible even for an application with hundreds of individually configurable properties.

### 12.3 Security

Sensitive values such as passwords belong in environment variables or a secret manager rather than committed directly inside a properties file.

A properties file committed to version control stays visible in that history forever even if the sensitive value is later removed.

---

## 13. Best Practices

- Keep sensitive values out of any properties file committed to version control
- Document which precedence level owns which category of setting for the wider team
- Prefer one consistent naming style even though relaxed binding accepts several
- Use command line overrides for temporary local debugging rather than editing shared files
- Provide a sensible default for every property that has one reasonable common value

### Key Takeaway

1. Application properties are external values Spring Boot merges from several layered sources
2. Every source ranks at a fixed precedence level with higher ranked sources always winning
3. Relaxed binding lets one property be written in more than one naming style
4. This layering lets the same build run across every environment without code changes

