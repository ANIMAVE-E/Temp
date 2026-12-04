# Maven with Spring Boot

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-maven-with-spring-boot

*Spring Boot Parent and Dependency Management what a project inherits from Maven without ever explaining the actual plugin responsible for turning compiled code into a runnable jar. This topic covers that plugin directly along with the everyday Maven commands built around it.*

![mvn clean compile test package triggering fixed lifecycle phases in order with spring-boot-maven-plugin hooking into package to produce an executable jar](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029168-940881883.png)

---

## 1. What is Maven with Spring Boot?

Maven with Spring Boot centers on the spring boot maven plugin which hooks into Maven's own build lifecycle to turn a normal compiled jar into a self contained executable one.

This plugin works alongside the parent project and dependency management earlier in this module rather than replacing anything either of those provide.

These three pieces together cover nearly everything a developer needs to understand about how Maven and Spring Boot work together in practice.

A CI pipeline running mvn clean package to produce the exact same executable jar a developer would get locally then deploying that single file directly is a realistic picture of this topic in practice.

Nothing about that deployment needed a separate dependency installation step since every dependency already lived bundled inside that single jar file.

> 💡 **Definition**
> 
> Maven with Spring Boot centers on the spring boot maven plugin which hooks into Maven's own build lifecycle to turn a normal compiled jar into a self contained executable one.

---

## 2. Why Do We Need This Plugin?

A plain compiled jar cannot run on its own since it never bundles the dependencies or the special launcher a Spring Boot application needs.

### 2.1 What This Plugin Makes Possible

- Packaging every dependency directly inside one single runnable jar file
- Running an application locally through one simple Maven command during development
- Deploying a single file to a server without installing any dependencies separately
- Keeping the exact same build process consistent between a laptop and a CI pipeline

### 2.2 What Would Be Lost Without It

Without this plugin a developer would need to manually bundle every dependency and write a custom launcher just to get a single runnable file.

| Without This Plugin | With This Plugin |
|---|---|
| Dependencies must be bundled manually into a runnable jar | One command bundles every dependency automatically |
| A server needs its own dependencies installed separately | One self contained jar runs anywhere Java itself runs |
| Local development and CI use different build approaches | The exact same command produces the exact same result everywhere |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: An Assembly Line With Fixed Stations In A Fixed Order**
> 
> A car factory's assembly line runs through fixed stations in a strict fixed order the frame station first then the engine station then paint and finally inspection. Each station only does its own job the moment the car in front of it reaches that exact point on the line skipping a station or running them out of order breaks the entire process. Maven's build lifecycle runs through this exact same kind of fixed station order. Compile runs before test which runs before package and the spring boot maven plugin hooks into that package station specifically transforming a plain jar into a finished executable one right at that exact point on the line.

