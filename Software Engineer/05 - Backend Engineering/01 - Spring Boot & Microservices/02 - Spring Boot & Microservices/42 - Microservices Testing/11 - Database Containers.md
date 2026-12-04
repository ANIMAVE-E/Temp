# Database Containers

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-database-containers

*The Testcontainers database modules run a real database engine such as PostgreSQL inside a container specifically for testing.*

![A PostgreSQLContainer declared and started for real leading to migrations being applied and repository tests running](../images/spring-boot-microservices-a-to-z-database-containers/1788695316467-6685057.png)

---

## 1. What is Database Containers?

This builds directly on the general Testcontainers topic covered earlier in this module by applying it to the most common dependency of all.

Instead of an in memory database standing in for the real thing a test runs against the exact same database engine used in production.

This catches SQL dialect differences and constraint behavior that an in memory substitute often hides.

Modules exist for PostgreSQL MySQL and several other popular database engines.

> 💡 **Definition**
> 
> A database container in Testcontainers is a real database engine such as PostgreSQL started inside a Docker container purely for the duration of a test.

---

## 2. Why Database Containers Matters

An in memory database rarely enforces every constraint and every SQL dialect quirk the same way a real production database does.

A schema migration or a native query that works against an in memory substitute can still fail once it hits the real engine.

### What Database Containers Provide

- A real database engine matching production exactly
- Genuine enforcement of constraints indexes and SQL dialect behavior
- A clean database instance for every test run
- Confidence that a schema migration truly works against the real engine

---

## 3. Analogy: A Rented Warehouse for a One Day Inventory Count

Think of a database container like renting a real warehouse for exactly one day to test an inventory process rather than practicing with a cardboard model.

> 💡 **Analogy**
> 
> A cardboard model warehouse can show roughly where the shelves would go but it cannot reveal whether a forklift actually fits down a real aisle. Renting the real warehouse space for a single day reveals every real constraint immediately. Once the day ends the warehouse is handed back completely empty. A database container gives a test that exact same real space. It runs the genuine database engine for the length of the test and clears away completely afterward.

![A warehouse rented for a real inventory count leading to the day ending and the warehouse being returned empty](../images/spring-boot-microservices-a-to-z-database-containers/1788695317206-773382940.png)

---

## 4. Core Concepts

### 4.1 The PostgreSQLContainer Module

Testcontainers offers a dedicated PostgreSQLContainer class preconfigured with sensible defaults for username password and database name.

### 4.2 JDBC URL Based Containers

Testcontainers also supports a JDBC URL prefix approach that starts a matching container automatically the moment a JDBC connection is requested.

### 4.3 Schema Migration Tools

Flyway or Liquibase migrations can run against the real container exactly as they would run in production giving genuine migration confidence.

### 4.4 Data Seeding

A test can seed known rows into the containerized database either through migration scripts or directly through the repository layer before assertions run.

---

## 5. How It Works

A database container test follows the same overall lifecycle as any Testcontainers based test.

1. A PostgreSQLContainer field is declared and annotated with @Container
2. The container starts a real PostgreSQL instance before any test runs
3. @DynamicPropertySource feeds the container's real JDBC URL username and password into the Spring context
4. Any configured migration tool applies the real schema to the fresh container
5. Repository and service tests run against that real database
6. The container is removed once the test class finishes

---

## 6. Architecture & Components

- The specific database module such as PostgreSQLContainer
- Flyway or Liquibase applying schema migrations to the container
- Spring Data JPA repositories under test against the real schema
- Dynamic property registration wiring the container into the context

| Aspect | In Memory Database | Testcontainers Database |
|---|---|---|
| SQL dialect accuracy | Approximate | Exact match to production |
| Constraint enforcement | Partial | Full |
| Startup time | Very fast | Slightly slower due to container startup |

---

## 7. Setup & Configuration

The PostgreSQL module dependency is added alongside the shared Testcontainers JUnit 5 dependency.

**xml**

```xml
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>postgresql</artifactId>
    <scope>test</scope>
</dependency>
```

This module brings in the PostgreSQLContainer class used directly inside a test class definition.

---

## 8. Basic Implementation

A repository test runs against a real PostgreSQL container instead of an in memory substitute.

**java**

```java
@Testcontainers
@SpringBootTest
class OrderRepositoryContainerTest {

    @Container
    static PostgreSQLContainer<?> postgres =
        new PostgreSQLContainer<>("postgres:16");

    @DynamicPropertySource
    static void registerProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }

    @Autowired
    OrderRepository orderRepository;

    @Test
    void savesAndLoadsOrderFromRealDatabase() {
        Order saved = orderRepository.save(new Order("NEW"));

        Optional<Order> found = orderRepository.findById(saved.getId());

        assertTrue(found.isPresent());
    }
}
```

@DynamicPropertySource pulls the container's actual JDBC details at runtime so the application never needs a hardcoded connection string.

---

## 9. Advanced Concepts

### 9.1 Sharing a Container Across Test Classes

A static container declared in a shared base class lets several test classes reuse the exact same running database instance for faster overall suite execution.

### 9.2 Testing Migrations Directly

Running Flyway migrations against a fresh container on every build catches a broken migration script long before it ever reaches a real environment.

---

## 10. Practical / Real-World Usage

A team adds a new unique constraint to a column and wants confidence it behaves correctly under real enforcement.

1. A migration script adds the new unique constraint to the real schema
2. A container based test attempts to insert two conflicting rows
3. The real database engine rejects the second insert exactly as production would
4. The team confirms the application handles that rejection gracefully

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Container fails to start | An unsupported or misspelled image tag was requested | Confirm the exact image name and tag are correct and available |
| Migration fails against the container but passes locally | The local database version differs from the container's engine version | Match the container version to the real production database version |
| Tests are slower than expected | A brand new container starts for every single test class | Share one container across compatible test classes |

> **Note**
> 
> Always match the container's database version to the real production version rather than assuming any version behaves identically.

---

## 12. Testing Performance & Security

### Testing

Run schema migrations against the container as part of the test itself rather than assuming they already succeeded elsewhere.

### Performance

Reuse a single container across a test class or even across multiple classes to avoid repeated slow startups.

### Security

Use throwaway credentials generated for the container rather than reusing any real production database password.

---

## 13. Best Practices

- Match the container image version to the real production database version
- Run real schema migrations against the container during the test
- Share containers across compatible test classes for speed
- Use dynamic property registration instead of hardcoded connection details
- Clean up seeded data between tests to keep results predictable

### Key Takeaway

1. Database containers run the real database engine for a test instead of an in memory substitute
2. PostgreSQLContainer and similar modules preconfigure sensible defaults out of the box
3. Dynamic property registration connects the real container to the Spring context automatically
4. The next two topics in this module apply this same container pattern to Kafka and Redis

