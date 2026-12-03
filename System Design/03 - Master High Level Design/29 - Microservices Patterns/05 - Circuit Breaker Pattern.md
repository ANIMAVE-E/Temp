# Circuit Breaker Pattern

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/circuit-breaker-pattern

Picture a busy restaurant kitchen with three stations: grill, salad, and dessert. One night the grill catches fire and stops taking tickets. A good kitchen manager pulls tickets away from the grill immediately, but the salad and dessert stations keep firing normally. Nobody shuts down the whole kitchen just because one station is out.

That is the instinct a microservice needs when it talks to several other services. One dependency choking should never mean the whole service grinds to a halt, and it definitely should not mean a perfectly healthy dependency gets treated like it is broken too.

If you have already read the dedicated circuit breaker topic, you know the closed, open, and half open mechanics in depth. This topic assumes that and goes somewhere different: what circuit breakers look like once a single service is calling five, ten, or thirty downstream dependencies, which is the normal shape of a real microservices system.

> A circuit breaker protects a service from itself when a dependency misbehaves. At microservices scale, the question stops being whether you have a breaker and becomes whether you have the right number of them.

---

## 1. Introduction

A single service rarely calls just one other service. A checkout flow might call payments, inventory, a recommendation engine, a tax calculator, and a shipping estimator, all in the same request. Each of those calls can fail independently, and each failure deserves its own response, not a blanket reaction that punishes every other call in flight.

---

### 1.1 A quick recap of closed, open, and half open

A circuit breaker wraps a risky call and watches its outcomes. While things look healthy it stays closed and lets calls through as normal. Once failures cross a threshold it flips open and starts rejecting calls immediately, without even attempting the real request, giving the struggling dependency room to recover. After a cooldown it moves to half open, lets a small number of test calls through, and either closes again on success or trips back open on failure.

![Circuit breaker moving between closed, open, and half open states](../images/circuit-breaker-pattern/1785396313951-702666167.png)

> **Want the deep dive**
> 
> The separate circuit breaker topic in the Failure Handling module covers thresholds, timers, and the half open probe logic in much more detail. This topic will not repeat that, it builds on top of it.

---

### 1.2 Why this matters more inside microservices

In a small system with one downstream dependency, one breaker is the whole story. In a real microservices architecture, a single service can easily depend on a dozen others, each with its own failure profile, its own latency, and its own blast radius. The design question this topic cares about is simple to state and easy to get wrong in practice: how many breakers do you actually need, and where do you put them.

---

## 2. The trap of one global breaker

The most common mistake teams make when they first wire up circuit breakers at scale is wrapping every outbound call with the same shared breaker instance. It feels simpler to build, and it is completely wrong once you think through what happens during a partial outage.

---

### 2.1 What one shared breaker actually does

A single breaker tracks one combined success and failure count across every dependency it guards. If payments starts timing out, those failures pile onto the same counter that inventory calls also feed into. Cross the threshold and the breaker trips open for everything behind it, payments and inventory alike, even though inventory never had a single failed call.

![One shared breaker tripping open and blocking calls to both a failing and a healthy dependency](../images/circuit-breaker-pattern/1785396313952-470552721.png)

---

### 2.2 Why a healthy dependency gets punished too

From the caller side this looks like a total outage even though only one downstream service is actually struggling. Users who only needed inventory data, which was working fine the whole time, get failures anyway. That is the opposite of what a circuit breaker is supposed to buy you.

- A slow or failing payments call trips the shared breaker
- The breaker rejects calls to inventory too, even though inventory never failed
- Recovery is confused, since the breaker only sees payments recovering, not a clean signal per dependency
- On call engineers see a wide outage that is actually a narrow one, which slows down diagnosis

> **This bug hides well in staging**
> 
> A shared breaker looks fine in any test that only exercises one dependency at a time. It only reveals itself once two dependencies are under load together in production, which is exactly when you can least afford the surprise.

---

## 3. Per dependency circuit breakers

The fix is not a smarter shared breaker, it is simply more breakers. Give every downstream dependency its own breaker instance, tracking its own success and failure counts, tripping and recovering entirely on its own.

---

### 3.1 One breaker per downstream call

Each dependency, payments, inventory, recommendations, shipping, gets a breaker keyed to that dependency alone. When payments fails repeatedly, only the payments breaker trips. Calls to inventory keep flowing through their own breaker, which never saw a failure and has no reason to open.

![Separate breakers isolating a failing dependency while a healthy dependency keeps serving traffic](../images/circuit-breaker-pattern/1785396313952-923540492.png)

---

### 3.2 What changes in practice

- Failures in one dependency stay contained to calls against that dependency
- Each breaker can use thresholds and timeouts tuned to that specific dependency, a slow analytics call is not the same risk profile as a payments call
- Monitoring becomes precise, you can see exactly which dependency is unhealthy from the breaker metrics alone
- Recovery of one dependency does not depend on another dependency also recovering

