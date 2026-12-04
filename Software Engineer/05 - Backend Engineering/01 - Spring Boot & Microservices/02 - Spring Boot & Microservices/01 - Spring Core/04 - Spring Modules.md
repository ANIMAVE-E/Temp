# Spring Modules

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-spring-modules

*Open the dependency list of a real Spring project and you will see several jar names starting with spring dash something. A newcomer often assumes these are all one giant framework bundled together. They are not. Each one is a separate module with its own name its own jar and its own job. Knowing what each of these modules truly contains turns a confusing dependency list into a readable map of exactly what your project can do.*

![A project need leading to picking the right Spring module adding one artifact and getting the feature ready](../images/spring-boot-microservices-a-to-z-spring-modules/1787203836902-260003511.png)

---

## 1. What is Spring Modules?

Spring Modules refers to the individual building blocks the Spring Framework is split into and each one is shipped as its own separate artifact with a name like spring-core spring-web or spring-tx. A full Spring project is really just a combination of the specific modules that project happens to need.

This is different from Spring Architecture which is about the dependency direction between layers. Spring Modules is about the actual inventory and the real list of pieces you can pick from along with what each one physically contains.

Some modules like spring-core and spring-beans are almost always present because nearly everything else in the framework depends on them. Others like spring-webmvc or spring-jms are entirely optional and only show up in a project's dependency list when that specific capability is truly used.

> 💡 **Definition**
> 
> Spring Modules are the separately packaged pieces of the Spring Framework such as spring-core spring-context spring-aop spring-jdbc and spring-web where each module ships as its own artifact covering one specific area of functionality.

---

## 2. Why Do We Need It?

Knowing the module list matters the moment your project throws a ClassNotFoundException for a class you can clearly see in the Spring documentation. The class exists. It is simply sitting inside a module your project never added as a dependency.

It also matters when you are trying to keep an application lean. Some teams accidentally pull in a starter that drags in modules like Web or Security into a service that never needed either and that adds startup time and attack surface for no real benefit.

| Without Knowing The Modules | With Knowing The Modules |
|---|---|
| Guessing which dependency fixes a missing class | Looking up the exact module that class belongs to |
| Copying a large dependency list from another project | Adding only the specific modules a service needs |
| Confused by what a starter really pulls in | Recognising the starter as a bundle of known modules |
| Slow startup from unused modules being scanned | A lean classpath with only relevant modules present |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Toolbox**
> 
> A carpenter does not carry one giant fused tool that does everything. They carry a toolbox with a hammer a drill a wrench and a saw and each one is separate and built for one job. Hanging a picture only calls for the hammer. Building a shelf calls for the drill and the wrench together. Nobody drags the saw out for a job that never needed cutting. Spring modules work exactly the same way. spring-core and spring-beans are the hammer present in nearly every job because almost everything needs basic wiring. spring-web only comes out when you are building something that needs to handle HTTP requests. spring-jdbc only comes out when a database is involved. You reach for exactly the module the current job needs and leave the rest sitting in the box.

![A toolbox of separate tools each used for a different job mirroring how separate Spring modules are picked based on what a project needs](../images/spring-boot-microservices-a-to-z-spring-modules/1787203837148-559529151.png)

---

## 4. Core Concepts

Here is the actual inventory. These are the module groups you will run into constantly across real Spring projects.

### 4.1 spring-core and spring-beans

The absolute foundation. spring-core provides basic utilities used throughout the framework. spring-beans provides the machinery for defining and wiring beans. Almost nothing in Spring works without these two present.

### 4.2 spring-context

Builds directly on spring-beans and gives you ApplicationContext along with support for internationalization event publishing and resource loading.

Most Spring code you write day to day interacts with ApplicationContext indirectly through annotations rather than calling it by name so it is easy to forget it lives inside this specific module until a stack trace points straight at it.

### 4.3 spring-aop

Provides the proxy based aspect oriented programming support that powers features such as declarative transactions and custom method interception.

### 4.4 spring-jdbc and spring-orm

