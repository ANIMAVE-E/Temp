# Scheduled Tasks

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-scheduled-tasks

*Scheduled tasks run automatically on their own timer without any external caller triggering them unlike the Async work which always needs a specific call to start it.*

![No external caller needed with a timer firing on its own so work runs automatically](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108085981-476009664.png)

---

## 1. What are Scheduled Tasks?

A scheduled task is work that runs on a predetermined recurring timer entirely on its own without any external caller triggering it.

This is fundamentally different from Async earlier in this module which always runs in direct response to a specific caller's request.

Enabling this capability requires EnableScheduling at the application level mirroring the exact same pattern for EnableAsync and EnableCaching.

The concrete Scheduled annotation and the specific timing strategies behind it are covered in the topics right after this one.

> 💡 **Definition**
> 
> A scheduled task is work that runs automatically on its own recurring timer entirely independent of any specific external caller triggering it.

---

## 2. Why Scheduled Tasks Matter

Some work needs to happen on a timer such as periodic cleanup rather than in response to any specific user action.

Scheduled tasks give a clean declarative way to express that kind of recurring automatic work.

### What Scheduled Tasks Provide

- Automatic recurring execution with no external trigger required
- A clean fit for periodic cleanup batch jobs and health checks
- A clear conceptual contrast with Async which always needs a caller
- The foundation the Scheduled annotation and timing strategies covered next build directly on

---

## 3. Analogy: A Daily Calendar Reminder

Think of a scheduled task like a daily calendar reminder that fires every morning at nine regardless of whether anyone specifically asked for it that particular day.

> 💡 **Analogy**
> 
> A specific errand someone hands you right now is like Async since it needs an explicit trigger from a caller. A daily calendar reminder fires on its own schedule with nobody asking for it that specific day. Scheduled tasks play that exact same automatic recurring role.

![A calendar app with a daily reminder firing at nine every morning with no one needing to ask for it that specific day](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108086533-175611936.png)

---

## 4. Core Concepts

A few core ideas define what makes scheduled tasks distinct.

### 4.1 Runs On Its Own Timer

A scheduled task fires according to its own configured timer completely independent of any request or caller.

### 4.2 Differs From Async

Async always requires a specific caller to trigger it while scheduled work needs no trigger at all.

### 4.3 Requires EnableScheduling

Scheduling must be explicitly enabled at the application level exactly like the EnableAsync and EnableCaching patterns elsewhere in this course.

![Core scheduled task ideas including runs on its own timer differs from Async and requires EnableScheduling](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108087097-344056374.png)

---

## 5. How It Works

Once enabled a scheduler registers each configured timer and fires it repeatedly on its own.

1. The application starts up with scheduling enabled
2. A scheduler registers each configured timer
3. The timer fires repeatedly on its own according to that configuration
4. The scheduled method runs each and every time the timer fires

![An application starting with scheduling enabled registering a timer that fires repeatedly with the scheduled method running each time](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108087681-625738362.png)

---

## 6. Architecture & Components

Scheduled tasks share several underlying mechanisms elsewhere in this module.

- EnableScheduling as the required application level switch
- TaskExecutor as the shared abstraction that can underlie scheduled execution too
- The Scheduled annotation covered in the next topic as the concrete implementation
- Fixed rate fixed delay and cron expression covered later as the specific timing strategies

| Approach | Trigger |
|---|---|
| Async | A specific external caller |
| Scheduled task | Its own configured recurring timer |

---

## 7. Setup & Configuration

EnableScheduling must be present before any scheduled task can run.

**java**

```java
@SpringBootApplication
@EnableScheduling
public class Application { public static void main(String[] args) { SpringApplication.run(Application.class, args); }
}
```

This mirrors the EnableAsync setup and is the required first step before the concrete Scheduled annotation covered next has any effect.

---

## 8. Basic Implementation

A conceptual scheduled method shows the shape of this pattern before the concrete Scheduled annotation is introduced in the next topic.

**java**

```java
public void cleanupExpiredSessions() { sessionRepository.deleteExpired();
}
```

This method itself represents ordinary work that becomes a genuine scheduled task once the Scheduled annotation covered next is applied to it.

---

## 9. Advanced Concepts

The contrast with Async clarifies exactly when each approach fits.

### 9.1 Async Needs A Trigger

Async always runs in direct response to a specific caller and runs exactly once for that specific call.

### 9.2 Scheduled Work Runs Repeatedly On Its Own

Scheduled work instead runs repeatedly on its own timer with no caller involved at all regardless of how many times it fires.

![Async triggered by a specific caller running once compared to scheduled work running on a timer repeatedly on its own](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108088261-927201400.png)

---

## 10. Practical / Real-World Usage

A stale session cleanup job shows scheduled tasks delivering exactly the automatic recurring behavior they are designed for.

- A stale session cleanup job needs to run periodically
- It runs every night automatically without anyone needing to trigger it
- No incoming request ever directly causes this cleanup to happen
- The application simply cleans up on its own schedule regardless of traffic

![A stale session cleanup job running every night automatically with no incoming request ever directly triggering it](../images/spring-boot-microservices-a-to-z-scheduled-tasks/1788108088814-663311350.png)

---

## 11. Error Handling & Troubleshooting

Most scheduled task problems at this conceptual level come from missing the required prerequisite.

| Problem | Likely Cause | Fix |
|---|---|---|
| Scheduled work never seems to run at all | EnableScheduling is missing from the application | Add EnableScheduling as shown in the setup section |
| Work meant to be recurring only ever runs once | The wrong annotation or a manual one time call was used instead | Verify the Scheduled annotation covered next is applied |
| A scheduled task is confused with an Async method | The two mechanisms were mixed up in design | Use scheduled tasks for timer driven work and Async for caller triggered work |
| Scheduled work runs at an unexpected frequency | The specific timing configuration does not match what was intended | Review the timing strategy covered in the following topics |

> **Note**
> 
> Scheduled tasks and Async solve different problems. Use scheduling for work that needs to happen on its own timer and Async for work triggered by a specific caller.

---

## 12. Testing Performance & Security

### Testing

Verify that scheduled work fires according to its configured timer without requiring any external trigger.

### Performance

Scheduled work runs independently of request traffic so its performance impact should be evaluated separately from normal application load.

### Security

Scheduled work has no incoming request to inherit a security context from and typically needs its own explicit authorization considerations.

---

## 13. Best Practices

- Always add EnableScheduling before expecting any scheduled task to run
- Use scheduling for timer driven work rather than caller triggered work
- Keep scheduled work focused on tasks like cleanup batch jobs and health checks
- Consider the distributed scheduling considerations covered later in this module for multi instance deployments
- Design explicit authorization for scheduled work since no request context exists

### Key Takeaway

1. A scheduled task runs on its own recurring timer with no external trigger required
2. It differs fundamentally from Async which always needs a specific caller
3. It requires EnableScheduling mirroring the pattern for Async and caching
4. This sets up the concrete Scheduled annotation and timing strategies covered next

