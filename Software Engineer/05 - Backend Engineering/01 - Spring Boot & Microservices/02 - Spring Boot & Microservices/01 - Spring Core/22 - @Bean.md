# @Bean

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-bean-m1

*The previous topic covered Configuration as the class level annotation that turns a plain class into a source of bean definitions. This topic zooms into the method level annotation that does the real work inside that class. Bean is the piece that turns one ordinary method into a factory the container calls to produce a managed object and understanding it closes the loop on how a Configuration class produces the beans it promises.*

![A method inside a Configuration class marked with Bean becoming a factory method whose returned object the Spring container registers](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317232-407832848.png)

---

## 1. What is @Bean?

Bean is a method level annotation used inside a Configuration class. A method marked Bean tells Spring that whatever object this method returns should be created once and managed as a bean inside the container.

Unlike Component Service Repository and Controller which are placed on a class Bean is placed directly on a method letting a developer control the exact construction logic for an object through ordinary Java code.

The DataSource and RestTemplate examples referenced in the previous topic were both produced by a method carrying exactly this annotation.

Both of those methods lived quietly inside a Configuration class the whole time even though the earlier topic focused on the class itself rather than the method that did the actual construction work.

> 💡 **Definition**
> 
> Bean is a method level annotation used inside a Configuration class that marks a method as a factory whose returned object Spring registers and manages as a bean.

---

## 2. Why Do We Need It?

A class level stereotype cannot express custom construction logic. Some objects need to be built in a particular way passed constructor arguments computed from configuration or assembled from several other objects before they are ready to use.

A stereotype annotation only ever says build this exact class as it stands. Bean instead says run this method and register whatever it hands back giving a developer room for real logic in between.

### 2.1 What Bean Makes Possible

- Writing exact construction logic for an object inside a plain Java method
- Producing a bean for a class you did not write and cannot annotate
- Controlling the bean name and lifecycle callbacks for that specific object
- Keeping bean creation logic close to the Configuration class that owns it

### 2.2 What Would Be Lost Without It

Without Bean a Configuration class would have no way to produce anything at all. It would remain an empty container with no mechanism for turning intent into a real registered object.

| Without @Bean | With @Bean |
|---|---|
| No way to register a manually constructed object | Any object can be registered through a factory method |
| Third party classes stay outside the container entirely | Third party classes become beans through a wrapping method |
| No fine grained control over one specific bean | Full control over name lifecycle and construction for that bean |

This level of control is exactly why Bean remains the standard way to wire up a client library or a third party utility class that a stereotype annotation could never reach directly.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Assembly Line Work Order**
> 
> A factory floor does not build a part just because someone wishes for it. A work order arrives at a specific station describing exactly what needs to be assembled. The station follows that order builds the exact part and places the finished piece on a warehouse shelf where any other part of the assembly line can pick it up when needed. A Bean method plays the exact same role inside a Configuration class. It is a work order for one specific object describing exactly how to build it. Once the container runs that method the finished object sits ready on the shelf meaning the container itself so any other bean in the application can request and use it.

The work order never runs twice for the same finished part sitting on the shelf. Anyone needing that part simply asks the warehouse instead of placing a fresh order for the exact same thing.

![A work order arriving at an assembly station which builds one specific part and places it on a warehouse shelf for any assembly line to use mirroring a Bean method producing an object the container makes available everywhere](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317328-468800351.png)

---

## 4. Core Concepts

A few small rules explain exactly how a method marked Bean behaves once the container picks it up.

### 4.1 Method Name Becomes Bean Name

By default the name of the method itself becomes the identifier the container uses to refer to that bean unless a different name is explicitly given.

### 4.2 Return Type Becomes Bean Type

Whatever type the method declares as its return type is the type Spring uses when matching this bean against an injection point elsewhere in the application.

Returning an interface type from a Bean method is a common pattern letting the concrete implementation change later without touching any code that injects the bean by its interface type.

### 4.3 Runs Once Per Singleton Bean

For the default singleton scope covered in an earlier topic a Bean method runs exactly once and the same returned object is handed out for every future request.

### 4.4 Can Accept Parameters

A Bean method can declare parameters and Spring resolves each one from the container exactly like constructor injection does for a Component class.

### 4.5 No Class Level Requirement

A Bean method does not need the enclosing class to implement any interface. The method signature alone tells Spring everything it needs to know about the bean being produced.

![A Bean method where the method name becomes the default bean name the return type becomes the bean type it runs once per singleton bean and can accept parameters resolved by the container](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317422-850641583.png)

---

## 5. How It Works

The container follows a short and predictable sequence once it reaches a method marked Bean.

1. Spring container finds a method marked Bean inside a Configuration class
2. It invokes that method resolving any declared parameters first
3. The returned value is registered under the bean name
4. That bean becomes available for injection anywhere else in the application

![Spring container finding a method marked Bean invoking it and registering the returned value under a bean name that becomes available for injection elsewhere](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317541-535922666.png)

---

## 6. Architecture & Components

Bean itself is a simple method level annotation without the Component foundation seen on the other stereotypes covered so far in this course.

**java**

```java
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface Bean { String[] name() default {}; String initMethod() default ""; String destroyMethod() default "";
}
```

The name initMethod and destroyMethod attributes give a developer fine control over how a specific bean is identified and how it is started up or shut down.

