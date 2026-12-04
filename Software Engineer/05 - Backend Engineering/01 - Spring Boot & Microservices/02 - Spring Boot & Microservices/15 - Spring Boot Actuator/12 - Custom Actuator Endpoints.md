# Custom Actuator Endpoints

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-custom-actuator-endpoints

*A custom Actuator endpoint lets an application expose its own operational data or actions alongside the built in endpoints.*

![Application specific operational logic exposed through a custom endpoint class alongside the built in Actuator endpoints](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100817991-257533485.png)

---

## 1. What is a Custom Actuator Endpoint?

A custom Actuator endpoint is a class annotated to mark it as a genuine Actuator endpoint exposing operational data or actions specific to one application.

Read write and delete style operations are declared as individual annotated methods on that class.

Once registered as a Spring bean it is automatically discovered and exposed alongside every built in endpoint earlier in this module.

This is the right tool for exposing something specific to an application such as clearing a cache or toggling a feature flag.

> 💡 **Definition**
> 
> A custom Actuator endpoint is an application defined class exposing its own operational data or actions through annotated read write and delete operation methods.

---

## 2. Why Custom Actuator Endpoints Matter

Built in Actuator endpoints cover general purpose operational concerns but every application has its own specific operational needs too.

Custom endpoints extend the exact same consistent operational interface to cover those application specific needs directly.

### What Custom Actuator Endpoints Provide

- A consistent way to expose application specific operational actions
- Integration with the same exposure and security infrastructure covering built in endpoints
- Support for read write and delete style operations depending on the actual need
- A clean alternative to a bespoke undocumented management API

---

## 3. Analogy: Adding A Custom Gauge Unique To One Specific Production Line

Think of a custom Actuator endpoint like a factory adding its own custom gauge to the control room dial board for a measurement unique to that specific production line.

> 💡 **Analogy**
> 
> A standard control room dial board covers common measurements every factory needs. One particular production line might need its own specialized gauge tracking something unique to its own process. Adding that custom gauge right onto the same board keeps everything in one consistent familiar place. A custom Actuator endpoint plays that exact same role for application specific operational needs.

![A factory control room dial board with standard gauges plus a custom gauge added for one specific production line](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100818542-373762002.png)

---

## 4. Core Concepts

A handful of annotations cover how a custom endpoint is defined.

### 4.1 The Endpoint Class Annotation

This annotation marks a class as a genuine Actuator endpoint and assigns it an identifying id used in its exposed path.

### 4.2 Read Write And Delete Operations

Individual methods annotated for read write or delete style operations map onto GET POST and DELETE HTTP requests respectively.

### 4.3 Path Parameters Through A Selector

A selector annotated method parameter binds a path segment directly letting an operation target one specific resource.

![Custom endpoint annotations including the endpoint class annotation read write and delete operation methods](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100819109-230777162.png)

---

## 5. How It Works

A custom endpoint follows the same discovery and registration process as any other Spring bean.

1. A class is annotated marking it as a custom Actuator endpoint
2. It is registered as a Spring bean like any other component
3. Actuator's infrastructure automatically discovers this registered endpoint
4. It becomes exposed under its configured id alongside every other endpoint
5. A client requesting that path invokes the matching annotated operation method

![A custom endpoint class registered as a bean discovered by Actuator and exposed to handle requests through its operation methods](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100819713-721977813.png)

---

## 6. Architecture & Components

Custom endpoints reuse the exact same infrastructure already covering the built in endpoints throughout this module.

- The custom endpoint class itself carrying its identifying id
- Operation methods handling read write and delete style requests
- The shared endpoint exposure and security configuration covering every endpoint
- Spring's normal bean registration mechanism discovering the endpoint automatically

| Operation Style | Maps To |
|---|---|
| Read operation | An HTTP GET request |
| Write operation | An HTTP POST request |
| Delete operation | An HTTP DELETE request |

---

## 7. Setup & Configuration

