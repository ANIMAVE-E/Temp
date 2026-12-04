# Request

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-request

*Singleton and Prototype covered the two scopes that work anywhere a Spring container runs. Request scope is the first of the web aware scopes mentioned briefly back in the Bean Scopes overview and it ties a bean's entire lifetime to exactly one incoming HTTP request from the moment that request arrives to the moment its response is finally sent.*

![An HTTP request arriving a bean being created specifically for that request being used throughout request processing and finally being discarded once the response is sent](../images/spring-boot-microservices-a-to-z-request/1787169472301-633289792.png)

---

## 1. What is Request Scope?

Request scope is a bean scope where exactly one instance is created for each individual HTTP request and that instance is discarded once the response for that request has been sent.

Unlike prototype scope where a fresh instance is created every time the bean is requested a request scoped bean stays the same single instance throughout that one request no matter how many classes ask for it.

This one key difference is what makes request scope perfect for something that needs to stay consistent across several method calls within a single request rather than changing on every call.

A RequestContext class holding a correlation identifier for logging is exactly the kind of object request scope was designed to hold.

Every log line written during that single request can reference the exact same identifier making it trivial to trace one request's full journey through the application afterward.

> 💡 **Definition**
> 
> Request scope is a bean scope where exactly one instance is created for a single HTTP request and reused by every class within that request before being discarded once the response is sent.

---

## 2. Why Do We Need It?

Some data truly belongs to one specific request such as a correlation identifier or a list of validation errors collected while processing that one request.

### 2.1 What Request Scope Makes Possible

- Sharing one consistent instance across every class involved in handling a single request
- Automatically discarding that instance once the request finishes without manual cleanup
- Avoiding the need to pass request specific data through every method signature manually
- Isolating per request data cleanly from every other request happening at the same time

### 2.2 What Would Be Lost Without It

Without request scope a developer would need to either pass request specific data through every method manually or resort to unsafe shared state on a singleton bean.

| Without Request Scope | With Request Scope |
|---|---|
| Request specific data passed manually through every method | Request specific data lives in one shared bean automatically |
| Risk of leaking request data into a singleton | Request data cleanly discarded when the request ends |
| No consistent instance shared across a request | Every class in the request shares the exact same instance |

This sharing is what makes request scope so useful for anything that needs to accumulate information gradually as a request travels through several layers of the application.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Visitor Badge For A Single Meeting**
> 
> A visitor arriving at an office does not receive a badge that works forever. The front desk issues a badge valid only for that one specific visit. The visitor wears that same badge everywhere they go for the duration of that meeting and hands it back the moment they leave letting the badge be discarded entirely. A request scoped bean behaves exactly like that visitor badge. It gets created fresh the moment a request arrives stays the same single instance for every class touched during that request and then disappears completely the moment the response is sent ready for a brand new badge to be issued for the very next visitor.

Just as two visitors on the same day never share one badge two requests happening at the exact same moment never share one request scoped instance either.

![A visitor receiving a badge valid only for one visit using it throughout that visit and returning it once the visit ends mirroring a request scoped bean created for one request and discarded once it completes](../images/spring-boot-microservices-a-to-z-request/1787169472678-861486793.png)

---

## 4. Core Concepts

A handful of rules explain exactly how request scope differs from the two scopes covered in the previous two topics.

### 4.1 One Instance Per Single HTTP Request

Every incoming HTTP request gets its own completely separate instance of a request scoped bean regardless of how many other requests are happening at the same time.

Two users hitting the same endpoint at the exact same moment never risk seeing each other's request scoped data since each request receives its own fully independent instance.

### 4.2 Requires A Real Web Aware Context

Request scope only works inside an application truly handling web requests since the scope itself is tied directly to that request lifecycle.

### 4.3 Usually Needs A Scoped Proxy For Injection

Injecting a request scoped bean into a singleton needs the exact same scoped proxy technique covered in the Prototype topic since the singleton is only constructed once.

Readers already comfortable with the scoped proxy pattern from the Prototype topic will find nothing new here beyond the different scope value being proxied.

### 4.4 Discarded Automatically Once The Request Completes

Unlike prototype scope which leaves cleanup to the developer request scope automatically discards its instance the moment the surrounding request finishes.

### 4.5 Comparing Request To Prototype

Both scopes avoid the shared instance problem singleton has but request scope adds automatic cleanup at the end of a well defined boundary that prototype scope simply does not have.

![Request scope creating one instance per HTTP request requiring a real web aware context usually needing a scoped proxy for injection and being discarded automatically once the request completes](../images/spring-boot-microservices-a-to-z-request/1787169472762-213228855.png)

---

## 5. How It Works

The container follows a sequence tied directly to the web request lifecycle rather than to a simple method call.

1. An HTTP request arrives and DispatcherServlet begins handling it
2. The container creates the request scoped bean for this specific request
3. Every Controller and Service touched during this request shares that same instance
4. The response is sent and the bean is discarded

![An HTTP request arriving DispatcherServlet handling it the container creating a request scoped bean shared across Controller and Service before the response is sent and the bean is discarded](../images/spring-boot-microservices-a-to-z-request/1787169472904-978778608.png)

---

## 6. Architecture & Components

Declaring request scope uses the exact same Scope annotation covered throughout this cluster of topics with a different value.

**java**

