# ApplicationContext Events

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-applicationcontext-events

*ApplicationContext events tell you exactly when the container itself starts refreshes stops or closes. That is separate from any custom event your own code publishes.*

![All beans created leading to a context refreshed event then the application running then a context closed event then beans destroyed](../images/spring-boot-microservices-a-to-z-applicationcontext-events/1788688115989-405955217.png)

---

## 1. What are ApplicationContext Events?

Application Events covered earlier in this module let your own code publish and listen for custom events.

ApplicationContext events are a specific built in set of those events. Spring itself publishes them as the container moves through its own lifecycle.

They fire automatically with no code required to trigger them.

A listener just needs to declare which lifecycle event it cares about.

> 💡 **Definition**
> 
> ApplicationContext events are built in events Spring publishes automatically as the container itself starts refreshes stops and closes. They let application code react to those exact lifecycle moments.

---

## 2. Why ApplicationContext Events Matter

Some setup and teardown logic genuinely needs to know about the container's own state rather than any single bean's lifecycle.

Listening for these events avoids fragile workarounds like polling a flag or guessing when startup finished.

### What These Events Provide

- A reliable signal for exactly when the container has fully finished starting up
- A clean hook for warming caches or logging readiness once every bean exists
- A way to react to context shutdown before the JVM actually exits
- Built in events that require zero manual publishing code

---

## 3. Analogy: A Building's Public Address System

Think of ApplicationContext events like the announcements a building manager makes over a public address system.

> 💡 **Analogy**
> 
> A building manager announces when the doors open for the day. A separate announcement goes out once the building is fully staffed and ready for visitors. A final announcement covers closing time at night. Tenants never need to ask the manager directly. They just listen for the announcement that matters to them. ApplicationContext events work the same way. Spring announces its own major lifecycle moments. Any bean that cares can simply listen for the one it needs.

![A building manager announcement branching into a ready listener or a shutdown listener depending on the announcement](../images/spring-boot-microservices-a-to-z-applicationcontext-events/1788688116610-541158336.png)

---

## 4. Core Concepts

Four built in events cover the full lifecycle of the container.

### 4.1 ContextRefreshedEvent

Published once the ApplicationContext is fully initialized. Every bean exists by this point and the container is ready to serve requests.

### 4.2 ContextStartedEvent

Published when start is explicitly called on the context. This one only matters for beans implementing Lifecycle.

### 4.3 ContextStoppedEvent

Published when stop is explicitly called. It only matters to Lifecycle beans too and stays distinct from a full shutdown.

### 4.4 ContextClosedEvent

Published when the context is being closed permanently. It fires right before beans get destroyed. That gives code one last chance to react before shutdown.

---

## 5. How It Works

These events publish automatically at fixed points as the container manages its own state.

1. The application starts and Spring begins creating and wiring every bean
2. Once every bean is fully created and wired Spring publishes a ContextRefreshedEvent
3. Any bean implementing ApplicationListener or annotated with @EventListener for that type runs its logic
4. The application runs normally for as long as it stays up
5. When shutdown begins Spring publishes a ContextClosedEvent before destroying any bean
6. Listeners for that event run their cleanup logic while the beans they depend on are still alive

---

## 6. Architecture & Components

These events flow through the exact same publisher and listener mechanism as any custom application event.

- The ApplicationContext itself acting as the publisher for these specific events
- ApplicationListener implementations or @EventListener annotated methods that subscribe to them
- The ApplicationEventMulticaster that dispatches the event to every matching listener

| Event | Fires When | Typical Use |
|---|---|---|
| ContextRefreshedEvent | All beans are created and wired | Warm caches log a ready message run startup checks |
| ContextStartedEvent | start() called on the context | Resume Lifecycle beans such as message listeners |
| ContextStoppedEvent | stop() called on the context | Pause Lifecycle beans without a full shutdown |
| ContextClosedEvent | Context is closing permanently | Flush buffers or log a shutdown message before beans are destroyed |

---

## 7. Setup & Configuration

No special configuration is required. The framework itself publishes these events for every Spring Boot application automatically.

**java**

