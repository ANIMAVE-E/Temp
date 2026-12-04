# Custom Health Indicators

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-health-indicators

*A custom health indicator reports whether one specific dependency is truly working so the actuator health endpoint reflects real operational readiness.*

![Separate health checks for a database cache and payment gateway all combining into one overall health status](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508137389-963515.png)

---

## 1. What is a Custom Health Indicator?

A HealthIndicator implementation reports the status of one specific dependency or capability.

The actuator health endpoint invokes every registered indicator and combines their results into one overall status.

Each indicator can report UP DOWN or OUT_OF_SERVICE along with arbitrary detail information.

> 💡 **Definition**
> 
> A custom health indicator is a bean implementing HealthIndicator that reports whether a specific dependency such as a database or external API is currently working. It returns a Health object carrying a status and optional detail fields. The actuator health endpoint aggregates every registered indicator using the worst reported status to decide the application's overall health.

---

## 2. Why Custom Health Indicators Matter

A generic health check confirming the application context started says nothing about whether a critical downstream dependency is reachable.

Custom indicators give an accurate picture of real operational readiness rather than just process liveness.

### What Custom Health Indicators Enable

- Accurate readiness reporting reflecting whether critical dependencies are reachable in practice
- Detailed diagnostic information attached to each check for faster incident triage
- Load balancers and orchestrators making routing decisions based on real dependency health
- Early detection of a degraded dependency before it causes widespread request failures

---

## 3. Analogy: The Pre-Flight Checklist

A pilot checks fuel engines and hydraulics individually rather than simply confirming the aircraft exists before declaring it ready to fly.

> 💡 **Analogy**
> 
> A pilot runs through a pre-flight checklist verifying fuel level engine function and hydraulic pressure individually rather than just confirming the aircraft is parked on the runway. Only once every individual check passes does the pilot declare the aircraft ready to fly. Custom health indicators work the same way. Each one verifies one specific dependency and only when every check passes does the application report itself fully healthy.

![A pilot checking fuel engines and hydraulics individually before declaring the aircraft ready to fly](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508138444-879522436.png)

---

## 4. Core Concepts

Every custom indicator follows the same contract and feeds into the same aggregation step.

### 4.1 The HealthIndicator Interface And Health Builder

Implementing health returns a Health object built with Health.up or Health.down along with optional detail entries.

### 4.2 Aggregation Into The Overall Status

Actuator combines every registered indicator's status choosing the worst one to represent the application's overall health.

![A HealthIndicator building a status through the Health builder that gets aggregated into the overall application status](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508139157-378861845.png)

---

## 5. How It Works

The health endpoint invokes every registered indicator fresh on each request rather than caching a stale result.

1. A client requests the actuator health endpoint
2. Every registered HealthIndicator bean is invoked to produce a fresh Health result
3. All the individual Health objects are collected together
4. The worst status among them determines the overall status returned in the combined response

![The health endpoint invoking every indicator collecting their results and returning the worst status as the combined response](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508139806-984151182.png)

---

## 6. Architecture & Components

Health status values follow a consistent set of meanings across every indicator.

- UP meaning the checked dependency is working normally
- DOWN meaning the checked dependency is failing or unreachable
- OUT_OF_SERVICE meaning the dependency is intentionally unavailable such as during maintenance
- UNKNOWN meaning the indicator could not determine a definitive status

| Status | Meaning |
|---|---|
| UP | Dependency is healthy and reachable |
| DOWN | Dependency is failing or unreachable |
| OUT_OF_SERVICE | Dependency is intentionally disabled |
| UNKNOWN | Status could not be determined |

---

## 7. Setup & Configuration

Detail information from each indicator is hidden by default and needs an explicit property to show.

**properties**

```properties
# application.properties
management.endpoint.health.show-details=always
```

This setting reveals every indicator's individual status and detail fields in the combined health response.

---

## 8. Basic Implementation

A custom indicator can check whether a critical payment gateway dependency currently responds.

**java**

```java
@Component
public class PaymentGatewayHealthIndicator implements HealthIndicator {

    private final PaymentGatewayClient client;

    public PaymentGatewayHealthIndicator(PaymentGatewayClient client) {
        this.client = client;
    }

    @Override
    public Health health() {
        if (client.ping()) {
            return Health.up().withDetail("gateway", "reachable").build();
        }
        return Health.down().withDetail("gateway", "unreachable").build();
    }
}
```

This indicator appears under its own name inside the aggregate health response alongside every other registered check.

---

## 9. Advanced Concepts

Larger applications often organize indicators into separate groups for different purposes.

### 9.1 Health Groups

Grouping indicators into liveness and readiness groups lets an orchestrator query exactly the check relevant to each concern.

### 9.2 Reactive Health Indicators

ReactiveHealthIndicator supports a non blocking check returning a Mono of Health for a fully reactive application stack.

![All health indicators split into liveness and readiness groups reported separately to interested consumers](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508140508-783755699.png)

---

## 10. Practical / Real-World Usage

Custom indicators typically cover every dependency the application cannot function without at all.

- A database connectivity check confirming the connection pool can reach the database
- An external API dependency check confirming a critical third party service responds
- A disk space check using a custom threshold appropriate for this specific workload
- A message queue connectivity check confirming the broker connection is alive

![An application checking database connectivity an external API disk space and message queue connectivity all through the health endpoint](../images/spring-boot-microservices-a-to-z-custom-health-indicators/1788508141175-788045285.png)

---

## 11. Error Handling & Troubleshooting

Most custom health indicator issues come from an unhandled exception or an overly slow check.

| Problem | Likely Cause | Fix |
|---|---|---|
| The whole health endpoint reports DOWN unexpectedly | One indicator threw an unhandled exception which counts as DOWN automatically | Wrap risky logic in a try catch and return an explicit DOWN status with a clear detail |
| The health endpoint responds slowly | One indicator performs a slow network call on every single health check | Cache a recent result briefly or use a fast lightweight connectivity check instead |
| A custom indicator never appears in the response | The class was missing a Component annotation so it was never registered | Confirm the indicator class is a properly registered Spring bean |
| Detail information is missing from the response | show-details was left at its default hidden setting | Set management.endpoint.health.show-details to always or when-authorized |

> **Note**
> 
> An indicator that throws an exception is automatically treated as DOWN by the framework. Relying on that default behavior instead of explicit error handling can make troubleshooting harder since the detail message may be less informative than a deliberately crafted one.

---

## 12. Testing Performance & Security

### Testing

Test each indicator under both a healthy and a simulated failing dependency to confirm it reports the correct status.

### Performance

Keep every indicator fast since orchestrators and load balancers may poll the health endpoint frequently.

### Security

Restrict detailed health information to authorized callers since it can reveal internal infrastructure details.

---

## 13. Best Practices

- Keep every custom indicator fast and avoid a slow blocking call on the hot path
- Handle exceptions explicitly inside an indicator rather than relying on the automatic DOWN fallback
- Use health groups to separate liveness concerns from readiness concerns clearly
- Restrict detailed health output to authorized callers in a production environment
- Only add an indicator for a dependency the application cannot function without at all

### Key Takeaway

1. A custom health indicator reports whether one specific dependency is truly working
2. Actuator aggregates every registered indicator choosing the worst status overall
3. Health groups let liveness and readiness concerns be reported separately
4. Fast well handled indicators give operators and orchestrators an accurate readiness signal

