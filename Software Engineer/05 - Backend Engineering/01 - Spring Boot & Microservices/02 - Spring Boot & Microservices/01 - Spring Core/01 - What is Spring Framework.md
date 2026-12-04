# What is Spring Framework

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-what-is-spring-framework

*Spring Framework is one of the first things every Java backend developer runs into sooner or later. It is not just another library you add and forget. It is the base on which most enterprise Java systems are built today including modern Spring Boot applications and microservices. In this topic we break down what Spring is why it was created how it works underneath and how you start using it in a real project.*

![Simple component view of how a developer writes code that delegates to Spring Framework which reads bean definitions through its IoC Container to produce managed beans and a working application](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203625598-157549239.png)

---

## 1. What is Spring Framework?

Spring Framework is an open source application framework for Java. It gives you a structured way to build applications instead of writing everything by hand from scratch. Before Spring came along Java developers had to manage object creation and wiring manually and that made large applications hard to maintain over time.

At its core Spring is built around one big idea called Inversion of Control. Instead of your code creating and managing objects on its own Spring takes over that job. Your code just tells Spring what it needs and Spring hands it over already built and ready to use.

Spring is also not one single tool doing everything. It is a collection of modules that work together as one ecosystem. There is a module for core container work a module for data access a module for building web applications and many more. You pick only the modules your project requires and leave the rest out.

> 💡 **Definition**
> 
> Spring Framework is a toolkit that handles object creation wiring and configuration for you so you can spend your time writing business logic instead of plumbing code.

![High level view of your application talking to Spring Framework which manages the IoC container and its modules to produce a working application](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203625973-783526407.png)

---

## 2. Why Do We Need It?

Before understanding why Spring exists it helps to look at what Java development looked like without it. Every object had to be created by hand. Every dependency had to be wired by hand. If class A needed class B someone had to write the exact code to create B and then pass it into A.

This sounds manageable for a small program. But once an application grows to hundreds of classes this manual wiring turns into a nightmare. Code becomes tightly coupled. Testing becomes hard because you cannot easily swap one implementation for another. Changing one class ends up breaking five other classes because everything is glued together by hand.

### 2.1 Problems Before Spring

- Objects were created and wired manually all over the codebase
- Classes were tightly coupled to their exact dependencies
- Testing was painful because dependencies could not be swapped for mocks easily
- Any configuration change meant editing and recompiling code
- There was no standard way to manage database access or transactions

### 2.2 What Changes With Spring

Spring flips this model completely. You describe what your objects need and Spring builds and wires them for you behind the scenes. This is called Dependency Injection and it is one of the biggest reasons Spring became so popular across the Java world. Your classes stay loosely coupled with each other. You can swap one implementation for another without touching the class that uses it. Testing becomes far easier because you can inject fake or mock objects during a test run.

| Without Spring | With Spring |
|---|---|
| Objects created manually with the new keyword everywhere | Spring container creates and manages objects for you |
| Classes tightly coupled to concrete implementations | Classes depend on interfaces and get implementations injected |
| Hard to write unit tests due to hard coded dependencies | Easy to test using dependency injection and mocking |
| No standard transaction or data access handling | Built in support for transactions JDBC and ORM tools |
| Configuration mixed together with business logic | Configuration kept cleanly separate from business logic |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: The Restaurant Kitchen**
> 
> Think of a restaurant kitchen for a moment. A customer places an order. The head chef does not go out and personally grow the vegetables or manufacture the plates on the spot. The kitchen already has an ingredient store fully stocked and ready. The head chef simply picks what is needed from that store combines it properly and hands over a ready made dish to the customer. Spring works in the exact same way. Your application code is like the customer placing an order. The Spring Container is like the head chef. The bean definitions and configuration act like the ingredient store which tells the chef what is available and how each item should be prepared. When your code asks for an object the container does not make you build it from scratch. It picks the right pieces wires them together correctly and hands you a ready to use object. This is exactly why the pattern is called Inversion of Control. In a normal kitchen without staff a customer might have to cook their own food from raw ingredients. Here the control is inverted completely. The kitchen which is the container takes control of preparing everything and the customer which is your code just consumes the finished result.

