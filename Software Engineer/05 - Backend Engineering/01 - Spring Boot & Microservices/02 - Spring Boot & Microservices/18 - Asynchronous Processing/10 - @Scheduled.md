# @Scheduled

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-scheduled

*Scheduled is the concrete annotation that turns the scheduled task concept into a working timer driven method.*

![A method annotated Scheduled with a timing attribute specified so the method fires automatically on that timer](../images/spring-boot-microservices-a-to-z-scheduled/1788108185181-279501085.png)

---

## 1. What is @Scheduled?

Scheduled is the annotation applied directly to a method to make it run automatically according to a configured timer.

It requires EnableScheduling to be present before it has any effect at all.

This topic focuses on the annotation's own mechanics while the three specific timing attributes fixed rate fixed delay and cron expression each get a dedicated topic right after this one.

A Scheduled annotated method must return void and accept no parameters which is an important structural limitation worth understanding upfront.

> 💡 **Definition**
> 
> Scheduled is the annotation applied to a void no argument method making it run automatically on a configured recurring timer once scheduling is enabled.

---

## 2. Why @Scheduled Matters

Enabling scheduling alone does nothing until at least one specific method is configured to run on a timer.

Scheduled is exactly that concrete configuration step turning the general capability into real recurring work.

### What @Scheduled Provides

- A declarative way to make a specific method run on a recurring timer
- A required foundation the fixed rate fixed delay and cron topics covered next build on
- An initial delay option for offsetting the very first execution
- A clear structural contract requiring a void no argument method

---

## 3. Analogy: Setting An Actual Alarm

Think of EnableScheduling like turning on alarm capability on a phone while Scheduled is like setting a specific alarm for seven in the morning since the capability alone does nothing without a concrete alarm configured.

> 💡 **Analogy**
> 
> A phone with alarm capability turned on but no alarm set will never wake anyone up. Setting a specific alarm for a specific time is what makes something happen. Scheduled plays that exact same concrete configuring role on top of EnableScheduling.

![A phone with alarm capability turned on but no individual alarm set yet compared to a specific alarm set for seven AM](../images/spring-boot-microservices-a-to-z-scheduled/1788108185747-682489541.png)

---

## 4. Core Concepts

A few core ideas define exactly how Scheduled behaves.

### 4.1 Void No Argument Method Only

Scheduled only works on a method that returns void and accepts no parameters since there is no caller available to supply arguments or receive a return value.

### 4.2 Three Timing Attributes

Fixed rate fixed delay and cron expression are the three timing attributes each explored in its own dedicated topic right after this one.

### 4.3 Single Threaded By Default

Spring runs every Scheduled method on a single background thread by default unless a different task scheduler is explicitly configured.

![Core Scheduled ideas including only works on a void no argument method three timing attributes covered next and single threaded by default](../images/spring-boot-microservices-a-to-z-scheduled/1788108186315-522748283.png)

---

## 5. How It Works

Once scheduling is enabled every Scheduled annotated method is registered and starts firing on its own.

1. The application starts with scheduling enabled
2. A Scheduled annotated method is detected during startup
3. It is registered with the underlying scheduler
4. It fires automatically according to whichever timing attribute was configured

![An application starting with scheduling enabled detecting a Scheduled method registering it with the scheduler and firing according to its timing attribute](../images/spring-boot-microservices-a-to-z-scheduled/1788108186897-869395251.png)

---

## 6. Architecture & Components

Scheduled builds directly on the scheduling infrastructure.

- EnableScheduling as the required prerequisite
- TaskExecutor as the shared abstraction that can underlie a custom scheduler too
- Fixed rate fixed delay and cron expression covered as the concrete timing attributes next
- Distributed scheduling considerations covered later in this module for multi instance deployments

| Without Scheduled | With Scheduled |
|---|---|
| A method never runs automatically on its own | The method runs on its configured timer |

---

## 7. Setup & Configuration

A Scheduled method needs EnableScheduling present at the application level.

**java**

```java
@SpringBootApplication
@EnableScheduling
public class Application { public static void main(String[] args) { SpringApplication.run(Application.class, args); }
}
```

This is the exact same prerequisite and remains required before any Scheduled method has any effect.

---

## 8. Basic Implementation

A basic Scheduled method uses the fixed rate attribute briefly here before its dedicated topic explores it fully.

**java**

```java
@Scheduled(fixedRate = 60000)
public void cleanupExpiredSessions() { sessionRepository.deleteExpired();
}
```

This runs the cleanup method automatically every sixty seconds though the specific meaning of fixedRate is explored fully in the dedicated topic right after this one.

---

## 9. Advanced Concepts

The single threaded default can cause a real scheduling problem worth understanding.

### 9.1 The Single Thread Bottleneck

With only one background thread handling every Scheduled method by default a single slow task can delay every other scheduled task waiting behind it.

### 9.2 Configuring A TaskScheduler Pool

Configuring a proper TaskScheduler pool instead lets scheduled tasks run concurrently avoiding that single thread bottleneck entirely.

![A single background thread handling every scheduled method by default delaying others compared to a TaskScheduler pool letting tasks run concurrently](../images/spring-boot-microservices-a-to-z-scheduled/1788108187498-58388154.png)

---

## 10. Practical / Real-World Usage

A cache warmup job shows the initial delay attribute solving a genuine startup timing problem.

- A cache warmup job needs to run once the application is fully ready
- It is scheduled with an initial delay before its very first run
- That first run waits until the application has finished starting up
- Subsequent runs then follow the configured recurring timing attribute

![A cache warmup job scheduled with an initial delay so the first run waits until the application is fully ready](../images/spring-boot-microservices-a-to-z-scheduled/1788108188064-184991002.png)

---

## 11. Error Handling & Troubleshooting

Most Scheduled related problems come from the structural method requirements or the single threaded default.

| Problem | Likely Cause | Fix |
|---|---|---|
| The annotation appears to have no effect at all | EnableScheduling is missing from the application | Add EnableScheduling as covered in the previous topic |
| A Scheduled method fails to compile or register correctly | The method returns something other than void or accepts parameters | Change the method to return void and accept no parameters |
| Some scheduled tasks run noticeably late | The single default background thread is delayed by a slow earlier task | Configure a TaskScheduler pool as covered in the advanced section |
| The first execution happens too early during startup | No initial delay was configured for that method | Add an initial delay as shown in the practical usage |

> **Note**
> 
> A Scheduled method must return void and accept no parameters. There is no caller to receive a result or supply arguments to a method firing on its own timer.

---

## 12. Testing Performance & Security

### Testing

Verify that a Scheduled method fires at the expected times according to its configured timing attribute.

### Performance

The single threaded default means every scheduled task competes for the same thread unless a proper pool is configured.

### Security

A Scheduled method has no request context to inherit security from and typically needs its own explicit authorization handling.

---

## 13. Best Practices

- Ensure EnableScheduling is present before adding Scheduled methods
- Keep Scheduled methods void and free of parameters as required
- Configure a proper TaskScheduler pool once more than one scheduled task exists
- Use an initial delay when a task should not fire immediately at startup
- Keep individual scheduled methods reasonably fast to avoid delaying others

### Key Takeaway

1. Scheduled is the concrete annotation making the scheduling concept work
2. It requires a void no argument method and EnableScheduling as prerequisites
3. It runs on a single background thread by default unless configured otherwise
4. Its three timing attributes are covered in dedicated topics right after this one

