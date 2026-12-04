# Spring Boot

*skill roadmap* · about 180 hours · Frameworks

> Step by step guide to becoming a Spring Boot developer in 2026

Source: https://roadmap.algorithmxlr8.io/spring-boot

Spring Boot is the most widely used framework for building Java backends. It removes most of the setup around Spring by choosing sensible defaults, so you can ship REST APIs, batch jobs and event driven services quickly.
This roadmap targets Spring Boot 3 on a current Java LTS release: records, virtual threads, Jakarta packages, observability and native images. It takes you from Java basics to a service you can deploy and operate.

## 1. Java Foundations

### Overview *(rec)*

Spring is plain Java at heart. A solid base makes everything else easier.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

- *official*: [Dev.java learn](https://dev.java/learn/)

### Core language

Classes, interfaces, records, enums, generics and exceptions.

Lesson: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/classes-and-objects

### Collections and streams

Lists, maps, sets and the stream API for data processing.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/stream-api

- *official*: [Java collections](https://docs.oracle.com/en/java/javase/21/core/collections-framework.html)

### Concurrency

Threads, executors, CompletableFuture and virtual threads.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/executor-service

### Build tools

Maven or Gradle for dependencies, builds and plugins.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/maven-basics

- *official*: [Maven](https://maven.apache.org/)

### Gradle *(alt)*

A flexible build tool with a Kotlin or Groovy DSL.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-gradle-with-spring-boot

- *official*: [Gradle](https://gradle.org/)

### Git

Track changes and collaborate.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git docs](https://git-scm.com/doc)

## 2. Spring Core

### Overview *(rec)*

The container and ideas that everything else is built on.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-framework

- *official*: [Spring Framework](https://docs.spring.io/spring-framework/reference/)

### Inversion of control

The container creates objects and wires them together for you.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-ioc-inversion-of-control

### Beans and dependency injection

Constructor injection is the recommended style.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-dependency-injection

### Application context

Where beans live, how they are scoped and how their lifecycle works.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-spring-container

### Configuration classes

Define beans in Java with Configuration and Bean.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-configuration-classes

### Component scanning

How stereotype annotations are discovered.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-component-scanning

### Profiles

Switch beans and config per environment.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-profiles

### AOP *(opt)*

Cross cutting concerns like logging and transactions through proxies.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-aop

## 3. Spring Boot Basics

### Overview *(rec)*

Boot adds auto configuration, starters and a runnable jar.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-boot

- *official*: [Spring Boot docs](https://docs.spring.io/spring-boot/index.html)

### Spring Initializr

Generate a project with the dependencies you choose.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-spring-initializr

- *official*: [Spring Initializr](https://start.spring.io/)

### Starters

One dependency that brings in a compatible set of libraries.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-starter-dependencies

### Auto configuration

Beans created for you based on the classpath and properties.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-auto-configuration

### Application properties

Use properties or YAML and type safe configuration classes.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-application-properties

### Embedded server

Tomcat by default, with Jetty and Undertow as options.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-embedded-servers

### DevTools and Actuator

Fast restarts in development and health endpoints in production.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-devtools

### More

#### checkpoint

Checkpoint: First service. You can generate, run and configure a Spring Boot app.

## 4. Web and REST

### Overview *(rec)*

Build HTTP APIs with Spring MVC.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-rest-api-design

- *official*: [Spring MVC](https://docs.spring.io/spring-framework/reference/web/webmvc.html)

### Controllers

RestController, RequestMapping and the HTTP method annotations.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-controller

### Request and response handling

Path variables, query params, request bodies and ResponseEntity.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-requestresponse-dtos

### Validation

Bean Validation annotations with the Valid annotation on inputs.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-bean-validation

### Exception handling

ControllerAdvice and ProblemDetail for consistent errors.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-exception-handling

### DTOs and records

Keep API models separate from entities and use records for them.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-dtos

### API documentation

Generate OpenAPI docs with springdoc.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-api-documentation

- *official*: [springdoc](https://springdoc.org/)

### HATEOAS *(opt)*

Hypermedia links in REST responses.

### Declarative HTTP clients *(opt)*

Call other services with RestClient and HTTP interfaces.

## 5. Data Access

### Overview *(rec)*

Persist data with SQL databases.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jdbc-vs-jpa

- *official*: [Spring Data](https://spring.io/projects/spring-data)

### Spring Data JPA

Repositories with derived queries on top of Hibernate.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-spring-data-jpa

- *official*: [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/)

### Entities and relations

One to many, many to many, lazy loading and the N plus one problem.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-one-to-many

### Transactions

The Transactional annotation, propagation and isolation.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-transactions

### JDBC and JdbcClient

Direct SQL when JPA is too much.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jdbc-fundamentals

### jOOQ *(alt)*

Type safe SQL generated from your schema.

- *official*: [jOOQ](https://www.jooq.org/)

### Flyway and Liquibase

Version your database schema.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-flyway

- *official*: [Flyway](https://flywaydb.org/)

### Connection pooling

Tune HikariCP for load.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-connection-pooling

### Testcontainers *(opt)*

Run a real database in tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-testcontainers

- *official*: [Testcontainers](https://testcontainers.com/)

## 6. Other Data Stores

### Overview *(rec)*

Pick the right store for the job.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

### PostgreSQL

The usual first choice.

- *official*: [PostgreSQL](https://www.postgresql.org/docs/)

### Redis

Caching, sessions and rate limiting.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-redis-fundamentals

- *official*: [Spring Data Redis](https://docs.spring.io/spring-data/redis/reference/)

### MongoDB

Document storage with Spring Data MongoDB.

- *official*: [Spring Data MongoDB](https://docs.spring.io/spring-data/mongodb/reference/)

### Elasticsearch

Full text search and analytics.

### Caching abstraction *(opt)*

The Cacheable annotation with Caffeine or Redis.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-cache-abstraction

## 7. Security

### Overview *(rec)*

Spring Security protects your endpoints.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-security

- *official*: [Spring Security](https://docs.spring.io/spring-security/reference/)

### Authentication basics

Filters, the security context and user details.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-authentication

### Authorization

Role and method level rules.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-authorization

### JWT and OAuth2

Resource server setup and login with an identity provider.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jwt-vs-oauth2

- *official*: [OAuth 2.0](https://oauth.net/2/)

### CORS and CSRF

Configure them intentionally.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-cors

### Password encoding

Use bcrypt or argon2.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-bcrypt

### Keycloak *(opt)*

A self hosted identity server.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-authorization-server

- *official*: [Keycloak](https://www.keycloak.org/)

## 8. Testing

### Overview *(rec)*

Test at every layer.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-unit-testing

- *official*: [Spring Boot testing](https://docs.spring.io/spring-boot/reference/testing/index.html)

### JUnit 5 and Mockito

Unit tests and mocks.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-junit-5

- *official*: [JUnit](https://junit.org/junit5/)

### Slice tests

WebMvcTest and DataJpaTest load only part of the context.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-slice

### SpringBootTest

Full context integration tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-springboottest

### MockMvc and WebTestClient

Call endpoints in tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-mockmvc

### AssertJ

Readable assertions.

- *official*: [AssertJ](https://assertj.github.io/doc/)

### Contract testing *(opt)*

Pact or Spring Cloud Contract between services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-contract-testing

### More

#### checkpoint

Checkpoint: Secure tested API. You can build a database backed REST API with auth and tests.

## 9. Messaging and Async

### Overview *(rec)*

Decouple services and run background work.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-messaging

### Spring Events

In process events and listeners.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-application-events

### Scheduling

Scheduled and Async annotations with proper thread pools.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-task-scheduling

### Apache Kafka

Event streaming with Spring for Apache Kafka.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-kafka-fundamentals

- *official*: [Spring Kafka](https://docs.spring.io/spring-kafka/reference/)

### RabbitMQ

Queues with Spring AMQP.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-rabbitmq-fundamentals

- *official*: [Spring AMQP](https://docs.spring.io/spring-amqp/reference/)

### Spring Batch

Large scale batch processing.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-batch-processing

- *official*: [Spring Batch](https://spring.io/projects/spring-batch)

### Virtual threads *(opt)*

Enable them for simple scalable blocking code.

Lesson: https://algorithmxlr8.io/concurrency/java-virtual-threads

## 10. Reactive and Modern Java

### Overview *(rec)*

Know when to go beyond blocking.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-reactive-programming

### WebFlux

A reactive web stack on Netty.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-webflux

- *official*: [Spring WebFlux](https://docs.spring.io/spring-framework/reference/web/webflux.html)

### Project Reactor

Mono and Flux for reactive streams.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-reactive-streams

- *official*: [Project Reactor](https://projectreactor.io/)

### R2DBC

Reactive database access.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-r2dbc

### Kotlin with Spring *(opt)*

Coroutines and concise code on the same stack.

- *official*: [Spring and Kotlin](https://docs.spring.io/spring-framework/reference/languages/kotlin.html)

## 11. Microservices

### Overview *(rec)*

Split large systems into services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-are-microservices

- *article*: [Microservices](https://en.wikipedia.org/wiki/Microservices)

### Service design

Boundaries, APIs and data ownership.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-creating-independent-spring-boot-services

### Spring Cloud

Config, discovery and gateway building blocks.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-cloud

- *official*: [Spring Cloud](https://spring.io/projects/spring-cloud)

### API gateway

A single entry point with routing and rate limits.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-api-gateway

### Resilience

Timeouts, retries and circuit breakers with Resilience4j.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-resilience4j

- *official*: [Resilience4j](https://resilience4j.readme.io/)

### Distributed tracing

Follow a request across services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-why-distributed-tracing

### Modular monolith *(opt)*

Spring Modulith keeps one deployable with clear boundaries.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-modular-monolith

- *official*: [Spring Modulith](https://spring.io/projects/spring-modulith)

## 12. Observability

### Overview *(rec)*

See what your service is doing.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-why-distributed-tracing

- *official*: [Actuator](https://docs.spring.io/spring-boot/reference/actuator/index.html)

### Logging

SLF4J with structured JSON logs.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-logging-fundamentals

### Metrics

Micrometer metrics sent to Prometheus.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-metrics

- *official*: [Micrometer](https://micrometer.io/)

### Tracing

OpenTelemetry integration.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/)

### Health and readiness

Probes for Kubernetes.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-health-checks

### Grafana dashboards *(opt)*

Visualize metrics and alerts.

- *official*: [Grafana](https://grafana.com/docs/)

## 13. Packaging and Deployment

### Overview *(rec)*

Get it running anywhere.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-independent-deployment

### Executable jars

Build a fat jar and run it with java.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/packaging-jar

### Docker images

Layered images with buildpacks or Jib.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker

- *official*: [Docker docs](https://docs.docker.com/)

### GraalVM native images

Fast startup and low memory with ahead of time compilation.

- *official*: [GraalVM](https://www.graalvm.org/)

### Kubernetes

Deploy and scale containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes](https://kubernetes.io/docs/home/)

### CI and CD

Build, test and deploy with GitHub Actions or Jenkins.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

### Cloud platforms *(opt)*

AWS, Azure or Google Cloud.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### More

#### checkpoint

Checkpoint: Production Spring. You can build, observe and deploy a Spring Boot service.

## FAQ

**How much Java do I need first?**

You should be comfortable with classes, interfaces, generics, collections, streams, lambdas and exceptions. Spring uses these ideas constantly and will feel like magic without them.

**Spring or Spring Boot?**

Spring is the core framework with dependency injection and many modules. Spring Boot sits on top and auto configures it. Learn Boot, but spend time understanding the core ideas behind it.

**Maven or Gradle?**

Both are fine and well supported. Maven is more common in enterprise teams and simpler to read. Gradle is faster and more flexible. Pick the one your team uses.

**Do virtual threads change how I write Spring apps?**

Mostly they let you keep simple blocking code and still handle many concurrent requests. You can enable them with one property on recent versions. Reactive programming is now needed less often.

## Related roadmaps

- [java](java.md)
- [backend](backend.md)
- [system-design](system-design.md)

