# @PreDestroy

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-predestroy

*The previous topic covered PostConstruct as the guaranteed place to run setup logic right after a bean is wired together. This topic covers its exact mirror image. PreDestroy is the guaranteed place to run cleanup logic right before a bean disappears letting every resource opened during setup get released safely when the application finally shuts down.*

![Application shutdown triggering a PreDestroy method that releases resources before the bean is removed from the container](../images/spring-boot-microservices-a-to-z-predestroy/1787169145869-222136179.png)

---

## 1. What is @PreDestroy?

PreDestroy is an annotation placed on a method that Spring guarantees to run exactly once right before a bean is removed from the container during shutdown.

This makes it the standard place to put cleanup logic that must run before the application stops such as closing a connection pool or stopping a background thread.

Every ConnectionPoolBean referenced across earlier topics in this course relies on exactly this annotation to release its resources safely when the application finally shuts down.

Seeing the exact annotation behind that earlier example completes the picture the previous two topics built up piece by piece across this entire lifecycle cluster.

> 💡 **Definition**
> 
> PreDestroy is an annotation placed on a method that Spring runs exactly once right before a bean is removed from the container giving that bean a final chance to release any resources it holds.

---

## 2. Why Do We Need It?

A resource opened during PostConstruct such as a connection pool or a file handle needs a matching guaranteed place to be closed before the application process exits.

### 2.1 What PreDestroy Makes Possible

- Running cleanup logic automatically right before a bean disappears
- Guaranteeing an open resource gets a real chance to close cleanly
- Keeping cleanup logic close to the setup logic it is meant to undo
- Avoiding leaked connections threads or file handles at shutdown

### 2.2 What Would Be Lost Without It

Without PreDestroy a developer would need to manually call cleanup logic at exactly the right moment risking a resource left open the moment the application process exits.

| Without @PreDestroy | With @PreDestroy |
|---|---|
| Cleanup logic risks being skipped at shutdown | Cleanup logic runs automatically before shutdown completes |
| No standard predictable place for cleanup work | One well known annotation marks the cleanup method |
| Resources like connections or threads risk leaking | Resources get a guaranteed chance to close cleanly |

This guarantee matters most for a long running application where even a small leak repeated across many restarts can eventually exhaust an entire connection pool.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Store Closing Time**
> 
> A store does not simply vanish the moment closing time arrives. The manager still closes out the cash register turns off every light and locks every door before finally leaving for the night. Skipping any one of those steps would leave the store unsafe overnight. PreDestroy plays exactly this closing routine role inside a Spring application. Right before a bean disappears from the container it gets one final chance to close its register in the form of a database connection turn off its lights in the form of a background thread and lock its doors in the form of any other resource it was holding onto.

Just as a store left unlocked overnight invites trouble a bean that skips its own cleanup step risks leaving a resource exposed long after it was still needed.

![A store manager closing the register turning off the lights and locking the doors at closing time mirroring a bean running PreDestroy to release its resources before disappearing from the container](../images/spring-boot-microservices-a-to-z-predestroy/1787169146278-492420449.png)

---

## 4. Core Concepts

A handful of rules explain exactly how PreDestroy behaves once the container reaches shutdown.

### 4.1 Runs Before The Bean Is Destroyed

PreDestroy always runs while the bean instance is still fully intact giving its cleanup logic full access to every field and every injected dependency.

This is exactly what makes it safe to reference an injected dependency inside a PreDestroy method without any risk of that dependency already being torn down.

### 4.2 Runs Exactly Once Per Singleton Bean

For the default singleton scope PreDestroy fires a single time during the entire life of the application right as that application begins shutting down.

This single guaranteed firing is what makes PreDestroy trustworthy enough to hold cleanup logic that must run exactly once no matter how the shutdown was triggered.

### 4.3 No Parameters And No Return Value

A PreDestroy method must take no arguments and return nothing keeping its signature exactly as simple as its PostConstruct counterpart.

Keeping this signature strict avoids any ambiguity about what the container might pass in or expect back reducing the chance of a subtle configuration mistake.

### 4.4 Only Guaranteed For Container Managed Scopes

The container fully manages the complete lifecycle of a singleton bean but does not track a prototype scoped bean the same way which affects whether PreDestroy runs automatically.

### 4.5 Symmetry With PostConstruct

PreDestroy deliberately mirrors PostConstruct in every way that matters including its simple signature and its guarantee to run exactly once for the default singleton scope.

![PreDestroy running before the bean is destroyed running exactly once per singleton bean taking no parameters and returning nothing while remaining guaranteed only for container managed scopes](../images/spring-boot-microservices-a-to-z-predestroy/1787169146366-766885937.png)

---

## 5. How It Works

The container follows a short and predictable sequence once the application context begins closing.

1. Application context begins its shutdown sequence
2. Spring container finds every bean carrying a PreDestroy method
3. It invokes each PreDestroy method while the bean is still intact
4. The bean is then removed from the container entirely

![The application context closing the container finding the method marked PreDestroy invoking it and then removing the bean from the container entirely](../images/spring-boot-microservices-a-to-z-predestroy/1787169146512-161284277.png)

---

## 6. Architecture & Components

Looking at how PreDestroy is declared shows it mirrors PostConstruct exactly as a simple marker annotation.

