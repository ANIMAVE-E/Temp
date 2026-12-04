# Servlet Filters

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-servlet-filters

*Implementing a servlet filter means working with its full lifecycle and using FilterRegistrationBean to control exactly which paths it covers and where it sits in the chain.*

![A FilterRegistrationBean configuring URL patterns and an order value before registering a filter instance](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509506717-703546667.png)

---

## 1. What are Servlet Filters?

A servlet filter implementation follows a defined lifecycle with init doFilter and destroy methods.

FilterRegistrationBean gives fine control over exactly which URL patterns a filter applies to and its precise order among other filters.

This level of control matters once an application has several filters that need to run in a specific relative sequence.

> 💡 **Definition**
> 
> A servlet filter implements the Filter interface with init doFilter and destroy lifecycle methods matching the container's own lifecycle. FilterRegistrationBean wraps a filter instance letting an application configure its URL pattern scope and explicit order. This precise control becomes essential once multiple filters including framework provided ones like Spring Security's chain must execute in a specific sequence.

---

## 2. Why Servlet Filters Matter

A filter registered without explicit configuration applies to every path in an undefined order relative to other filters.

Real applications often need a filter scoped to specific paths and positioned precisely relative to security or logging filters.

### What Servlet Filters Enable

- Precise URL pattern scoping so a filter only applies where it is needed
- Explicit ordering relative to other filters including Spring Security's own chain
- Full lifecycle control through init and destroy for setup and cleanup logic
- Request and response wrapping to modify or cache content for downstream use

---

## 3. Analogy: The Adjustable Checkpoint Gate

A fixed one size gate covers every lane the same way while an adjustable checkpoint gate can be configured for specific lanes and queue position.

> 💡 **Analogy**
> 
> A fixed toll gate covers every lane on a highway the exact same way with no room for adjustment. An adjustable checkpoint gate can instead be configured to cover only certain lanes and positioned at a specific point in the traffic queue relative to other checkpoints. FilterRegistrationBean gives a servlet filter that same adjustable precision. It configures exactly which paths a filter covers and exactly where it sits relative to every other filter.

![A fixed gate covering every lane uniformly compared to an adjustable checkpoint gate configured for specific lanes and queue position](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509507874-299598179.png)

---

## 4. Core Concepts

A working filter combines its lifecycle methods with careful registration configuration.

### 4.1 The Filter Lifecycle

init runs once at startup doFilter runs for every matching request and destroy runs once at shutdown.

### 4.2 FilterRegistrationBean For Fine-Grained Control

FilterRegistrationBean configures exactly which URL patterns a filter matches and its explicit order among other registered filters.

![The filter lifecycle of init doFilter and destroy all controlled through FilterRegistrationBean registration](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509508584-372814972.png)

---

## 5. How It Works

Each lifecycle method runs at a distinct point tied to the container's own startup and shutdown.

1. The container calls init exactly once when the application starts up
2. The filter is now ready and waits for matching requests to arrive
3. doFilter runs once for every request matching the filter's configured URL pattern
4. The container calls destroy exactly once as the application shuts down

![init running once at startup doFilter running per matching request and destroy running once at shutdown](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509509371-524742792.png)

---

## 6. Architecture & Components

FilterRegistrationBean exposes several configuration points beyond a plain Filter implementation.

- addUrlPatterns restricting the filter to specific paths rather than every request
- setOrder controlling this filter's exact position relative to every other registered filter
- addInitParameter passing configuration values into the filter's init method
- setEnabled toggling a registered filter on or off without removing its bean definition

| Lifecycle Method | Called |
|---|---|
| init | Once when the container starts the application |
| doFilter | Once per request matching the filter's URL pattern |
| destroy | Once when the container shuts down the application |
| setOrder | Configures relative execution order at registration time |

---

## 7. Setup & Configuration

FilterRegistrationBean wraps a plain Filter instance with precise scoping and ordering.

**java**

```java
@Bean
public FilterRegistrationBean<IpAllowlistFilter> ipAllowlistFilter() {
    FilterRegistrationBean<IpAllowlistFilter> registration = new FilterRegistrationBean<>();
    registration.setFilter(new IpAllowlistFilter());
    registration.addUrlPatterns("/admin/*");
    registration.setOrder(1);
    return registration;
}
```

