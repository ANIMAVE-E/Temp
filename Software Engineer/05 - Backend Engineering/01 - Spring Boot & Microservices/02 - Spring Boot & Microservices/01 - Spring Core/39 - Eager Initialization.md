# Eager Initialization

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-eager-initialization

*The previous topic covered lazy initialization as a way to defer bean creation past startup. This topic looks at the other side of that same coin. Eager initialization is what every ordinary bean has been doing all along across this entire course and understanding it properly explains exactly why that default earns its place as the default in the first place.*

![An application starting up where every ordinary bean is constructed immediately building the full dependency graph before the application becomes ready to serve traffic](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901189-239463090.png)

---

## 1. What is Eager Initialization?

Eager initialization is the default behaviour where Spring constructs every ordinary singleton bean during application startup rather than waiting for that bean's first actual use.

Every stereotype annotated class covered throughout this entire course from the very first Component topic through every Service and Repository has been built this exact eager way unless explicitly marked otherwise.

Looking back across every earlier example with this fact in mind reveals just how much this quiet default has been doing without ever once being named directly until now.

A ConfigValidator meant to catch a broken configuration file the moment an application starts is exactly the kind of class eager initialization benefits the most.

Placing that check inside an eager bean is a small deliberate choice that turns a silent misconfiguration into a loud immediate failure everyone notices right away.

> 💡 **Definition**
> 
> Eager initialization is the default behaviour where Spring constructs a singleton bean immediately during application startup rather than waiting for its first actual use.

---

## 2. Why Do We Need It?

Discovering a broken bean the moment an application starts is far safer than discovering that same broken bean much later while handling a real user's request.

### 2.1 What Eager Initialization Makes Possible

- Catching a construction failure immediately during startup rather than during real traffic
- Guaranteeing every bean is fully ready before the application starts accepting requests
- Avoiding any first request penalty since every bean already exists by the time traffic arrives
- Making a deployment fail fast and loud rather than silently succeeding with a hidden problem

### 2.2 What Would Be Lost Without It

Without eager initialization as the default a broken bean could sit unnoticed until the unlucky moment a real user request finally triggers its construction and its failure.

| Without Eager Initialization | With Eager Initialization |
|---|---|
| A broken bean might fail during real user traffic | A broken bean fails immediately during startup instead |
| The first request touching a bean pays a construction delay | Every bean is already built before traffic ever arrives |
| A deployment can appear to succeed while hiding a problem | A deployment fails loudly the moment something is broken |

A loud failure during a deployment pipeline is far easier to fix than a quiet failure discovered by a confused user hours or days after that same deployment went out.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Buffet Kitchen Before Opening**
> 
> A buffet restaurant cooks and checks every single dish before the doors ever open. If one ingredient turns out to be missing or spoiled the kitchen finds that problem well before a single guest walks in rather than discovering it mid service with a hungry customer waiting. Eager initialization gives an application that exact same safety net. Every ordinary bean gets built and checked during startup so any broken dependency or misconfigured value surfaces immediately. Once the doors finally open every dish is ready meaning every bean already exists and the very first guest is served just as quickly as the hundredth.

Neither the kitchen nor the container leaves any guest or any request waiting on work that could have been finished long before anyone arrived.

![A buffet kitchen cooking and checking every dish before opening catching any missing ingredient before doors open and serving every guest immediately once open mirroring eager initialization catching startup problems early](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901586-448628698.png)

---

## 4. Core Concepts

A handful of rules explain exactly what eager initialization guarantees for an ordinary bean.

### 4.1 The Default Behaviour For Every Singleton Bean

Unless a bean is explicitly marked lazy or the global lazy flag is turned on every singleton bean follows this eager path automatically.

This default toward eager creation is precisely the behaviour the earlier Singleton topic referenced when it mentioned a bean being constructed during startup.

### 4.2 Builds The Full Dependency Graph At Startup

Spring resolves and constructs every eager bean along with everything that bean itself depends on before the application is considered fully started.

This full graph resolution is exactly why a single misconfigured bean deep in a dependency chain can still surface as a startup failure long before that specific bean is ever directly used.

### 4.3 Fails Fast If Construction Breaks

Any exception thrown while building an eager bean stops the application from starting at all rather than allowing it to limp along with a broken piece hidden inside.

### 4.4 No First Request Latency Penalty

Because every eager bean already exists by the time the application finishes starting the very first request never pays any extra construction delay.

### 4.5 The Tradeoff In One Sentence

Eager initialization simply moves every construction cost to the very beginning of the application's life rather than spreading it unpredictably across real user traffic.

![Eager initialization as the default behaviour for every singleton bean building the full dependency graph at startup failing fast if construction breaks with no first request latency penalty](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901676-163204002.png)

---

## 5. How It Works

The container follows the same startup sequence every earlier topic in this course has quietly relied on.

1. Application startup begins
2. The container builds every non lazy singleton bean in the correct dependency order
3. Startup only completes once every one of those beans has been successfully constructed
4. The application becomes ready to serve traffic with everything already in place

![Startup beginning the container building every non lazy singleton in dependency order with startup completing only once every bean exists and the application becoming ready to serve traffic](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901773-308468233.png)

---

## 6. Architecture & Components

Nothing special needs to be written to get eager initialization since it is simply what happens by default.

**java**

```java
@Service
public class ConfigValidator { public ConfigValidator(AppConfig appConfig) { if (appConfig.getApiKey() == null) { throw new IllegalStateException("Missing required API key"); } }
}
```

