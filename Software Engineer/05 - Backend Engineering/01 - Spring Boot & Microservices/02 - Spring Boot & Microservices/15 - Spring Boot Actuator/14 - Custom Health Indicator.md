# Custom Health Indicator

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-custom-health-indicator

*A custom health indicator lets an application check its own specific dependency such as an external payment gateway and feed that result into the overall health endpoint.*

![An application specific external dependency checked by a custom health indicator feeding into overall health aggregation](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100993466-921726924.png)

---

## 1. What is a Custom Health Indicator?

A custom health indicator implements Spring's HealthIndicator interface to check something specific to one application.

This might be an external payment gateway a message queue connection or any other dependency the built in indicators covered in the previous topic never anticipated.

Once registered as a Spring bean it is automatically discovered and its result contributes to the overall aggregated health status.

This directly extends the health indicator concept with something entirely application defined.

> 💡 **Definition**
> 
> A custom health indicator implements HealthIndicator to check an application specific dependency with its result automatically contributing to the overall aggregated health status.

---

## 2. Why Custom Health Indicators Matter

Built in indicators cannot know about an application's own specific external dependencies like a third party payment gateway.

A custom indicator extends the exact same consistent health reporting system to cover those application specific concerns directly.

### What Custom Health Indicators Provide

- Coverage for application specific dependencies built in indicators cannot anticipate
- Automatic integration into the same overall aggregated health status
- The ability to attach rich detail describing exactly why a check failed
- A consistent extension point matching the same pattern as built in indicators

---

## 3. Analogy: A Custom Sensor Feeding Into The Same Overall Status Light

Think of a custom health indicator like a factory installing its own custom sensor to monitor a piece of equipment unique to its own production line while still feeding into the same overall status light.

> 💡 **Analogy**
> 
> A standard set of sensors covers common factory equipment but one particular production line might have a unique piece of machinery needing its own custom sensor. That custom sensor still feeds into the exact same overall status light everything else reports to. A custom health indicator plays that exact same integrating role for application specific dependencies.

![A custom sensor installed for equipment unique to one production line feeding into the same overall status light](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100994065-204909026.png)

---

## 4. Core Concepts

A few pieces cover how a custom health indicator is built.

### 4.1 The HealthIndicator Interface

Implementing this interface's single health method is what makes a class function as a genuine health indicator.

### 4.2 The Health Builder

This fluent builder constructs the actual Health result including its status and any additional detail worth reporting.

### 4.3 The Naming Convention For Discovery

The bean's name determines the key under which its result appears in the detailed health response following the same convention covered in the previous topic.

![Custom health indicator pieces including the HealthIndicator interface the Health builder and the naming convention](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100994660-89378570.png)

---

## 5. How It Works

A custom indicator follows the same discovery process as any built in indicator.

1. A class implements HealthIndicator with its own custom check logic
2. It is registered as a Spring bean like any other component
3. Health aggregation automatically discovers this registered indicator
4. The health endpoint is requested triggering every registered indicator including this one
5. This indicator's result contributes to the overall aggregated status

![A custom HealthIndicator class registered as a bean discovered automatically and contributing its result when the health endpoint is requested](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100995247-986180886.png)

---

## 6. Architecture & Components

A custom indicator relies on the exact same infrastructure covering built in indicators.

- The custom class implementing HealthIndicator
- The Health.Builder fluent API for constructing the result
- The health aggregation logic treating this indicator identically to built in ones
- Any external dependency the check needs to verify

| Health.Builder Method | Purpose |
|---|---|
| up | Marks the result as UP |
| down | Marks the result as DOWN |
| withDetail | Attaches an additional named piece of information |
| build | Produces the final Health result |

---

## 7. Setup & Configuration

No special configuration beyond the standard Actuator setup earlier in this module is needed to register a custom indicator.

**java**

