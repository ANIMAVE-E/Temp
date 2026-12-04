# Jetty

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-jetty

*The previous topic walked through Tomcat as the default embedded server Spring Boot reaches for automatically. This topic covers Jetty the first real alternative a developer can swap in deliberately when Tomcat is not the best fit for a given workload.*

![spring-boot-starter-web with the default Tomcat dependency excluded and spring-boot-starter-jetty added in its place producing an application jar that bundles Jetty instead](../images/spring-boot-microservices-a-to-z-jetty/1787202421104-280897678.png)

---

## 1. What is Jetty?

Jetty is an embeddable servlet container built around a non blocking connection model that can replace Tomcat as a Spring Boot application's server.

Jetty has a long history predating Spring Boot itself having been embedded inside many other Java tools long before Spring Boot popularised embedded servers generally.

This long history is part of why Jetty already had a mature and stable codebase ready by the time Spring Boot adopted the embedded server model.

It ships as an alternative starter dependency rather than a default meaning a developer chooses it deliberately for a specific reason.

This deliberate choice is different from Tomcat's default status where a project inherits it automatically without any explicit decision at all.

Naming a dependency explicitly like this also makes the choice visible to anyone reading the project's build file later.

> 💡 **Definition**
> 
> Jetty is an embeddable servlet container built around a non blocking connection model that can replace Tomcat as a Spring Boot application's server.

---

## 2. Why Would a Team Choose Jetty Over Tomcat?

Some workloads hold open many connections at once with relatively little activity on each one and Jetty's connection model suits that pattern well.

A workload like this would otherwise force Tomcat to hold one thread per open connection even while most of those connections sit idle.

Holding idle threads open like this wastes memory that a non blocking model could otherwise leave free for real work.

### 2.1 Where Jetty Tends To Fit Well

- A service holding open many long lived low activity connections such as websockets
- An application embedded inside a tool where a smaller memory footprint matters
- A team already comfortable with Jetty's configuration from earlier non Spring projects
- A workload where connection count matters more than raw per request throughput

### 2.2 Where Sticking With Tomcat Still Makes Sense

A typical short lived request response workload rarely gains enough from Jetty's connection model to justify moving away from the well proven default.

Moving away from a working default without a concrete measured reason tends to add complexity without delivering any real benefit in return.

| Favours Jetty | Favours Tomcat |
|---|---|
| Many long lived low activity connections at once | Short bursts of high throughput requests |
| A smaller embedded footprint matters | The well proven default is already sufficient |
| Existing team familiarity with Jetty specifically | No specific reason to move away from the default |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Lightweight Courier Bike Weaving Through Traffic Versus A Heavy Delivery Truck Carrying Bulk Cargo**
> 
> A lightweight courier bike weaves through traffic carrying many small parcels at once each one light on its own but numerous in total. A heavy delivery truck instead carries bulk cargo in fewer larger trips built for volume rather than for weaving between many small simultaneous jobs. Jetty plays the courier bike role among embedded servers built to hold open many simultaneous low activity connections efficiently. Tomcat plays the heavy truck role as the well proven general purpose default suited to bulk everyday request traffic.

![A lightweight courier bike weaving through traffic carrying many small parcels at once compared to a heavy delivery truck carrying bulk cargo in fewer larger trips mirroring Jetty against Tomcat](../images/spring-boot-microservices-a-to-z-jetty/1787202421354-647545350.png)

---

## 4. Core Concepts

A handful of internal pieces explain exactly how Jetty differs from Tomcat under the hood.

### 4.1 A Non Blocking Connector Accepts Connections

Jetty's connector accepts connections using a non blocking input output model rather than dedicating one thread per open connection immediately.

This distinction becomes visible only under load since a handful of connections behave almost identically under either server.

A small local demo therefore rarely reveals any meaningful difference between the two servers at all.

### 4.2 A Small Thread Pool Serves Many Connections

A comparatively small thread pool can serve a large number of open connections because threads are not held hostage by idle connections.

This efficiency is exactly what lets a modest Jetty deployment support far more open connections than an equally sized Tomcat deployment could.

### 4.3 A Handler Chain Replaces Catalina

Jetty routes requests through a chain of handlers rather than through the Catalina servlet engine that Tomcat relies on internally.

Each handler in this chain can inspect or modify a request before passing it along giving Jetty a flexible internal routing structure.

This flexibility is part of why Jetty has historically appealed to teams embedding a web server inside a larger standalone tool.

![Jetty's connector accepting connections using a non blocking IO model a small thread pool serving many open connections at once a chain of handlers replacing Tomcat's Catalina engine and Jetty running embedded inside one jar just like Tomcat does](../images/spring-boot-microservices-a-to-z-jetty/1787202421410-890164615.png)

---

## 5. How It Works

A short sequence explains exactly what happens between a connection opening and a response returning through Jetty.

1. A connection opens against Jetty's configured port
2. Jetty's connector accepts it without blocking a dedicated thread
3. A handler chain routes the request toward the matching servlet
4. A response travels back through the same open connection

