# Application Entry Point

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-application-entry-point

*Maven and Gradle with Spring Boot both covered how a jar gets built without ever explaining how the JVM knows which single class inside that jar to start running. This topic opens up exactly that mechanism at the JVM and jar level.*

![A jar containing thousands of classes with its MANIFEST.MF Main-Class attribute designating exactly one class as the entry point](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202161561-245015522.png)

---

## 1. What is an Application Entry Point?

An application entry point is the single class the JVM starts executing from the moment a jar file gets run marked inside that jar's manifest file rather than chosen arbitrarily.

A jar can contain thousands of classes across dozens of packages yet only one of them ever gets named as the actual starting point for that specific run.

A developer debugging a no main manifest attribute error after building with the plain jar task instead of bootJar and discovering the missing entry point declaration was the real cause is a realistic picture of this topic in practice.

Nothing about the application code itself needed to change once the correct build task was used since the manifest was the only thing missing.

> 💡 **Definition**
> 
> An application entry point is the single class the JVM starts executing from the moment a jar file gets run marked inside that jar's manifest file rather than chosen arbitrarily.

---

## 2. Why Do We Need a Defined Entry Point?

The JVM has no way to guess which of thousands of possible classes inside a jar should be the one it starts running without an explicit instruction.

This exact ambiguity is precisely why the manifest based approach became the standard solution across the entire Java ecosystem.

### 2.1 What a Defined Entry Point Makes Possible

- Running a jar with one simple command without specifying a class name manually
- Packaging a large application into one file while still starting from exactly the right place
- Letting a build tool automate exactly where execution should begin
- Keeping a single unambiguous starting point no matter how large a codebase grows

### 2.2 What Would Be Lost Without It

Without a defined entry point every single run would require manually naming the exact starting class by hand on the command line.

| Without a Defined Entry Point | With a Defined Entry Point |
|---|---|
| The exact starting class must be named manually every run | The jar itself already knows where to start |
| A large jar with many classes offers no clear starting place | One class is unambiguously marked as the starting point |
| Running a jar with java dash jar alone would not work at all | java dash jar alone is enough to start the application |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Building's Single Front Door Listed On Its Address Plaque**
> 
> A large office building might have dozens of internal doors hallways and stairwells scattered throughout its many floors. Despite all that internal complexity its address plaque out front lists exactly one official entrance and every visitor delivery and mail carrier always starts at that one specific door no matter how large the building grows inside. A jar file's entry point works this exact same way. Thousands of classes can live inside that jar across dozens of packages yet the manifest plays the role of that address plaque naming exactly one class as the official starting door the JVM always walks through first.

