# Undertow

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-undertow

*The previous two topics covered Tomcat as the default embedded server and Jetty as an alternative built around long lived connections. This topic covers Undertow the third embedded server option built around a small memory footprint and a composable handler design.*

![spring-boot-starter-web with the default Tomcat dependency excluded and spring-boot-starter-undertow added as a third embedded server option producing an application jar that bundles Undertow instead](../images/spring-boot-microservices-a-to-z-undertow/1787202485873-712798007.png)

---

## 1. What is Undertow?

Undertow is an embeddable web server built from small composable handlers around a very small memory footprint that can replace Tomcat or Jetty as a Spring Boot application's server.

Undertow was originally built to power WildFly itself which means it was proven under real production load long before Spring Boot ever adopted it.

This proven history under WildFly gave Undertow a level of production maturity that a brand new project would otherwise take years to earn.

It ships from the WildFly project and carries that project's focus on lightweight composable request handling into the Spring Boot ecosystem.

This shared heritage with WildFly explains why Undertow feels different in design philosophy compared to Tomcat's more traditional servlet container structure.

A developer coming from Tomcat often notices this difference first when reading through Undertow's own configuration options.

> 💡 **Definition**
> 
> Undertow is an embeddable web server built from small composable handlers around a very small memory footprint that can replace Tomcat or Jetty as a Spring Boot application's server.

---

## 2. Why Would a Team Choose Undertow?

Some deployments run many small application instances at once where every instance's memory footprint adds up across an entire fleet.

A few extra megabytes per instance sound trivial alone but multiply quickly once a fleet scales into the hundreds of running instances.

A platform team tracking overall cluster memory usage often notices this multiplication effect long before any single developer would.

### 2.1 Where Undertow Tends To Fit Well

- A cloud native fleet running many small low memory instances at once
- A team wanting to compose a request pipeline from small focused handler pieces
- An application where startup time and memory footprint matter more than raw feature breadth
- A team already familiar with Undertow through the WildFly application server

### 2.2 Where Tomcat Or Jetty Might Still Fit Better

An application leaning on rarer edges of the full servlet specification deserves extra verification since Undertow trims some of those less common cases.

Most everyday Spring Boot applications never touch these rarer edges at all making this concern rare rather than common in practice.

| Favours Undertow | Favours Tomcat Or Jetty |
|---|---|
| Many small low memory instances across a fleet | A single larger instance where footprint matters less |
| A composable handler pipeline built from small pieces | A more traditional full servlet container model |
| Fast startup and a very small memory footprint | Broad well tested coverage of every servlet spec corner |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Individual Tent Poles And Panels That Snap Together Versus A Pre Built Cabin**
> 
> Individual tent poles and panels snap together into exactly the shelter a specific trip needs carrying only the pieces required. A pre built cabin instead arrives whole with every room fixed in place whether or not a given stay needs all of them. Undertow plays the tent pole role among embedded servers built from small composable handlers assembled into exactly the request pipeline an application needs. Tomcat and Jetty lean closer to the pre built cabin role arriving as more complete traditional servlet containers with more fixed structure already in place.

![Individual tent poles and panels snapping together into exactly the shelter a trip needs compared to a pre built cabin arriving whole with every room fixed in place mirroring Undertow against Tomcat and Jetty](../images/spring-boot-microservices-a-to-z-undertow/1787202486194-552343971.png)

---

## 4. Core Concepts

A handful of internal pieces explain exactly how Undertow achieves its small footprint and composable design.

### 4.1 XNIO IO Threads Accept Connections

Undertow's XNIO based IO threads accept incoming connections with a very small memory footprint per open connection.

XNIO itself began as a general purpose IO library later adopted as the foundation Undertow builds its own connection handling on top of.

This foundation gives Undertow direct low level control over connection handling rather than relying on a heavier abstraction layered on top.

### 4.2 Small Composable Handlers Build The Pipeline

A request pipeline in Undertow is assembled from small composable handlers each responsible for one focused piece of the overall processing.

A developer working directly with Undertow's own API can add or remove individual handlers without touching the rest of the pipeline.

This isolation between handlers is what makes a composable pipeline easier to reason about than a single monolithic processing block.

### 4.3 Worker Threads Step In For Blocking Work

A separate worker thread only steps in when a request needs to perform blocking work leaving IO threads free the rest of the time.

Keeping IO threads free like this is exactly what allows a small number of them to serve a large number of simultaneous connections.

