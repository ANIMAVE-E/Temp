# Logging HTTP Requests

*Spring Boot & Microservices › Application Logging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-16-application-logging/spring-boot-microservices-a-to-z-logging-http-requests

*Logging HTTP requests records every incoming call and its outcome giving a complete traffic level trail independent of any business event logging inside the application code.*

![An HTTP request arriving with a filter logging method path and status producing a full request and response trail](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104643958-232332579.png)

---

## 1. What is Logging HTTP Requests?

Logging HTTP requests records the method path status code and duration of every request handled by a service.

This differs from the business event logging earlier in this module which focuses on meaningful application events rather than raw traffic.

A servlet filter is the natural place to implement this since it sits outside any specific controller and sees every request.

This traffic level trail pairs naturally with MDC and correlation identifiers earlier in this module.

> 💡 **Definition**
> 
> Logging HTTP requests is the practice of recording the method path status code and duration for every request handled by a service.

---

## 2. Why Logging HTTP Requests Matters

Business event logs alone do not show the full picture of raw traffic including failed or unusually slow requests.

A dedicated HTTP request log gives visibility into every single call regardless of whether it triggered a meaningful business event.

### What Logging HTTP Requests Provides

- A complete traffic level trail independent of business logic
- Immediate visibility into response status codes across all requests
- Duration data useful for spotting unusually slow requests
- A natural place to attach correlation and request identifiers

---

## 3. Analogy: A Building Doorman

Think of logging HTTP requests like a doorman recording every single person who enters and exits an office building along with their entry and exit time regardless of what they did once inside.

> 💡 **Analogy**
> 
> A doorman does not need to know what happened in every meeting inside the building. Recording who came in when they left and how long they stayed already provides valuable visibility. Logging HTTP requests plays that exact same role at the edge of a service.

![A doorman at an office building entrance logging everyone entering and exiting with entry and exit times recorded](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104644579-652192141.png)

---

## 4. Core Concepts

A handful of fields cover most of the value in HTTP request logging.

### 4.1 HTTP Method And Path

Recording the method and path identifies exactly which endpoint handled each request.

### 4.2 Response Status Code

Recording the status code makes it immediately clear whether a request succeeded or failed.

### 4.3 Request Duration

Recording how long a request took makes unusually slow requests visible directly in the logs.

![Core HTTP log fields including method and path response status code and request duration](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104645194-829073702.png)

---

## 5. How It Works

A filter wraps the entire request lifecycle to capture start and end timing.

1. A filter starts a timer before the request reaches the controller
2. The request is processed normally by the controller and service layers
3. The filter logs the method status code and duration once processing finishes
4. This happens for every request regardless of what business logic executed

![A filter starting a timer before the request reaches the controller then logging method status and duration once processing finishes](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104645805-708531234.png)

---

## 6. Architecture & Components

HTTP request logging integrates with several mechanisms earlier in this module.

- A servlet filter positioned to see every request regardless of routing
- MDC enriching each entry with correlation context
- Structured logging making duration a queryable field
- Metrics covered later in this module often complementing this raw log trail

| Log Type | Focus |
|---|---|
| Business event logging | Meaningful application milestones |
| HTTP request logging | Raw traffic method status and duration |

---

## 7. Setup & Configuration

A filter bean is registered to intercept every incoming request.

**java**

```java
@Bean
public FilterRegistrationBean<RequestLoggingFilter> requestLoggingFilter() { FilterRegistrationBean<RequestLoggingFilter> bean = new FilterRegistrationBean<>(new RequestLoggingFilter()); bean.addUrlPatterns("/*"); return bean;
}
```

Registering the filter for every URL pattern ensures no request is missed regardless of which controller ultimately handles it.

---

## 8. Basic Implementation

The filter itself measures duration and logs a single summary line.

**java**

```java
long start = System.currentTimeMillis();
filterChain.doFilter(request, response);
long duration = System.currentTimeMillis() - start;
log.info("{} {} {} {}ms", request.getMethod(), request.getRequestURI(), response.getStatus(), duration);
```

This single line captures the method path status code and duration for every request that passes through the filter.

---

## 9. Advanced Concepts

Not every request deserves equal attention and some deserve extra flagging.

### 9.1 Excluding Health Checks

Frequent health check pings can quickly flood a request log with low value entries and are commonly excluded from this logging.

### 9.2 Flagging Unusually Slow Requests

Logging at WARN instead of INFO when duration exceeds a threshold helps unusually slow requests stand out from routine traffic.

![A frequent health check ping excluded from request logging so only genuine traffic is logged](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104646815-408933644.png)

---

## 10. Practical / Real-World Usage

A client calling the order API shows the filter delivering clear traffic visibility.

- A client calls the order API to place a new order
- The filter records the method path status code and duration
- Most requests complete quickly and register as routine entries
- An unusually slow request stands out clearly against the routine baseline

![A client calling the order API with the filter recording method path status and duration and an unusually slow request standing out](../images/spring-boot-microservices-a-to-z-logging-http-requests/1788104647494-714303901.png)

---

## 11. Error Handling & Troubleshooting

Most HTTP request logging problems come from missing coverage or excessive noise.

| Problem | Likely Cause | Fix |
|---|---|---|
| Some requests never appear in the log | The filter is not registered for every URL pattern | Register the filter broadly as shown earlier |
| Logs are flooded with health check noise | Health check pings are not excluded from logging | Exclude known health check paths as covered earlier |
| Slow requests are hard to spot | Duration is recorded but never compared against a threshold | Flag requests above a duration threshold at WARN as covered earlier |
| Status code always shows as unknown | The filter logs status before the response is fully written | Log status after calling the filter chain as shown earlier |

> **Note**
> 
> Exclude noisy low value traffic like health checks from request logging early. Otherwise genuine traffic gets buried under repetitive entries.

---

## 12. Testing Performance & Security

### Testing

Verify the filter logs the correct method status code and duration for a range of request outcomes.

### Performance

A lightweight filter adds negligible overhead but excluding high volume low value traffic keeps log volume manageable.

### Security

Avoid logging full request bodies or headers that might contain sensitive data which the dedicated sensitive data topic later in this module addresses directly.

---

## 13. Best Practices

- Register the filter broadly to cover every request
- Exclude known low value traffic like health checks
- Record method path status code and duration consistently
- Flag unusually slow requests above a duration threshold
- Avoid logging full request bodies that might contain sensitive data

### Key Takeaway

1. HTTP request logging captures raw traffic independent of business events
2. A servlet filter is the natural place to implement it consistently
3. Method path status code and duration are the core fields to capture
4. Excluding noisy low value traffic keeps the resulting trail useful