```java
@Component
@Scope("request")
public class RequestContext { private String correlationId;
}
```

This single value tells the container RequestContext should be tied to the lifetime of one HTTP request rather than the whole application or a fresh instance every call.

| Scope | Lifetime Boundary |
|---|---|
| singleton | Entire application |
| prototype | Not tracked once handed off |
| request | Exactly one HTTP request |

---

## 7. Setup & Configuration

Injecting a request scoped bean into a singleton needs the proxyMode attribute to work correctly.

**java**

```java
@Component
@Scope(value = "request", proxyMode = ScopedProxyMode.TARGET_CLASS)
public class RequestContext { private String correlationId; public void setCorrelationId(String id) { this.correlationId = id; } public String getCorrelationId() { return correlationId; }
}
```

The proxyMode attribute here creates a lightweight stand in that resolves the real request scoped instance freshly for every actual request instead of being resolved just once.

Without this proxy OrderService would freeze onto whichever RequestContext instance existed the moment OrderService itself was first constructed rather than the correct one for each new request.

---

## 8. Basic Implementation

A slightly larger example shows a singleton Service safely using a request scoped bean through this exact proxy.

**java**

```java
@Service
public class OrderService { private final RequestContext requestContext; public OrderService(RequestContext requestContext) { this.requestContext = requestContext; } public void placeOrder() { // requestContext always reflects the current request correctly }
}
```

Even though OrderService itself is a singleton created once the injected proxy makes sure requestContext always points at the correct instance for whichever request is currently being handled.

This same pattern repeats across every Service or Repository that needs access to request specific data while itself remaining a shared singleton for the rest of the application.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple single request case covered so far.

### 9.1 Using A Request Scoped Bean Outside A Request

Attempting to resolve a request scoped bean from a background thread or during application startup where no real request exists throws an exception since no request context is currently active.

![A singleton injecting a request bean directly failing without a scoped proxy compared to a singleton injecting a scoped proxy correctly and a request bean used outside a real web request causing a runtime exception](../images/spring-boot-microservices-a-to-z-request/1787169473091-157863962.png)

### 9.2 Proxy Mode Choices

The proxyMode attribute can target either the concrete class or an interface the bean implements letting a developer pick whichever style fits the bean being scoped.

Choosing between these two proxy targets usually comes down to whether the bean itself implements a meaningful interface worth proxying instead of the class directly.

---

## 10. Practical / Real-World Usage

Real applications reach for request scope for anything that must stay isolated to exactly one request.

- RequestContext holding a correlation identifier used consistently across logging for one request
- A ValidationErrorCollector accumulating every validation error found during one request
- A request scoped audit trail recording every significant action taken during that request
- Any per request cache avoiding redundant work within a single request without leaking between requests

Every one of these examples depends on the same guarantee that a request scoped bean stays consistent within one request and never spills over into an unrelated one.

![RequestContext holding a correlation identifier logged across one request and ValidationErrorCollector accumulating errors for that same request before being returned in the response](../images/spring-boot-microservices-a-to-z-request/1787169473179-281623793.png)

---

## 11. Error Handling & Troubleshooting

Request scope related problems usually trace back to a missing scoped proxy or an attempt to use the bean outside a real request.

| Symptom | What It Usually Means |
|---|---|
| BeanCreationException mentioning no request bound | The bean was resolved outside a real active HTTP request |
| Same request data appearing across unrelated requests | A scoped proxy is missing and a stale instance is being reused |
| NullPointerException on a request scoped field | The field was set later in the request than where it was read |
| Startup failure referencing request scope | A request scoped bean was resolved eagerly before any request existed |

> **Debugging Tip**
> 
> A BeanCreationException mentioning no request bound almost always means code is trying to use a request scoped bean from a background thread or during startup where no active request exists.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can simulate a full HTTP request using MockMvc letting request scoped beans resolve normally exactly as they would during real request handling.

This is exactly why testing a request scoped bean in complete isolation without a real or simulated request rarely works and often needs to be approached differently.

### 12.2 Performance

Request scope adds a small proxy resolution cost on top of prototype scope but this overhead is negligible compared to the cost of the actual request processing work happening around it.

This small overhead is a reasonable price for the strong isolation guarantee request scope provides especially for any data that must never leak between concurrent users.

### 12.3 Security

Request scope is an excellent place to hold authenticated user context for the duration of exactly one request since it naturally prevents that context from leaking into another user's request.

This natural isolation removes an entire category of bugs where one user's session data might otherwise leak into a completely different user's response by mistake.

---

## 13. Best Practices

- Use request scope for any data that must stay isolated to a single HTTP request
- Always add a scoped proxy when injecting a request scoped bean into a singleton
- Avoid resolving a request scoped bean from a background thread or scheduled task
- Keep request scoped beans lightweight since a fresh one is created for every request
- Test request scoped behaviour using a real simulated HTTP request rather than a plain unit test

Following these practices keeps request scoped data cleanly isolated to the exact request it belongs to without ever risking a leak into an unrelated user's request.

### Key Takeaway

1. Request scope ties one bean instance to exactly one HTTP request
2. It requires a real web aware context and cannot be resolved outside an active request
3. A scoped proxy is almost always needed when injecting it into a singleton bean
4. The instance is discarded automatically once the request finishes with no manual cleanup needed