This filter only applies to paths under admin and runs with a high priority order value ahead of most other filters.

---

## 8. Basic Implementation

A full filter implementation uses each lifecycle method for its intended purpose.

**java**

```java
public class IpAllowlistFilter implements Filter {

    private Set<String> allowedIps;

    @Override
    public void init(FilterConfig filterConfig) {
        allowedIps = Set.of("10.0.0.1", "10.0.0.2");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws IOException, ServletException {
        if (allowedIps.contains(request.getRemoteAddr())) {
            chain.doFilter(request, response);
        } else {
            ((HttpServletResponse) response).sendError(403);
        }
    }

    @Override
    public void destroy() {
        allowedIps = null;
    }
}
```

init loads the allowlist once doFilter enforces it on every matching request and destroy cleans up when the application shuts down.

---

## 9. Advanced Concepts

A filter can wrap the request or response to change how downstream code experiences it.

### 9.1 Wrapping Request And Response

HttpServletRequestWrapper lets a filter cache or modify the body so it can be read multiple times by downstream code.

### 9.2 Explicit Ordering Among Several Filters

setOrder ensures a predictable sequence when several filters including Spring Security's own chain must run in a specific relative order.

![A raw request wrapped to cache its body alongside several filters given an explicit order for predictable execution sequence](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509510194-552848021.png)

---

## 10. Practical / Real-World Usage

Precise filter registration commonly supports several distinct operational needs at once.

- A request body caching filter using ContentCachingRequestWrapper to support logging the body later
- An IP allowlist filter scoped narrowly to admin only paths
- A GZIP compression filter applied broadly to reduce outgoing response size
- A filter ordered explicitly ahead of Spring Security's chain to reject certain requests earlier

![An application registering a request body caching filter an IP allowlist filter and a GZIP compression filter all through FilterRegistrationBean](../images/spring-boot-microservices-a-to-z-servlet-filters/1788509511153-326814693.png)

---

## 11. Error Handling & Troubleshooting

Most servlet filter bugs come from an incorrect URL pattern or a broken wrapper delegation.

| Problem | Likely Cause | Fix |
|---|---|---|
| A filter runs on unintended paths | Its URL pattern was too broad or left at the default matching everything | Scope addUrlPatterns precisely to the paths that truly need this filter |
| A response wrapper breaks downstream content | The wrapper failed to properly delegate an overridden method to the original response | Ensure every overridden wrapper method still calls through to the underlying implementation |
| A custom filter conflicts with Spring Security's chain | Its order value placed it in an unexpected position relative to the security chain | Set an explicit order value accounting for where security filters already sit |
| Filter configuration values are missing at runtime | Init parameters were never passed through the registration bean | Add required values with addInitParameter on the FilterRegistrationBean |

> **Note**
> 
> A response wrapper that overrides a method without calling the original implementation can silently break functionality other filters or the servlet itself depend on. Every wrapper override should delegate to the wrapped object unless intentionally changing that specific behavior.

---

## 12. Testing Performance & Security

### Testing

Test a filter's URL pattern scoping directly confirming it applies to intended paths and skips unrelated ones.

### Performance

Scope a filter narrowly with addUrlPatterns whenever possible to avoid unnecessary work on requests it was never meant to touch.

### Security

Order security related filters carefully relative to Spring Security's own chain to avoid accidentally bypassing an authentication check.

---

## 13. Best Practices

- Scope every filter's URL patterns as narrowly as its actual purpose requires
- Set an explicit order whenever a filter's relative position to another filter matters
- Always delegate properly inside a request or response wrapper's overridden methods
- Use init and destroy for genuine setup and cleanup rather than leaving them empty by habit
- Test filter ordering explicitly when Spring Security or another filter chain is also present

### Key Takeaway

1. A servlet filter's init doFilter and destroy methods follow the container's own lifecycle
2. FilterRegistrationBean configures precise URL pattern scope and explicit ordering
3. Request and response wrapping lets a filter modify or cache content for downstream code
4. Careful ordering matters most once Spring Security or several filters share the same chain

