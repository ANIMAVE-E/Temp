# CORS

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-cors-m32

*CORS controls which browser origins may call an API at all since browsers block cross origin calls by default unless the server allows them.*

![Internal api security covered protecting service to service calls while cors controls which browser origins may call an api at all since browsers block cross origin calls by default unless the server allows them](../images/spring-boot-microservices-a-to-z-cors-m32/1788415351093-671851353.png)

---

## 1. What is CORS?

An allowed origins list names exactly which websites may call the api.

Allowed methods and headers define what those requests may contain.

The browser enforces these rules not the server or the attacker.

> 💡 **Definition**
> 
> CORS is a browser enforced mechanism where an allowed origins list names exactly which websites may call the api allowed methods and headers define what those requests may contain and the browser enforces these rules not the server or the attacker.

---

## 2. Why CORS Matters

Allowing any origin with a wildcard to avoid configuration work lets any website on the internet call the api from a users browser.

Listing only trusted origins explicitly instead restricts browser based calls to websites the team controls.

### What Explicit Origin Lists Provide

- Browser based calls limited to websites the team controls
- Protection against malicious sites silently calling the api on a users behalf
- A clear record of every frontend allowed to reach the api
- Fewer surprises when a new unexpected origin starts calling in

---

## 3. Analogy: A Bouncer Checking A Guest List

Picture a bouncer checking a guest list before letting someone from another party in where guests from the same venue walk in without any extra check and guests from another venue must be explicitly on the approved list first.

> 💡 **Analogy**
> 
> A bouncer checking a guest list before letting someone from another party in has guests from the same venue walk in without any extra check. Guests from another venue must be explicitly on the approved list first before entry. CORS gives an api that same guest list check for requests coming from a different origin.

![A bouncer checking a guest list before letting someone from another party in where guests from the same venue walk in without any extra check and guests from another venue must be explicitly on the approved list first](../images/spring-boot-microservices-a-to-z-cors-m32/1788415351897-437692375.png)

---

## 4. Core Concepts

A few core ideas define exactly how CORS behaves.

### 4.1 Allowed Origins

An allowed origins list names exactly which websites may call the api.

### 4.2 Allowed Methods And Headers

Allowed methods and headers define what those requests may contain.

### 4.3 Browser Enforcement

The browser enforces these rules not the server or the attacker.

![Core cors ideas including an allowed origins list names exactly which websites may call the api allowed methods and headers define what those requests may contain and the browser enforces these rules not the server or the attacker](../images/spring-boot-microservices-a-to-z-cors-m32/1788415352848-344254317.png)

---

## 5. How It Works

A preflight check run by the browser decides whether the real request is even allowed to proceed.

1. A browser page on one origin tries to call an api on another origin
2. The browser sends a preflight options request first
3. The server responds with which origins methods and headers it allows
4. The browser only proceeds with the real call if the origin is approved

![Browser page on one origin trying to call an api on another origin the browser sending a preflight options request first the server responding with which origins methods and headers it allows and the browser only proceeding with the real call if the origin is approved](../images/spring-boot-microservices-a-to-z-cors-m32/1788415353619-11925717.png)

---

## 6. Architecture & Components

CORS configuration lives close to the API layer and defines exactly which browser origins are trusted.

- An explicit list of trusted origins maintained in configuration
- Allowed HTTP methods scoped to what the frontend needs
- Allowed headers covering only what the frontend sends
- A preflight response handled automatically by the framework

| Origin Policy Choice | Tradeoff |
|---|---|
| Allowing any origin with a wildcard to avoid configuration work | Lets any website on the internet call the api from a users browser |
| Listing only trusted origins explicitly instead | Restricts browser based calls to websites the team controls |

---

## 7. Setup & Configuration

Restricting CORS to specific trusted origins needs only a short bean definition in the security configuration.

**java**

```java
@Bean
CorsConfigurationSource corsConfigurationSource() {
    CorsConfiguration config = new CorsConfiguration();
    config.setAllowedOrigins(List.of("https://app.example.com"));
    config.setAllowedMethods(List.of("GET", "POST"));
    UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
    source.registerCorsConfiguration("/**", config);
    return source;
}
```

This exact configuration restricts browser based calls to one trusted origin using only the two HTTP methods the frontend needs.

---

## 8. Basic Implementation

Annotating a controller with an explicit origin is a lighter weight option for a single endpoint that needs cross origin access.

**java**

```java
@CrossOrigin(origins = "https://app.example.com")
@GetMapping("/public-data")
public Data getData() {
    return dataService.fetch();
}
```

This exact annotation allows only the named origin to call this specific endpoint from a browser.

---

## 9. Advanced Concepts

Choosing a wildcard origin versus an explicit list changes how broadly the api can be called from browser based clients.

### 9.1 Wildcard Origins

Allowing any origin with a wildcard to avoid configuration work lets any website on the internet call the api from a users browser.

### 9.2 Explicit Trusted Origins

Listing only trusted origins explicitly instead restricts browser based calls to websites the team controls.

![Allowing any origin with a wildcard to avoid configuration work letting any website on the internet call the api from a users browser compared to listing only trusted origins explicitly instead which restricts browser based calls to websites the team controls](../images/spring-boot-microservices-a-to-z-cors-m32/1788415354563-658949489.png)

---

## 10. Practical / Real-World Usage

Launching a new marketing site shows exactly how a missing origin entry surfaces immediately as a blocked browser request.

- A frontend team launches a new marketing site on a different domain
- The sites signup form calls the api and the browser blocks the request
- The team adds the new domain to the allowed origins list and the form works
- No server side code changed only the origin configuration

![Frontend team launching a new marketing site on a different domain the sites signup form calling the api and the browser blocking the request and the team adding the new domain to the allowed origins list and the form working](../images/spring-boot-microservices-a-to-z-cors-m32/1788415355752-337603330.png)

---

## 11. Error Handling & Troubleshooting

Most CORS issues trace back to a missing origin entry a disallowed method or a header the frontend sends that was never allowed.

| Problem | Likely Cause | Fix |
|---|---|---|
| A browser blocks the request with a CORS error | The calling origin is missing from the allowed origins list | Add the frontend origin to the allowed origins configuration |
| A preflight request fails before the real call is sent | The requested method or header is not in the allowed list | Add the needed method or header to the CORS configuration |
| CORS works locally but fails after deployment | Production uses a different domain than the local configuration | Add the production domain to the allowed origins list |
| A wildcard origin was used to work around a persistent error | The real missing origin was never identified and added properly | Identify and add the specific missing origin instead of a wildcard |

> **Note**
> 
> CORS only protects users when the allowed origins list stays specific rather than widening into a permissive wildcard.

---

## 12. Testing Performance & Security

### Testing

Verify a request from an untrusted origin is blocked while a request from an approved origin succeeds.

### Performance

A preflight request adds one extra round trip but browsers cache the result for a configurable duration.

### Security

Never combine a wildcard origin with allowing credentials since that combination exposes authenticated data broadly.

---

## 13. Best Practices

- List trusted origins explicitly rather than using a wildcard
- Scope allowed methods and headers to only what is needed
- Never combine a wildcard origin with credentialed requests
- Add new frontend domains to the allowed list as they launch
- Test CORS behavior against both trusted and untrusted origins

### Key Takeaway

1. CORS controls which browser origins may call an api
2. Explicit origin lists are safer than a broad wildcard
3. Preflight requests let the browser enforce rules before the real call
4. The next topic covers CSRF protection for state changing requests

