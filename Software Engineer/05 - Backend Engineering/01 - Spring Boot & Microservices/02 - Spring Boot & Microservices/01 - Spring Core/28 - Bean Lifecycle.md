# Bean Lifecycle

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-bean-lifecycle

*Every topic so far in this course has focused on how a bean gets created and wired together but none of them explained everything that happens before that bean becomes usable or after the application decides to shut down. Bean Lifecycle pulls all of that together describing the complete journey a bean travels through from the moment the container first constructs it to the moment it disappears entirely.*

![A bean moving from instantiation through populating dependencies and initialization callbacks to being ready for use before finally running destruction callbacks](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168991618-635231980.png)

---

## 1. What is Bean Lifecycle?

Bean lifecycle refers to the complete sequence of stages a bean passes through while managed by the Spring container starting with construction and ending with destruction.

Between those two endpoints the container injects dependencies runs any configured initialization logic and eventually keeps the bean ready to serve the rest of the application until shutdown begins.

None of these stages need to be triggered manually by a developer. The container walks through every one of them automatically the moment a bean is requested for the first time.

Every ConnectionPoolBean or similar resource heavy class referenced casually in earlier topics depends on this exact lifecycle to open and close its underlying resources safely.

> 💡 **Definition**
> 
> Bean lifecycle is the complete sequence a bean passes through inside the Spring container including construction dependency injection initialization being ready for use and eventual destruction.

---

## 2. Why Do We Need It?

A class often needs to run setup logic before it is safe to use and cleanup logic before the application shuts down completely.

### 2.1 What Bean Lifecycle Makes Possible

- Running setup logic automatically right after a bean's dependencies are ready
- Running cleanup logic automatically before a bean disappears at shutdown
- Giving external tooling a chance to inspect or modify a bean during creation
- Keeping resource heavy classes safe to construct and safe to shut down

### 2.2 What Would Be Lost Without It

Without a defined lifecycle a developer would need to manually call setup and cleanup methods at exactly the right moment risking resources left open or used before they are ready.

| Without A Managed Lifecycle | With A Managed Lifecycle |
|---|---|
| Setup logic must be triggered manually and correctly | Setup logic runs automatically at a predictable stage |
| Cleanup logic risks being skipped entirely | Cleanup logic runs automatically during shutdown |
| No consistent hook for external tooling to extend a bean | BeanPostProcessor hooks give a consistent extension point |

This consistency is exactly why frameworks built on top of Spring can add their own behaviour to every bean without requiring a single line of change inside application code.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Employee's Journey At A Company**
> 
> A new employee does not start solving real problems the moment they are hired. They get a desk and the tools they need first then go through orientation training before finally becoming fully active at work. Years later when they leave the company they sit through an exit interview and hand back company property before their journey there truly ends. A bean travels through an almost identical journey inside a Spring application. It gets constructed then has its dependencies supplied then runs through any initialization logic before finally becoming ready for the rest of the application to use. When the application shuts down the bean runs its own destruction logic before disappearing from the container entirely.

Just as an employee cannot skip orientation and jump straight to independent work a bean cannot skip dependency injection and jump straight to initialization.

![An employee moving from being hired through onboarding and training to becoming fully active at work before an exit interview and retirement mirroring a bean moving through construction initialization and destruction](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168992006-632926595.png)

---

## 4. Core Concepts

A handful of stages describe the complete lifecycle every bean passes through.

### 4.1 Instantiation Constructs The Object

The container first creates the actual object usually by calling its constructor exactly the way any plain Java object would be created.

At this exact point no dependency has been injected yet which is why relying on an injected field inside a constructor is unsafe and often leads to a confusing null value.

### 4.2 Dependency Injection Populates Fields

Right after construction the container supplies every dependency that class needs whether through a constructor a setter or a field exactly as covered in the Autowired topic.

Only once this step finishes completely does the bean reach a state where every one of its fields can be trusted to hold a real value rather than a placeholder.

### 4.3 Initialization Callbacks Run Once

After every dependency is in place the container runs any configured initialization logic giving the bean a chance to finish setting itself up before use.

This is the safest place to open a connection start a background thread or perform any other setup work that depends on a fully wired bean.

### 4.4 Destruction Callbacks Run At Shutdown

When the application context closes the container runs any configured cleanup logic giving the bean a chance to release resources cleanly.

### 4.5 Destruction Is Not Guaranteed For Every Scope

Destruction callbacks are fully guaranteed for singleton beans but a prototype scoped bean covered in an earlier topic does not receive the same automatic cleanup from the container.

![Bean lifecycle stages showing instantiation constructing the object dependency injection populating fields initialization callbacks running once and destruction callbacks running at shutdown](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168992090-165450593.png)

---

## 5. How It Works

The container follows a longer and more detailed sequence than earlier topics suggested once a bean needs to become ready for use.

1. Spring container constructs the bean instance
2. It injects every declared dependency into that instance
3. It runs BeanPostProcessor logic before initialization
4. It runs the initialization callback followed by BeanPostProcessor logic after initialization

![Spring container constructing a bean injecting its dependencies running BeanPostProcessor before initialization running the initialization callback and running BeanPostProcessor after initialization before the bean becomes ready](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168992241-435982454.png)

---

## 6. Architecture & Components

Two extension points sit at the heart of how the container lets external code participate in this lifecycle.

**java**

