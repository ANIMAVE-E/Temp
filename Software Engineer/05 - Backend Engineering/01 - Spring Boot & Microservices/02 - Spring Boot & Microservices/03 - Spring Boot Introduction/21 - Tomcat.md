# Tomcat

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-tomcat

*The previous topic explained embedded servers as a general concept without naming which specific server Spring Boot reaches for by default. This topic names that default directly and walks through exactly how it works underneath a Spring Boot application.*

![spring-boot-starter-web bringing Tomcat in as the default embedded server bundled inside the application jar with Jetty or Undertow available as an explicit alternative](../images/spring-boot-microservices-a-to-z-tomcat/1787202354130-907040220.png)

---

## 1. What is Tomcat?

Tomcat is the servlet container that ships as the default embedded server whenever a Spring Boot application declares the standard web starter dependency.

This default has stayed consistent across many years of Spring Boot releases giving the wider community a shared baseline server most guides quietly assume.

New Spring Boot releases still keep this default in place even as the wider server ecosystem around Java continues to change.

It handles the low level work of accepting HTTP connections and routing them into the Java code that a developer writes directly.

A developer rarely needs to think about this routing layer at all which is precisely the point of choosing a proven default in the first place.

> 💡 **Definition**
> 
> Tomcat is the servlet container that ships as the default embedded server whenever a Spring Boot application declares the standard web starter dependency.

---

## 2. Why Does Spring Boot Default To Tomcat?

A sensible default lets a new project start serving HTTP requests without forcing every developer to research and pick a server before writing a single line of business logic.

This same reasoning explains why so many Spring Boot getting started guides never even mention which server is running underneath the sample application.

### 2.1 What This Default Provides

- A working web server present the moment the web starter dependency is declared
- A mature and widely proven servlet container with a long production track record
- Sensible out of the box settings suited to the majority of everyday applications
- A consistent starting point that most Spring Boot tutorials and teams already assume

### 2.2 What Would Change Without This Default

Without a sensible default every new project would need an explicit server decision made before any HTTP endpoint could even be tested.

That extra decision would add friction to the very first hour of a new project long before any real business requirement had even been discussed.

| Without A Default Server | With Tomcat As The Default |
|---|---|
| Every project must choose a server before writing any endpoint | A project can start serving requests immediately |
| Tutorials would need to cover server selection up front | Tutorials can focus directly on application logic |
| Teams could end up on inconsistent server choices project to project | Most teams share the same proven starting point |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Factory Standard Engine That Ships In Every New Car Unless You Special Order A Different One**
> 
> A new car rolling off a factory line comes with a standard engine already installed under the hood. A buyer never has to specify an engine just to drive the car away because the factory default already handles that decision sensibly. Tomcat plays this exact factory standard role inside Spring Boot. It arrives already installed the moment the web starter dependency is declared leaving a developer free to special order Jetty or Undertow instead only if a specific reason calls for it.

![Every new car shipping with a factory standard engine already installed needing no extra order to drive away while a buyer can still special order a different engine mirroring Tomcat as the Spring Boot default](../images/spring-boot-microservices-a-to-z-tomcat/1787202354427-713265212.png)

---

## 4. Core Concepts

A handful of internal pieces explain exactly how Tomcat turns an incoming network connection into a running servlet.

### 4.1 The Connector Accepts Raw Requests

A connector listens on the configured port and accepts every incoming HTTP request before anything else happens.

Multiple connectors can technically be configured on different ports though most Spring Boot applications rely on the one default connector.

A second connector is sometimes added to expose a separate management port kept apart from the main application traffic.

### 4.2 A Thread Pool Handles Concurrency

A pool of worker threads picks up accepted requests so multiple clients can be served around the same moment without blocking each other.

Each thread in this pool handles one request from start to finish before becoming available to pick up the next one.

A thread stuck on a slow downstream call stays unavailable for new requests until that call finally returns or times out.

### 4.3 Catalina Hosts The Servlet Code

Catalina is the servlet engine inside Tomcat responsible for running the servlet code that a Spring Boot application registers.

Spring's own DispatcherServlet sits as the single servlet Catalina hands every request to letting Spring's own routing take over from there.

This handoff point is exactly where Tomcat's own responsibility ends and Spring's own request handling machinery begins.

