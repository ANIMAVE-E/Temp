# Bean Initialization

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-bean-initialization

*Bean initialization is the sequence Spring runs to turn a plain class into a fully usable managed bean.*

![An instance being created then dependencies injected then init callbacks running before the bean is ready](../images/spring-boot-microservices-a-to-z-bean-initialization/1788694666827-536786803.png)

---

## 1. What is Bean Initialization?

Bean initialization is the process Spring follows to construct wire and prepare every managed bean.

It happens for every single bean during the startup sequence covered in the previous topic.

Each bean moves through the same general stages regardless of how it was declared.

Slow or poorly ordered initialization work is one of the biggest contributors to a slow application boot.

Understanding this sequence makes it possible to spot exactly where startup time is actually going.

> 💡 **Definition**
> 
> Bean initialization is the sequence of instantiation dependency injection and lifecycle callbacks Spring runs to prepare a managed bean for use.

---

## 2. Why Bean Initialization Matters

Every bean in a Spring application goes through this same pipeline whether it is tiny or complex.

Understanding the pipeline explains both startup cost and a wide range of confusing dependency errors.

### What This Pipeline Provides

- A predictable order for constructing and wiring every bean
- A clear set of extension points for custom setup logic
- A consistent place for dependency injection to actually happen
- A foundation the rest of the framework relies on

---

## 3. Analogy: A New Employee Onboarding Line

A new hire does not start doing real work the moment they walk through the door.

> 💡 **Analogy**
> 
> A new employee first gets a desk and a badge. Next they receive the equipment and accounts they actually need to do the job. Only after that do they attend an orientation session that finally makes them ready for real work. A Spring bean follows the exact same path. It first gets constructed as a bare object. Next its dependencies get injected. Finally any initialization callback runs before the bean is considered ready for use anywhere in the application.

![A desk being assigned then equipment provided then orientation completing before the employee is ready for work](../images/spring-boot-microservices-a-to-z-bean-initialization/1788694667427-439860600.png)

---

## 4. Core Concepts

A handful of stages and extension points make up the full initialization pipeline.

### 4.1 Instantiation

Spring creates a raw instance of the bean class using its constructor.

### 4.2 Dependency Injection

Constructor field or setter injection populates the bean with the other beans it depends on.

### 4.3 Aware Interfaces

Interfaces like BeanNameAware or ApplicationContextAware give a bean access to framework internals during setup.

### 4.4 Initialization Callbacks

@PostConstruct methods and the InitializingBean interface both run custom setup logic once dependency injection is complete.

### 4.5 BeanPostProcessor

A BeanPostProcessor can inspect or wrap every bean both before and after its initialization callback runs.

---

## 5. How It Works

The container walks through the same ordered pipeline for every bean it manages.

1. The container resolves the bean definition and its dependency graph
2. A raw instance is created through the bean's constructor
3. Dependencies are injected into fields setters or the constructor itself
4. Any Aware interfaces are satisfied with framework references
5. BeanPostProcessor implementations run their before initialization logic
6. @PostConstruct methods and InitializingBean callbacks execute
7. BeanPostProcessor implementations run their after initialization logic and the bean is now ready

---

## 6. Architecture & Components

A small set of framework pieces cooperate to drive this pipeline.

- The BeanFactory responsible for creating and wiring beans
- BeanDefinition metadata describing how each bean should be built
- BeanPostProcessor implementations that hook into the pipeline
- Lifecycle callback annotations and interfaces a bean can implement

| Mechanism | When It Runs | Typical Use |
|---|---|---|
| Constructor injection | During instantiation | Providing required dependencies |
| @PostConstruct | After dependency injection | Custom setup logic |
| BeanPostProcessor | Around initialization | Cross cutting framework behavior |

---

## 7. Setup & Configuration

No special configuration is required to use standard lifecycle callbacks in a Spring Boot application.

**java**

```java
@Component
public class ReportingService {

    @PostConstruct
    public void warmUpCache() {
        // runs once dependencies are injected
    }
}
```

Adding @PostConstruct to a method is enough for Spring to call it automatically at the right point.

---

## 8. Basic Implementation

A bean that needs one time setup work after its dependencies exist is a common pattern.

**java**

```java
@Component
public class PricingEngine implements InitializingBean {

    private final PricingRulesRepository repository;
    private Map<String, BigDecimal> rulesCache;

    public PricingEngine(PricingRulesRepository repository) {
        this.repository = repository;
    }

    @Override
    public void afterPropertiesSet() {
        this.rulesCache = repository.loadAllRules();
    }
}
```

The repository dependency is guaranteed to be fully set before afterPropertiesSet runs and loads the cache.

---

## 9. Advanced Concepts

Two refinements matter once initialization work starts affecting real startup time.

### 9.1 Ordering Between Beans

@DependsOn forces one bean to finish initializing before another bean starts even without a direct dependency.

### 9.2 Expensive Initialization Work

Heavy work inside a @PostConstruct method directly extends application startup. Lazy initialization covered later in this module can defer that cost.

---

## 10. Practical / Real-World Usage

Picture a service that must load a large set of pricing rules into memory before it can serve any request.

- The bean declares the rules repository as a constructor dependency
- An afterPropertiesSet method loads and caches the rules once dependencies are injected
- Every later request reads from the in memory cache instead of hitting the database repeatedly
- A scheduled refresh job later reloads the cache without restarting the application

---

## 11. Error Handling & Troubleshooting

Most initialization problems come down to ordering assumptions or dependencies that were not actually ready yet.

| Problem | Likely Cause | Fix |
|---|---|---|
| A field is still null inside @PostConstruct | The field was expected from a setter that has not run yet | Prefer constructor injection so dependencies exist before any callback |
| Circular dependency error during startup | Two beans depend on each other directly | Break the cycle with an interface or restructure the dependency |
| A bean initializes before a resource it needs is ready | No explicit ordering was declared | Add @DependsOn to express the real requirement |

> **Note**
> 
> Constructor injection avoids an entire category of null field bugs that setter injection can quietly hide.

---

## 12. Testing Performance & Security

### Testing

Unit test initialization logic by calling the callback method directly with mocked dependencies already supplied.

### Performance

Heavy work in an initialization callback runs synchronously and adds directly to total startup time.

### Security

Avoid loading sensitive credentials into logs during any initialization callback.

---

## 13. Best Practices

- Prefer constructor injection over field or setter injection
- Keep initialization callbacks small and fast
- Use @DependsOn only when a real ordering requirement exists
- Move expensive setup work to a background task when it is not needed immediately
- Avoid logging sensitive values from within any lifecycle callback

### Key Takeaway

1. Bean initialization moves through instantiation injection and lifecycle callbacks in order
2. Constructor injection guarantees dependencies exist before any callback runs
3. BeanPostProcessor implementations can hook into every bean around initialization
4. Slow initialization callbacks are a common and often overlooked cause of slow startup