```java
public interface BeanPostProcessor { Object postProcessBeforeInitialization(Object bean, String beanName); Object postProcessAfterInitialization(Object bean, String beanName);
}
```

Any bean implementing this interface gets a chance to inspect or even replace every other bean immediately before and immediately after its own initialization callback runs.

| Method | Timing |
|---|---|
| postProcessBeforeInitialization | Runs immediately before the initialization callback |
| postProcessAfterInitialization | Runs immediately after the initialization callback |

---

## 7. Setup & Configuration

The simplest way to hook into initialization is through a method carrying the PostConstruct annotation covered in full in the very next topic.

**java**

```java
@Service
public class ConnectionPoolBean { @PostConstruct public void openPool() { // setup logic runs after dependencies are injected }
}
```

Spring guarantees openPool only runs after every dependency ConnectionPoolBean needs has already been injected successfully.

This guarantee is exactly why opening a resource inside a constructor is considered risky. A constructor runs before dependency injection finishes while PostConstruct waits until it is safe.

---

## 8. Basic Implementation

A slightly larger example shows both an initialization hook and a destruction hook working together on the same class.

**java**

```java
@Service
public class ConnectionPoolBean { @PostConstruct public void openPool() { // opens the underlying connection pool } @PreDestroy public void closePool() { // closes the underlying connection pool cleanly }
}
```

PostConstruct and PreDestroy together cover the two most common lifecycle hooks and both receive their own dedicated deeper coverage in the topics immediately following this one.

Both annotations come from the standard Java platform rather than being specific to Spring which is part of why they remain the preferred choice over older Spring only interfaces.

---

## 9. Advanced Concepts

A couple of deeper points round out the full picture of how a bean's lifecycle can be extended.

### 9.1 Three Ways To Hook Initialization

A developer can use the PostConstruct annotation implement the InitializingBean interface or declare an initMethod attribute on Bean with all three achieving the same underlying goal.

Most modern codebases settle on PostConstruct alone for consistency reserving the other two approaches only for edge cases such as integrating with older third party code.

![Three ways to hook initialization through the PostConstruct annotation the InitializingBean interface or the Bean initMethod attribute alongside BeanPostProcessor running before and after initialization](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168992322-769516409.png)

### 9.2 BeanPostProcessor Runs For Every Bean

A single BeanPostProcessor implementation applies to every bean in the entire container not just one specific class making it a powerful but easily overused extension point.

---

## 10. Practical / Real-World Usage

Real applications lean on this lifecycle constantly for any class managing an external resource.

- A ConnectionPoolBean opening its pool during initialization and closing it during destruction
- A caching bean warming its cache right after dependencies are ready
- A metrics bean registering itself with a monitoring system during initialization
- A file watcher bean stopping its background thread cleanly during destruction

Every one of these examples relies on the exact same guarantee that initialization runs after dependencies are ready and destruction runs before the application fully stops.

![ConnectionPoolBean being constructed having dependencies injected opening its pool during init serving queries during runtime and closing the pool during destroy at application shutdown](../images/spring-boot-microservices-a-to-z-bean-lifecycle/1787168992403-187281670.png)

---

## 11. Error Handling & Troubleshooting

Lifecycle related problems usually trace back to logic running before dependencies are ready or cleanup never running at all.

| Symptom | What It Usually Means |
|---|---|
| NullPointerException inside an initialization method | A dependency has not been injected before that specific hook ran |
| Resource never released after shutdown | No destruction callback was ever configured for that bean |
| Initialization logic runs twice unexpectedly | The bean is not a singleton so the lifecycle repeats per instance |
| BeanPostProcessor changes appear to have no effect | The processor bean itself was not registered correctly |

> **Debugging Tip**
> 
> A NullPointerException inside initialization logic almost always means that specific field is expected to already be injected but the hook chosen runs earlier than assumed.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can load a narrow application context and confirm initialization and destruction logic ran by checking the observable state a hook is expected to change.

This kind of focused test catches lifecycle bugs early long before a resource leak or a missing setup step ever has a chance to surface in a running environment.

### 12.2 Performance

For a singleton bean every lifecycle stage runs exactly once during startup and once during shutdown so the cost never repeats while the application handles requests.

This one time cost model is exactly why heavy setup logic inside an initialization hook rarely becomes a performance concern for a long running application.

### 12.3 Security

Destruction callbacks are worth reviewing carefully since a resource left open due to a missing cleanup hook can quietly become a security or stability concern over time.

A quick audit of every class holding a database connection a thread pool or a file handle is a good practice before shipping a new resource heavy bean to production.

---

## 13. Best Practices

- Keep initialization logic focused on setup rather than heavy business work
- Always pair a resource opening initialization hook with a matching destruction hook
- Prefer PostConstruct and PreDestroy over the older InitializingBean and DisposableBean interfaces
- Use BeanPostProcessor sparingly since it applies to every bean in the container
- Test lifecycle hooks directly rather than assuming they ran correctly

Following these practices keeps every resource heavy bean predictable to construct and safe to shut down even as an application grows to include many similar classes.

### Key Takeaway

1. Bean lifecycle covers the full journey from construction through initialization to eventual destruction
2. Dependencies are always injected before any initialization callback runs
3. BeanPostProcessor lets external code inspect or modify every bean before and after initialization
4. PostConstruct and PreDestroy are the most common way to hook into this lifecycle today

