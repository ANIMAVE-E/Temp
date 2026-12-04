# Redis in Microservices

*Spring Boot & Microservices › Spring Boot + Redis*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-38-spring-boot-redis/spring-boot-microservices-a-to-z-redis-in-microservices

*Redis in Microservices means one shared Redis deployment serving caching sessions locking and messaging needs across many independent services at once.*

![Four separate microservices all connecting to one shared Redis deployment for their own distinct purposes](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507259409-275075405.png)

---

## 1. What is Redis in Microservices?

A microservices architecture typically runs many small independent services that each need fast shared state.

Redis commonly serves as shared infrastructure that every service can lean on instead of each one managing its own equivalent.

The same Redis deployment can simultaneously back caching sessions locks and pub sub messaging for completely different services.

> 💡 **Definition**
> 
> Redis in Microservices refers to Redis acting as shared infrastructure across a whole system of independent services rather than belonging to just one. A single Redis deployment or cluster can back caching for one service session storage for another and distributed locking for a third. Clear key namespacing keeps every service's data separate even while sharing the same underlying store.

---

## 2. Why Redis in Microservices Matters

Every service reinventing its own caching locking and messaging layer wastes effort and produces inconsistent behavior across a system.

A shared Redis deployment gives every service the same proven building blocks without duplicating that work.

### What Redis in Microservices Enables

- One proven caching and locking layer reused across every service instead of rebuilt per service
- Stateless application instances that can scale horizontally since shared state lives in Redis
- Cross service coordination such as a distributed lock spanning multiple services
- A consistent operational story since one Redis deployment is monitored rather than many scattered ones

---

## 3. Analogy: The Shared Utility Room

An apartment building's shared utility room provides power water and laundry to every unit instead of each apartment building its own.

> 💡 **Analogy**
> 
> An apartment building has one shared utility room providing power water and laundry facilities to every unit in the building. No individual apartment needs its own private well or generator because the shared infrastructure already covers that need reliably. Redis plays that same role across a microservices system. Every service draws on the same shared Redis deployment instead of building its own private equivalent.

![Three apartments all drawing on one shared utility room providing power water and laundry instead of each building their own](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507260496-553960656.png)

---

## 4. Core Concepts

Sharing infrastructure safely across many services rests on two complementary practices.

### 4.1 Redis As Shared Infrastructure

One Redis deployment backs caching sessions locking and messaging for every connected service rather than each service running its own instance.

### 4.2 Failure Isolation And Key Namespacing

Prefixing every key with a service specific namespace keeps one service's data from colliding with or being confused for another's.

