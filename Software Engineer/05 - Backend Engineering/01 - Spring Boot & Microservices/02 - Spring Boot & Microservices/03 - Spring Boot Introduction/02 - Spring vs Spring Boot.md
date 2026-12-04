# Spring vs Spring Boot

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-spring-vs-spring-boot

*What is Spring Boot explained Spring Boot on its own terms as an opinionated layer over the Spring Framework. This topic places the two directly side by side comparing exactly what changes and exactly what stays identical between them.*

![Plain Spring needing manual DispatcherServlet web.xml and an external server compared to Spring Boot needing just one starter auto configuration and an embedded server both reaching the same running application](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573067-656771650.png)

---

## 1. What is the Difference Between Spring and Spring Boot?

Spring is the underlying framework providing the IoC container dependency injection and every core concept covered throughout this entire course.

Spring Boot is a layer built directly on top of that same framework automating the repetitive setup a plain Spring project used to require by hand.

An old plain Spring application deployed as a WAR file onto a separately installed Tomcat server compared to a Spring Boot application running from one executable jar is a realistic picture of this difference in practice.

Both applications could still expose the exact same endpoints backed by the exact same service and repository classes underneath.

A team migrating this way often starts with new features built the Spring Boot way while older parts of the codebase stay untouched.

> 💡 **Definition**
> 
> Spring is the underlying framework providing the IoC container and dependency injection while Spring Boot is a layer on top of it automating the repetitive setup a plain Spring project used to require.

---

## 2. Why Do We Need to Understand This Difference?

Knowing exactly what Spring Boot adds and what it leaves untouched keeps its conveniences from feeling like unexplainable magic.

This clarity becomes especially valuable the first time a developer needs to step outside a default and configure something by hand.

This exact skill is what separates a developer who merely uses Spring Boot from one who truly understands what it is doing underneath.

### 2.1 What Understanding This Difference Makes Possible

- Recognizing which parts of a Spring Boot project are really plain Spring underneath
- Debugging confidently by falling back on core Spring knowledge when needed
- Migrating an existing plain Spring project to Spring Boot with clear expectations
- Explaining accurately to a teammate what Spring Boot changes and what it leaves alone

### 2.2 What Would Be Lost Without It

Without a clear picture of this difference a developer risks treating every Spring Boot convenience as mysterious rather than as a concept earlier in this course.

| Plain Spring | Spring Boot |
|---|---|
| Every bean and setting configured manually | Sensible defaults auto configured based on the classpath |
| A separate server installed and configured by hand | An embedded server packaged directly inside the jar |
| Dependency versions tracked and matched individually | A parent project centrally manages compatible versions |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Manual Transmission Car Versus An Automatic Transmission Car**
> 
> A manual transmission car and an automatic transmission car share the exact same engine wheels and steering wheel underneath. The manual car requires the driver to operate the clutch and shift every single gear by hand while the automatic car shifts gears on its own letting the driver focus on the road while still allowing a switch into manual mode whenever more direct control is wanted. Spring and Spring Boot share this exact same relationship. Both run on the identical Spring engine covered throughout this course but plain Spring asks a developer to shift every configuration gear by hand while Spring Boot handles that shifting automatically without ever removing the option to take manual control of any single piece.

![A manual transmission car requiring the driver to shift every gear and an automatic transmission car shifting on its own while still allowing manual mode both sharing the exact same engine underneath](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573437-770421599.png)

---

## 4. Core Concepts

A handful of concrete points capture exactly what differs and what stays the same between the two.

### 4.1 Same IoC Container And DI Underneath Both

Every bean every Autowired field and every scope works identically whether a project uses plain Spring or Spring Boot.

### 4.2 Plain Spring Needs Explicit Servlet Configuration

A plain Spring web application needs a hand written DispatcherServlet setup often through a web dot xml file before any request handling can begin.

### 4.3 Spring Boot Needs Zero Server Configuration

Adding one web starter dependency already configures the DispatcherServlet and an embedded server together without any manual setup at all.

### 4.4 Spring Boot Manages Dependency Versions Centrally

A Spring Boot parent project or dependency management import keeps every related library version compatible without a developer tracking each one by hand.

### 4.5 Spring Boot Parent Manages Compatible Versions

Inheriting from the Spring Boot parent project lets a developer add a dependency without specifying its version letting the parent choose one already tested to work well with everything else.

![Same IoC container and DI underneath both plain Spring needing explicit servlet configuration Spring Boot needing zero server configuration and Spring Boot managing dependency versions centrally as what truly differs](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573524-76134383.png)

---

## 5. How It Works

Comparing the literal steps needed to reach a working endpoint makes the difference concrete.

1. Plain Spring requires writing web dot xml configuring DispatcherServlet and installing Tomcat separately
2. Spring Boot requires only adding one starter dependency
3. Both paths still require writing the same Controller class with the same annotations
4. Both paths end at the exact same kind of running application answering the exact same requests

![Plain Spring writing web.xml configuring DispatcherServlet and installing Tomcat compared to Spring Boot adding a starter and writing one controller both reaching Hello World](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573613-661299407.png)

---

## 6. Architecture & Components

A plain Spring style Java configuration class shows exactly the kind of manual setup Spring Boot removes.

**java**

