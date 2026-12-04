# Info Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-info-endpoint

*The info endpoint exposes arbitrary static or dynamic details about a running application such as its build version and git commit.*

![Build information git commit information and custom properties all combined into the info endpoint](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094588282-714650272.png)

---

## 1. What is the Info Endpoint?

The info endpoint reports arbitrary descriptive information about the running application rather than any operational health signal.

Any property placed under the info prefix in application configuration automatically appears in this endpoint's response.

Build tooling can also automatically populate build and git details without any manual configuration.

This differs entirely from the health endpoint covered in the previous topic which reports operational wellbeing rather than descriptive metadata.

> 💡 **Definition**
> 
> The info endpoint exposes arbitrary descriptive application details such as build version and git commit through properties under the info prefix and automatic build tooling integration.

---

## 2. Why the Info Endpoint Matters

Knowing exactly which version of an application is running in a given environment is essential during an incident investigation.

The info endpoint gives that answer immediately without needing to check deployment logs or ask another team.

### What the Info Endpoint Provides

- Immediate visibility into exactly which build and commit is currently running
- A flexible place to expose any arbitrary application metadata
- Automatic population of build and git details with no manual code
- A quick diagnostic tool during a production incident investigation

---

## 3. Analogy: A Product ID Plate Listing Serial Number And Manufacture Date

Think of the info endpoint like a manufactured product's ID plate listing its serial number and manufacture date right on the product itself.

> 💡 **Analogy**
> 
> An ID plate attached directly to a product lets anyone identify exactly which unit and batch they are looking at without needing separate paperwork. The info endpoint gives a running application that same self identifying plate reporting exactly which version and commit is deployed.

![A manufactured product with an ID plate listing its serial number and manufacture date](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094588836-591907132.png)

---

## 4. Core Concepts

A few sources together populate the info endpoint's response.

### 4.1 The info Properties Namespace

Any property configured under the info prefix in application.yml automatically appears in the endpoint's response.

### 4.2 InfoContributor

This interface lets a developer add fully custom dynamic information to the info endpoint through code rather than static configuration.

### 4.3 Auto Populated Build And Git Details

Build tooling plugins can automatically generate build-info.properties and git.properties files that Actuator picks up without any manual wiring.

![Info endpoint sources including the info properties namespace the InfoContributor interface and auto populated build and git files](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094589403-17398136.png)

---

## 5. How It Works

Every registered info contributor adds its own piece to the final combined response.

1. A client requests the info endpoint
2. Every registered InfoContributor including built in ones for build and git details is queried
3. Each contributor's result is merged together into one combined structure
4. The final combined JSON response is returned to the caller

![Every InfoContributor queried and merged together into one combined JSON response](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094589968-686839013.png)

---

## 6. Architecture & Components

A few pieces cooperate to populate the info endpoint with meaningful data.

- The info properties namespace for simple static values
- InfoContributor implementations for dynamic custom content
- Build tool plugins generating build-info.properties and git.properties
- Actuator's automatic merging of every contributor's output

| Source | Typical Content |
|---|---|
| info.* properties | Simple static values configured directly |
| Build info plugin | Version artifact name and build timestamp |
| Git commit plugin | Commit hash branch and commit timestamp |
| Custom InfoContributor | Any dynamic value computed at runtime |

---

## 7. Setup & Configuration

Static values can be added directly through configuration properties.

**yaml**

```yaml
info: app: name: order-service description: Handles order placement and fulfillment
```

This configuration alone makes those two values appear automatically in the info endpoint's response.

---

## 8. Basic Implementation

The Maven build info plugin automatically generates build metadata for the info endpoint.

**xml**

```xml
<plugin> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-maven-plugin</artifactId> <executions> <execution> <goals> <goal>build-info</goal> </goals> </execution> </executions>
</plugin>
```

This generates a build-info.properties file automatically included in the info endpoint response with no manual coding required.

---

## 9. Advanced Concepts

A custom InfoContributor and combining build with git details unlock richer diagnostic value.

### 9.1 A Custom InfoContributor

**java**

```java
@Component
public class DeploymentInfoContributor implements InfoContributor { @Override public void contribute(Info.Builder builder) { builder.withDetail("deployedAt", Instant.now().toString()); }
}
```

### 9.2 Combining Build And Git Info For Deployment Tracing

Having both build version and the exact git commit visible together in one endpoint makes tracing exactly which code is running in production dramatically faster.

![Maven build info and git commit plugins generating files that enable exact deployment tracing](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094590522-878964340.png)

---

## 10. Practical / Real-World Usage

Diagnosing a production incident shows the info endpoint's real diagnostic value.

- A production incident is reported against a specific running instance
- An engineer checks that instance's info endpoint immediately
- The exact deployed git commit is identified instantly
- Root cause diagnosis proceeds much faster with that exact version confirmed

![An engineer checking the info endpoint during a production incident to identify the exact deployed commit](../images/spring-boot-microservices-a-to-z-info-endpoint/1788094591086-37528667.png)

---

## 11. Error Handling & Troubleshooting

Most info endpoint problems come from missing build tooling configuration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Build details never appear in the info endpoint | The build-info Maven or Gradle goal was never configured | Add the build-info plugin execution to the build configuration |
| Git details never appear in the info endpoint | The git commit id plugin was never added to the build | Add the appropriate git commit information plugin |
| A custom InfoContributor never contributes its data | The class was never registered as a Spring bean | Add Component or an equivalent stereotype annotation |
| The info endpoint returns an empty response | No info properties or contributors were ever configured at all | Add at least basic static info properties or a custom contributor |

> **Note**
> 
> Combining build version with the exact git commit hash gives the fastest possible way to confirm exactly what code is running in any given environment during an incident.

---

## 12. Testing Performance & Security

### Testing

Test that a custom InfoContributor produces the expected content and that build tooling correctly generates the expected metadata files.

### Performance

The info endpoint is typically inexpensive to compute since most of its content is static or precomputed at build time.

### Security

Avoid exposing sensitive internal details through the info endpoint since it is often less tightly secured than other Actuator endpoints.

---

## 13. Best Practices

- Enable both build info and git commit plugins for fast deployment tracing
- Keep info endpoint content limited to useful non sensitive metadata
- Use a custom InfoContributor for any dynamic runtime detail worth exposing
- Check the info endpoint early during any production incident investigation
- Review exactly what information this endpoint exposes before deploying to production

### Key Takeaway

1. The info endpoint exposes descriptive application metadata rather than health status
2. Static properties InfoContributor implementations and build tooling all populate it
3. Build and git details together enable fast exact deployment version tracing
4. Sensitive internal details should never be exposed through this endpoint

