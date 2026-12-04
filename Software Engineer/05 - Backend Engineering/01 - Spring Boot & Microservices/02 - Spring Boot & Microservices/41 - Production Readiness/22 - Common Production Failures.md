# Common Production Failures

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-common-production-failures

*Common production failures are the handful of recurring problems that show up again and again across nearly every real Spring Boot deployment.*

![Warning signs being ignored and checked against a known failure pattern leading to a preventable outage](../images/spring-boot-microservices-a-to-z-common-production-failures/1788694590547-482946107.png)

---

## 1. What is Common Production Failures?

Most production incidents are not exotic or unique. They repeat the same handful of patterns across many different teams and systems.

Connection pool exhaustion memory leaks cascading failures and configuration mistakes account for a large share of real incidents.

This closing topic pulls together nearly every earlier topic in this module since each failure pattern traces back to something already covered.

Recognizing these patterns quickly is often more valuable than any single diagnostic tool.

This topic serves as a practical capstone for the whole production readiness module.

> 💡 **Definition**
> 
> Common production failures are the recurring categories of incident such as pool exhaustion memory leaks and cascading failures that appear repeatedly across real Spring Boot deployments.

---

## 2. Why Common Production Failures Matters

Recognizing a familiar pattern immediately shortens an investigation dramatically compared to starting from scratch every time.

Many of these failures are also preventable entirely through the practices covered earlier in this module.

### What Recognizing These Patterns Provides

- Faster diagnosis by matching a symptom to a known category immediately
- A checklist of preventable mistakes to guard against before they happen
- Shared vocabulary across a team for describing what actually went wrong
- A natural connection back to nearly every configuration topic covered in this module

---

## 3. Analogy: An Emergency Room Triage Of Common Complaints

Think of common production failures like the small set of complaints an emergency room sees constantly.

> 💡 **Analogy**
> 
> An emergency room does not treat every patient as a completely novel mystery. A huge share of visits fall into a handful of familiar categories such as a broken bone a bad reaction or chest pain. Experienced staff recognize these patterns instantly from just a few symptoms and immediately know which tests and treatments usually apply. A production engineer builds that same pattern recognition over time for the recurring failure categories a running service tends to hit.

![A patient arriving and being checked against a familiar pattern leading to fast accurate treatment](../images/spring-boot-microservices-a-to-z-common-production-failures/1788694591180-350707384.png)

---

## 4. Core Concepts

A short list of categories covers most of what actually goes wrong in production.

### 4.1 Connection Pool Exhaustion

Every connection is checked out and nothing is available leading directly back to the pool sizing and leak detection covered earlier in this module.

### 4.2 Memory Leaks And OOM

A slow steady climb in memory usage eventually crosses the resource limits covered earlier and triggers a hard restart.

### 4.3 Cascading Failures

A single slow dependency without proper timeout and retry configuration can ripple outward and take down services that depend on it.

### 4.4 Configuration Mistakes

An active profile pointed at the wrong environment or a missing validated property is one of the single most common causes of a bad deployment.

---

## 5. How It Works

Most of these failure patterns follow a similar arc from a small warning sign to a full outage.

1. A small warning sign appears such as a slowly climbing metric or an occasional timeout
2. The warning sign gets ignored or goes unnoticed because no alert is watching it
3. The underlying condition gradually worsens over minutes or hours
4. A threshold gets crossed such as the connection pool filling up completely
5. The failure becomes visible to users all at once even though it was building for a while

---

## 6. Architecture & Components

Each common failure pattern maps directly back to a specific topic covered earlier in this module.

- Connection pool exhaustion tracing back to connection pool configuration
- Memory pressure tracing back to resource limits
- Cascading failures tracing back to timeout and retry configuration
- Bad deployments tracing back to production configuration and configuration validation