> **Key per dependency**
> 
> The identifying key for a breaker should usually be the downstream service, not the endpoint or the caller. Two different endpoints on the same flaky payments service should probably share one breaker, since they likely fail together.

---

## 4. Pairing with bulkheading

Separate breakers solve the decision of when to stop calling a dependency. They do not, by themselves, stop a slow dependency from quietly starving the resources every other call needs while it is still closed and still being tried. That second problem is what bulkheading solves, and the two patterns are almost always deployed together.

---

### 4.1 Isolating thread and connection pools per dependency

Bulkheading gives each downstream dependency its own dedicated pool of threads or connections, sized for that dependency alone. If payments starts responding slowly, only the payments pool fills up and blocks. The inventory pool, sitting in its own compartment, has threads free and keeps serving inventory calls without any contention.

![Payments and inventory each isolated in their own thread pool so one slow dependency cannot starve the other](../images/circuit-breaker-pattern/1785396313953-289302929.png)

---

### 4.2 Why breaker and bulkhead pair naturally

Think of the bulkhead as the compartment and the breaker as the door to that compartment. The bulkhead keeps a slow dependency from flooding resources meant for others. The breaker decides when to stop opening that compartment door at all, once failures cross a threshold, saving the pool from filling up with doomed calls in the first place.

| Pros | Cons |
|---|---|
| Isolates resource exhaustion to one dependency | More pools to size and tune correctly |
| A slow dependency cannot starve calls to healthy ones | More configuration surface per dependency |
| Pairs naturally with per dependency breaker metrics | Under provisioning a pool can trip its breaker too early |

---

## 5. Fallback strategies when a breaker is open

An open breaker rejects a call instantly, but rejecting is not the same as doing nothing useful for the caller. What you do the moment a breaker is open is often the difference between a graceful degradation and a broken page.

---

### 5.1 Returning cached or default data

The most common fallback is serving the last known good response from a cache instead of the live call. A recommendations breaker that trips can fall back to yesterday's cached recommendations. Stale recommendations are a far better user experience than a spinner that never resolves.

![A tripped breaker falling back to a cached response so the user still gets an answer](../images/circuit-breaker-pattern/1785396313954-984881920.png)

> 🧪 **When there is nothing to cache**
> 
> For dependencies with no sensible cached value, like a real time fraud check, a reasonable default is often a conservative fixed answer, such as flag for manual review rather than auto approve, chosen deliberately by whoever owns the business risk.

---

### 5.2 Fail fast versus fail silent

The other decision is whether the caller should even know a fallback happened. Failing fast means returning a clear error immediately so the caller, human or service, can react right away. Failing silent means quietly substituting a default and letting the request continue as if nothing happened. Both are valid, and picking wrong in either direction causes real damage.

![A tripped breaker choosing between a fast visible error and a silent default response](../images/circuit-breaker-pattern/1785396313954-692596916.png)

- Fail fast fits payments and anything financial, silently guessing is worse than an honest error
- Fail silent fits recommendations, personalization, and anything cosmetic where a generic default barely hurts the experience
- Whichever you choose, log it, silent failures that also go unlogged turn into invisible outages

---

## 6. Real library usage

You rarely hand roll this from scratch. A handful of libraries and infrastructure layers have made per dependency circuit breaking a solved problem across most stacks.

---

### 6.1 Hystrix, the library that popularized this

Netflix built Hystrix specifically to isolate calls between the hundreds of microservices in its own architecture, and it is the reason per dependency breakers plus bulkheads became a standard pattern rather than a niche idea. Netflix has since retired active development on it, but the model it proved out lives on in everything that followed.

---

### 6.2 resilience4j for JVM services

resilience4j is the modern default for Java and Kotlin services, and it was explicitly designed as a lighter successor to Hystrix. You register a separate CircuitBreaker and Bulkhead instance per dependency name, annotate the method that makes the call, and point it at a fallback method.

---

### 6.3 Polly for dot net services

Polly gives dot net services the same idea through a fluent policy API. You build a circuit breaker policy per downstream client, often wrapped together with a bulkhead policy and a fallback policy, and apply that policy wherever the client makes calls to that specific dependency.

---

### 6.4 Envoy and service mesh level breaking

If your services run behind a service mesh, circuit breaking can live entirely outside your application code. Envoy, the proxy most meshes are built on, tracks per upstream cluster connection and request limits and trips automatically, all configured declaratively rather than coded per language.

![An Envoy sidecar tripping a circuit breaker in front of a downstream service without any app code involved](../images/circuit-breaker-pattern/1785396313954-796111646.png)

![Different service stacks reaching for resilience4j, Polly, or a mesh proxy for the same underlying pattern](../images/circuit-breaker-pattern/1785396313955-255133299.png)

> **Mesh level breaking is coarser**
> 
> Envoy trips based on connection and pending request counts per upstream cluster, not custom business logic. It is fantastic for infrastructure level protection, but application level fallback logic, like serving cached data, still needs to live in your code.

