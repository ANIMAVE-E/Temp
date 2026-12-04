# Eureka

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-eureka

*Eureka is the Netflix origin registry implementing both client-side and server-side discovery patterns while staying available even during network partitions rather than refusing requests.*

![Client and server side discovery covered two general patterns while Eureka is Netflix origin registry implementing both patterns since it stays available even during network partitions](../images/spring-boot-microservices-a-to-z-eureka/1788179572616-885037621.png)

---

## 1. What is Eureka?

A Eureka server holds the registry of every registered instance.

A Eureka client registers itself and looks up other instances through that server.

Self preservation keeps stale entries visible during outages rather than clearing the registry.

> 💡 **Definition**
> 
> Eureka is a service registry originally built at Netflix that pairs a server holding the live instance list with a client library that registers each service and caches lookups locally for fast resolution.

---

## 2. Why Eureka Matters

A strictly consistent registry rejects writes during a partition and leaves the whole platform unable to register or look up.

Eureka chooses availability instead and keeps serving possibly stale data rather than refusing requests.

### What Eureka Provides

- A proven registry implementation with deep Spring Cloud integration
- Local client side caching that keeps lookups fast
- Availability favored over strict consistency during network issues
- A dashboard giving operators direct visibility into registered instances

---

## 3. Analogy: A Neighborhood Bulletin Board

Picture a neighborhood bulletin board at the community center where residents post and remove notices themselves and the board keeps old notices rather than going blank.

> 💡 **Analogy**
> 
> A neighborhood bulletin board at the community center lets residents post and remove notices themselves. The board keeps old notices rather than going blank even if nobody has updated it in a while. Eureka keeps serving its last known registry that exact same way during an outage.

![A neighborhood bulletin board at the community center where residents post and remove notices themselves and the board keeps old notices rather than going blank](../images/spring-boot-microservices-a-to-z-eureka/1788179573196-564254965.png)

---

## 4. Core Concepts

A few core ideas define exactly how Eureka behaves.

### 4.1 Eureka Server

A Eureka server holds the registry of every registered instance.

### 4.2 Eureka Client

A Eureka client registers itself and looks up other instances through that server.

### 4.3 Self Preservation

Self preservation keeps stale entries visible during outages rather than clearing the registry.

![Core Eureka ideas including a Eureka server holds the registry of instances a Eureka client registers and looks up instances and self preservation keeps stale entries during outages](../images/spring-boot-microservices-a-to-z-eureka/1788179573794-220345770.png)

---

## 5. How It Works

Registration heartbeats and local caching work together to keep lookups both current and fast.

1. A service instance registers with a Eureka server on startup
2. It sends heartbeats every thirty seconds by default
3. Other Eureka clients cache the registry locally
4. Lookups are served from that local cache for speed

![Service instance registering with a Eureka server on startup sending heartbeats every thirty seconds by default other Eureka clients caching the registry locally and lookups being served from that local cache for speed](../images/spring-boot-microservices-a-to-z-eureka/1788179574428-297742115.png)

---

## 6. Architecture & Components

Eureka pairs a central server with a client library embedded in every participating service.

- The Eureka server process holding the authoritative instance list
- Eureka client libraries embedded in each Spring Boot service
- A local registry cache maintained inside every client
- A self preservation mode guarding against mass false eviction

| Registry Behavior | Tradeoff |
|---|---|
| A strictly consistent registry rejects writes during a partition | Leaves the whole platform unable to register or look up |
| Eureka chooses availability instead | Keeps serving possibly stale data rather than refusing requests |

---

## 7. Setup & Configuration

A minimal Eureka client configuration is enough for a service to join an existing registry.

**yaml**

```yaml
eureka: client: service-url: defaultZone: http://localhost:8761/eureka instance: lease-renewal-interval-in-seconds: 30
```

This exact configuration points a service at the Eureka server and confirms the default heartbeat interval.

---

## 8. Basic Implementation

The discovery client starter is the only dependency a typical service needs to become Eureka aware.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-client'
}
```

This exact dependency enables automatic registration heartbeats and registry caching with almost no additional code.

---

## 9. Advanced Concepts

Choosing strict consistency versus availability dramatically affects behavior during a network partition.

### 9.1 Strict Consistency

A strictly consistent registry rejects writes during a partition and leaves the whole platform unable to register or look up.

### 9.2 Eureka Availability

Eureka chooses availability instead and keeps serving possibly stale data rather than refusing requests.

![Strictly consistent registry rejecting writes during a partition leaving the whole platform unable to register or look up compared to Eureka choosing availability instead and keeping serving possibly stale data](../images/spring-boot-microservices-a-to-z-eureka/1788179575011-827614981.png)

---

## 10. Practical / Real-World Usage

A brief network blip between two data centers shows exactly why Eureka's availability first design matters.

- A network blip separates two data centers briefly
- Eureka keeps serving its last known registry snapshot
- Services keep running instead of halting on empty lookups
- Once the network heals registry state reconciles automatically

![Network blip separating two data centers briefly with Eureka keeping serving its last known registry snapshot so services keep running instead of halting on empty lookups](../images/spring-boot-microservices-a-to-z-eureka/1788179575577-74389643.png)

---

## 11. Error Handling & Troubleshooting

Most Eureka issues trace back to self preservation mode or a slow expiring stale instance.

| Problem | Likely Cause | Fix |
|---|---|---|
| The dashboard shows a self preservation warning | Renewal rate dropped below the expected threshold | Investigate whether instances are failing or heartbeats are delayed |
| A crashed instance stays listed for a while | Self preservation is deliberately keeping stale entries | Accept the delay or tune eviction settings for faster cleanup |
| A new instance takes time to appear to other clients | Client side caches only refresh on a set interval | Reduce the client registry fetch interval for faster propagation |
| The Eureka server itself becomes unavailable | Only a single Eureka server instance was deployed | Run Eureka servers as peer aware replicas for redundancy |

> **Note**
> 
> Eureka only earns its availability first reputation when self preservation and peer replication are configured correctly rather than left at defaults for a single node.

---

## 12. Testing Performance & Security

### Testing

Verify registration deregistration and lookup all behave correctly under a simulated instance restart.

### Performance

Local client side caching keeps lookups fast even under heavy call volume since most reads never hit the server directly.

### Security

The Eureka dashboard and registry API should stay restricted to the internal network only.

---

## 13. Best Practices

- Run Eureka servers as peer aware replicas rather than a single node
- Understand self preservation before disabling it in production
- Tune heartbeat and fetch intervals to match real failure detection needs
- Restrict registry access to the internal network only
- Monitor the dashboard for unexpected renewal rate drops

### Key Takeaway

1. Eureka is a proven registry implementation pairing a server with an embedded client
2. It favors availability over strict consistency during network partitions
3. Self preservation and local caching are the two features that shape its behavior most
4. Running it as a redundant peer aware cluster is essential in production