![Redis serving as shared infrastructure while key namespacing keeps every service's data isolated from every other service](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507261179-750759965.png)

---

## 5. How It Works

Every service connects to the same Redis deployment but stays scoped to its own slice of the keyspace.

1. A microservice connects to the shared Redis deployment using its own connection factory
2. That service prefixes every key it creates with a name unique to itself
3. The service reads and writes only within its own key namespace
4. No collision occurs with another service even though both share the same underlying Redis instance

![A microservice connecting to shared Redis and operating only within its own key prefix with no collision against other services](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507261977-475830222.png)

---

## 6. Architecture & Components

Every Redis capability covered across this module maps onto a specific microservices need.

- RedisTemplate and StringRedisTemplate providing the shared low level access layer
- Redis Cache backing declarative caching for read heavy service methods
- Distributed Lock coordinating exclusive access to a critical section across service instances
- Pub/Sub and Streams carrying lightweight signals or durable events between services

| Feature | Typical Microservice Use |
|---|---|
| String / Hash | Session data and cached records |
| Sorted Set | Leaderboards and priority queues |
| Distributed Lock | Exactly once scheduled jobs across replicas |
| Pub/Sub / Streams | Cross service notifications and event logs |

---

## 7. Setup & Configuration

Each service typically configures its own key prefix on top of a shared connection to the same Redis deployment.

**java**

```java
@Configuration
public class RedisConfig {

    @Value("${spring.application.name}")
    private String serviceName;

    public String prefixedKey(String key) {
        return serviceName + ":" + key;
    }
}
```

prefixedKey ensures every key this service writes carries a namespace unique to it before touching the shared Redis deployment.

---

## 8. Basic Implementation

A catalog service and an auth service can safely share one Redis deployment through separate namespaces.

**java**

```java
@Service
public class CatalogCacheService {

    private final StringRedisTemplate redisTemplate;

    public CatalogCacheService(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    public void cacheProduct(String productId, String json) {
        redisTemplate.opsForValue().set("catalog:" + productId, json, Duration.ofMinutes(30));
    }
}
```

The catalog prefix keeps this service's keys completely separate from an auth service using its own session prefix on the same Redis.

---

## 9. Advanced Concepts

Production deployments add high availability so shared infrastructure does not become a single point of failure.

### 9.1 Redis Sentinel For Failover

Sentinel monitors the primary node and promotes a replica automatically if the primary becomes unreachable.

### 9.2 Redis Cluster For Horizontal Scale

Redis Cluster shards data across multiple nodes so the shared deployment can grow well beyond what a single node could hold.

![Sentinel promoting a replica after a primary failure and a cluster sharding data across nodes both feeding into reliable horizontal scale](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507262647-983278425.png)

---

## 10. Practical / Real-World Usage

A typical system draws on nearly every Redis capability covered in this module across its different services.

- An auth service storing session data with a session specific key prefix and TTL
- A catalog service caching product data through the Redis Cache abstraction
- An order service using a distributed lock to guard inventory decrements
- A notification service publishing events over Pub/Sub or a durable Stream

![An auth service a catalog service and an order service each using session storage caching and locking through one shared Redis deployment](../images/spring-boot-microservices-a-to-z-redis-in-microservices/1788507263343-30080381.png)

---

## 11. Error Handling & Troubleshooting

Most shared Redis incidents in a microservices system trace back to one service impacting every other service that depends on it.

| Problem | Likely Cause | Fix |
|---|---|---|
| One noisy service slows down every other service | A single heavy workload consumed a disproportionate share of shared Redis capacity | Isolate especially heavy workloads onto a dedicated Redis instance or cluster |
| Two services accidentally read each other's keys | Key prefixes were missing or inconsistent between services | Enforce a strict per service key prefix convention across the whole system |
| Redis becoming unavailable takes down many services at once | Every service depended on the same single shared deployment with no failover | Deploy Sentinel or Cluster so a node failure does not take the whole deployment down |
| Capacity planning becomes difficult | Usage from many unrelated services is mixed together in one deployment | Track memory and command volume per key prefix to attribute usage accurately |

> **Note**
> 
> Sharing one Redis deployment across many services concentrates risk as well as convenience. An outage or capacity problem in that shared deployment can simultaneously affect every service depending on it rather than just one.

---

## 12. Testing Performance & Security

### Testing

Test each service's Redis usage in isolation and confirm its key prefix fully prevents collision with other services.

### Performance

Monitor shared Redis capacity across every consuming service since one workload's growth can silently affect every other service's latency.

### Security

Apply access control at the Redis level so a compromised service cannot read or corrupt data belonging to an unrelated service.

---

## 13. Best Practices

- Enforce a strict per service key namespace convention across every team
- Deploy Sentinel or Cluster in production so shared Redis is not a single point of failure
- Monitor memory and command volume broken down by service rather than only in aggregate
- Isolate an especially heavy workload onto its own Redis deployment when it risks affecting others
- Document which Redis capability each service relies on so operational impact is easy to reason about

### Key Takeaway

1. Redis commonly serves as shared infrastructure backing caching sessions locking and messaging across an entire microservices system
2. Key namespacing keeps every service's data isolated even on one shared deployment
3. Sentinel and Cluster add the high availability a shared dependency needs in production
4. Every Redis data type and pattern covered across this module comes together as the shared toolkit a real microservices system relies on

