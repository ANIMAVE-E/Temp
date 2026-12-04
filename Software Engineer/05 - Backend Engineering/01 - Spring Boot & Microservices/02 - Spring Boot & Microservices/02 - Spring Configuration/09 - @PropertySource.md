# @PropertySource

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-propertysource

*The Property Sources topic back in Module 1 briefly showed PropertySource as one line of example code without ever explaining it directly. This topic finally covers exactly how a Configuration class adds a completely custom properties file into the same stack Value and Environment already read from.*

![A Configuration class using PropertySource to add a custom properties file with its keys joining the property source stack and becoming queryable through Value and Environment](../images/spring-boot-microservices-a-to-z-propertysource/1787197893764-799546456.png)

---

## 1. What is @PropertySource?

PropertySource is an annotation placed on a Configuration class that loads an additional properties file adding every key it contains into the application's existing property source stack.

Once loaded this way a key from that custom file becomes available through Value or Environment exactly the same as a key from the standard application properties file.

A FeatureFlagsConfig class loading a small standalone feature dash flags dot properties file kept separate from the main application properties is a realistic picture of this annotation used well.

A checkout team on a larger project often keeps every rollout toggle in exactly this kind of dedicated file letting a release manager review it without scrolling through unrelated database or logging settings.

> 💡 **Definition**
> 
> PropertySource is an annotation that loads an additional properties file adding its keys into the application's existing property source stack alongside every other configured source.

---

## 2. Why Do We Need It?

Sometimes a specific set of configuration values deserves its own dedicated file rather than being crowded into one large application properties file.

### 2.1 What PropertySource Makes Possible

- Keeping a specific category of configuration values in its own dedicated file
- Loading a properties file from a custom location outside the standard configuration files
- Adding configuration values without needing to touch application properties at all
- Marking a specific file as optional so a missing one never breaks startup

### 2.2 What Would Be Lost Without It

Without PropertySource every custom configuration value would need to live inside the standard application properties file even when a dedicated file would read far more clearly.

| Without @PropertySource | With @PropertySource |
|---|---|
| Every value crowds into one large properties file | A dedicated file can hold one focused category of values |
| No clean way to load configuration from a custom location | PropertySource loads exactly the file and location needed |
| A missing custom file always breaks startup | ignoreResourceNotFound makes a missing file non fatal |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Adding A Specialised Reference Book To The Shelf**
> 
> A library already keeps its main catalog covering most everyday topics. A librarian can still add one more specialised reference book onto that exact same shelf for a topic the main catalog never covered in enough depth. Once placed there any patron finds and uses that book exactly the same way they would use anything else on the shelf. PropertySource lets a Configuration class add exactly this kind of specialised reference book into the application's configuration. A dedicated properties file joins the exact same stack the main application properties file already lives in letting Value and Environment read from it exactly the same way they read from anything else.

![A librarian adding a specialised reference book onto the main shelf with patrons finding it right alongside every other resource mirroring PropertySource adding a custom file into the existing property source stack](../images/spring-boot-microservices-a-to-z-propertysource/1787197894149-577873366.png)

---

## 4. Core Concepts

A handful of rules explain exactly how PropertySource behaves once the container encounters it.

### 4.1 Value Names The File To Load

The value attribute takes a single string naming exactly which file this annotation should load into the property source stack.

### 4.2 Classpath And File Prefixes Locate It

Just like ImportResource a path prefixed with classpath colon looks on the application's classpath while a plain file path looks directly on the filesystem.

### 4.3 Multiple Declarations Can Stack Together

More than one PropertySource annotation can sit on the same class or across several classes each contributing its own file to the same combined stack.

### 4.4 ignoreResourceNotFound Makes A Missing File Non Fatal

Setting this attribute to true lets the application start normally even if the referenced file happens to be missing in a particular environment.

### 4.5 Overlapping Keys Follow Declaration Order

When two PropertySource files define the same key the file declared first wins over a file declared later on the same class or across separate classes.

![PropertySource naming a file through value using classpath and file prefixes to locate it allowing multiple declarations to stack together with ignoreResourceNotFound making a missing file non fatal](../images/spring-boot-microservices-a-to-z-propertysource/1787197894237-472929734.png)

---

## 5. How It Works

The container follows a short sequence whenever it processes a class carrying PropertySource.

1. The container processes the Configuration class carrying PropertySource
2. It reads the value naming the file to load
3. That file's key value pairs are loaded into memory
4. Those keys join the same property source stack Environment and Value already read from

