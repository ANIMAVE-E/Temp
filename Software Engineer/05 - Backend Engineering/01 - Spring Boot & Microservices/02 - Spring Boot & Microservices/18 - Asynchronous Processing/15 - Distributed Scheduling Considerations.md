# Distributed Scheduling Considerations

*Spring Boot & Microservices › Asynchronous Processing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-18-asynchronous-processing/spring-boot-microservices-a-to-z-distributed-scheduling-considerations

*Distributed scheduling considerations address the critical gotcha where a naive Scheduled job fires independently on every instance of a scaled out service causing duplicate work.*

![A service scaled to many instances with a naive scheduled job on each one firing duplicate work simultaneously on every instance](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110622135-750576193.png)

---

## 1. What are Distributed Scheduling Considerations?

Distributed scheduling considerations address what happens to a Scheduled method once a service runs as multiple instances rather than just one.

Every instance of a scaled out service registers and runs the exact same Scheduled configuration completely independently by default.

This means a naive scheduled job fires on every single instance simultaneously producing duplicate work rather than the single execution most jobs need.

A distributed lock built on Redis earlier in this course is the standard way to ensure only one instance runs the job.

> 💡 **Definition**
> 
> Distributed scheduling considerations address preventing a scheduled job from firing redundantly on every instance of a scaled out service typically solved with a distributed lock.

---

## 2. Why Distributed Scheduling Considerations Matter

Every microservices deployment eventually scales a service to more than one instance for availability and throughput.

Without addressing this gap a scheduled job can silently run N times for N instances causing duplicate emails duplicate charges or corrupted shared state.

### What Distributed Scheduling Considerations Provide

- Awareness that a naive scheduled job fires on every instance independently
- A distributed lock pattern ensuring exactly one instance runs a given job
- ShedLock as the concrete common library implementing this pattern
- An alternative dedicated scheduler instance approach for a different deployment style

---

## 3. Analogy: Multiple Bank Branches Reconciling The Same Ledger

Think of every scaled out instance like a bank branch each holding the exact same instruction to reconcile the day's books at midnight where all branches trying to reconcile the same central ledger simultaneously would cause genuine chaos unless a lock ensures only one branch does it.

> 💡 **Analogy**
> 
> Every branch independently reconciling the exact same central ledger at midnight produces conflicting duplicate work. A lock instead lets only one branch perform the reconciliation while every other branch sits that step out entirely. A distributed lock plays that exact same coordinating role across scaled out service instances.

![A bank with several branches each holding the same reconcile instruction with all branches trying to reconcile the same ledger at midnight unless a lock ensures only one does](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110622720-907480372.png)

---

## 4. Core Concepts

A few core ideas define exactly why this problem exists and how it gets solved.

### 4.1 Every Instance Runs Its Own Copy

Each instance of a scaled out service registers and runs the exact same Scheduled configuration completely independently by default.

### 4.2 A Distributed Lock Is Needed

A distributed lock shared across every instance is needed to coordinate which single instance gets to run a given execution.

### 4.3 A Dedicated Scheduler Instance Alternative

An alternative approach runs scheduled work only on a single dedicated deployment rather than solving coordination across every regular instance at all.

![Core distributed scheduling ideas including every instance runs its own copy a distributed lock needed to coordinate and a dedicated scheduler instance as an alternative](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110623287-17695925.png)

---

## 5. How It Works

A distributed lock ensures only one instance wins the race to run a given scheduled execution.

1. A cron scheduled job fires at the same configured moment on every instance
2. Each instance tries to acquire a shared distributed lock
3. One instance wins that lock and runs the job
4. Every other instance skips this particular run entirely

![A cron job firing simultaneously on every instance with each trying to acquire a distributed lock one winning and running the job while others skip it](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110623858-43098677.png)

---

## 6. Architecture & Components

This closing topic ties the entire scheduling cluster back to Redis much earlier in this course.

- Scheduled as the annotation whose method needs this protection
- Redis earlier in this course as the common shared store backing the lock
- ShedLock as the widely used Spring library implementing this pattern concretely
- A dedicated scheduler deployment as an alternative architectural approach entirely

