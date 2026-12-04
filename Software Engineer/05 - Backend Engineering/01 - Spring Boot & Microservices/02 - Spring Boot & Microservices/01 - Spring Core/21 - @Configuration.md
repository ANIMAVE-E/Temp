# @Configuration

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-configuration

*Every stereotype covered so far in this course marks a class you own and lets Spring turn that class itself into a bean. Real applications also need beans for classes that come from a library you never wrote and cannot annotate. Configuration solves exactly that problem and this topic explains how a single class can act as a factory that hands the container beans built through plain Java code instead of an annotated class.*

![A plain class marked with Configuration becoming a configuration class that produces bean definitions for the Spring container](../images/spring-boot-microservices-a-to-z-configuration/1787167315468-400289256.png)

---

## 1. What is @Configuration?

Configuration is an annotation that marks a class as a source of bean definitions. Instead of annotating a class you own directly a Configuration class contains one or more methods marked Bean and each of those methods returns an object that Spring registers as a bean.

This pattern is what makes it possible to wire up a DataSource a RestTemplate or any other third party class into the Spring container without needing to touch or annotate that class at all.

A Configuration class itself is discovered through component scanning just like Component Service Repository and Controller since it carries Component internally.

This is why a Configuration class needs no special registration step of its own. The same component scanning pass that discovers a Service or a Repository also discovers a Configuration class sitting anywhere in the scanned packages.

Placing a Configuration class inside a package that scanning never reaches is a common cause of missing beans that otherwise looks identical to a correctly written class.

> 💡 **Definition**
> 
> Configuration is an annotation that marks a class as a source of bean definitions where each method marked Bean returns an object that Spring registers and manages as a bean.

---

## 2. Why Do We Need It?

Stereotype annotations only work on classes you can edit directly. A large share of the objects a real application needs beans for come from external libraries whose source code is not available for editing.

### 2.1 What Configuration Makes Possible

- Turning a third party class into a Spring managed bean without editing its source
- Writing plain Java code to decide exactly how a bean should be constructed
- Grouping related bean definitions together in one readable place
- Replacing the older XML based bean configuration style entirely

### 2.2 What Would Be Lost Without It

Without Configuration a team would either need to fall back on verbose XML bean definitions or would be stuck unable to manage a third party class as a bean at all.

| Without @Configuration | With @Configuration |
|---|---|
| Third party classes cannot become beans easily | Any object can become a bean through a Bean method |
| Bean wiring logic scattered or done in XML | Bean wiring logic lives in plain readable Java code |
| Hard to group related bean setup together | Related beans naturally grouped in one configuration class |

Teams migrating an older application away from XML often start by converting one XML file at a time into a matching Configuration class keeping the same bean names and dependencies along the way.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Cookbook**
> 
> A cookbook does not cook anything by itself. It simply lists recipes describing exactly what ingredients and steps produce a finished dish. Kitchen staff read a recipe and follow it to prepare the actual meal. A Configuration class works the same way. It does not become a bean itself in the usual sense of doing the job of that bean. It simply holds recipes in the form of Bean methods describing exactly how to build a particular object. The Spring container reads each recipe and follows it to produce the actual bean ready for use elsewhere in the application.

Nobody eats a recipe card directly and nobody injects a Configuration class directly either. What gets used in both cases is the finished product a Bean method or a recipe ultimately produces.

![A cookbook holding recipes that kitchen staff follow to prepare a finished dish mirroring a Configuration class holding Bean methods that the container follows to build a bean](../images/spring-boot-microservices-a-to-z-configuration/1787167316443-159865030.png)

---

## 4. Core Concepts

A handful of ideas explain what happens inside and around a Configuration class.

### 4.1 Contains Bean Methods

Every method inside a Configuration class marked with Bean becomes a factory method whose return value Spring registers as a managed bean.

### 4.2 Built On Component

Configuration carries Component internally which is why a Configuration class is picked up by the exact same scanning mechanism used for every other stereotype in this course.

This shared discovery mechanism is exactly why every stereotype and Configuration class covered so far in this course lives comfortably inside the same set of scanned packages.

### 4.3 CGLIB Proxy In Full Mode

By default Spring wraps a Configuration class in a CGLIB generated subclass so that calling one Bean method from another still returns the same shared singleton instead of creating a fresh object.

### 4.4 Replaces XML Configuration

Configuration classes are the modern replacement for the XML bean definition files used in older Spring applications.

### 4.5 One Class Many Beans

A single Configuration class is free to define as many Bean methods as needed letting a whole family of related objects live together in one readable file.

![A Configuration class containing Bean methods built on Component wrapped in a CGLIB proxy in full mode and replacing XML configuration](../images/spring-boot-microservices-a-to-z-configuration/1787167316669-847206067.png)

---

## 5. How It Works

The container follows a short and predictable sequence when it encounters a Configuration class.

1. Spring container discovers the Configuration class during startup
2. It invokes each method marked Bean inside that class
3. The object returned by each method is registered as a bean
4. That bean becomes available for injection anywhere else in the application

![Spring container discovering a Configuration class invoking its Bean methods and registering each returned object as a bean available for injection](../images/spring-boot-microservices-a-to-z-configuration/1787167316761-274663295.png)

---

## 6. Architecture & Components

Looking at Configuration's own declaration shows the same familiar foundation seen across every stereotype in this course.

**java**

```java
@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Component
public @interface Configuration {
}
```

Component sits inside this declaration exactly like it did for Service Repository and Controller. What makes Configuration different is the special CGLIB proxy behaviour Spring applies around classes carrying this particular annotation.

