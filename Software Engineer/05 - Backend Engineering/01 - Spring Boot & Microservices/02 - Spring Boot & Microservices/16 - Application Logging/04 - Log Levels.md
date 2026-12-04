# Log Levels

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-log-levels

*Log levels form an ordered severity hierarchy letting a team control exactly how much detail gets emitted at any given time.*

![The ordered log level hierarchy from TRACE through DEBUG INFO WARN and ERROR](../images/spring-boot-microservices-a-to-z-log-levels/1788101819681-313346823.png)

---

## 1. What are Log Levels?

A log level is a severity classification attached to every individual log statement.

Spring Boot follows the standard ordered hierarchy of TRACE DEBUG INFO WARN and ERROR from least to most severe.

A configured threshold determines which levels get emitted while everything below that threshold is silently suppressed.

The next four topics in this module cover DEBUG INFO WARN and ERROR individually in much greater depth.

> 💡 **Definition**
> 
> Log levels are an ordered severity hierarchy from TRACE through ERROR where a configured threshold determines exactly which log statements get emitted.

---

## 2. Why Log Levels Matter

Logging everything at maximum verbosity all the time would quickly overwhelm any storage or monitoring system with noise.

Log levels give a team precise control over exactly how much detail is captured balancing diagnostic value against volume.

### What Log Levels Provide

- Precise control over exactly how much detail gets captured
- A consistent standard vocabulary for describing an event's severity
- The ability to raise verbosity temporarily during an active investigation
- A foundation the rest of this module builds specific guidance around

---

## 3. Analogy: A Volume Dial Revealing More Or Less Detail

Think of log levels like a volume dial on a radio where turning it up reveals more detail and turning it down keeps only the loudest most important sounds.

> 💡 **Analogy**
> 
> A radio turned all the way up reveals every faint background sound alongside the main broadcast. Turned down it filters out everything except the loudest most important signal. Log levels work that exact same way with a configured threshold deciding exactly how much detail comes through.

![A radio volume dial turned up revealing more detail and turned down keeping only the loudest sounds](../images/spring-boot-microservices-a-to-z-log-levels/1788101820239-817343117.png)

---

## 4. Core Concepts

A few ideas cover almost everything needed to understand log levels.

### 4.1 The Ordered Severity Hierarchy

TRACE is the least severe followed by DEBUG INFO WARN and finally ERROR as the most severe.

### 4.2 Threshold Based Filtering

A configured level acts as a threshold and only statements at that level or more severe get emitted.

### 4.3 Per Package Configuration

Different packages can have their own independent threshold letting one specific area of code log more verbosely than the rest of the application.

![Log level concepts including the ordered hierarchy threshold based filtering and per package configuration](../images/spring-boot-microservices-a-to-z-log-levels/1788101820860-533164.png)

---

## 5. How It Works

Every log statement is checked against the configured threshold before it is emitted.

1. A log statement is called at a specific level such as DEBUG or WARN
2. That level is compared against the currently configured threshold
3. A level at or above the threshold results in the entry being emitted
4. A level below the threshold is silently suppressed with no output at all

![A log statement's level compared against the configured threshold deciding whether it is emitted or silently suppressed](../images/spring-boot-microservices-a-to-z-log-levels/1788101821443-255750843.png)

---

## 6. Architecture & Components

A few configuration mechanisms together control the effective level for any given logger.

- The root logger's default level applying broadly across the application
- Package specific overrides applying more narrowly to one area of code
- The runtime adjustable loggers endpoint
- Effective level inheritance in that same loggers endpoint topic

| Level | Typical Purpose |
|---|---|
| TRACE | Extremely fine grained diagnostic detail |
| DEBUG | Detailed information useful during development or investigation |
| INFO | Notable events describing normal application behavior |
| WARN | A potential problem that has not yet caused a failure |
| ERROR | A genuine failure requiring attention |

---

## 7. Setup & Configuration

The root logging level is configured directly in application.yml.

**yaml**

```yaml
logging: level: root: INFO
```

This sets INFO as the default threshold across the entire application unless a more specific package override applies.

---

## 8. Basic Implementation

A package specific override raises verbosity for just one area of code.

**yaml**

```yaml
logging: level: root: INFO com.example.service: DEBUG
```

This configuration keeps the rest of the application at INFO while the service package specifically logs at the more detailed DEBUG level.

---

## 9. Advanced Concepts

Per package overrides and runtime adjustable levels give a team fine grained control beyond a single static configuration.

### 9.1 Per Package Overrides

Narrowing a verbose DEBUG level to only the specific package under active investigation avoids drowning the rest of the application's logs in unnecessary noise.

### 9.2 Runtime Adjustment Through The Loggers Endpoint

The loggers endpoint lets an operator change a logger's effective level instantly without any restart exactly matching the temporary debugging pattern already described there.

![A root logger level of INFO overridden to DEBUG for one specific package to get finer detail only there](../images/spring-boot-microservices-a-to-z-log-levels/1788101821991-890025930.png)

---

## 10. Practical / Real-World Usage

Temporarily raising verbosity during a production investigation shows log levels solving a real operational need.

- Production normally runs at INFO to keep log volume manageable
- An active issue investigation raises one specific package to DEBUG through the loggers endpoint
- Much more detailed logs are gathered specifically for that investigation
- The level is reverted back to INFO once the investigation concludes

![Production running at INFO with one package temporarily raised to DEBUG through the loggers endpoint to gather detailed logs](../images/spring-boot-microservices-a-to-z-log-levels/1788101822542-935497797.png)

---

## 11. Error Handling & Troubleshooting

Most log level problems come from an inappropriate threshold hiding or overwhelming useful information.

| Problem | Likely Cause | Fix |
|---|---|---|
| Important diagnostic detail never appears in production logs | The threshold is set too high for the current investigation need | Temporarily lower the relevant package's level as covered in the loggers endpoint topic |
| Logs are overwhelmingly noisy and hard to search | DEBUG or TRACE is left enabled broadly rather than scoped narrowly | Scope verbose levels to only the specific package under investigation |
| A package level override never takes effect | The package name in configuration does not exactly match the real package structure | Verify the exact package name matches the actual code organization |
| Level configuration differs unexpectedly between environments | Different profile specific configuration files set conflicting levels | Review every profile's configuration for the actual applied level |

> **Note**
> 
> Keep production running at a conservative default level like INFO or WARN and use targeted temporary overrides through the loggers endpoint for active investigations.

---

## 12. Testing Performance & Security

### Testing

Test that critical log statements appear at the configured production threshold rather than being accidentally suppressed.

### Performance

Excessive logging at a low level like DEBUG or TRACE across a busy application can add real measurable overhead and storage cost.

### Security

A more verbose level can inadvertently capture more sensitive detail which the dedicated sensitive data in logs topic later in this module covers directly.

---

## 13. Best Practices

- Run production at a conservative default level like INFO or WARN
- Scope verbose levels narrowly to the specific package under investigation
- Use the loggers endpoint for temporary runtime adjustments rather than a redeploy
- Choose the appropriate level for each log statement deliberately
- Review level configuration consistency across every environment

### Key Takeaway

1. Log levels form an ordered hierarchy from TRACE through ERROR
2. A configured threshold determines which statements get emitted
3. Per package overrides allow finer grained control than one global setting
4. The loggers endpoint enables instant runtime adjustment without a restart

