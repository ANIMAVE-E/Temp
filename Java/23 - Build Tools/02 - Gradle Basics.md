# Gradle Basics

*Java › Build Tools*

Source: https://algorithmxlr8.io/languages/java/module-23-build-tools/gradle-basics

Maven Basics covered the original, still dominant answer to automating a Java build: an XML pom.xml file and a fixed sequence of phases. **Gradle** is a newer build tool solving the exact same problem, running the same javac and jar underneath, but built around a build script written in real code rather than XML, and around a more flexible model of the work itself.  
Neither tool is strictly better in every situation, and this topic covers Gradle on its own terms before closing with a factual, side by side comparison of the two.

---

## 1. Recap: Why a Second Build Tool at All

Both Maven and Gradle exist to solve the same underlying problem Maven Basics opened with: manually running javac and jar for a real, multi-file project does not scale. Both tools compile your code with the same compiler, resolve dependencies from the same kinds of repositories, and eventually produce the same kind of jar file.  
Where they differ is entirely in how you describe the build, and in the performance characteristics of the tool doing the work.

![Maven and Gradle both automate the same underlying javac and jar steps, but describe the build differently, Maven with XML and a fixed lifecycle, Gradle with a code based script](images/gradle-basics/1784369917888-592925774.png)

*Same job underneath, a different way of telling the tool how to do it.*

---

## 2. The build.gradle File: Groovy and Kotlin DSL

Where Maven reads pom.xml, Gradle reads a file usually named **build.gradle**. The most important difference from pom.xml is that build.gradle is not a data file describing your project, it is an actual script, written in a real programming language, that Gradle executes to configure the build.  
Two languages are supported for this script. **Groovy** is the original choice and still the one you will see most often in existing projects and tutorials. **Kotlin** is a newer, alternative choice, written in files named **build.gradle.kts**, and it gives you full IDE autocomplete and compile-time type checking on your build script itself, something a Groovy script cannot offer as strictly.

![Both Groovy build.gradle files and Kotlin build.gradle.kts files configure the exact same underlying Gradle build model](images/gradle-basics/1784369919766-322976684.png)

*Pick whichever DSL your team is already using, they are two syntaxes for the same underlying build engine, not competing tools.*

> **This course uses Groovy going forward**
>
> Groovy remains the more common default in real projects and documentation, so the examples in this module use it. Everything shown translates directly into Kotlin DSL syntax when a project prefers it.

---

## 3. A Real build.gradle Example

Here is the same order-service project from Maven Basics, configured with Gradle instead. The shape of the information is almost identical: a plugin that teaches Gradle how to build Java, the project's own version, where to find dependencies, and what those dependencies actually are.

```groovy
plugins {
    id 'java'
}

group = 'com.algorithmxlr8'
version = '1.0.0'

repositories {
    mavenCentral()
}

dependencies {
    testImplementation 'org.junit.jupiter:junit-jupiter:5.10.2'
}

test {
    useJUnitPlatform()
}
```

The **java** plugin is what makes Gradle understand this is a Java project at all, similar in spirit to Maven's packaging element. **repositories** tells Gradle where to look for dependencies, mavenCentral here refers to the same public repository Dependency Management covers in depth. **dependencies** lists what this project needs, and **testImplementation** is Gradle's equivalent of Maven's test scope, available only while compiling and running tests.

The same file, written in Kotlin DSL instead, reads like this.

```kotlin
plugins {
    java
}

group = "com.algorithmxlr8"
version = "1.0.0"

repositories {
    mavenCentral()
}

dependencies {
    testImplementation("org.junit.jupiter:junit-jupiter:5.10.2")
}

tasks.test {
    useJUnitPlatform()
}
```

---

## 4. Core Gradle Tasks

Gradle organizes all work into **tasks**, and every task can declare which other tasks it depends on. Running one task automatically runs whatever it depends on first, similar in effect to Maven's phases, but expressed as an actual dependency graph rather than a fixed, one-directional sequence.

![Running the build task runs test first, which runs compileTestJava first, which runs compileJava first, each task pulling in exactly what it depends on](images/gradle-basics/1784369922000-403785781.png)

*The graph shape lets Gradle run independent tasks in parallel where the dependencies allow it, something a strictly linear lifecycle cannot express as naturally.*