---

## 7. Worked example: the checkout service

Let us make all of this concrete with a checkout service that calls payments, inventory, and a recommendations service on the same request.

---

### 7.1 Three dependencies, three breakers

Checkout wires up three independent breakers, one per dependency, each with its own thread pool behind it. Payments gets a strict breaker since a failure there blocks the whole order. Recommendations gets a looser breaker since it is only cosmetic content on the page.

![A checkout service with three separate circuit breakers guarding payment, inventory, and recommendation calls](../images/circuit-breaker-pattern/1785396866289-608522657.png)

---

### 7.2 Only the payment breaker trips

Say the payments provider has an incident and starts timing out. The payments breaker sees the failure spike, crosses its threshold, and opens. Checkout immediately starts fast failing payment calls and shows the user a clear retry message. Meanwhile inventory checks and recommendation lookups keep working exactly as before, because their breakers never saw a single failure.

![Only the payment breaker tripping open while inventory and recommendation breakers stay closed](../images/circuit-breaker-pattern/1785396317276-219011348.png)

> The whole point of the pattern shows up right here. One provider having a bad day degrades one part of the page, not the entire checkout experience.

---

## 8. Implementation: per dependency breakers with resilience4j

Here is roughly what that checkout example looks like as real configuration and code, using resilience4j as the concrete library.

---

### 8.1 Configuring one breaker and bulkhead per dependency

**yaml**

```yaml
resilience4j.circuitbreaker:
  instances:
    payments:
      failureRateThreshold: 40
      waitDurationInOpenState: 15s
      slidingWindowSize: 20
    inventory:
      failureRateThreshold: 50
      waitDurationInOpenState: 10s
      slidingWindowSize: 20
    recommendations:
      failureRateThreshold: 60
      waitDurationInOpenState: 5s
      slidingWindowSize: 20

resilience4j.bulkhead:
  instances:
    payments:
      maxConcurrentCalls: 10
    inventory:
      maxConcurrentCalls: 20
    recommendations:
      maxConcurrentCalls: 15
```

Every dependency gets its own named instance, its own thresholds, and its own concurrency limit. Payments is deliberately strict, it trips faster and recovers slower, since a bad payments call is expensive to get wrong.

---

### 8.2 Wiring fallback methods

**java**

```java
@CircuitBreaker(name = "payments", fallbackMethod = "paymentFallback")
@Bulkhead(name = "payments")
public PaymentResult chargeCustomer(Order order) {
    return paymentClient.charge(order);
}

private PaymentResult paymentFallback(Order order, Throwable t) {
    return PaymentResult.failFast("payment provider unavailable, please retry");
}

@CircuitBreaker(name = "recommendations", fallbackMethod = "recFallback")
@Bulkhead(name = "recommendations")
public List<Item> getRecommendations(String userId) {
    return recommendationClient.fetch(userId);
}

private List<Item> recFallback(String userId, Throwable t) {
    return cache.getLastKnownRecommendations(userId);
}
```

- The payments fallback fails fast with a clear message, matching the earlier decision that payments should never fail silently
- The recommendations fallback fails silent by quietly serving a cached list, matching the decision that recommendations are cosmetic
- Each annotation pair names its own breaker and bulkhead instance, so payments failures never touch the recommendations pool

> **A common bug to watch for**
> 
> Copy pasting these annotations across methods and forgetting to change the instance name is the single most common mistake teams make. It silently recreates the one shared breaker problem this whole topic exists to avoid, just with extra steps.

---

## 9. The interview angle

Plenty of candidates can describe closed, open, and half open. Far fewer bring up per dependency isolation without being prompted, which is exactly why it is the detail that separates a surface level answer from a strong one.

- State the mechanism briefly, then move straight to per dependency isolation as the real design decision at scale
- Explain why one shared breaker punishes healthy dependencies, using a concrete example like payments versus inventory
- Bring up bulkheading in the same breath, interviewers notice when you connect the two patterns instead of listing them separately
- Mention a real library, resilience4j, Polly, or Envoy, to show you know this ships in production, not just in theory

> When an interviewer hears you say every dependency needs its own breaker and its own pool, that is the line that signals you have actually operated a system like this, not just read about it.

---

## 10. Summary

A circuit breaker is only doing its job at microservices scale if it fails narrowly. One breaker shared across every dependency fails wide, taking healthy calls down with the sick one. Give each dependency its own breaker and its own resource pool, and pick a fallback strategy that matches how much that dependency actually matters.

![One shared breaker compared against one breaker per dependency as the key design decision](../images/circuit-breaker-pattern/1785396317278-171241188.png)

- Recap the state machine quickly, then spend your time on isolation, that is where the real design thinking lives
- Pair every breaker with a bulkhead so a slow dependency cannot starve resources meant for others
- Choose fail fast or fail silent per dependency based on how much a wrong guess actually costs
- Reach for resilience4j, Polly, or your service mesh rather than building this from scratch