| Failure Pattern | Early Warning Sign | Related Earlier Topic |
|---|---|---|
| Connection pool exhaustion | Rising connection wait time metric | Connection Pool Configuration |
| Memory leak | Steadily climbing heap usage over days | Resource Limits |
| Cascading failure | One dependency's errors spreading to callers | Timeout Configuration and Retry Configuration |
| Bad deployment | The wrong profile active after a release | Production Configuration |

---

## 7. Setup & Configuration

A few properties across earlier topics work together specifically to prevent these common failures.

**yaml**

```yaml
spring:
  datasource:
    hikari:
      leak-detection-threshold: 60000
resilience4j:
  circuitbreaker:
    instances:
      inventoryLookup:
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
management:
  health:
    diskspace:
      threshold: 100MB
```

---

## 8. Basic Implementation

A circuit breaker directly prevents the cascading failure pattern by stopping calls to an already struggling dependency.

**java**

```java
@Service
public class InventoryClient {

    @CircuitBreaker(name = "inventoryLookup", fallbackMethod = "fallbackStock")
    public int checkStock(String sku) {
        return restTemplate.getForObject("/stock/" + sku, Integer.class);
    }

    private int fallbackStock(String sku, Throwable throwable) {
        return -1;
    }
}
```

Once the inventory service starts failing consistently the circuit breaker stops sending it more traffic and protects the calling service instead of piling on load it cannot handle.

---

## 9. Advanced Concepts

Two refinements matter once a team wants to move from reacting to these failures toward genuinely preventing them.

### 9.1 Building A Failure Pattern Runbook

Documenting the symptoms and fix for each recurring pattern turns institutional knowledge into something the whole team can use during a stressful incident.

### 9.2 Chaos Testing

Deliberately injecting a failure such as a slow dependency in a controlled test environment verifies that timeouts retries and circuit breakers actually behave as expected before a real incident forces the question.

---

## 10. Practical / Real-World Usage

A team prevents a cascading failure by applying nearly everything covered throughout this module together.

- A payment gateway begins responding slowly during a partial outage
- Timeout configuration prevents any single call from hanging indefinitely
- A circuit breaker opens after the failure rate crosses its threshold and stops sending more traffic
- The order service keeps serving other requests normally instead of collapsing alongside the payment gateway

---

## 11. Error Handling & Troubleshooting

Recognizing which common pattern is in play immediately narrows down where to look first.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests suddenly start timing out waiting for a connection | Connection pool exhaustion from a leak or undersized pool | Check leak detection logs and review pool sizing |
| An instance restarts repeatedly under load | A memory leak eventually crossing the configured resource limit | Capture a heap dump and review resource limit sizing |
| One slow dependency drags down an unrelated service | Missing timeout retry or circuit breaker protection | Add proper timeout and circuit breaker configuration around that dependency |

> **Note**
> 
> The best production incidents are the ones that never happen. Most of the patterns in this topic are preventable through the exact configuration practices covered earlier in this module.

---

## 12. Testing Performance & Security

### Testing

Run periodic chaos style tests that deliberately simulate a slow or failing dependency to confirm protective measures actually work.

### Performance

Many of these failure patterns first appear as a gradual performance regression long before they become an outright outage.

### Security

A cascading failure can sometimes be triggered deliberately as a denial of service so treat resilience configuration as a security control as well as a reliability one.

---

## 13. Best Practices

- Learn to recognize the handful of common failure patterns quickly
- Apply the connection pool timeout retry and resource limit practices from earlier in this module proactively
- Watch for early warning signs in metrics rather than waiting for a full outage
- Protect every external dependency with a timeout and a circuit breaker
- Document each incident so the pattern is recognized even faster next time

### Key Takeaway

1. A small number of recurring patterns explain most real production incidents
2. Connection pool exhaustion memory leaks and cascading failures are among the most common
3. Every pattern in this topic traces directly back to a specific practice covered earlier in this module
4. Proactively applying those practices prevents most of these failures before they ever happen

