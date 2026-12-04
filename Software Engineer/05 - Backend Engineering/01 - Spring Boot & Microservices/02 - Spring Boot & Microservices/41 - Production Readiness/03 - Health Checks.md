# Health Checks

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-health-checks

*A health check is a single endpoint that reports whether a running Spring Boot application is actually functioning correctly.*

![Dependencies being checked and reported through the health endpoint producing an up or down status](../images/spring-boot-microservices-a-to-z-health-checks/1788694567811-728512585.png)

---

## 1. What is Health Checks?

Spring Boot Actuator exposes a health endpoint at /actuator/health.

That endpoint aggregates the status of every registered health contributor into one overall result.

A contributor might check a database connection a disk or a message broker.

The result is a simple status such as UP or DOWN along with optional detail.

Health checks build naturally on the production configuration covered earlier in this module since they are usually one of the few endpoints left exposed.

> 💡 **Definition**
> 
> A health check is an Actuator endpoint that reports the aggregated status of an application and its dependencies as UP or DOWN.

---

## 2. Why Health Checks Matter

Load balancers container platforms and monitoring tools all need a fast reliable way to ask an application if it is working.

Without a health check that question can only be answered by guessing from response times or manual inspection.

### What Health Checks Provide

- A single well known endpoint that reports overall application status
- A pluggable way to add custom checks for any dependency
- A foundation the readiness and liveness probes covered next both build on
- Detail that can be hidden or shown depending on who is asking

---

## 3. Analogy: A Doctor's Routine Physical Checkup

Think of a health check like a doctor running through a standard set of vital signs during a routine visit.

> 💡 **Analogy**
> 
> A doctor does not investigate every organ in exhaustive detail during a routine visit. Instead a short list of vital signs gets checked such as pulse blood pressure and temperature. Each one reports fine or not fine and the doctor combines them into one overall impression of health. A Spring Boot health endpoint runs the exact same kind of quick check across its dependencies and rolls the results into one overall status.

![Pulse and blood pressure being checked then combined into an overall reading producing a healthy result](../images/spring-boot-microservices-a-to-z-health-checks/1788694568413-641195513.png)

---

## 4. Core Concepts

A small number of interfaces and properties make up the health check system.

### 4.1 HealthIndicator

A HealthIndicator is a bean that implements a single check and returns a Health object describing its status.

### 4.2 Built In Indicators

Spring Boot ships with indicators for common dependencies such as a datasource a disk and a message broker out of the box.

### 4.3 Status Aggregation

When multiple indicators exist Spring Boot combines their statuses into one overall result using a StatusAggregator.

### 4.4 Detail Visibility

management.endpoint.health.show-details controls whether callers see the full breakdown or only the top level status.

---

## 5. How It Works

A request to the health endpoint triggers every registered indicator in turn.

1. A caller sends a request to /actuator/health
2. Spring Boot invokes every registered HealthIndicator bean
3. Each indicator returns a Health object with a status and optional detail
4. A StatusAggregator combines every individual status into one overall status
5. The endpoint returns the aggregated result as JSON

---

## 6. Architecture & Components

Several pieces cooperate to produce a single trustworthy health response.

- HealthIndicator beans representing individual checks
- HealthContributor as the broader interface indicators implement
- The StatusAggregator combining multiple statuses into one
- The web layer exposing the combined result at /actuator/health

| Indicator | What It Checks | Typical Failure Cause |
|---|---|---|
| DataSourceHealthIndicator | Whether a database connection can be obtained | The database is unreachable or credentials are wrong |
| DiskSpaceHealthIndicator | Whether free disk space is above a threshold | The disk filled up from logs or temp files |
| PingHealthIndicator | Whether the application context itself is alive | Rarely fails unless the context is broken |

---

## 7. Setup & Configuration

Health detail visibility and disk thresholds are both configured through properties.

**yaml**

```yaml
management:
  endpoint:
    health:
      show-details: when-authorized
      status:
        order: DOWN,OUT_OF_SERVICE,UP,UNKNOWN
  health:
    diskspace:
      enabled: true
      threshold: 100MB
```

---

## 8. Basic Implementation

A custom indicator can check any dependency an application actually cares about.

**java**

```java
@Component
public class OrderQueueHealthIndicator implements HealthIndicator {

    private final OrderQueueClient queueClient;

    public OrderQueueHealthIndicator(OrderQueueClient queueClient) {
        this.queueClient = queueClient;
    }

    @Override
    public Health health() {
        if (queueClient.isReachable()) {
            return Health.up().withDetail("queue", "reachable").build();
        }
        return Health.down().withDetail("queue", "unreachable").build();
    }
}
```

Spring Boot automatically discovers this bean and folds its result into the overall health response.

---

## 9. Advanced Concepts

Two nuances matter once health checks power real infrastructure decisions.

### 9.1 Health Groups

Indicators can be organized into named groups such as readiness and liveness so different consumers see different subsets.

### 9.2 Reactive Indicators

A reactive application can implement ReactiveHealthIndicator instead so the check itself does not block a thread.

---

## 10. Practical / Real-World Usage

An order service exposes health checks that a monitoring dashboard polls continuously.

- A dashboard polls /actuator/health every few seconds
- The database indicator briefly reports DOWN during a failover
- The dashboard raises an alert the moment the aggregated status flips
- On-call engineers investigate using the detailed breakdown behind authentication

---

## 11. Error Handling & Troubleshooting

Most health check confusion comes from misunderstanding what a given indicator actually measures.

| Problem | Likely Cause | Fix |
|---|---|---|
| Health always reports UP even during an outage | No custom indicator exists for the failing dependency | Add a HealthIndicator that actually checks that dependency |
| Detail never shows in the response | show-details is set to never | Set show-details to when-authorized or always for trusted callers |
| The endpoint responds slowly | An indicator performs a slow blocking call | Add a timeout inside the indicator or make it reactive |

> **Note**
> 
> A health check is only as useful as the indicators behind it. An endpoint with no real checks will happily report healthy while everything around it is on fire.

---

## 12. Testing Performance & Security

### Testing

Call a custom HealthIndicator directly in a unit test and assert on the returned Health status and detail.

### Performance

Keep every indicator fast since a slow check on the health path can make monitoring itself unreliable.

### Security

Hide detailed dependency information from unauthenticated callers so internal topology is not exposed publicly.

---

## 13. Best Practices

- Add a custom indicator for every dependency that can genuinely take the application down
- Keep each indicator fast and side effect free
- Restrict detailed health output to authenticated or internal callers
- Use groups to separate readiness style checks from liveness style checks
- Alert on the aggregated status rather than polling every dependency separately

### Key Takeaway

1. A health check reports the aggregated status of an application and its dependencies
2. HealthIndicator beans plug custom checks into the standard endpoint
3. Spring Boot combines every indicator into one overall status automatically
4. Readiness and liveness covered next both build directly on this same mechanism