![The container processing the class reading the PropertySource value loading that file's key value pairs and adding them into the same property source stack](../images/spring-boot-microservices-a-to-z-propertysource/1787197894426-282478170.png)

---

## 6. Architecture & Components

A minimal example shows exactly how this annotation gets declared.

**java**

```java
@Configuration
@PropertySource("classpath:feature-flags.properties")
public class FeatureFlagsConfig {
}
```

This single line guarantees every key inside feature dash flags dot properties becomes available through Value or Environment exactly like any other configured property.

**java**

```java
@Configuration
@PropertySource("classpath:payment-gateway.properties")
@PropertySource("classpath:shipping-provider.properties")
public class IntegrationConfig {
}
```

Stacking two separate declarations this way keeps the payment gateway settings and the shipping provider settings in two clearly separate files rather than mixing them together.

---

## 7. Setup & Configuration

Reading a value loaded this way works through the exact same Value annotation covered many topics earlier in this course.

**java**

```java
@Service
public class CheckoutService { @Value("${feature.new-checkout:false}") private boolean newCheckoutEnabled;
}
```

Whether this key comes from feature dash flags dot properties or the standard application properties file makes no difference at all to how Value resolves it.

A colon followed by a fallback value inside the Value expression still works exactly the same way here giving a safe default whenever the toggle key happens to be absent from every loaded file.

---

## 8. Basic Implementation

A slightly larger example shows an optional file marked with ignoreResourceNotFound.

**java**

```java
@Configuration
@PropertySource(value = "classpath:local-overrides.properties", ignoreResourceNotFound = true)
public class LocalOverridesConfig {
}
```

This exact configuration lets a developer keep a personal local overrides file on their own machine without ever risking a broken startup for anyone who does not have that file at all.

**java**

```java
@Configuration
@PropertySource(value = {"classpath:base-settings.properties", "classpath:regional-settings.properties"})
public class RegionalConfig {
}
```

Passing more than one path inside a single value array loads every listed file in the order given rather than requiring a separate PropertySource declaration for each one.

---

## 9. Advanced Concepts

Two points cover a real limitation and a common practical pattern for this annotation.

### 9.1 PropertySource Does Not Load YAML Directly

Unlike the standard application properties file PropertySource only understands the plain properties format by default requiring a custom factory to load a YAML file correctly.

![A properties file loading directly without extra setup compared to a YAML file needing a custom factory to load correctly alongside ignoreResourceNotFound true making a missing optional file no longer break startup](../images/spring-boot-microservices-a-to-z-propertysource/1787197894518-257314496.png)

### 9.2 Marking An Environment Specific File Optional

Combining PropertySource with ignoreResourceNotFound is a common pattern for a file that only exists in certain environments such as a developer's personal local machine.

### 9.3 A Custom Factory Enables YAML Support

A class implementing PropertySourceFactory can parse a YAML file into the same key value shape PropertySource expects letting a team keep YAML support even though it is not built in by default.

---

## 10. Practical / Real-World Usage

Real applications reach for PropertySource whenever a specific category of configuration deserves its own dedicated file.

Each of these examples shares the same underlying motivation of keeping one clearly scoped category of values away from the general application properties file.

- FeatureFlagsConfig loading a dedicated feature flag properties file
- LocalOverridesConfig loading an optional developer specific override file
- A third party integration's configuration kept in its own clearly named file
- A custom properties file loaded from a location outside the standard configuration folder

![FeatureFlagsConfig loading feature-flags.properties kept separate from application.properties with its values read just like any other property](../images/spring-boot-microservices-a-to-z-propertysource/1787197894617-702188579.png)

---

## 11. Error Handling & Troubleshooting

PropertySource related problems usually trace back to a missing file or an unexpected file format.

Working through each row in the table below in order usually narrows down a PropertySource problem within a couple of minutes.

| Symptom | What It Usually Means |
|---|---|
| FileNotFoundException at startup | The referenced file does not exist and ignoreResourceNotFound was not set |
| A key from the custom file never resolves | The file path or its classpath versus file prefix is incorrect |
| A YAML file fails to load through PropertySource | PropertySource needs a custom factory to handle that format |
| Two PropertySource files conflict on the same key | Declaration order determines which value ultimately wins |

Checking the exact declaration order across every PropertySource annotation on a class is usually the fastest way to resolve a conflicting key before assuming something deeper is broken.

A short comment near each PropertySource declaration naming its purpose saves the next developer from having to guess why a particular file was split out on its own.

> **Debugging Tip**
> 
> A FileNotFoundException triggered by PropertySource almost always means either the file path is wrong or ignoreResourceNotFound should have been set for a truly optional file.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can point PropertySource at a dedicated test properties file letting specific test values load without touching the real application configuration at all.

This keeps a test suite fully isolated from whatever values a developer happens to have sitting in their personal local overrides file.

### 12.2 Performance

Loading an additional properties file adds only a small one time cost during startup exactly like every other property source covered throughout this course.

Even a project with several dedicated PropertySource files rarely notices any measurable difference in startup time compared to keeping everything in one large file.

### 12.3 Security

A properties file loaded this way deserves the exact same care around sensitive values in the earlier Property Sources topic since nothing about PropertySource changes those underlying risks.

A dedicated file makes it easier to apply a stricter access policy to exactly the values that need it without touching the broader application properties file at all.

---

## 13. Best Practices

- Use a dedicated properties file only when it truly improves clarity over the standard file
- Mark a truly optional file with ignoreResourceNotFound to avoid a broken startup
- Keep sensitive values out of any file loaded through PropertySource just as with any other source
- Document clearly why a specific category of configuration lives in its own dedicated file
- Remember that YAML requires a custom factory rather than working automatically like plain properties

### Key Takeaway

1. PropertySource loads a properties file adding its keys into the existing property source stack
2. Keys loaded this way work identically through Value and Environment as any other source
3. ignoreResourceNotFound lets an optional file be missing without breaking application startup
4. PropertySource only understands plain properties format by default unlike application properties

