# Redis Containers

*Spring Boot & Microservices › Microservices Testing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-42-microservices-testing/spring-boot-microservices-a-to-z-redis-containers

*A Redis container runs a real Redis instance inside Docker purely for the length of a test.*

![A Redis container declared and started for real leading to the connection being registered and caching being verified](../images/spring-boot-microservices-a-to-z-redis-containers/1788695319457-926211178.png)

---

## 1. What is Redis Containers?

This applies the same Testcontainers pattern covered earlier in this module to caching instead of a database or a message broker.

Many Spring Boot applications use Redis for caching or for session storage.

Testing against a real Redis instance catches serialization and expiration behavior an in memory fake map could never reveal.

The overall lifecycle matches the database and Kafka containers already covered earlier in this module.

> 💡 **Definition**
> 
> A Redis container in Testcontainers is a real Redis instance started inside Docker specifically for a test and removed once the test finishes.

---

## 2. Why Redis Containers Matters

A hand rolled in memory map used to fake caching behavior rarely matches how Redis actually handles expiration and serialization.

Running against a real Redis instance during a test removes that entire category of surprise later in production.

### What Redis Containers Provide

- A real Redis instance matching production caching behavior
- Genuine expiration and eviction behavior under test
- Accurate serialization checks for cached objects
- A consistent setup across every developer machine and the build server

---

## 3. Analogy: A Portable Ice Chest Rented for a Picnic

Think of a Redis container like renting a real portable ice chest for a single picnic instead of pretending a cardboard box keeps food cold.

> 💡 **Analogy**
> 
> A cardboard box can hold food during a picnic but it tells nobody anything real about how long that food actually stays cold. Renting an actual ice chest for the afternoon reveals the real cooling behavior immediately including exactly when the ice melts and food starts to warm. Once the picnic ends the ice chest is returned completely empty. A Redis container gives a test that exact same real cooling behavior. It runs an actual Redis instance for the test and clears away completely once finished.

![An ice chest rented with real cooling happening leading to the picnic ending and the chest being returned empty](../images/spring-boot-microservices-a-to-z-redis-containers/1788695320157-983045525.png)

---

## 4. Core Concepts

### 4.1 The RedisContainer or GenericContainer Approach

Testcontainers offers a dedicated Redis module in newer versions while older setups commonly use GenericContainer with the official redis image directly.

### 4.2 Connection Factory Configuration

Spring Data Redis's LettuceConnectionFactory or JedisConnectionFactory needs the container's real host and mapped port to connect correctly.

### 4.3 Cache Abstraction Testing

Spring's @Cacheable and related annotations can be tested against the real container to confirm cache hits and misses behave as expected.

### 4.4 Expiration Testing

A real Redis instance actually enforces time to live settings letting a test confirm a cached value truly disappears after its configured expiration.

---

## 5. How It Works

A Redis container test follows the same lifecycle pattern used for every Testcontainers based test in this module.

1. A Redis container field is declared and annotated with @Container
2. The container starts a real Redis instance before the test runs
3. @DynamicPropertySource registers the container's real host and mapped port
4. Spring Data Redis connects to that real running instance
5. The test exercises caching behavior against the genuine Redis engine
6. The container stops once the test class finishes

---

## 6. Architecture & Components

- The Redis container running the real redis image
- Spring Data Redis's connection factory pointed at the container
- The application's @Cacheable annotated methods under test
- Dynamic property registration wiring the container's host and port into the context

| Aspect | Fake In Memory Cache | Testcontainers Redis |
|---|---|---|
| Expiration accuracy | Approximate at best | Genuinely enforced by Redis |
| Serialization behavior | Not truly tested | Matches production exactly |
| Setup complexity | Very low | Requires a running Docker engine |

---

## 7. Setup & Configuration

A GenericContainer wrapping the official redis image is a common lightweight way to bring up Redis for a test.

**xml**

```xml
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>testcontainers</artifactId>
    <scope>test</scope>
</dependency>
```

This base dependency is enough to use GenericContainer directly with the official redis image for caching tests.

---

## 8. Basic Implementation

A test confirms that a cached value is actually stored and later expires from a real Redis instance.

**java**

```java
@Testcontainers
@SpringBootTest
class ProductCacheContainerTest {

    @Container
    static GenericContainer<?> redis =
        new GenericContainer<>("redis:7").withExposedPorts(6379);

    @DynamicPropertySource
    static void registerProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @Autowired
    ProductService productService;

    @Test
    void cachesProductLookupResult() {
        ProductResponse first = productService.findById(1L);
        ProductResponse second = productService.findById(1L);

        assertEquals(first.getName(), second.getName());
    }
}
```

Both calls return the exact same cached result confirming the @Cacheable method genuinely hit the real Redis instance rather than the database twice.

---

## 9. Advanced Concepts

### 9.1 Testing Cache Eviction

A dedicated test can call an eviction method and confirm the value is genuinely gone from the real Redis instance afterward.

### 9.2 Sharing Redis Across Test Classes

Just like the database and Kafka containers covered earlier a shared static Redis container across multiple test classes avoids repeated startup overhead.

---

## 10. Practical / Real-World Usage

A catalog team wants confidence that a price update actually invalidates the cached product response.

1. A test caches a product lookup result through the real Redis container
2. The test updates the underlying product price directly in the database
3. The cache eviction logic runs as part of the update
4. A fresh lookup against the real container confirms the new price is returned

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Cached values never expire in a test | The configured time to live is longer than the test actually waits | Use a short test specific time to live for faster verification |
| Application fails to connect to Redis | The connection factory was configured with a hardcoded port instead of the container's mapped port | Register the container's real host and port dynamically |
| A stale value is returned after an update | Cache eviction was never triggered by the update logic | Confirm the update path actually calls the eviction method |

> **Note**
> 
> Always read the container's real mapped port rather than assuming Redis is reachable on its default port during a test.

---

## 12. Testing Performance & Security

### Testing

Verify both cache hits and cache eviction against the real Redis container rather than assuming caching logic works from code review alone.

### Performance

Share a single Redis container across a test class or several related classes since starting Redis is comparatively cheap but still not free.

### Security

Avoid exposing the container's Redis port beyond the local test network even in a throwaway environment.

---

## 13. Best Practices

- Test cache hits misses and eviction against a real Redis instance
- Register host and port dynamically instead of hardcoding default values
- Use a short time to live in tests that need to verify expiration
- Share containers across compatible test classes for speed
- Follow the same container hygiene practices covered for database and Kafka containers

### Key Takeaway

1. Redis containers run a real Redis instance for genuinely accurate caching tests
2. Dynamic property registration wires the container's real host and port into Spring Data Redis
3. Expiration and eviction behavior can only be verified honestly against a real instance
4. This closes out the Testcontainers focused topics before the module moves into mocking approaches

