# Eureka Dashboard

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-eureka-dashboard

*The Eureka Dashboard visualizes registry health for operators so one web page shows every registered instance at a glance instead of anyone needing to query the raw registry api directly.*

![Heartbeats covered how the registry tracks instance health while the Eureka dashboard visualizes that health for operators since one web page shows every registered instance at a glance](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180081882-822910760.png)

---

## 1. What is the Eureka Dashboard?

The dashboard lists every registered application and instance in one place.

It shows renewal rate and self preservation status alongside that list.

It serves as the first stop when diagnosing discovery issues.

> 💡 **Definition**
> 
> The Eureka Dashboard is the built in web page served by a Eureka server showing every registered application and instance along with renewal rate and self preservation status for quick operator visibility.

---

## 2. Why the Eureka Dashboard Matters

Querying the raw registry api to check instance health requires tooling and manual json inspection.

Opening the dashboard in a browser instead gives an immediate visual answer with no tooling needed.

### What the Eureka Dashboard Provides

- An immediate visual view of every registered instance's health
- Renewal rate and self preservation status without any extra query
- A natural first stop for diagnosing discovery related incidents
- Zero tooling requirement beyond a plain web browser

---

## 3. Analogy: An Airport Departure Board

Picture an airport departure board where travelers read one screen instead of asking every gate agent and status updates appear there the moment they change.

> 💡 **Analogy**
> 
> An airport departure board lets travelers read one screen instead of asking every gate agent. Status updates appear there the moment they change without anyone chasing down individual staff. The Eureka Dashboard gives operators that exact same single glance view of instance health.

![An airport departure board where travelers read one screen instead of asking every gate agent and status updates appear there the moment they change](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180082527-877978267.png)

---

## 4. Core Concepts

A few core ideas define exactly what the Eureka Dashboard shows.

### 4.1 Full Registry Listing

The dashboard lists every registered application and instance in one place.

### 4.2 Health And Self Preservation Status

It shows renewal rate and self preservation status alongside that list.

### 4.3 First Stop For Diagnosis

It serves as the first stop when diagnosing discovery issues.

![Core Eureka dashboard ideas including the dashboard lists every registered application and instance it shows renewal rate and self preservation status and it serves as the first stop when diagnosing discovery issues](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180083130-305220900.png)

---

## 5. How It Works

The dashboard renders directly from the registry's live in memory state.

1. An operator opens the Eureka server root url in a browser
2. The server renders the current in state registry as a web page
3. Each application and its instances appear with status colors
4. The operator spots an unhealthy instance without querying any api

![Operator opening the Eureka server root url in a browser the server rendering the current in state registry as a web page each application and its instances appearing with status colors and the operator spotting an unhealthy instance](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180083749-183965982.png)

---

## 6. Architecture & Components

The dashboard is served directly by the same server process that hosts the registry.

- The Eureka server's built in web page renderer
- Live registry state as the data source for the page
- Status indicators reflecting renewal and health per instance
- A self preservation banner shown during widespread renewal drops

| Health Check Method | Tradeoff |
|---|---|
| Querying the raw registry api to check instance health | Requires tooling and manual json inspection |
| Opening the dashboard in a browser instead | Gives an immediate visual answer with no tooling needed |

---

## 7. Setup & Configuration

The dashboard is available by default the moment a Eureka server starts up.

**yaml**

```yaml
server: port: 8761
```

This exact configuration exposes the dashboard at the root url of that port with no additional setup required.

---

## 8. Basic Implementation

Restricting dashboard access is a common addition once it becomes part of an operational workflow.

**yaml**

```yaml
eureka: dashboard: enabled: true
management: server: port: 8762
```

This exact configuration keeps the dashboard active while separating management endpoints onto their own port for tighter access control.

---

## 9. Advanced Concepts

Choosing raw api queries versus the dashboard dramatically affects how quickly an operator can diagnose an issue.

### 9.1 Raw Api Queries

Querying the raw registry api to check instance health requires tooling and manual json inspection.

### 9.2 The Dashboard

Opening the dashboard in a browser instead gives an immediate visual answer with no tooling needed.

![Querying the raw registry api to check instance health requiring tooling and manual json inspection compared to opening the dashboard in a browser instead giving an immediate visual answer with no tooling needed](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180084362-274022717.png)

---

## 10. Practical / Real-World Usage

An on call engineer investigating timeouts shows exactly how fast the dashboard narrows down a problem.

- An on call engineer investigates a service returning timeouts
- The dashboard shows only two of five instances are healthy
- The engineer immediately knows where to focus investigation
- No time is wasted querying raw registry data by hand

![On call engineer investigating a service returning timeouts with the dashboard showing only two of five instances are healthy so the engineer immediately knows where to focus investigation](../images/spring-boot-microservices-a-to-z-eureka-dashboard/1788180084944-108316594.png)

---

## 11. Error Handling & Troubleshooting

Most Eureka Dashboard issues trace back to access restrictions or a stale rendered view.

| Problem | Likely Cause | Fix |
|---|---|---|
| The dashboard cannot be reached at all | Network access to the Eureka server port is blocked | Verify network access and firewall rules for the server port |
| The dashboard shows a self preservation warning banner | Renewal rate across instances dropped below the threshold | Investigate the underlying cause before disabling self preservation |
| An instance shown as up is failing calls | The health check integration is not tied to real application health | Enable client side health check integration for accurate status |
| The dashboard becomes slow with many registered instances | A very large registry adds rendering overhead on each page load | Consider splitting into multiple registries for very large platforms |

> **Note**
> 
> The Eureka Dashboard only shows accurate health when client side health check integration is enabled rather than relying on the default always healthy signal.

---

## 12. Testing Performance & Security

### Testing

Verify the dashboard correctly reflects a manually stopped instance's status after the expiration window passes.

### Performance

Rendering the dashboard adds negligible load compared to the registration and heartbeat traffic the server already handles.

### Security

The dashboard exposes internal host and port details so it should never be reachable from outside the internal network.

---

## 13. Best Practices

- Restrict dashboard access to the internal network only
- Enable client side health check integration for meaningful status colors
- Make the dashboard the default first stop for discovery incident response
- Monitor for repeated self preservation warnings rather than ignoring them
- Document the dashboard url as part of on call runbooks

### Key Takeaway

1. The Eureka Dashboard gives operators an immediate visual view of registry health
2. It requires zero tooling beyond a plain web browser
3. Its accuracy depends on client side health check integration being enabled
4. It should be the natural first stop when discovery related incidents occur

