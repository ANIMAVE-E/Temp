# Health Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-health-endpoint

*The health endpoint aggregates results from every registered health indicator into one single overall status representing the application's wellbeing.*

![Several health indicators aggregated together by the health endpoint into one single overall status](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094514657-912715349.png)

---

## 1. What is the Health Endpoint?

The health endpoint is one of Actuator's most commonly used endpoints reporting whether an application is currently considered healthy.

It reports one of four standard status values summarizing the application's overall condition.

That overall status is computed by aggregating results from every individual health indicator registered in the application.

This topic sets up the deeper coverage of health indicators and custom health indicators later in this module.

> 💡 **Definition**
> 
> The health endpoint reports one aggregated status value summarizing an application's overall wellbeing computed from every registered individual health indicator.

---

## 2. Why the Health Endpoint Matters

A load balancer or orchestrator needs one simple reliable signal to decide whether an instance should keep receiving traffic.

The health endpoint gives exactly that single reliable signal without requiring custom monitoring logic to be built from scratch.

### What the Health Endpoint Provides

- One simple status a load balancer or orchestrator can poll automatically
- Automatic aggregation across every registered health indicator
- Standard status values recognized broadly across monitoring tooling
- Support for Kubernetes style liveness and readiness probe groups

---

## 3. Analogy: A Single Status Light Aggregated From Many Vital Sign Monitors

Think of the health endpoint like a hospital's single overall patient status light aggregated automatically from many individual vital sign monitors.

> 💡 **Analogy**
> 
> A nurse glancing at one status light does not need to check the heart rate blood pressure and oxygen monitors individually every time. The status light already reflects the worst reading among them. The health endpoint gives a running application that same convenient single glance summary.

![Several individual vital sign monitors feeding into one single overall patient status light](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094515221-854796451.png)

---

## 4. Core Concepts

A short set of standard status values covers everything the health endpoint can report.

### 4.1 UP

This status means the application and everything it depends on are considered functioning normally.

### 4.2 DOWN And OUT_OF_SERVICE

These statuses both indicate a genuine problem with DOWN typically representing an unexpected failure and OUT_OF_SERVICE representing a deliberate unavailability.

### 4.3 UNKNOWN

This status appears when a health indicator cannot determine its own condition confidently.

![The four health status values UP DOWN OUT_OF_SERVICE and UNKNOWN](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094515788-665304136.png)

---

## 5. How It Works

Every registered health indicator contributes its own individual result to the final aggregated status.

1. A client requests the health endpoint
2. Every registered health indicator is queried for its own individual status
3. The worst reported status among all of them determines the overall result
4. That single aggregated status is returned to the caller
5. Optional detail about each individual indicator may also be included depending on configuration

![Every registered health indicator queried with the worst reported status determining the final aggregated result](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094516370-120842985.png)

---

## 6. Architecture & Components

A few pieces work together to produce the health endpoint's aggregated result.

- Individual health indicators such as a database or disk space check
- The health aggregation logic combining every indicator's result
- Configurable detail visibility controlling how much information is exposed
- Optional liveness and readiness groups for orchestrator integration

| Status | Meaning |
|---|---|
| UP | Everything is functioning normally |
| DOWN | A genuine unexpected failure occurred |
| OUT_OF_SERVICE | The application is deliberately unavailable |
| UNKNOWN | A health indicator could not confidently determine its status |

---

## 7. Setup & Configuration

The health endpoint is exposed by default once the Actuator starter is added as covered in the previous topic.

**bash**

```bash
curl http://localhost:8080/actuator/health
```

This returns a simple UP or DOWN status without any additional configuration required.

---

## 8. Basic Implementation

Showing full detail requires an explicit configuration change.

**yaml**

```yaml
management: endpoint: health: show-details: always
```

With this setting the health endpoint response includes the individual status of every contributing health indicator rather than just the aggregated summary.

---

## 9. Advanced Concepts

Liveness and readiness groups extend the health endpoint specifically for container orchestration.

### 9.1 Liveness And Readiness Groups

Kubernetes distinguishes between a liveness check confirming the application has not crashed and a readiness check confirming it is ready to receive traffic. Actuator exposes both as separate groups under the health endpoint.

### 9.2 show-details Control

Controlling exactly who sees detailed health information is an important security consideration covered further in the Actuator security topic later in this module.

![A liveness group and a readiness group both supporting Kubernetes style probes](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094516904-453812450.png)

---

## 10. Practical / Real-World Usage

A database outage propagating through to a load balancer decision shows the health endpoint working end to end.

- The database connection is lost unexpectedly
- The database health indicator reports DOWN
- The overall health endpoint aggregates that into a DOWN result
- A load balancer polling this endpoint removes the affected instance from rotation automatically

![A lost database connection causing the health endpoint to report DOWN and a load balancer removing the instance from rotation](../images/spring-boot-microservices-a-to-z-health-endpoint/1788094517488-87747513.png)

---

## 11. Error Handling & Troubleshooting

Most health endpoint problems come from unexpected aggregation results or hidden detail.

| Problem | Likely Cause | Fix |
|---|---|---|
| The overall status reports DOWN unexpectedly | One specific health indicator is failing and dragging down the aggregate | Enable show-details to identify which specific indicator is failing |
| Detailed health information never appears | show-details remains at its restrictive default setting | Explicitly configure show-details according to the intended audience |
| A Kubernetes liveness probe behaves unexpectedly | The liveness group was never configured to match the deployment's expectations | Configure the liveness and readiness groups explicitly for the deployment |
| Sensitive information leaks through health details | show-details was set too permissively for a publicly reachable endpoint | Restrict detail visibility appropriately as covered in the Actuator security topic |

> **Note**
> 
> Detailed health information can reveal sensitive internal details. Configure show-details deliberately rather than leaving it at an overly permissive default in production.

---

## 12. Testing Performance & Security

### Testing

Test that the health endpoint correctly reports DOWN when a critical dependency like the database becomes unavailable.

### Performance

Health checks are designed to be lightweight and fast since they may be polled very frequently by monitoring infrastructure.

### Security

Restrict detailed health information to authorized callers only since it can reveal internal infrastructure details to an attacker.

---

## 13. Best Practices

- Integrate the health endpoint directly with load balancer and orchestrator health checks
- Configure liveness and readiness groups explicitly for Kubernetes deployments
- Restrict show-details appropriately based on the caller's authorization level
- Keep individual health indicators lightweight since they may be polled frequently
- Monitor health endpoint results actively rather than only reacting to outages after the fact

### Key Takeaway

1. The health endpoint aggregates every registered health indicator into one overall status
2. UP DOWN OUT_OF_SERVICE and UNKNOWN are the four standard status values
3. Liveness and readiness groups support Kubernetes style container orchestration
4. show-details controls exactly how much detail the endpoint reveals to a caller