![A connection opening Jetty's connector accepting it without blocking a thread a handler chain routing the request toward the right servlet the matching servlet processing the request and a response travelling back through the same connection](../images/spring-boot-microservices-a-to-z-jetty/1787202421578-507316206.png)

---

## 6. Architecture & Components

Switching from Tomcat to Jetty requires excluding the default starter before adding Jetty's own starter in its place.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId> <exclusions> <exclusion> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-tomcat</artifactId> </exclusion> </exclusions>
</dependency>
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-jetty</artifactId>
</dependency>
```

This exclusion followed by the Jetty starter is the standard two step change needed to swap the embedded server used by an existing project.

Forgetting the exclusion step is the single most common mistake teams make when attempting this particular switch for the first time.

---

## 7. Setup & Configuration

Jetty specific settings sit under a dedicated configuration prefix parallel to the one for Tomcat.

**yaml**

```yaml
server: jetty: threads: max: 200 min: 10
```

These settings tune Jetty's own thread pool bounds independently of whatever Tomcat specific settings a project might have used before.

Leftover Tomcat specific settings from before the switch simply have no effect once Jetty becomes the active embedded server.

---

## 8. Basic Implementation

Customizing Jetty directly follows the same WebServerFactoryCustomizer pattern for Tomcat with a Jetty specific factory type.

**java**

```java
@Bean
public WebServerFactoryCustomizer<JettyServletWebServerFactory> jettyCustomizer() { return factory -> factory.setThreadPool(new QueuedThreadPool(200));
}
```

This customizer reaches directly into Jetty's own thread pool implementation rather than relying only on the generic embedded server abstraction.

Jetty exposes its QueuedThreadPool class directly for exactly this kind of fine grained customization beyond the generic settings.

---

## 9. Advanced Concepts

Two contrasting workload shapes explain when Jetty's connection model pays off for real.

### 9.1 Many Long Lived Connections Favour Jetty

Jetty's non blocking model handles many simultaneous long lived low activity connections efficiently without needing one thread per connection.

A websocket heavy chat application is a textbook example of a workload shaped exactly the way Jetty's connection model was built to handle.

![Many long lived low activity connections being handled efficiently by Jetty's non blocking model compared to a short burst of high throughput requests often suiting Tomcat's thread per request model better](../images/spring-boot-microservices-a-to-z-jetty/1787202421635-529374945.png)

### 9.2 High Throughput Bursts Often Favour Tomcat

A short burst of high throughput requests often suits Tomcat's simpler thread per request model better than Jetty's connection oriented approach.

A simpler mental model around one thread per request also makes Tomcat's behaviour easier to reason about for many everyday teams.

---

## 10. Practical / Real-World Usage

Real teams pick between Jetty and Tomcat based on the actual shape of their workload rather than personal preference alone.

- A chat service holding many open websocket connections choosing Jetty deliberately
- A typical CRUD REST API staying on Tomcat's default thread per request model
- A tool embedding a small web server internally favouring Jetty's smaller footprint
- A team benchmarking both servers under their own real traffic before deciding

![A chat service holding many open websocket connections choosing Jetty for its non blocking connection handling compared to a typical CRUD REST API staying on Tomcat's default thread per request model](../images/spring-boot-microservices-a-to-z-jetty/1787202421688-509060921.png)

---

## 11. Error Handling & Troubleshooting

Problems after switching to Jetty usually trace back to a leftover Tomcat dependency or a Jetty specific setting placed under the wrong prefix.

Checking the resolved dependency tree is often the fastest way to confirm whether a leftover Tomcat dependency is truly the cause.

| Symptom | What It Usually Means |
|---|---|
| Both Tomcat and Jetty appear on the classpath at once | The Tomcat starter exclusion was missed or incomplete |
| A Jetty specific setting has no effect | The property was placed under the Tomcat prefix instead of the Jetty one |
| Connections stay open longer than expected under load | Jetty's thread pool bounds need adjusting for the actual workload |
| Behaviour differs subtly from the previous Tomcat setup | A Tomcat specific feature has no direct equivalent under Jetty |

> **Debugging Tip**
> 
> Seeing both Tomcat and Jetty classes on the classpath at once almost always means the Tomcat starter exclusion step was missed during the switch.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test suite should start the exact same Jetty configuration production uses so any Jetty specific behaviour surfaces before deployment rather than after.

This realism during testing catches connection handling differences early rather than letting them surface for the first time in production.

### 12.2 Performance

Benchmarking Jetty against Tomcat under a workload's own real traffic pattern is the only reliable way to know which server performs better for that specific case.

### 12.3 Security

Keeping Jetty's own version current through the parent project earlier remains the simplest way to receive its security patches.

A neglected Jetty version can quietly leave an application exposed to a vulnerability the wider Jetty project already patched long ago.

---

## 13. Best Practices

- Choose Jetty for a concrete connection pattern reason rather than as a default habit
- Always exclude the Tomcat starter completely when adding Jetty in its place
- Benchmark both servers under real traffic before committing to either one permanently
- Keep Jetty specific tuning documented separately from any earlier Tomcat settings
- Keep Jetty's version aligned with the overall Spring Boot version through the parent project

### Key Takeaway

1. Jetty is an alternative embedded server built around a non blocking connection model
2. It suits many long lived low activity connections better than Tomcat's thread per request model
3. Switching to Jetty requires excluding the Tomcat starter before adding Jetty's own starter
4. Jetty specific settings live under their own server jetty configuration prefix