![Spring container compared to a restaurant kitchen chef preparing a ready made dish](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626037-869436293.png)

---

## 4. Core Concepts

Before going any deeper it helps to get comfortable with a handful of terms that keep showing up again and again inside Spring. These are the building blocks behind everything else you will learn in this entire course.

### 4.1 Inversion of Control (IoC)

This is the overall principle behind the kitchen analogy above. Instead of your code controlling when and how objects get created that control is handed over to a container that sits above your code.

### 4.2 Dependency Injection (DI)

This is how IoC gets implemented inside Spring in practice. Rather than a class creating its own dependencies with the new keyword those dependencies are supplied to it from outside. This supply can happen through a constructor a setter method or directly on a field.

### 4.3 Spring Container

The container is the engine that does all the heavy lifting inside Spring. It reads your configuration whether that configuration is written using Java annotations or an older style XML file and it creates manages and wires every single object your application needs. The two containers you will hear about most often are BeanFactory and ApplicationContext.

### 4.4 Bean

In Spring language any object that is created and managed by the container is called a bean. You never call new on these objects yourself. You describe them once through configuration and the container takes care of creating them and handing them out wherever they are needed across the application.

### 4.5 ApplicationContext

ApplicationContext is the container used in almost every real Spring project today. It builds on top of the more basic BeanFactory and adds extra features like event publishing internationalization support and much easier integration with Spring AOP.

| Annotation | What It Does |
|---|---|
| @Component | Marks a plain class as a Spring managed bean |
| @Service | Marks a class as a service layer bean holding business logic |
| @Repository | Marks a class as a data access bean and enables exception translation |
| @Controller | Marks a class as a web layer bean that handles incoming requests |
| @Configuration | Marks a class as a source of bean definitions |
| @Bean | Marks a method inside a configuration class as producing a bean |
| @Autowired | Tells Spring to inject a matching bean automatically |
| @Qualifier | Picks a specific bean by name when more than one match exists |
| @Primary | Marks one bean as the default choice among several matching candidates |
| @Value | Injects a value coming from a properties file or the environment |

![Relationship between configuration metadata the IoC container beans and dependency injection](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626096-81139447.png)

---

## 5. How It Works

Now that the vocabulary is clear let us walk through what happens step by step when a Spring application starts up from the very first line of code.

1. You write plain Java classes and mark them with annotations like @Component or you define them inside a @Configuration class
2. When the application starts Spring reads this configuration and builds a blueprint called a bean definition for every object
3. The container goes through each bean definition one by one and creates the actual object in memory
4. If a bean depends on another bean the container resolves that dependency first and injects it in
5. Once every dependency is wired correctly the bean is marked ready and made available inside the container
6. Your application code simply asks the container for a bean whenever it needs one

![Bean creation lifecycle starting from reading the bean definition to the bean being ready in the container](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626158-80848678.png)

There is also a lifecycle hook system built right into this process. You can run your own code immediately after a bean is created using a method marked with @PostConstruct and you can run cleanup code right before a bean is destroyed using @PreDestroy. This gives you fine control over setup and teardown logic without writing boilerplate for it every single time.

---

## 6. Architecture & Components

Spring is not one single jar file trying to do everything at once. It is broken down cleanly into modules and a project only includes the modules it needs.

### 6.1 Core Container

This is the foundation the entire framework sits on. It contains the Beans module the Core module the Context module and the SpEL module which stands for Spring Expression Language and is used to query and manipulate objects at runtime.

### 6.2 AOP and Aspects Module

This module lets you add cross cutting behaviour like logging security checks or transaction management without touching your actual business logic code directly. We cover this in more depth inside the advanced section further below.

