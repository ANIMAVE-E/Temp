# DispatcherServlet

*Spring Boot & Microservices › Spring MVC & REST*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-5-spring-mvc-rest/spring-boot-microservices-a-to-z-dispatcherservlet

*Spring MVC Architecture named DispatcherServlet as the single front controller without ever looking at the class itself directly. This topic looks at DispatcherServlet on its own terms as an actual concrete class rather than just a diagram label.*

![DispatcherServlet registered at the root path with every request passing through it](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145123-903611466.png)

---

## 1. What is DispatcherServlet?

DispatcherServlet is a concrete Java class extending the standard servlet API that Spring Boot registers automatically and maps to handle every incoming HTTP request for a typical web application.

It is not a Spring specific abstraction floating above the servlet world. It is an actual HttpServlet just like anyone could write by hand which is exactly what lets it plug directly into the embedded Tomcat covered back in Module 3.

> 💡 **Definition**
> 
> DispatcherServlet is the concrete front controller servlet Spring Boot registers automatically against the embedded server that receives every incoming HTTP request and delegates it through the handler mapping and handler adapter chain covered in the previous topic.

---

## 2. Why Do We Need It?

A servlet container like the embedded Tomcat from Module 3 needs some registered servlet to hand a request to. DispatcherServlet is that registered servlet for the entire Spring MVC stack.

### 2.1 What Automatic Registration Saves

- No manual web.xml servlet mapping the way pre Spring Boot applications required
- No manual wiring between the embedded server and the Spring container
- One consistent registration every Spring Boot web application shares
- Zero setup for the overwhelming majority of projects beyond adding spring-boot-starter-web

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Company Mailroom**
> 
> A large company mailroom receives every piece of incoming mail before any of it reaches a specific desk. Nothing gets delivered directly to an individual employee without first passing through that one room. DispatcherServlet is that mailroom for HTTP requests. Every request arrives there first and gets sorted correctly before reaching the controller meant to handle it.

![A mailroom sorting every incoming letter and delivering it to the right desk mirroring DispatcherServlet handling every request](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145391-962615142.png)

---

## 4. Core Concepts

DispatcherServlet sits at the bottom of a small inheritance chain that connects the raw servlet API to Spring's own request handling machinery.

- HttpServlet is the standard servlet API base class every servlet ultimately extends
- FrameworkServlet adds Spring context integration on top of that standard base
- DispatcherServlet extends FrameworkServlet and adds the actual MVC dispatch logic on top of both

![HttpServlet extended by FrameworkServlet extended by DispatcherServlet](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145452-932414055.png)

---

## 5. How It Works

1. The servlet container calls doService whenever a request reaches DispatcherServlet
2. doService delegates into doDispatch which is where the real MVC handling begins
3. doDispatch locates the correct handler using HandlerMapping
4. The located handler is invoked through HandlerAdapter exactly as covered in the previous topic

![doService calling doDispatch which locates and invokes the correct handler](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145513-143956570.png)

---

## 6. Architecture & Components

DispatcherServletAutoConfiguration is the auto configuration class responsible for registering DispatcherServlet against the embedded server without any manual servlet registration code needed anywhere in a typical project.

![Embedded Tomcat auto registering DispatcherServlet with no manual web.xml needed](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145573-647853784.png)

---

## 7. Setup & Configuration

**properties**

```properties
spring.mvc.servlet.path=/api
```

This narrows DispatcherServlet to only handle requests under the /api prefix instead of every request to the application.

---

## 8. Basic Implementation

**java**

```java
@RestController
public class HealthController { @GetMapping("/health") public String health() { return "OK"; }
}
```

Hitting /health passes through DispatcherServlet automatically without a single line of this code ever referencing it directly which is exactly the point of automatic registration.

---

## 9. Advanced Concepts

### 9.1 Multiple DispatcherServlet Instances

A project can register more than one DispatcherServlet each mapped to a different path though this remains rare outside specialised use cases like separating an admin API from a public one at the servlet level.

### 9.2 Filters Versus Interceptors

A servlet Filter runs before DispatcherServlet even sees a request while a Spring HandlerInterceptor runs inside the dispatch process itself which matters when deciding where a piece of cross cutting logic belongs.

---

## 10. Practical / Real-World Usage

![An unmatched URL finding no handler and DispatcherServlet returning a 404 response](../images/spring-boot-microservices-a-to-z-dispatcherservlet/1787210145688-354381187.png)

Every REST endpoint every server rendered page and every static resource request in a typical Spring Boot web application passes through this exact same DispatcherServlet without exception.

---

## 11. Error Handling & Troubleshooting

| Symptom | Likely Cause |
|---|---|
| 404 with no error logged | No handler matched and throw-exception-if-no-handler-found is left at its default off setting |
| Static resources return 404 unexpectedly | spring.mvc.servlet.path was narrowed and now excludes the static resource path |
| Custom servlet never receives any request | DispatcherServlet still claims the root path ahead of it |
| Filter never runs before dispatch | The filter was registered after DispatcherServlet in the filter chain order |

> **Debugging Tip**
> 
> Enabling spring.mvc.throw-exception-if-no-handler-found turns a silent 404 into an explicit NoHandlerFoundException which is far easier to diagnose than an empty response with no clear cause.

---

## 12. Testing Performance & Security

### 12.1 Testing

MockMvc simulates requests through the same DispatcherServlet dispatch logic without needing a real running server which keeps controller tests both fast and realistic.

### 12.2 Performance

Handler resolution is cached after the first match for a given URL pattern which keeps the per request overhead of dispatching through this servlet effectively negligible.

### 12.3 Security

Because every request passes through this one servlet a security filter registered ahead of it in the chain reliably sees every single request with no way for a request to slip past unnoticed.

---

## 13. Best Practices

- Rely on automatic DispatcherServlet registration rather than configuring it manually
- Reach for spring.mvc.servlet.path only when a genuine need to scope it exists
- Prefer HandlerInterceptor over a raw Filter for logic that needs access to the resolved handler
- Enable throw-exception-if-no-handler-found during development to catch routing mistakes early

### Key Takeaway

1. DispatcherServlet is a real concrete HttpServlet rather than an abstract Spring only concept
2. Spring Boot registers it automatically against the embedded server with zero manual setup
3. doDispatch is where the actual handler lookup and invocation happens
4. Filters run ahead of it while interceptors run inside its own dispatch process

