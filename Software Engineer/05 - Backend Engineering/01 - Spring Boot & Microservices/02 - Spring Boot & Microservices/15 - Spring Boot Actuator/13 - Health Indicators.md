# Health Indicators

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-health-indicators

*Health indicators are the individual checks such as disk space and database connectivity that together feed into the overall health endpoint earlier in this module.*

![Disk space DataSource and ping health indicators all feeding into the overall health endpoint aggregation](../images/spring-boot-microservices-a-to-z-health-indicators/1788100907382-691566719.png)

---

## 1. What are Health Indicators?

A health indicator is one individual check contributing its own status to the aggregated overall result the health endpoint reports.

Spring Boot ships several built in indicators covering common concerns like disk space and database connectivity.

These indicators are auto configured automatically based on which dependencies are present on the application's classpath.

This topic covers the built in indicators while the next topic covers building an entirely custom one from scratch.

> 💡 **Definition**
> 
> Health indicators are individual checks such as disk space or database connectivity that each contribute their own status to the aggregated overall health endpoint result.

---

## 2. Why Health Indicators Matter

The overall health endpoint is only as meaningful as the specific indicators feeding into it.

Understanding which indicators are active and what they check is essential for correctly interpreting a health endpoint result.

### What Health Indicators Provide

- Individual focused checks each covering one specific operational concern
- Automatic activation based on which dependencies are present
- Early warning for a problem like low disk space before it becomes a total failure
- The building blocks the overall health endpoint aggregates together

---

## 3. Analogy: Each Individual Vital Sign Monitor Feeding The Overall Status Light

Think of health indicators like each individual vital sign monitor in a hospital feeding into the single overall patient status light in the health endpoint topic.

> 💡 **Analogy**
> 
> A heart rate monitor and an oxygen level monitor each perform their own specific measurement independently. The overall status light simply reflects the worst reading among every individual monitor. Health indicators play that same individual monitoring role each contributing their own specific check to the health endpoint's aggregated result.

![Individual heart rate and oxygen level monitors each feeding into a single overall status light](../images/spring-boot-microservices-a-to-z-health-indicators/1788100907924-709073418.png)

---

## 4. Core Concepts

A few ideas cover how built in health indicators work.

### 4.1 The Built In Indicator Catalog

Spring Boot ships indicators covering disk space database connectivity and several other common infrastructure concerns out of the box.

### 4.2 Auto Configuration By Classpath Presence

An indicator like the DataSource health indicator only activates automatically when a datasource dependency is present on the classpath.

### 4.3 The Indicator Naming Convention

Each indicator's simple class name minus its suffix becomes the key under which its individual status appears in the detailed health response.

![Health indicator concepts including the built in catalog classpath based auto configuration and the naming convention](../images/spring-boot-microservices-a-to-z-health-indicators/1788100908495-284068262.png)

---

## 5. How It Works

Indicators activate automatically at startup and run their checks whenever the health endpoint is requested.

1. The application starts and its classpath is scanned for relevant dependencies
2. Matching health indicators are automatically registered based on what is present
3. The health endpoint is later requested by a client
4. Every registered indicator runs its own individual check
5. Each indicator's result contributes to the overall aggregated status

![Classpath scanning auto registering matching health indicators that each run their own check when the health endpoint is requested](../images/spring-boot-microservices-a-to-z-health-indicators/1788100909094-671976723.png)

---

## 6. Architecture & Components

A few common built in indicators cover the most typical operational concerns.

- DiskSpaceHealthIndicator checking available disk space against a threshold
- DataSourceHealthIndicator confirming a working database connection
- PingHealthIndicator confirming the application itself is responsive
- Additional indicators activating automatically for other detected dependencies

| Indicator | What It Checks |
|---|---|
| DiskSpaceHealthIndicator | Available disk space against a configured threshold |
| DataSourceHealthIndicator | A working connection to the configured database |
| PingHealthIndicator | Basic application responsiveness |

---

## 7. Setup & Configuration

No manual setup is needed for built in indicators to activate since they auto configure based on classpath presence.

**bash**

```bash
curl http://localhost:8080/actuator/health
```

Adding a database dependency to the project automatically activates the DataSource health indicator with no additional code required.

---

## 8. Basic Implementation

Adjusting the disk space threshold shows configuring a built in indicator's behavior.

**yaml**

```yaml
management: health: diskspace: threshold: 100MB
```

This configures the disk space indicator to report DOWN once available space drops below one hundred megabytes.

---

## 9. Advanced Concepts

Disabling a specific indicator and organizing indicators into groups both matter as an application matures.

### 9.1 Disabling A Specific Indicator

**yaml**

```yaml
management: health: ping: enabled: false
```

### 9.2 Indicator Groups

Individual indicators can be organized into the liveness and readiness groups in the health endpoint topic letting different indicators inform different orchestration signals.

![Every auto configured indicator with one specific indicator disabled while the remaining ones continue contributing](../images/spring-boot-microservices-a-to-z-health-indicators/1788100909627-574935850.png)

---

## 10. Practical / Real-World Usage

A disk space warning shows a built in indicator catching a problem before it becomes catastrophic.

- Available disk space gradually drops below the configured threshold
- The disk space indicator reports DOWN reflecting that condition
- The overall health endpoint aggregates that into an overall DOWN status
- An alert fires giving the team time to act before the disk fills completely

![Disk space running low causing the disk space indicator and overall health endpoint to report DOWN triggering an alert](../images/spring-boot-microservices-a-to-z-health-indicators/1788100910193-384152218.png)

---

## 11. Error Handling & Troubleshooting

Most health indicator problems come from an unexpectedly activated or deactivated built in indicator.

| Problem | Likely Cause | Fix |
|---|---|---|
| An expected indicator never appears in health details | The relevant dependency was never present on the classpath at all | Confirm the dependency triggering that indicator is included |
| The overall status reports DOWN unexpectedly | One specific indicator's threshold or condition is being crossed | Enable show-details as covered in the health endpoint topic to identify the specific cause |
| An unwanted indicator affects the overall aggregated status | That indicator was never explicitly disabled | Disable the specific unwanted indicator through configuration |
| Disk space alerts fire far too early or too late | The configured threshold does not match the actual operational need | Adjust the disk space threshold to a appropriate value |

> **Note**
> 
> An unexpected DOWN status usually traces back to exactly one specific indicator. Enable detailed health output to identify it quickly rather than guessing.

---

## 12. Testing Performance & Security

### Testing

Test that each critical indicator correctly reports DOWN when its underlying condition degrades such as a lost database connection.

### Performance

Individual health indicators are designed to be lightweight but a slow indicator check can delay the overall health response noticeably.

### Security

Detailed indicator output can reveal internal infrastructure details and should be restricted appropriately as covered in the health endpoint and Actuator security topics.

---

## 13. Best Practices

- Understand exactly which built in indicators are active for a given application
- Configure thresholds like disk space to meaningful operational values
- Disable indicators that are not relevant to a specific deployment
- Organize indicators into liveness and readiness groups appropriately for orchestration
- Investigate detailed health output whenever the aggregated status is unexpected

### Key Takeaway

1. Health indicators are individual checks feeding into the overall health endpoint
2. Built in indicators auto configure based on which dependencies are present
3. Configuration lets a team adjust thresholds or disable specific indicators
4. The next topic covers building a fully custom health indicator from scratch