![Tomcat's connector accepting incoming HTTP requests on the configured port a thread pool picking up each accepted request Catalina hosting and running the servlet code and the whole setup running embedded inside one jar](../images/spring-boot-microservices-a-to-z-tomcat/1787202354508-6862685.png)

---

## 5. How It Works

A short sequence explains exactly what happens between a client sending a request and receiving a response back.

1. A client request arrives at Tomcat's connector on the bound port
2. An available thread from the pool picks up that request
3. The matching servlet processes the request through the application code
4. A response travels back to the client through the same connector

![A client request arriving Tomcat's connector accepting it on the bound port an available thread from the pool picking it up the matching servlet processing the request and a response travelling back through the same connector](../images/spring-boot-microservices-a-to-z-tomcat/1787202354564-54005710.png)

---

## 6. Architecture & Components

Confirming that Tomcat is the server in use only requires checking the standard web starter in an earlier topic.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

No extra dependency needs adding because this single starter already pulls Tomcat in as its default embedded server.

Excluding this transitive dependency is the standard way to remove Tomcat entirely before adding a different embedded server starter in its place.

---

## 7. Setup & Configuration

Tomcat specific settings sit under the same server configuration prefix for embedded servers in general.

**yaml**

```yaml
server: tomcat: threads: max: 200 min-spare: 10
```

These two settings control the upper and lower bounds of Tomcat's own thread pool independent of any other embedded server's settings.

Leaving these settings at their defaults is perfectly reasonable until a real measured workload gives a concrete reason to change them.

---

## 8. Basic Implementation

Reading Tomcat's active thread pool size at runtime shows the connector configuration described earlier applied in practice.

**java**

```java
@Bean
public WebServerFactoryCustomizer<TomcatServletWebServerFactory> tomcatCustomizer() { return factory -> factory.addConnectorCustomizers( connector -> connector.setProperty("maxThreads", "200") );
}
```

This customizer reaches directly into Tomcat's own connector rather than relying only on the generic embedded server abstraction.

Reaching into the connector directly like this becomes necessary only for settings the generic embedded server abstraction does not expose on its own.

---

## 9. Advanced Concepts

Two details matter once an application moves past small everyday workloads.

### 9.1 The Default Thread Pool Handles Most Workloads

Tomcat's default thread pool size comfortably handles the majority of ordinary applications without any manual tuning at all.

Most internal tools and low traffic services never need to revisit this default even once across their entire lifetime.

![The default thread pool size handling most ordinary workloads without any manual tuning compared to a high concurrency workload needing the thread pool explicitly raised beyond its default](../images/spring-boot-microservices-a-to-z-tomcat/1787202354620-799985975.png)

### 9.2 High Concurrency Workloads Need Explicit Tuning

A workload expecting many simultaneous long running requests needs its thread pool raised explicitly well beyond Tomcat's default value.

Slow downstream dependencies make this tuning even more important since a single slow call can hold a thread open far longer than usual.

---

## 10. Practical / Real-World Usage

Real teams treat Tomcat's defaults as a starting point rather than a fixed and final answer for every kind of service.

- A standard REST API service running comfortably on Tomcat's default settings
- A high throughput payment gateway tuning Tomcat's connector properties explicitly
- A team load testing an endpoint before deciding whether the default thread pool suffices
- A platform team documenting agreed Tomcat settings for every service in a fleet

![A standard REST API service running comfortably on Tomcat's default settings compared to a high throughput payment gateway tuning Tomcat's connector properties explicitly](../images/spring-boot-microservices-a-to-z-tomcat/1787202354676-829373250.png)

---

## 11. Error Handling & Troubleshooting

Most Tomcat related problems in a Spring Boot application trace back to thread pool sizing or a port already in use.

Checking the application's own startup log first often narrows down which of these two categories a given problem belongs to.

| Symptom | What It Usually Means |
|---|---|
| Requests queue up and respond slowly under load | The thread pool is too small for the current concurrency |
| The application fails to start with a port bind error | Another process is already listening on the configured port |
| Memory usage climbs steadily under sustained load | Too many threads are being held open by slow downstream calls |
| A tuning property has no visible effect | The property was set outside the server tomcat configuration prefix |

> **Debugging Tip**
> 
> A port bind error at startup almost always means another process on the machine is already listening on the port Tomcat was configured to use.

---

## 12. Testing Performance & Security

### 12.1 Testing

A load test against a locally running Tomcat instance reveals whether the default thread pool is sufficient before that question ever reaches production.

Running this kind of test early in a project's life is far cheaper than discovering a thread pool limit during a live traffic spike later.

### 12.2 Performance

Thread pool sizing has the largest single impact on how many concurrent requests a Tomcat instance can comfortably serve.

Other settings such as connection timeouts matter too but rarely move the needle as much as thread pool sizing does.

### 12.3 Security

Keeping Tomcat's own version current through the parent project earlier remains the simplest way to receive its security patches.

A Tomcat version left behind for too long can quietly carry a known vulnerability long after the wider Spring Boot ecosystem has already patched it.

---

## 13. Best Practices

- Start with Tomcat's default thread pool and only raise it after measuring real load
- Set explicit thread pool bounds before a service goes anywhere near production traffic
- Watch for port conflicts early during local development to save debugging time later
- Document any Tomcat specific tuning so the reasoning survives beyond the engineer who set it
- Keep Tomcat's version aligned with the overall Spring Boot version through the parent project

### Key Takeaway

1. Tomcat is the servlet container Spring Boot bundles by default through the web starter
2. A connector accepts requests while a thread pool and Catalina handle and run them
3. The default thread pool suits most workloads but high concurrency needs explicit tuning
4. Tomcat specific settings live under the server tomcat configuration prefix

