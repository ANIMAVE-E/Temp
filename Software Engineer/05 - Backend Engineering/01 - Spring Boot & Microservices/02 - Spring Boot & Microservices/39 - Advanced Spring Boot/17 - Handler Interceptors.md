# Handler Interceptors

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-handler-interceptors

*A HandlerInterceptor runs before and after a specific controller method executes giving it access to the actual handler and the model a plain servlet filter never has.*

![DispatcherServlet resolving a handler and running preHandle the controller postHandle view rendering and afterCompletion in sequence](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509597894-152107000.png)

---

## 1. What is a HandlerInterceptor?

HandlerInterceptor is a Spring MVC specific interface that only applies to requests already mapped to a controller.

It exposes three methods giving access at different points around the controller's own execution.

Unlike a servlet filter it can see the actual handler object and the model being prepared for the view.

> 💡 **Definition**
> 
> A HandlerInterceptor is a Spring MVC component that hooks into the request lifecycle around a resolved controller method. preHandle runs before the controller postHandle runs after it with access to the model and afterCompletion runs once the view has fully rendered. This deeper access into Spring MVC's own machinery is what distinguishes it from a plain servlet filter.

---

## 2. Why HandlerInterceptor Matters

A servlet filter only ever sees a raw request and response with no knowledge of which controller if any will handle it.

HandlerInterceptor operates after Spring MVC has resolved the handler giving it richer context to work with.

### What HandlerInterceptor Enables

- Access to the actual resolved handler method before it executes
- The ability to modify the model or view right before rendering happens
- Guaranteed cleanup logic through afterCompletion regardless of an exception
- Behavior scoped precisely to certain controllers through path pattern configuration

---

## 3. Analogy: The Museum Docent

An entrance security desk checks everyone at the door while a museum docent stationed at a specific exhibit room knows exactly which exhibit a visitor is heading to.

> 💡 **Analogy**
> 
> An entrance security desk checks every visitor the same way regardless of where they are headed inside the building. A museum docent stationed at a specific exhibit room instead knows exactly which exhibit a visitor is about to see and can add commentary right before and right after they view it. HandlerInterceptor plays that docent role inside Spring MVC. It knows exactly which controller a request is headed to and can act with that specific context in mind.

![An entrance desk checking every visitor generically compared to a docent stationed at a specific exhibit room with detailed context](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509598856-604515845.png)

---

## 4. Core Concepts

HandlerInterceptor's three methods each run at a distinct point around the controller's execution.

### 4.1 preHandle And postHandle

preHandle runs before the controller and can stop the request early while postHandle runs after with access to the model and view.

### 4.2 afterCompletion

afterCompletion runs once the view has fully rendered and is guaranteed to run even if the controller threw an exception.

