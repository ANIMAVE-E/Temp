# ApplicationRunner

*Spring Boot & Microservices › Advanced Spring Boot*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-39-advanced-spring-boot/spring-boot-microservices-a-to-z-applicationrunner

*ApplicationRunner does the exact same job as CommandLineRunner but hands back a parsed view of the startup arguments instead of a raw array.*

![Raw arguments leading to ApplicationArguments being built leading to ApplicationRunner executing leading to the application being ready](../images/spring-boot-microservices-a-to-z-applicationrunner/1788692487523-279404396.png)

---

## 1. What is ApplicationRunner?

ApplicationRunner is the second startup hook interface Spring Boot provides alongside CommandLineRunner.

Its run method receives an ApplicationArguments object instead of a plain String array.

That object already understands option style flags such as those written with a double dash.

Everything else about when and how it executes matches CommandLineRunner exactly.

> 💡 **Definition**
> 
> ApplicationRunner is a Spring Boot interface whose run method executes once at startup receiving a parsed ApplicationArguments object instead of a raw String array.

---

## 2. Why ApplicationRunner Matters

Real command line arguments are rarely just a flat list of plain words.

They often include flags like a mode flag or an environment flag mixed with plain positional values.

### What ApplicationRunner Provides

- Automatic separation between option arguments and plain positional arguments
- A named lookup for any option style flag without manual string parsing
- The exact same guaranteed single execution timing as CommandLineRunner
- A cleaner starting point once argument parsing gets even slightly complex

---

## 3. Analogy: A Hotel Concierge Reading a Reservation Form

Think of ApplicationRunner like a concierge reading a filled out reservation form instead of a guest shouting requests across the lobby.

> 💡 **Analogy**
> 
> One guest simply yells out everything they want the moment they walk in and the front desk staff has to figure out which word meant what. Another guest fills out a proper form with labeled fields for room type checkout date and special requests. The concierge reading that form never has to guess which word was which. ApplicationRunner works like the labeled form. CommandLineRunner works like the shouted list. Both guests eventually get the same information across but one arrives already organized.

![A guest with a filled form having the request understood clearly versus a guest shouting requests leaving staff guessing](../images/spring-boot-microservices-a-to-z-applicationrunner/1788692488874-4653270.png)

---

## 4. Core Concepts

A few specific pieces make up the ApplicationArguments object handed to run.

### 4.1 Option Arguments

Arguments written with a double dash prefix and an optional value are treated as named options and can be looked up by name.

### 4.2 Non Option Arguments

Plain values with no double dash prefix are collected separately as non option arguments.

### 4.3 Source Args

The original unprocessed array is still available through getSourceArgs for cases needing the raw form.

### 4.4 Same Execution Timing

ApplicationRunner beans run at the exact same point in startup as CommandLineRunner beans and can be ordered together using @Order.

![Command line input branching into an option argument or a non option argument and both feeding into ApplicationArguments](../images/spring-boot-microservices-a-to-z-applicationrunner/1788692490040-672974815.png)

---

## 5. How It Works

Spring Boot treats both runner interfaces as one combined group during startup.

1. The application starts and every bean is created and wired as usual
2. The raw command line arguments are wrapped into a single ApplicationArguments object
3. SpringApplication collects every CommandLineRunner and ApplicationRunner bean together
4. It sorts that entire combined group according to any declared @Order values
5. Each ApplicationRunner receives the shared ApplicationArguments object when its run method is called
6. Once every runner in the group completes the application is considered ready

---

## 6. Architecture & Components

ApplicationRunner sits in the exact same architectural slot as CommandLineRunner covered in the previous topic.

- SpringApplication which builds the shared ApplicationArguments object once
- The ApplicationArguments interface exposing option and non option values
- Any number of ApplicationRunner beans mixed freely with CommandLineRunner beans
- The @Order annotation controlling relative execution across both interfaces together