![Undertow's XNIO IO threads accepting connections with a very small memory footprint small composable handlers assembling into a custom request pipeline a worker thread stepping in only when blocking work is needed and Undertow running embedded inside one jar just like Tomcat and Jetty do](../images/spring-boot-microservices-a-to-z-undertow/1787202486249-954268552.png)

---

## 5. How It Works

A short sequence explains exactly what happens between a request arriving and a response returning through Undertow.

1. A request arrives at Undertow's configured port
2. An XNIO IO thread accepts it without blocking
3. The composed handler chain processes what it can directly
4. A worker thread steps in only if the request needs blocking work

![A request arriving an XNIO IO thread accepting it without blocking the composed handler chain processing what it can directly a worker thread handling any remaining blocking work and a response travelling back through the same IO thread](../images/spring-boot-microservices-a-to-z-undertow/1787202486328-734004111.png)

---

## 6. Architecture & Components

Switching from Tomcat to Undertow requires the same exclusion pattern for Jetty applied with Undertow's own starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId> <exclusions> <exclusion> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-tomcat</artifactId> </exclusion> </exclusions>
</dependency>
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-undertow</artifactId>
</dependency>
```

This same exclusion pattern applies regardless of which specific alternative embedded server a project is switching to.

Recognising this shared pattern makes switching between any two of the three embedded servers a familiar two step change every time.

---

## 7. Setup & Configuration

Undertow specific settings sit under a dedicated configuration prefix parallel to the ones for Tomcat and Jetty.

**yaml**

```yaml
server: undertow: threads: io: 4 worker: 200
```

These settings tune Undertow's IO thread count and worker thread pool bounds independently of the equivalent Tomcat or Jetty settings.

A sensible starting point ties the IO thread count to the number of available processor cores on the host machine.

---

## 8. Basic Implementation

Customizing Undertow directly follows the same WebServerFactoryCustomizer pattern for Tomcat and Jetty with an Undertow specific factory type.

**java**

```java
@Bean
public WebServerFactoryCustomizer<UndertowServletWebServerFactory> undertowCustomizer() { return factory -> factory.setIoThreads(4);
}
```

This customizer reaches directly into Undertow's own IO thread configuration rather than relying only on the generic embedded server abstraction.

Undertow exposes several builder style configuration options directly for exactly this kind of fine grained customization beyond the generic settings.

---

## 9. Advanced Concepts

Two contrasting priorities explain when Undertow's design pays off for real compared to Tomcat or Jetty.

### 9.1 A Fleet Of Small Instances Benefits Most

A fleet of many small low memory instances benefits directly from Undertow's very small per instance memory footprint.

A Kubernetes deployment scaling many replicas of the same small service is a textbook example of this exact scenario.

![A fleet of many small low memory instances benefiting directly from Undertow's very small footprint compared to an application relying on rare full servlet spec features deserving extra verification since Undertow trims some edge cases](../images/spring-boot-microservices-a-to-z-undertow/1787202486381-595944862.png)

### 9.2 Rare Servlet Spec Features Deserve Extra Care

An application relying on rare full servlet specification features deserves extra verification before adopting Undertow since some less common cases are trimmed.

Running the existing test suite against Undertow before a full production switch is the simplest way to catch any such gap early.

---

## 10. Practical / Real-World Usage

Real teams reach for Undertow specifically when footprint and startup time matter more than broad servlet spec coverage.

- A cloud native microservice fleet running many small instances choosing Undertow deliberately
- A traditional monolithic service staying on Tomcat since footprint rarely matters as much there
- A team assembling a custom handler pipeline for a specialised request processing need
- A platform team benchmarking startup time and memory across all three embedded servers

![A cloud native microservice fleet running many small instances choosing Undertow for its very small memory footprint compared to a traditional monolithic service staying on Tomcat since footprint rarely matters as much there](../images/spring-boot-microservices-a-to-z-undertow/1787202486439-800209395.png)

---

## 11. Error Handling & Troubleshooting

Problems after switching to Undertow usually trace back to a leftover Tomcat dependency or a servlet spec feature Undertow handles differently.

Checking the resolved dependency tree remains the fastest way to confirm whether a leftover Tomcat dependency is the true cause.

| Symptom | What It Usually Means |
|---|---|
| Both Tomcat and Undertow appear on the classpath at once | The Tomcat starter exclusion was missed or incomplete |
| An Undertow specific setting has no effect | The property was placed under the Tomcat or Jetty prefix instead |
| A rarely used servlet feature behaves differently than before | Undertow implements that specific edge case differently |
| Memory usage looks unexpectedly high for a small instance | The worker thread pool bound is larger than the workload needs |

> **Debugging Tip**
> 
> Seeing both Tomcat and Undertow classes on the classpath at once almost always means the Tomcat starter exclusion step was missed during the switch.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test suite should start the exact same Undertow configuration production uses so any Undertow specific behaviour surfaces before deployment rather than after.

This realism during testing catches handler composition issues early rather than letting them surface for the first time in production.

### 12.2 Performance

Measuring both memory footprint and startup time across all three embedded servers under a real workload gives the clearest picture of which one fits best.

### 12.3 Security

Keeping Undertow's own version current through the parent project earlier remains the simplest way to receive its security patches.

A neglected Undertow version can quietly leave an application exposed to a vulnerability the wider WildFly project already patched long ago.

---

## 13. Best Practices

- Choose Undertow for a concrete footprint or composability reason rather than novelty alone
- Always exclude the Tomcat starter completely when adding Undertow in its place
- Verify any rarely used servlet spec feature explicitly before committing to Undertow
- Benchmark memory footprint and startup time across servers under real workload conditions
- Keep Undertow's version aligned with the overall Spring Boot version through the parent project

### Key Takeaway

1. Undertow is an alternative embedded server built around a very small memory footprint
2. It assembles a request pipeline from small composable handlers rather than a fixed structure
3. It fits a fleet of many small low memory instances better than a single large instance
4. Undertow specific settings live under their own server undertow configuration prefix