**java**

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface PreDestroy {
}
```

There is nothing to configure here either. A method either carries this annotation or it does not and the container simply looks for that marker during the shutdown sequence.

| Annotation | Timing |
|---|---|
| PostConstruct | Runs right after dependency injection finishes |
| PreDestroy | Runs right before the bean is removed from the container |

---

## 7. Setup & Configuration

A minimal PreDestroy usage sits directly above a method with no parameters inside any Spring managed bean.

**java**

```java
@Service
public class ConnectionPoolBean { @PreDestroy public void closePool() { // releases every connection held by the pool }
}
```

Spring guarantees closePool runs before ConnectionPoolBean is removed from the container regardless of how the application shutdown itself was triggered.

This holds true whether the shutdown was triggered by a normal application stop or by the underlying process receiving a termination signal from the operating system.

---

## 8. Basic Implementation

A slightly larger example shows PreDestroy paired directly with the matching PostConstruct method that opened the same resource.

**java**

```java
@Service
public class TaskScheduler { private ScheduledExecutorService executor; @PostConstruct public void start() { executor = Executors.newScheduledThreadPool(2); } @PreDestroy public void stop() { executor.shutdown(); }
}
```

Pairing start and stop this way guarantees every background thread TaskScheduler creates during startup also gets shut down cleanly when the application stops.

Without this pairing a background thread created during startup would keep running indefinitely long after the rest of the application had already stopped responding.

---

## 9. Advanced Concepts

Two situations reveal behaviour that goes beyond the simple singleton case covered so far.

### 9.1 Prototype Scoped Beans Behave Differently

The container creates a prototype scoped bean and then largely stops tracking it which means PreDestroy is not called automatically the way it is for a singleton bean.

A developer relying on cleanup for a prototype scoped resource needs to call that cleanup logic manually rather than trusting PreDestroy to handle it automatically.

![A singleton scoped bean running PreDestroy automatically at shutdown compared to a prototype scoped bean where the container never calls PreDestroy automatically](../images/spring-boot-microservices-a-to-z-predestroy/1787169146592-19547809.png)

### 9.2 Exceptions During Shutdown

An exception thrown inside PreDestroy is typically logged rather than allowed to stop the rest of the shutdown sequence since other beans still need their own chance to clean up.

This design choice favours giving every remaining bean a fair chance to clean up over halting the whole shutdown sequence because of one failing method.

---

## 10. Practical / Real-World Usage

Real applications rely on PreDestroy constantly for any class managing a resource that must close cleanly.

- ConnectionPoolBean closing every open database connection during shutdown
- TaskScheduler stopping every background thread it started during startup
- A file watcher bean releasing its file handle before the application exits
- A message queue listener unsubscribing cleanly before the application stops

Every one of these examples relies on the exact same guarantee that PreDestroy runs while the bean is still fully intact and every field remains safely accessible.

![ConnectionPoolBean closing its pool and TaskScheduler stopping its background jobs both through PreDestroy leading to a clean shutdown with no orphaned resources left behind](../images/spring-boot-microservices-a-to-z-predestroy/1787169146685-269127060.png)

---

## 11. Error Handling & Troubleshooting

PreDestroy related problems usually trace back to a resource that was never truly released or a hook that never ran at all.

| Symptom | What It Usually Means |
|---|---|
| Connections or threads leak after shutdown | No PreDestroy method exists for that particular bean |
| PreDestroy never seems to run | The bean is prototype scoped or the annotation sits on the wrong method |
| Shutdown takes an unexpectedly long time | A PreDestroy method is performing slow blocking cleanup work |
| Exception logged during shutdown | A PreDestroy method threw an error while releasing a resource |

> **Debugging Tip**
> 
> When a resource appears to leak after shutdown check whether the owning bean is prototype scoped since the container does not automatically call PreDestroy for that particular scope.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can construct the class directly and call its PreDestroy method manually confirming the exact resource it is meant to release truly gets released.

This same direct testing approach used for PostConstruct in the previous topic applies equally well here since both are ordinary methods once the annotation is set aside.

### 12.2 Performance

PreDestroy runs exactly once per singleton bean during shutdown so its cost only ever affects how long the application takes to stop rather than how it performs while running.

A slow PreDestroy method across many beans can noticeably extend how long a deployment takes to roll over which is worth measuring for any resource heavy service.

### 12.3 Security

PreDestroy is a good place to revoke a temporary credential or close a sensitive connection ensuring nothing stays open longer than the application itself runs.

---

## 13. Best Practices

- Pair every PreDestroy method with the PostConstruct method that opened the same resource
- Keep PreDestroy logic fast since a slow cleanup step delays the entire shutdown
- Avoid relying on PreDestroy for a prototype scoped bean without manual handling
- Log any failure inside PreDestroy rather than letting it disappear silently
- Test cleanup logic directly rather than assuming it ran correctly during shutdown

Following these practices keeps every resource heavy bean safe to shut down even as an application grows to include many similar classes managing their own resources.

### Key Takeaway

1. PreDestroy marks a method Spring runs once right before a bean is removed from the container
2. It is the natural mirror of PostConstruct and is meant to undo whatever setup logic opened a resource
3. It is fully guaranteed for singleton beans but not automatically called for prototype scoped beans
4. Pairing PostConstruct and PreDestroy together keeps a resource heavy bean safe to open and safe to shut down

