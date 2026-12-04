# Distributed Failure

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-distributed-failure

*Distributed failure opens a module about calls that can fail across services since one slow or broken service can ripple into many others through the network calls that connect them.*

![Config server high availability closed out the configuration module while distributed failure opens a module about calls that can fail across services since one slow or broken service can ripple into many others](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242840282-118139801.png)

---

## 1. What is Distributed Failure?

A network call can fail in ways a local method call never can.

Partial failures leave some callers succeeding while others fail.

Failures can cascade as waiting callers consume shared resources.

> 💡 **Definition**
> 
> Distributed failure describes the ways a call across the network can fail beyond what a local method call ever could including partial failures and cascading effects that spread through connected services.

---

## 2. Why Distributed Failure Matters

Assuming remote calls behave like reliable local method calls leaves no plan for timeouts partial failures or cascading overload.

Designing every remote call assuming it can fail instead builds in boundaries that contain failure before it spreads.

### What Planning For Distributed Failure Provides

- Boundaries that stop one slow service from taking down another
- A realistic model of how remote calls behave under stress
- Motivation for the resilience patterns covered throughout this module
- Fewer surprise outages caused by a single struggling dependency

---

## 3. Analogy: A Stalled Car On A Highway

Picture one stalled car blocking a single lane on a busy highway where traffic behind it backs up far beyond that one lane and drivers miles away feel the effect of one stalled car.

> 💡 **Analogy**
> 
> One stalled car blocking a single lane on a busy highway has traffic behind it back up far beyond that one lane. Drivers miles away feel the effect of one stalled car they never even saw. A distributed failure spreads through connected services that same far reaching way.

![One stalled car blocking a single lane on a busy highway where traffic behind it backs up far beyond that one lane and drivers miles away feel the effect of one stalled car](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242840947-790234386.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes distributed failure different from a local error.

### 4.1 Network Specific Failure Modes

A network call can fail in ways a local method call never can.

### 4.2 Partial Failure

Partial failures leave some callers succeeding while others fail.

### 4.3 Cascading Effects

Failures can cascade as waiting callers consume shared resources.

![Core distributed failure ideas including a network call can fail in ways a local method call never can partial failures leave some callers succeeding while others fail and failures can cascade as waiting callers consume shared resources](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242841606-995917698.png)

---

## 5. How It Works

A slowdown in one service can spread through shared thread pools into services that never directly failed.

1. A downstream service starts responding slowly under load
2. Calling threads block waiting for responses that never arrive
3. The calling service's own thread pool gradually fills up
4. Unrelated requests to the calling service start failing too

![Downstream service starting to respond slowly under load calling threads blocking waiting for responses that never arrive the calling service's own thread pool gradually filling up and unrelated requests to the calling service starting to fail too](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242842319-93704836.png)

---

## 6. Architecture & Components

Understanding distributed failure sets up every resilience mechanism covered later in this module.

- Network calls that can time out hang or return partial results
- Shared thread pools that a slow dependency can exhaust
- Cascading effects spreading failure beyond the original source
- Resilience patterns designed specifically to contain each failure mode

| Design Assumption | Tradeoff |
|---|---|
| Assuming remote calls behave like reliable local method calls | Leaves no plan for timeouts partial failures or cascading overload |
| Designing every remote call assuming it can fail instead | Builds in boundaries that contain failure before it spreads |

---

## 7. Setup & Configuration

Adding the Resilience4j starter is the first step toward addressing distributed failure directly.

**gradle**

```gradle
dependencies {
    implementation 'io.github.resilience4j:resilience4j-spring-boot3'
}
```

This exact dependency introduces the resilience mechanisms explored throughout the rest of this module.

---

## 8. Basic Implementation

An unprotected remote call demonstrates exactly the risk this module addresses.

**java**

```java
public Recommendation fetchRecommendation(String userId) {
    return restClient.get()
        .uri("http://recommendation-service/users/" + userId)
        .retrieve()
        .body(Recommendation.class);
}
```

This exact call has no timeout no fallback and no isolation so a slow recommendation-service can block the calling thread indefinitely.

---

## 9. Advanced Concepts

Choosing to assume reliability versus designing for failure dramatically affects how contained an outage stays.

### 9.1 Assuming Reliability

Assuming remote calls behave like reliable local method calls leaves no plan for timeouts partial failures or cascading overload.

### 9.2 Designing For Failure

Designing every remote call assuming it can fail instead builds in boundaries that contain failure before it spreads.

![Assuming remote calls behave like reliable local method calls leaving no plan for timeouts partial failures or cascading overload compared to designing every remote call assuming it can fail instead building in boundaries that contain failure before it spreads](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242843039-217214569.png)

---

## 10. Practical / Real-World Usage

A recommendation service slowdown shows exactly how an unprotected call turns a small issue into a full outage.

- A recommendation service slows down due to a database issue
- The homepage service calling it has no timeout configured at all
- The entire homepage eventually stops responding to any user
- A single unrelated database issue became a platform wide outage

![Recommendation service slowing down due to a database issue with the homepage service calling it having no timeout configured at all so the entire homepage eventually stops responding to any user](../images/spring-boot-microservices-a-to-z-distributed-failure/1788242843669-270189452.png)

---

## 11. Error Handling & Troubleshooting

Most distributed failure incidents trace back to a missing timeout bulkhead or fallback around a remote call.

| Problem | Likely Cause | Fix |
|---|---|---|
| One slow dependency takes down an unrelated service | No timeout or isolation exists around the remote call | Add a timeout and consider bulkhead isolation for that call |
| A thread pool exhausts during a partial outage | Blocked threads waiting on a slow dependency piled up | Bound wait time with a timeout and isolate the call path |
| An outage spreads faster than expected | Shared resources were never isolated between call paths | Isolate resource pools per dependency where it matters most |
| Recovery takes a long time after the root cause is fixed | No circuit breaker existed to stop retrying a failing dependency | Introduce a circuit breaker to pause calls during sustained failure |

> **Note**
> 
> Distributed failure only stays contained when every remote call is designed with the assumption that it can fail rather than treated as a guaranteed success.

---

## 12. Testing Performance & Security

### Testing

Simulate a slow or failing dependency and verify the calling service stays healthy rather than cascading into failure.

### Performance

Resilience mechanisms add a small amount of overhead but protect far more performance than they cost during an actual incident.

### Security

A service degraded by cascading failure can become an easier target for further disruption so containment also supports security.

---

## 13. Best Practices

- Treat every remote call as something that can fail or hang
- Bound wait times with explicit timeouts on every remote call
- Isolate resource pools between independent call paths
- Test failure scenarios deliberately rather than only the happy path
- Build resilience patterns in from the start rather than after an incident

### Key Takeaway

1. Distributed failure covers the unique ways remote calls can go wrong
2. Partial failures and cascading effects are not possible with local method calls
3. Designing for failure from the start contains problems before they spread
4. This module builds the specific Resilience4j tools that address each failure mode

