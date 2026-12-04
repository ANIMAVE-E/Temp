# Component Scanning

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-component-scanning

*Every single Component annotated class covered so far in this course had to get discovered by the container somehow before it could ever become a bean. Nobody manually listed those classes one by one anywhere. Something walked through the codebase looking for them automatically. That something is component scanning and this topic finally explains exactly how it finds every annotated class without a single class being named directly.*

![A package being walked by a component scanner which registers matching classes as beans](../images/spring-boot-microservices-a-to-z-component-scanning/1787204647594-219675932.png)

---

## 1. What is Component Scanning?

Component scanning is the process where Spring searches through a specified package and every sub package underneath it looking for classes marked with a stereotype annotation such as Component Service Repository or Controller. Every class it finds gets registered as a bean automatically.

Without this scanning step every single bean would need to be registered by hand through an explicit Bean method somewhere. Component scanning removes that manual step entirely by discovering annotated classes on its own.

This single change in responsibility is what let every earlier topic in this course simply add an annotation instead of worrying about how that class would ever end up inside the container.

This is exactly why marking a class with Component alone is enough to make it a bean anywhere in this course. The annotation simply marks the class as a candidate. Component scanning is the mechanism that finds it and hands it to the container.

> 💡 **Definition**
> 
> Component scanning is the process where Spring searches a specified package and its sub packages for classes marked with a stereotype annotation and automatically registers every one it finds as a bean.

---

## 2. Why Do We Need It?

Manually registering every bean through a Bean method would work but it scales terribly. A project with hundreds of classes would need hundreds of matching Bean methods maintained by hand and every new class would mean remembering to add one more registration somewhere.

### 2.1 What Manual Registration Would Cost

- A separate Bean method needed for every single class instead of just an annotation
- Configuration classes growing endlessly as a project adds more classes
- Easy to forget registering a new class and only notice when injection fails
- No natural way to organise beans by simply organising packages

### 2.2 What Automatic Discovery Gives Back

A single stereotype annotation on the class itself is enough. The class lives inside a scanned package and component scanning finds it without anyone maintaining a separate list anywhere else.

| Manual Bean Registration | Component Scanning |
|---|---|
| A Bean method needed for every class | A single stereotype annotation on the class itself |
| Configuration classes grow with every new class | Configuration classes stay small and stable |
| Forgetting to register a class causes injection failures | Any properly annotated class is found automatically |
| No natural link between package structure and beans | Package structure directly controls what gets scanned |

### 2.3 A Small Habit This Encourages

Because package structure now directly controls what gets discovered teams naturally start organising code more carefully. A messy package layout stops being just a cosmetic issue and starts affecting which classes end up as beans.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Building Inspector Walking Every Floor**
> 
> A building inspector does not wait for someone to hand them a list of rooms to check. They walk every floor of a building themselves checking each room for a specific marker such as a certification sticker on the door. Any room with that sticker gets added to the approved list. Rooms without it get skipped entirely. Component scanning behaves exactly like that inspector. Instead of waiting for a list of classes it walks through every package starting from wherever it was told to begin. Any class carrying a stereotype annotation such as Component gets added to the container's registry. Classes without that marker are simply skipped and never become beans at all.

![A building inspector walking through floors and marking rooms with the right sticker as approved while skipping rooms without one mirroring component scanning finding annotated classes](../images/spring-boot-microservices-a-to-z-component-scanning/1787204647902-793724342.png)

---

## 4. Core Concepts

A handful of ideas make up the entire component scanning mechanism.

### 4.1 The Base Package

The starting point component scanning walks from. Everything inside this package and every sub package underneath it gets checked.

### 4.2 Stereotype Annotations

The specific markers component scanning looks for including Component and the more specific Service Repository and Controller which all build on top of Component underneath.

### 4.3 Include And Exclude Filters

Rules that widen or narrow exactly which classes get picked up beyond the default stereotype based matching.

### 4.5 Where These Filters Live

Both include and exclude filters are configured directly as arguments to ComponentScan itself rather than through any separate configuration file and this keeps the entire scanning setup in one visible place.

### 4.4 Recursive Sub Package Scanning

Component scanning does not stop at the base package. It walks into every nested package underneath it as well and that is why deeply nested project structures still get fully discovered.

![Component scanning covering a base package stereotype annotations include and exclude filters and recursive sub package scanning](../images/spring-boot-microservices-a-to-z-component-scanning/1787204647984-957454923.png)

---

## 5. How It Works

Component scanning follows the exact same walk every time regardless of how large or small the codebase is.

1. Scanning starts at the configured base package
2. Every sub package underneath that base package is walked as well
3. Each class encountered is checked for a stereotype annotation
4. Any matching class becomes a bean definition registered in the container
5. Classes without a matching annotation are simply skipped and never become beans

![Component scanning starting at a base package walking every sub package checking each class for a stereotype annotation and registering matches as bean definitions](../images/spring-boot-microservices-a-to-z-component-scanning/1787204648032-76886317.png)

---

## 6. Architecture & Components

Spring Boot applications enable component scanning almost invisibly through the SpringBootApplication annotation and it quietly includes ComponentScan configured to start from the package containing the main class.

**java**

```java
@SpringBootApplication
public class DemoApplication { public static void main(String[] args) { SpringApplication.run(DemoApplication.class, args); }
}
```

