# Testcontainers

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-testcontainers

*Testcontainers starts real throwaway Docker containers for a test and tears them down automatically when the test finishes.*

![A container declared and started for real leading to the test running against it and the container being removed](../images/spring-boot-microservices-a-to-z-testcontainers/1788695315005-777253726.png)

---

## 1. What is Testcontainers?

Instead of faking a dependency with an in memory substitute a test can run against the real thing inside a container.

This addresses a gap left by the in memory database style integration testing covered earlier in this module.

A test class can start a real database a real message broker or a real cache and point the application straight at it.

Because the container is thrown away afterward every test run starts from a clean guaranteed state.

> 💡 **Definition**
> 
> Testcontainers is a Java library that starts and manages real Docker containers for a test and removes them automatically once the test finishes.

---

## 2. Why Testcontainers Matters

An in memory database can behave differently from the real production database in subtle ways.

Testcontainers closes that gap by letting a test run against the exact same technology used in production.

### What Testcontainers Provides

- Real infrastructure such as a database broker or cache for a test
- Automatic container lifecycle management including cleanup
- Reusable prebuilt modules for popular technologies
- A consistent environment across every developer machine and every build server

---

## 3. Analogy: A Pop Up Test Kitchen

Think of Testcontainers like renting a fully equipped pop up kitchen for one afternoon instead of practicing recipes with plastic toy appliances.

> 💡 **Analogy**
> 
> A chef testing a new recipe on plastic toy appliances learns very little about how the real dish will actually turn out. Renting a real pop up kitchen for one afternoon with real ovens and real ingredients gives a far more honest result. Once the afternoon ends the kitchen is cleared out completely leaving no trace behind. Testcontainers gives a test that exact same real but temporary kitchen. It spins up a real piece of infrastructure for the test and clears it away the moment the test finishes.

![A kitchen rented and used for real cooking leading to the afternoon ending and the kitchen being cleared out](../images/spring-boot-microservices-a-to-z-testcontainers/1788695315728-579017161.png)

---

## 4. Core Concepts

### 4.1 The @Testcontainers Extension

The @Testcontainers JUnit 5 extension manages the lifecycle of every container field declared in a test class file.

### 4.2 The @Container Annotation

Fields annotated with @Container are started before tests run and stopped afterward automatically by the extension.

### 4.3 Container Modules

Testcontainers ships dedicated modules for common technologies including PostgreSQL Kafka and Redis each covered as its own topic later in this module.

### 4.4 Dynamic Property Registration

@DynamicPropertySource lets a test read the container's actual mapped port and host and feed it into the Spring context at startup.

---

## 5. How It Works

A typical Testcontainers powered test class follows a consistent lifecycle.

1. A container field is declared and annotated with @Container
2. The @Testcontainers extension starts that container before any test method runs
3. A @DynamicPropertySource method reads the container's real connection details
4. Spring Boot builds its application context using those real connection details
5. Tests run against the genuinely running containerized dependency
6. The extension stops and removes the container once the test class finishes

---

## 6. Architecture & Components

- The Testcontainers library itself managing container lifecycle
- A local Docker engine that actually runs the containers
- JUnit 5 through the @Testcontainers extension coordinating start and stop timing
- Spring Boot's dynamic property support wiring container details into the context

| Aspect | In Memory Substitute | Testcontainers |
|---|---|---|
| Matches production technology | Not always | Yes since the real image runs |
| Setup effort | Very low | Requires a local Docker engine |
| Confidence level | Lower | Higher |

---

## 7. Setup & Configuration

A project needs the Testcontainers JUnit 5 integration dependency alongside any specific module it plans to use.

**xml**

```xml
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>junit-jupiter</artifactId>
    <scope>test</scope>
</dependency>
```

Additional dependencies such as the PostgreSQL Kafka or Redis modules are added on top of this shared base dependency.

---

## 8. Basic Implementation

A minimal example starts a generic container and confirms it is reachable during a test.

**java**

```java
@Testcontainers
class GenericContainerExampleTest {

    @Container
    static GenericContainer<?> redisContainer =
        new GenericContainer<>("redis:7").withExposedPorts(6379);

    @Test
    void containerStartsAndExposesPort() {
        assertTrue(redisContainer.isRunning());
        assertNotNull(redisContainer.getMappedPort(6379));
    }
}
```

The static field is shared across every test method in the class so the container starts exactly once for the entire test class execution.

---

## 9. Advanced Concepts

### 9.1 Singleton Container Pattern

Starting a fresh container for every single test class can slow a large suite down considerably. A shared static container across multiple test classes avoids repeated startup cost.

### 9.2 Container Reuse

Testcontainers supports an experimental reuse mode that keeps a container running between local test runs for faster iteration during development.

---

## 10. Practical / Real-World Usage

A team migrating away from an in memory database wants its integration suite to reflect the real production database engine.

1. A PostgreSQL Testcontainers module replaces the previous in memory database in test configuration
2. Dynamic property registration points the application at the container's real connection details
3. The existing integration test suite runs unchanged against the real database engine
4. A subtle SQL dialect bug the in memory database had hidden is finally caught

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Test fails to start with a Docker connection error | The local Docker engine is not running | Start Docker before running the affected test suite |
| Every test class starts its own slow container | Containers are not shared across test classes | Apply the singleton container pattern for shared reuse |
| Application cannot connect to the container | Dynamic properties were never registered with the Spring context | Add a @DynamicPropertySource method exposing the real container details |

> **Note**
> 
> Testcontainers needs a working Docker environment on every machine that runs the test suite including the build server.

---

## 12. Testing Performance & Security

### Testing

Use Testcontainers for integration level tests rather than fast unit tests since starting a container always adds real overhead.

### Performance

Share containers across test classes wherever configuration allows to keep the overall suite reasonably fast.

### Security

Pin container image versions explicitly rather than trusting a floating latest tag for a test dependency.

---

## 13. Best Practices

- Reserve Testcontainers for integration tests rather than fast unit tests
- Share a single container across compatible test classes when possible
- Pin exact image versions for reproducible test runs
- Register container connection details dynamically rather than hardcoding ports
- Confirm Docker is available wherever the suite actually runs

### Key Takeaway

1. Testcontainers runs real throwaway infrastructure for a test using real Docker images
2. The @Testcontainers extension and @Container annotation manage the full container lifecycle
3. Dynamic property registration wires the real container details into the Spring context
4. The next three topics in this module cover the database Kafka and Redis Testcontainers modules specifically