### 6.3 Data Access and Integration

This group of modules handles everything related to databases and messaging systems. It includes JDBC support ORM integration with tools like Hibernate transaction management and messaging support for asynchronous communication.

### 6.4 Web Module

This is where Spring MVC lives along with WebSocket support. This exact module is what eventually powers Spring Boot web applications and REST APIs that you will build later in this course.

### 6.5 Test Module

Spring ships with strong testing support right out of the box. It integrates cleanly with JUnit and lets you load a real or a partial application context during your test runs without much extra setup.

![Spring framework layered architecture showing core container aop data access web and test modules](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626218-851717097.png)

| Module | Purpose |
|---|---|
| Core Container | Holds beans core context and expression language support |
| AOP | Adds cross cutting logic like logging and security without touching business code |
| Data Access and Integration | Handles JDBC ORM transactions and messaging |
| Web | Powers Spring MVC and REST style web applications |
| Test | Provides tools to test beans and the application context easily |

---

## 7. Setup & Configuration

Setting up Spring in a modern project is fairly straightforward because build tools handle most of the heavy lifting for you. Here is what a basic setup looks like using Maven.

**xml**

```xml
<dependency> <groupId>org.springframework</groupId> <artifactId>spring-context</artifactId> <version>6.1.13</version>
</dependency>
```

If your project uses Gradle instead the same dependency looks like this.

**groovy**

```groovy
implementation 'org.springframework:spring-context:6.1.13'
```

Once the dependency is in place you configure your beans. Modern Spring projects almost always use Java based configuration instead of XML because it is type safe and far easier to navigate inside an IDE. A configuration class typically looks like this.

**java**

```java
@Configuration
public class AppConfig { @Bean public Engine engine() { return new Engine(); } @Bean public Car car() { return new Car(engine()); }
}
```

---

## 8. Basic Implementation

Let us put everything together now with a small working example. We will build two simple classes and let Spring wire them together instead of doing it by hand.

**java**

```java
public class Engine { public String start() { return "Engine started"; }
}
```

**java**

```java
public class Car { private final Engine engine; public Car(Engine engine) { this.engine = engine; } public void drive() { System.out.println(engine.start()); System.out.println("Car is moving"); }
}
```

**java**

```java
public class Main { public static void main(String[] args) { ApplicationContext context = new AnnotationConfigApplicationContext(AppConfig.class); Car car = context.getBean(Car.class); car.drive(); }
}
```

Notice something important here. The Main class never wrote new Engine() or new Car() by hand anywhere. It simply asked the container for a Car bean and the container handed over a fully wired object with the Engine already injected inside it. When you run this program the output will read Engine started followed by Car is moving on the next line.

---

## 9. Advanced Concepts

Once the basics start feeling comfortable there are a few deeper concepts worth understanding because they show up constantly across real Spring projects.

### 9.1 Aspect Oriented Programming in Depth

AOP lets you wrap extra behaviour around a method without editing that method directly. A common example is logging. Instead of writing a log statement inside every single method Spring creates a proxy object that sits around your bean. Calls to your bean pass through this proxy first before they ever reach your real code.

This proxy can run code before the method after the method or even wrap around the entire method call. This is exactly how a feature like @Transactional works behind the scenes. You place one annotation on a method and Spring wraps a proxy around it that starts a transaction before your method runs and either commits or rolls back once it finishes.

![AOP proxy intercepting a method call to run advice before and after the target method](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626282-491470420.png)

### 9.2 Bean Scopes

By default every bean inside Spring is a singleton which means only one shared instance is created and reused everywhere it is needed. Spring also supports other scopes though. A prototype scope creates a brand new instance every single time the bean is requested. There are also web aware scopes like request and session scope which are tied to the lifetime of a single HTTP request or an HTTP session.

### 9.3 Profiles

