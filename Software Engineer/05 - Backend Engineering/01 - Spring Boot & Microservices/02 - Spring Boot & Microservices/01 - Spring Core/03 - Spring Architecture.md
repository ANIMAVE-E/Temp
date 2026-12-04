# Spring Architecture

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-spring-architecture

*Picture a city being built from nothing. Before a single house goes up someone lays roads and pipes and power lines first because nothing else can stand without that base layer working. Spring is organised the exact same way. There is one foundation layer everything else depends on and then a set of independent layers built on top of it that a project can pick and choose from. Understanding this layout is what turns Spring from a pile of annotations into a framework whose every piece makes sense.*

![A running Spring application built from your code through the core container and supporting modules](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203765599-424347392.png)

---

## 1. What is Spring Architecture?

Spring Architecture describes how the framework itself is put together internally. It is not about how you structure your own application. It is about how Spring organises its own modules and which of those modules depend on which other ones.

At the base sits the Core Container. Every other part of Spring from AOP to Web to Data Access is built on top of this one foundation. None of those higher modules can exist without the Core Container underneath them but the Core Container itself does not need any of them to function.

This layered design is exactly why a small project can use just a tiny slice of Spring while a large enterprise system can use nearly all of it without either project carrying dead weight it does not need.

> 💡 **Definition**
> 
> Spring Architecture is the layered structure of the framework itself where a single Core Container sits at the foundation and independent modules such as AOP Data Access Web and Test are built on top of it and can be included only when a project truly needs them.

---

## 2. Why Do We Need It?

Understanding the architecture is not just trivia. It directly explains behaviour you will run into constantly once you start building real Spring applications.

If you have ever seen a ClassNotFoundException for a class that is clearly part of Spring the answer almost always traces back to architecture. That class lives in a module your project never included as a dependency. Knowing the layered structure tells you exactly which artifact to add instead of guessing.

It also explains why Spring Boot starters exist at all. A starter is really just a convenient bundle of architecture layers that are commonly used together and it saves you from picking each module by hand.

| Without Understanding Architecture | With Understanding Architecture |
|---|---|
| Confusing ClassNotFoundException errors | You know instantly which module or jar is missing |
| Adding random dependencies hoping something works | You add exactly the module the feature needs |
| Starters feel like unexplained magic | Starters are obviously just grouped architecture layers |
| Unsure why some Spring features need extra jars | You know optional modules are opt in by design |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Building A City**
> 
> Think about how a city really gets built. Nobody starts by putting up a shopping mall on empty ground. Roads get laid first. Water lines and power lines go in next because homes offices and shops all depend on that same shared infrastructure underneath them. Once that foundation exists any number of buildings can be constructed on top of it independently and none of them need to know how the water system works internally. They just need it to be there. Spring works exactly like this city. The Core Container is the roads and utilities and the one shared foundation everything else depends on. AOP and Data Access are like the utility companies built on top of that base layer offering specific services. Your application whether it is a web app a batch job or a microservice is the building sitting on top of all of it using exactly the utilities it needs without touching the ones it does not.

![A city foundation of roads and utilities supporting buildings mirrored by the Spring Core Container supporting AOP and Data Access which support applications](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203765889-764914913.png)

---

## 4. Core Concepts

The architecture is built from a small number of module groups. Each one plays a distinct role and understanding what lives where makes the rest of Spring far more predictable.

### 4.1 The Core Container

This is the true foundation. It contains the Beans module which handles bean creation and wiring the Core module with fundamental utilities the Context module which builds on top of Beans to give you ApplicationContext and the SpEL module for expression based access to objects at runtime.

### 4.2 The AOP Module

Sits directly on top of the Core Container and adds support for aspect oriented programming which is what powers features like declarative transactions and method level logging without touching your business logic.

### 4.3 Data Access and Integration

Also sits on top of the Core Container and covers JDBC support ORM integration transaction management and messaging. Everything here is related to talking to a database or another system.

### 4.4 The Web Module

Builds on top of both the Core Container and often AOP and is what gives you Spring MVC and WebSocket support for building web applications and REST APIs.

### 4.5 The Test Module

Sits directly on the Core Container as well and gives you the tools to load and test an application context without needing any of the other higher level modules.

