# @Around

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-around

*Around advice is the most powerful advice type wrapping an entire method call and deciding whether it even runs at all.*

![Around advice wrapping the entire method call with logic both before and after invoking the real method through proceed](../images/spring-boot-microservices-a-to-z-around/1788010790175-343541809.png)

---

## 1. What is @Around?

Around advice completely wraps a matched method call giving it total control over the invocation.

It receives a ProceedingJoinPoint rather than a plain JoinPoint and calling proceed on it is what triggers the real method.

Unlike every other advice type Around can decide never to call proceed at all skipping the real method entirely.

It can also modify arguments before proceeding and modify or replace the eventual result after proceeding.

> 💡 **Definition**
> 
> Around advice wraps an entire method invocation through ProceedingJoinPoint controlling whether proceed is called modifying arguments and transforming the eventual result.

---

## 2. Why @Around Matters

Some concerns need this level of control such as caching retry logic or replacing a failed result with a fallback.

No other advice type covered so far in this module can skip execution or transform a return value.

### What @Around Provides

- Complete control over whether the real method ever executes at all
- The ability to modify arguments before the real method receives them
- The ability to transform or replace the eventual return value
- The ability to catch and even suppress an exception the real method throws

---

## 3. Analogy: A Concierge Who Controls The Entire Request Not Just Observes It

Think of Around advice like a full service concierge who decides whether to forward a guest's request at all can modify it before forwarding and can change the response before delivering it back.

> 💡 **Analogy**
> 
> A basic receptionist only announces a visitor. A full service concierge might decide the request does not even need to reach the actual person adjust the request itself or filter the response before handing it back to the guest. Around advice plays that same fully empowered role rather than just observing the call.

![A concierge deciding whether to forward a guest's request modifying it and changing the response before delivery](../images/spring-boot-microservices-a-to-z-around/1788010790785-79431871.png)

---

## 4. Core Concepts

A few powerful capabilities distinguish Around advice from every other advice type.

### 4.1 ProceedingJoinPoint

This special interface extends JoinPoint with a proceed method that invokes the real target method.

### 4.2 Controlling Whether proceed Is Called

Choosing not to call proceed entirely skips the real method which no other advice type can do.

### 4.3 Transforming Arguments And Results

Advice can pass different arguments into proceed than the original call carried and can return a completely different value than what proceed itself produced.

![Around advice powers spanning controlling proceed modifying arguments modifying the result and catching exceptions](../images/spring-boot-microservices-a-to-z-around/1788010791371-603473646.png)

---

## 5. How It Works

The advice fully wraps the entire invocation from start to finish.

1. A method call matches the pointcut associated with an Around advice
2. The Around advice method begins running first
3. It decides whether to call proceed which invokes the real method
4. A result or exception from proceed becomes available to the advice
5. The advice may transform that outcome before finally returning it to the original caller

![Around advice beginning deciding whether to call proceed capturing the result and optionally transforming it before returning](../images/spring-boot-microservices-a-to-z-around/1788010792226-630304597.png)

---

## 6. Architecture & Components

Around advice cooperates with the pointcut and target infrastructure.

- The Around annotation marking the advice method
- ProceedingJoinPoint exposing proceed alongside standard JoinPoint methods
- A pointcut expression selecting which methods this advice applies to
- The eventual result or exception the advice can freely transform

| Capability | Available In Around |
|---|---|
| Skip the real method entirely | Yes |
| Modify arguments before proceeding | Yes |
| Modify or replace the return value | Yes |
| Catch and suppress an exception | Yes |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed for Around advice.

**java**

```java
@Aspect
@Component
public class TimingAspect { @Around("execution(* com.example.service.*.*(..))") public Object measureExecutionTime(ProceedingJoinPoint joinPoint) throws Throwable { long start = System.currentTimeMillis(); Object result = joinPoint.proceed(); long duration = System.currentTimeMillis() - start; log.info("{} took {} ms", joinPoint.getSignature(), duration); return result; }
}
```

This aspect measures execution time by capturing timestamps both before and after calling proceed.

---

## 8. Basic Implementation

A caching aspect shows Around advice skipping the real method entirely when a cached result exists.

**java**

```java
@Around("execution(* com.example.service.ExchangeRateService.getRate(..)) && args(currency)")
public Object cacheExchangeRate(ProceedingJoinPoint joinPoint, String currency) throws Throwable { BigDecimal cached = cache.get(currency); if (cached!= null) { return cached; } Object result = joinPoint.proceed(); cache.put(currency, (BigDecimal) result); return result;
}
```

A cache hit returns immediately without ever calling proceed while a cache miss falls through to the real method and stores the fresh result.

---

## 9. Advanced Concepts

Around advice's power comes with a genuine risk of a very common mistake.

### 9.1 The Forgotten proceed Bug

Forgetting to call proceed entirely means the real target method silently never runs at all. This is one of the most common bugs when writing a first Around advice.

### 9.2 Retry And Fallback Patterns

Around advice can catch an exception from proceed and either retry the call a limited number of times or return a fallback value instead of propagating the failure.

![A cache check deciding whether to return a cached value directly or call proceed to compute a fresh value](../images/spring-boot-microservices-a-to-z-around/1788010792957-319297721.png)

---

## 10. Practical / Real-World Usage

An exchange rate lookup shows Around advice skipping expensive work through caching.

- getExchangeRate is called for a specific currency
- Around advice checks whether a cached rate already exists
- A cache hit returns the cached value instantly without ever calling proceed
- A cache miss calls proceed to fetch the real rate and caches it for next time

![A getExchangeRate call checked against a cache returning instantly on a hit or calling proceed on a miss](../images/spring-boot-microservices-a-to-z-around/1788010793607-49048899.png)

---

## 11. Error Handling & Troubleshooting

Most Around advice problems trace back to the forgotten proceed call or unintended exception suppression.

| Problem | Likely Cause | Fix |
|---|---|---|
| The real method never seems to execute | proceed was never called inside the Around advice | Always call proceed unless deliberately skipping the real method |
| An exception silently disappears | A catch block inside the advice swallowed it without rethrowing or handling it properly | Only suppress an exception deliberately and document why |
| Arguments reaching the real method are wrong | proceed was called with the wrong argument array | Pass joinPoint.getArgs unless deliberately transforming specific arguments |
| A caching aspect returns stale data forever | The cache is never invalidated or refreshed on a reasonable schedule | Add an expiry or invalidation strategy to the caching logic |

> **Note**
> 
> Forgetting to call proceed is the single most common Around advice bug. Always double check that every code path either calls proceed or deliberately chooses not to.

---

## 12. Testing Performance & Security

### Testing

Test both the proceed path and any skip path separately along with cases where the advice transforms the result or catches an exception.

### Performance

Around advice carries the highest overhead among the five advice types since it wraps the entire invocation rather than a single point.

### Security

Around advice implementing a security check must be especially careful never to accidentally call proceed on a code path meant to deny access.

---

## 13. Best Practices

- Reserve Around advice for concerns needing this level of control
- Always verify every code path either calls proceed or deliberately skips it
- Document clearly whenever advice deliberately suppresses an exception
- Prefer simpler advice types like Before or AfterReturning when full control is not needed
- Test skip paths and transformation logic as thoroughly as the normal proceed path

### Key Takeaway

1. Around advice wraps the entire method call with full control over its execution
2. ProceedingJoinPoint's proceed method is what invokes the real target method
3. It can skip execution modify arguments and transform the eventual result
4. Forgetting to call proceed is the most common and dangerous Around advice mistake

