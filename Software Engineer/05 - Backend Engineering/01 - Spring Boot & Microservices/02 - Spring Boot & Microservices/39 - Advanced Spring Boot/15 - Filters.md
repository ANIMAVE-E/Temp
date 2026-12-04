# Filters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-filters-m39

*A filter sits in the servlet container's request chain intercepting every HTTP request and response before Spring MVC ever gets involved.*

![A request passing through the servlet filter chain before reaching DispatcherServlet and back through the chain again for the response](../images/spring-boot-microservices-a-to-z-filters-m39/1788508884538-512744826.png)

---

## 1. What is a Filter?

A servlet filter operates at the container level before any Spring specific routing happens.

It can inspect or modify the raw request and response for every incoming call.

It runs even for requests that never resolve to a Spring controller such as a request for a static file.

> 💡 **Definition**
> 
> A filter is a servlet container component that intercepts every HTTP request and response passing through the application. It sits before DispatcherServlet in the request chain giving it access to the raw request even when no Spring controller ever handles that request. Multiple filters chain together each calling the next until the request finally reaches Spring MVC or gets served directly.

---

## 2. Why Filters Matter

Some cross cutting concerns need to apply to literally every request including ones that never reach a Spring controller.

A filter is the only mechanism positioned early enough in the chain to guarantee that coverage.

### What Filters Enable

- Coverage of every request including static resources that never reach a controller
- Low level access to the raw request and response before Spring MVC processes anything
- A natural place for concerns like CORS handling and top level security enforcement
- The foundation Spring Security itself is built on as a chain of filters

---

## 3. Analogy: The Building Entrance Desk

A building entrance desk checks every visitor before they head toward whichever floor or office they are visiting.

> 💡 **Analogy**
> 
> A building entrance desk checks every single visitor the moment they walk in regardless of which floor or office they are ultimately headed to. The desk does not know or care about the specific meeting a visitor has upstairs. A servlet filter works the same way. It checks every request the moment it arrives long before Spring even knows which controller if any will eventually handle it.

![A building entrance desk checking every visitor first before directing them to their specific floor](../images/spring-boot-microservices-a-to-z-filters-m39/1788508885490-894396907.png)

---

## 4. Core Concepts

Understanding filters starts with where they sit relative to Spring's own machinery.

### 4.1 The Servlet Filter Chain

Filters chain together at the container level each one calling the next until the chain reaches DispatcherServlet.

### 4.2 Filters Versus Interceptors

A filter runs before Spring resolves a handler while an interceptor only runs for a request that Spring MVC has already mapped to a controller.

![The servlet filter concept running at container level before Spring MVC resolves a handler applying to every request](../images/spring-boot-microservices-a-to-z-filters-m39/1788508886223-127947721.png)

---

## 5. How It Works

A request travels through every registered filter in order before Spring MVC gets a chance to route it.

1. A request arrives at the servlet container and enters the ordered filter chain
2. Each filter runs its own logic and then calls the chain to continue to the next filter
3. The chain eventually reaches DispatcherServlet which routes to a handler or returns a not found response
4. The response travels back through the same filters in reverse order before reaching the client

![A request passing through each filter in order reaching DispatcherServlet and the response unwinding back through the chain](../images/spring-boot-microservices-a-to-z-filters-m39/1788508886873-156664958.png)

---

## 6. Architecture & Components

The scope difference between a filter and an interceptor matters most for requests Spring never routes.

- A filter applying to every request the container receives regardless of routing outcome
- An interceptor applying only to requests Spring MVC has already mapped to a controller
- Filters typically handling concerns like CORS compression and security enforcement
- Interceptors typically handling concerns tied to the specific handler being invoked

| Aspect | Filter | Interceptor |
|---|---|---|
| Runs at | Servlet container level | Spring MVC handler mapping level |
| Applies to | Every request including unmapped ones | Only requests mapped to a controller |
| Access level | Raw request and response | Handler and model aware context |
| Typical use | CORS security compression | Auth checks tied to a specific handler |