No special configuration beyond the standard Actuator setup earlier in this module is needed to register a custom endpoint.

**java**

```java
import org.springframework.boot.actuate.endpoint.annotation.Endpoint;
import org.springframework.boot.actuate.endpoint.annotation.ReadOperation;
import org.springframework.stereotype.Component; @Component
@Endpoint(id = "features")
public class FeatureFlagsEndpoint { @ReadOperation public Map<String, Boolean> currentFlags() { return featureFlagService.getAllFlags(); }
}
```

This custom endpoint automatically becomes reachable at actuator features once registered.

---

## 8. Basic Implementation

A selector lets an operation target one specific named resource through the URL path itself.

**java**

```java
import org.springframework.boot.actuate.endpoint.annotation.Selector;
import org.springframework.boot.actuate.endpoint.annotation.WriteOperation; @WriteOperation
public void toggleFlag(@Selector String flagName, boolean enabled) { featureFlagService.setFlag(flagName, enabled);
}
```

This lets an operator toggle one specific named feature flag directly through the custom endpoint's path.

---

## 9. Advanced Concepts

Write operations are especially powerful since they let an endpoint trigger a real action rather than only report information.

### 9.1 A Cache Clearing Write Operation

**java**

```java
@WriteOperation
public void clearCache() { cacheManager.getCacheNames().forEach(name -> cacheManager.getCache(name).clear());
}
```

### 9.2 Feature Flag Toggling

A custom endpoint exposing feature flag control lets an operator adjust application behavior instantly without a redeploy exactly the same way the loggers endpoint covered earlier in this module changes logging behavior.

![A write operation invoked to either clear the application cache or toggle a feature flag](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100820259-920826126.png)

---

## 10. Practical / Real-World Usage

Clearing a stale cache in production shows a custom endpoint solving a genuine operational need.

- Stale cached data is reported causing incorrect responses
- An operator calls the custom cache clearing endpoint's write operation
- The application cache is cleared immediately without any restart
- Fresh data is served correctly on the very next request

![An operator calling a custom cache endpoint's write operation to clear stale cached data without a restart](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints/1788100820826-591653796.png)

---

## 11. Error Handling & Troubleshooting

Most custom endpoint problems come from registration or exposure mistakes.

| Problem | Likely Cause | Fix |
|---|---|---|
| The custom endpoint never appears at all | The class was never registered as a Spring bean | Add Component or an equivalent stereotype annotation |
| The custom endpoint returns 404 despite being registered | It was never explicitly exposed alongside other selected endpoints | Add the custom endpoint's id to the exposure configuration |
| A write operation appears to have no effect | The operation method was not correctly annotated as a write operation | Verify the correct write operation annotation is applied to that method |
| A selector parameter never binds correctly | The path structure sent by the caller does not match the expected selector position | Confirm the exact path segment order matches the operation method's parameters |

> **Note**
> 
> A custom endpoint follows the exact same exposure rules as built in endpoints. It must be explicitly registered and exposed before it becomes reachable.

---

## 12. Testing Performance & Security

### Testing

Test each operation method directly by loading the real Spring context and invoking the custom endpoint through MockMvc.

### Performance

A custom endpoint's overhead depends entirely on what its operation methods do so keep expensive logic out of read operations checked frequently.

### Security

A write or delete operation can trigger a genuine change in application behavior and must be secured at least as carefully as any other sensitive Actuator endpoint.

---

## 13. Best Practices

- Reserve custom endpoints for application specific operational needs
- Secure write and delete operations at least as carefully as built in sensitive endpoints
- Keep read operations fast since monitoring tools may poll them frequently
- Use a selector for operations that need to target one specific named resource
- Document what each custom endpoint does for the operators who will use it

### Key Takeaway

1. A custom Actuator endpoint exposes application specific operational data or actions
2. Read write and delete operations map onto GET POST and DELETE requests
3. A selector binds a path segment for operations targeting one specific resource
4. Custom endpoints follow the same exposure and security rules as built in endpoints

