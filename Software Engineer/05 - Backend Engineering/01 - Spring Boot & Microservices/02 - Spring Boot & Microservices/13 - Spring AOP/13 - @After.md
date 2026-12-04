# @After

*Spring Boot & Microservices › Spring AOP*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-13-spring-aop/spring-boot-microservices-a-to-z-after

*After advice always runs once a matched method completes regardless of whether it returned normally or threw an exception.*

![A method completing through either a normal return or a thrown exception with After advice always running afterward](../images/spring-boot-microservices-a-to-z-after/1788010566278-214717197.png)

---

## 1. What is @After?

After advice behaves exactly like the finally block of a try catch finally statement.

It runs after the matched method completes no matter which of the two possible outcomes happened.

Unlike AfterReturning or AfterThrowing it has no access to either the returned value or the thrown exception.

This makes it the natural fit for cleanup logic that must run unconditionally.

> 💡 **Definition**
> 
> After advice always runs once a matched method completes regardless of outcome behaving like a finally block with no access to the result or exception.

---

## 2. Why @After Matters

Cleanup logic like releasing a resource or clearing thread local state must run whether or not the method succeeded.

After advice guarantees exactly that unconditional execution without requiring separate advice for both the success and failure paths.

### What @After Provides

- A guaranteed execution point regardless of how the method completed
- A natural home for cleanup logic that must never be skipped
- A close parallel to a familiar finally block for developers coming from plain Java
- A simpler alternative to declaring both AfterReturning and AfterThrowing for pure cleanup needs

---

## 3. Analogy: A Cleanup Crew That Shows Up Regardless Of How The Event Went

Think of After advice like a cleanup crew that always shows up once an event ends whether it was a resounding success or a complete disaster.

> 💡 **Analogy**
> 
> A cleanup crew does not care whether the event went well or badly. Their job happens regardless because the venue needs to be cleared either way. After advice plays that exact same unconditional role running once a method finishes no matter which outcome occurred.

![A cleanup crew arriving after both a successful event and a disastrous event equally](../images/spring-boot-microservices-a-to-z-after/1788010566825-63047868.png)

---

## 4. Core Concepts

A few defining properties describe exactly how After advice behaves.

### 4.1 Always Runs

After advice runs on both the normal return path and the exception path with no exceptions to this rule.

### 4.2 Behaves Like finally

This mirrors exactly how a finally block in plain Java always executes regardless of what happened in the corresponding try block.

### 4.3 No Access To Result Or Exception

After advice cannot see the returned value or the thrown exception directly. Those details are only available to AfterReturning and AfterThrowing respectively.

![After advice properties including always running behaving like a finally block and having no access to the result or exception](../images/spring-boot-microservices-a-to-z-after/1788010567404-170938021.png)

---

## 5. How It Works

Regardless of which path a method takes After advice always runs at the very end.

1. A method call matches the pointcut associated with an After advice
2. The real method body executes
3. The method either returns normally or throws an exception
4. After advice runs unconditionally following either outcome
5. The original result or exception then continues propagating to the caller unchanged

![A real method completing through either a normal path or an exception path with After advice always running afterward](../images/spring-boot-microservices-a-to-z-after/1788010568023-550157275.png)

---

## 6. Architecture & Components

After advice often works alongside other advice types.

- The After annotation marking the advice method
- A pointcut expression selecting which methods it applies to
- AfterReturning and AfterThrowing for outcome specific logic when needed alongside it
- Around advice as a more powerful alternative when finer control is needed

| Advice Type | Runs On Success | Runs On Failure |
|---|---|---|
| After | Yes | Yes |
| AfterReturning | Yes | No |
| AfterThrowing | No | Yes |

---

## 7. Setup & Configuration

No special configuration beyond the AOP setup earlier is needed for After advice.

**java**

```java
@Aspect
@Component
public class ResourceCleanupAspect { @After("execution(* com.example.service.FileService.*(..))") public void cleanupAfterFileOperation() { log.info("File operation completed. Running cleanup."); }
}
```

This aspect guarantees the cleanup logic runs after every method in FileService regardless of how it completed.

---

## 8. Basic Implementation

A common pattern uses After advice to clear thread local state set earlier in the request.

**java**

```java
@After("execution(* com.example.service.*.*(..))")
public void clearRequestContext() { RequestContextHolder.clear();
}
```

This ensures the thread local context never leaks into a subsequent unrelated request regardless of whether the current one succeeded or failed.

---

## 9. Advanced Concepts

After advice frequently pairs with outcome specific advice types for a complete picture.

### 9.1 Combining With AfterReturning And AfterThrowing

One aspect might use AfterReturning to log a success detail AfterThrowing to log a failure detail and After to guarantee cleanup happens in either case.

### 9.2 When Around Is A Better Fit

If cleanup needs access to a value computed before the method ran Around advice offers more flexibility since it wraps the entire call.

![One aspect combining AfterReturning AfterThrowing and After advice to cover success failure and guaranteed cleanup](../images/spring-boot-microservices-a-to-z-after/1788010568590-328955048.png)

---

## 10. Practical / Real-World Usage

A file upload processing method shows After advice guaranteeing resource cleanup.

- processUpload opens a temporary file during processing
- The file processing logic runs and either succeeds or fails
- After advice runs regardless of that outcome
- The temporary file gets closed reliably in every case

![A processUpload method's file processing completing either way followed by After advice closing the temp file](../images/spring-boot-microservices-a-to-z-after/1788010569171-280054643.png)

---

## 11. Error Handling & Troubleshooting

Most After advice problems come from expecting access to data it simply does not have.

| Problem | Likely Cause | Fix |
|---|---|---|
| Advice tries to read the method's return value | After advice has no access to the result at all | Use AfterReturning instead when the returned value is needed |
| Advice tries to inspect a thrown exception | After advice has no access to the exception details | Use AfterThrowing instead when the exception details are needed |
| Cleanup logic runs but leaves a resource open on the exception path | A separate AfterReturning advice was used instead of After | Switch to After when cleanup must guarantee execution on every path |
| Cleanup logic itself throws and masks the original exception | An unguarded exception inside the After advice body | Wrap cleanup logic in its own try catch so it never masks the original outcome |

> **Note**
> 
> Never let cleanup logic inside After advice throw an unguarded exception. Doing so can mask the original exception the method threw.

---

## 12. Testing Performance & Security

### Testing

Test that After advice fires on both a successful call and a call that deliberately throws to confirm the unconditional guarantee holds.

### Performance

After advice adds a small predictable overhead comparable to Before advice since it runs exactly once per matched call.

### Security

Clearing sensitive thread local or request scoped state through After advice prevents accidental leakage into an unrelated subsequent request.

---

## 13. Best Practices

- Use After advice specifically for cleanup logic that must run unconditionally
- Never let cleanup logic inside After advice throw an unguarded exception
- Combine After with AfterReturning or AfterThrowing when outcome specific logic is also needed
- Prefer After over duplicating identical logic in both AfterReturning and AfterThrowing
- Reach for Around advice when cleanup needs data computed before the method ran

### Key Takeaway

1. After advice always runs regardless of whether the method succeeded or failed
2. It behaves like a finally block with no access to the result or exception
3. It is the natural fit for cleanup logic that must never be skipped
4. AfterReturning and AfterThrowing complement it for outcome specific needs