![A car moving through a frame station an engine station a paint station and an inspection station in fixed order with a finished car rolling off the line mirroring Maven's fixed lifecycle phases](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029499-727648410.png)

---

## 4. Core Concepts

A handful of rules explain exactly how this plugin fits into Maven's own build process.

### 4.1 Maven's Lifecycle Is A Fixed Ordered Sequence

Maven always runs its build phases in the exact same fixed order such as validate compile test and package regardless of which specific command triggered the build.

### 4.2 repackage Runs During The package Phase

The spring boot maven plugin's repackage goal hooks directly into the package phase transforming the plain jar Maven just produced into an executable one.

### 4.3 spring-boot run Starts The App Directly

Running mvn spring dash boot colon run starts the application directly from source during local development without needing the final packaged jar at all.

### 4.4 A Later Phase Always Runs Every Earlier One First

Requesting a later phase such as package automatically runs every earlier phase including compile and test first in the exact same fixed order.

### 4.5 build-info Records Useful Metadata

The plugin's build info goal can record version and build time details directly into the packaged jar useful for confirming exactly which build is currently running.

![Maven's lifecycle being a fixed ordered sequence repackage running during the package phase spring-boot run starting the app directly and a later phase always running every earlier one first](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029563-443178443.png)

---

## 5. How It Works

A short sequence explains exactly what happens the moment a developer runs the package command.

1. The developer runs mvn package
2. Maven runs validate compile and test in their fixed order first
3. It reaches the package phase producing a plain compiled jar
4. The spring boot maven plugin's repackage goal fires transforming that jar into a self contained executable one

![A developer running mvn package Maven running validate compile and test first reaching the package phase and the spring-boot-maven-plugin's repackage goal firing to produce a self contained executable jar](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029650-374588916.png)

---

## 6. Architecture & Components

Declaring this plugin in the build file shows exactly how a project opts into this exact behaviour.

**xml**

```xml
<build> <plugins> <plugin> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-maven-plugin</artifactId> </plugin> </plugins>
</build>
```

A project generated through Spring Initializr already includes this exact block automatically leaving nothing extra for a developer to configure.

**bash**

```bash
mvn dependency:tree
```

Running this familiar command in an earlier topic works exactly the same way inside a Spring Boot project as it would in any other Maven project.

---

## 7. Setup & Configuration

Running the application directly during development skips the packaging step entirely.

**bash**

```bash
mvn spring-boot:run
```

This single command compiles and starts the application immediately making it the fastest way to test a change without waiting for a full jar to be built.

A developer iterating quickly on a small change often reaches for this exact command dozens of times throughout a single working session.

Most developers reach for this exact command far more often than the full package command during a typical working day.

---

## 8. Basic Implementation

Producing the final deployable jar uses the package command in the sequence above.

**bash**

```bash
mvn clean package
```

Adding clean before package guarantees every previous build artifact gets removed first avoiding any stale leftover file from an earlier build.

Skipping this clean step occasionally saves a small amount of time but risks a confusing leftover artifact sneaking into a later build.

This exact command usually appears as one of the very first steps inside any CI pipeline building a Spring Boot project.

---

## 9. Advanced Concepts

Two details commonly confuse a developer new to this plugin's exact behaviour.

### 9.1 The Plain Jar And The Final Jar Are Not The Same Artifact

Maven's own compile and package phases originally produce a plain jar that the repackage goal then transforms into a completely different executable artifact.

![The plain jar before repackaging not being the same artifact as the final executable jar compared to skipping the repackage step leaving a jar java dash jar cannot run](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029706-325602590.png)

### 9.2 Skipping repackage Leaves An Unrunnable Jar

A jar built without this plugin's repackage step lacks the bundled dependencies and the special launcher class making it impossible to run directly with java dash jar.

Recognizing this exact symptom quickly saves a developer from assuming something more mysterious is wrong with the application itself.

This narrower test command is often the fastest way to confirm a change did not break anything before committing to a full package build.

---

## 10. Practical / Real-World Usage

Real teams reach for these exact Maven commands constantly across local development and automated pipelines.

- mvn spring-boot:run for fast local development without a full packaging step
- mvn clean package for producing the final deployable executable jar
- mvn test alone for running just the test suite without packaging anything
- A CI pipeline running the same package command a developer would run locally

![A CI pipeline running mvn clean package to produce the same executable jar a developer would get locally then deploying that single file directly with no separate dependency install](../images/spring-boot-microservices-a-to-z-maven-with-spring-boot/1787202029845-741361701.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to this plugin usually trace back to a missing plugin declaration or a misunderstood build phase.

| Symptom | What It Usually Means |
|---|---|
| A packaged jar fails to run with java dash jar | The spring boot maven plugin was never declared in the build file at all |
| mvn spring-boot:run fails with a plugin not found error | The project is missing this plugin's declaration entirely |
| A stale class appears in a fresh build unexpectedly | The clean phase was skipped before running package again |
| Tests get skipped unexpectedly during packaging | A test skip flag was left set from an earlier command |

Checking for a leftover skip tests flag left over from an earlier command usually explains this kind of unexpected behaviour.

> **Debugging Tip**
> 
> A packaged jar that fails to run with java dash jar almost always means the spring boot maven plugin was never declared in the project's build file at all.

---

## 12. Testing Performance & Security

### 12.1 Testing

Maven's test phase already runs automatically before package ensuring a broken test suite blocks a bad jar from ever being produced.

This built in safeguard is one of the quieter but most valuable protections this entire fixed lifecycle order provides.

This exact consistency is what gives a team real confidence that a build passing locally will also pass the exact same way in CI.

### 12.2 Performance

The repackage step adds only a small amount of time to an overall build since it mainly copies dependencies rather than recompiling anything.

This cost stays predictable even as a project's dependency list grows across many starters.

### 12.3 Security

Keeping this plugin's version aligned with the parent project's version avoids a subtle mismatch that could otherwise affect how dependencies get bundled.

Letting the parent project manage this plugin's version automatically is usually the simplest way to avoid this exact mismatch entirely.

---

## 13. Best Practices

- Use mvn spring-boot:run for fast everyday local development
- Always include clean before package when producing a build meant for deployment
- Keep the CI pipeline running the exact same Maven command a developer would run locally
- Avoid manually building a jar outside this plugin when an executable jar is what is needed
- Confirm the plugin's version stays aligned with the project's overall Spring Boot version

### Key Takeaway

1. The spring boot maven plugin hooks into Maven's package phase through its repackage goal
2. Maven's build lifecycle always runs its fixed phases in the exact same order
3. mvn spring-boot:run starts an application directly without a full packaging step
4. A plain jar and the final executable jar are truly different artifacts

