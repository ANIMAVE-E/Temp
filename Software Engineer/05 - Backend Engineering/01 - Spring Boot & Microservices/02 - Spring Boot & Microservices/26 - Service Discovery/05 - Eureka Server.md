# Eureka Server

*Spring Boot & Microservices › Service Discovery*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-26-service-discovery/spring-boot-microservices-a-to-z-eureka-server

*Eureka Server is the standalone application hosting the registry so that one annotation turns a plain Spring Boot app into the shared registry every other service registers with.*

![Eureka covered the overall registry implementation while Eureka Server is the standalone application hosting that registry since one annotation turns a plain Spring Boot app into a registry](../images/spring-boot-microservices-a-to-z-eureka-server/1788179641417-293752747.png)

---

## 1. What is Eureka Server?

The EnableEurekaServer annotation activates the registry inside a Spring Boot application.

It exposes a REST api for registration and lookup used by every connected client.

It also serves a human readable dashboard for operators.

> 💡 **Definition**
> 
> Eureka Server is a dedicated Spring Boot application annotated with EnableEurekaServer that hosts the shared instance registry and exposes both a REST api for clients and a dashboard for operators.

---

## 2. Why Eureka Server Matters

Running one standalone Eureka server instance creates a single point of failure for the whole registry.

Running peer aware Eureka servers instead has each node replicate registry state to the others.

### What Eureka Server Provides

- A single well defined place every other service registers against
- A REST api that both clients and operators can query
- A built in dashboard for at a glance registry visibility
- Peer replication support for production grade redundancy

---

## 3. Analogy: A Town Hall Building

Picture a town hall building itself where the building is what houses the directory of records and no records exist until the building is standing and open.

> 💡 **Analogy**
> 
> A town hall building itself is what houses the directory of records. No records exist until the building is standing and open for residents to use. Eureka Server is that building for the registry every service depends on.

![A town hall building itself where the building is what houses the directory of records and no records exist until the building is standing and open](../images/spring-boot-microservices-a-to-z-eureka-server/1788179642027-90606472.png)

---

## 4. Core Concepts

A few core ideas define exactly how Eureka Server behaves.

### 4.1 The Activation Annotation

The EnableEurekaServer annotation activates the registry inside a Spring Boot application.

### 4.2 The Registration Api

It exposes a REST api for registration and lookup used by every connected client.

### 4.3 The Dashboard

It also serves a human readable dashboard for operators.

![Core Eureka Server ideas including the enable Eureka server annotation activates the registry it exposes a rest api for registration and lookup and it also serves a human readable dashboard](../images/spring-boot-microservices-a-to-z-eureka-server/1788179642593-821103997.png)

---

## 5. How It Works

A handful of steps turn a plain Spring Boot application into a functioning registry.

1. A Spring Boot application adds the Eureka server starter
2. The EnableEurekaServer annotation turns it into a registry
3. Clients register and send heartbeats against its REST api
4. Operators watch instance health on its built in dashboard

![Spring Boot application adding the Eureka server starter the enable Eureka server annotation turning it into a registry clients registering and sending heartbeats against its rest api and operators watching instance health on its dashboard](../images/spring-boot-microservices-a-to-z-eureka-server/1788179643193-396888331.png)

---

## 6. Architecture & Components

A Eureka server is itself a Spring Boot application built from a small set of moving parts.

- The Eureka server starter dependency enabling registry behavior
- The EnableEurekaServer annotation on the main application class
- An in memory registry store tracking every connected instance
- Peer replication configuration for multi node deployments

| Deployment Style | Tradeoff |
|---|---|
| Running one standalone Eureka server instance | Creates a single point of failure for the whole registry |
| Running peer aware Eureka servers instead | Each node replicates registry state to the others |

---

## 7. Setup & Configuration

The server starter dependency is the first step toward a working registry application.

**gradle**

```gradle
dependencies { implementation 'org.springframework.cloud:spring-cloud-starter-netflix-eureka-server'
}
```

This exact dependency provides everything needed once the activation annotation is added to the main class.

---

## 8. Basic Implementation

A single annotation on the main application class activates the registry behavior.

**java**

```java
@SpringBootApplication
@EnableEurekaServer
public class RegistryApplication { public static void main(String[] args) { SpringApplication.run(RegistryApplication.class, args); }
}
```

This exact class is a complete standalone Eureka server ready to accept registrations once it starts.

---

## 9. Advanced Concepts

Choosing a standalone server versus peer aware servers dramatically affects production resilience.

### 9.1 Standalone Server

Running one standalone Eureka server instance creates a single point of failure for the whole registry.

### 9.2 Peer Aware Servers

Running peer aware Eureka servers instead has each node replicate registry state to the others.

![Running one standalone Eureka server instance creating a single point of failure for the whole registry compared to running peer aware Eureka servers instead where each node replicates registry state to the others](../images/spring-boot-microservices-a-to-z-eureka-server/1788179643793-686222207.png)

---

## 10. Practical / Real-World Usage

A platform running three peer Eureka nodes shows exactly why replication matters in production.

- A platform deploys three Eureka server nodes as peers
- One node crashes during a deployment
- The other two nodes keep serving registrations without interruption
- No calling service ever noticed the single node failure

![Platform deploying three Eureka server nodes as peers with one node crashing during a deployment so the other two nodes keep serving registrations without interruption](../images/spring-boot-microservices-a-to-z-eureka-server/1788179644360-493820274.png)

---

## 11. Error Handling & Troubleshooting

Most Eureka server issues trace back to peer replication or dashboard access misconfiguration.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two Eureka nodes show different instance lists | Peer replication was never configured between them | Point each node's peer url configuration at the other nodes |
| A registered client is missing from the dashboard | The client registered against a different Eureka node | Verify every client points at the same cluster of peer nodes |
| The dashboard is reachable from outside the network | Management endpoints were exposed without access restriction | Restrict dashboard and api access to the internal network only |
| The server restarts with an empty registry | Registry state is in memory and was never persisted across restart | Rely on client re-registration or peer replication to repopulate state |

> **Note**
> 
> Eureka Server only provides real redundancy once peer replication is configured across more than one running node.

---

## 12. Testing Performance & Security

### Testing

Verify a client registered against one peer node is visible from every other peer node.

### Performance

Registry lookups stay fast since the registry itself is held entirely in memory across the cluster.

### Security

The dashboard and REST api should stay inside the internal network and never face the public internet directly.

---

## 13. Best Practices

- Always run more than one Eureka server node in production
- Configure peer replication explicitly between every node
- Restrict dashboard and REST api access to the internal network
- Monitor peer replication lag across the cluster
- Treat the registry as in memory state that clients help repopulate

### Key Takeaway

1. Eureka Server is the standalone application that hosts the shared registry
2. One annotation activates its REST api and built in dashboard
3. Running it as peer aware nodes removes the single point of failure risk
4. It is the concrete implementation behind everything Eureka describes conceptually