![The Core Container branching into Beans Core Context and SpEL with AOP Data Access Web and Test built on top of it](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203766044-683217765.png)

---

## 5. How It Works

The layered structure is not just a diagram on a page. It is literally the order in which Spring boots up an application.

1. The JVM starts your application's main method
2. Spring's Core Container initialises first since nothing else can run without it
3. The container reads your configuration and builds the ApplicationContext
4. Once the base context exists higher modules such as Web or Data Access register themselves on top of it
5. Your application code finally starts running with every layer it needs already in place

![Sequence from application start through the Core Container loading bean definitions building the context and higher modules plugging in on top](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203766101-809730367.png)

---

## 6. Architecture & Components

Zooming into the actual layout Spring's modules form a strict dependency direction. Lower layers never depend on higher ones. It only ever works the other way around.

The Core Container never imports anything from AOP Data Access or Web. Those higher modules import from the Core Container instead. This one rule is what makes it safe to leave modules out. Removing the Web module cannot break Data Access because Data Access was never depending on it in the first place.

![Layered Spring architecture diagram showing Core Container at the base with AOP and Data Access in the middle layer and Web and Test at the top](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203766162-899359528.png)

| Layer | Depends On | Typical Contents |
|---|---|---|
| Core Container | Nothing else in Spring | Beans Core Context SpEL |
| AOP and Data Access | Core Container only | Aspects transactions JDBC ORM |
| Web and Test | Core Container and often AOP too | Spring MVC WebSocket testing tools |

### 6.1 Package Names As A Map

Java package names double as a map of this same architecture. Anything under org.springframework.beans or org.springframework.context belongs to the Core Container. Anything under org.springframework.aop belongs to the AOP layer. Anything under org.springframework.web belongs to the Web layer. Once you know this reading an unfamiliar stack trace becomes a lot less intimidating because the package name alone tells you which architectural layer the code is coming from.

---

## 7. Setup & Configuration

In a Maven project each architecture layer maps to its own dependency so you only pull in the jars a project truly needs.

**xml**

```xml
<!-- Core Container is pulled in automatically by almost everything else -->
<dependency> <groupId>org.springframework</groupId> <artifactId>spring-context</artifactId> <version>6.1.13</version>
</dependency> <!-- Only add this if the project needs AOP -->
<dependency> <groupId>org.springframework</groupId> <artifactId>spring-aop</artifactId> <version>6.1.13</version>
</dependency>
```

A Spring Boot starter simply bundles several of these together. Adding spring-boot-starter-web behind the scenes pulls in the Core Container along with the Web layer so you never have to list each jar by hand.

---

## 8. Basic Implementation

A tiny example makes the layering obvious. This class only ever touches the Core Container no matter how large your dependency list is.

**java**

```java
@Configuration
public class CoreOnlyConfig { @Bean public GreetingService greetingService() { return new GreetingService(); }
} public class GreetingService { public String greet() { return "Hello from the Core Container"; }
}
```

Nothing here needs Web or Data Access to exist. Now compare that to a class that clearly reaches into a higher layer.

### 8.1 What Breaks If You Remove A Layer

- Removing the Web dependency stops GreetingController from compiling but GreetingService keeps working
- Removing Data Access stops repository classes from compiling but plain business logic keeps working
- Removing AOP silently disables Transactional behaviour instead of causing a compile error

Notice that removing a higher layer never breaks a lower one. This asymmetry is the entire architecture summarised in one small experiment.

**java**

```java
@RestController
public class GreetingController { private final GreetingService greetingService; public GreetingController(GreetingService greetingService) { this.greetingService = greetingService; } @GetMapping("/greet") public String greet() { return greetingService.greet(); }
}
```

@RestController and @GetMapping only exist because the Web layer is present on top of the Core Container. Remove the web dependency and GreetingService still works fine on its own but GreetingController stops compiling entirely which is architecture showing up directly in your code.

---

## 9. Advanced Concepts

A few deeper details explain how Spring Boot builds on top of this same layered architecture rather than replacing it.

### 9.1 Auto Configuration Respects The Same Layers

Spring Boot's auto configuration only activates Web related beans when the Web module is present on the classpath and only activates Data Access related beans when a JDBC driver is present. It is literally checking which architecture layers exist before deciding what to configure.