spring-jdbc gives you JdbcTemplate for simplified raw SQL access. spring-orm adds integration with object relational mapping tools such as Hibernate on top of that same foundation.

### 4.5 spring-tx

Provides the transaction management abstraction including the @Transactional annotation and is shared by both JDBC and ORM based data access.

### 4.6 spring-web and spring-webmvc

spring-web provides general web integration utilities. spring-webmvc builds on top of it to give you the full Spring MVC framework used for building controllers and REST APIs.

A project that only exposes a small internal HTTP endpoint sometimes gets away with spring-web alone while anything with real controllers and view resolution needs spring-webmvc too. It is worth checking which of the two a given piece of code needs before assuming both are required.

### 4.7 spring-test

Provides the test specific tools for loading an application context and writing integration tests against real or partial Spring configuration.

![Spring Modules branching out into core beans context aop jdbc orm tx web webmvc and test artifacts](../images/spring-boot-microservices-a-to-z-spring-modules/1787203837269-906388181.png)

---

## 5. How It Works

Picking the right module for a job follows the same short pattern every single time.

1. Identify the feature the project needs to build
2. Look up which Spring module covers that exact capability
3. Add that one artifact to the project's dependency list
4. Use the annotations and classes that module exposes
5. The feature is now available without pulling in anything unrelated

![A feature need leading through identifying the right module adding that artifact using its classes and reaching a working feature](../images/spring-boot-microservices-a-to-z-spring-modules/1787203837329-340522789.png)

---

## 6. Architecture & Components

In a real project you rarely add these raw module artifacts by hand one at a time. Spring Boot starters exist specifically to bundle the modules that are commonly used together into one convenient dependency.

spring-boot-starter-web for example is not a module in its own right. It is a thin wrapper that pulls in spring-web spring-webmvc spring-core and an embedded server such as Tomcat all in one step.

![The spring-boot-starter-web artifact pulling in spring-web spring-webmvc spring-core and an embedded Tomcat server](../images/spring-boot-microservices-a-to-z-spring-modules/1787203837386-974394354.png)

| Starter | Modules It Typically Bundles |
|---|---|
| spring-boot-starter-web | spring-web and spring-webmvc and spring-core and an embedded server |
| spring-boot-starter-data-jpa | spring-orm and spring-jdbc and spring-tx and Hibernate |
| spring-boot-starter-test | spring-test and JUnit and Mockito and AssertJ |
| spring-boot-starter-aop | spring-aop and the AspectJ weaver |

---

## 7. Setup & Configuration

You can always add the raw modules directly if you want fine grained control over exactly what gets included.

**xml**

```xml
<dependency> <groupId>org.springframework</groupId> <artifactId>spring-context</artifactId> <version>6.1.13</version>
</dependency> <dependency> <groupId>org.springframework</groupId> <artifactId>spring-jdbc</artifactId> <version>6.1.13</version>
</dependency>
```

Or you can let a starter bundle several related modules together in one line which is what most Spring Boot projects do in practice.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A tiny service that only needs core wiring pulls in nothing beyond spring-context.

**java**

```java
@Configuration
public class ReportConfig { @Bean public ReportGenerator reportGenerator() { return new ReportGenerator(); }
}
```

The moment that same project needs to read from a database it pulls in spring-jdbc alongside spring-context and nothing else changes about the class that was already working.

**java**

```java
@Repository
public class ReportRepository { private final JdbcTemplate jdbcTemplate; public ReportRepository(JdbcTemplate jdbcTemplate) { this.jdbcTemplate = jdbcTemplate; } public int countReports() { return jdbcTemplate.queryForObject("select count(*) from reports", Integer.class); }
}
```

JdbcTemplate only exists because spring-jdbc is now on the classpath. Nothing about ReportConfig or ReportGenerator had to change to make room for it.

---

## 9. Advanced Concepts

A few extra modules show up once a project grows past the basics.

### 9.1 spring-messaging

Provides abstractions for messaging systems and is the foundation used by WebSocket and STOMP support inside Spring.

