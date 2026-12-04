# Open

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-open

*Open is where the breaker stops sending any calls at all so every call during this state fails immediately without trying the dependency that already showed it was struggling.*

![Closed covered the normal state where every call passes through while open is where the breaker stops sending any calls at all since every call during this state fails immediately without trying the dependency](../images/spring-boot-microservices-a-to-z-open/1788250250298-679371728.png)

---

## 1. What is the Open State?

Calls are rejected instantly without touching the dependency.

A configured wait duration determines how long open lasts.

The fallback method becomes the only result callers ever see.

> 💡 **Definition**
> 
> Open is the protective circuit breaker state where every call is rejected instantly without reaching the dependency for a configured wait duration during which any fallback method is the only result callers receive.

---

## 2. Why the Open State Matters

Setting an open state duration that is far too short sends test traffic back before a struggling dependency has any real chance to recover.

Setting an open state duration matched to realistic recovery time instead gives the dependency enough room to stabilize before testing resumes.

### What The Open State Provides

- Immediate failure instead of wasted time waiting on a doomed call
- Real recovery room for a struggling dependency free of added traffic
- A predictable pause before testing resumes
- Consistent fallback behavior for every caller during the outage window

---

## 3. Analogy: A Road Closed Sign

Picture a road closed sign blocking traffic from a washed out bridge where drivers are turned away before ever reaching the damaged section and no one wastes time approaching a bridge that cannot be crossed.

> 💡 **Analogy**
> 
> A road closed sign blocking traffic from a washed out bridge has drivers turned away before ever reaching the damaged section. No one wastes time approaching a bridge that cannot be crossed anyway. The open state turns callers away that same upfront way.

![A road closed sign blocking traffic from a washed out bridge where drivers are turned away before ever reaching the damaged section and no one wastes time approaching a bridge that cannot be crossed](../images/spring-boot-microservices-a-to-z-open/1788250250877-161501715.png)

---

## 4. Core Concepts

A few core ideas define exactly what the open state does.

### 4.1 Instant Rejection

Calls are rejected instantly without touching the dependency.

### 4.2 A Configured Wait Duration

A configured wait duration determines how long open lasts.

### 4.3 The Only Visible Result

The fallback method becomes the only result callers ever see.

![Core open state ideas including calls are rejected instantly without touching the dependency a configured wait duration determines how long open lasts and the fallback method becomes the only result callers ever see](../images/spring-boot-microservices-a-to-z-open/1788250251444-493927834.png)

---

## 5. How It Works

A wait timer governs exactly how long the breaker stays in its protective open state.

1. The breaker transitions into open after crossing its failure threshold
2. A wait timer starts counting down from the configured duration
3. Every incoming call during this period is rejected immediately
4. The wait timer expiring moves the breaker into half open

![Breaker transitioning into open after crossing its failure threshold a wait timer starting counting down from the configured duration every incoming call during this period being rejected immediately and the wait timer expiring moving the breaker into half open](../images/spring-boot-microservices-a-to-z-open/1788250252050-408901006.png)

---

## 6. Architecture & Components

The open state is implemented as a simple rejection path paired with a countdown timer.

- A wait duration in open state setting controlling the countdown
- An immediate rejection path bypassing the protected call entirely
- The fallback method invoked for every rejected call
- A timer that triggers the transition into half open once it expires

| Duration Choice | Tradeoff |
|---|---|
| Setting an open state duration that is far too short | Sends test traffic back before a struggling dependency has any real chance to recover |
| Setting an open state duration matched to realistic recovery time instead | Gives the dependency enough room to stabilize before testing resumes |

---

## 7. Setup & Configuration

The wait duration in open state setting controls exactly how long the breaker stays protective.

**yaml**

```yaml
resilience4j:
  circuitbreaker:
    instances:
      searchIndex:
        wait-duration-in-open-state: 60s
```

This exact configuration keeps the search index breaker open for a full minute before it even attempts a test call.

---

## 8. Basic Implementation

Handling the rejection exception explicitly lets calling code react to an open breaker distinctly from other failures.

**java**

```java
@CircuitBreaker(name = "searchIndex", fallbackMethod = "searchFallback")
public List<Result> search(String query) {
    return searchClient.query(query);
}

public List<Result> searchFallback(String query, CallNotPermittedException e) {
    return resultCache.getLastKnown(query);
}
```

This exact fallback recognizes the specific exception thrown when the breaker is open and responds with cached results.

---

## 9. Advanced Concepts

Choosing too short a duration versus one matched to realistic recovery time dramatically affects how safely a dependency recovers.

### 9.1 Too Short A Duration

Setting an open state duration that is far too short sends test traffic back before a struggling dependency has any real chance to recover.

### 9.2 A Realistic Duration

Setting an open state duration matched to realistic recovery time instead gives the dependency enough room to stabilize before testing resumes.

![Setting an open state duration that is far too short sending test traffic back before a struggling dependency has any real chance to recover compared to setting an open state duration matched to realistic recovery time instead giving the dependency enough room to stabilize before testing resumes](../images/spring-boot-microservices-a-to-z-open/1788250252678-558695388.png)

---

## 10. Practical / Real-World Usage

A search index reindexing job shows exactly how the open state protects users during a known temporary disruption.

- A search index becomes unresponsive during a reindexing job
- The breaker opens and blocks search calls for the job's expected duration
- Users see cached results instead of repeated search errors
- The reindexing job finishes without any added load from retried searches

![Search index becoming unresponsive during a reindexing job with the breaker opening and blocking search calls for the job's expected duration so users see cached results instead of repeated search errors](../images/spring-boot-microservices-a-to-z-open/1788250253259-19763575.png)

---

## 11. Error Handling & Troubleshooting

Most open state issues trace back to a wait duration mismatched with real dependency recovery time.

| Problem | Likely Cause | Fix |
|---|---|---|
| The breaker reopens repeatedly after each test attempt | The wait duration is too short for the dependency to recover | Increase the wait duration to match realistic recovery time |
| Users experience an unnecessarily long outage | The wait duration is set far longer than the dependency needs | Reduce the wait duration once real recovery time is better understood |
| Fallback responses feel stale during a long open period | The fallback source such as a cache has not been refreshed recently | Refresh fallback data sources independently of the breaker state |
| Rejected calls are not distinguished from other failures | The specific rejection exception was never handled separately | Catch the call not permitted exception explicitly in the fallback |

> **Note**
> 
> The open state only protects a dependency effectively when its wait duration reflects how long that dependency really needs to recover.

---

## 12. Testing Performance & Security

### Testing

Verify calls are rejected immediately throughout the open period and that the transition to half open happens on schedule.

### Performance

Instant rejection during open keeps latency low for callers instead of letting them wait on calls that would fail anyway.

### Security

The open state also limits exposure if a dependency's failure was caused by an ongoing attack rather than an accidental issue.

---

## 13. Best Practices

- Set wait duration based on realistic dependency recovery time
- Keep fallback data sources fresh independent of breaker state
- Handle the rejection exception distinctly from other failure types
- Monitor how often and how long breakers spend in the open state
- Communicate expected outage windows to users when possible

### Key Takeaway

1. Open rejects every call instantly without touching the struggling dependency
2. Its wait duration should reflect realistic recovery time
3. Fallback methods become the only result callers see during this state
4. The next topic covers half open the cautious test phase that follows

