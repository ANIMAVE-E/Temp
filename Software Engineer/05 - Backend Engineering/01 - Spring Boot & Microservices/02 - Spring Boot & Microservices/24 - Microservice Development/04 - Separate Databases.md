# Separate Databases

*Spring Boot & Microservices › Microservice Development*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-24-microservice-development/spring-boot-microservices-a-to-z-separate-databases

*Separate databases is the practical setup that enforces database per service's design principle where each service gets its own actual database instance.*

![Database per service explained the design principle with separate databases as the practical setup that enforces it so each service gets its own actual database instance](../images/spring-boot-microservices-a-to-z-separate-databases/1788170268692-969427896.png)

---

## 1. What are Separate Databases in Practice?

Each service gets its own connection credentials and URL.

Network access controls block cross service database traffic.

Migrations run independently per service's own database.

> 💡 **Definition**
> 
> Separate databases in practice means each service connects to its own database instance using its own scoped credentials with network access controls preventing any other service from ever reaching it.

---

## 2. Why Separate Databases Matters

Database per service's design principle only holds if the actual infrastructure enforces it.

A truly separate database instance removes even the possibility of an accidental cross service query.

### What Separate Databases Provide

- Genuine failure isolation between services
- Physical prevention of accidental cross service database access
- Independent scaling of each service's own database load
- Independent migration ownership per service

---

## 3. Analogy: Separate Storage Units

Picture separate storage units rented by different tenants where each tenant has their own lock and only their own key and no tenant can physically reach into another unit.

> 💡 **Analogy**
> 
> Separate storage units rented by different tenants have each tenant hold their own lock and only their own key. No tenant can physically reach into another unit regardless of intent. Separate databases enforce that exact same physical isolation for services.

![Separate storage units rented by different tenants with each tenant having their own lock and only their own key and no tenant able to physically reach into another unit](../images/spring-boot-microservices-a-to-z-separate-databases/1788170269285-192715097.png)

---

## 4. Core Concepts

A few core ideas define exactly how separate databases are set up.

### 4.1 Own Credentials And URL

Each service gets its own connection credentials and URL scoped only to its own database.

### 4.2 Network Access Controls

Network access controls block cross service database traffic entirely.

### 4.3 Independent Migrations

Migrations run independently per service's own database.

![Core separate databases ideas including each service gets its own connection credentials and url network access controls block cross service database traffic and migrations run independently per services own database](../images/spring-boot-microservices-a-to-z-separate-databases/1788170269954-435799676.png)

---

## 5. How It Works

Infrastructure provisions a dedicated database instance before any service ever connects to it.

1. Infrastructure provisions a dedicated database instance per service
2. Each service connects using its own scoped credentials
3. Flyway migrations run only against that own database
4. No other service has network path to reach this database at all

![Infrastructure provisioning a dedicated database instance per service with each service connecting using its own scoped credentials flyway migrations running only against that own database and no other service having network path to reach this database at all](../images/spring-boot-microservices-a-to-z-separate-databases/1788170271306-828830188.png)

---

## 6. Architecture & Components

Separate databases rely on concrete infrastructure decisions rather than convention alone.

- Dedicated database instance or container per service
- Scoped credentials granting access only to the owning service
- Network policies preventing cross service database reachability
- Independent Flyway migration history per database

| Database Deployment Style | Tradeoff |
|---|---|
| Shared database server with separate schemas per service | Lower infrastructure cost but a single server outage affects everyone |
| Fully separate database instances instead | Higher infrastructure cost but genuine failure isolation |

---

## 7. Setup & Configuration

A local development environment can model separate databases using distinct containers.

**yaml**

```yaml
services: inventory-db: image: postgres:16 environment: POSTGRES_DB: inventory_db POSTGRES_USER: inventory_user ports: - "5433:5432" order-db: image: postgres:16 environment: POSTGRES_DB: order_db POSTGRES_USER: order_user ports: - "5434:5432"
```

This exact compose file runs two fully separate Postgres containers one dedicated to each service.

---

## 8. Basic Implementation

Each service's own configuration points at only its own dedicated database.

**yaml**

```yaml
# inventory-service application.yml
spring: datasource: url: jdbc:postgresql://inventory-db:5432/inventory_db username: inventory_user password: ${DB_PASSWORD}
```

This exact configuration connects inventory-service exclusively to its own inventory_db instance.

---

## 9. Advanced Concepts

Choosing a shared server with separate schemas versus fully separate instances dramatically affects failure isolation.

### 9.1 Shared Database Server

A shared database server with separate schemas per service gives lower infrastructure cost but a single server outage affects everyone.

### 9.2 Fully Separate Instances

Fully separate database instances instead give higher infrastructure cost but genuine failure isolation.

![Shared database server with separate schemas per service giving lower infrastructure cost but a single server outage affecting everyone compared to fully separate database instances instead giving higher infrastructure cost but genuine failure isolation](../images/spring-boot-microservices-a-to-z-separate-databases/1788170272109-659729013.png)

---

## 10. Practical / Real-World Usage

Order service and inventory service running separate Postgres containers shows exactly how failure isolation plays out.

- Order service and inventory service run separate Postgres containers
- Each container has its own volume and credentials
- An inventory database outage never touches order data
- Each database scales independently based on its own service's load

![Order service and inventory service running separate postgres containers with each container having its own volume and credentials so an inventory database outage never touches order data](../images/spring-boot-microservices-a-to-z-separate-databases/1788170272838-463541155.png)

---

## 11. Error Handling & Troubleshooting

Most separate databases related issues trace back to a network path that was never restricted.

| Problem | Likely Cause | Fix |
|---|---|---|
| A service can accidentally reach another service's database | No network policy restricted cross service database access | Enforce network access controls limiting each database to its owning service only |
| A migration accidentally runs against the wrong database | Misconfigured connection URL pointed at another service's instance | Verify each service's datasource URL explicitly before running migrations |
| One database's outage unexpectedly affects another service | A shared database server was used where genuine isolation was needed | Migrate to fully separate database instances for critical services |
| Credentials for one service's database are overly broad | Shared or overly permissive database credentials were configured | Scope credentials narrowly to exactly one service's database |

> **Note**
> 
> A database per service principle only holds if network access controls enforce it not merely convention.

---

## 12. Testing Performance & Security

### Testing

Verify a service cannot reach another service's database over the network.

### Performance

Separate database instances let each service scale its own database resources independently.

### Security

Separate databases with enforced network access controls are one of the strongest practical protections against accidental cross service data access.

---

## 13. Best Practices

- Provision a dedicated database instance per service where feasible
- Enforce network access controls restricting each database to its owning service
- Scope credentials narrowly per service
- Keep migration history independent per service's database
- Audit network policies regularly to confirm genuine isolation

### Key Takeaway

1. Separate databases is the practical enforcement of database per service
2. Each service connects using its own scoped credentials
3. Network access controls physically prevent cross service database access
4. Genuine failure isolation depends on true infrastructure separation not just convention

