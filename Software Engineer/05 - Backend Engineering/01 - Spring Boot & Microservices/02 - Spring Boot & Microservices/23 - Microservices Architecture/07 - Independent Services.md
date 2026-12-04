# Independent Services

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-independent-services

*Independent services is what the split service boundaries defined delivers where each service builds tests and runs without the others.*

![Service boundaries defined where to split with independent services as what that split delivers so each service builds tests and runs without the others](../images/spring-boot-microservices-a-to-z-independent-services/1788162459575-205520709.png)

---

## 1. What are Independent Services?

An independent service has its own build pipeline separate from every other service.

It runs as its own runtime process that can restart without affecting others.

It shares no in process state between separate services relying only on explicit contracts for collaboration.

> 💡 **Definition**
> 
> An independent service has its own build pipeline runtime process and no shared in process state letting it be built tested and deployed entirely without other services.

---

## 2. Why Independent Services Matter

Drawing a service boundary on paper achieves nothing if the resulting services still cannot be built or deployed without each other.

True independence is what unlocks the fast independent shipping microservices are meant to provide.

### What Independence Provides

- Independent build and test pipelines per service
- Independent runtime processes that restart without affecting others
- No shared in process state creating hidden coupling
- Genuine ability to ship each service on its own schedule

---

## 3. Analogy: Separate Shops In A Shopping Strip

Picture separate shops in a shopping strip rather than one store where each shop opens closes and restocks on its own schedule and one shop closing for repairs never shuts down the others.

> 💡 **Analogy**
> 
> Separate shops in a shopping strip rather than one store each open close and restock on their own schedule. One shop closing for repairs never shuts down the others since they operate independently. Independent services work the exact same way.

![Separate shops in a shopping strip rather than one store with each shop opening closing and restocking on its own schedule and one shop closing for repairs never shutting down the others](../images/spring-boot-microservices-a-to-z-independent-services/1788162460230-52555171.png)

---

## 4. Core Concepts

A few core ideas define exactly what makes a service independent.

### 4.1 Own Build Pipeline

An independent service has its own build pipeline separate from every other service.

### 4.2 Own Runtime Process

It has its own runtime process that can restart without affecting others.

### 4.3 No Shared In Process State

It shares no in process state between separate services.

![Core independent service ideas including own build pipeline separate from every other service own runtime process that can restart without affecting others and no shared in process state between separate services](../images/spring-boot-microservices-a-to-z-independent-services/1788162460833-186779152.png)

---

## 5. How It Works

A change scoped to one service stays fully contained through independent build and deployment.

1. A developer changes code inside one service only
2. That service's own pipeline builds and tests the change
3. Only that service is redeployed independently
4. Every other service keeps running unaffected throughout

![A developer changing code inside one service only with that service's own pipeline building and testing the change only that service redeployed independently and every other service keeping running unaffected throughout](../images/spring-boot-microservices-a-to-z-independent-services/1788162461549-402008208.png)

---

## 6. Architecture & Components

Independence depends on several concrete infrastructure decisions rather than just organizational intent.

- Separate repositories or clearly separated build modules
- Independent CI/CD pipelines per service
- Independent runtime deployments such as separate containers
- No shared in process libraries carrying business logic across services

| Code Sharing Approach | Tradeoff |
|---|---|
| Shared library code across services | Seems convenient at first but creates hidden coupling that undoes independence |
| Duplicated code per service instead | Keeps services independent at some repetition cost |

---

## 7. Setup & Configuration

Each independent service maintains its own build configuration entirely separate from other services.

**yaml**

```yaml
spring: application: name: inventory-service
server: port: 8082
management: endpoints: web: exposure: include: health,info
```

This exact configuration belongs entirely to inventory-service's own independent deployment.

---

## 8. Basic Implementation

Each service's own build file declares its own independent dependencies and build process.

**java**

```java
@SpringBootApplication
public class InventoryServiceApplication { public static void main(String[] args) { SpringApplication.run(InventoryServiceApplication.class, args); }
}
```

This exact application class runs as its own independent process entirely separate from other services.

---

## 9. Advanced Concepts

Whether to share code across services is one of the most consequential decisions affecting true independence.

### 9.1 Shared Library Code

Shared library code across services seems convenient at first but creates hidden coupling that undoes independence.

### 9.2 Duplicated Code

Duplicated code per service instead keeps services independent at some repetition cost.

![Shared library code across services seeming convenient at first but creating hidden coupling that undoes independence compared to duplicated code per service instead keeping services independent at some repetition cost](../images/spring-boot-microservices-a-to-z-independent-services/1788162462232-311765793.png)

---

## 10. Practical / Real-World Usage

The inventory service deploying five times a day shows exactly what true independence delivers.

- The inventory service deploys five times a day
- The payment service deploys once a week on its own schedule
- Neither schedule ever blocks or waits on the other
- Each team ships on its own release cadence

![Inventory service deploying five times a day with payment service deploying once a week on its own schedule so neither schedule ever blocks or waits on the other](../images/spring-boot-microservices-a-to-z-independent-services/1788162462848-838731766.png)

---

## 11. Error Handling & Troubleshooting

Most independent service related issues trace back to hidden coupling that survived the initial split.

| Problem | Likely Cause | Fix |
|---|---|---|
| Two services must always be deployed together | A shared library or shared database still couples them tightly | Remove the shared dependency and enforce true independence |
| One service's build failure blocks another service's pipeline | Build pipelines were never separated | Establish fully independent CI/CD pipelines per service |
| A service restart unexpectedly affects another service | Shared in process state or a shared runtime process was assumed | Ensure each service runs its own isolated runtime process |
| Teams still need to coordinate every release | Independence was declared but never achieved technically | Audit for hidden coupling across build deployment and runtime |

> **Note**
> 
> Declaring services independent on an architecture diagram means nothing if the actual build and deployment pipelines remain coupled.

---

## 12. Testing Performance & Security

### Testing

Verify a service can be built tested and deployed with every other service offline.

### Performance

Independent deployment pipelines let each service scale its own release cadence without waiting on unrelated work.

### Security

Independent services each need their own scoped credentials rather than sharing a single set across a system.

---

## 13. Best Practices

- Maintain fully separate build pipelines per service
- Avoid shared in process libraries carrying business logic across services
- Verify true independence periodically by testing a service in isolation
- Give each service its own scoped credentials and configuration
- Audit regularly for hidden coupling that erodes independence over time

### Key Takeaway

1. Independent services build test and run entirely without each other
2. True independence requires separate pipelines and runtime processes
3. Shared in process code creates hidden coupling that undoes independence
4. Genuine independence is what unlocks fast independent shipping

