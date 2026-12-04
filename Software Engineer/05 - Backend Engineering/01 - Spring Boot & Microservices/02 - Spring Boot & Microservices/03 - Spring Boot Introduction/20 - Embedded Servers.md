# Embedded Servers

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-embedded-servers

*Nearly every earlier topic in this module mentioned an embedded server in passing while explaining something else entirely. This topic finally makes that embedded server the main subject explaining exactly what embedded means and why it changed how Java web applications get deployed.*

![A traditional WAR deployed into a pre installed external server compared to one executable jar carrying its own server bundled inside](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202288878-547204060.png)

---

## 1. What is an Embedded Server?

An embedded server is a full web server library bundled directly inside an application's own jar rather than installed separately as external infrastructure the application gets deployed into.

This shift moved server ownership away from operations teams managing shared infrastructure and toward each individual application owning its own runtime environment end to end.

This bundling is exactly what lets java dash jar alone start a complete working web application without any separate server installation step on the target machine.

A developer joining a brand new project can clone the repository and start the application within minutes because no separate infrastructure setup stands between them and a working web server.

A microservice fleet where every single service ships as one deployable jar with its own server letting the whole fleet deploy identically through a container orchestrator is a realistic picture of this model in practice.

This uniformity across an entire fleet is exactly what lets a single deployment pipeline handle every service the same way regardless of what each one does internally.

> 💡 **Definition**
> 
> An embedded server is a full web server library bundled directly inside an application's own jar rather than installed separately as external infrastructure the application gets deployed into.

---

## 2. Why Do We Need Embedded Servers?

Installing and configuring a separate server before every single deployment used to be a real source of friction and inconsistency across environments.

A small mismatch between a development server's configuration and a production server's configuration used to produce bugs that only ever surfaced after deployment.

### 2.1 What Embedded Servers Make Possible

- Running a complete web application through one simple command with nothing pre installed
- Deploying the exact same self contained artifact across every environment consistently
- Packaging an application and its server together as one coherent unit
- Scaling a fleet of services without a separate server installation step for each one

### 2.2 What Would Be Lost Without It

Without an embedded server every environment would need its own separately installed and carefully version matched server before an application could ever run.

Version drift between a development environment's server and a production environment's server was once a common source of subtle behaviour differences between the two.

| Without Embedded Servers | With Embedded Servers |
|---|---|
| A server must be installed separately on every environment | The server ships bundled inside the application itself |
| The application and server versions can drift out of sync | The application and server always travel together as one unit |
| Deploying a fleet means installing a server on every host | Deploying a fleet means running one jar on every host |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Food Truck Carrying Its Own Kitchen Versus Renting Restaurant Kitchen Space**
> 
> A food truck carries a complete kitchen built directly into its own vehicle ready to start cooking the moment it parks anywhere. Renting counter space inside an already existing restaurant kitchen instead means waiting for that restaurant's own equipment schedule and layout before any cooking can even begin. An embedded server gives an application this exact same food truck freedom. The server travels bundled inside the application's own jar ready to start the moment java dash jar runs rather than needing to wait for a separately installed external server to already be standing there ready to receive it.

