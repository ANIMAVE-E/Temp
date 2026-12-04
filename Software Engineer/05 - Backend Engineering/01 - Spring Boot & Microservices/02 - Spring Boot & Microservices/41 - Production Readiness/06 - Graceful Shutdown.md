# Graceful Shutdown

*Spring Boot & Microservices › Production Readiness*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-41-production-readiness/spring-boot-microservices-a-to-z-graceful-shutdown

*Graceful shutdown lets a Spring Boot application finish the work it is already doing before the process actually stops.*

![A shutdown signal being received then in flight requests finishing before the process exits cleanly](../images/spring-boot-microservices-a-to-z-graceful-shutdown/1788694571462-171201700.png)

---

## 1. What is Graceful Shutdown?

A plain shutdown simply kills the process immediately and drops whatever was in progress.

Graceful shutdown instead gives an application a window of time to wrap up active requests first.

Spring Boot supports this natively through the embedded web server rather than requiring custom shutdown hooks.

It connects directly to the readiness signal covered earlier in this module since a well behaved shutdown flips readiness before anything else happens.

Without it a rolling deployment or a scale down event can quietly drop live requests.

> 💡 **Definition**
> 
> Graceful shutdown is a Spring Boot feature that stops accepting new requests and waits for in flight requests to complete before the application process exits.

---

## 2. Why Graceful Shutdown Matters

Deployments and autoscaling both regularly terminate running instances.

Without graceful shutdown every one of those terminations risks cutting off a real user request mid response.

### What Graceful Shutdown Provides

- A bounded window for active requests to finish naturally
- Rejection of brand new requests once shutdown has begun
- A predictable timeout so shutdown never hangs forever
- Cleaner rolling deployments with far fewer dropped requests

---

## 3. Analogy: An Airplane's Controlled Descent

Think of graceful shutdown like a pilot bringing a plane down through a planned descent instead of simply cutting the engines.

> 💡 **Analogy**
> 
> A pilot preparing to land does not just switch the engines off mid flight. Passengers get seated tray tables get stowed and the plane descends through a controlled sequence that ends safely on the runway. Only once every passenger is off does the plane actually power down. A Spring Boot instance shutting down gracefully follows that same pattern. It stops taking new passengers in the form of new requests and lands the ones already on board before finally powering off.

![A descent beginning with no new boarding allowed leading to a safe landing](../images/spring-boot-microservices-a-to-z-graceful-shutdown/1788694572062-345160332.png)

---

## 4. Core Concepts

A short list of properties and lifecycle hooks makes graceful shutdown work.

### 4.1 server.shutdown

Setting this to graceful switches the embedded server into the graceful shutdown mode instead of an immediate stop.

### 4.2 spring.lifecycle.timeout-per-shutdown-phase

This bounds how long Spring Boot waits for in flight work to finish before forcing the process to stop anyway.

### 4.3 SmartLifecycle

Beans implementing this interface can participate in an ordered shutdown sequence alongside the web server itself.

### 4.4 Kubernetes preStop Hooks

On Kubernetes a preStop hook combined with terminationGracePeriodSeconds gives extra time for a load balancer to stop sending new traffic before the shutdown signal even arrives.

---

## 5. How It Works

Graceful shutdown runs through a fixed sequence once a termination signal arrives.

1. The platform sends a termination signal such as SIGTERM to the process
2. Spring Boot stops the embedded web server from accepting new requests
3. Requests already in progress continue running normally
4. Spring Boot waits up to the configured timeout for those requests to finish
5. Once every request finishes or the timeout expires the application context closes

---

## 6. Architecture & Components

Graceful shutdown touches several layers of a running application at once.

- The embedded web server such as Tomcat or Netty stopping new connections
- In flight request threads finishing their current work
- SmartLifecycle beans releasing resources in a defined order
- The platform's own grace period allowing time before a hard kill

| Setting | Purpose | Typical Value |
|---|---|---|
| server.shutdown | Chooses graceful over immediate shutdown | graceful |
| spring.lifecycle.timeout-per-shutdown-phase | Caps how long shutdown waits | 20s to 30s |
| terminationGracePeriodSeconds | Kubernetes level grace period for the whole pod | 30s or higher |

---

## 7. Setup & Configuration

Enabling graceful shutdown in a Spring Boot application is a two line property change.

**yaml**

```yaml
server:
  shutdown: graceful
spring:
  lifecycle:
    timeout-per-shutdown-phase: 30s
```

---

## 8. Basic Implementation

A bean can hook into the shutdown sequence to close a resource cleanly.

**java**

```java
@Component
public class QueueConnectionLifecycle implements SmartLifecycle {

    private volatile boolean running = false;

    @Override
    public void start() {
        running = true;
    }

    @Override
    public void stop() {
        // close the queue connection cleanly here
        running = false;
    }

    @Override
    public boolean isRunning() {
        return running;
    }
}
```

Spring Boot calls stop on this bean as part of the same ordered shutdown sequence that drains web requests.

---

## 9. Advanced Concepts

Two refinements matter once graceful shutdown runs inside a real orchestrated environment.

### 9.1 Coordinating With Readiness

A well tuned deployment flips readiness to refusing traffic slightly before the shutdown signal arrives so the load balancer has already stopped sending new requests.

### 9.2 Async And Scheduled Work

Background tasks started through @Async or @Scheduled need their own executor shutdown handling since graceful shutdown alone only covers the web layer.

---

## 10. Practical / Real-World Usage

A rolling deployment of an order service benefits directly from graceful shutdown.

- Kubernetes marks a pod for termination during a rolling update
- The pod stops receiving new traffic once readiness flips
- The application finishes the handful of requests still in flight
- The pod exits cleanly well within its termination grace period

---

## 11. Error Handling & Troubleshooting

Most graceful shutdown problems come down to a timeout that is either too short or never configured.

| Problem | Likely Cause | Fix |
|---|---|---|
| Requests get cut off during a deployment | server.shutdown was left at its immediate default | Set server.shutdown to graceful |
| Shutdown takes far longer than expected | A long running request or background task blocks the shutdown phase | Investigate slow requests and add reasonable timeouts to them |
| The container gets force killed before finishing | The Kubernetes grace period is shorter than the configured shutdown timeout | Raise terminationGracePeriodSeconds above the shutdown timeout |

> **Note**
> 
> Always keep the Kubernetes termination grace period longer than the Spring Boot shutdown timeout. Otherwise the platform kills the process before it ever gets the chance to finish gracefully.

---

## 12. Testing Performance & Security

### Testing

Send a shutdown signal to a running instance during a load test and confirm no in flight request gets an error.

### Performance

A long shutdown timeout slows down deployments overall so tune it to match realistic request durations rather than picking an arbitrarily large number.

### Security

Ensure any cleanup logic in a SmartLifecycle bean does not skip closing sensitive resources like open database sessions.

---

## 13. Best Practices

- Always enable server.shutdown as graceful in any production deployment
- Set a timeout that comfortably covers the slowest realistic request
- Keep the platform grace period longer than the shutdown timeout
- Coordinate shutdown with readiness so traffic stops before the signal even arrives
- Give background executors their own clean shutdown path

### Key Takeaway

1. Graceful shutdown stops new requests while letting in flight requests finish
2. server.shutdown and spring.lifecycle.timeout-per-shutdown-phase control the behavior
3. SmartLifecycle beans can participate in the same ordered shutdown sequence
4. Coordinating shutdown with readiness produces the cleanest possible deployments