![HandlerInterceptor's three methods each giving access at a different point around the actual resolved handler](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509599667-693151123.png)

---

## 5. How It Works

Each method's execution depends on whether the previous step in the chain succeeded.

1. DispatcherServlet resolves which controller method will handle the request
2. Every registered interceptor's preHandle runs and a false return stops the request immediately
3. The controller method executes only if every preHandle returned true
4. postHandle runs after the controller and afterCompletion runs once the view has rendered regardless of any exception

![preHandle deciding whether the controller runs and postHandle and afterCompletion following through to completion](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509600418-68168191.png)

---

## 6. Architecture & Components

Each method receives arguments giving it exactly the context it needs at that point in the lifecycle.

- preHandle receiving the request response and the resolved handler object itself
- postHandle additionally receiving the ModelAndView before it renders
- afterCompletion additionally receiving any exception the controller may have thrown
- Interceptors registered with specific path patterns and exclusions through WebMvcConfigurer

| Method | Runs | Access |
|---|---|---|
| preHandle | Before the controller method | Request response and handler |
| postHandle | After the controller method | Additionally the ModelAndView |
| afterCompletion | After the view fully renders | Additionally any thrown exception |
| addInterceptors | Registers interceptors with path patterns | Configured through WebMvcConfigurer |

---

## 7. Setup & Configuration

An interceptor is registered through WebMvcConfigurer with explicit path patterns and exclusions.

**java**

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new AuthCheckInterceptor())
                .addPathPatterns("/api/**")
                .excludePathPatterns("/api/public/**");
    }
}
```

This interceptor applies to every API path except the ones explicitly excluded under public.

---

## 8. Basic Implementation

An auth check interceptor can stop a request early by returning false from preHandle.

**java**

```java
public class AuthCheckInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws IOException {
        String token = request.getHeader("Authorization");
        if (token == null) {
            response.sendError(401);
            return false;
        }
        return true;
    }
}
```

Any request missing the header never reaches its controller since preHandle both writes the error response and returns false.

---

## 9. Advanced Concepts

postHandle and afterCompletion serve two very different but equally useful purposes.

### 9.1 Modifying The Model In postHandle

postHandle can add a common attribute like a page title or navigation data to every view without repeating that logic in each controller.

### 9.2 Guaranteed Cleanup With afterCompletion

afterCompletion always runs even after an exception making it the reliable place to release a resource or clear thread local state.

![postHandle adding a common attribute to every view and afterCompletion running cleanup logic reliably even after an exception](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509601252-305573455.png)

---

## 10. Practical / Real-World Usage

HandlerInterceptor fits any concern needing awareness of the specific controller being invoked.

- An authentication check that stops a request before the controller runs at all
- Adding a common model attribute such as the current user to every rendered view
- Timing a controller's execution specifically rather than the whole filter chain
- Clearing a thread local context reliably in afterCompletion regardless of how the request ended

![An application using HandlerInterceptor for an auth check common model attributes and thread local cleanup](../images/spring-boot-microservices-a-to-z-handler-interceptors/1788509601935-81513917.png)

---

## 11. Error Handling & Troubleshooting

Most HandlerInterceptor bugs come from an incomplete response or an assumption about which methods ran.

| Problem | Likely Cause | Fix |
|---|---|---|
| A stopped request returns an empty response | preHandle returned false without writing any response content | Always write a meaningful response before returning false from preHandle |
| afterCompletion throws a null pointer exception | It assumed preHandle had set up state that never ran due to an earlier interceptor stopping the chain | Guard afterCompletion logic against the case where preHandle never fully ran |
| postHandle never sees an expected model attribute | The controller returned a response type that skips view rendering such as a REST body | Remember postHandle is only meaningful for requests that produce a ModelAndView |
| Two interceptors run in an unexpected order | Their registration order in addInterceptors did not match the intended sequence | Register interceptors in the exact order their dependencies require |

> **Note**
> 
> postHandle and its ModelAndView access only make sense for traditional view rendering. A REST controller returning a response body directly skips that step entirely so postHandle logic depending on the model will not behave as expected there.

---

## 12. Testing Performance & Security

### Testing

Test an interceptor's full sequence including a scenario where preHandle stops the request before the controller runs.

### Performance

Interceptor overhead is small but keep preHandle especially fast since it runs before every matching controller invocation.

### Security

Treat an authentication interceptor as security critical and test its rejection path as thoroughly as its success path.

---

## 13. Best Practices

- Always write a complete response before returning false from preHandle
- Use afterCompletion specifically for cleanup that must run regardless of outcome
- Scope interceptors precisely with addPathPatterns and excludePathPatterns
- Remember postHandle only applies meaningfully to view rendering requests
- Register interceptors in an order that respects any dependency between them

### Key Takeaway

1. HandlerInterceptor operates with awareness of the actual resolved controller method
2. preHandle can stop a request early while postHandle can adjust the model before rendering
3. afterCompletion is the reliable place for cleanup since it always runs regardless of exceptions
4. Its richer context is what sets it apart from a plain servlet filter operating on raw requests

