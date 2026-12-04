# Custom Actuator Endpoints

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39

*A custom actuator endpoint extends Spring Boot's management interface with operational data specific to one application beyond the built in health and metrics endpoints.*

![An endpoint bean annotated and registered with the actuator becoming reachable under its own management path](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508047735-510523292.png)

---

## 1. What is a Custom Actuator Endpoint?

Actuator ships built in endpoints such as health metrics and env for common operational needs.

A custom endpoint adds application specific operational data through that exact same management interface.

It appears alongside every built in endpoint reachable under its own path once exposed.

> 💡 **Definition**
> 
> A custom actuator endpoint is a Spring bean annotated with Endpoint that exposes application specific operational data or actions through the actuator management interface. ReadOperation WriteOperation and DeleteOperation map onto the endpoint's supported HTTP methods. It becomes reachable under its own actuator path exactly like a built in endpoint such as health.

---

## 2. Why Custom Actuator Endpoints Matter

Operational teams already rely on the actuator interface for health checks and metrics during incidents.

A custom endpoint puts application specific operational data in that same familiar place instead of a separate ad hoc API.

### What Custom Actuator Endpoints Enable

- Application specific operational data exposed through a familiar management interface
- Runtime actions such as toggling a feature flag without a full deployment
- Consistent security and exposure configuration shared with every other actuator endpoint
- A single well known place operators check during an incident rather than several scattered tools

---

## 3. Analogy: The Extra Dashboard Gauge

A car dashboard ships standard gauges for speed and fuel while an enthusiast can add a custom gauge for something specific like turbo boost.

> 💡 **Analogy**
> 
> A car dashboard ships with standard gauges for speed fuel and engine temperature that every driver expects. An enthusiast can add a custom gauge showing turbo boost pressure right alongside those standard ones without replacing the dashboard. A custom actuator endpoint works the same way. It sits right alongside the standard health and metrics endpoints adding exactly the operational data one application needs.

![A dashboard with standard gauges plus a custom gauge added alongside them for the driver to read](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508048759-851456441.png)

---

## 4. Core Concepts

A custom endpoint combines a class level annotation with operation level annotations for each supported action.

### 4.1 Endpoint And Operation Annotations

Endpoint marks the class while ReadOperation WriteOperation and DeleteOperation mark individual methods handling each action.

### 4.2 Exposing Over Web Or JMX

A custom endpoint can be reachable over HTTP over JMX or both depending on the application's exposure configuration.

![An Endpoint class with read write and delete operations both exposed over web or JMX](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508049491-240073490.png)

---

## 5. How It Works

A custom endpoint follows the same discovery and exposure process every actuator endpoint goes through.

1. The application starts and Spring Boot discovers any bean annotated with Endpoint
2. Its operation methods are mapped onto the actuator path matching that endpoint's id
3. Boot checks whether this endpoint id appears in the configured exposure list
4. An included endpoint becomes reachable while an excluded one stays hidden entirely

![Boot discovering a custom endpoint mapping its operations and checking the exposure list before making it reachable or hidden](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508050191-837205195.png)

---

## 6. Architecture & Components

Operation annotations map directly onto the HTTP verb a client would use against the endpoint.

- ReadOperation mapping onto an HTTP GET request against the endpoint
- WriteOperation mapping onto an HTTP POST request that changes state
- DeleteOperation mapping onto an HTTP DELETE request that removes something
- Selector marking a method parameter as a path segment for a specific resource

| Annotation | HTTP Method |
|---|---|
| @ReadOperation | GET |
| @WriteOperation | POST |
| @DeleteOperation | DELETE |
| @Selector | Path variable within the endpoint URL |

---

## 7. Setup & Configuration

A custom endpoint stays hidden until its id is explicitly added to the web exposure list.

**properties**

```properties
# application.properties
management.endpoints.web.exposure.include=health,metrics,featureFlags
```

Only endpoints listed here become reachable over HTTP even if their bean is registered in the context.

---

## 8. Basic Implementation

A custom endpoint can expose the current state of every feature flag in the application.

**java**

```java
@Component
@Endpoint(id = "featureFlags")
public class FeatureFlagsEndpoint {

    private final FeatureFlagService featureFlagService;

    public FeatureFlagsEndpoint(FeatureFlagService featureFlagService) {
        this.featureFlagService = featureFlagService;
    }

    @ReadOperation
    public Map<String, Boolean> flags() {
        return featureFlagService.allFlags();
    }
}
```

This becomes reachable at slash actuator slash featureFlags returning every flag's current state as JSON.

---

## 9. Advanced Concepts

Write operations and path selectors turn a read only endpoint into a real operational tool.

### 9.1 Toggling State With WriteOperation

A WriteOperation method lets an operator flip a feature flag or adjust a setting without a full application deployment.

### 9.2 Targeting A Specific Resource With Selector

Selector captures a path segment letting one endpoint operate against a specific named flag or resource identified in the URL.

![A write request carrying a selector path parameter identifying and toggling a specific flag at runtime](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508050925-847127462.png)

---

## 10. Practical / Real-World Usage

Custom endpoints commonly expose exactly the operational detail a specific application needs during day to day operation.

- A cache statistics endpoint showing hit rate and current entry count for quick diagnosis
- A feature flag toggle endpoint letting an operator flip a flag during an incident
- A business health detail endpoint reporting domain specific readiness beyond generic health
- A queue depth endpoint reporting how much backlog a background worker currently has

![An operations team using cache statistics feature flag toggle and business health detail endpoints all through the actuator management interface](../images/spring-boot-microservices-a-to-z-custom-actuator-endpoints-m39/1788508051557-820223793.png)

---

## 11. Error Handling & Troubleshooting

Most custom endpoint issues come from an exposure configuration mistake or a mismatched operation annotation.

| Problem | Likely Cause | Fix |
|---|---|---|
| The endpoint never appears in the actuator listing | Its id was never added to the web exposure include list | Add the exact endpoint id to management.endpoints.web.exposure.include |
| A GET request returns a method not allowed error | The method was annotated WriteOperation instead of ReadOperation | Match the operation annotation to the HTTP verb the client needs |
| Sensitive data is exposed publicly through a custom endpoint | The endpoint was exposed without any additional access control applied | Secure actuator endpoints behind authentication just like any other sensitive route |
| A write operation has no visible effect | The underlying service method it calls was never invoked correctly | Add logging inside the operation method to confirm it executes as expected |

> **Note**
> 
> Exposing an endpoint over the web exposure list makes it reachable but does not automatically secure it. Any custom endpoint that reveals sensitive data or performs a meaningful action should sit behind the same authentication the rest of the application uses.

---

## 12. Testing Performance & Security

### Testing

Test a custom endpoint's read and write operations directly against its actuator path using an integration test.

### Performance

Keep a read operation fast and lightweight since it may be polled frequently by monitoring tooling.

### Security

Restrict access to any custom endpoint exposing internal state or accepting a write action to authorized operators only.

---

## 13. Best Practices

- Only expose the specific custom endpoints an application truly needs in production
- Secure any write capable custom endpoint behind proper authentication
- Keep read operations fast since monitoring tools may poll them frequently
- Give each custom endpoint a clear descriptive id matching what it reports or controls
- Log meaningful write operations for an audit trail of runtime changes made through them

### Key Takeaway

1. A custom actuator endpoint extends Boot's management interface with application specific data
2. Endpoint ReadOperation WriteOperation and DeleteOperation together define its full behavior
3. An endpoint must be explicitly exposed before it becomes reachable over the web
4. Custom endpoints should be secured just as carefully as any other sensitive application route

