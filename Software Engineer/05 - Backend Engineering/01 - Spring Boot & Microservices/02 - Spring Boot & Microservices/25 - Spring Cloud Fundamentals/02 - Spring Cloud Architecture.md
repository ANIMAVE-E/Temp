# Spring Cloud Architecture

*Spring Boot & Microservices › Spring Cloud Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-25-spring-cloud-fundamentals/spring-boot-microservices-a-to-z-spring-cloud-architecture

*Spring Cloud architecture shows how the pieces fit together beyond what is Spring Cloud introduced as the umbrella concept since gateway discovery config and services form one coherent system.*

![What is spring cloud introduced the umbrella concept with spring cloud architecture showing how the pieces fit together since gateway discovery config and services form one coherent system](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172092163-612292752.png)

---

## 1. What is Spring Cloud Architecture?

A gateway forms the single entry point for external traffic.

A discovery server tracks which instances are currently alive.

A config server centralizes settings across every service.

> 💡 **Definition**
> 
> Spring Cloud architecture is the coherent system formed by a gateway as the single entry point a discovery server tracking live instances and a config server centralizing settings across every service.

---

## 2. Why Spring Cloud Architecture Matters

Without a coherent architecture each Spring Cloud subproject from What is Spring Cloud would operate in isolation.

Understanding how these pieces connect lets a team design a integrated system rather than a loose collection of unrelated tools.

### What This Architecture Provides

- A single coherent entry point for external traffic
- Automatic routing driven by live discovery data
- Centralized configuration available to every service
- A blueprint the remaining Module 25 topics build on directly

---

## 3. Analogy: An Airport With One Entrance

Picture an airport with a single entrance and many gates behind it where every traveler passes through one checkpoint first and from there they are directed to exactly the right gate.

> 💡 **Analogy**
> 
> An airport with a single entrance and many gates behind it has every traveler pass through one checkpoint first. From there they are directed to exactly the right gate without wandering the terminal alone. Spring Cloud architecture routes requests that exact same directed way.

![An airport with a single entrance and many gates behind it with every traveler passing through one checkpoint first and from there being directed to exactly the right gate](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172092808-963563580.png)

---

## 4. Core Concepts

A few core ideas define exactly how the pieces of Spring Cloud architecture fit together.

### 4.1 Gateway As Entry Point

A gateway forms the single entry point for external traffic.

### 4.2 Discovery Server

A discovery server tracks which instances are currently alive.

### 4.3 Config Server

A config server centralizes settings across every service.

![Core spring cloud architecture ideas including a gateway forms the single entry point for external traffic a discovery server tracks which instances are currently alive and a config server centralizes settings across every service](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172093512-170542748.png)

---

## 5. How It Works

An external request flows through the gateway before reaching a discovery driven target instance.

1. An external request arrives at the gateway first
2. The gateway asks the discovery server where the target service lives
3. The request is routed to a healthy instance of that service
4. That service already pulled its settings from the config server

![External request arriving at the gateway first with gateway asking the discovery server where the target service lives request routed to a healthy instance of that service and that service already pulled its settings from the config server](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172094158-464342078.png)

---

## 6. Architecture & Components

Spring Cloud architecture's four pillars are covered in detail across the remaining topics.

- Spring Cloud Gateway as the traffic entry point subproject
- Discovery server such as Eureka covered in Module 26
- Spring Cloud Config as the centralized settings subproject
- Individual microservices as the actual workload behind the gateway

| Routing Approach | Tradeoff |
|---|---|
| Hardcoded service addresses | Require manual updates on every change being brittle and error prone as instances scale up and down |
| Discovery driven routing instead | Adapts automatically as instances come and go |

---

## 7. Setup & Configuration

A gateway service registers with the exact same discovery server every backend service uses.

**yaml**

```yaml
spring: application: name: api-gateway cloud: gateway: discovery: locator: enabled: true
```

This exact configuration enables discovery driven routing letting the gateway resolve target services automatically.

---

## 8. Basic Implementation

Each backend service registers itself with the discovery server on startup.

**yaml**

```yaml
spring: application: name: inventory-service
eureka: client: service-url: defaultZone: http://eureka-server:8761/eureka
```

This exact configuration lets inventory-service register itself with the discovery server making it discoverable by the gateway.

---

## 9. Advanced Concepts

Choosing hardcoded addresses versus discovery driven routing dramatically affects how well a system scales.

### 9.1 Hardcoded Addresses

Hardcoded service addresses require manual updates on every change being brittle and error prone as instances scale up and down.

### 9.2 Discovery Driven Routing

Discovery driven routing instead adapts automatically as instances come and go.

![Hardcoded service addresses requiring manual updates on every change being brittle and error prone as instances scale up and down compared to discovery driven routing instead adapting automatically as instances come and go](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172094820-824395008.png)

---

## 10. Practical / Real-World Usage

The order platform running one gateway in front shows exactly how this integrated architecture plays out.

- The order platform runs one gateway in front
- Discovery and config servers support every service behind it
- New service instances join the system without any manual wiring
- External clients never need to know exactly where each service runs

![Order platform running one gateway in front with discovery and config servers supporting every service behind it so new service instances join the system without any manual wiring](../images/spring-boot-microservices-a-to-z-spring-cloud-architecture/1788172095420-240429115.png)

---

## 11. Error Handling & Troubleshooting

Most Spring Cloud architecture related issues trace back to a missing discovery registration or misconfigured gateway routing.

| Problem | Likely Cause | Fix |
|---|---|---|
| The gateway cannot find a target service | That service never registered with the discovery server | Verify the service's discovery client configuration is correct |
| Requests are routed to an unhealthy instance | Health checks were not properly configured on the discovery server | Configure proper health checks so unhealthy instances are excluded |
| Configuration changes do not take effect | The config server was never queried by the service at startup | Verify the service's config client configuration points to the correct config server |
| Adding a new service requires manual gateway configuration | Discovery driven routing was never enabled on the gateway | Enable discovery driven routing on the gateway |

> **Note**
> 
> Every piece of Spring Cloud architecture depends on the others a gateway without discovery cannot route dynamically.

---

## 12. Testing Performance & Security

### Testing

Verify a new service instance registers with discovery and becomes reachable through the gateway automatically.

### Performance

Discovery driven routing adds a small lookup overhead compared to hardcoded addresses but is essential for genuine scalability.

### Security

The gateway as the single entry point is the natural place to enforce centralized authentication and rate limiting.

---

## 13. Best Practices

- Route all external traffic through a single gateway
- Register every service with a shared discovery server
- Centralize configuration through a shared config server
- Enable discovery driven routing rather than hardcoding addresses
- Document how the pieces of this architecture connect for team clarity

### Key Takeaway

1. Spring Cloud architecture combines a gateway discovery server and config server
2. Requests flow through the gateway which resolves targets via discovery
3. Services pull their settings from a centralized config server
4. This blueprint underlies the remaining topics

