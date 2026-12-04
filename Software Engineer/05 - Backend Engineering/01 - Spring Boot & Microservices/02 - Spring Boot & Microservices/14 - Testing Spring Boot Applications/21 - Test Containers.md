# Test Containers

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-test-containers

*Test Containers runs a genuine real database or other dependency inside a Docker container specifically for a test giving far higher fidelity than an in memory substitute.*

![A test class running a real database inside a Docker container for genuine production like fidelity](../images/spring-boot-microservices-a-to-z-test-containers/1788093943204-849643008.png)

---

## 1. What is Test Containers?

Test Containers is a library that starts genuine Docker containers running real dependencies like a database specifically for a test's lifetime.

This solves exactly the fidelity gap the earlier repository and DataJpaTest topics already flagged about in memory databases like H2.

A container's connection details are dynamically assigned and wired into the Spring context through DynamicPropertySource.

This gives a test the exact same database engine and version production runs rather than an approximate substitute.

> 💡 **Definition**
> 
> Test Containers is a library that runs a genuine real dependency such as a database inside a Docker container specifically for a test with connection details wired dynamically into Spring.

---

## 2. Why Test Containers Matters

An in memory database can behave subtly differently from a real production database especially around vendor specific SQL features.

Test Containers eliminates that gap entirely by testing against the exact real engine rather than an approximation.

### What Test Containers Provides

- Genuine fidelity by running the exact same database engine as production
- Confidence for vendor specific SQL features an in memory database cannot replicate
- Automatic container lifecycle management tied to the test's own lifecycle
- Support for many kinds of dependencies beyond just databases

---

## 3. Analogy: Renting The Actual Real Venue For One Rehearsal Night

Think of Test Containers like renting the actual real performance venue for one rehearsal night instead of practicing in a room that merely resembles it.

> 💡 **Analogy**
> 
> A practice room can approximate a venue's size but never truly replicates its real acoustics. Renting the actual venue for one night gives a rehearsal accurate conditions even if it costs more time and effort to arrange. Test Containers gives a database test that same genuine accuracy by running the real engine itself.

![The actual real venue rented for one rehearsal night providing genuine real acoustics instead of an approximating practice room](../images/spring-boot-microservices-a-to-z-test-containers/1788093943758-624537331.png)

---

## 4. Core Concepts

A few pieces cover almost everything needed to use Test Containers effectively.

### 4.1 The Testcontainers JUnit 5 Extension

This extension manages the full lifecycle of any declared container automatically starting and stopping it around the test.

### 4.2 A Container Annotated Field

A static field annotated as a container declares which real dependency image should run for the test.

### 4.3 DynamicPropertySource

This mechanism wires the container's dynamically assigned host and port into Spring's configuration since these values are not known until the container starts.

![Test Containers pieces including the JUnit 5 extension a container annotated field and DynamicPropertySource for connection details](../images/spring-boot-microservices-a-to-z-test-containers/1788093944325-904694394.png)

---

## 5. How It Works

A container starts before the test context loads and its connection details flow directly into Spring.

1. A test class declares a real database container to be managed automatically
2. The Testcontainers extension starts that container before the test runs
3. The container is assigned a dynamic host and port at startup
4. DynamicPropertySource wires those exact connection details into the Spring context
5. The test then runs real queries against a genuine database engine

![A container starting being assigned dynamic connection details wired into Spring before real queries run against it](../images/spring-boot-microservices-a-to-z-test-containers/1788093944891-243195328.png)

---

## 6. Architecture & Components

Test Containers integrates directly with the repository and DataJpaTest testing patterns earlier in this module.

- A specific container image matching the real production database
- The Testcontainers JUnit 5 extension managing the container lifecycle
- DynamicPropertySource bridging the container's dynamic details into Spring
- AutoConfigureTestDatabase Replace NONE preventing the default embedded database from interfering

| Aspect | In Memory Database | Test Containers |
|---|---|---|
| Fidelity | Approximate | Genuine real engine |
| Speed | Very fast | Slower due to container startup |
| Vendor specific SQL | May behave differently | Behaves exactly like production |