Because of this default behaviour placing the main class at the root of a project's package structure ensures every class underneath it no matter how deeply nested still gets picked up by this same scan.

---

## 7. Setup & Configuration

Outside Spring Boot component scanning is configured explicitly through ComponentScan on a configuration class.

**java**

```java
@Configuration
@ComponentScan(basePackages = "com.example")
public class AppConfig {
}
```

Everything under com.example including every sub package now gets scanned for stereotype annotated classes the moment this configuration class is processed.

### 7.1 What Happens If The Package Is Wrong

Typing the wrong base package here silently means nothing inside the real package ever gets scanned. No error appears at this exact point. The failure only shows up later as a missing bean when something tries to inject a class that was never discovered.

---

## 8. Basic Implementation

A small working example ties the annotation and the scan together directly.

**java**

```java
package com.example.service; @Component
public class GreetingService { public String greet() { return "Hello from component scanning"; }
}
```

**java**

```java
@Configuration
@ComponentScan(basePackages = "com.example")
public class AppConfig {
} public class Main { public static void main(String[] args) { ApplicationContext context = new AnnotationConfigApplicationContext(AppConfig.class); GreetingService service = context.getBean(GreetingService.class); System.out.println(service.greet()); }
}
```

Nothing anywhere in AppConfig mentions GreetingService by name. The scan alone discovered it purely because it lives inside com.example and carries the Component annotation.

---

## 9. Advanced Concepts

A few deeper features let component scanning be tuned precisely when the defaults are not quite enough.

### 9.1 Include Filters

A custom filter can widen scanning to pick up classes carrying an annotation that is not one of the standard stereotypes and this is useful for teams that define their own custom markers.

### 9.2 Exclude Filters

A filter can also narrow scanning to skip specific classes entirely and this is commonly used to keep test only classes out of the main application scan.

![A base package scan widened by an include filter for a custom annotation and narrowed by an exclude filter that removes test classes from the final result](../images/spring-boot-microservices-a-to-z-component-scanning/1787204648077-264978843.png)

### 9.3 Multiple Base Packages

More than one base package can be scanned at once and this becomes useful when a project's classes are not all organised underneath one single root package.

### 9.4 A Simple Rule Of Thumb

A single well chosen root package almost always beats juggling several separate base packages since it stays easier to reason about which parts of a codebase are covered by the scan at any given time.

---

## 10. Practical / Real-World Usage

Nearly every layered Spring Boot application relies on component scanning to tie its separate packages together into one working system.

- Controllers living in a controller package get discovered automatically
- Services living in a service package get discovered automatically
- Repositories living in a repository package get discovered automatically
- A single ComponentScan or the default SpringBootApplication behaviour covers all three at once

This is exactly why a typical Spring Boot project can add a brand new controller service or repository class and have it working immediately without touching any configuration file at all.

![A single main class enabling component scanning across separate controller service and repository packages inside the same application](../images/spring-boot-microservices-a-to-z-component-scanning/1787204648131-918375579.png)

---

## 11. Error Handling & Troubleshooting

Most component scanning problems come down to a class simply sitting outside the scanned package rather than anything more complicated.

| Symptom | What It Usually Means |
|---|---|
| NoSuchBeanDefinitionException for an annotated class | That class sits outside the configured base package |
| A class scanned twice appearing as duplicate beans | Overlapping ComponentScan configurations covering the same package |
| A class silently never becoming a bean | The class is missing a stereotype annotation entirely |
| Unexpected extra beans appearing | An overly broad base package pulled in classes that were never meant to be scanned |

> **Debugging Tip**
> 
> If an annotated class never turns into a bean check its package location against the configured base package first. This single mismatch causes the overwhelming majority of component scanning related bugs.

### A Habit Worth Building

- Check the package path of a class before assuming a missing bean is a configuration bug
- Keep the main class at the package root so the default scan naturally covers the whole project
- Treat an unexpectedly large set of scanned beans as a signal to review the base package scope

---

## 12. Testing Performance & Security

### 12.1 Testing

Tests can scope component scanning to a narrower package than production configuration uses and this loads only the specific beans that particular test needs rather than the entire application.

### 12.2 Performance

Scanning a very large codebase does add measurable startup time since every class in the scanned packages must be inspected. Keeping the base package reasonably scoped helps keep this cost proportional to what a service needs.

### 12.3 Security

Component scanning carries no security behaviour on its own though an overly broad base package could accidentally register classes never meant to be exposed as beans and that is worth checking in security sensitive projects.

### 12.4 A Closing Note On Scope

A base package that is too wide is rarely a security disaster on its own but it does widen what a determined reviewer has to check. Keeping scan scope tight is a small habit that pays off during every future audit of the codebase.

---

## 13. Best Practices

- Place the main class at the root of the package structure so the default scan covers everything
- Keep the base package scoped to what a service needs rather than scanning unrelated code
- Use exclude filters deliberately rather than accidentally picking up test only classes
- Organise packages by layer or by feature so scanning naturally mirrors the project's structure
- Check package placement first whenever an annotated class fails to become a bean

### Key Takeaway

1. Component scanning automatically discovers and registers stereotype annotated classes as beans
2. It walks a configured base package and every sub package underneath it recursively
3. Spring Boot enables this by default starting from the package containing the main class
4. Include and exclude filters let scanning be widened or narrowed beyond the default stereotype matching