```bash
gradle build
gradle test
gradle clean build
```

| Command | What it does |
|---|---|
| gradle build | Compiles source and tests, runs the tests, and assembles the project into a distributable archive |
| gradle test | Compiles and runs tests only, without assembling a final archive |
| gradle clean build | Deletes previous output first, then runs build from nothing left over |

> **Most real projects use gradlew, not a bare gradle command**
>
> The Gradle Wrapper, invoked as ./gradlew on macOS and Linux or gradlew.bat on Windows, is a small script committed into the project itself. It downloads and runs the exact Gradle version the project expects, so every developer, and every CI server, builds with an identical Gradle version without installing it separately.

---

## 5. Why Gradle Is Often Faster: Incremental Builds

One of Gradle's most practical advantages is how seriously it tracks what has actually changed. Before re-running a task, Gradle compares its declared inputs, such as source files, against what they were the last time that task ran.

![When only one source file out of ten has changed, Gradle recompiles that file and whatever depends on it, and leaves the other nine untouched](images/gradle-basics/1784369924218-229590185.png)

*On a large codebase where a single class changes, this is the difference between a multi minute rebuild and one that finishes in a couple of seconds.*

If nothing a task depends on has changed since the previous run, Gradle skips running it entirely and simply reuses the earlier result. Maven, by contrast, recompiles more conservatively by default on each invocation.

---

## 6. The Build Cache

Gradle takes the same idea one step further with its **build cache**. Where incremental builds compare against your own previous local build, the build cache stores task outputs keyed by their inputs, so if two different builds, even on two different machines, produce a task with identical inputs, the second one can reuse the first one's output instead of redoing the work.

![When a task's inputs match a previous run exactly, Gradle reuses that previous output instead of re-running the task, whether that earlier run happened locally or on another machine sharing the same cache](images/gradle-basics/1784369926224-527008516.png)

*A shared build cache across a whole team, or across CI machines, is where this compounds into a genuinely large time saving.*

> **The build cache has to be enabled to share across machines**
>
> A local build cache works out of the box. Sharing a build cache across a team or a CI pipeline requires configuring a remote cache location everyone points to, it is not automatic just because Gradle is installed.

---

## 7. Maven vs Gradle: A Factual Comparison

Neither tool is objectively correct, and plenty of real, successful projects run on either one. What follows is a factual comparison of where they actually differ, not a recommendation of one over the other.

![Maven runs a fixed, ordered sequence of phases, while Gradle organizes the same kind of work as a graph of tasks, running only what a given command actually needs](images/gradle-basics/1784369927932-923080005.png)

*This structural difference is also why Gradle can express incremental builds and parallel task execution more naturally.*

| Aspect | Maven | Gradle |
|---|---|---|
| Configuration style | XML in pom.xml, declarative data, not executable code | Groovy or Kotlin script in build.gradle, real executable code |
| Build model | A fixed, ordered sequence of phases | A graph of tasks, each declaring its own dependencies |
| Ecosystem maturity | Older, extremely widely adopted, a very large and mature plugin ecosystem | Newer, dominant in Android development, a smaller but actively growing plugin ecosystem elsewhere |
| Performance | Simpler, more conservative default recompilation behavior | Incremental builds and an optional build cache are built in, often faster on repeated builds |
| Learning curve | A fixed structure with less to learn upfront | More flexible, which also means more ways to configure a build, including some genuine complexity |

---

## 8. Key Takeaways

- Gradle solves the same problem as Maven, automating javac, dependency resolution, testing, and packaging, using a code based build.gradle script instead of XML.
- Both **Groovy** (build.gradle) and **Kotlin** (build.gradle.kts) are valid Gradle build script languages, configuring the same underlying build model.
- Gradle organizes work as a graph of **tasks** with their own dependencies, rather than Maven's fixed, ordered sequence of phases.
- **gradle build** compiles, tests, and assembles a project; **gradle test** runs tests only; most real projects invoke these through the committed ./gradlew wrapper.
- Gradle is often faster because of **incremental builds**, only recompiling what actually changed, and an optional **build cache** that can reuse output across machines.
- Maven and Gradle differ in configuration style, build model, ecosystem maturity, and performance characteristics, neither one is a strictly better choice in every situation.