### 9.2 Optional Modules Stay Optional Forever

Even in a massive enterprise application nothing forces every module to load. A batch processing service can happily include Data Access while skipping Web entirely and keep its footprint smaller.

### 9.3 Custom Modules Follow The Same Rule

When teams build their own internal shared libraries on top of Spring the same dependency direction rule applies. Shared foundation code should never depend on any one specific application built on top of it.

### 9.4 How Spring Boot Fits On Top

Spring Boot does not replace this architecture at all. It sits directly on top of it as one more layer. Auto configuration is really just Spring Boot deciding which of the existing modules Core AOP Data Access Web and so on to wire together automatically based on what it finds on the classpath. Learning the underlying architecture first is exactly why Spring Boot later feels predictable instead of magical.

---

## 10. Practical / Real-World Usage

Once you can see the architecture you start making deliberate choices about what a project truly pulls in.

- A lightweight scheduled job service includes only Core Container and Data Access
- A public facing REST API adds the Web layer on top of that same base
- An admin dashboard adds Security on top of Web for authentication and access control
- A shared internal library exposes only Core Container dependencies so any team can use it regardless of what else their project includes

None of these four setups are wrong choices. Each one is simply pulling in a different slice of the same architecture based on what that particular service has to do.

![A minimal microservice using only the Core Container compared to a full enterprise application using Core Web Data Access AOP and Security together](../images/spring-boot-microservices-a-to-z-spring-architecture/1787203766229-277227811.png)

---

## 11. Error Handling & Troubleshooting

Almost every classpath related Spring error is architecture asking to be understood correctly.

| Error | Architecture Explanation |
|---|---|
| ClassNotFoundException for a Spring class | The module that class lives in was never added as a dependency |
| NoSuchBeanDefinitionException for a Web bean | The Web module or its starter is missing from the project |
| Transactional annotation silently doing nothing | The AOP module is not on the classpath so the proxy never gets created |
| Unexpected extra beans appearing at startup | A starter pulled in more of the architecture than the project intended |

> **Debugging Tip**
> 
> Whenever a Spring class cannot be found search for that exact class name alongside the word module on the official Spring documentation. It will tell you precisely which architecture layer and which dependency you are missing.

### Quick Checklist For Picking Modules

- If the feature only needs to create or wire objects the Core Container is enough on its own
- If it needs declarative transactions or logging without touching business code then add AOP
- If it talks to a database or another system then add Data Access and Integration
- If it exposes HTTP endpoints then add the Web module

---

## 12. Testing Performance & Security

### 12.1 Testing

The Test module is deliberately kept as its own separate layer sitting directly on the Core Container. This means test support can be included in a project without dragging in Web or Data Access dependencies the tests do not need.

### 12.2 Performance

A leaner architecture footprint means fewer classes for Spring to scan at startup. Projects that only include the layers they truly use start up measurably faster than ones that pull in the entire framework by habit.

This is one more reason architecture awareness pays off directly in production rather than staying a purely academic idea.

### 12.3 Security

### 12.4 How This Shows Up In Interviews

Interviewers often ask why Spring is split into modules instead of shipping as one jar. The layered dependency direction covered in this topic is exactly the answer they are looking for. Being able to explain that the Core Container sits at the base with everything else depending on it and never the other way around shows a real understanding of the framework rather than memorised annotations.

Spring Security is intentionally its own separate module rather than part of the Core Container. This keeps every project that does not need authentication or authorization completely free of that extra layer and its overhead.

---

## 13. Best Practices

- Add dependencies layer by layer based on what a feature needs rather than copying a full starter list blindly
- When debugging a missing class error check which architecture layer that class belongs to first
- Keep shared internal libraries dependent only on the Core Container whenever possible
- Remember that lower layers should never import from higher ones in your own code either
- Use starters for convenience but still understand which raw modules they are bundling together

### Key Takeaway

1. Spring Architecture is a layered structure with the Core Container as the one shared foundation
2. Higher modules such as AOP Data Access Web and Test depend on the Core Container but never the other way around
3. This dependency direction is exactly why Spring scales from tiny services to full enterprise applications without forcing unused weight onto either
4. Most classpath and missing bean errors in Spring trace directly back to a missing architecture layer

