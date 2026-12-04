# When not to use WebFlux

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-when-not-to-use-webflux

*WebFlux is the wrong choice when a service has low concurrency does mostly CPU bound work or depends on libraries with no reactive equivalent.*

![A candidate service with low predictable concurrency CPU bound work and only blocking dependencies producing a poor fit for WebFlux](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503966465-96022042.png)

---

## 1. What Signals That WebFlux Is Not a Good Fit?

WebFlux is a poor fit when a service handles low or predictable traffic that a traditional thread pool handles comfortably.

It is also a poor fit when the workload is CPU bound rather than IO bound since reactive programming's advantage comes specifically from not blocking on IO.

A dependency that only ships a blocking client with no reactive equivalent is another strong signal to avoid WebFlux for that service.

> 💡 **Definition**
> 
> Recognizing when not to use WebFlux means spotting workloads where its non blocking model brings no real benefit while still adding its full complexity cost. Low concurrency CPU bound processing and mandatory blocking dependencies are the clearest warning signs. In these cases Spring MVC delivers the same outcome with a simpler more familiar programming model.

---

## 2. Why Recognizing This Matters

Reactive code is measurably harder to read debug and onboard new engineers into compared to straightforward blocking code.

Paying that cost without a matching concurrency or IO benefit is a pure loss for the team.

### What Recognizing Poor Fit Prevents

- Unnecessary debugging difficulty for a workload that never needed reactive complexity
- Slower onboarding for new engineers unfamiliar with reactive operators
- A false sense of improved performance while hidden blocking calls undermine it anyway
- Wasted migration effort retrofitting a service that gains nothing from the change

---

## 3. Analogy: The Small Neighborhood Shop

A small shop has one clerk handle every customer in a simple line. There is no need for a complex queuing system.

> 💡 **Analogy**
> 
> A small neighborhood shop with a handful of daily customers does not need a sophisticated multi counter queuing system. One clerk and a simple line handle the traffic perfectly well. A low traffic service is the same way. Spring MVC's simple thread per request model is more than sufficient and WebFlux would only add unnecessary overhead to manage.

![A small neighborhood shop with one clerk handling every customer in a simple line with no need for a complex queuing system](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503967457-418013013.png)

---

## 4. Core Concepts

Three recurring patterns consistently signal that WebFlux is the wrong choice.

### 4.1 Low Or CPU Bound Workloads

Low predictable traffic or heavy CPU bound computation gains nothing from non blocking IO since the bottleneck is not thread availability.

### 4.2 Mandatory Blocking Dependencies

A required library or driver with no reactive equivalent forces a blocking call somewhere in the pipeline undermining the entire non blocking model.

![Signals against WebFlux including low or predictable traffic heavy CPU bound computation and mandatory legacy blocking libraries all pointing toward sticking with Spring MVC](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503968206-849549373.png)

---

## 5. How It Works

A quick assessment can rule out WebFlux early before any migration effort begins.

1. Check whether the team has meaningful reactive programming experience
2. Check whether every required dependency has a genuine reactive driver available
3. Check whether real production concurrency is low to begin with
4. A no on any of these checks is a reasonable basis to skip WebFlux for this service

![A team considering WebFlux checking reactive experience driver availability and real concurrency all leading to a decision to skip WebFlux](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503968922-592048305.png)

---

## 6. Architecture & Components

Certain architectural realities make Spring MVC the more sensible choice regardless of theoretical reactive benefits.

- A service depending on a mature JDBC only reporting or ORM library
- A service performing heavy in memory computation rather than waiting on external calls
- A small internal tool with a handful of predictable users
- A team without the bandwidth to invest in reactive programming training

| Warning Sign | Better Choice |
|---|---|
| Low predictable traffic | Spring MVC |
| CPU bound heavy computation | Spring MVC |
| Mandatory blocking only dependency | Spring MVC |

---

## 7. Setup & Configuration

Recognizing a poor fit means simply staying on the standard Spring MVC starter instead of adopting WebFlux.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

This combination stays simple mature and well supported for a workload that does not need reactive complexity.

---

## 8. Basic Implementation

A simple internal reporting endpoint is naturally suited to Spring MVC's blocking model.

**java**

```java
@GetMapping("/reports/monthly")
public MonthlyReport getMonthlyReport() {
    return reportingService.generateMonthlyReport();
}
```

Rewriting this same endpoint reactively would add complexity without any real benefit for a handful of internal daily users.

---

## 9. Advanced Concepts

A forced or premature migration to WebFlux often produces worse outcomes than simply staying on Spring MVC.

### 9.1 The Hidden Blocking Call Trap

A team migrating to WebFlux while still depending on a blocking library ends up with a hybrid system that carries reactive complexity without its performance benefit.

### 9.2 Partial Migrations

Migrating only the controller layer while leaving the data access layer blocking produces no real concurrency improvement despite the added complexity.

![A forced WebFlux migration with hidden blocking calls remaining creating a false sense of improved performance that ends up worse than staying on Spring MVC](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503969590-473074701.png)

---

## 10. Practical / Real-World Usage

An internal reporting tool shows a team correctly recognizing that WebFlux would not help.

- The tool serves a handful of internal users generating monthly reports
- It depends on a heavy JDBC only reporting library with no reactive equivalent
- The team recognizes both the low traffic and the blocking dependency as clear signals
- The team correctly stays on Spring MVC instead of forcing an unnecessary migration

![An internal reporting tool with few users and a heavy JDBC only reporting library leading the team to correctly stay on Spring MVC](../images/spring-boot-microservices-a-to-z-when-not-to-use-webflux/1788503970304-232847671.png)

---

## 11. Error Handling & Troubleshooting

Most problems in this area come from adopting WebFlux despite clear warning signs against it.

| Problem | Likely Cause | Fix |
|---|---|---|
| A migrated service shows no performance improvement | The workload was never IO bound or concurrent enough to benefit | Revert to Spring MVC or accept the added complexity delivers no real gain |
| Reactive code is harder to maintain than the blocking version it replaced | The team lacked sufficient reactive experience before migrating | Consider reverting or investing heavily in team training before continuing |
| A required library still blocks despite a reactive rewrite elsewhere | No reactive equivalent exists for that specific dependency | Accept the blocking constraint and stay on Spring MVC for that service |
| Migration effort consistently exceeds any measured benefit | The service was a poor candidate from the start | Apply the fit checklist earlier before committing engineering time |

> **Note**
> 
> Choosing not to use WebFlux is not a failure. It is often the more disciplined engineering decision when a workload has no real need for what reactive programming offers.

---

## 12. Testing Performance & Security

### Testing

Benchmark the actual blocking implementation under realistic load before assuming reactive would perform meaningfully better.

### Performance

A CPU bound service gains nothing from non blocking IO since its bottleneck is computation time not thread availability.

### Security

Spring MVC's mature security ecosystem may cover an authentication requirement that lacks full reactive support today.

---

## 13. Best Practices

- Apply the fit checklist honestly before starting any WebFlux migration
- Recognize CPU bound and low concurrency workloads as clear signals to stay on Spring MVC
- Never force a migration around a mandatory blocking only dependency
- Treat a decision to skip WebFlux as valid engineering judgment not a missed opportunity
- Benchmark real workloads rather than assuming reactive is automatically faster

### Key Takeaway

1. WebFlux is a poor fit for low concurrency CPU bound or blocking dependency constrained services
2. Reactive complexity without a matching concurrency or IO benefit is a pure engineering cost
3. Hidden blocking calls in a forced migration can make outcomes worse than staying on Spring MVC
4. Deciding not to use WebFlux is often the more disciplined and correct engineering choice

