# What is Spring Boot

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-what-is-spring-boot

*Every topic so far in this course from beans and dependency injection through every conditional annotation quietly assumed Spring Boot was already running underneath. This module finally steps back and explains exactly what Spring Boot is and why it exists on top of the plain Spring Framework.*

![Plain Spring Framework requiring every bean to be wired manually compared to Spring Boot auto configuring sensible defaults](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477318-169682635.png)

---

## 1. What is Spring Boot?

Spring Boot is an opinionated framework built directly on top of the core Spring Framework that removes most of the manual configuration a plain Spring project used to require.

It never replaces anything covered earlier in this course since every bean every dependency injection concept and every conditional annotation already learned still works exactly the same way underneath Spring Boot.

A brand new project running a working REST endpoint within minutes of adding one starter dependency is a realistic picture of Spring Boot used well.

Nothing about that endpoint required installing a separate server or writing any XML configuration file by hand.

> 💡 **Definition**
> 
> Spring Boot is an opinionated framework built on top of the core Spring Framework that removes most manual configuration through auto configuration starters and an embedded server.

---

## 2. Why Do We Need It?

A plain Spring project historically needed a great deal of manual setup before a single line of business logic could even run.

Much of that setup repeated itself nearly identically across every single project a team started making it an obvious target for automation.

### 2.1 What Spring Boot Makes Possible

- Starting a new project with sensible defaults already configured
- Running a full web application without installing a separate server
- Adding one dependency to gain an entire related set of capabilities at once
- Overriding any default the moment a project's needs truly differ

### 2.2 What Would Be Lost Without It

Without Spring Boot every project would need to manually wire the same repetitive configuration that nearly every Spring application ends up needing anyway.

| Without Spring Boot | With Spring Boot |
|---|---|
| Every bean and setting is wired manually from scratch | Sensible defaults are already configured through auto configuration |
| A separate server must be installed and configured | An embedded server ships ready to run inside the application itself |
| Related dependencies must be found and versioned individually | A single starter bundles a coherent set of related dependencies |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Fully Furnished Apartment You Can Still Rearrange**
> 
> Renting a completely empty apartment shell means buying and arranging every single piece of furniture from scratch before it feels like home. A fully furnished apartment instead already has a bed a sofa and a table in place the moment the tenant walks in ready to live in immediately while still letting that tenant swap out any piece they personally do not like. Spring Boot gives a developer this exact same fully furnished experience. Plain Spring hands over an empty apartment shell where every bean must be arranged by hand while Spring Boot moves in with sensible defaults already placed letting a developer override any single piece the moment their project truly needs something different.

![An empty apartment shell requiring every piece of furniture to be bought compared to a fully furnished apartment already ready to move into while still letting the tenant swap out any piece](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477686-280833548.png)

---

## 4. Core Concepts

A handful of ideas explain exactly what makes Spring Boot different from the plain Spring Framework underneath it.

### 4.1 Built On Top Of Spring Not A Replacement

Spring Boot never replaces the core Spring Framework it simply layers convenience on top of the exact same ApplicationContext and dependency injection.

### 4.2 Auto Configuration Guesses Sensible Beans

Based on whatever libraries sit on the classpath Spring Boot automatically registers a set of sensible bean defaults without requiring any manual configuration.

### 4.3 Starters Bundle Common Dependency Sets

A single starter dependency pulls in a coherent related group of libraries together rather than requiring each one to be found and versioned separately.

### 4.4 An Embedded Server Ships Inside The Jar

A Spring Boot web application packages its own server directly inside the runnable jar removing the need to install and configure a separate server.

### 4.5 Production Ready Features Come Included

Beyond just starting up quickly Spring Boot also bundles production ready capabilities such as health checks and metrics that a later module in this course covers in full.

![Built on top of Spring not a replacement auto configuration guessing sensible beans starters bundling common dependency sets and an embedded server shipping inside the jar as the core ideas behind Spring Boot](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477761-171695862.png)

---

## 5. How It Works

A short sequence explains exactly how Spring Boot turns one added dependency into a fully working application.

1. A developer adds one starter dependency to the project
2. Auto configuration classes scan the classpath during startup
3. Sensible beans get created automatically based on what was found
4. A developer can still override any of those beans by defining their own

![A developer adding one starter dependency auto configuration classes scanning the classpath sensible beans being created automatically and a developer still able to override any bean](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477836-862043225.png)

---

## 6. Architecture & Components

A single class with one annotation is often all it takes to start a complete Spring Boot application.

**java**

```java
@SpringBootApplication
public class OrdersServiceApplication { public static void main(String[] args) { SpringApplication.run(OrdersServiceApplication.class, args); }
}
```

This one short class already wires up component scanning auto configuration and an embedded server without a single extra line of manual setup.

**bash**

```bash
java -jar orders-service.jar
```

