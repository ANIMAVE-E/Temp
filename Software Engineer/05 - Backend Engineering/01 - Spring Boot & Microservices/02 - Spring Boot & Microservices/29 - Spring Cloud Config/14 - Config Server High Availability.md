# Config Server High Availability

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-config-server-high-availability

*High availability protects Config Server from becoming a single point of failure since every service on the platform depends on Config Server being reachable at startup and during a refresh.*

![Sensitive configuration covered protecting individual secret values while high availability protects config server from becoming a single point of failure since every service on the platform depends on config server being reachable](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242691920-763628363.png)

---

## 1. What is Config Server High Availability?

Multiple Config Server instances run behind a load balancer.

Each instance can serve requests independently from the same repository.

Clients fail over to a healthy instance if one becomes unreachable.

> 💡 **Definition**
> 
> Config Server high availability is a deployment pattern where multiple stateless instances sit behind a load balancer serving the same repository so a client automatically fails over to a healthy instance if one becomes unreachable.

---

## 2. Why Config Server High Availability Matters

Running a single Config Server instance in production stops every service from starting the moment that one instance fails.

Running a redundant cluster of Config Server instances instead lets services keep starting even if one instance goes down.

### What High Availability Provides

- Continued service startup and refresh capability during a single instance failure
- No single failure point blocking the entire platform's configuration flow
- Load distributed across several instances instead of one bottleneck
- A production ready foundation for everything this module has covered

---

## 3. Analogy: A Backup Generator

Picture a backup generator keeping a critical facility running during an outage where the main power grid failing does not stop operations inside and the facility keeps functioning on its own redundant supply.

> 💡 **Analogy**
> 
> A backup generator keeping a critical facility running during an outage has the main power grid failing not stop operations inside. The facility keeps functioning on its own redundant supply without any interruption. A Config Server cluster protects a platform that same redundant way.

![A backup generator keeping a critical facility running during an outage where the main power grid failing does not stop operations inside and the facility keeps functioning on its own redundant supply](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242692502-797206149.png)

---

## 4. Core Concepts

A few core ideas define exactly how Config Server high availability works.

### 4.1 Multiple Instances Behind A Balancer

Multiple Config Server instances run behind a load balancer.

### 4.2 Stateless Independent Serving

Each instance can serve requests independently from the same repository.

### 4.3 Automatic Failover

Clients fail over to a healthy instance if one becomes unreachable.

![Core config server high availability ideas including multiple config server instances run behind a load balancer each instance can serve requests independently from the same repository and clients fail over to a healthy instance if one becomes unreachable](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242693073-47529699.png)

---

## 5. How It Works

A shared address in front of several instances is what makes failover invisible to clients.

1. Several Config Server instances are deployed behind one address
2. A Config Client sends a request to that shared address
3. The load balancer routes it to one currently healthy instance
4. If that instance fails later requests go to a remaining healthy one

![Several config server instances deployed behind one address a config client sending a request to that shared address the load balancer routing it to one currently healthy instance and if that instance fails later requests going to a remaining healthy one](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242693704-441445195.png)

---

## 6. Architecture & Components

Config Server high availability follows the same redundancy pattern for Eureka and other platform services.

- Multiple stateless Config Server instances reading the same repository
- A load balancer or service mesh distributing requests across them
- Health checks removing an unhealthy instance from rotation
- Discovery integration so clients resolve the current healthy set

| Deployment Style | Tradeoff |
|---|---|
| Running a single Config Server instance in production | Stops every service from starting the moment that one instance fails |
| Running a redundant cluster of Config Server instances instead | Lets services keep starting even if one instance goes down |

---

## 7. Setup & Configuration

Registering Config Server with discovery lets clients resolve a healthy instance automatically.

**yaml**

```yaml
spring:
  application:
    name: config-server
eureka:
  client:
    service-url:
      defaultZone: http://eureka-server:8761/eureka
```

```
spring: application: name: config-server
eureka: client: service-url: defaultZone: http://eureka-server:8761/eureka
```

This exact configuration registers every Config Server instance so clients can discover and balance across whichever ones are currently healthy.

---

## 8. Basic Implementation

A discovery aware Config Client resolves Config Server through the registry rather than a fixed address.

**yaml**

```yaml
spring:
  config:
    import: configserver:discovery:///config-server
```

```
spring: config: import: configserver:discovery:///config-server
```

This exact configuration lets a client find any currently healthy Config Server instance through discovery instead of one hardcoded address.

---

## 9. Advanced Concepts

Choosing a single instance versus a redundant cluster dramatically affects platform wide resilience during an instance failure.

### 9.1 A Single Instance

Running a single Config Server instance in production stops every service from starting the moment that one instance fails.

### 9.2 A Redundant Cluster

Running a redundant cluster of Config Server instances instead lets services keep starting even if one instance goes down.

![Running a single config server instance in production stopping every service from starting the moment that one instance fails compared to running a redundant cluster of config server instances instead letting services keep starting even if one instance goes down](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242694376-303123378.png)

---

## 10. Practical / Real-World Usage

One instance crashing during a busy deployment window shows exactly why redundancy matters for Config Server.

- One of three Config Server instances crashes during a peak deployment window
- The load balancer routes new requests to the two remaining instances
- Every service starting up during that window still receives its settings
- No deployment was delayed because of the single instance failure

![One of three config server instances crashing during a peak deployment window with the load balancer routing new requests to the two remaining instances so every service starting up during that window still receives its settings](../images/spring-boot-microservices-a-to-z-config-server-high-availability/1788242695006-365971014.png)

---

## 11. Error Handling & Troubleshooting

Most Config Server high availability issues trace back to inconsistent repository state or a load balancer that never removes unhealthy nodes.

| Problem | Likely Cause | Fix |
|---|---|---|
| Different instances return inconsistent settings | Instances have not all pulled the latest repository state | Verify every instance's refresh cycle stays in sync |
| The load balancer keeps routing to a failed instance | Health checks were not configured or not sensitive enough | Configure health checks that accurately detect instance failure |
| Startup still fails during a single instance outage | Clients were pointed at one fixed instance instead of the shared address | Point clients at the load balanced address or use discovery |
| Scaling the cluster does not improve throughput | A shared repository read pattern becomes the real bottleneck | Investigate repository read performance under increased load |

> **Note**
> 
> Config Server high availability only protects a platform when every client resolves through the shared address or discovery rather than a single hardcoded instance.

---

## 12. Testing Performance & Security

### Testing

Simulate one instance failing and verify services can still start and refresh configuration successfully.

### Performance

Distributing requests across multiple instances also improves throughput during large scale rolling deployments.

### Security

Every instance in the cluster needs the same network restrictions and encryption keys applied consistently.

---

## 13. Best Practices

- Run Config Server as a redundant cluster rather than a single instance
- Point clients at a load balanced address or use discovery for resolution
- Keep encryption keys and security settings consistent across every instance
- Test failover explicitly by simulating an instance outage
- Monitor repository read performance as cluster size grows

### Key Takeaway

1. Config Server high availability removes it as a single point of failure
2. Multiple stateless instances behind a shared address enable automatic failover
3. Clients should resolve through discovery or a load balancer rather than one fixed address
4. This closes out Module 29 by making the whole centralized configuration system production ready

