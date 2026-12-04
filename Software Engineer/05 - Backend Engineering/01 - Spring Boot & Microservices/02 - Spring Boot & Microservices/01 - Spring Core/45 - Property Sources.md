# Property Sources

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-property-sources

*The Environment topic explained that every configured property comes together in one queryable object without fully explaining where those properties come from or what happens when two sources disagree about the same key. This final Module 1 topic answers exactly that closing out this entire cluster of configuration topics on a clear complete note.*

![Multiple property sources including application properties environment variables command line arguments and profile specific files all feeding into one Environment](../images/spring-boot-microservices-a-to-z-property-sources/1787197245278-489680624.png)

---

## 1. What is a Property Source?

A property source is any origin Spring reads configuration values from such as a properties file an environment variable a command line argument or a system property.

An application rarely relies on just one of these sources. Several coexist at the same time and Spring follows a strict order to decide which one wins whenever two sources define the same key.

This coexistence is precisely why understanding the precedence order matters so much since a developer relying on only one source will eventually be surprised by another one taking priority.

A database password read from an environment variable in production while a safe local default sits quietly in application properties is a common example of exactly this layering.

This exact pairing of a safe committed default with a securely supplied override is one of the most common patterns a working Spring application relies on every single day.

> 💡 **Definition**
> 
> A property source is any origin Spring reads configuration values from with several sources able to coexist at once resolved through a strict precedence order.

---

## 2. Why Do We Need Them?

A single flat configuration file cannot safely hold both a convenient local default and a sensitive production secret without risking that secret ending up committed to source control.

### 2.1 What Multiple Property Sources Make Possible

- Keeping a safe local default in a committed file while overriding it securely elsewhere
- Adjusting one specific value at deploy time without editing any file at all
- Layering profile specific configuration on top of a shared base file
- Supporting a clear predictable order when more than one source defines the same key

### 2.2 What Would Be Lost Without Them

Without multiple property sources every environment specific value would need to live inside the same file forcing sensitive production values to sit alongside safe local defaults.

| Without Multiple Property Sources | With Multiple Property Sources |
|---|---|
| Sensitive values risk sitting in a committed file | Sensitive values can be supplied separately at deploy time |
| No clean way to override just one value temporarily | A single environment variable can override just one key |
| No predictable order when configuration conflicts | A strict precedence order resolves any conflict clearly |

This predictability removes any guesswork about which value applies letting a developer trace a configuration problem back to its exact source with confidence.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Stack Of Sticky Notes**
> 
> A whiteboard starts with a base note written directly on its surface listing a default instruction. Someone later sticks a note on top of it with an updated instruction. Someone else sticks yet another note directly on top of that one with an even more specific instruction. Whoever reads the board only sees whichever note currently sits on top regardless of what the notes underneath happen to say. Property sources stack together in exactly this same way. application properties acts like that base note written on the board itself. An environment variable or a command line argument acts like a sticky note placed on top overriding the same key underneath. Whichever source sits highest in the stack always wins the moment Spring looks up that specific key.

Nobody needs to erase the base note to change the board's meaning and nobody needs to edit application properties to change a value either. A note on top is always enough.

![A stack of sticky notes each placed on top of the last with the topmost note always winning mirroring property sources layering on top of each other with the highest priority source always winning](../images/spring-boot-microservices-a-to-z-property-sources/1787197245770-752256409.png)

---

## 4. Core Concepts

A handful of rules explain exactly how several property sources work together.

### 4.1 Any Place Configuration Values Come From

A property source can be a properties file a yaml file an environment variable a command line argument or a system property among several other possibilities.

Regardless of its exact format every one of these sources ultimately contributes to the exact same unified view Environment presents to the rest of the application.

### 4.2 Several Sources Coexist At Once

A typical running application has more than one property source active simultaneously each contributing whatever keys it happens to define.

Even a small local project commonly draws from at least the base properties file plus whatever environment variables the operating system happens to expose.

### 4.3 A Strict Precedence Order Resolves Conflicts

When two sources define the exact same key Spring always picks the value from whichever source ranks higher in a well defined and predictable order.

### 4.4 PropertySource Loads A Custom File Explicitly

A developer can add an entirely custom properties file to this same stack using the PropertySource annotation directly on a Configuration class.

### 4.5 Custom Sources Join The Same Stack

A file loaded through PropertySource does not sit outside the normal precedence order. It simply becomes one more layer participating in the exact same resolution process.

![A property source being any place configuration values come from with several sources coexisting at once resolved through a strict precedence order and PropertySource loading a custom file explicitly](../images/spring-boot-microservices-a-to-z-property-sources/1787197245869-604199785.png)

---

## 5. How It Works

The container follows a short sequence whenever Environment needs to resolve a specific property key.

1. Every configured property source is collected in priority order during startup
2. A key is requested from Environment by some part of the application
3. Sources are checked from highest priority down to lowest
4. The value from the first source containing that key is returned

![Startup collecting every property source in priority order a key being requested from Environment sources checked top to bottom and the first source containing the key winning](../images/spring-boot-microservices-a-to-z-property-sources/1787197245972-865241591.png)

