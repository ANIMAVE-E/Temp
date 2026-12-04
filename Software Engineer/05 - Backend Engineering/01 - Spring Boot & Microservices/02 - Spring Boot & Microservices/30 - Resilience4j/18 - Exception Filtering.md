# Exception Filtering

*Spring Boot & Microservices › Resilience4j*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-30-resilience4j/spring-boot-microservices-a-to-z-exception-filtering

*Exception Filtering decides which failures even qualify for that retry since not every thrown exception should trigger the same resilience response regardless of whether retrying could possibly help.*

![Exponential backoff covered how long retries wait between attempts while exception filtering decides which failures even qualify for that retry since not every thrown exception should trigger the same resilience response](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276181523-632206918.png)

---

## 1. What is Exception Filtering?

A retry exceptions list names which throwable types are eligible.

An ignore exceptions list explicitly excludes specific types.

Unlisted exception types follow the configured default behavior.

> 💡 **Definition**
> 
> Exception filtering is the configuration that decides which thrown exception types trigger a resilience mechanism such as retry through an explicit list of eligible or excluded throwable types.

---

## 2. Why Exception Filtering Matters

Treating every exception type as equally worth retrying wastes time retrying errors that will never succeed no matter how many attempts.

Filtering to only transient retryable exception types instead lets permanent failures surface immediately without wasted attempts.

### What Exception Filtering Provides

- Faster surfacing of errors that retry could never fix
- Reduced wasted latency from pointless retry attempts
- A clear distinction between transient and permanent failure types
- Fine grained control matching resilience behavior to real failure causes

---

## 3. Analogy: A Hospital Triage Desk

Picture a hospital triage desk sorting patients by what they need where a minor cut and a cardiac event get completely different responses and treating every case identically would waste resources and delay care.

> 💡 **Analogy**
> 
> A hospital triage desk sorting patients by what they need has a minor cut and a cardiac event get completely different responses. Treating every case identically would waste resources and delay care for those who need it most. Exception filtering routes failures that same targeted way.

![A hospital triage desk sorting patients by what they need where a minor cut and a cardiac event get completely different responses and treating every case identically would waste resources and delay care](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276182225-478890916.png)

---

## 4. Core Concepts

A few core ideas define exactly how exception filtering behaves.

### 4.1 Eligible Exception Types

A retry exceptions list names which throwable types are eligible.

### 4.2 Excluded Exception Types

An ignore exceptions list explicitly excludes specific types.

### 4.3 Default Behavior

Unlisted exception types follow the configured default behavior.

![Core exception filtering ideas including a retry exceptions list names which throwable types are eligible an ignore exceptions list explicitly excludes specific types and unlisted exception types follow the configured default behavior](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276182807-797727238.png)

---

## 5. How It Works

Every thrown exception is checked against the configured filter lists before any resilience behavior applies.

1. A protected call throws an exception of some specific type
2. Resilience4j checks that type against the configured filter lists
3. A matching eligible type triggers the configured resilience behavior
4. An excluded or unmatched type propagates straight to the caller instead

![Protected call throwing an exception of some specific type resilience4j checking that type against the configured filter lists a matching eligible type triggering the configured resilience behavior and an excluded or unmatched type propagating straight to the caller instead](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276183529-86011485.png)

---

## 6. Architecture & Components

Exception filtering applies consistently across retry circuit breaker and other Resilience4j modules covered in this course.

- A retryExceptions or recordExceptions list of eligible types
- An ignoreExceptions list of explicitly excluded types
- Class hierarchy matching so subclasses inherit filtering behavior
- Optional custom predicate based filtering for finer control

| Filtering Approach | Tradeoff |
|---|---|
| Treating every exception type as equally worth retrying | Wastes time retrying errors that will never succeed no matter how many attempts |
| Filtering to only transient retryable exception types instead | Lets permanent failures surface immediately without wasted attempts |

---

## 7. Setup & Configuration

The retry and ignore exception lists scope exactly which failures trigger a retry attempt.

**yaml**

```yaml
resilience4j:
  retry:
    instances:
      orderService:
        retry-exceptions:
          - java.io.IOException
          - java.util.concurrent.TimeoutException
        ignore-exceptions:
          - com.example.ValidationException
```

This exact configuration retries network and timeout related failures while never retrying a validation error.

---

## 8. Basic Implementation

A custom predicate offers finer control than a simple type list when needed.

**java**

```java
RetryConfig config = RetryConfig.custom()
    .retryOnException(e -> e instanceof IOException || e instanceof TimeoutException)
    .build();
```

This exact configuration filters eligible exceptions programmatically for cases a simple type list cannot express cleanly.

---

## 9. Advanced Concepts

Choosing to retry every exception versus filtering to transient types dramatically affects wasted latency on permanent failures.

### 9.1 Retrying Every Exception

Treating every exception type as equally worth retrying wastes time retrying errors that will never succeed no matter how many attempts.

### 9.2 Filtering To Transient Types

Filtering to only transient retryable exception types instead lets permanent failures surface immediately without wasted attempts.

![Treating every exception type as equally worth retrying wasting time retrying errors that will never succeed no matter how many attempts compared to filtering to only transient retryable exception types instead letting permanent failures surface immediately without wasted attempts](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276184172-790254005.png)

---

## 10. Practical / Real-World Usage

A service call that can fail two different ways shows exactly why filtering matters.

- A service call fails with either a network timeout or a validation error
- The network timeout is retried while the validation error is not
- Bad input surfaces immediately instead of being retried three times first
- Callers get a fast clear response for the failure they caused

![Service call failing with either a network timeout or a validation error with the network timeout being retried while the validation error is not so bad input surfaces immediately instead of being retried three times first](../images/spring-boot-microservices-a-to-z-exception-filtering/1788276184822-808357605.png)

---

## 11. Error Handling & Troubleshooting

Most exception filtering issues trace back to a filter list that does not cover the exception types a dependency throws.

| Problem | Likely Cause | Fix |
|---|---|---|
| A known transient failure is never retried | Its exception type is missing from the retry exceptions list | Add the specific exception type to the retry exceptions list |
| A permanent failure gets retried unnecessarily | Its exception type was never added to the ignore exceptions list | Add the exception type to the ignore exceptions list explicitly |
| Subclasses behave differently than their parent exception type | Class hierarchy matching was not accounted for during configuration | Verify how subclass exceptions match against the configured filter lists |
| A custom predicate filter never triggers correctly | The predicate logic does not match the actual thrown exception type | Test the predicate directly against representative exception instances |

> **Note**
> 
> Exception filtering only saves wasted latency when the configured lists reflect which failures from a real dependency are truly transient.

---

## 12. Testing Performance & Security

### Testing

Verify each configured exception type triggers or skips the resilience mechanism exactly as intended.

### Performance

Filtering out permanent failures from retry saves meaningful latency compared to always exhausting the full retry cycle.

### Security

Exception filtering can prevent retry logic from being exploited to amplify load through repeatedly triggered permanent failures.

---

## 13. Best Practices

- Filter retry eligibility to truly transient exception types
- Explicitly exclude validation and permanent failure exception types
- Account for class hierarchy when configuring filter lists
- Use custom predicates for filtering logic a simple list cannot express
- Review filter lists whenever a dependency's error types change

### Key Takeaway

1. Exception filtering scopes resilience mechanisms to the right failure types
2. Retry exceptions and ignore exceptions lists give explicit fine grained control
3. Filtering prevents wasted attempts against permanent failures
4. It applies consistently across every Resilience4j module covered in this course