### 9.2 spring-websocket

Adds WebSocket protocol support on top of spring-web for building real time bidirectional communication features.

### 9.3 Optional Modules In Microservices

In a microservices setup individual services often carry very different module lists from each other. A gateway service might only need spring-web and spring-webmvc while a data heavy service carries spring-orm and spring-tx instead and each stays as lean as its own job requires.

### 9.4 Module Names Versus Starter Names

A common point of confusion is that a starter and a module rarely share the exact same name. spring-boot-starter-web is a starter name while spring-webmvc is the actual module doing the work underneath it. When reading a stack trace or the Spring source code you will see module names like spring-webmvc rather than starter names so it helps to know both sides of that mapping.

| Starter Name You Add | Module Name You See In Stack Traces |
|---|---|
| spring-boot-starter-web | spring-webmvc |
| spring-boot-starter-data-jpa | spring-orm |
| spring-boot-starter-aop | spring-aop |

---

## 10. Practical / Real-World Usage

Real teams make deliberate module choices based on what each individual service does.

- A batch processing service includes only spring-core spring-beans and spring-context
- A REST API service adds spring-web and spring-webmvc on top of that same base
- A reporting service that reads from a database adds spring-jdbc or spring-orm depending on how it queries data
- A service using scheduled background tasks adds nothing extra since scheduling support already lives in spring-context

![A batch job service using only core beans and context compared to a REST API service that additionally includes web and webmvc](../images/spring-boot-microservices-a-to-z-spring-modules/1787203837451-690631165.png)

This kind of deliberate trimming is not just tidiness for its own sake. A leaner module list is fewer classes to scan fewer transitive dependencies to patch for security issues and a smaller surface area for something to go wrong during an upgrade.

---

## 11. Error Handling & Troubleshooting

Most module related errors follow the exact same shape once you know what to look for.

| Symptom | Likely Missing Module |
|---|---|
| ClassNotFoundException for JdbcTemplate | spring-jdbc is missing from the dependencies |
| ClassNotFoundException for RestController | spring-webmvc or its starter is missing |
| Transactional annotation appears to do nothing | spring-tx or spring-aop is missing |
| Test annotations like SpringBootTest unavailable | spring-test or its starter is missing |

> **Debugging Tip**
> 
> Search the exact class name that failed to load together with the word module on the official Spring documentation site. The documentation lists which artifact every public class belongs to.

### A Habit Worth Building

- Before adding a new dependency check if an existing module already covers the need
- Before removing an old dependency search the codebase for any class that module provides
- Keep a short mental map of the handful of modules a given project relies on

---

## 12. Testing Performance & Security

### 12.1 Testing

spring-test is kept as its own module precisely so test infrastructure never has to be dragged into a production build. Test scoped dependencies stay isolated to the test classpath alone.

### 12.2 Performance

Every module on the classpath adds classes for Spring's component scanning to consider at startup. Trimming the module list to exactly what a service needs is one of the simplest ways to shave real time off startup.

This is exactly why microservice teams tend to care about module hygiene more than monolith teams do. A monolith absorbs a few extra unused modules without much visible cost while a fleet of a hundred small services each carrying the same unused weight adds up fast across an entire deployment.

### 12.3 Security

spring-security-core and related security modules are entirely separate from the base modules covered in this topic which means a service with no authentication requirements never has to carry that weight at all.

---

## 13. Best Practices

- Add modules based on the feature being built rather than copying a dependency list from an unrelated project
- Prefer a starter when the bundled set of modules truly matches what the service needs
- Fall back to individual modules when a starter would pull in more than the service uses
- When a class cannot be found look up its module before guessing at random dependencies
- Periodically review a long running service's dependency list for modules nothing in the code uses anymore

### Key Takeaway

1. Spring is split into separately packaged modules such as core beans context aop jdbc orm tx web and test
2. A project only needs to include the modules that match the features it builds
3. Starters are simply convenient bundles of these same underlying modules grouped for common use cases
4. Knowing the module list turns confusing classpath errors into a quick and specific lookup