| Attribute | Purpose |
|---|---|
| name | Overrides the default method based bean identifier |
| initMethod | Names a method Spring calls right after construction |
| destroyMethod | Names a method Spring calls during shutdown |

---

## 7. Setup & Configuration

A minimal Bean method needs only the annotation itself along with a return statement producing the object.

**java**

```java
@Configuration
public class AppConfig { @Bean public ObjectMapper objectMapper() { return new ObjectMapper(); }
}
```

Once this method runs an ObjectMapper bean named objectMapper becomes available for injection anywhere in the application.

Any Service or Controller elsewhere in the application can now declare an ObjectMapper constructor parameter and receive this exact shared instance without knowing it came from a Bean method.

---

## 8. Basic Implementation

A slightly larger example shows a Bean method taking a parameter along with an explicit destroy method.

**java**

```java
@Configuration
public class CacheConfig { @Bean(destroyMethod = "shutdown") public CacheManager cacheManager(CacheProperties properties) { CacheManager manager = new CacheManager(); manager.setMaxSize(properties.getMaxSize()); return manager; }
}
```

CacheProperties here is itself a bean resolved automatically by the container and shutdown will be called on the CacheManager bean when the application context closes.

Notice that CacheConfig never needed to call any other Bean method directly. Declaring CacheProperties as a plain parameter let the container handle wiring without touching the CGLIB proxy behaviour at all.

---

## 9. Advanced Concepts

A couple of attributes on Bean unlock behaviour beyond a plain default registration.

### 9.1 Custom Bean Names

Passing a value to the name attribute overrides the default method based identifier letting the bean be referred to under a different name than the method itself.

A custom name is especially useful when two Bean methods would otherwise share the same method based identifier or when a more descriptive name improves readability elsewhere in the codebase.

### 9.2 Lifecycle Callback Methods

The initMethod and destroyMethod attributes let a class that does not implement any Spring specific interface still hook into startup and shutdown by naming a plain method Spring should call at each point.

This matters most for third party classes that predate Spring entirely and were never written with any lifecycle interface in mind.

![A Bean method with a custom name overriding the default method based identifier and a destroy method calling a cleanup routine on shutdown compared to a default Bean using the method name as its bean id](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317761-531681996.png)

---

## 10. Practical / Real-World Usage

Real applications rely on Bean methods constantly for objects that no stereotype annotation could ever produce directly.

- An objectMapper method producing a shared ObjectMapper bean for JSON handling
- A passwordEncoder method producing a shared PasswordEncoder bean for the security layer
- Both beans injected wherever needed without either underlying class carrying any Spring annotation
- Complex third party clients wired up once and reused everywhere through a single Bean method

Both examples show the same underlying pattern where a single Bean method hides construction detail behind a clean object any other part of the application can simply inject and use.

![An objectMapper Bean method producing an ObjectMapper bean consumed by the Service layer and a passwordEncoder Bean method producing a PasswordEncoder bean consumed by the Controller layer](../images/spring-boot-microservices-a-to-z-bean-m1/1787167317870-56992657.png)

---

## 11. Error Handling & Troubleshooting

Bean related problems usually come down to naming clashes or a method that never gets invoked by the container at all.

| Symptom | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException | No Bean method exists that produces the required type |
| Conflicting bean definition error at startup | Two Bean methods return the same bean name or type |
| Destroy method never runs | The bean scope is not singleton so the container never manages its full lifecycle |
| Parameter cannot be resolved for a Bean method | No matching bean exists yet for that parameter type |

> **Debugging Tip**
> 
> A conflicting bean definition error almost always means two separate Bean methods accidentally share the same name. Renaming one of them with the name attribute usually resolves it quickly.

---

## 12. Testing Performance & Security

### 12.1 Testing

A single Bean method can be tested directly like any plain Java method by calling it and asserting on the object it returns without loading the whole application context.

This kind of isolated test catches construction mistakes early long before the slower step of loading a full application context ever becomes necessary.

### 12.2 Performance

For a singleton bean the Bean method runs exactly once during startup so any expensive setup logic inside it pays its cost only a single time for the entire life of the application.

This makes Bean methods a safe place for setup work such as loading a configuration file or establishing a connection pool since that cost never repeats during normal request handling.

### 12.3 Security

Bean methods are the usual place to construct security sensitive objects such as a PasswordEncoder or a JwtDecoder keeping that construction logic centralised and easy to audit.

Centralising this construction also makes a security review faster since every sensitive object can be traced back to one clearly named method rather than being scattered across the codebase.

---

## 13. Best Practices

- Give a Bean method a name that clearly describes what it produces
- Use the destroyMethod attribute for any object that needs explicit cleanup on shutdown
- Keep construction logic inside a Bean method simple and easy to follow
- Avoid duplicate bean names across different Configuration classes in the same application
- Prefer parameter injection over calling another Bean method directly for clarity

These practices keep every Bean method predictable and easy to reason about even as a Configuration class grows to hold several related factory methods together.

### Key Takeaway

1. Bean is a method level annotation used inside a Configuration class to register a factory produced object
2. The method name becomes the default bean name and the return type becomes the bean type
3. For a singleton bean the method runs exactly once and the returned object is reused everywhere
4. The name initMethod and destroyMethod attributes give fine control over identity and lifecycle

