# CORS

*Spring Boot & Microservices › Spring Cloud Gateway*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-27-spring-cloud-gateway/spring-boot-microservices-a-to-z-cors

*CORS controls which browser origins are allowed to call at all since the browser itself enforces the rules the gateway advertises rather than the gateway blocking traffic on its own.*

![Rate limiting covered controlling how often a caller can call while cors controls which browser origins are allowed to call at all since the browser itself enforces the rules the gateway advertises](../images/spring-boot-microservices-a-to-z-cors/1788181577743-682684219.png)

---

## 1. What is CORS?

Allowed origins list which web frontends can call the gateway.

A preflight request checks permission before the real call.

Response headers tell the browser what is allowed.

> 💡 **Definition**
> 
> CORS is a browser enforced mechanism where the gateway advertises which origins methods and headers it allows and the browser itself blocks any request that falls outside that advertised policy.

---

## 2. Why CORS Matters

Allowing every origin with a wildcard for convenience opens the api to any web page anywhere on the internet.

Listing only known trusted origins explicitly instead limits browser based access to frontends that need it.

### What Proper CORS Configuration Provides

- Protection against arbitrary web pages calling the api from a browser
- Explicit trust boundaries around which frontends can reach the platform
- Compatibility with legitimate browser based frontends the platform owns
- A clear signal to browsers about which methods and headers are permitted

---

## 3. Analogy: A Venue Guest List

Picture a venue guest list checked before anyone is let inside the door where a visitor from an unlisted address is turned away at the entrance and only addresses on the approved list are ever admitted inside.

> 💡 **Analogy**
> 
> A venue guest list checked before anyone is let inside the door has a visitor from an unlisted address turned away at the entrance. Only addresses on the approved list are ever admitted inside regardless of how they ask. CORS checks a browser origin against an allowed list that exact same strict way.

![A venue guest list checked before anyone is let inside the door where a visitor from an unlisted address is turned away at the entrance and only addresses on the approved list are ever admitted inside](../images/spring-boot-microservices-a-to-z-cors/1788181578353-611397317.png)

---

## 4. Core Concepts

A few core ideas define exactly how CORS behaves.

### 4.1 Allowed Origins

Allowed origins list which web frontends can call the gateway.

### 4.2 The Preflight Request

A preflight request checks permission before the real call.

### 4.3 Response Headers

Response headers tell the browser what is allowed.

![Core cors ideas including allowed origins list which web frontends can call the gateway a preflight request checks permission before the real call and response headers tell the browser what is allowed](../images/spring-boot-microservices-a-to-z-cors/1788181578936-364866666.png)

---

## 5. How It Works

A preflight exchange happens before the browser ever sends the actual request.

1. A browser page on one origin tries to call the gateway on another
2. The browser sends a preflight options request first
3. The gateway responds with allowed origins methods and headers
4. The browser only sends the real request if that response allows it

![Browser page on one origin trying to call the gateway on another the browser sending a preflight options request first the gateway responding with allowed origins methods and headers and the browser only sending the real request if that response allows it](../images/spring-boot-microservices-a-to-z-cors/1788181579538-869197502.png)

---

## 6. Architecture & Components

CORS configuration lives at the gateway layer where every external browser request first arrives.

- A configured list of explicitly allowed origins
- A list of allowed http methods for cross origin calls
- A list of allowed and exposed headers
- Preflight handling for the automatic browser options request

| Origin Policy | Tradeoff |
|---|---|
| Allowing every origin with a wildcard for convenience | Opens the api to any web page anywhere on the internet |
| Listing only known trusted origins explicitly instead | Limits browser based access to frontends that need it |

---

## 7. Setup & Configuration

CORS mappings are declared centrally at the gateway rather than in every downstream service.

**yaml**

```yaml
spring: cloud: gateway: globalcors: cors-configurations: '[/**]': allowedOrigins: https://app.example.com allowedMethods: GET,POST,PUT,DELETE allowedHeaders: '*'
```

This exact configuration only allows requests originating from app.example.com across every route on the gateway.

---

## 8. Basic Implementation

A CorsConfigurationSource bean gives full programmatic control when more logic is needed.

**java**

```java
@Bean
public CorsWebFilter corsWebFilter() { CorsConfiguration config = new CorsConfiguration(); config.setAllowedOrigins(java.util.List.of("https://app.example.com")); config.setAllowedMethods(java.util.List.of("GET", "POST", "PUT", "DELETE")); config.setAllowedHeaders(java.util.List.of("*")); UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource(); source.registerCorsConfiguration("/**", config); return new CorsWebFilter(source);
}
```

This exact bean produces the identical CORS policy using the programmatic api instead of yaml.

---

## 9. Advanced Concepts

Choosing a wildcard origin versus explicit trusted origins dramatically affects the platform's browser facing attack surface.

### 9.1 Wildcard Origin

Allowing every origin with a wildcard for convenience opens the api to any web page anywhere on the internet.

### 9.2 Explicit Trusted Origins

Listing only known trusted origins explicitly instead limits browser based access to frontends that need it.

![Allowing every origin with a wildcard for convenience opening the api to any web page anywhere on the internet compared to listing only known trusted origins explicitly instead limiting browser based access to frontends that need it](../images/spring-boot-microservices-a-to-z-cors/1788181580137-705662038.png)

---

## 10. Practical / Real-World Usage

A React app calling apis through the gateway shows exactly how explicit origin configuration works in practice.

- A React app on one domain calls apis served from the gateway
- The gateway is configured to allow that exact frontend origin
- Browser requests succeed while random other sites are blocked
- The frontend team never has to work around browser cors errors

![React app on one domain calling apis served from the gateway with the gateway configured to allow that exact frontend origin so browser requests succeed while random other sites are blocked](../images/spring-boot-microservices-a-to-z-cors/1788181580703-632346487.png)

---

## 11. Error Handling & Troubleshooting

Most CORS issues trace back to a mismatched origin list or a missing allowed header.

| Problem | Likely Cause | Fix |
|---|---|---|
| A legitimate frontend gets blocked by the browser | Its exact origin is missing from the allowed origins list | Add the frontend's precise origin to the allowed list |
| A preflight request fails even though the real call would work | A required method or header is not included in the cors configuration | Include every method and header the frontend sends |
| Cors works locally but fails after deployment | The deployed frontend origin differs from what local testing used | Update allowed origins to match the actual deployed domain |
| Credentials such as cookies are not sent with cross origin requests | Allow credentials was never enabled alongside a specific origin | Enable allow credentials and avoid the wildcard origin when using cookies |

> **Note**
> 
> CORS only protects a platform meaningfully when the allowed origins list is kept to trusted frontends rather than defaulting to a permissive wildcard.

---

## 12. Testing Performance & Security

### Testing

Verify both an allowed origin succeeds and a disallowed origin is blocked by the browser.

### Performance

Preflight requests add one extra round trip which browsers cache briefly to avoid repeating on every call.

### Security

A wildcard origin combined with allowed credentials creates a serious security gap and should never be configured together.

---

## 13. Best Practices

- List explicit trusted origins rather than using a wildcard
- Never combine a wildcard origin with allowed credentials
- Include exactly the methods and headers frontends need
- Test cors behavior against both allowed and disallowed origins
- Review the allowed origins list whenever a new frontend is added

### Key Takeaway

1. CORS is enforced by the browser based on headers the gateway advertises
2. Explicit trusted origins are far safer than a permissive wildcard
3. The preflight request checks permission before the real call is sent
4. It completes the gateway's security controls alongside authentication and rate limiting

