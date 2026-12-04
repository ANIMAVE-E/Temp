# Request Lifecycle

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-request-lifecycle

*DispatcherServlet covered how one request gets dispatched to one handler. This topic zooms out to the complete journey a request takes from the moment it leaves a client to the moment a response arrives back including every layer that touches it along the way.*

![A client request passing through filters into DispatcherServlet through a controller and back as a response](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210302922-230657647.png)

---

## 1. What is Request Lifecycle?

Request lifecycle is the complete ordered sequence a single HTTP request passes through starting at the embedded server and ending back at the client covering every filter interceptor and handler that touches it along the way.

> 💡 **Definition**
> 
> Request lifecycle is the full ordered path a single HTTP request travels through an application starting with servlet filters continuing through DispatcherServlet and its interceptor chain reaching the actual controller and returning back out through every one of those same layers in reverse.

---

## 2. Why Do We Need To Understand This?

Cross cutting concerns like logging authentication and timing all need to hook into this lifecycle somewhere specific. Choosing the wrong layer for the wrong concern causes real bugs.

### 2.1 What Understanding This Prevents

- Placing authentication logic somewhere it cannot block an unauthorized request in time
- Expecting a Filter to see the resolved controller method when only an interceptor can
- Misunderstanding why an exception thrown deep inside a controller still reaches a global handler
- Missing the exact point where a request timing measurement should start and end

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Trip Through An Airport**
> 
> A passenger moves through a fixed sequence at any airport. Check-in happens first. Security screening happens next. The gate check happens after that. Boarding happens last. Skipping a step or reaching the wrong one out of order simply is not possible. A request moves through Spring MVC the same way. Filters run first. DispatcherServlet and its interceptors run next. The controller runs after that. And the response travels all the way back out through those same checkpoints in reverse.

![A passenger moving through check-in security and the gate in a fixed sequence before boarding](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210303171-317758767.png)

---

## 4. Core Concepts

Interceptors expose four distinct hook points that give fine grained access to different moments in the request lifecycle.

- preHandle runs before the controller method executes and can stop the request outright
- The controller method itself runs next producing the actual result
- postHandle runs after a successful controller call but before the response is finalised
- afterCompletion runs once the entire request is complete regardless of success or failure

![preHandle running before the handler postHandle running after and afterCompletion running last](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210303238-507085671.png)

---

## 5. How It Works

1. Servlet filters run first in their registered order before Spring even enters the picture
2. DispatcherServlet receives the request and begins its own dispatch process
3. Registered interceptors run their preHandle methods in order
4. The controller executes and the response finally gets written back through the same layers in reverse

![Filters running first DispatcherServlet dispatching interceptors running and the controller executing before the response is written](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210303300-112960315.png)

---

## 6. Architecture & Components

Filters wrap the entire servlet including DispatcherServlet itself while interceptors sit inside DispatcherServlet wrapping only the handler invocation. A filter sees every request to the servlet container while an interceptor only sees requests DispatcherServlet dispatches.

![A filter chain wrapping an interceptor chain wrapping the handler itself](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210303366-787853519.png)

---

## 7. Setup & Configuration

**java**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer { @Override public void addInterceptors(InterceptorRegistry registry) { registry.addInterceptor(new RequestTimingInterceptor()); }
}
```

---

## 8. Basic Implementation

**java**

```java
public class RequestTimingInterceptor implements HandlerInterceptor { public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) { request.setAttribute("startTime", System.currentTimeMillis()); return true; } public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) { long start = (long) request.getAttribute("startTime"); System.out.println("Request took " + (System.currentTimeMillis() - start) + "ms"); }
}
```

afterCompletion runs whether the controller succeeded or threw an exception which makes it the reliable place to measure a request's total duration.

---

## 9. Advanced Concepts

### 9.1 Short Circuiting With preHandle

Returning false from preHandle stops the request immediately before it ever reaches the controller which is exactly how a custom authentication check can block an unauthorized request cleanly.

### 9.2 Exceptions Mid Lifecycle

An exception thrown inside a controller skips postHandle entirely but afterCompletion still runs and receives that exception as a parameter which is exactly why cleanup logic belongs there rather than in postHandle.

---

## 10. Practical / Real-World Usage

![A filter logging the start time and an interceptor logging duration together timing the full request](../images/spring-boot-microservices-a-to-z-request-lifecycle/1787210303503-51134806.png)

- Request timing and logging spanning the entire lifecycle from filter to interceptor
- Authentication checks running early enough in preHandle to block an unauthorized request
- Correlation IDs attached in a filter and read later by both interceptors and controllers
- Cleanup logic guaranteed to run in afterCompletion regardless of whether the request succeeded

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| Interceptor never runs | It was never registered through addInterceptors on WebMvcConfigurer |
| postHandle never runs for a failing request | This is expected. postHandle only runs after a successful handler call |
| Filter cannot see the resolved handler | Filters run before DispatcherServlet resolves anything. Use an interceptor instead |
| Timing measurement looks wrong under an exception | startTime logic belongs in afterCompletion rather than postHandle for this exact reason |

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc exercises registered filters and interceptors alongside the controller which gives a realistic test of the full lifecycle rather than only the controller method in isolation.

### 12.2 Performance

Every registered filter and interceptor adds a small fixed cost per request which stays negligible for a reasonable number of them but is worth keeping lean on a high throughput path.

### 12.3 Security

Authentication and authorization checks belong as early in this lifecycle as possible since a check placed too late risks running business logic before ever confirming the caller was allowed to trigger it.

---

## 13. Best Practices

- Use filters for concerns that need to see every request regardless of whether DispatcherServlet handles it
- Use interceptors for concerns that need access to the resolved handler itself
- Put reliable cleanup logic in afterCompletion rather than postHandle
- Keep the total number of filters and interceptors lean on high throughput endpoints

### Key Takeaway

1. A request moves through filters then DispatcherServlet then interceptors then the controller in that fixed order
2. preHandle can block a request outright while postHandle only runs after success
3. afterCompletion always runs regardless of success or failure making it the reliable place for cleanup
4. Filters see every request while interceptors only see requests DispatcherServlet dispatches