```java
import org.springframework.boot.actuate.health.Health;
import org.springframework.boot.actuate.health.HealthIndicator;
import org.springframework.stereotype.Component; @Component
public class PaymentGatewayHealthIndicator implements HealthIndicator { @Override public Health health() { boolean reachable = paymentGatewayClient.ping(); return reachable? Health.up().build(): Health.down().build(); }
}
```

This custom indicator automatically appears in the detailed health response as paymentGateway once registered.

---

## 8. Basic Implementation

Adding detail through withDetail gives an operator much richer context than a bare status alone.

**java**

```java
@Override
public Health health() { try { long start = System.currentTimeMillis(); boolean reachable = paymentGatewayClient.ping(); long duration = System.currentTimeMillis() - start; return Health.up().withDetail("responseTimeMs", duration).build(); } catch (Exception e) { return Health.down(e).withDetail("error", e.getMessage()).build(); }
}
```

This version reports response time on success and the actual exception detail on failure.

---

## 9. Advanced Concepts

Checking a critical external dependency and attaching rich detail both matter for real world usage.

### 9.1 Checking An External Payment Gateway

A payment gateway health indicator can catch a genuine outage before customers start experiencing failed transactions rather than only discovering it through customer complaints.

### 9.2 Attaching Rich Failure Detail

Including specific error detail through withDetail turns a bare DOWN status into an immediately actionable diagnostic signal.

![A payment gateway connectivity check producing either an up result with response time detail or a down result with error detail](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100995794-887872581.png)

---

## 10. Practical / Real-World Usage

A message queue connection check shows a custom indicator catching a real operational problem directly.

- The connection to a message queue is unexpectedly lost
- The custom message queue health indicator reports DOWN reflecting that outage
- The overall health endpoint aggregates that into an overall DOWN status
- This surfaces the outage through the same monitoring channel already relied on for everything else

![A lost message queue connection reported by a custom indicator reflected in the overall health endpoint](../images/spring-boot-microservices-a-to-z-custom-health-indicator/1788100996403-595167700.png)

---

## 11. Error Handling & Troubleshooting

Most custom health indicator problems come from an unhandled exception or a slow check.

| Problem | Likely Cause | Fix |
|---|---|---|
| The health endpoint fails entirely rather than reporting DOWN | An unhandled exception escaped the custom indicator's health method | Wrap the check logic in a try catch and return Health.down explicitly |
| The custom indicator never appears in health details | The class was never registered as a Spring bean | Add Component or an equivalent stereotype annotation |
| The health endpoint responds slowly | A custom indicator's check itself is slow such as an uncached network call | Add a reasonable timeout to the underlying check to keep it fast |
| The indicator's key in the response has an unexpected name | The bean name did not match the expected naming convention | Follow the same naming convention covered in the previous health indicators topic |

> **Note**
> 
> Always catch exceptions inside a custom health indicator explicitly. An unhandled exception can break the entire health endpoint rather than just reporting one indicator as DOWN.

---

## 12. Testing Performance & Security

### Testing

Test a custom health indicator directly with both a reachable and an unreachable dependency to confirm it returns the correct status in each case.

### Performance

Keep custom health checks fast since a slow indicator directly delays the entire health endpoint response every time it is polled.

### Security

Avoid exposing sensitive credentials or internal connection details through a custom indicator's detail output.

---

## 13. Best Practices

- Wrap custom check logic in exception handling to avoid breaking the entire health endpoint
- Keep custom checks fast with a reasonable timeout for any external call
- Attach meaningful detail through withDetail without exposing sensitive information
- Follow the same naming convention as built in indicators for consistency
- Reserve custom indicators for critical application specific dependencies

### Key Takeaway

1. A custom health indicator implements HealthIndicator to check an application specific dependency
2. The Health.Builder fluent API constructs the result including optional detail
3. Registration as a Spring bean is all that is needed for automatic discovery
4. Exception handling and fast checks keep a custom indicator reliable and responsive

