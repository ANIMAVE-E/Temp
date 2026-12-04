# Service Lookup

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-service-lookup

*Service lookup is how a caller finds an instance to call resolving a service name into a concrete host and port instead of the caller ever hardcoding an address.*

![Registration and deregistration covered how instances join and leave while service lookup is how a caller finds an instance to call since it resolves a service name into a concrete host and port](../images/spring-boot-microservices-a-to-z-service-lookup/1788179940405-988381581.png)

---

## 1. What is Service Lookup?

A lookup query uses a service name as the key rather than any address.

The result is a list of currently healthy instances for that service name.

A load balancer picks one instance from that result list.

> 💡 **Definition**
> 
> Service lookup is the act of resolving a service name into a list of currently healthy instances so a load balancer can pick one and the caller can send its request there directly.

---

## 2. Why Service Lookup Matters

Looking up a fresh server side list on every single call adds registry load and latency to every outgoing request.

Resolving from the local client cache instead keeps lookup nearly free at the cost of slightly stale data.

### What Service Lookup Provides

- A single consistent way to resolve any service name to instances
- Fast resolution through a locally cached view of the registry
- A clean handoff point into client side load balancing
- Insulation from address changes anywhere in the platform

---

## 3. Analogy: A Library Card Catalog

Picture a library patron searching the card catalog where the patron searches by book title not by shelf coordinates and the catalog returns the exact shelf location to visit.

> 💡 **Analogy**
> 
> A library patron searching the card catalog searches by book title not by shelf coordinates. The catalog returns the exact shelf location to visit once the search completes. Service lookup resolves a service name into an actual location that exact same way.

![A library patron searching the card catalog where the patron searches by book title not by shelf coordinates and the catalog returns the exact shelf location to visit](../images/spring-boot-microservices-a-to-z-service-lookup/1788179941009-786853053.png)

---

## 4. Core Concepts

A few core ideas define exactly how service lookup behaves.

### 4.1 Name Based Query

A lookup query uses a service name as the key rather than any address.

### 4.2 A List Of Healthy Instances

The result is a list of currently healthy instances for that service name.

### 4.3 Handoff To Load Balancing

A load balancer picks one instance from that result list.

![Core service lookup ideas including a lookup query uses a service name as the key the result is a list of currently healthy instances and a load balancer picks one instance from that result list](../images/spring-boot-microservices-a-to-z-service-lookup/1788179941611-650983879.png)

---

## 5. How It Works

A lookup call flows from calling code through the local cache and into a picked instance.

1. Calling code asks for instances of order service by name
2. The discovery client checks its local registry cache first
3. It returns every currently healthy instance it knows about
4. A load balancer selects one of those instances for the call

![Calling code asking for instances of order service by name the discovery client checking its local registry cache first it returning every currently healthy instance it knows about and a load balancer selecting one of those instances](../images/spring-boot-microservices-a-to-z-service-lookup/1788179942245-267415186.png)

---

## 6. Architecture & Components

Service lookup connects the registry client cache to whatever picks the final instance.

- A discovery client api accepting a service name as input
- A local registry cache serving most lookup requests
- A load balancer consuming the returned instance list
- Fallback logic for when a service name has no healthy instances

| Lookup Source | Tradeoff |
|---|---|
| Looking up a fresh server side list on every single call | Adds registry load and latency to every outgoing request |
| Resolving from the local client cache instead | Keeps lookup nearly free at the cost of slightly stale data |

---

## 7. Setup & Configuration

A load balanced RestClient is the simplest way to perform a lookup driven call by service name.

**java**

```java
@Autowired
@LoadBalanced
private RestClient.Builder restClientBuilder; public Order fetchOrder(String id) { return restClientBuilder.build().get().uri("http://order-service/orders/" + id).retrieve().body(Order.class);
}
```

This exact code resolves order-service through discovery and lookup rather than any fixed address.

---

## 8. Basic Implementation

The DiscoveryClient interface exposes lookup directly when a call needs more control than a load balanced client offers.

**java**

```java
@Autowired
private DiscoveryClient discoveryClient; public List<ServiceInstance> lookupOrderService() { return discoveryClient.getInstances("order-service");
}
```

This exact method returns every currently healthy order-service instance the local cache knows about.

---

## 9. Advanced Concepts

Choosing fresh server side lookups versus a local cache dramatically affects lookup cost at scale.

### 9.1 Fresh Server Side Lookups

Looking up a fresh server side list on every single call adds registry load and latency to every outgoing request.

### 9.2 The Local Client Cache

Resolving from the local client cache instead keeps lookup nearly free at the cost of slightly stale data.

![Looking up a fresh server side list on every single call adding registry load and latency to every outgoing request compared to resolving from the local client cache instead keeping lookup nearly free at the cost of slightly stale data](../images/spring-boot-microservices-a-to-z-service-lookup/1788179942878-925583250.png)

---

## 10. Practical / Real-World Usage

An order service needing to call the payment service shows exactly how lookup replaces a hardcoded address end to end.

- An order service needs to call the payment service
- It looks up payment service by name through its discovery client
- The call reaches one of several healthy payment instances
- No configuration file anywhere lists a fixed payment service address

![Order service needing to call the payment service looking up payment service by name through its discovery client so the call reaches one of several healthy payment instances](../images/spring-boot-microservices-a-to-z-service-lookup/1788179943462-206724121.png)

---

## 11. Error Handling & Troubleshooting

Most service lookup issues trace back to an empty instance list or an unexpectedly stale cache.

| Problem | Likely Cause | Fix |
|---|---|---|
| A lookup returns zero instances for a known service | That service has not registered or its name is misspelled | Verify the exact registered service name and instance health |
| Lookups keep returning a recently removed instance | The local cache has not refreshed since the removal | Reduce the client registry fetch interval for faster propagation |
| Lookup calls add noticeable latency under load | Code is bypassing the cache and querying the server directly | Route lookups through the discovery client's cached api instead |
| Load balancing feels uneven across instances | The lookup result list itself is stable but balancing strategy is not | Review the load balancer strategy rather than the lookup mechanism |

> **Note**
> 
> Service lookup only stays cheap and fast when calling code consistently goes through the discovery client's cache instead of querying the registry directly.

---

## 12. Testing Performance & Security

### Testing

Verify a lookup by service name returns the expected set of currently healthy instances.

### Performance

Cached lookups keep this step essentially free compared to any actual network call made afterward.

### Security

Lookup results expose internal host and port details so they should stay confined to trusted internal callers.

---

## 13. Best Practices

- Always go through the discovery client's cached lookup api
- Never fall back to a hardcoded address as a shortcut
- Handle the empty instance list case explicitly rather than assuming success
- Keep registry refresh intervals tuned to actual freshness needs
- Pair lookup with a sensible load balancing strategy

### Key Takeaway

1. Service lookup resolves a service name into a list of healthy instances
2. A local cache is what keeps lookup fast under real traffic
3. The returned list feeds directly into whichever load balancing strategy is chosen
4. It is the piece that finally connects a caller to a concrete registered instance