Profiles let you switch configuration based on the environment you are running in. You might want a different database connection for local development for testing and for production. Instead of writing if else checks scattered everywhere you mark beans with a profile name and activate only the profile you need when the application starts up.

---

## 10. Practical / Real-World Usage

Spring Framework rarely gets used all by itself in modern projects. It usually forms the base layer sitting underneath something bigger and more specific.

- Spring Boot applications are built directly on top of core Spring Framework concepts covered in this topic
- Enterprise backend systems use Spring to manage services repositories and transactions in a clean and consistent way
- Batch processing jobs use Spring to organise steps readers writers and processors into a manageable pipeline
- Microservices built with Spring Boot rely on the exact same IoC and DI concepts explained right here
- Scheduled background jobs inside larger applications are wired and managed the same way as any other bean

![A typical enterprise application flow moving from client through load balancer controller service repository and database](../images/spring-boot-microservices-a-to-z-what-is-spring-framework/1787203626348-151545704.png)

The important thing to notice is that all of this practical usage sits on the same foundation. Whether you end up building a REST API a batch job or a full blown microservice the underlying container beans and dependency injection behave exactly the way described throughout this topic.

---

## 11. Error Handling & Troubleshooting

When you start working with Spring a handful of errors show up again and again especially for beginners. Knowing what they mean up front saves a lot of debugging time later.

| Error | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException | You asked the container for a bean type that was never registered or scanned |
| BeanCreationException | Something went wrong while the container was trying to build one specific bean |
| Circular dependency error | Bean A needs Bean B and Bean B needs Bean A creating a loop the container cannot resolve |
| NoUniqueBeanDefinitionException | More than one bean matches the type you asked for and Spring does not know which one to pick |
| ClassNotFoundException during startup | A required dependency jar is missing from the classpath or its version does not match |

> **Debugging Tip**
> 
> A quick habit that saves a lot of time is reading the very first line of a Spring startup error stack trace carefully. Spring almost always tells you the exact bean name and the exact reason in plain language before the rest of the long stack trace even begins.

---

## 12. Testing Performance & Security

### 12.1 Testing

Spring makes testing far easier compared to manually wired code because dependencies can be swapped for mocks or fakes without touching the class under test at all. You can load a real application context during integration tests or you can test a single bean in complete isolation using plain unit tests without starting the whole container.

- JUnit is the standard testing library used alongside Spring
- Mockito is commonly used to create mock dependencies for unit tests
- A test specific application context can be loaded when you need integration style testing
- Individual beans can be tested in isolation without touching the container at all

### 12.2 Performance

Creating the container and scanning for beans does add some startup time to an application. For most applications this cost is small and well worth it for the flexibility you gain in return. Lazy initialization can be used for beans that are expensive to create but are not needed immediately at startup time.

### 12.3 Security

Spring itself does not force any security rules on your beans directly. Security inside the Spring ecosystem is usually handled by a separate project called Spring Security which builds on top of these exact same IoC and AOP concepts to protect methods and endpoints.

---

## 13. Best Practices

- Prefer constructor injection over field injection because it makes dependencies explicit and much easier to test
- Keep each bean focused on one responsibility instead of packing multiple jobs into a single class
- Avoid circular dependencies by rethinking class boundaries rather than working around the error
- Use profiles for environment specific configuration instead of hard coding values inside the code
- Keep configuration classes clean and readable by grouping related beans together sensibly
- Write unit tests for beans in isolation before relying only on full integration tests
- Read startup errors carefully since Spring usually explains the exact problem in the very first line

### Key Takeaway

1. Spring Framework takes over object creation and wiring through Inversion of Control and Dependency Injection
2. A bean is simply any object that the container creates and manages on your behalf
3. The framework is organised into modules like Core AOP Data Access Web and Test so a project only uses what it needs
4. Everything learned here about beans and dependency injection carries forward directly into Spring Boot and microservices later in this course

