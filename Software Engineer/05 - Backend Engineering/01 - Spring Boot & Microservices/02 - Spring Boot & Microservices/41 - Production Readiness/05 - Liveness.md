# Liveness

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-liveness

*Liveness tells the outside world whether a Spring Boot process is healthy enough to keep running at all.*

![A running process being checked for correct internal state and triggering a restart when it is not](../images/spring-boot-microservices-a-to-z-liveness/1788694570212-71711096.png)

---

## 1. What is Liveness?

Liveness is the second of the two availability states alongside the readiness covered in the previous topic.

It answers a different question than readiness does. Should this process keep running or does it need to be restarted.

An application can be technically responding to requests yet be stuck in a broken internal state that will never recover on its own.

Liveness exists specifically to catch that situation.

Kubernetes and similar platforms use liveness to decide when to kill and restart a container.

> 💡 **Definition**
> 
> Liveness is an availability state that reports whether a Spring Boot process is in a correct enough internal state to justify letting it keep running.

---

## 2. Why Liveness Matters

Some failures such as a deadlock or a corrupted internal cache cannot be fixed by anything short of a restart.

Liveness gives a platform a clear automated signal for exactly when that restart should happen.

### What Liveness Provides

- A dedicated signal focused purely on whether a restart is needed
- A way for application code to explicitly declare itself broken
- Integration with Kubernetes liveness probes out of the box
- A clean separation from readiness so traffic routing and restarts are decided independently

---

## 3. Analogy: A Night Watchman's Pulse Check

Think of liveness like a supervisor checking that a night watchman is actually conscious and not just standing still.

> 💡 **Analogy**
> 
> A building's night watchman might appear to be standing at his post from a distance. A supervisor doing rounds actually checks his pulse and asks a quick question to confirm he is truly alert rather than having quietly passed out on his feet. If he fails that check the supervisor does not wait around hoping he recovers. A replacement gets called in immediately. Spring Boot liveness performs that same blunt check on a running process. If the process reports itself broken the platform replaces it without hesitation.

![A watchman undergoing a pulse check that fails leading to a replacement being called](../images/spring-boot-microservices-a-to-z-liveness/1788694570878-791630780.png)

---

## 4. Core Concepts

Liveness mirrors the readiness mechanism covered earlier but with a different purpose.

### 4.1 LivenessState

This enum has two values. CORRECT and BROKEN.

### 4.2 The Liveness Health Group

Actuator exposes this state at /actuator/health/liveness as its own dedicated group.

### 4.3 Declaring Broken State

Application code can publish an AvailabilityChangeEvent marking liveness as BROKEN once it detects an unrecoverable condition.

### 4.4 Restart Versus Reroute

A failed liveness check causes a restart. A failed readiness check only pauses traffic. This distinction matters and is easy to mix up.

---

## 5. How It Works

Liveness starts optimistic and only changes when the application explicitly says otherwise.

1. The application starts and liveness begins as CORRECT
2. It stays CORRECT by default for the entire life of the process
3. Application code detects an unrecoverable internal problem such as a stuck background thread
4. It publishes an AvailabilityChangeEvent marking liveness as BROKEN
5. The platform liveness probe observes the BROKEN state and restarts the container

---

## 6. Architecture & Components

Liveness reuses the same underlying availability infrastructure as readiness.

- The shared AvailabilityState abstraction both signals build on
- The liveness health group exposed at its own endpoint
- Application code deciding when a condition is truly unrecoverable
- The platform probe that restarts the container on a BROKEN state

| Signal | Question It Answers | Platform Action On Failure |
|---|---|---|
| Readiness | Can this instance take traffic right now | Traffic gets withheld from this instance |
| Liveness | Should this process keep running at all | The container gets killed and restarted |

---

## 7. Setup & Configuration

The liveness group is enabled through the same probe property covered for readiness.

**yaml**

```yaml
management:
  endpoint:
    health:
      probes:
        enabled: true
  health:
    livenessstate:
      enabled: true
```

---

## 8. Basic Implementation

A background worker can report itself broken once it detects it is permanently stuck.

**java**

```java
@Component
public class QueueWorker {

    private final ApplicationEventPublisher publisher;
    private volatile boolean stuck = false;

    public QueueWorker(ApplicationEventPublisher publisher) {
        this.publisher = publisher;
    }

    public void onFatalProcessingError() {
        stuck = true;
        AvailabilityChangeEvent.publish(publisher, this, LivenessState.BROKEN);
    }
}
```

Once this event fires the liveness endpoint reports BROKEN and the platform restarts the container on its next probe check.

---

## 9. Advanced Concepts

Two nuances shape how liveness gets used safely in practice.

### 9.1 Avoiding False Positives

A liveness check should never depend on an external dependency such as a database. A brief outage in a dependency would otherwise cause needless restarts.

### 9.2 Restart Loops

If the underlying bug is not actually fixed by a restart the container may enter a repeating crash loop. Liveness should only ever be tied to conditions a restart genuinely resolves.

---

## 10. Practical / Real-World Usage

A batch processing service uses liveness to recover automatically from a rare deadlock.

- A background thread pool occasionally deadlocks under a specific race condition
- A watchdog thread detects that no progress has been made for several minutes
- It publishes an AvailabilityChangeEvent marking liveness as BROKEN
- Kubernetes restarts the pod and the fresh process starts clean

---

## 11. Error Handling & Troubleshooting

Liveness misconfiguration tends to cause either missing restarts or far too many of them.

| Problem | Likely Cause | Fix |
|---|---|---|
| A stuck instance never gets restarted | No liveness probe is configured on the platform side | Point the platform liveness probe at /actuator/health/liveness |
| Instances restart constantly during a dependency outage | Liveness was wired to an external dependency check | Move that dependency check into readiness instead of liveness |
| A container enters a repeated crash loop | The underlying bug is not actually fixed by restarting | Investigate the root cause rather than relying on liveness to paper over it |

> **Note**
> 
> Never wire liveness to anything outside the process itself. A database outage should pause traffic through readiness and never trigger a restart through liveness.

---

## 12. Testing Performance & Security

### Testing

Publish a BROKEN AvailabilityChangeEvent in a test and assert the liveness health group reflects it correctly.

### Performance

Like readiness a liveness read is effectively free since it is just an in memory state check.

### Security

Restrict the liveness endpoint to internal platform access the same way the readiness endpoint should be restricted.

---

## 13. Best Practices

- Reserve liveness strictly for conditions a restart can actually fix
- Never let an external dependency check influence the liveness signal
- Use readiness instead of liveness for anything related to traffic routing
- Keep the logic that flips liveness simple and easy to reason about
- Monitor restart frequency to catch a crash loop caused by a bad liveness signal

### Key Takeaway

1. Liveness reports whether a process should keep running or be restarted
2. It is distinct from readiness which only controls traffic routing
3. AvailabilityChangeEvent with LivenessState.BROKEN triggers a platform restart
4. Liveness should only ever depend on conditions internal to the process itself

