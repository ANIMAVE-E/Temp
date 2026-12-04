# Trace Sampling

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-trace-sampling

*Trace sampling decides which requests get traced in the first place since tracing every request at high volume would overwhelm storage and network capacity.*

![Jaeger and zipkin covered where completed traces end up stored while trace sampling decides which requests get traced in the first place since tracing every request at high volume would overwhelm storage and network](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326419050-101047759.png)

---

## 1. What is Trace Sampling?

A probability sampler traces a request based on a fixed chance.

A rate limiting sampler caps how many traces are kept per second.

The sampling decision is made once and propagated across services.

> 💡 **Definition**
> 
> Trace sampling is the strategy that decides which requests get fully traced where a probability sampler traces a request based on a fixed chance a rate limiting sampler caps how many traces are kept per second and the decision is made once and propagated across services.

---

## 2. Why Trace Sampling Matters

Letting each service make its own independent sampling decision produces broken traces with missing spans from unsampled services.

Propagating one head sampling decision across the whole request instead keeps every trace complete across all participating services.

### What Consistent Sampling Provides

- Complete traces instead of broken partial ones
- Lower storage and network cost at high request volume
- Predictable backend load regardless of traffic spikes
- A representative view of system behavior without full capture

---

## 3. Analogy: A Quality Inspector

Picture a quality inspector checking every tenth item off a factory line where checking every item would slow the line to a crawl and checking a representative sample still catches most problems early.

> 💡 **Analogy**
> 
> A quality inspector checking every tenth item off a factory line knows checking every item would slow the line to a crawl. Checking a representative sample still catches most problems early without stopping production. Trace sampling gives tracing systems that same balance between coverage and cost.

![A quality inspector checking every tenth item off a factory line where checking every item would slow the line to a crawl and checking a representative sample still catches most problems early](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326420499-780110533.png)

---

## 4. Core Concepts

A few core ideas define exactly how trace sampling behaves.

### 4.1 Probability Sampling

A probability sampler traces a request based on a fixed chance.

### 4.2 Rate Limiting Sampling

A rate limiting sampler caps how many traces are kept per second.

### 4.3 Propagated Decisions

The sampling decision is made once and propagated across services.

![Core sampling ideas including a probability sampler traces a request based on a fixed chance a rate limiting sampler caps how many traces are kept per second and the sampling decision is made once and propagated across services](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326421332-45912961.png)

---

## 5. How It Works

A single decision made at the start of a request travels with it through every downstream call.

1. A request arrives at the first service in the chain
2. The sampler evaluates its rule and makes a keep or drop decision
3. The decision is stamped on the trace context and propagated downstream
4. Every downstream service honors the same keep or drop decision

![Request arriving at the first service in the chain the sampler evaluating its rule and making a keep or drop decision the decision being stamped on the trace context and propagated downstream and every downstream service honoring the same keep or drop decision](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326422127-560499699.png)

---

## 6. Architecture & Components

Sampling logic sits at the edge of tracing instrumentation before any span is exported.

- A sampler configured with a strategy such as probability or rate limiting
- A trace context carrying the sampled flag across service boundaries
- Instrumentation that checks the flag before exporting any span
- A central configuration source controlling the sampling strategy

| Sampling Approach | Tradeoff |
|---|---|
| Letting each service make its own independent sampling decision | Produces broken traces with missing spans from unsampled services |
| Propagating one head sampling decision across the whole request instead | Keeps every trace complete across all participating services |

---

## 7. Setup & Configuration

Configuring a probability sampler needs only a percentage expressed as a decimal.

**yaml**

```yaml
management:
  tracing:
    sampling:
      probability: 0.1
```

This exact configuration samples roughly ten percent of all incoming requests while dropping the rest.

---

## 8. Basic Implementation

Always sampling requests carrying an explicit debug header is a common override on top of probability sampling.

**java**

```java
if (request.getHeader("X-Debug-Trace") != null) {
    return SamplingResult.recordAndSample();
}
return SamplingResult.drop();
```

This exact override guarantees a full trace whenever the debug header is present regardless of the configured sampling rate.

---

## 9. Advanced Concepts

Choosing per service sampling versus one propagated decision changes whether traces stay complete under load.

### 9.1 Independent Sampling

Letting each service make its own independent sampling decision produces broken traces with missing spans from unsampled services.

### 9.2 Head Based Sampling

Propagating one head sampling decision across the whole request instead keeps every trace complete across all participating services.

![Letting each service make its own independent sampling decision producing broken traces with missing spans from unsampled services compared to propagating one head sampling decision across the whole request instead which keeps every trace complete across all participating services](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326422795-400073396.png)

---

## 10. Practical / Real-World Usage

Reacting to backend overload during a traffic spike shows exactly how tunable sampling protects the tracing system itself.

- A tracing backend starts falling behind during a peak traffic event
- The team lowers the sampling rate to reduce storage and network load
- The backend stabilizes while still capturing a representative trace set
- Debug headers still force full traces for targeted investigations

![Tracing backend starting to fall behind during a peak traffic event with the team lowering the sampling rate to reduce storage and network load so the backend stabilizes while still capturing a representative trace set](../images/spring-boot-microservices-a-to-z-trace-sampling/1788326423449-838412791.png)

---

## 11. Error Handling & Troubleshooting

Most sampling issues trace back to inconsistent configuration across services or a rate that no longer matches real traffic.

| Problem | Likely Cause | Fix |
|---|---|---|
| Traces show missing spans from some services | One service uses a different sampling configuration | Align sampling configuration across every participating service |
| The tracing backend falls behind under load | The sampling rate is too high for current traffic volume | Lower the sampling rate or switch to a rate limiting sampler |
| Important error requests are never captured | Probability sampling alone skips rare error cases | Add a rule that always samples requests ending in an error |
| Debug traces do not appear despite the header | The override rule was not applied before the default sampler ran | Verify the debug override runs before the default sampling rule |

> **Note**
> 
> Trace sampling only protects a tracing backend when the same decision is honored consistently by every service in the request chain.

---

## 12. Testing Performance & Security

### Testing

Verify a request tagged for sampling produces a complete trace across every service it touches.

### Performance

A well tuned sampling rate is often the single biggest lever for controlling tracing infrastructure cost.

### Security

Debug sampling overrides should require an authenticated header rather than a value any client can set freely.

---

## 13. Best Practices

- Align sampling configuration across every service in the platform
- Always sample requests that end in an error regardless of rate
- Use rate limiting sampling when traffic volume is unpredictable
- Protect debug sampling overrides behind an authenticated header
- Monitor tracing backend load and adjust the sampling rate as needed

### Key Takeaway

1. Trace sampling controls which requests get fully traced
2. A propagated head decision keeps traces complete across services
3. Probability and rate limiting are the two common sampling strategies
4. The next topic covers propagating trace context over HTTP calls

