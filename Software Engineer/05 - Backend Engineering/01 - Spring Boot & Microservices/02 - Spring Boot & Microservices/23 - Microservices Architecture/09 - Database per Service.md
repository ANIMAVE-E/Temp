# Database per Service

*Spring Boot & Microservices › Microservices Architecture*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-23-microservices-architecture/spring-boot-microservices-a-to-z-database-per-service

*Database per service extends ownership to the data itself beyond what service ownership covered for code and deployment ownership so no other service ever touches another service's tables directly.*

![Service ownership covered code and deployment ownership with database per service extending ownership to the data itself so no other service ever touches another services tables directly](../images/spring-boot-microservices-a-to-z-database-per-service/1788162625638-907038525.png)

---

## 1. What is Database per Service?

Database per service means each service owns its own schema or even its own database instance entirely.

Other services access data only through an API never through direct SQL.

Schema changes can happen without coordinating with other teams.

> 💡 **Definition**
> 
> Database per service is the practice where each service owns its own schema or database instance letting other services access its data only through an API never through direct SQL.

---

## 2. Why Database per Service Matters

A shared database across services creates hidden coupling that undermines independent deployment even when code itself is fully separated.

Database per service removes that coupling letting each service evolve its data model freely.

### What Database per Service Provides

- True data ownership aligned with service ownership
- Freedom to change a schema without coordinating with other teams
- Protection against hidden coupling through shared tables
- A consistent enforcement of the API as the only cross service contract

---

## 3. Analogy: A Private Filing Cabinet

Picture a private filing cabinet inside each department's own office where only that department holds the key to its own cabinet and requests for records go through the department not the cabinet.

> 💡 **Analogy**
> 
> A private filing cabinet inside each department's own office has only that department hold the key to its own cabinet. Requests for records go through the department not the cabinet directly. Database per service enforces that exact same access pattern.

![A private filing cabinet inside each departments own office with only that department holding the key to its own cabinet and requests for records going through the department not the cabinet](../images/spring-boot-microservices-a-to-z-database-per-service/1788162626233-573944806.png)

---

## 4. Core Concepts

A few core ideas define exactly how database per service behaves.

### 4.1 Each Service Owns Its Own Schema

Each service owns its own schema or even its own database instance entirely.

### 4.2 Access Only Through An API

Other services access data only through an API never through direct SQL.

### 4.3 Schema Changes Without Coordination

Schema changes can happen without coordinating with other teams.

![Core database per service ideas including each service owns its own schema or even its own database instance other services access data only through an api never direct sql and schema changes can happen without coordinating with other teams](../images/spring-boot-microservices-a-to-z-database-per-service/1788162626834-533314937.png)

---

## 5. How It Works

Any cross service data access must always go through the owning service's public API.

1. Another service needs data owned by another service
2. It calls that owning service's public API instead
3. The owning service queries its own private database
4. The result is returned over the network never via direct SQL

![Another service needing data owned by another service with it calling that owning services public api instead owning service querying its own private database and result returned over the network never via direct sql](../images/spring-boot-microservices-a-to-z-database-per-service/1788162627470-205948613.png)

---

## 6. Architecture & Components

Database per service relies on strict enforcement rather than convention alone.

- Private database or schema per service
- A public API as the only allowed access path
- Network access controls preventing direct database access from outside
- Independent migration ownership per service

| Data Ownership Approach | Tradeoff |
|---|---|
| Shared database across services | Seems easier short term but creates hidden coupling and blocks independent schema changes |
| Database per service instead | Enables genuine independent evolution at some query complexity cost |

---

## 7. Setup & Configuration

Each service's own datasource configuration points to its own private database.

**yaml**

```yaml
spring: application: name: inventory-service datasource: url: jdbc:postgresql://localhost:5432/inventory_db username: inventory_user
```

This exact configuration connects inventory-service to its own private database accessible only to this service.

---

## 8. Basic Implementation

A different service fetches inventory data through an explicit API call rather than any direct query.

**java**

```java
@Service
public class OrderService { private final RestClient restClient; public boolean checkStock(String productId) { return restClient.get().uri("http://inventory-service/inventory/{id}", productId).retrieve().body(InventoryResponse.class).isAvailable(); }
}
```

This exact call fetches inventory data through a network request rather than ever touching inventory-service's own database directly.

---

## 9. Advanced Concepts

Choosing a shared database versus database per service dramatically affects true independence.

### 9.1 Shared Database

A shared database across services seems easier short term but creates hidden coupling and blocks independent schema changes.

### 9.2 Database Per Service

Database per service instead enables genuine independent evolution at some query complexity cost.

![Shared database across services seeming easier short term but creating hidden coupling and blocking independent schema changes compared to database per service instead enabling genuine independent evolution at some query complexity cost](../images/spring-boot-microservices-a-to-z-database-per-service/1788162628112-419275026.png)

---

## 10. Practical / Real-World Usage

Inventory service owning its own Postgres schema shows exactly how this discipline pays off.

- Inventory service owns its own Postgres schema
- Order service never queries that schema directly
- The inventory team changes its schema freely without breaking orders
- No cross team coordination is needed for internal schema changes

![Inventory service owning its own postgres schema with order service never querying that schema directly so inventory team changes its schema freely without breaking orders](../images/spring-boot-microservices-a-to-z-database-per-service/1788162628731-741974817.png)

---

## 11. Error Handling & Troubleshooting

Most database per service related issues trace back to a shared database dependency that slipped in.

| Problem | Likely Cause | Fix |
|---|---|---|
| A schema change breaks an unrelated service | Another service is querying the database directly instead of through the API | Migrate the offending access path to use the owning service's API |
| Two services cannot be deployed independently | They still share the exact same database instance | Split the database instance per service |
| Cross service queries are slow or complex | Data that used to be joined in one database now requires multiple API calls | Accept the tradeoff or introduce a read model optimized for that query |
| A migration accidentally affects another team's data | Database access controls were never enforced | Enforce network level access controls preventing cross service database access |

> **Note**
> 
> A shared database is one of the most common sources of hidden coupling undermining an otherwise well designed microservices architecture.

---

## 12. Testing Performance & Security

### Testing

Verify no service ever issues a direct database query against another service's schema.

### Performance

Cross service queries through an API are slower than an equivalent database join would have been.

### Security

Enforcing network level access controls prevents any service from bypassing an API to reach another's database directly.

---

## 13. Best Practices

- Give every service its own private database or schema
- Enforce network level access controls preventing cross service database access
- Expose data only through a well defined public API
- Accept added query complexity as a genuine tradeoff for true independence
- Audit regularly for any shared database dependency that has slipped in

### Key Takeaway

1. Database per service extends ownership from code to data
2. Other services must access data only through an API never direct SQL
3. A shared database creates hidden coupling that undermines independence
4. This discipline is essential to realizing true microservices independence