| Aspect | CommandLineRunner | ApplicationRunner |
|---|---|---|
| Parameter type | String varargs | ApplicationArguments object |
| Option flag parsing | Manual | Automatic through getOptionValues |
| Non option values | Mixed into the raw array | Available separately through getNonOptionArgs |
| Best fit | Very simple scripts | Anything with real command line flags |

---

## 7. Setup & Configuration

No special configuration is required beyond how the application itself is launched with arguments.

**bash**

```bash
java -jar inventory-service.jar --mode=backfill --dry-run report.csv
```

Here mode and dry-run become option arguments while report.csv becomes a non option argument automatically.

---

## 8. Basic Implementation

A runner can branch its behavior based on whether a specific flag was supplied.

**java**

```java
@Component
public class BackfillRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(BackfillRunner.class);

    @Override
    public void run(ApplicationArguments args) {
        if (args.containsOption("mode")) {
            String mode = args.getOptionValues("mode").get(0);
            log.info("Starting up in mode {}", mode);
        }
        boolean dryRun = args.containsOption("dry-run");
        log.info("Dry run flag is set to {}", dryRun);
        List<String> files = args.getNonOptionArgs();
        log.info("Received {} file argument(s)", files.size());
    }
}
```

None of this parsing logic needed a single manual string split anywhere in the method.

---

## 9. Advanced Concepts

Two things matter once an application mixes both runner interfaces together.

### 9.1 Mixing Both Interfaces Safely

CommandLineRunner and ApplicationRunner beans share one single ordering pool. A team should pick one interface as the default choice for a given codebase to avoid confusing scattered ordering across two different styles.

### 9.2 Validating Required Options Early

A runner can check for a required option immediately and throw an exception if it is missing rather than letting the application continue in an unclear state.

---

## 10. Practical / Real-World Usage

A one off data backfill job packaged as a Spring Boot application is a strong fit for ApplicationRunner.

- An operator launches the jar with a mode flag and a target file argument
- An ApplicationRunner bean reads the mode option to decide which backfill path to run
- It reads the non option argument to know which file to process
- The job runs once and the application exits when it finishes

---

## 11. Error Handling & Troubleshooting

Most problems come from assuming an option exists without checking first.

| Problem | Likely Cause | Fix |
|---|---|---|
| NoSuchElementException when reading an option value | The code called getOptionValues without first calling containsOption | Check containsOption before reading any option value |
| A flag never gets recognized as an option | The flag was passed with a single dash instead of a double dash | Confirm the launch command uses the double dash prefix for option flags |
| A file argument disappears | It was mistaken for an option because it started with a dash | Rename the value or pass it after a separating double dash marker |
| Two runners run in an unexpected order | CommandLineRunner and ApplicationRunner beans were ordered independently | Remember both interfaces share one ordering pool and set @Order accordingly |

> **Note**
> 
> getOptionValues returns a list even for a flag with a single value. Always read index zero rather than assuming a plain string comes back directly.

---

## 12. Testing Performance & Security

### Testing

Build a DefaultApplicationArguments instance with sample flags in a unit test and pass it directly into the runner to verify its branching logic.

### Performance

Parsing the arguments into an ApplicationArguments object happens once and adds no measurable overhead compared to using the raw array directly.

### Security

Treat option values the same way you would treat any external input and avoid logging one that might carry a credential or token.

---

## 13. Best Practices

- Prefer ApplicationRunner whenever the application accepts real option style flags
- Always check containsOption before reading a value
- Keep CommandLineRunner and ApplicationRunner ordering in mind as one shared pool
- Validate required options early and fail fast with a clear message
- Avoid logging option values that could contain sensitive data

### Key Takeaway

1. ApplicationRunner runs at the exact same point in startup as CommandLineRunner
2. It hands back a parsed ApplicationArguments object instead of a raw array
3. Option arguments and non option arguments are separated automatically
4. It is the better default choice once an application accepts real command line flags

