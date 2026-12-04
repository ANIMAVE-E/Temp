# Logging

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-logging

*Logging captures what happened to every request that passed through so one central log stream covers traffic across every downstream service instead of scattering that visibility across each service alone.*

![Cors covered which browser origins are allowed to call while logging captures what happened to every request that passed through since one central log stream covers traffic across every downstream service](../images/spring-boot-microservices-a-to-z-logging/1788181648285-477904277.png)

---

## 1. What is Gateway Logging?

Request logs capture method path and caller identity.

Response logs capture status code and latency.

Correlation ids tie gateway logs to downstream service logs.

> 💡 **Definition**
> 
> Gateway logging is the practice of recording every request's method path caller identity response status and latency at the single point where all external traffic already passes through.

---

## 2. Why Gateway Logging Matters

Relying only on each individual service's own logs after an incident forces an engineer to correlate timestamps across many separate sources.

Centralizing request level logging at the gateway instead gives one single timeline covering every request across the platform.

### What Centralized Logging Provides

- One searchable timeline instead of many scattered service logs
- Faster incident investigation since correlation happens automatically
- Consistent log format across every route on the platform
- A natural place to capture traffic level metrics for monitoring

---

## 3. Analogy: A Toll Booth Camera

Picture a toll booth camera recording every vehicle that passes through where no car crosses without its plate and time being logged and investigators later replay exactly who went through and when.

> 💡 **Analogy**
> 
> A toll booth camera recording every vehicle that passes through has no car cross without its plate and time being logged. Investigators later replay exactly who went through and when using that one shared record. Gateway logging captures every request that exact same complete way.

![A toll booth camera recording every vehicle that passes through where no car crosses without its plate and time being logged and investigators later replay exactly who went through and when](../images/spring-boot-microservices-a-to-z-logging/1788181648904-497352537.png)

---

## 4. Core Concepts

A few core ideas define exactly what gateway logging captures.

### 4.1 Request Logs

Request logs capture method path and caller identity.

### 4.2 Response Logs

Response logs capture status code and latency.

### 4.3 Correlation Ids

Correlation ids tie gateway logs to downstream service logs.

![Core gateway logging ideas including request logs capture method path and caller identity response logs capture status code and latency and correlation ids tie gateway logs to downstream service logs](../images/spring-boot-microservices-a-to-z-logging/1788181649489-890106070.png)

---

## 5. How It Works

A pre filter and a post filter together capture the complete lifecycle of every request.

1. A request enters the gateway and a logging filter records its details
2. The request is forwarded and the destination eventually responds
3. A post filter logs the response status and total latency
4. Both log entries share one correlation id for easy searching

![Request entering the gateway and a logging filter recording its details the request being forwarded and the destination eventually responding a post filter logging the response status and total latency and both log entries sharing one correlation id](../images/spring-boot-microservices-a-to-z-logging/1788181650105-518262517.png)

---

## 6. Architecture & Components

Gateway logging combines pre and post filters with a correlation id shared across the whole request lifecycle.

- A pre filter logging incoming request details
- A post filter logging response status and latency
- A correlation id generated once and reused across log entries
- A structured log format that downstream tooling can search and aggregate

| Logging Approach | Tradeoff |
|---|---|
| Relying only on each individual service's own logs after an incident | Forces an engineer to correlate timestamps across many separate sources |
| Centralizing request level logging at the gateway instead | Gives one single timeline covering every request across the platform |

---

## 7. Setup & Configuration

Enabling gateway request and response logging exposes traffic details at the info level.

**yaml**

```yaml
logging: level: org.springframework.cloud.gateway: INFO reactor.netty.http.client: INFO
```

This exact configuration surfaces gateway routing decisions and outbound client activity in the application logs.

---

## 8. Basic Implementation

A global filter can log structured request and response details with a shared correlation id.

**java**

```java
@Component
public class RequestLoggingFilter implements GlobalFilter, Ordered { public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) { long start = System.currentTimeMillis(); String path = exchange.getRequest().getPath().value(); return chain.filter(exchange).then(Mono.fromRunnable(() -> { long duration = System.currentTimeMillis() - start; System.out.println(path + " status=" + exchange.getResponse().getStatusCode() + " durationMs=" + duration); })); } public int getOrder() { return 1; }
}
```

This exact filter logs the request path response status and total latency for every request through the gateway.

---

## 9. Advanced Concepts

Choosing scattered per service logs versus centralized gateway logging dramatically affects incident investigation speed.

### 9.1 Scattered Per Service Logs

Relying only on each individual service's own logs after an incident forces an engineer to correlate timestamps across many separate sources.

### 9.2 Centralized Gateway Logging

Centralizing request level logging at the gateway instead gives one single timeline covering every request across the platform.

![Relying only on each individual service's own logs after an incident forcing an engineer to correlate timestamps across many separate sources compared to centralizing request level logging at the gateway instead giving one single timeline covering every request across the platform](../images/spring-boot-microservices-a-to-z-logging/1788181650705-689455967.png)

---

## 10. Practical / Real-World Usage

A customer reported slow checkout shows exactly how centralized logging speeds up investigation.

- A customer reports a slow checkout experience last night
- An engineer searches gateway logs by the reported time window
- The exact slow request and its latency are found within minutes
- No time was spent hunting through several unrelated service logs

![Customer reporting a slow checkout experience last night with an engineer searching gateway logs by the reported time window so the exact slow request and its latency are found within minutes](../images/spring-boot-microservices-a-to-z-logging/1788181651271-999423003.png)

---

## 11. Error Handling & Troubleshooting

Most gateway logging issues trace back to missing correlation ids or logs that are never aggregated.

| Problem | Likely Cause | Fix |
|---|---|---|
| Gateway and service logs cannot be correlated | No shared correlation id was propagated downstream | Attach a correlation id header the logging filter generates |
| Logs are too noisy to be useful | Every field is logged at full verbosity regardless of importance | Trim logged fields to what is needed for investigation |
| Searching logs during an incident takes too long | Logs are not aggregated into a searchable central system | Ship gateway logs to a centralized searchable logging platform |
| Sensitive data appears in gateway logs | Request or response bodies are logged without filtering | Exclude sensitive fields from logged request and response content |

> **Note**
> 
> Gateway logging only delivers fast incident response when logs are aggregated into one searchable system rather than sitting scattered across individual instances.

---

## 12. Testing Performance & Security

### Testing

Verify a request's correlation id appears consistently across both gateway and downstream service logs.

### Performance

Logging adds minor overhead per request so verbosity should be tuned to balance visibility against volume.

### Security

Request and response bodies must be filtered before logging to avoid leaking sensitive customer data.

---

## 13. Best Practices

- Generate and propagate a correlation id for every request
- Ship gateway logs to a centralized searchable logging platform
- Exclude sensitive fields from logged request and response content
- Tune log verbosity to balance visibility against volume
- Include response status and latency in every logged entry

### Key Takeaway

1. Gateway logging captures method path status and latency for every request
2. Correlation ids tie gateway logs to downstream service logs
3. Centralizing logging at the gateway dramatically speeds up incident investigation
4. It becomes the first place engineers look when diagnosing any platform issue

