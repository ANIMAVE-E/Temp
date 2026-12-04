# Reactive Database Access

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-reactive-database-access

*Reactive database access means every database call returns a Mono or Flux instead of blocking the calling thread while waiting on a query.*

![A service layer calling a ReactiveCrudRepository backed by a non blocking driver connected to a database delivering results as Mono or Flux](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503198718-398115277.png)

---

## 1. What is Reactive Database Access?

Reactive database access uses a driver built from the ground up to be non blocking rather than wrapping a traditional blocking JDBC driver.

A reactive repository method returns Mono for a single record or Flux for multiple records instead of returning them directly.

This applies across relational databases through R2DBC document databases through reactive MongoDB drivers and other stores with their own reactive clients.

> 💡 **Definition**
> 
> Reactive database access is a data access pattern where every database operation is non blocking end to end backed by a driver purpose built for asynchronous IO. A ReactiveCrudRepository method returns Mono or Flux instead of a plain entity or list. This keeps the entire call stack from controller to database non blocking with no hidden blocking layer.

---

## 2. Why Reactive Database Access Matters

A reactive controller calling a traditional JDBC repository still blocks a thread the instant that repository call executes.

The database layer is frequently the slowest part of a request so leaving it blocking undermines most of the concurrency benefit WebFlux otherwise provides.

### What Reactive Database Access Provides

- A truly non blocking path from controller through data access to the database
- Higher achievable concurrency for read and write heavy services
- Natural streaming of large result sets through Flux instead of loading them fully first
- Consistency with the same reactive programming model used throughout the rest of the application

---

## 3. Analogy: The Drive Through Window

A drive through order is placed at the speaker. The car moves on and food is ready when it arrives at the next window.

> 💡 **Analogy**
> 
> A drive through does not make a car sit parked at the speaker until food is cooked. The order is placed the car moves forward and the food is ready by the time it reaches the pickup window. Reactive database access works the same way. A query is issued and the calling thread moves on to other work while the database prepares the result.

![A drive through order placed at the speaker with the car moving to the next window where food is ready on arrival](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503199829-640529665.png)

---

## 4. Core Concepts

The fundamental difference between a traditional and a reactive database driver comes down to what happens to the calling thread.

### 4.1 Traditional JDBC Drivers

A JDBC driver blocks the calling thread for the entire duration of every query regardless of what framework sits on top of it.

### 4.2 Reactive Drivers

A reactive driver frees the calling thread immediately and delivers results asynchronously through a Mono or Flux once the query completes.

![A database driver kind split between a traditional JDBC driver blocking the calling thread and a reactive driver freeing the calling thread](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503200754-92011549.png)

---

## 5. How It Works

A reactive repository call follows a consistent non blocking cycle from query to result.

1. A repository method is called returning a Mono or Flux immediately
2. The underlying reactive driver issues a non blocking query to the database
3. The calling thread returns to its pool instead of waiting for the query
4. Once the result arrives it is emitted through the Mono or Flux for downstream operators to process

![A repository method calling a non blocking query with the calling thread returning to the pool and the result later emitted through Mono or Flux for downstream processing](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503202107-419990644.png)

---

## 6. Architecture & Components

Different types of data stores each provide their own reactive driver following the same overall pattern.

- R2DBC providing reactive access to relational databases such as PostgreSQL and MySQL
- Reactive MongoDB drivers providing non blocking access to document data
- Reactive Redis clients providing non blocking access to key value data
- Spring Data's ReactiveCrudRepository abstraction shared across all of these stores

| Store Type | Reactive Access Technology |
|---|---|
| Relational database | R2DBC |
| Document database | Reactive MongoDB driver |
| Key value store | Reactive Redis client |

---

## 7. Setup & Configuration

A reactive MongoDB repository needs only its dedicated starter dependency to work with Spring Data's reactive abstraction.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-mongodb-reactive</artifactId>
</dependency>
```

No traditional blocking driver should be present alongside this dependency in a service meant to stay fully reactive.

---

## 8. Basic Implementation

A repository interface extending ReactiveCrudRepository provides reactive query methods with no implementation code required.

**java**

```java
public interface ProductRepository extends ReactiveCrudRepository<Product, String> {
    Flux<Product> findByCategory(String category);
}
```

A service method chains a repository call directly into a reactive pipeline.

**java**

```java
public Flux<ProductResponse> getProductsByCategory(String category) {
    return productRepository.findByCategory(category)
        .map(product -> new ProductResponse(product.getId(), product.getName()));
}
```

---

## 9. Advanced Concepts

Choosing the right reactive store technology depends on what shape of data the service needs most.

### 9.1 Relational Versus Non Relational Reactive Access

R2DBC brings reactive access to relational data with strong schema guarantees while a reactive document store trades some of that structure for schema flexibility.

### 9.2 Streaming Large Result Sets

A Flux returned from a reactive repository can stream a large result set directly to the client without ever materializing the full set in memory.

![A relational database using an R2DBC driver a document database using a reactive MongoDB driver and a key value store using a reactive Redis driver all sharing the same reactive programming model](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503203247-644083482.png)

---

## 10. Practical / Real-World Usage

A product catalog service shows reactive database access sustaining high concurrent read volume smoothly.

- The catalog service handles a high volume of concurrent read requests
- It uses ReactiveMongoRepository for all of its data access
- No thread is tied up per query regardless of how many run concurrently
- The service scales smoothly under load using a small fixed thread pool

![A product catalog service with high read volume using ReactiveMongoRepository with no thread tied up per query scaling smoothly under load](../images/spring-boot-microservices-a-to-z-reactive-database-access/1788503204257-463164535.png)

---

## 11. Error Handling & Troubleshooting

Reactive database bugs usually come from a blocking driver hiding behind a reactive looking repository interface.

| Problem | Likely Cause | Fix |
|---|---|---|
| Throughput does not improve despite using WebFlux | A traditional JDBC repository still backs the data access layer | Replace the blocking driver with R2DBC or another truly reactive driver |
| Repository methods return null instead of a Mono | A repository accidentally extends a blocking CrudRepository instead of the reactive variant | Extend ReactiveCrudRepository or the store specific reactive repository interface |
| Large result sets consume excessive memory | A Flux result is collected into a list before being returned | Stream the Flux directly to the client instead of collecting it fully first |
| Transactions behave unexpectedly across reactive calls | Thread local transaction context does not propagate across reactive operator boundaries | Use reactive transaction management designed for the non blocking execution model |

> **Note**
> 
> A repository interface name alone does not guarantee reactive behavior. Confirm it truly extends a reactive repository interface backed by a non blocking driver.

---

## 12. Testing Performance & Security

### Testing

Use an embedded or containerized test database alongside StepVerifier to test reactive repository methods without mocking the driver itself.

### Performance

Reactive database access pays off most for read or write heavy services under high concurrency rather than low traffic internal tools.

### Security

Parameterized queries and proper escaping remain just as important in a reactive repository as they are in a traditional blocking one.

---

## 13. Best Practices

- Use a truly reactive driver for every data store a WebFlux application depends on
- Stream large result sets through Flux rather than collecting them into memory first
- Extend the correct reactive repository interface for the specific store in use
- Test reactive repositories against a real or containerized database rather than mocks alone
- Audit the full call chain periodically for an accidentally reintroduced blocking driver

### Key Takeaway

1. Reactive database access uses purpose built non blocking drivers instead of traditional JDBC
2. ReactiveCrudRepository methods return Mono or Flux keeping the data layer non blocking
3. Different store types such as relational document and key value all offer their own reactive drivers
4. A hidden blocking driver anywhere in the data layer undermines the whole reactive application's benefit