---

## 6. Architecture & Components

Adding a completely custom properties file to the stack only requires the PropertySource annotation on a Configuration class.

**java**

```java
@Configuration
@PropertySource("classpath:custom.properties")
public class CustomPropertiesConfig {
}
```

Once loaded this way every key defined inside custom properties becomes available through Environment and Value exactly like a key defined in the standard application properties file.

| Source | Typical Use |
|---|---|
| application.properties | Safe defaults committed to source control |
| Environment variable | Sensitive or deployment specific overrides |
| Command line argument | A temporary override for one specific run |

---

## 7. Setup & Configuration

Overriding a single value without editing any file at all only requires setting the matching environment variable before starting the application.

**java**

```java
// application.properties
app.database.password=local-dev-password // Overridden in production through an environment variable
// APP_DATABASE_PASSWORD=real-production-secret
```

Spring automatically maps an environment variable named this way onto the matching property key letting production override the local default without ever touching the committed file.

This automatic mapping means a developer never needs to write any special code just to read an environment variable. Value and Environment already understand this exact convention.

---

## 8. Basic Implementation

A slightly larger example shows a command line argument overriding the exact same key at deploy time.

**java**

```java
// application.properties
server.port=8080 // Command line override at startup
// java -jar app.jar --server.port=9090
```

Running the application with this command line argument starts it on port nine thousand ninety regardless of what value eight thousand eighty sits inside application properties.

This same technique works for any property key at all making it a convenient way to test a temporary configuration change without editing a single file.

---

## 9. Advanced Concepts

Two points round out the full precedence order every developer eventually needs to understand clearly.

### 9.1 The Full Default Precedence Order

From highest to lowest priority Spring Boot checks command line arguments then environment variables then a profile specific properties file and finally the base application properties file.

![Command line arguments ranking highest followed by environment variables then a profile specific properties file with the base application properties file ranking lowest](../images/spring-boot-microservices-a-to-z-property-sources/1787197246079-32848633.png)

### 9.2 Profile Specific Files Layer On Top Of The Base File

A file named application dash profile properties only applies while that specific profile is active and its values override the same keys sitting inside the plain application properties file.

This layering connects directly back to the earlier Profile topic since the exact profile currently active decides which of these additional files gets consulted at all.

---

## 10. Practical / Real-World Usage

Real applications lean on this exact layering constantly to keep sensitive and environment specific values properly separated.

- A database password overridden by an environment variable in production
- A server port overridden by a command line argument for one specific deployment
- A profile specific properties file adjusting logging levels only for local development
- A custom properties file loaded through PropertySource for a specific integration

Every one of these examples relies on the exact same layered stack described throughout this topic simply applied to whatever specific configuration need that class happens to have.

![A safe local default for a database password overridden by an environment variable in production and a default server port overridden by a command line argument at deploy time](../images/spring-boot-microservices-a-to-z-property-sources/1787197246190-987918634.png)

---

## 11. Error Handling & Troubleshooting

Property source related problems usually trace back to a misunderstanding of which source truly won for a given key.

| Symptom | What It Usually Means |
|---|---|
| A value seems ignored despite being set in a file | A higher priority source such as an environment variable already defines that same key |
| An environment variable override does not seem to apply | The variable name does not exactly match the expected mapped property key |
| A custom PropertySource file seems to have no effect | The file path is incorrect or the file was never loaded |
| Different values appear across environments unexpectedly | A profile specific file is quietly overriding the base file in one environment |

> **Debugging Tip**
> 
> When a configured value seems to be ignored check every property source from highest priority down since a forgotten environment variable is the most common reason a file based setting appears to have no effect.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can set a specific property directly on the test context confirming the application reads the expected value regardless of which real property sources happen to be present.

This direct control keeps a test suite completely independent of whatever real environment variables happen to be set on the machine running the tests.

### 12.2 Performance

Property sources are all resolved together once during startup exactly like every other configuration concern covered in this course so this layering adds no measurable runtime cost.

This one time resolution cost is negligible even for an application drawing configuration from several separate sources at once since none of it repeats during real request handling.

### 12.3 Security

Keeping a sensitive value out of a committed properties file and supplying it only through an environment variable at deploy time is one of the simplest and most effective security practices this entire course has covered.

A quick scan of every committed properties file for anything resembling a real credential is a worthwhile habit to build into a regular security review process.

---

## 13. Best Practices

- Keep sensitive values out of committed properties files entirely
- Use environment variables or a secrets manager for anything truly sensitive
- Reserve command line arguments for temporary deploy time overrides
- Document the full precedence order clearly for anyone new to the codebase
- Test that a critical override truly takes effect rather than assuming it does

Following these practices keeps configuration management predictable secure and easy to reason about even as an application grows to support several distinct deployment environments.

### Key Takeaway

1. A property source is any origin Spring reads configuration from with several coexisting at once
2. A strict precedence order resolves any conflict between sources defining the same key
3. Command line arguments rank highest followed by environment variables then property files
4. Keeping sensitive values out of committed files through this layering is a core security practice

