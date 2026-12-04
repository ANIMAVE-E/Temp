# Retry Backoff

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-retry-backoff

*Retry Backoff controls how long each retry attempt waits before trying and it sits between the first failure and the next attempt instead of retrying instantly back to back.*

![Sliding window covered how recent outcomes feed the failure rate while retry backoff controls how long each retry attempt waits before trying since it sits between the first failure and the next attempt](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250688901-89972398.png)

---

## 1. What is Retry Backoff?

A wait duration separates each retry attempt from the last.

A fixed backoff uses the same wait time for every attempt.

Backoff spacing prevents retries from arriving as an instant burst.

> 💡 **Definition**
> 
> Retry backoff is the wait duration separating each retry attempt from the last so retries never arrive as an instant burst and a struggling dependency gets breathing room between attempts.

---

## 2. Why Retry Backoff Matters

Retrying immediately with no wait between attempts can hammer an already struggling dependency with back to back attempts.

Spacing attempts with a backoff duration instead gives the dependency room to recover between each retry attempt.

### What Retry Backoff Provides

- Breathing room for a struggling dependency between attempts
- Protection against retries turning into an accidental traffic spike
- A predictable pacing pattern instead of an uncontrolled burst
- A simple foundation exponential backoff builds further upon

---

## 3. Analogy: Redialing A Friend

Picture a person redialing a friend and waiting a bit longer each time where they do not redial instantly over and over in a rapid burst and each pause gives the other side a fair chance to become available.

> 💡 **Analogy**
> 
> A person redialing a friend and waiting a bit longer each time does not redial instantly over and over in a rapid burst. Each pause gives the other side a fair chance to become available before the next attempt. Retry backoff paces attempts that same considerate way.

![A person redialing a friend and waiting a bit longer each time where they do not redial instantly over and over in a rapid burst and each pause gives the other side a fair chance to become available](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250689524-339470062.png)

---

## 4. Core Concepts

A few core ideas define exactly how retry backoff behaves.

### 4.1 A Wait Duration Between Attempts

A wait duration separates each retry attempt from the last.

### 4.2 Fixed Backoff

A fixed backoff uses the same wait time for every attempt.

### 4.3 Preventing Bursts

Backoff spacing prevents retries from arriving as an instant burst.

![Core retry backoff ideas including a wait duration separates each retry attempt from the last a fixed backoff uses the same wait time for every attempt and backoff spacing prevents retries from arriving as an instant burst](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250690145-453089499.png)

---

## 5. How It Works

The configured wait duration governs the pause between every retry attempt in the cycle.

1. A first call attempt fails with a retryable exception
2. The Retry module waits the configured backoff duration
3. Once that wait elapses a second attempt is made
4. The cycle repeats until success or max attempts is reached

![First call attempt failing with a retryable exception the retry module waiting the configured backoff duration once that wait elapses a second attempt being made and the cycle repeating until success or max attempts is reached](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250690786-899159880.png)

---

## 6. Architecture & Components

Retry backoff is a configuration setting on the same Retry module covered earlier in this course.

- A wait duration setting on the named Retry instance
- A fixed interval applied consistently across every attempt
- Integration with max attempts to bound the total retry cycle
- A foundation exponential backoff extends with growing intervals

| Retry Timing | Tradeoff |
|---|---|
| Retrying immediately with no wait between attempts | Can hammer an already struggling dependency with back to back attempts |
| Spacing attempts with a backoff duration instead | Gives the dependency room to recover between each retry attempt |

---

## 7. Setup & Configuration

The wait duration setting controls the fixed pause between every retry attempt.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      inventoryService:
        max-attempts: 3
        wait-duration: 200ms
```

This exact configuration waits two hundred milliseconds between each of up to three retry attempts.

---

## 8. Basic Implementation

The Retry annotation applies this backoff configuration to a protected method automatically.

**java**

```java
@Retry(name = "inventoryService", fallbackMethod = "inventoryFallback")
public InventoryStatus checkInventory(String sku) {
    return inventoryClient.getStatus(sku);
}
```

This exact method waits two hundred milliseconds between attempts as defined by the named configuration without any extra code.

---

## 9. Advanced Concepts

Choosing no wait versus a spaced backoff dramatically affects how much added pressure retries place on a struggling dependency.

### 9.1 No Wait Between Attempts

Retrying immediately with no wait between attempts can hammer an already struggling dependency with back to back attempts.

### 9.2 A Spaced Backoff

Spacing attempts with a backoff duration instead gives the dependency room to recover between each retry attempt.

![Retrying immediately with no wait between attempts hammering an already struggling dependency with back to back attempts compared to spacing attempts with a backoff duration instead giving the dependency room to recover between each retry attempt](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250691409-951772499.png)

---

## 10. Practical / Real-World Usage

An inventory lookup during a brief network hiccup shows exactly how backoff timing helps a retry succeed.

- An inventory lookup fails during a brief network hiccup
- The Retry module waits two hundred milliseconds before trying again
- The network has recovered by then and the second attempt succeeds
- The caller never noticed the brief hiccup at all

![Inventory lookup failing during a brief network hiccup with the retry module waiting two hundred milliseconds before trying again so the network has recovered by then and the second attempt succeeds](../images/spring-boot-microservices-a-to-z-retry-backoff/1788250691991-299064678.png)

---

## 11. Error Handling & Troubleshooting

Most retry backoff issues trace back to a wait duration mismatched with real recovery timing.

| Problem | Likely Cause | Fix |
|---|---|---|
| Retries fail repeatedly against a still struggling dependency | The backoff duration is too short for real recovery time | Widen the backoff duration to match observed recovery timing |
| A caller waits too long across the full retry cycle | Backoff duration and max attempts together exceed an acceptable total wait | Reduce backoff duration or max attempts to bound total wait time |
| Retries seem to add extra load during an outage | No backoff was configured and attempts fired back to back | Configure an explicit backoff duration between attempts |
| Backoff timing feels inconsistent under concurrent load | Multiple callers retry independently without any coordination | Accept independent per caller backoff or consider a shared coordination mechanism |

> **Note**
> 
> Retry backoff only protects a dependency when its wait duration reflects how quickly transient issues typically clear for that specific dependency.

---

## 12. Testing Performance & Security

### Testing

Verify the configured wait duration is observed between consecutive retry attempts.

### Performance

Backoff timing directly affects total call latency across a full retry cycle so it should stay within an acceptable caller budget.

### Security

Backoff spacing helps avoid retries themselves becoming an accidental denial of service against a struggling dependency.

---

## 13. Best Practices

- Base backoff duration on real observed recovery timing for the dependency
- Bound total retry cycle time within an acceptable caller latency budget
- Never retry without any backoff spacing at all
- Combine backoff with max attempts to cap total retry duration
- Test backoff timing explicitly rather than assuming default values fit

### Key Takeaway

1. Retry backoff spaces out attempts instead of retrying instantly
2. It protects a struggling dependency from added pressure during retries
3. Fixed backoff applies the same wait time to every attempt
4. The next topic on exponential backoff extends this idea with growing intervals

