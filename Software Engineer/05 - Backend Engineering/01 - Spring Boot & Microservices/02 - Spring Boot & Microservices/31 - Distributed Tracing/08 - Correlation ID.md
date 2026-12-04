# Correlation ID

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-correlation-id-m31

*Correlation ID is the same idea applied before formal tracing tools existed and many platforms still use it alongside or instead of full distributed tracing for simple log based investigation.*

![Context propagation covered carrying trace identity across network calls while correlation id is the same idea applied before formal tracing tools existed since many platforms still use it alongside or instead of full distributed tracing](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325742866-744467626.png)

---

## 1. What is a Correlation ID?

A correlation id is generated or read once at the entry point of a request.

It is attached to log messages emitted by every service in that request.

It serves log correlation even where full span level tracing is not set.

> 💡 **Definition**
> 
> A correlation id is an identifier generated once at the entry point of a request and attached to log messages across every service it touches letting logs be correlated even without full span level tracing.

---

## 2. Why Correlation ID Matters

Treating correlation id and full distributed tracing as competing choices misses that many platforms benefit from running both together.

Using correlation id for simple log search alongside full tracing instead gives teams a quick log lookup and a detailed timeline when needed.

### What Correlation ID Provides

- A simple log searchable identifier requiring no special tooling
- A lightweight complement to full span level distributed tracing
- Accessible investigation for anyone who can search plain text logs
- A fallback that still works even where tracing coverage has gaps

---

## 3. Analogy: A Case File Number

Picture a case file number stamped on every document in an investigation where investigators at different desks all reference the same case number and anyone can pull every related document by that one shared number.

> 💡 **Analogy**
> 
> A case file number stamped on every document in an investigation has investigators at different desks all reference the same case number. Anyone can pull every related document by that one shared number without needing special access. A correlation id ties log entries together that same simple way.

![A case file number stamped on every document in an investigation where investigators at different desks all reference the same case number and anyone can pull every related document by that one shared number](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325743485-597332246.png)

---

## 4. Core Concepts

A few core ideas define exactly how a correlation id behaves.

### 4.1 Generated Once At Entry

A correlation id is generated or read once at the entry point of a request.

### 4.2 Attached To Every Log Message

It is attached to log messages emitted by every service in that request.

### 4.3 Log Correlation Without Full Tracing

It serves log correlation even where full span level tracing is not set.

![Core correlation id ideas including a correlation id is generated or read once at the entry point of a request it is attached to log messages emitted by every service in that request and it serves log correlation even where full span level tracing is not set](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325744082-842387789.png)

---

## 5. How It Works

The correlation id originates at the edge and rides along on every downstream call for log searching.

1. A request arrives at the edge without an existing correlation header
2. The gateway generates one and attaches it to the outgoing request
3. Every downstream service reads that same header and logs against it
4. Searching logs by that one value returns every entry across every service

![Request arriving at the edge without an existing correlation header the gateway generating one and attaching it to the outgoing request every downstream service reading that same header and logging against it and searching logs by that one value returning every entry across every service](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325744665-75772209.png)

---

## 6. Architecture & Components

Correlation id support is simple enough to implement with a header and a logging pattern without a dedicated tracing backend.

- A correlation id header generated once at the platform edge
- A logging filter attaching that id to every log line
- A shared logging pattern including the correlation id consistently
- A centralized log search system supporting search by that id

| Tooling Choice | Tradeoff |
|---|---|
| Treating correlation id and full distributed tracing as competing choices | Misses that many platforms benefit from running both together |
| Using correlation id for simple log search alongside full tracing instead | Gives teams a quick log lookup and a detailed timeline when needed |

---

## 7. Setup & Configuration

A correlation id filter can be layered in even alongside full tracing infrastructure for simple log searchability.

**java**

```java
@Component
public class CorrelationIdFilter implements Filter {
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest httpReq = (HttpServletRequest) req;
        String correlationId = httpReq.getHeader("X-Correlation-Id");
        if (correlationId == null) {
            correlationId = java.util.UUID.randomUUID().toString();
        }
        MDC.put("correlationId", correlationId);
        try {
            chain.doFilter(req, res);
        } finally {
            MDC.remove("correlationId");
        }
    }
}
```

This exact filter reads an incoming correlation id or generates one and places it into the logging context for every log line during that request.

---

## 8. Basic Implementation

A logging pattern that includes the correlation id makes it searchable in every log line.

**yaml**

```yaml
logging:
  pattern:
    console: '%d{HH:mm:ss} [%X{correlationId}] %-5level %logger{36} - %msg%n'
```

This exact pattern includes the correlation id in brackets at the start of every log line for easy visual scanning and searching.

---

## 9. Advanced Concepts

Choosing correlation id versus full tracing as competing options versus complementary tools dramatically affects how well a platform serves different investigation needs.

### 9.1 Treating Them As Competing Choices

Treating correlation id and full distributed tracing as competing choices misses that many platforms benefit from running both together.

### 9.2 Using Them Together

Using correlation id for simple log search alongside full tracing instead gives teams a quick log lookup and a detailed timeline when needed.

![Treating correlation id and full distributed tracing as competing choices missing that many platforms benefit from running both together compared to using correlation id for simple log search alongside full tracing instead giving teams a quick log lookup and a detailed timeline when needed](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325745252-410705051.png)

---

## 10. Practical / Real-World Usage

A support team member without tracing dashboard access shows exactly why correlation id stays valuable.

- A support team member with no tracing dashboard access needs to investigate
- They grep every service's plain text logs for one shared correlation id
- Every relevant log line across the whole platform appears in one search
- No special tooling access was needed to complete the investigation

![Support team member with no tracing dashboard access needing to investigate with them grepping every service's plain text logs for one shared correlation id so every relevant log line across the whole platform appears in one search](../images/spring-boot-microservices-a-to-z-correlation-id-m31/1788325745824-379653586.png)

---

## 11. Error Handling & Troubleshooting

Most correlation id issues trace back to a service that never propagates or logs the shared header.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service's logs never show the correlation id | The logging pattern was never updated to include it | Add the correlation id to that service's logging pattern |
| Downstream services generate their own separate correlation id | The incoming header was never checked before generating a new one | Check for an existing header before generating a fresh correlation id |
| Correlation id and trace id appear inconsistent with each other | The two mechanisms were implemented independently without alignment | Align correlation id generation with the tracing library's trace id where possible |
| Log searches by correlation id return incomplete results | Not every service in the request path was updated consistently | Roll out correlation id support consistently across every service |

> **Note**
> 
> A correlation id only delivers its simple log searchability value when every service in a platform consistently propagates and logs it.

---

## 12. Testing Performance & Security

### Testing

Verify a request touching several services produces log lines everywhere tagged with the exact same correlation id.

### Performance

Generating and logging a correlation id adds negligible overhead compared to the logging that already happens for every request.

### Security

Correlation ids should be treated as non sensitive but random enough to avoid being easily guessed or spoofed.

---

## 13. Best Practices

- Roll out correlation id logging consistently across every service
- Check for an existing incoming header before generating a new value
- Align correlation id with trace id where full tracing is also in use
- Include the correlation id in every service's logging pattern
- Use correlation id as a lightweight complement to full distributed tracing

### Key Takeaway

1. A correlation id is a simple shared identifier attached to logs across services
2. It predates and complements full span level distributed tracing
3. It gives anyone with log access a quick way to correlate a request's journey
4. The next topic covers Micrometer Tracing the library that powers full tracing in Spring