```java
public class WebAppInitializer implements WebApplicationInitializer { @Override public void onStartup(ServletContext container) { AnnotationConfigWebApplicationContext context = new AnnotationConfigWebApplicationContext(); context.register(AppConfig.class); ServletRegistration.Dynamic servlet = container.addServlet("dispatcher", new DispatcherServlet(context)); servlet.addMapping("/"); }
}
```

Every one of these lines is exactly what a Spring Boot starter and its auto configuration already handle without a developer ever writing this class.

**xml**

```xml
<web-app> <servlet> <servlet-name>dispatcher</servlet-name> <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class> </servlet>
</web-app>
```

An older style web dot xml file like this one shows the same idea expressed through XML rather than a Java configuration class.

---

## 7. Setup & Configuration

The equivalent Spring Boot setup collapses that entire class down to nothing beyond adding a dependency.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

This single dependency plus the SpringBootApplication annotated main class together replace the entire WebApplicationInitializer shown above.

Nothing about the resulting application behaves any differently at runtime despite this dramatic reduction in setup code.

---

## 8. Basic Implementation

A Controller class written for plain Spring and one written for Spring Boot are truly identical.

**java**

```java
@Controller
public class HomeController { @GetMapping("/") public String home() { return "home"; }
}
```

This class compiles and runs completely unchanged in either a plain Spring project or a Spring Boot project since Controller and GetMapping belong to Spring itself not to Spring Boot.

Recognizing which annotations belong to plain Spring and which belong specifically to Spring Boot is a useful skill built up over time.

This default choice has become common enough that starting a brand new project without Spring Boot now needs a specific justification.

---

## 9. Advanced Concepts

Two points prevent a common misunderstanding about what kind of relationship Spring and Spring Boot truly have.

### 9.1 Spring Boot Is A Superset Not A Rival

Spring Boot never competes with or replaces anything Spring already offers it only adds convenience on top while leaving every original capability fully intact.

![Spring Boot being a superset not a rival with nothing from plain Spring removed at all and a developer always able to drop back to manual configuration](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573702-714404351.png)

### 9.2 A Developer Can Always Drop Back To Manual Configuration

Nothing prevents a Spring Boot project from writing its own explicit Configuration class exactly the way a plain Spring project would for any specific piece that needs full manual control.

This escape hatch is exactly why Spring Boot never traps a developer inside its own conventions when a genuine need for something different arises.

Framing this difference clearly as convenience layered on top of the same underlying framework usually resolves this kind of confusion quickly.

---

## 10. Practical / Real-World Usage

Real teams encounter this comparison constantly whether starting fresh or maintaining an older codebase.

- A brand new project choosing Spring Boot by default for its faster setup
- An older plain Spring codebase gradually migrating toward Spring Boot conventions
- A team explaining to a new hire why a project looks different from an older internal one
- A developer falling back on plain Spring knowledge to debug an auto configured bean

![An old WAR deployed plain Spring application migrating to Spring Boot with every service and controller class staying unchanged](../images/spring-boot-microservices-a-to-z-spring-vs-spring-boot/1787199573792-762774213.png)

---

## 11. Error Handling & Troubleshooting

Confusion between the two usually traces back to assuming a Spring Boot convenience is somehow a different technology entirely.

| Symptom | What It Usually Means |
|---|---|
| A tutorial's plain Spring XML configuration does not apply | That tutorial predates Spring Boot's auto configuration approach |
| An annotation seems unfamiliar in a Spring Boot project | It likely belongs to plain Spring rather than being Spring Boot specific |
| A migrated project behaves unexpectedly after adopting Spring Boot | A piece of old manual configuration is now conflicting with auto configuration |
| A developer assumes Spring Boot is a completely separate framework | This misunderstanding usually clears up once the shared IoC container is seen directly |

Pointing to a single ApplicationContext object shared by both styles of project is often the clearest way to demonstrate this shared foundation.

> **Debugging Tip**
> 
> An unfamiliar annotation in a Spring Boot project is often plain Spring itself rather than anything Spring Boot specific so checking the core Spring documentation first usually clears up the confusion.

---

## 12. Testing Performance & Security

### 12.1 Testing

Testing approaches learned for plain Spring transfer directly to Spring Boot since both rely on the exact same ApplicationContext underneath.

A developer who already knows how to test a plain Spring bean never needs to relearn testing from scratch after adopting Spring Boot.

### 12.2 Performance

A well configured plain Spring application and an equivalent Spring Boot application perform nearly identically since Spring Boot's convenience layer adds negligible runtime overhead.

This near identical performance holds true across the vast majority of applications built with either approach.

### 12.3 Security

Every security practice already valid for plain Spring remains equally valid for Spring Boot since neither framework changes how Spring itself enforces access control.

A team's existing security review checklist for a plain Spring project usually transfers over to a Spring Boot project with little to no modification.

---

## 13. Best Practices

- Learn plain Spring's core concepts first so Spring Boot's conveniences make clear sense
- Reach for a Spring Boot starter by default for any brand new project
- Keep old plain Spring knowledge ready for debugging an unexpected auto configured bean
- Avoid describing Spring Boot as a separate framework when explaining it to someone new
- Migrate a legacy plain Spring project gradually rather than all at once

### Key Takeaway

1. Spring provides the IoC container and DI while Spring Boot automates setup on top of it
2. Every core Spring concept from earlier in this course works identically in both
3. Spring Boot only adds convenience and never removes any original Spring capability
4. A developer can always drop back to plain Spring style manual configuration when needed