```java
@Component
public class StartupLogger {

    private static final Logger log = LoggerFactory.getLogger(StartupLogger.class);

    @EventListener(ContextRefreshedEvent.class)
    public void onReady() {
        log.info("Application context fully initialized and ready to serve traffic");
    }
}
```

@EventListener with the event type as its argument is enough to subscribe. No extra registration step is needed anywhere.

---

## 8. Basic Implementation

A cache warmer is a common real use for ContextRefreshedEvent. A graceful shutdown log fits ContextClosedEvent just as naturally.

**java**

```java
@Component
public class CacheWarmer {

    private final ProductCache productCache;

    public CacheWarmer(ProductCache productCache) {
        this.productCache = productCache;
    }

    @EventListener(ContextRefreshedEvent.class)
    public void warmCache() {
        productCache.preloadTopSellingProducts();
    }

    @EventListener(ContextClosedEvent.class)
    public void onShutdown() {
        productCache.flushPendingWrites();
    }
}
```

The same bean can listen for more than one lifecycle event. This keeps related startup and shutdown logic together in one place.

---

## 9. Advanced Concepts

One subtlety trips up developers coming from applications with multiple contexts such as certain web setups with a parent and child context.

### 9.1 ContextRefreshedEvent Firing More Than Once

In an application with a parent and child ApplicationContext ContextRefreshedEvent fires once per context. A listener registered without care can end up running twice. Checking the event's getApplicationContext against the expected context avoids that surprise. Scoping the listener bean to the right context works just as well.

### 9.2 CommandLineRunner as an Alternative

For simple one time startup logic CommandLineRunner and ApplicationRunner covered next in this module are often a more direct choice than listening for ContextRefreshedEvent.

---

## 10. Practical / Real-World Usage

A service that needs to confirm downstream dependencies are reachable before reporting itself as healthy is a good real world fit.

- The application finishes creating every bean including a database connection pool and a Kafka producer
- A listener for ContextRefreshedEvent runs a lightweight connectivity check against both dependencies
- A passing check makes the listener log that the service is fully ready
- A failing check makes the listener log a clear warning instead of letting the failure surface later as a confusing runtime error

---

## 11. Error Handling & Troubleshooting

Most confusion around these events comes from timing assumptions that turn out wrong.

| Problem | Likely Cause | Fix |
|---|---|---|
| A listener never runs | The method is missing @EventListener or the parameter type does not match the event class | Confirm the method signature matches exactly and the class is a Spring managed bean |
| ContextRefreshedEvent runs twice | A parent and child context both publish the event and the listener exists in both | Scope the listener bean to a single context or check the event's source context |
| An exception inside a listener breaks startup | By default a synchronous listener's exception propagates back through context refresh | Catch and log exceptions inside the listener rather than letting startup fail on a non critical check |
| Shutdown logic never runs | The listener targets ContextStoppedEvent instead of ContextClosedEvent and stop() was never called | Use ContextClosedEvent for logic that must run during a normal application shutdown |

> **Note**
> 
> Wrap non critical logic inside a ContextRefreshedEvent listener in a try catch block. An unhandled exception there can prevent the application from starting at all.

---

## 12. Testing Performance & Security

### Testing

In a @SpringBootTest publish the event manually or simply start the context. Then verify the listener's observable side effect such as a populated cache.

### Performance

Keep ContextRefreshedEvent listeners fast. Heavy work here directly delays how long the application takes to report itself as ready.

### Security

Avoid logging sensitive configuration values inside a startup listener even though it feels like a convenient place to dump the current configuration for debugging.

---

## 13. Best Practices

- Use ContextRefreshedEvent for logic that genuinely needs every bean to already exist
- Use ContextClosedEvent for cleanup that must run before beans are destroyed
- Keep listener logic fast and side effect focused rather than doing heavy computation inline
- Guard against a listener firing more than once in multi context setups
- Prefer CommandLineRunner for simple one time startup tasks that do not specifically need the refresh event

### Key Takeaway

1. ApplicationContext events are built in signals Spring publishes automatically during its own lifecycle
2. ContextRefreshedEvent and ContextClosedEvent are the two most commonly used in real applications
3. They use the exact same @EventListener mechanism as any custom application event
4. Keeping listeners fast and defensive avoids surprising startup or shutdown behavior

