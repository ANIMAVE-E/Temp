# Gradle

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-gradle

Vanya worked as a backend engineer at an edtech company in Hyderabad. The platform served live quizzes to about 80,000 students every evening, and the code lived in one Gradle repository with 12 Kotlin and Java modules: an API, a quiz engine, a payments client, a notifications worker and a few shared libraries. Every pull request ran the full pipeline on GitHub Actions, and every run took about 22 minutes.

The team had stopped trusting the numbers. A change to one line of the notifications worker still recompiled all 12 modules and ran all 2,400 tests. Developers stacked three or four changes into one pull request to avoid waiting, which made reviews worse and bugs harder to find. When the CTO asked why CI cost about ₹38,000 a month in extra runner minutes, Vanya volunteered to find out. The first thing Vanya noticed was a single line in the workflow: `./gradlew clean build`.

![Map of this topic. A black header node labelled Gradle points to six parts in a dashed box. Tasks and wrapper, gradlew build and test. Gradle in CI, caches that work. Build scripts, Kotlin DSL and the version catalog. Vanya's slow CI, 22 minutes down to 6. Incremental builds, skip unchanged tasks. Interview questions, what they really ask.](../images/ci-cd-gradle/1796033913091-380145980.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Gradle Actually Is

> 💡 **In one line**
> 
> Gradle is a build automation tool for the JVM world and beyond that describes builds as code in Kotlin or Groovy scripts, models the work as a graph of tasks, and skips any task whose inputs have not changed, which makes it fast on large projects.

Gradle is the default build tool for Android apps and is very common for Kotlin and Spring Boot services. Like Maven, it downloads dependencies from repositories such as Maven Central and follows the same `src/main/java` layout. Unlike Maven, it is not built around a fixed list of phases. It is built around **tasks** with declared inputs and outputs, and that is what lets it avoid repeating work.

For a DevOps engineer, Gradle knowledge pays off in two places: keeping CI fast, and reading a failing build log without panic. Both depend on understanding tasks, the wrapper and caching.

---

## 2. The Wrapper and Tasks

Almost every Gradle project ships the **Gradle Wrapper**: the scripts `gradlew` and `gradlew.bat`, plus `gradle/wrapper/gradle-wrapper.properties` and `gradle-wrapper.jar`. The properties file names the exact Gradle version, and the wrapper downloads it on first use. In CI you always call `./gradlew`, never a system wide `gradle`.

Work in Gradle is done by tasks. The `java` plugin adds tasks like `compileJava`, `test` and `jar`, and lifecycle tasks like `assemble`, `check` and `build` that simply depend on others.

| Command | What it does | When to use it |
|---|---|---|
| ./gradlew tasks | Lists the tasks the project offers | Exploring a new repository |
| ./gradlew build | assemble plus check: compile, test, package | Default CI pull request build |
| ./gradlew test | Compiles and runs tests only | Quick local feedback |
| ./gradlew :api:test | Runs tests of one module | Large multi module repos |
| ./gradlew build -x test | Builds but excludes the test task | Packaging code already tested |
| ./gradlew clean | Deletes build/ folders | Rarely; it throws away incremental state |

> **Note**
> 
> Maven's `target/` folder becomes `build/` in Gradle. Jars land in `build/libs` and test reports in `build/reports/tests`.

---

## 3. How a Gradle Build Runs

Every Gradle build goes through three phases, and knowing them explains most strange behaviour.

![The three phases of a Gradle build, top to bottom. You run ./gradlew build. Initialization reads settings.gradle.kts to pick which projects are in the build. Configuration, highlighted, runs the build scripts and builds the task graph. Execution, highlighted, runs only the tasks that are needed. The result in black is BUILD SUCCESSFUL with a jar in build/libs.](../images/ci-cd-gradle/1796033915155-190699331.png)

*Configuration builds the plan. Execution carries out only the parts of it that are needed.*

- **Initialization:** Gradle reads `settings.gradle.kts` to learn which modules exist, for example `include("api", "quiz-engine", "worker")`.
- **Configuration:** it runs every build script and works out the task graph. Slow code here, such as network calls in a build script, slows every single build.
- **Execution:** it runs the tasks you asked for and their dependencies, skipping anything that is up to date.

The **configuration cache** stores the result of the configuration phase so the next build with the same inputs can jump straight to execution. On large builds this alone saves many seconds per run.

---

## 4. Build Scripts and the Version Catalog

New projects use the Kotlin DSL, so the build script is `build.gradle.kts`. Here is the quiz engine's script, slightly simplified.

```kotlin
plugins {
    application
}

group = "com.learnkart"
version = "2.3.0"

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(21)
    }
}

repositories {
    mavenCentral()
}

dependencies {
    implementation(libs.jackson.databind)
    testImplementation(libs.junit.jupiter)
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

application {
    mainClass = "com.learnkart.quiz.App"
}

tasks.test {
    useJUnitPlatform()
}
```

*quiz-engine/build.gradle.kts. The toolchain block makes Gradle compile with JDK 21 no matter which JDK runs Gradle itself.*

- **plugins:** `application` brings in the `java` plugin and adds a `run` task and start scripts.
- **implementation:** a dependency used to compile and run this module but not leaked to modules that depend on it. The `java-library` plugin adds `api` for dependencies that should leak.
- **testImplementation and testRuntimeOnly:** dependencies only for tests, like Maven's test scope.
- **libs.jackson.databind:** a reference into the version catalog, so versions live in one place for all 12 modules.

```ini
[versions]
jackson = "2.18.2"
junit = "5.11.4"

[libraries]
jackson-databind = { module = "com.fasterxml.jackson.core:jackson-databind", version.ref = "jackson" }
junit-jupiter = { module = "org.junit.jupiter:junit-jupiter", version.ref = "junit" }
```

*gradle/libs.versions.toml. A dash in the alias becomes a dot in the script, so jackson-databind is used as libs.jackson.databind.*

---

## 5. Incremental Builds and the Build Cache

Before running a task, Gradle hashes its inputs: source files, the classpath, compiler settings. If the hash matches the previous run and the outputs are still on disk, the task is marked `UP-TO-DATE` and skipped. If not, Gradle checks the **build cache**, which stores task outputs by that hash. A hit is marked `FROM-CACHE` and the outputs are copied in.

![How Gradle decides whether to run a task, top to bottom. A task is about to run, for example compileJava. Gradle hashes its inputs: sources, classpath and settings. A yellow check asks whether this is the same as the last run with outputs still on disk. If yes, the task is UP-TO-DATE and skipped in milliseconds. If no, a second yellow check asks whether the key is in the build cache, local or remote. If yes, the task is FROM-CACHE and outputs are copied in. If no, the task runs, shown in black, and its outputs are stored in the cache.](../images/ci-cd-gradle/1796033916088-215500044.png)

*Only tasks whose inputs really changed do any work.*

Now the problem in Vanya's workflow is obvious. `clean` deletes every `build/` folder, so nothing can ever be up to date, and the CI runner had no build cache either. Every run was a cold build of all 12 modules.

```plaintext
org.gradle.caching=true
org.gradle.parallel=true
org.gradle.configuration-cache=true
org.gradle.jvmargs=-Xmx2g
```

*gradle.properties at the repository root. It turns on the build cache, builds independent modules in parallel, enables the configuration cache and gives the Gradle daemon 2 GB of heap.*

---

## 6. Reading the Output

These outputs come from the quiz engine module on an Ubuntu 24.04 runner with Temurin JDK 21 and plain console output. Your task counts and times will differ.

#### The first build

```bash
./gradlew :quiz-engine:build --console=plain
```

*`--console=plain` prints one line per task, which is what CI logs show anyway.*

```plaintext
> Task :quiz-engine:compileJava
> Task :quiz-engine:processResources
> Task :quiz-engine:classes
> Task :quiz-engine:jar
> Task :quiz-engine:startScripts
> Task :quiz-engine:distTar
> Task :quiz-engine:distZip
> Task :quiz-engine:assemble
> Task :quiz-engine:compileTestJava
> Task :quiz-engine:processTestResources NO-SOURCE
> Task :quiz-engine:testClasses
> Task :quiz-engine:test
> Task :quiz-engine:check
> Task :quiz-engine:build

BUILD SUCCESSFUL in 41s
8 actionable tasks: 8 executed
```

#### The same command again, nothing changed

```plaintext
BUILD SUCCESSFUL in 1s
8 actionable tasks: 8 up-to-date
```

The second line is the whole point of Gradle. Lifecycle tasks like `classes` and `build` do no work themselves, so only the eight real tasks are counted. On a fresh CI runner with a warm build cache you would see `8 from cache` instead.

#### Which version of a library did I get?

```bash
./gradlew :quiz-engine:dependencies --configuration runtimeClasspath
```

```plaintext
runtimeClasspath - Runtime classpath of source set 'main'.
\--- com.fasterxml.jackson.core:jackson-databind:2.18.2
     +--- com.fasterxml.jackson.core:jackson-annotations:2.18.2
     \--- com.fasterxml.jackson.core:jackson-core:2.18.2
```

When your module and one of its libraries ask for different versions of the same dependency, the tree shows an arrow such as `2.17.0 -> 2.18.2`. By default Gradle picks the **highest** requested version, while Maven picks the one nearest to your project. `./gradlew dependencyInsight --dependency jackson-core` explains why a version was chosen.

---

## 7. Gradle Inside a CI Pipeline

The official `gradle/actions/setup-gradle` action caches the Gradle user home, which holds downloaded dependencies, the wrapper distribution and local build cache entries. By default it writes the cache only from the default branch and reads it everywhere else, so pull requests cannot pollute it.

```yaml
name: build
on:
  pull_request:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
      - uses: gradle/actions/setup-gradle@v4
      - name: Build and test
        run: ./gradlew build --console=plain
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: test-reports
          path: "**/build/reports/tests/"
```

*.github/workflows/build.yml. No clean, a cached Gradle home, and test reports uploaded only when the build fails.*

> 💡 **Why not clean in CI?**
> 
> A CI runner already starts with an empty workspace, so `clean` adds nothing for correctness. With a restored cache, it only destroys the work Gradle could have reused. Teams that have stale output problems usually have a badly declared task, and the fix is to declare its inputs and outputs, not to clean every time.

Large teams also run a **remote build cache** node so that a module compiled on one runner is reused on every other runner and laptop. Pull requests usually only read from it, while the main branch build writes to it.

---

## 8. Vanya's Pipeline, Fixed Properly

1. **Measure first:** ran one build with `--scan` to see where the time went. Over 9 minutes was compiling modules that had not changed.
2. **Drop clean:** changed `./gradlew clean build` to `./gradlew build`.
3. **Cache properly:** replaced a hand written cache step with `gradle/actions/setup-gradle`.
4. **Turn on the caches:** added `org.gradle.caching=true` and the configuration cache in gradle.properties.
5. **Use the cores:** enabled `org.gradle.parallel=true` so independent modules built side by side.
6. **Fix one bad task:** a code generation task had no declared outputs, so it ran every time. Declaring them let it go UP-TO-DATE.

A typical pull request that touched one module dropped from 22 minutes to about 6, because 10 of the 12 modules now came from the cache. The extra runner bill fell by about two thirds, and developers went back to small, focused pull requests.

---

## 9. Gradle Compared With Maven

|  | Maven | Gradle |
|---|---|---|
| Build file | pom.xml (XML) | build.gradle.kts or build.gradle (code) |
| Model | Fixed lifecycle phases | Graph of tasks with inputs and outputs |
| Skipping unchanged work | Limited, mostly recompiles | UP-TO-DATE checks and build cache |
| Version conflicts | Nearest definition wins | Highest version wins by default |
| Output folder | target/ | build/ |
| Typical home | Enterprise Java services | Android, Kotlin, large multi module repos |

---

## 10. Myths and Mistakes

**✅ Pros**

- Reality: a Kotlin DSL script for a normal service is short and readable.
- Reality: Gradle is fast because it skips work, which only happens with caches kept.
- Reality: the wrapper means nobody needs Gradle installed at all.
- Reality: Gradle uses the same Maven repositories and jars as Maven.

**❌ Cons**

- Myth: Gradle scripts are always complex programs nobody understands.
- Myth: Gradle is fast by magic, even after clean on a fresh runner.
- Myth: every developer and CI runner must install the same Gradle by hand.
- Myth: moving to Gradle means leaving the Maven ecosystem behind.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running clean build in CI | Every task reruns from scratch | Run ./gradlew build with caching on |
| Calling system gradle | Laptop and CI run different versions | Always use ./gradlew |
| Versions copied into every module | Modules drift to different versions | Keep versions in libs.versions.toml |
| Network calls in build scripts | Configuration phase slows every build | Move work into tasks with declared inputs |
| Using api everywhere | Every change recompiles many modules | Prefer implementation unless the type is exposed |
| Committing secrets to gradle.properties | Tokens end up in Git history | Pass them as environment variables from CI secrets |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use the Gradle Wrapper? | Pins the Gradle version, no install needed, same on laptop and CI |
| What are the build phases? | Initialization, configuration, execution, and what runs in each |
| UP-TO-DATE vs FROM-CACHE? | Previous outputs still on disk vs outputs pulled from the build cache |
| implementation vs api? | api leaks to consumers and causes wider recompiles |
| How do you speed up Gradle in CI? | No clean, setup-gradle caching, build cache, parallel, configuration cache |
| Gradle vs Maven conflicts? | Gradle takes the highest version, Maven the nearest |

#### A weak answer and a strong one

> Gradle is like Maven but faster. We run gradle clean build in Jenkins.

> Gradle models a build as tasks with inputs and outputs. If inputs have not changed, the task is UP-TO-DATE, and with the build cache it can reuse outputs from another machine. In CI I use the wrapper, gradle/actions/setup-gradle for caching, and I avoid clean. On my last project that took a 12 module build from 22 minutes to about 6.

The strong answer explains why Gradle is fast and shows the candidate has made it fast in a real pipeline.

---

## 12. Try This Today and Key Takeaways

About 30 minutes, free, with JDK 17 or newer. You need Gradle installed once to create the project; after that the wrapper takes over.

- **Create:** `gradle init --type java-application --dsl kotlin` in an empty folder, accept the defaults.
- **Build twice:** run `./gradlew build --console=plain` twice and compare executed with up-to-date counts.
- **Change one file:** edit one class, build again and see which tasks run.
- **Break the speed:** run `./gradlew clean build` and note how long it takes now.
- **Push to CI:** add the workflow from section 7 to a free GitHub repository and compare the first and second runs.

#### Key Takeaways

- Gradle builds JVM projects from code based scripts and models work as a graph of tasks.
- Always use ./gradlew; the wrapper pins the Gradle version for everyone.
- Builds run in three phases: initialization, configuration and execution.
- UP-TO-DATE checks and the build cache skip unchanged work, so never run clean in CI by habit.
- In GitHub Actions, gradle/actions/setup-gradle handles caching for you.
- Next up is **npm**, which moves to the JavaScript world: package.json, lock files, npm ci and caching node packages in a pipeline.
