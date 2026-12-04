# Interceptors

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-interceptors

*An interceptor runs code before and after a call passes through it without the caller or the underlying handler needing to know it exists.*

![A call passing through an interceptor chain before reaching its handler and post hooks running in reverse on the way back](../images/spring-boot-microservices-a-to-z-interceptors/1788508741725-374279862.png)

---

## 1. What is an Interceptor?

An interceptor sits at a chokepoint that every relevant call passes through.

It can run logic before the real call proceeds and again after it completes.

The same general pattern appears in several forms across Spring including incoming web requests outgoing REST calls and outgoing Feign calls.

> 💡 **Definition**
> 
> An interceptor is a general pattern for running code before and after a call at a shared chokepoint. Spring implements this pattern several times in different places such as HandlerInterceptor for incoming requests and ClientHttpRequestInterceptor for outgoing REST calls. Every variant shares the same core idea of wrapping a call with pre and post hooks without changing the call itself.

---

## 2. Why Interceptors Matter

Cross cutting behavior like logging or header injection would otherwise need to be copied into every place a call happens.

An interceptor applies that behavior once at the shared chokepoint every relevant call already passes through.

### What Interceptors Enable

- Consistent behavior applied uniformly at a shared boundary rather than scattered per call site
- Clean separation between business logic and cross cutting concerns like logging or auth
- The same pattern reused across incoming requests outgoing REST calls and outgoing Feign calls
- Early termination of a call chain when a pre hook detects an invalid condition

---

## 3. Analogy: The Toll Booth

A toll booth checks every vehicle passing through it uniformly regardless of where each vehicle started its journey.

> 💡 **Analogy**
> 
> A toll booth on a highway checks every vehicle that passes through it the same way whether it came from one city or another. The vehicle does not need to know the booth exists in advance and the highway beyond the booth does not change because of it. An interceptor works the same way inside an application. It checks or logs every call passing through its chokepoint uniformly without either side needing special awareness of it.

![A toll booth checking every vehicle passing through it uniformly before they continue on the highway](../images/spring-boot-microservices-a-to-z-interceptors/1788508742740-330540316.png)

---

## 4. Core Concepts

Every interceptor variant shares the same two building blocks.

### 4.1 Pre And Post Call Hooks

A pre hook runs before the real call proceeds and a post hook runs after it completes giving access to both sides of the interaction.

### 4.2 Interceptor Chains

Multiple interceptors register together forming a chain executed in a defined order for every matching call.

![The interceptor concept built from pre and post call hooks feeding into a chain of registered interceptors](../images/spring-boot-microservices-a-to-z-interceptors/1788508743512-762373779.png)

---

## 5. How It Works

A chain of interceptors runs its pre hooks in order and its post hooks in the reverse order.

1. A call enters the shared chokepoint where interceptors are registered
2. Each registered interceptor's pre hook runs in registration order
3. The real call proceeds once every pre hook has completed successfully
4. Post hooks run in reverse order as the call completes and the response travels back

![Two interceptors running their pre hooks in order before the real call and their post hooks in reverse order afterward](../images/spring-boot-microservices-a-to-z-interceptors/1788508744173-33990696.png)

---

## 6. Architecture & Components

The interceptor pattern shows up in several distinct places across a typical Spring application.

- HandlerInterceptor wrapping incoming web requests before they reach a controller
- ClientHttpRequestInterceptor wrapping outgoing calls made through RestTemplate
- RequestInterceptor wrapping outgoing calls made through a Feign client
- Channel interceptors wrapping messages passing through a messaging channel

| Interceptor Type | Wraps |
|---|---|
| HandlerInterceptor | Incoming web requests |
| ClientHttpRequestInterceptor | Outgoing RestTemplate calls |
| Feign RequestInterceptor | Outgoing Feign client calls |
| Channel Interceptor | Messages on a messaging channel |

---

## 7. Setup & Configuration

Registering an interceptor typically means adding it to a configured list in a defined order.

**java**

```java
restTemplate.getInterceptors().add(new CorrelationIdInterceptor());
```

Every outgoing call made through this RestTemplate now passes through the interceptor before leaving the application.

---

## 8. Basic Implementation

A correlation id interceptor attaches a shared identifier to every outgoing call for tracing across services.

**java**

```java
public class CorrelationIdInterceptor implements ClientHttpRequestInterceptor {

    @Override
    public ClientHttpResponse intercept(HttpRequest request, byte[] body, ClientHttpRequestExecution execution) throws IOException {
        request.getHeaders().add("X-Correlation-Id", CorrelationContext.current());
        return execution.execute(request, body);
    }
}
```

Every call made through this RestTemplate now carries the current correlation id automatically without any calling code adding it manually.

---

## 9. Advanced Concepts

An interceptor can also decide to stop a chain early or care about the exact order it runs relative to others.

### 9.1 Short-Circuiting A Chain

A pre hook can stop the chain entirely such as when an auth interceptor detects an invalid token before the real call ever runs.

### 9.2 Ordering Multiple Interceptors

Registration order determines execution order so a dependent interceptor must be registered after the one it relies on.

![An auth interceptor stopping the chain early on an invalid token or letting it continue to the next interceptor](../images/spring-boot-microservices-a-to-z-interceptors/1788508744827-116144399.png)

---

## 10. Practical / Real-World Usage

Interceptors commonly handle behavior that needs to apply consistently at a call boundary.

- Propagating a correlation id across every outgoing call for distributed tracing
- Injecting an authentication token automatically onto every outgoing service call
- Logging request and response details uniformly at a shared boundary
- Rejecting a call early when a pre hook detects a missing or invalid credential

![A call boundary applying correlation id propagation auth token injection and request response logging consistently](../images/spring-boot-microservices-a-to-z-interceptors/1788508745473-904838794.png)

---

## 11. Error Handling & Troubleshooting

Most interceptor bugs come from ordering assumptions or a chain that silently never continues.

| Problem | Likely Cause | Fix |
|---|---|---|
| A dependent interceptor sees missing data | It was registered before the interceptor that sets that data up | Reorder registration so a dependency always runs first |
| A call hangs with no response | An interceptor's pre hook never called through to continue the chain | Confirm every interceptor calls the next step unless deliberately stopping |
| One interceptor's failure breaks unrelated calls | An exception inside a shared interceptor propagated up uncaught | Handle exceptions carefully inside any interceptor touching every call |
| Behavior differs between two similar call types | Different interceptor variants such as REST versus Feign were not both updated | Keep equivalent interceptor logic synchronized across every relevant variant |

> **Note**
> 
> An interceptor that touches every call in the application becomes a single point every request depends on. A bug or slow operation inside it affects every call passing through that chokepoint at once.

---

## 12. Testing Performance & Security

### Testing

Test an interceptor chain's full order including both pre and post hooks running in their expected sequence.

### Performance

Keep interceptor logic fast since it runs on every single call passing through its chokepoint.

### Security

Treat an authentication or authorization interceptor as security critical code since every call depends on it behaving correctly.

---

## 13. Best Practices

- Keep each interceptor focused on one clear cross cutting concern
- Order interceptors deliberately when one depends on data set up by another
- Always continue the chain unless intentionally short-circuiting it
- Keep interceptor logic fast since it runs on the hot path of every call
- Apply equivalent interceptor logic consistently across every relevant call type

### Key Takeaway

1. An interceptor runs pre and post hooks at a shared chokepoint every relevant call passes through
2. The same pattern appears across web requests REST calls and Feign calls in different forms
3. Registration order determines the sequence interceptors execute in
4. A pre hook can short-circuit the chain early when a condition fails before the real call runs