---

## 7. Setup & Configuration

A Test Containers dependency needs to be added alongside the standard test starter earlier.

**xml**

```xml
<dependency> <groupId>org.testcontainers</groupId> <artifactId>postgresql</artifactId> <scope>test</scope>
</dependency>
```

This specific module provides the container support for running a real Postgres instance during testing.

---

## 8. Basic Implementation

A basic test class declares and wires a real Postgres container.

**java**

```java
@Testcontainers
@SpringBootTest
class OrderRepositoryContainerTest { @Container static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16"); @DynamicPropertySource static void registerProperties(DynamicPropertyRegistry registry) { registry.add("spring.datasource.url", postgres::getJdbcUrl); registry.add("spring.datasource.username", postgres::getUsername); registry.add("spring.datasource.password", postgres::getPassword); }
}
```

DynamicPropertySource here supplies the exact connection details the running Postgres container was assigned.

---

## 9. Advanced Concepts

Container reuse and combining with DataJpaTest are two common ways to make Test Containers practical at scale.

### 9.1 Container Reuse For Speed

Starting a fresh container for every test class adds real overhead. Enabling container reuse lets several test classes share one running container reducing that cost significantly.

### 9.2 Combining With DataJpaTest

Pairing DataJpaTest with AutoConfigureTestDatabase Replace NONE as covered in the earlier DataJpaTest topic lets a repository test use a real Test Containers database instead of the default embedded one.

![A fresh container per test class optimized through container reuse into one shared running container across tests](../images/spring-boot-microservices-a-to-z-test-containers/1788093945457-927307153.png)

---

## 10. Practical / Real-World Usage

Verifying a vendor specific SQL feature shows exactly why Test Containers earns its higher cost.

- A real Postgres container runs specifically for this repository test
- DataJpaTest is combined with Replace NONE to use that real container instead of an embedded database
- A query relying on a Postgres specific feature is tested directly
- The result is accurate rather than an approximation an in memory database might get subtly wrong

![A real Postgres container combined with DataJpaTest Replace NONE testing a vendor specific SQL feature accurately](../images/spring-boot-microservices-a-to-z-test-containers/1788093946024-261009880.png)

---

## 11. Error Handling & Troubleshooting

Most Test Containers problems come from a missing Docker environment or slow container startup.

| Problem | Likely Cause | Fix |
|---|---|---|
| Tests fail immediately with a Docker connection error | Docker is not running or not accessible in this environment | Ensure Docker is installed and running wherever these tests execute |
| Tests run noticeably slower across the suite | A fresh container starts for every single test class | Enable container reuse to share one running container across compatible tests |
| Connection details never resolve correctly | DynamicPropertySource was never configured to supply the container's actual values | Register the container's dynamic connection details explicitly |
| CI pipeline fails despite passing locally | The CI environment lacks Docker support or sufficient resources | Confirm the CI environment provides Docker support for Test Containers |

> **Note**
> 
> Test Containers requires a working Docker environment. Confirm Docker is available both locally and in CI before relying on this approach broadly.

---

## 12. Testing Performance & Security

### Testing

Reserve Test Containers specifically for scenarios where genuine database fidelity meaningfully matters rather than using it for every single repository test.

### Performance

Container startup adds real overhead so enable container reuse and use in memory databases for tests that do not need this level of fidelity.

### Security

A locally running test container is isolated and disposable making it a safe environment for testing queries involving realistic sensitive looking data.

---

## 13. Best Practices

- Reserve Test Containers for scenarios where genuine database fidelity meaningfully matters
- Enable container reuse to reduce repeated startup overhead across a suite
- Confirm Docker availability in every environment tests run in
- Combine with DataJpaTest and Replace NONE when repository tests need this fidelity
- Use in memory databases for the majority of simpler repository tests

### Key Takeaway

1. Test Containers runs a genuine real dependency inside Docker specifically for testing
2. DynamicPropertySource wires the container's dynamic connection details into Spring
3. This gives far higher fidelity than an in memory database at the cost of speed
4. Container reuse and selective adoption keep this approach practical at scale