| Approach | Outcome On A Scaled Out Deployment |
|---|---|
| Naive Scheduled with no coordination | Job runs redundantly on every instance |
| Distributed lock via ShedLock | Job runs exactly once regardless of instance count |

---

## 7. Setup & Configuration

ShedLock is added as a dependency and configured against Redis as the shared lock store.

**java**

```java
@Bean
public LockProvider lockProvider(RedisConnectionFactory connectionFactory) { return new RedisLockProvider(connectionFactory);
}
```

This registers Redis as the backing store every instance checks when trying to acquire the shared lock for a given scheduled job.

---

## 8. Basic Implementation

The SchedulerLock annotation wraps a Scheduled method ensuring exactly one instance runs it.

**java**

```java
@Scheduled(cron = "0 0 2 * * *")
@SchedulerLock(name = "nightlyReport")
public void generateNightlyReport() { reportService.generate();
}
```

This ensures the nightly report in the cron expression topic runs exactly once across the entire deployment rather than once per instance.

---

## 9. Advanced Concepts

The dedicated scheduler alternative avoids the coordination problem entirely rather than solving it directly.

### 9.1 The Locking Approach

Every regular instance keeps the exact same Scheduled configuration but a lock ensures only one instance executes any given run.

### 9.2 The Dedicated Scheduler Approach

A separate single instance deployment handles all scheduled work exclusively while every regular scaled instance has no scheduled jobs configured at all avoiding the coordination problem by design.

![Redis used as the shared lock store with ShedLock wrapping the scheduled method so the lock is acquired to run or skipped if already held](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110624419-862004974.png)

---

## 10. Practical / Real-World Usage

A nightly report job on a three instance deployment shows exactly what this protection prevents.

- The nightly report job runs on a service scaled to three instances
- SchedulerLock is applied to the report generation method
- The report is generated exactly once across the entire deployment
- Without this protection the same report would have been generated three separate times

![A nightly report job on a three instance deployment with SchedulerLock applied so the report is generated exactly once instead of three times](../images/spring-boot-microservices-a-to-z-distributed-scheduling-considerations/1788110625004-135133023.png)

---

## 11. Error Handling & Troubleshooting

Most distributed scheduling related problems come from forgetting this protection entirely or misconfiguring the lock.

| Problem | Likely Cause | Fix |
|---|---|---|
| The same report or email arrives multiple times | The Scheduled job has no distributed lock protecting it | Add SchedulerLock as shown in the basic implementation |
| No instance ever seems to run the scheduled job | The lock name conflicts with another job or the lock store is unreachable | Verify a unique lock name and confirm connectivity to the lock store |
| Duplicate work still occurs occasionally under heavy load | Lock expiration was configured too short for the job's actual duration | Extend the lock duration to comfortably cover the job's expected runtime |
| A dedicated scheduler deployment becomes a single point of failure | Only one instance handles all scheduled work with no failover | Consider the locking approach instead if availability of scheduling itself matters |

> **Note**
> 
> Every scaled out service running a Scheduled job needs explicit protection against duplicate execution. This is easy to overlook until a service is scaled beyond one instance.

---

## 12. Testing Performance & Security

### Testing

Simulate multiple instances in a test environment to verify a locked scheduled job runs exactly once rather than once per instance.

### Performance

Acquiring a distributed lock adds a small overhead per scheduled execution which is negligible compared to the cost of duplicate work it prevents.

### Security

The lock store itself such as Redis needs the same access controls elsewhere in this course to prevent unauthorized interference with scheduling coordination.

---

## 13. Best Practices

- Always protect a Scheduled job with a distributed lock once a service scales beyond one instance
- Use a unique lock name per job to avoid accidental collisions between unrelated jobs
- Size lock duration comfortably beyond the job's expected runtime
- Consider a dedicated scheduler deployment when scheduling availability itself is a separate concern
- Test scheduling behavior explicitly under a simulated multi instance deployment

### Key Takeaway

1. A naive Scheduled job fires independently on every instance of a scaled out service
2. A distributed lock backed by Redis ensures exactly one instance runs it
3. ShedLock is the widely used Spring library implementing this pattern concretely
4. This closes the entire scheduling cluster with its most operationally important caveat