Running the packaged jar this way starts the entire application including its embedded server with nothing else needed on the target machine.

---

## 7. Setup & Configuration

Adding a web starter dependency is usually the very first step toward a running Spring Boot application.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

This single dependency alone brings in an embedded Tomcat server the Spring MVC framework and JSON support all configured and ready to use together.

A developer never needs to manually wire any of these three pieces together since the starter and its auto configuration already handle that entirely.

This zero installation experience is especially valuable for a developer setting up a project on a brand new machine for the first time.

---

## 8. Basic Implementation

A minimal REST controller shows exactly how little code stands between adding that dependency and a working endpoint.

**java**

```java
@RestController
public class HealthController { @GetMapping("/health") public String health() { return "OK"; }
}
```

Running the application with this controller present already serves a working endpoint on the embedded server without any additional wiring.

A developer coming from a plain Spring background often finds this moment the clearest demonstration of exactly what Spring Boot removes.

A gradual migration to these conventions lets a team capture Spring Boot's benefits without needing to rewrite an entire existing codebase at once.

---

## 9. Advanced Concepts

Two points prevent Spring Boot from feeling like unexplainable magic once its inner workings are understood.

### 9.1 Spring Boot Is Not A Separate Framework

Every bean Spring Boot auto configures still lives inside the exact same ApplicationContext and gets wired through the exact same dependency injection earlier in this course.

![Spring Boot not being a separate framework running on the exact same ApplicationContext and dependency injection compared to its auto configuration magic really being the conditional annotations covered in Module Two](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477907-154982426.png)

### 9.2 Auto Configuration Is Really Conditional Annotations

Every default bean Spring Boot appears to conjure automatically is really just a Bean method guarded by ConditionalOnClass ConditionalOnMissingBean and the other conditional annotations.

Understanding this connection turns what once looked like unexplainable magic into a set of concepts already familiar from earlier in this course.

This same pattern repeats across dozens of other starters covering everything from messaging to security to testing.

This speed advantage compounds quickly once a team needs to spin up several small services rather than just one.

---

## 10. Practical / Real-World Usage

Real teams reach for Spring Boot as the default starting point for nearly any new Spring based project today.

- A new microservice bootstrapped in minutes rather than hours of manual setup
- A REST API running on an embedded server with zero separate installation
- A team adding one starter to instantly gain database support fully configured
- A legacy Spring project gradually adopting Spring Boot's conventions over time

![One starter dependency added with an embedded Tomcat starting automatically and a working REST endpoint running within minutes](../images/spring-boot-microservices-a-to-z-what-is-spring-boot/1787199477978-117543685.png)

---

## 11. Error Handling & Troubleshooting

Problems when getting started with Spring Boot usually trace back to a missing starter or a misunderstood default.

| Symptom | What It Usually Means |
|---|---|
| A REST endpoint returns a not found error | The web starter dependency was never added to the project at all |
| The application never starts a server at all | A non web starter was used instead of one including an embedded server |
| An unexpected bean appears without any explanation | Auto configuration registered a default based on a dependency already present |
| A default behaviour feels impossible to change | The exact bean or property controlling that default has not been identified yet |

Searching Spring Boot's own documentation for the exact property or bean controlling that behaviour almost always reveals a way to override it.

> **Debugging Tip**
> 
> An unexpected bean appearing without any obvious explanation almost always traces back to auto configuration reacting to a dependency already sitting on the classpath.

---

## 12. Testing Performance & Security

### 12.1 Testing

Spring Boot ships its own dedicated testing support letting a test start up the exact same auto configured context a real application would use.

This shared context between tests and production code is exactly what makes a Spring Boot test meaningfully close to real application behaviour.

### 12.2 Performance

An embedded server adds only a small amount of startup overhead compared to the convenience it removes from every single project that would otherwise configure one manually.

This tradeoff overwhelmingly favours Spring Boot for the vast majority of projects built today.

### 12.3 Security

Every security consideration still applies fully since Spring Boot changes how configuration happens not what Spring itself is capable of.

A team migrating from plain Spring to Spring Boot never needs to relearn security from scratch since the underlying concepts stay exactly the same.

---

## 13. Best Practices

- Understand the plain Spring concepts underneath before treating Spring Boot as magic
- Reach for a starter dependency before manually assembling an equivalent set of libraries
- Override a default deliberately only once a project's needs truly diverge from it
- Keep the main application class focused purely on bootstrapping the application
- Review which starters a project uses periodically to avoid unnecessary dependencies

### Key Takeaway

1. Spring Boot is an opinionated layer built on top of the core Spring Framework
2. Auto configuration starters and an embedded server remove most manual setup
3. Every Spring Boot default still runs on the exact same ApplicationContext and DI
4. Auto configuration is really just the conditional annotations covered in the previous module

