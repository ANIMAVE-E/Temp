# What is Actuator

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-what-is-actuator

*Actuator is Spring Boot's built in set of production ready features exposing an application's health metrics and diagnostics through HTTP endpoints.*

![A running Spring Boot application exposing health metrics and diagnostics through Actuator endpoints](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094442867-947788647.png)

---

## 1. What is Actuator?

Actuator is a Spring Boot module adding a collection of production ready operational features to an application with almost no code changes.

It exposes information like application health metrics and configuration through a set of well known HTTP endpoints.

The same information can also be exposed through JMX for tools that prefer that integration style.

This topic introduces the overall concept before the following topics in this module dive into each specific endpoint individually.

> 💡 **Definition**
> 
> Actuator is Spring Boot's module exposing production ready operational features like health metrics and diagnostics through HTTP endpoints or JMX.

---

## 2. Why Actuator Matters

Running an application in production without any visibility into its internal health is a genuine operational risk.

Actuator gives an operations team that visibility automatically without requiring custom monitoring code to be written by hand.

### What Actuator Provides

- Ready made health and diagnostic endpoints with almost no setup required
- A standard interface load balancers and orchestrators can poll automatically
- Deep visibility into an application's internal state without custom tooling
- A foundation the rest of this module's topics build on individually

---

## 3. Analogy: A Dashboard Exposing Engine Diagnostics Without Popping The Hood

Think of Actuator like a car's dashboard exposing engine diagnostics directly to the driver without ever needing to pop the hood and inspect the engine manually.

> 💡 **Analogy**
> 
> A driver never needs to pop the hood just to check the engine temperature or fuel level. The dashboard surfaces exactly that information automatically. Actuator plays that same dashboard role for a running application surfacing its internal state without requiring anyone to dig through code or logs manually.

![A car dashboard showing engine diagnostics to the driver without needing to pop the hood](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094443405-232262510.png)

---

## 4. Core Concepts

A few foundational ideas describe what Actuator is.

### 4.1 Production Ready Features

Actuator specifically targets operational concerns that matter once an application runs in a real production environment.

### 4.2 HTTP Endpoint Exposure

Most Actuator endpoints are exposed as simple HTTP endpoints under a shared base path making them easy to poll from any monitoring tool.

### 4.3 JMX Exposure

The same operational data can also be exposed through JMX for tools built around that older Java management standard.

![Actuator core features including production ready monitoring HTTP endpoint exposure and JMX exposure](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094443955-843494549.png)

---

## 5. How It Works

Adding the Actuator starter automatically wires up a set of endpoints with no manual configuration required.

1. The Actuator starter dependency is added to the project
2. Spring Boot automatically configures a set of built in endpoints
3. Those endpoints are exposed under a shared base path such as actuator
4. An operator or monitoring tool requests a specific endpoint
5. Actuator returns the relevant operational data for that endpoint

![The Actuator starter automatically configuring endpoints under a base path that an operator can request operational data from](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094444540-298933819.png)

---

## 6. Architecture & Components

Actuator's architecture supports the many specific endpoints covered individually in the rest of this module.

- The Actuator starter dependency bringing in the core infrastructure
- Individual endpoint implementations for health metrics and more
- A configurable base path grouping every endpoint together
- Exposure configuration controlling which endpoints are reachable

| Aspect | Actuator Behavior |
|---|---|
| Default base path | /actuator |
| Exposure mechanism | HTTP endpoints or JMX |
| Setup required | Adding one starter dependency |

---

## 7. Setup & Configuration

Adding the Actuator starter is the only step needed to begin exposing operational endpoints.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

This single dependency automatically enables a small set of safe default endpoints for the application.

---

## 8. Basic Implementation

Once added the health endpoint is reachable immediately with no further code changes.

**bash**

```bash
curl http://localhost:8080/actuator/health
```

This single command already reports whether the application considers itself healthy without any custom endpoint ever being written.

---

## 9. Advanced Concepts

Choosing exposure style and customizing the base path both matter once Actuator is adopted seriously.

### 9.1 HTTP Versus JMX Exposure

HTTP exposure suits modern monitoring tools and container orchestrators while JMX exposure suits older enterprise tooling built around that standard.

### 9.2 Customizing The Base Path

**yaml**

```yaml
management: endpoints: web: base-path: /manage
```

Changing the base path moves every Actuator endpoint under a custom prefix instead of the default actuator path.

![Actuator data exposed over both HTTP and JMX serving different operational audiences](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094445071-826205288.png)

---

## 10. Practical / Real-World Usage

A load balancer polling the health endpoint shows Actuator solving a genuine operational need.

- A load balancer regularly polls each instance's actuator health endpoint
- A healthy response keeps that instance in the active rotation
- An unhealthy response removes that instance from rotation automatically
- No custom health check code needed to be written for this to work

![A load balancer polling the actuator health endpoint to decide whether to keep an instance in rotation](../images/spring-boot-microservices-a-to-z-what-is-actuator/1788094445625-798454800.png)

---

## 11. Error Handling & Troubleshooting

Most Actuator problems come from an endpoint that is not exposed by default.

| Problem | Likely Cause | Fix |
|---|---|---|
| An Actuator endpoint returns 404 | That specific endpoint was never exposed which is covered fully in the endpoint exposure topic | Explicitly expose the needed endpoint in configuration |
| Endpoints return unexpectedly limited detail | Default exposure settings intentionally limit sensitive information | Adjust exposure settings deliberately once the security implications are understood |
| A custom base path change has no effect | The application was never restarted after the configuration change | Restart the application to pick up the new base path |
| Actuator endpoints appear publicly accessible without authentication | Security configuration for Actuator was never applied | Secure Actuator endpoints as covered in the Actuator security topic later in this module |

> **Note**
> 
> Adding the Actuator starter alone does not secure its endpoints. Security configuration is covered separately later in this module and should never be skipped in production.

---

## 12. Testing Performance & Security

### Testing

Test that critical Actuator endpoints like health respond correctly under both healthy and degraded application states.

### Performance

Actuator endpoints are designed to be lightweight and add negligible overhead to a running application.

### Security

Never expose sensitive Actuator endpoints publicly without proper authentication as covered in the dedicated Actuator security topic later in this module.

---

## 13. Best Practices

- Add the Actuator starter to every production application by default
- Secure sensitive endpoints deliberately rather than leaving them openly exposed
- Use the health endpoint to integrate with load balancers and orchestrators
- Customize the base path when a specific naming convention is needed
- Review exactly which endpoints are exposed before deploying to production

### Key Takeaway

1. Actuator exposes production ready operational features with minimal setup
2. Endpoints are reachable through HTTP by default or optionally through JMX
3. Adding one starter dependency is enough to enable a safe set of defaults
4. Security and exposure configuration deserve deliberate attention before production use