Because ConfigValidator carries no Lazy annotation this constructor runs during startup meaning a missing API key stops the application from starting at all rather than failing silently later.

| Bean Type | When Configuration Errors Surface |
|---|---|
| Eager bean | Immediately during application startup |
| Lazy bean | Only once the first real request triggers it |

---

## 7. Setup & Configuration

Explicitly writing out eager behaviour is rarely necessary but can be done for clarity or to override a global lazy setting.

**java**

```java
@Service
@Lazy(false)
public class ConnectionPoolBean {
}
```

Passing false to Lazy here forces ConnectionPoolBean to stay eager even if the entire rest of the application was switched to lazy through the global flag covered in the previous topic.

This override is especially useful for a shared resource like a connection pool where every other bean in the application implicitly depends on it being ready from the very start.

---

## 8. Basic Implementation

A slightly larger example shows an eager bean deliberately validating its own configuration the moment it is constructed.

**java**

```java
@Service
public class DatabaseConfigValidator { public DatabaseConfigValidator(DataSource dataSource) { try (Connection connection = dataSource.getConnection()) { // connection succeeded during startup } catch (SQLException e) { throw new IllegalStateException("Database is unreachable", e); } }
}
```

A misconfigured database connection string here stops the application from starting at all giving a deploy pipeline an immediate clear signal rather than a mysterious failure hours later.

Catching this exact class of problem during a deploy pipeline rather than during a live incident is precisely the value eager initialization provides for anything touching a critical dependency.

---

## 9. Advanced Concepts

Two points connect this topic directly back to the tradeoffs in the Lazy Initialization topic.

### 9.1 Fail Fast Versus Deferred Failure

An eager bean surfaces a broken dependency during startup while the exact same broken dependency on a lazy bean waits silently until whatever request first triggers it.

![An eager bean failing at startup when configuration is broken compared to a lazy bean failing only on its first request with Lazy false forcing one bean eager even under a global lazy flag](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901853-934686009.png)

### 9.2 Overriding A Global Lazy Setting

Lazy false on one specific bean is the standard way to keep that one bean eager even when the rest of the application has been switched to lazy through the global setting.

This targeted override lets a team enjoy faster local development startup through the global lazy flag while still protecting the one or two beans that truly need to fail fast.

---

## 10. Practical / Real-World Usage

Real applications lean on eager initialization for anything where catching a problem early matters more than shaving startup time.

- ConfigValidator failing the deployment immediately if a required setting is missing
- ConnectionPoolBean being ready to serve queries from the very first request
- A security filter chain bean validating its own setup before any request can reach it
- Most ordinary Service and Repository beans simply staying at this sensible default

Every one of these examples shares the same underlying preference for a loud early failure over a quiet failure discovered much later during real traffic.

![ConfigValidator failing a deployment immediately when misconfigured and ConnectionPoolBean being ready to serve from the first request both benefiting from eager initialization for a safer production rollout](../images/spring-boot-microservices-a-to-z-eager-initialization/1787169901942-776364851.png)

---

## 11. Error Handling & Troubleshooting

Eager initialization related problems usually surface clearly during startup rather than requiring much detective work later.

| Symptom | What It Usually Means |
|---|---|
| Application fails to start with a clear stack trace | An eager bean's construction logic threw an exception |
| Startup takes noticeably longer after adding a new bean | That new bean or its dependencies are expensive to construct eagerly |
| A circular dependency error during startup | Two eager beans depend on each other through their constructors |
| Deployment fails in every environment consistently | Eager initialization is correctly catching a genuine configuration problem |

> **Debugging Tip**
> 
> A clear startup failure is usually good news since eager initialization caught a real problem immediately. Read the stack trace carefully rather than reaching for lazy initialization as a quick workaround.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test loading the full application context naturally exercises eager initialization letting a broken bean surface during the test run exactly the way it would during a real deployment.

This is one of the quiet reasons a full context loading test catches so many configuration problems that a narrower unit test would never have any chance of finding.

### 12.2 Performance

Eager initialization concentrates every construction cost into the startup phase which is usually the right tradeoff for a long running service where startup happens far less often than requests do.

This concentration is usually a worthwhile tradeoff for any service expected to run continuously for hours or days between restarts rather than starting fresh on every single request.

### 12.3 Security

Validating security relevant configuration eagerly ensures a misconfigured credential or a missing certificate is caught at deploy time rather than silently failing during a real authentication attempt.

A quick audit of which security related beans are eager versus lazy is worth doing periodically to confirm the most sensitive validation checks are not accidentally deferred.

---

## 13. Best Practices

- Leave most beans at the eager default unless a clear reason for laziness exists
- Use an eager bean's constructor to validate configuration that must be correct before serving traffic
- Treat a startup failure as valuable early feedback rather than an inconvenience to bypass
- Reach for Lazy false only when overriding a global lazy setting for one specific bean
- Keep eager construction logic focused on validation rather than heavy unrelated work

Following these practices keeps a startup failure a truly useful signal rather than noise that gets ignored or routinely worked around by disabling eager initialization.

### Key Takeaway

1. Eager initialization is the default behaviour building every singleton bean during startup
2. It trades a longer startup time for catching broken beans immediately rather than later
3. Every bean already exists by the time the application starts serving traffic
4. Lazy false forces a specific bean to stay eager even under a global lazy initialization setting

