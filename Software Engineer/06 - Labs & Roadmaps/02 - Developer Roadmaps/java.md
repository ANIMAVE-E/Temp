# Java

*skill roadmap* · about 260 hours · Languages / Platforms

> Step by step guide to becoming a Java developer in 2026

Source: https://roadmap.algorithmxlr8.io/java

Java is a mature, statically typed language that runs on the JVM. It powers enterprise backends, Android apps, big data tools and large scale services, and it has one of the biggest ecosystems in the industry.
This roadmap takes you through the language, the standard library, build tools, testing and the frameworks used at work. Modern Java is far more concise than the version many older tutorials show, so use current resources.

## 1. Getting Started

### Overview

Understand the Java platform and set up a working environment.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

- *official*: [Dev.java](https://dev.java/)
- *official*: [Oracle Java Tutorials](https://docs.oracle.com/javase/tutorial/)
- *article*: [Java (programming language)](https://en.wikipedia.org/wiki/Java_(programming_language))

### JDK, JRE and JVM

The JDK has the tools to build, the JVM runs bytecode and the JRE bundles what is needed to run.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/jdk-jre-jvm

- *article*: [Java virtual machine](https://en.wikipedia.org/wiki/Java_virtual_machine)

### Installing a JDK

Pick a distribution like Temurin or Oracle OpenJDK and set JAVA_HOME.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/installing-java

- *official*: [Adoptium Temurin](https://adoptium.net/)

### IDE

IntelliJ IDEA or VS Code with Java extensions.

### First program

Write, compile with javac and run with java.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/writing-first-program

### JShell

A REPL for trying ideas quickly.

## 2. Language Basics

### Overview *(rec)*

Syntax and building blocks. Java is strict, which helps you learn good habits.

Lesson: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/how-java-works

- *official*: [Learning the Java Language](https://docs.oracle.com/javase/tutorial/java/index.html)

### Variables and primitives

int, long, double, boolean, char and friends.

Lesson: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/primitive-data-types

### Operators

Arithmetic, comparison, logical and bitwise.

Lesson: https://algorithmxlr8.io/languages/java/module-3-operators/arithmetic-operators

### Control flow

if, switch expressions, loops and break.

Lesson: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/if-else

### Strings

Immutability, StringBuilder and text blocks.

Lesson: https://algorithmxlr8.io/languages/java/module-9-strings/string-basics

### Arrays

Fixed size typed arrays and multi dimensional arrays.

Lesson: https://algorithmxlr8.io/languages/java/module-8-arrays/one-dimensional-arrays

### var keyword

Local type inference when the type is obvious.

### Methods

Parameters, return values, overloading and varargs.

Lesson: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/creating-methods

## 3. Object Oriented Programming

### Overview *(rec)*

Java is built around classes and objects.

Lesson: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/classes-and-objects

- *official*: [Classes and Objects](https://docs.oracle.com/javase/tutorial/java/javaOO/index.html)

### Classes and objects

Fields, constructors and methods.

Lesson: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/classes-and-objects

### Inheritance

extends, super and method overriding.

Lesson: https://algorithmxlr8.io/lld/inheritance

### Polymorphism

Treat different types through one interface.

Lesson: https://algorithmxlr8.io/lld/polymorphism

### Encapsulation

Hide state behind access modifiers.

Lesson: https://algorithmxlr8.io/lld/encapsulation

### Interfaces

Contracts, default methods and static methods.

Lesson: https://algorithmxlr8.io/lld/interfaces

### Abstract classes

Shared base behavior with required parts.

Lesson: https://algorithmxlr8.io/lld/abstract-classes

### Records

Compact immutable data carriers.

Lesson: https://algorithmxlr8.io/languages/java/module-25-advanced-java/records

### Enums

Type safe constants with behavior.

Lesson: https://algorithmxlr8.io/lld/enums

### Sealed classes

Control which types may extend a type.

Lesson: https://algorithmxlr8.io/languages/java/module-25-advanced-java/sealed-classes

### More

#### checkpoint

Checkpoint: OOP Foundations. You can model a small domain with classes, interfaces and records.

## 4. Generics and Collections

### Overview *(rec)*

Store and process groups of objects with the Collections Framework.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/collections-class

- *official*: [Collections Trail](https://docs.oracle.com/javase/tutorial/collections/index.html)

### Generics

Type safe containers and methods, wildcards and bounds.

Lesson: https://algorithmxlr8.io/languages/java/module-13-generics/generic-classes

### List and ArrayList

Ordered collections and when to use LinkedList.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/arraylist

### Set and HashSet

Unique elements and ordered variants like TreeSet.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/hashset

### Map and HashMap

Key value storage, plus LinkedHashMap and TreeMap.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/hashmap

### Queue and Deque

ArrayDeque, PriorityQueue and BlockingQueue.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/arraydeque

### equals and hashCode

The contract that makes hash collections work.

### Comparable and Comparator

Sort objects by natural or custom order.

Lesson: https://algorithmxlr8.io/languages/java/module-12-collections-framework/comparator

### Immutable collections

List.of, Map.of and unmodifiable views.

## 5. Functional Features

### Overview *(rec)*

Lambdas and streams make Java code short and expressive.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/functional-interfaces

- *official*: [Lambda Expressions](https://docs.oracle.com/javase/tutorial/java/javaOO/lambdaexpressions.html)

### Lambdas

Inline implementations of functional interfaces.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/lambda-expressions

### Functional interfaces

Function, Predicate, Supplier and Consumer.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/functional-interfaces

### Streams API

Filter, map and reduce collections in pipelines.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/stream-api

### Collectors

Group, partition and join stream results.

### Optional

Represent a missing value explicitly.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/optional

### Method references

A short form of simple lambdas.

Lesson: https://algorithmxlr8.io/languages/java/module-14-java-8-features/method-references

### Pattern matching

Switch and instanceof patterns for cleaner branching.

Lesson: https://algorithmxlr8.io/languages/java/module-25-advanced-java/pattern-matching

## 6. Exceptions and I/O

### Overview *(rec)*

Handle failure and talk to files and streams.

Lesson: https://algorithmxlr8.io/languages/java/module-10-exception-handling/exception-hierarchy

- *official*: [Exceptions](https://docs.oracle.com/javase/tutorial/essential/exceptions/index.html)

### Checked and unchecked

Know the difference and when to use each.

Lesson: https://algorithmxlr8.io/languages/java/module-10-exception-handling/checked-vs-unchecked-exceptions

### try with resources

Close resources automatically.

Lesson: https://algorithmxlr8.io/languages/java/module-10-exception-handling/try-catch

### Custom exceptions

Carry meaningful information.

Lesson: https://algorithmxlr8.io/languages/java/module-10-exception-handling/custom-exceptions

### Files and NIO

Path, Files and channels.

Lesson: https://algorithmxlr8.io/languages/java/module-16-file-handling/nio-package

- *official*: [Basic I/O](https://docs.oracle.com/javase/tutorial/essential/io/index.html)

### Serialization

Convert objects to bytes and why JSON is usually better.

Lesson: https://algorithmxlr8.io/languages/java/module-16-file-handling/serialization

### Logging

SLF4J with Logback or Log4j.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-logging-fundamentals

- *official*: [SLF4J](https://www.slf4j.org/)

## 7. Concurrency

### Overview *(rec)*

Do many things at once without corrupting data.

Lesson: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

- *official*: [Concurrency Trail](https://docs.oracle.com/javase/tutorial/essential/concurrency/index.html)

### Threads

Create and manage threads, and understand the Java memory model.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/threads

### Synchronization

synchronized, volatile and locks.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/synchronization

### Executors

Thread pools instead of raw threads.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/executor-service

### CompletableFuture

Compose async work.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/completablefuture

### Concurrent collections

ConcurrentHashMap and friends.

Lesson: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/concurrent-collections

### Virtual threads

Lightweight threads for scalable blocking code.

Lesson: https://algorithmxlr8.io/concurrency/java-virtual-threads

- *official*: [JEP 444](https://openjdk.org/jeps/444)

### Structured concurrency

Treat related tasks as one unit of work.

### More

#### checkpoint

Checkpoint: Solid Core Java. You can write correct, concurrent code using collections, streams and the standard library.

## 8. Build Tools

### Overview *(rec)*

Compile, test and package projects reliably.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/maven-basics

### Maven

Convention driven builds with pom.xml.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/maven-basics

- *official*: [Apache Maven](https://maven.apache.org/)

### Gradle *(alt)*

Flexible builds with Kotlin or Groovy scripts.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/gradle-basics

- *official*: [Gradle](https://gradle.org/)

### Dependency management

Versions, scopes and Maven Central.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/dependency-management

### Project structure

Source folders, modules and packages.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/project-structure

### Java modules

The module system for strong encapsulation.

Lesson: https://algorithmxlr8.io/languages/java/module-25-advanced-java/modules-system

### Packaging

JAR files and runnable archives.

Lesson: https://algorithmxlr8.io/languages/java/module-23-build-tools/packaging-jar

## 9. Testing

### Overview *(rec)*

Automated tests keep refactors safe.

Lesson: https://algorithmxlr8.io/languages/java/module-24-testing/unit-testing-best-practices

### JUnit 5

The standard test framework.

Lesson: https://algorithmxlr8.io/languages/java/module-24-testing/junit

- *official*: [JUnit](https://junit.org/)

### Mockito

Mock collaborators in unit tests.

Lesson: https://algorithmxlr8.io/languages/java/module-24-testing/mockito-basics

- *official*: [Mockito](https://site.mockito.org/)

### AssertJ

Readable fluent assertions.

Lesson: https://algorithmxlr8.io/languages/java/module-24-testing/assertions

### Testcontainers

Run real databases in tests.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-testcontainers

- *official*: [Testcontainers](https://testcontainers.com/)

### Code coverage

JaCoCo shows what tests touch.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-test-coverage

### TDD

Write tests first when it helps.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

## 10. Databases

### Overview *(rec)*

Most Java applications persist data.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jdbc-vs-jpa

### JDBC

The low level API for SQL databases.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jdbc-fundamentals

- *official*: [JDBC Basics](https://docs.oracle.com/javase/tutorial/jdbc/basics/index.html)

### SQL

Learn queries, joins and indexes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

### JPA and Hibernate

Map objects to tables.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-jpa

- *official*: [Hibernate](https://hibernate.org/orm/)

### Connection pooling

HikariCP reuses connections.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-connection-pooling

### Migrations

Flyway or Liquibase version your schema.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-why-database-migration

- *official*: [Flyway](https://flywaydb.org/)

### jOOQ and MyBatis

Alternatives to full ORMs.

## 11. Spring Boot

### Overview *(rec)*

The most popular framework for Java backends.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-boot

- *official*: [Spring Boot](https://spring.io/projects/spring-boot)

### Dependency injection

Let the container wire components.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-dependency-injection

### REST controllers

Build JSON APIs with annotations.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-restcontroller

### Spring Data

Repositories with little boilerplate.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-spring-data-jpa

### Spring Security

Authentication and authorization.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-spring-security

### Configuration

Profiles and properties files.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-configuration

### Actuator

Health checks and metrics.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-is-actuator

### Quarkus and Micronaut *(alt)*

Fast starting cloud native alternatives.

- *official*: [Quarkus](https://quarkus.io/)

## 12. Design and Architecture

### Overview *(rec)*

Write code that stays maintainable.

Lesson: https://algorithmxlr8.io/lld/what-is-lld

### SOLID principles

Five guidelines for flexible object oriented design.

Lesson: https://algorithmxlr8.io/lld/srp

- *article*: [SOLID](https://en.wikipedia.org/wiki/SOLID)

### Design patterns

Factory, builder, strategy, observer and more.

Lesson: https://algorithmxlr8.io/lld/what-are-design-patterns

### Clean code

Naming, small methods and clear intent.

Lesson: https://algorithmxlr8.io/lld/code-readability

### Hexagonal architecture

Keep the domain independent of frameworks.

Lesson: https://algorithmxlr8.io/hld/topic/hexagonal-architecture

### Microservices

Split systems into independent services.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-what-are-microservices

### Event driven design

Kafka and messaging.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-event-driven-microservices

- *official*: [Apache Kafka](https://kafka.apache.org/documentation/)

## 13. Performance and the JVM

### Overview *(rec)*

Understand what the runtime does for you.

Lesson: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jvm-architecture

### Garbage collection

G1, ZGC and how to choose.

Lesson: https://algorithmxlr8.io/languages/java/module-18-memory-management/garbage-collection

- *article*: [Garbage collection](https://en.wikipedia.org/wiki/Garbage_collection_(computer_science))

### Memory model

Heap, stack and metaspace.

Lesson: https://algorithmxlr8.io/languages/java/module-18-memory-management/jvm-memory-model

### Profiling

Use JFR and VisualVM to find bottlenecks.

Lesson: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jvm-tuning-basics

### JIT compilation

How hot code gets optimized.

Lesson: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jit-compiler

### GraalVM

Native images for fast startup.

- *official*: [GraalVM](https://www.graalvm.org/)

### JMH *(opt)*

Microbenchmarking done correctly.

## 14. Deployment

### Overview *(rec)*

Run Java in production.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-use-cases

### Docker

Build small container images.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker

- *official*: [Docker](https://docs.docker.com/)

### CI and CD

Automate builds and tests.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

### Kubernetes

Orchestrate containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes](https://kubernetes.io/docs/)

### Monitoring

Micrometer and Prometheus metrics.

Lesson: https://algorithmxlr8.io/software-engineer/spring/topic/spring-boot-microservices-a-to-z-metrics

### Cloud platforms

AWS, Azure and Google Cloud.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### More

#### checkpoint

Checkpoint: Job Ready Java. You can build, test and deploy a Spring Boot service backed by a database.

## FAQ

**Is Java still worth learning in 2026?**

Yes. Banks, retailers, telecoms and many tech companies run on Java and still hire heavily. The language keeps improving with records, pattern matching and virtual threads.

**Which Java version should I install?**

Install a current long term support release such as Java 21 or newer. LTS versions get years of updates and are what most employers use.

**Should I learn Spring Boot right away?**

Not before the basics. Spend a few months on core Java, collections, streams and concurrency. Then Spring Boot will feel logical instead of magical.

**How is Java different from JavaScript?**

They are unrelated languages that share part of a name. Java is compiled to bytecode and strongly typed. JavaScript is dynamic and mainly runs in browsers and Node.js.

## Related roadmaps

- [spring-boot](spring-boot.md)
- [backend](backend.md)
- [kotlin](kotlin.md)

