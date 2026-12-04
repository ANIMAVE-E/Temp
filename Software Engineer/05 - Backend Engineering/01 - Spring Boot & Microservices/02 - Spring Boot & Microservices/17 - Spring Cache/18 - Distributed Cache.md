# Distributed Cache

*Spring Boot & Microservices › Spring Cache*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-17-spring-cache/spring-boot-microservices-a-to-z-distributed-cache

*A distributed cache is the general architecture of a cache spanning multiple nodes with Redis being the most common concrete implementation of this broader pattern.*

![Separate local cache per instance replaced by a distributed cache architecture producing one shared logical cache across many nodes](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106995663-219144464.png)

---

## 1. What is a Distributed Cache?

A distributed cache is a cache whose data spans multiple nodes rather than living inside any single application instance.

Redis Cache is the specific concrete product this module used to explore that idea but the underlying architecture pattern applies more broadly.

This distinguishes it from both the basic in memory cache and Caffeine which are inherently confined to one JVM.

A distributed cache can even be shared across entirely different services rather than only multiple instances of the same service.

> 💡 **Definition**
> 
> A distributed cache is a cache architecture spanning multiple nodes providing one shared logical view of cached data across many instances or services.

---

## 2. Why Distributed Caching Matters

A microservices deployment often runs many instances of the same service and sometimes needs cached data shared across entirely different services too.

A distributed cache architecture is what makes that kind of broad sharing possible.

### What Distributed Caching Provides

- A single consistent logical cache spanning many nodes or instances
- Data spread across nodes through partitioning for scale
- Data copied across nodes through replication for availability
- A shared cache reachable by entirely different services not just multiple copies of one service

---

## 3. Analogy: A Nationwide Currency Exchange Network

Think of a distributed cache like a nationwide chain of currency exchange counters all sharing one live central ledger rather than each counter keeping its own separate paper records that could easily disagree.

> 💡 **Analogy**
> 
> Separate paper records at each counter as a risk for Caffeine can easily drift apart from one another. One shared live central ledger keeps every counter working from the exact same numbers. A distributed cache plays that exact same unifying role across many application instances.

![Nationwide currency exchange counters sharing one live central ledger rather than separate paper records per counter](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106996236-905220984.png)

---

## 4. Core Concepts

A few core ideas describe how a distributed cache spreads and protects its data.

### 4.1 Partitioning

Partitioning splits the total cached dataset across multiple nodes so no single node needs to hold everything.

### 4.2 Replication

Replication copies data across multiple nodes so the loss of one node does not mean the loss of that data.

### 4.3 Consistent Hashing

Consistent hashing is the mechanism that decides which specific node owns a given key while minimizing disruption when nodes are added or removed.

![Core distributed cache ideas including partitioning splitting data across nodes replication copying data and consistent hashing deciding which node holds a key](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106996802-279029560.png)

---

## 5. How It Works

Consistent hashing determines exactly which node a given key's request should reach.

1. A specific key is requested by the application
2. Consistent hashing decides which node owns that particular key
3. The request is routed to that specific node
4. The value is returned consistently regardless of which application instance made the request

![A specific key requested with consistent hashing deciding which node owns it routing the request there for a consistent result](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106997386-914844071.png)

---

## 6. Architecture & Components

Redis is only one possible client server style implementation of this broader distributed cache pattern.

- Redis as a client server style distributed cache implementation
- Hazelcast as an alternative peer to peer style distributed caching library
- Partitioning and replication as the underlying scale and availability mechanisms
- Cache serialization covered in the next topic as a requirement for any distributed provider

| Topology | Example |
|---|---|
| Client server | Redis |
| Peer to peer | Hazelcast |

---

## 7. Setup & Configuration

Redis demonstrated exactly how a distributed cache is configured in practice.

**java**

```java
@Bean
public CacheManager cacheManager(RedisConnectionFactory connectionFactory) { return RedisCacheManager.create(connectionFactory);
}
```

This is the exact same configuration in the Redis Cache topic since Redis is simply the concrete distributed cache implementation used throughout this module.

---

## 8. Basic Implementation

The same cache annotations work identically regardless of the distributed topology underneath.

**java**

```java
@Cacheable("products")
public Product findById(Long id) { return productRepository.findById(id).orElseThrow();
}
```

This method reads and writes through whichever distributed cache topology is configured without any awareness of partitioning replication or hashing happening underneath.

---

## 9. Advanced Concepts

Sharing a cache across different services introduces its own design considerations.

### 9.1 Sharing Across Multiple Instances

The most common use for Redis shares a cache across many instances of the exact same service.

### 9.2 Sharing Across Different Services

A distributed cache can also be shared deliberately across entirely different services when they need the same cached data avoiding duplicate work across service boundaries.

![Many instances of the same service sharing a distributed cache compared to entirely different services sharing one across service boundaries](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106997969-204179954.png)

---

## 10. Practical / Real-World Usage

A large scale multi service deployment shows the distributed cache pattern delivering consistency at genuine scale.

- A large scale deployment runs many instances across several different services
- Redis is used as the concrete distributed cache implementation
- Every service shares consistent cached data through that same central store
- No individual instance or service risks holding a silently outdated local copy

![A large scale multi service deployment using Redis as the concrete implementation with every service sharing consistent cached data](../images/spring-boot-microservices-a-to-z-distributed-cache/1788106998535-548089900.png)

---

## 11. Error Handling & Troubleshooting

Most distributed cache related problems come from node failures or partitioning imbalance.

| Problem | Likely Cause | Fix |
|---|---|---|
| Some keys become unavailable after a node failure | No replication was configured for that data | Configure replication as covered in the core concepts section |
| One node handles far more traffic than others | Partitioning is not evenly distributing keys across nodes | Review the partitioning strategy and key distribution |
| Adding a new node causes widespread cache misses | A naive hashing scheme reshuffled far too many existing keys | Use consistent hashing as covered earlier to minimize disruption |
| Different services see inconsistent shared data briefly | Normal short lived propagation delay across a distributed store | Design for eventual consistency as in the consistency topic |

> **Note**
> 
> A distributed cache is an architecture pattern. Redis is simply the most common concrete product implementing it throughout this course.

---

## 12. Testing Performance & Security

### Testing

Verify that data written through one node or instance is readable through another node or instance sharing the same distributed cache.

### Performance

Partitioning lets a distributed cache scale its total capacity well beyond what any single node could hold alone.

### Security

A distributed cache spanning a network needs its own authentication and network access controls covered in the dedicated Redis Integration topic later in this module.

---

## 13. Best Practices

- Recognize Redis as one concrete implementation of this broader pattern
- Configure replication for any data that cannot tolerate a node failure
- Rely on consistent hashing rather than naive hashing to minimize disruption
- Consider sharing a distributed cache across services deliberately when needed
- Secure network access to any distributed cache spanning multiple machines

### Key Takeaway

1. A distributed cache spans multiple nodes rather than living inside one JVM
2. Redis is the concrete implementation this module used to explore it
3. Partitioning replication and consistent hashing are its core underlying mechanisms
4. It can be shared across many instances of one service or across entirely different services

