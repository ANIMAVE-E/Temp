# Beans Endpoint

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-beans-endpoint

*The beans endpoint lists every bean registered inside the application context along with its type scope and dependencies.*

![The Spring application context inspected by the beans endpoint listing every bean's name type scope and dependencies](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095708347-375214047.png)

---

## 1. What is the Beans Endpoint?

The beans endpoint reveals the complete internal picture of every bean Spring registered in the running application context.

Each entry lists the bean's name its concrete type its scope and exactly which other beans it depends on.

This makes it primarily a development and debugging tool rather than something monitored continuously in production.

It is especially useful for diagnosing dependency injection problems such as a missing or unexpectedly duplicated bean.

> 💡 **Definition**
> 
> The beans endpoint lists every registered bean's name type scope and dependencies giving a complete internal picture of the application context primarily for debugging.

---

## 2. Why the Beans Endpoint Matters

Dependency injection problems can be confusing to diagnose from stack traces alone especially in a large application.

The beans endpoint gives a direct authoritative answer about exactly what Spring registered rather than requiring guesswork.

### What the Beans Endpoint Provides

- A complete authoritative listing of every bean Spring registered
- Visibility into each bean's scope and dependency relationships
- A direct way to confirm whether an expected bean exists
- A powerful tool for diagnosing dependency injection related problems

---

## 3. Analogy: A Full Staff Directory Listing Every Employee's Role And Reporting Line

Think of the beans endpoint like a building's full staff directory listing every employee's role and exactly who they report to.

> 💡 **Analogy**
> 
> A full staff directory lets anyone confirm exactly who works in a building what their role is and who they report to. The beans endpoint gives that exact same complete authoritative picture for every bean living inside a Spring application context.

![A full staff directory listing every employee's role and reporting line](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095708886-450616909.png)

---

## 4. Core Concepts

A few fields together give a complete picture of each individual bean.

### 4.1 Bean Name And Type

Each entry identifies both the bean's registered name and its exact concrete class.

### 4.2 Bean Scope

The listing reveals whether each bean is a singleton prototype or another supported scope.

### 4.3 Bean Dependencies

Each entry lists exactly which other beans this one depends on which is invaluable for tracing a dependency chain.

![Bean detail fields including bean name bean type bean scope and bean dependencies](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095709453-630102717.png)

---

## 5. How It Works

The beans endpoint reads directly from Spring's own live application context.

1. A client requests the beans endpoint
2. Spring inspects the live application context directly
3. Every registered bean is collected into the resulting listing
4. Each bean's actual dependency relationships are recorded alongside it
5. The complete listing is returned to the caller

![The application context inspected with every registered bean and its dependencies collected into a complete listing](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095710036-996494791.png)

---

## 6. Architecture & Components

The beans endpoint relies directly on Spring's own internal bean registry.

- The application context's internal bean definition registry
- Bean metadata including scope and dependency information
- The beans endpoint itself exposing this internal state through HTTP

| Field | Meaning |
|---|---|
| bean | The registered bean name |
| type | The bean's concrete class |
| scope | Singleton prototype or another supported scope |
| dependencies | Other beans this one depends on |

---

## 7. Setup & Configuration

The beans endpoint is available once the Actuator starter is added as covered earlier in this module though it may need explicit exposure.

**bash**

```bash
curl http://localhost:8080/actuator/beans
```

This returns the complete listing of every bean registered in the running application context.

---

## 8. Basic Implementation

Filtering the raw JSON response locally makes searching for one specific bean much easier.

**bash**

```bash
curl -s http://localhost:8080/actuator/beans | jq '.contexts.application.beans.orderService'
```

This isolates just the orderService bean's details including its exact type and dependencies from the much larger full listing.

---

## 9. Advanced Concepts

Diagnosing dependency problems and understanding this endpoint's intended scope both matter for using it well.

### 9.1 Diagnosing A Missing Or Duplicate Bean

Checking whether an expected bean appears in this listing at all is often the fastest way to confirm a component scan or configuration mistake.

### 9.2 A Development Time Tool Not A Production Monitoring Signal

Unlike health or metrics this endpoint is not something typically polled continuously. It is reached for specifically during active debugging.

![An expected missing bean confirmed absent through the beans endpoint leading to the root cause of a configuration issue](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095710601-355562332.png)

---

## 10. Practical / Real-World Usage

Investigating a circular dependency shows the beans endpoint earning its keep during active debugging.

- A developer suspects a circular dependency between two services
- The beans endpoint is queried on the local development machine
- Each suspect bean's dependency list is inspected directly
- The exact circular relationship is confirmed and can now be fixed deliberately

![A developer querying the beans endpoint on a local machine to investigate a suspected circular dependency](../images/spring-boot-microservices-a-to-z-beans-endpoint/1788095711152-157751745.png)

---

## 11. Error Handling & Troubleshooting

Most beans endpoint problems come from it not being exposed or a confusing volume of results.

| Problem | Likely Cause | Fix |
|---|---|---|
| The beans endpoint returns 404 | It was never explicitly exposed since it is not exposed by default alongside health | Explicitly expose the beans endpoint as covered in the endpoint exposure topic |
| The response is overwhelming to read manually | The full listing includes every bean across the entire application | Filter the JSON response with a tool like jq to isolate one specific bean |
| A bean appears missing that should exist | A component scan configuration issue or a missing stereotype annotation | Review component scanning and bean registration for that specific class |
| Two beans of the same type conflict unexpectedly | Both were registered without a qualifier distinguishing them | Add explicit qualifiers or review why both registrations exist |

> **Note**
> 
> The beans endpoint is not exposed by default alongside common endpoints like health. It typically needs to be explicitly enabled for local debugging use.

---

## 12. Testing Performance & Security

### Testing

Use this endpoint during local debugging to confirm expected beans exist and have the correct dependencies wired.

### Performance

Reading already loaded bean metadata is a fast in memory operation adding negligible overhead.

### Security

This endpoint reveals significant internal application architecture and should generally stay disabled or tightly restricted in production.

---

## 13. Best Practices

- Reserve the beans endpoint for active development and debugging rather than continuous production monitoring
- Restrict or disable this endpoint entirely in production environments
- Use a JSON filtering tool to navigate the potentially large response efficiently
- Reach for this endpoint specifically when diagnosing dependency injection problems
- Confirm bean existence here before assuming a deeper configuration bug

### Key Takeaway

1. The beans endpoint lists every registered bean's name type scope and dependencies
2. It reads directly from Spring's live application context
3. It is primarily a development time debugging tool rather than production monitoring
4. It excels specifically at diagnosing missing duplicate or circular dependency problems

