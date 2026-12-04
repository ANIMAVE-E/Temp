# RestClient

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-restclient

*RestClient is Spring's modern blocking client for calling the endpoints REST APIs between services designed with a fluent API replacing the older RestTemplate style entirely.*

![Rest apis between services designed the endpoints with restclient as springs modern blocking client for calling them since fluent api replaces the older resttemplate style entirely](../images/spring-boot-microservices-a-to-z-restclient/1788170493140-433914072.png)

---

## 1. What is RestClient?

A fluent builder chains method calls method URI and body together.

Interceptors run logic before and after every request.

A default status handler throws on 4xx and 5xx responses automatically.

> 💡 **Definition**
> 
> RestClient is Spring's modern fluent blocking HTTP client supporting interceptors and automatic error status handling replacing the older imperative RestTemplate style.

---

## 2. Why RestClient Matters

RestClient's fluent API is more readable and less error prone than RestTemplate's older imperative style.

Built in interceptors and status handling reduce boilerplate that every service to service call would otherwise repeat.

### What RestClient Provides

- A fluent readable API for building requests
- Interceptors for cross cutting concerns like logging
- Automatic error handling for 4xx and 5xx responses
- A single shared thread safe client instance

---

## 3. Analogy: A Well Designed Remote Control

Picture a well designed remote control with labeled buttons where each button does exactly one obvious thing and no manual is ever needed to operate it correctly.

> 💡 **Analogy**
> 
> A well designed remote control with labeled buttons has each button do exactly one obvious thing. No manual is ever needed to operate it correctly since the design speaks for itself. RestClient's fluent API reads that exact same intuitive way.

![A well designed remote control with labeled buttons with each button doing exactly one obvious thing and no manual ever needed to operate it correctly](../images/spring-boot-microservices-a-to-z-restclient/1788170493848-888253232.png)

---

## 4. Core Concepts

A few core ideas define exactly how RestClient behaves.

### 4.1 Fluent Builder

A fluent builder chains method calls method URI and body together.

### 4.2 Interceptors

Interceptors run logic before and after every request.

### 4.3 Default Status Handling

A default status handler throws on 4xx and 5xx automatically.

![Core restclient ideas including fluent builder chains method calls method uri and body interceptors run logic before and after every request and default status handler throws on four xx and five xx automatically](../images/spring-boot-microservices-a-to-z-restclient/1788170494432-974668081.png)

---

## 5. How It Works

A single chained call triggers the network request and deserializes its response.

1. Code calls get or post on a shared RestClient instance
2. A URI method specifies the target path and variables
3. retrieve() triggers the actual blocking network call
4. A body method deserializes the response into a Java type

![Code calling get or post on a shared restclient instance with uri method specifying the target path and variables retrieve triggering the actual blocking network call and body method deserializing the response into a java type](../images/spring-boot-microservices-a-to-z-restclient/1788170495031-380319653.png)

---

## 6. Architecture & Components

RestClient exposes a small set of building blocks layered on top of a request factory.

- RestClient.Builder as the configuration entry point
- ClientHttpRequestInterceptor as the pluggable interceptor interface
- defaultStatusHandler as the configurable error mapping mechanism
- ClientHttpRequestFactory as the underlying transport implementation

| Client Choice | Status |
|---|---|
| RestTemplate | The older imperative style client still supported but no longer recommended for new code |
| RestClient instead | The fluent builder style is the current recommended approach |

---

## 7. Setup & Configuration

An interceptor can be registered to log every outgoing request's target.

**java**

```java
@Bean
public RestClient inventoryClient(RestClient.Builder builder) { return builder.baseUrl("http://inventory-service:8082").requestInterceptor((request, body, execution) -> { log.info("Calling " + request.getURI()); return execution.execute(request, body); }).build();
}
```

This exact bean logs every outgoing request's target URI before executing it.

---

## 8. Basic Implementation

A GET call deserializes its response directly into a typed DTO.

**java**

```java
public AvailabilityResponse checkAvailability(String productId) { return inventoryClient.get().uri("/internal/inventory/{id}/availability", productId).retrieve().body(AvailabilityResponse.class);
}
```

This exact method chains uri retrieve and body together into one fluent readable call.

---

## 9. Advanced Concepts

Choosing RestTemplate versus RestClient depends primarily on whether new code is being written.

### 9.1 RestTemplate

RestTemplate was the older imperative style client still supported but no longer recommended for new code.

### 9.2 RestClient

RestClient instead has the fluent builder style as the current recommended approach.

![RestTemplate being the older imperative style client still supported but no longer recommended for new code compared to RestClient instead having the fluent builder style as the current recommended approach](../images/spring-boot-microservices-a-to-z-restclient/1788170495615-104929865.png)

---

## 10. Practical / Real-World Usage

Order service sharing one RestClient bean shows exactly how consistent configuration pays off.

- Order service shares one RestClient bean
- Every call to inventory service reuses the same configured instance
- Connection pooling and interceptors apply consistently everywhere
- No duplicated client configuration exists anywhere in the codebase

![Order service sharing one restclient bean with every call to inventory service reusing the same configured instance so connection pooling and interceptors apply consistently everywhere](../images/spring-boot-microservices-a-to-z-restclient/1788170496181-124902057.png)

---

## 11. Error Handling & Troubleshooting

Most RestClient related issues trace back to a missing interceptor or misconfigured status handling.

| Problem | Likely Cause | Fix |
|---|---|---|
| A 4xx response is not handled gracefully | No custom status handler was registered for that specific case | Register an onStatus handler for the expected error condition |
| Multiple RestClient instances created unnecessarily | A new instance was built per call instead of reusing a shared bean | Reuse a single shared RestClient bean across the application |
| Deserialization fails silently | The response body type mismatched the target DTO | Verify the target DTO matches the actual response shape |
| Interceptor logic never runs | The interceptor was registered on a different unused client instance | Verify the interceptor is registered on the actual bean being used |

> **Note**
> 
> RestClient should always be configured and injected as a single shared bean never instantiated ad hoc per call.

---

## 12. Testing Performance & Security

### Testing

Verify a RestClient call correctly handles both success and error status codes.

### Performance

Sharing a single RestClient instance leverages connection pooling far more efficiently than creating new clients per call.

### Security

An interceptor is the natural place to attach service-to-service authentication credentials to every outgoing call.

---

## 13. Best Practices

- Prefer RestClient over RestTemplate for all new code
- Configure and share exactly one RestClient bean per target service
- Use interceptors for cross cutting concerns like logging and authentication
- Register explicit status handlers for meaningful error conditions
- Reuse the shared bean rather than instantiating RestClient manually

### Key Takeaway

1. RestClient is Spring's modern fluent blocking HTTP client
2. It replaces the older RestTemplate for new code
3. Interceptors handle cross cutting concerns consistently
4. A single shared bean should be reused across every call to a given service