![A large building with many internal doors listing exactly one official entrance on its address plaque with every visitor starting at that one door mirroring a jar's manifest naming exactly one entry point class](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202161842-731920429.png)

---

## 4. Core Concepts

A handful of rules explain exactly how the JVM and a jar file agree on where execution should begin.

### 4.1 The JVM Requires A public static void main Method

Any class the JVM can start from must declare a method matching this exact signature since that is the one method signature the JVM knows how to invoke directly.

### 4.2 Main-Class In The Manifest Tells The JVM Where To Start

A jar's manifest file includes a Main dash Class entry naming the fully qualified class the JVM should load and run the moment java dash jar gets used.

### 4.3 Spring Boot Points Main-Class At Its Own Launcher

Rather than pointing directly at an application's own class Spring Boot's manifest points Main dash Class at its own launcher class which then locates and starts the real application afterward.

### 4.4 Exactly One Entry Point Per Deployable Jar

A single executable jar only ever declares one Main dash Class entry meaning exactly one entry point exists for any given deployable artifact.

### 4.5 A Class With A Main Method Still Needs To Be Referenced

Having a class with the correct main method signature is not enough on its own that class still needs to be named somewhere in the manifest chain.

![The JVM requiring a public static void main method Main-Class in the manifest telling the JVM where to start Spring Boot pointing Main-Class at its own launcher and exactly one entry point per deployable jar](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202162025-551590924.png)

---

## 5. How It Works

A short sequence explains exactly what happens between running java dash jar and an application starting for real.

1. A developer runs java dash jar against the packaged application
2. The JVM reads the manifest file bundled inside that jar
3. It finds and starts the launcher class named in Main dash Class
4. That launcher locates the real application class and SpringApplication dot run takes over from there

![A developer running java dash jar the JVM reading MANIFEST.MF finding and starting the launcher named in Main-Class the launcher locating the real application class and SpringApplication.run taking over](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202162118-445076499.png)

---

## 6. Architecture & Components

Inspecting a real manifest file shows exactly what this entry point declaration looks like in practice.

**text**

```text
Manifest-Version: 1.0
Main-Class: org.springframework.boot.loader.launch.JarLauncher
Start-Class: com.company.orders.OrdersServiceApplication
```

Main dash Class points at Spring Boot's own launcher while a separate Start dash Class entry names the real application class that launcher eventually delegates to.

**text**

```text
Spring-Boot-Version: 3.2.0
Spring-Boot-Classes: BOOT-INF/classes/
Spring-Boot-Lib: BOOT-INF/lib/
```

These additional manifest entries tell the launcher exactly where to find compiled classes and bundled dependencies inside the jar's nested structure.

This exact inspection is often the very first step a developer takes when a packaged jar refuses to start as expected.

---

## 7. Setup & Configuration

Extracting and viewing this manifest directly from a real built jar confirms exactly this structure.

**bash**

```bash
unzip -p orders-service.jar META-INF/MANIFEST.MF
```

Running this command against any Spring Boot executable jar reveals the exact same two line structure separating the launcher from the real application class.

Comparing this output against a plain jar built without the repackage step quickly shows exactly what that missing step would have added.

This specific error message is distinctive enough that experienced developers recognize its cause almost immediately.

---

## 8. Basic Implementation

The application class itself still needs the standard main method even though the manifest never points at it directly.

**java**

```java
@SpringBootApplication
public class OrdersServiceApplication { public static void main(String[] args) { SpringApplication.run(OrdersServiceApplication.class, args); }
}
```

This exact method is precisely what the launcher class named in Main dash Class eventually calls once it has finished setting up the application correctly.

A developer never needs to worry about this handoff happening correctly since Spring Boot's tooling already handles every step of it automatically.

This understanding removes what would otherwise feel like an unexplainable piece of framework magic.

---

## 9. Advanced Concepts

One truly non obvious detail explains why Spring Boot never points Main dash Class directly at an application's own class.

### 9.1 Dependencies Live Nested Inside BOOT-INF lib

A Spring Boot executable jar bundles every dependency inside a nested BOOT dash INF slash lib folder rather than a flat classpath a plain jar would use.

![Dependencies nested inside BOOT-INF lib meaning a flat classpath alone cannot find them so JarLauncher sets up a special classloader first before delegating to the real main class](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202162182-556809002.png)

### 9.2 JarLauncher Builds A Special Classloader First

The launcher named in Main dash Class exists specifically to build a classloader capable of finding those nested dependencies before ever calling the real application's main method.

This exact design choice is why a Spring Boot executable jar cannot simply reuse the same flat classpath convention a plain jar would use.

This confirmation step is a quick and reliable way to catch a misconfigured build before it ever reaches a real deployment.

---

## 10. Practical / Real-World Usage

Real developers run into this exact mechanism whenever they inspect or troubleshoot a packaged jar directly.

- Inspecting a jar's manifest to confirm exactly which launcher and class it points to
- Debugging a no main manifest attribute error by checking for a missing entry point
- Understanding why a Spring Boot jar's manifest never points directly at the application class
- Confirming a build tool correctly repackaged a jar with the right manifest entries

![A jar built with the plain jar task by mistake producing a no main manifest attribute error with the missing Main-Class entry being the real cause](../images/spring-boot-microservices-a-to-z-application-entry-point/1787202162242-390452219.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to the entry point usually trace back to a missing or incorrect manifest entry.

| Symptom | What It Usually Means |
|---|---|
| A no main manifest attribute error appears | The jar was built without going through the repackage or bootJar step |
| java dash jar starts the wrong class entirely | The manifest's Start dash Class entry points at an unexpected class |
| A jar runs locally but not after a manual rebuild | That rebuild skipped the plugin responsible for writing the correct manifest |
| A class with a main method still cannot be run with java dash jar | That class was never referenced by the jar's own manifest at all |

Checking whether that class is named anywhere in the manifest chain at all usually explains this exact confusion quickly.

> **Debugging Tip**
> 
> A no main manifest attribute error almost always means the jar was built without going through the repackage or bootJar step in the two previous topics.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test never goes through this exact entry point mechanism at all since Spring Boot's testing support starts an application context directly rather than through java dash jar.

This difference is exactly why a test can start in milliseconds without ever needing to build or run a full executable jar first.

### 12.2 Performance

The extra launcher step adds a negligible amount of startup time compared to the overall cost of starting the application context itself.

This small overhead stays consistent regardless of how large an application's dependency list eventually grows.

### 12.3 Security

A manifest pointing at an unexpected or tampered entry point class would be a serious concern making manifest integrity worth verifying for any artifact from an untrusted source.

A team receiving a jar from an external source should treat this exact verification as a basic supply chain security check.

---

## 13. Best Practices

- Always build a deployable jar through repackage or bootJar rather than a plain packaging task
- Inspect a jar's manifest directly when troubleshooting a startup failure
- Keep exactly one class carrying SpringBootApplication as the true application entry point
- Avoid manually editing a generated manifest file rather than fixing the build configuration instead
- Verify a downloaded or transferred jar's manifest before trusting it in a sensitive environment

### Key Takeaway

1. An entry point is the single class the JVM starts executing marked inside a jar's manifest
2. Main dash Class in that manifest tells the JVM exactly which class to start from
3. Spring Boot points Main dash Class at its own launcher rather than the application class directly
4. That launcher exists specifically to handle dependencies nested inside BOOT dash INF lib