| Mode | Inter Bean Call Behaviour |
|---|---|
| Full mode on a Configuration class | Returns the same shared singleton |
| Lite mode on a Component class | Creates a brand new object each call |

---

## 7. Setup & Configuration

A minimal Configuration class needs the annotation itself along with at least one method marked Bean.

**java**

```java
@Configuration
public class AppConfig { @Bean public RestTemplate restTemplate() { return new RestTemplate(); }
}
```

Once this class is picked up by component scanning a RestTemplate bean becomes available for injection anywhere in the application without RestTemplate itself ever needing an annotation.

Notice that RestTemplate itself never needed to be edited or even opened. The whole wiring decision lives inside AppConfig where it can be found and changed without touching library code.

---

## 8. Basic Implementation

A slightly larger example shows two related beans defined together and one depending on the other.

**java**

```java
@Configuration
public class DataSourceConfig { @Bean public DataSource dataSource() { return new HikariDataSource(); } @Bean public JdbcTemplate jdbcTemplate() { return new JdbcTemplate(dataSource()); }
}
```

Calling dataSource inside jdbcTemplate looks like a plain Java method call but the CGLIB proxy intercepts it and returns the exact same singleton DataSource bean rather than constructing a brand new one.

This guarantee only holds because the class is marked Configuration. Removing that annotation while keeping the same code would quietly change the behaviour of every inter bean call inside it.

Deleting the annotation while keeping every Bean method unchanged is a subtle mistake since the code still compiles fine while its runtime behaviour quietly shifts to lite mode.

---

## 9. Advanced Concepts

Two deeper points explain a subtlety that trips up many developers new to this annotation.

### 9.1 Full Mode Versus Lite Mode

A class marked Configuration runs in full mode with the CGLIB proxy guaranteeing singleton behaviour between Bean methods. A Component class that happens to contain a Bean method runs in lite mode without that proxy so calling one Bean method from another creates a fresh object each time.

![Full mode wrapping a Configuration class in a CGLIB proxy so inter bean calls return the same singleton compared to lite mode on a Component class where inter bean calls create new objects](../images/spring-boot-microservices-a-to-z-configuration/1787167316906-981799888.png)

### 9.2 Why This Difference Matters

Relying on inter bean method calls inside a class that is not truly Configuration can silently produce duplicate objects instead of the single shared bean a developer usually expects.

A safer alternative when full mode is not available is to inject the dependency as a method parameter instead of calling another Bean method directly letting Spring resolve the correct shared instance either way.

---

## 10. Practical / Real-World Usage

Real applications typically group related beans into their own dedicated Configuration classes.

- DataSourceConfig defining the DataSource bean consumed by the Repository layer
- SecurityConfig defining the SecurityFilterChain bean consumed by the Controller layer
- Each Configuration class staying focused on one concern rather than mixing unrelated beans together
- Third party classes wired into the application entirely through Bean methods

Splitting configuration this way also makes testing easier since a narrow test can load only DataSourceConfig without pulling in every other Configuration class in the application.

It also makes a large codebase easier to navigate since a developer looking for security related beans knows exactly which single file to open first.

![DataSourceConfig producing a DataSource bean consumed by the Repository layer and SecurityConfig producing a SecurityFilterChain bean consumed by the Controller layer](../images/spring-boot-microservices-a-to-z-configuration/1787167317129-439822650.png)

---

## 11. Error Handling & Troubleshooting

Configuration related problems usually trace back to a missing Bean method or a misunderstanding of full versus lite mode.

| Symptom | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException | No Bean method exists that produces the required type |
| Duplicate objects appearing where a singleton was expected | The class is running in lite mode without the CGLIB proxy |
| BeanCreationException during startup | One Bean method threw an exception while being constructed |
| Two beans of the same type causing ambiguity | Two separate Bean methods return the exact same type |

> **Debugging Tip**
> 
> If calling one Bean method from another inside a class does not return the expected singleton double check the class is really marked Configuration and not just Component with a stray Bean method inside it.

---

## 12. Testing Performance & Security

### 12.1 Testing

A Configuration class can be loaded in isolation using a lightweight application context in a test letting individual Bean methods be verified without starting the entire application.

A common approach loads only the Configuration classes relevant to the test rather than starting the full application every time keeping test startup fast.

### 12.2 Performance

The CGLIB proxy adds a tiny one time cost during startup while the class is being processed. This overhead is negligible compared to the benefit of guaranteed singleton behaviour between related beans.

This cost is paid once during application startup and never again while the application keeps running making it irrelevant to steady state request handling performance.

### 12.3 Security

Configuration classes are a natural place to wire up security related beans such as a SecurityFilterChain or a PasswordEncoder keeping security setup centralised rather than scattered across the codebase.

---

## 13. Best Practices

- Keep each Configuration class focused on one clear area of the application
- Use Bean methods for third party classes that cannot carry a stereotype annotation directly
- Understand the difference between full mode and lite mode before relying on inter bean method calls
- Prefer Configuration over the older XML style bean definitions in new code
- Name each Configuration class after the concern it wires up for easy discovery later

Following these practices keeps bean wiring easy to find and easy to reason about even as an application grows to include dozens of separate Configuration classes.

### Key Takeaway

1. Configuration marks a class as a source of bean definitions built from plain Java code
2. Each method marked Bean inside it produces an object that Spring registers as a managed bean
3. It runs in full mode by default using a CGLIB proxy so inter bean method calls return the same singleton
4. It is the modern replacement for XML based bean configuration and the natural home for third party bean wiring