---

## 7. Setup & Configuration

A basic filter implements the standard servlet Filter interface.

**java**

```java
public class RequestTimingFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws IOException, ServletException {
        long start = System.currentTimeMillis();
        chain.doFilter(request, response);
        long duration = System.currentTimeMillis() - start;
        System.out.println("Request took " + duration + "ms");
    }
}
```

Calling chain.doFilter passes control to the next filter or eventually to DispatcherServlet itself.

---

## 8. Basic Implementation

Registering a filter as a Spring bean makes it part of the application's servlet chain automatically.

**java**

```java
@Component
public class RequestTimingFilterBean extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {
        long start = System.currentTimeMillis();
        filterChain.doFilter(request, response);
        System.out.println(request.getRequestURI() + " took " + (System.currentTimeMillis() - start) + "ms");
    }
}
```

OncePerRequestFilter guarantees this logic runs exactly once per request even across internal request forwarding.

---

## 9. Advanced Concepts

Because a filter applies so broadly its exact scope and ordering deserve close attention.

### 9.1 Requests That Never Reach A Controller

A filter still runs for a request serving a static asset or one that ultimately returns a not found response since it sits before that routing decision happens.

### 9.2 Filter Ordering

Multiple filters execute in a configured order which matters when one filter's logic depends on another having already run.

![A static asset request passing only through the filter chain while an API request continues on through handler mapping to a controller](../images/spring-boot-microservices-a-to-z-filters-m39/1788508887623-956233023.png)

---

## 10. Practical / Real-World Usage

Filters commonly handle the broadest cross cutting concerns an application needs applied everywhere.

- A CORS filter applying consistent cross origin rules to every incoming request
- A request logging filter capturing every request including ones serving static assets
- Spring Security's own filter chain enforcing authentication before any request reaches a controller
- A compression filter applied uniformly to every outgoing response

![A web application applying a CORS filter a request logging filter and a security filter chain uniformly to every request](../images/spring-boot-microservices-a-to-z-filters-m39/1788508888312-446615420.png)

---

## 11. Error Handling & Troubleshooting

Most filter bugs come from a broken chain call or an ordering mistake.

| Problem | Likely Cause | Fix |
|---|---|---|
| Every request hangs with no response | A filter never called chain.doFilter to continue the chain | Always call the chain method unless deliberately short-circuiting the request |
| A security filter is bypassed for some requests | It was registered after a filter that already returned a response | Order security related filters early enough in the chain |
| A filter runs twice for one request | Internal forwarding triggered the filter again outside OncePerRequestFilter | Extend OncePerRequestFilter to guarantee single execution per request |
| Static resources are missing an expected header | A filter was scoped only to specific URL patterns excluding static paths | Review the filter's URL pattern to confirm it covers every intended path |

> **Note**
> 
> A filter that forgets to call chain.doFilter silently stops every request from reaching DispatcherServlet at all. This produces a hanging or empty response with no obvious error message pointing at the real cause.

---

## 12. Testing Performance & Security

### Testing

Test a filter's behavior against both requests that reach a controller and ones that do not such as a static resource.

### Performance

Keep filter logic fast since it runs on the hot path of literally every request the application receives.

### Security

Treat security related filters as the first line of defense and order them early enough that nothing can bypass them.

---

## 13. Best Practices

- Always call chain.doFilter unless deliberately stopping the request early
- Extend OncePerRequestFilter to avoid duplicate execution on internal forwards
- Order security and CORS related filters early in the chain
- Keep filter logic lightweight since it runs for every single request
- Use a filter rather than an interceptor for any concern that must cover unmapped requests too

### Key Takeaway

1. A filter intercepts every request at the servlet container level before Spring MVC gets involved
2. It applies even to requests that never reach a controller unlike an interceptor
3. Filters chain together in order each one passing control to the next
4. Spring Security itself is built as a chain of filters showing how central this pattern is