![A food truck with its own kitchen built in ready to cook the moment it parks compared to renting counter space at a restaurant needing to wait for someone else's kitchen to be ready mirroring an embedded server against a traditional external one](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202289165-449005516.png)

---

## 4. Core Concepts

A handful of rules explain exactly how an embedded server fits into a running Spring Boot application.

### 4.1 ServletWebServerFactory Abstracts Which Server Runs

This factory abstraction lets Spring Boot support several different embedded server implementations interchangeably without the rest of the application needing to know which one is running underneath it.

This interchangeability is what makes comparing two embedded server implementations on the same application a matter of swapping one dependency for another.

### 4.2 The Server's Lifecycle Ties To The Application Context

An embedded server starts and stops directly alongside the application context itself rather than existing as a separate independently managed process.

Shutting down the application context therefore shuts down its server automatically without needing a separate command aimed at the server itself.

### 4.3 One Jar Holds Both The App And Its Server

The exact same executable jar this module contains both the application's own code and the complete server library needed to run it.

This single artifact model removes an entire category of deployment scripts that once existed purely to install and wire a server around an application.

### 4.4 java -jar Alone Becomes Enough To Run A Web App

This bundling is precisely why the single command is enough on its own to start a fully working web application.

A container image built around this single command stays small and simple because it never needs a separate server installation layer baked in.

![ServletWebServerFactory abstracting which server runs the server's lifecycle tying to the application context one jar holding both the app and its server and java dash jar alone becoming enough to run a web app](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202289230-188131071.png)

---

## 5. How It Works

A short sequence explains exactly how an embedded server comes online during startup.

Each of these steps happens automatically during a normal application startup without requiring any explicit server bootstrap code from the developer.

1. The application starts through the entry point in an earlier topic
2. Auto configuration creates a ServletWebServerFactory bean based on whichever server starter is present
3. That factory builds and configures an actual embedded server instance
4. The server starts listening on the configured port ready to accept real requests

![The application starting auto configuration creating a ServletWebServerFactory bean it building and configuring an embedded server instance and that server starting to listen on the configured port](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202289400-339035044.png)

---

## 6. Architecture & Components

Declaring the web starter in an earlier topic is what brings a specific embedded server onto the classpath in the first place.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

This single dependency already includes an embedded Tomcat by default meaning nothing else needs to be added for a basic working web application.

Swapping that default for a different embedded server only requires excluding the default starter and adding the preferred one in its place.

---

## 7. Setup & Configuration

Adjusting the port an embedded server listens on works through the exact same property mechanism earlier in this course.

**yaml**

```yaml
server: port: 8081
```

This one property applies identically regardless of which specific embedded server implementation happens to be running underneath it.

This consistency across server implementations is a direct benefit of the ServletWebServerFactory abstraction sitting between configuration and the concrete server.

---

## 8. Basic Implementation

Customizing the embedded server directly shows the ServletWebServerFactory abstraction used in practice.

**java**

```java
@Bean
public WebServerFactoryCustomizer<ConfigurableServletWebServerFactory> serverCustomizer() { return factory -> factory.setPort(8081);
}
```

This customizer bean works identically no matter which embedded server ends up implementing that factory interface underneath it.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before treating every embedded server as perfectly interchangeable.

### 9.1 Two Server Starters On The Classpath Cause Ambiguity

Having both a Tomcat and a Jetty starter present on the classpath at the same time creates ambiguity over which server should start at all.

![Two server starters on the classpath at once causing ambiguity over which server should start compared to everyday usage feeling identical across servers while advanced thread pool tuning still differs per implementation](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202289459-385825278.png)

### 9.2 Advanced Tuning Still Differs Per Implementation

While everyday development feels identical across every embedded server advanced settings such as thread pool configuration still differ meaningfully between one implementation and another.

Reading the specific documentation for whichever embedded server is in use becomes necessary the moment tuning goes beyond basic port configuration.

---

## 10. Practical / Real-World Usage

Real teams rely on embedded servers as the default deployment model for nearly every modern Spring Boot service.

This default deployment model is one reason container orchestration platforms fit so naturally with modern Spring Boot services.

- A microservice fleet deploying identical jars through a container orchestrator
- A local developer running an application with zero separate server installation
- A CI pipeline testing the exact same server configuration production will use
- A team switching embedded server implementations to compare performance characteristics

![A microservice fleet where every service ships as one jar with its own server letting the whole fleet deploy identically through a container orchestrator](../images/spring-boot-microservices-a-to-z-embedded-servers/1787202289517-700137082.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to embedded servers usually trace back to a classpath conflict or a misapplied server specific setting.

Reading the startup log carefully often reveals which embedded server initialised before any deeper investigation becomes necessary.

| Symptom | What It Usually Means |
|---|---|
| An ambiguous embedded server error appears at startup | Two competing server starters are both present on the classpath |
| A server specific tuning property has no effect | That property belongs to a different embedded server than the one running |
| An application starts but never accepts any request | The embedded server failed to bind to its configured port |
| Switching servers changes unexpected behaviour | A previously used server specific feature has no equivalent in the new one |

> **Debugging Tip**
> 
> An ambiguous embedded server error at startup almost always means two competing server starters such as Tomcat and Jetty are both present on the classpath at once.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can start the exact same embedded server configuration production uses on a random available port keeping tests realistic without any port conflicts.

This realism during testing catches server level issues early rather than letting them surface for the first time only in production.

### 12.2 Performance

An embedded server's startup cost stays small compared to the overall benefit of never needing a separate server installation step.

### 12.3 Security

Keeping the embedded server's own dependency version current through the parent project earlier is one of the simplest ways to receive server level security patches.

A neglected embedded server version can quietly leave an application exposed to a vulnerability that its own parent project already patched long ago.

---

## 13. Best Practices

- Stick with exactly one server starter on the classpath to avoid any ambiguity
- Keep server specific tuning properties clearly documented for whichever implementation is in use
- Let the embedded server bind to a random port during testing rather than a fixed one
- Review advanced thread pool settings deliberately before switching between server implementations
- Keep the embedded server's version aligned with the overall Spring Boot version through the parent project

### Key Takeaway

1. An embedded server bundles a complete web server directly inside an application's own jar
2. ServletWebServerFactory abstracts away exactly which server implementation is running
3. The embedded server's lifecycle ties directly to the application context's own start and stop
4. Only one server starter should exist on the classpath at a time to avoid ambiguity

