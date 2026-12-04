# CommandLineRunner

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-commandlinerunner

*CommandLineRunner runs a piece of code exactly once right after a Spring Boot application finishes starting up.*

![Beans created and wired leading to context refreshed leading to CommandLineRunner executing leading to the application being ready](../images/spring-boot-microservices-a-to-z-commandlinerunner/1788691591067-11902457.png)

---

## 1. What is CommandLineRunner?

CommandLineRunner is a functional interface Spring Boot calls automatically after the application context is fully refreshed.

Any bean implementing it gets its run method invoked with the raw command line arguments the application started with.

It is the most direct of the startup hook mechanisms covered in the previous topic.

No event listener setup and no extra annotation is required beyond implementing the interface itself.

> 💡 **Definition**
> 
> CommandLineRunner is a Spring Boot interface whose run method executes exactly once after the application starts. It receives the raw String array of command line arguments.

---

## 2. Why CommandLineRunner Matters

Plenty of applications need a small piece of setup logic that only makes sense once at boot.

CommandLineRunner gives that logic a proper home instead of forcing it into a constructor or a static block.

### What CommandLineRunner Provides

- A guaranteed single execution right after startup finishes
- Direct access to the raw command line arguments passed to the application
- A simple functional interface that works well with lambdas
- A natural place for demo data seeding or one time initialization checks

---

## 3. Analogy: A Store Opening Checklist Clerk

Think of CommandLineRunner like the one clerk who unlocks the doors and flips the sign to open right after every other employee has already arrived.

> 💡 **Analogy**
> 
> A store does not open until every shelf is stocked and every register is ready. Once all of that is confirmed one clerk performs the final task of flipping the sign and unlocking the front door. That clerk runs exactly once per day and has nothing to do with stocking shelves or training staff. CommandLineRunner plays that exact same role for a Spring Boot application. Every bean already exists and is fully wired before this one small task finally runs.

![Every shelf stocked and every register ready leading to a clerk unlocking the doors](../images/spring-boot-microservices-a-to-z-commandlinerunner/1788691591982-312076006.png)

---

## 4. Core Concepts

A handful of details shape how this interface actually behaves in practice.

### 4.1 The run Method

A single method named run accepts a String varargs parameter representing every argument passed on the command line.

### 4.2 Bean Registration

Any Spring bean implementing CommandLineRunner gets picked up automatically. No separate registration step exists.

### 4.3 Multiple Runners

An application can define several CommandLineRunner beans at once. Spring Boot invokes all of them in sequence.

### 4.4 Execution Order

When multiple runners exist their order can be controlled with @Order or by implementing the Ordered interface directly.

![Context refreshed leading to a runner at order one then a runner at order two then the application being ready](../images/spring-boot-microservices-a-to-z-commandlinerunner/1788691592597-996064150.png)

---

## 5. How It Works

The mechanism sits at the very end of the startup sequence.

1. The application starts and every bean is created and wired as usual
2. The ApplicationContext is marked fully refreshed
3. SpringApplication looks up every bean implementing CommandLineRunner in the context
4. It sorts those beans according to any declared @Order values
5. It calls run on each one in that order passing the original command line arguments
6. Once every runner completes the application is considered ready

---

## 6. Architecture & Components

CommandLineRunner fits directly into the last stage of the startup pipeline covered in the previous topic.

- SpringApplication which discovers and invokes every CommandLineRunner bean
- The ApplicationContext which must already be fully refreshed
- Any number of CommandLineRunner beans registered like any other component
- The original String array of arguments the application was launched with

| Aspect | CommandLineRunner | ApplicationRunner |
|---|---|---|
| Argument type | Raw String varargs | Wrapped ApplicationArguments object |
| Parsing help | None built in | Named and non option argument parsing built in |
| Typical use | Simple scripts needing raw arguments | Applications needing structured argument parsing |

---

## 7. Setup & Configuration

No configuration file entry is needed. Declaring a bean of the right type is enough on its own.

**java**

```java
@SpringBootApplication
public class InventoryApplication {
    public static void main(String[] args) {
        SpringApplication.run(InventoryApplication.class, args);
    }
}
```

The args passed into SpringApplication.run are exactly what every CommandLineRunner bean receives later.

---

## 8. Basic Implementation

A minimal example prints the arguments and confirms the application is ready.

**java**

```java
@Component
public class StartupBanner implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(StartupBanner.class);

    @Override
    public void run(String... args) {
        log.info("Inventory service started with {} argument(s)", args.length);
        for (String arg : args) {
            log.info("Argument received: {}", arg);
        }
    }
}
```

Implementing the interface and adding @Component is the entire setup. Spring Boot handles the rest automatically.

---

## 9. Advanced Concepts

Two refinements matter once more than one runner exists in the same application.

### 9.1 Ordering Multiple Runners

A database seeding runner should typically finish before a runner that reads that same seeded data. Adding @Order with a lower number to the seeding runner guarantees it executes first.

### 9.2 Failing Fast on Bad State

Throwing an exception inside run stops the application from completing startup. This is intentional and useful whenever a required precondition genuinely is not met.

---

## 10. Practical / Real-World Usage

Seeding lookup data into a fresh database is one of the most common real uses of CommandLineRunner.

- A new environment spins up with an empty database
- A CommandLineRunner bean checks whether a required reference table is empty
- If it is empty the runner inserts a small set of default lookup values
- Every subsequent request can now rely on that reference data existing

---

## 11. Error Handling & Troubleshooting

Most issues with CommandLineRunner come down to ordering assumptions or forgetting it runs only once.

| Problem | Likely Cause | Fix |
|---|---|---|
| A runner never executes | The class is missing @Component or a similar stereotype annotation | Confirm the class is registered as a Spring bean |
| Two runners execute in the wrong order | No explicit ordering was declared between them | Add @Order values reflecting the actual dependency between the runners |
| The application fails to start with no clear log message | An unhandled exception was thrown inside run | Log the exception clearly before rethrowing it from inside the runner |
| Expected setup logic runs on every request instead of once | The logic was mistakenly placed inside a request handling method instead of a runner | Move one time setup logic into a proper CommandLineRunner bean |

> **Note**
> 
> A CommandLineRunner only ever runs once per application startup. Anything meant to run repeatedly belongs in a scheduled task or a request handler instead.

---

## 12. Testing Performance & Security

### Testing

Call the run method directly in a unit test with a sample argument array to confirm its behavior in isolation.

### Performance

Every runner executes synchronously during startup so slow logic here directly delays how quickly the application becomes ready.

### Security

Never log raw command line arguments blindly since a deployment script might pass a secret value as one of them.

---

## 13. Best Practices

- Reserve CommandLineRunner for logic that genuinely must run exactly once at startup
- Use @Order whenever multiple runners have a real dependency on each other
- Keep each runner focused on a single responsibility
- Avoid logging raw arguments that might contain sensitive values
- Move slow work to a background task rather than blocking the entire startup

### Key Takeaway

1. CommandLineRunner executes exactly once right after the application context is ready
2. Its run method receives the raw command line arguments the application started with
3. Multiple runners can coexist and their order can be controlled with @Order
4. It is best suited to simple one time setup tasks like seeding default data

