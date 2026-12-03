# Maven

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-maven

Samar was a backend developer at a logistics startup in Pune that ran a Java order service for about 1,200 delivery partners. The team had moved to GitHub Actions six months earlier, and every pull request triggered a build. Each build took 14 minutes. Developers pushed a one line fix, went for chai, came back, and the pipeline was still downloading jars. On busy days the team burned through more than 3,000 runner minutes and the finance team started asking questions about the bill.

Then came a worse Friday. A build that passed on Samar's laptop failed in CI with a compile error in code nobody had touched. After two hours of digging, Samar found the cause: the project depended on a `1.3.0-SNAPSHOT` library from another team, that team had pushed a breaking change that morning, and CI had pulled the new snapshot while Samar's laptop still had last week's copy. The release slipped to Monday. Samar realised the team used Maven every day without really understanding it, and decided to fix that.

![Map of this topic. A black header node labelled Maven points to six parts in a dashed box. The pom.xml, coordinates and dependencies. Maven in CI, wrapper, cache and batch mode. The build lifecycle, validate to deploy. Samar's slow pipeline, 14 minutes down to 4. Dependency resolution, local repo, mirrors and Central. Interview questions, what they really ask.](../images/ci-cd-maven/1796033668928-578369302.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Maven Actually Is

> 💡 **In one line**
> 
> Maven is a build automation and dependency management tool for Java projects that reads one file, pom.xml, downloads the libraries it lists, and runs a fixed sequence of build phases to compile, test and package your code the same way on every machine.

Maven comes from the Apache Software Foundation and has been the default Java build tool in most enterprises for well over a decade. Its big idea is **convention over configuration**. Source code lives in `src/main/java`, tests live in `src/test/java`, and output goes to `target/`. Follow the layout and you write very little build logic. Spring Boot, Quarkus and most Java frameworks generate Maven projects by default.

For a DevOps engineer, Maven matters because it is the step in the pipeline that turns source code into an artifact. If that step is slow, flaky or not reproducible, everything after it suffers: Docker images, deployments and releases.

---

## 2. The pom.xml: Coordinates, Dependencies and Plugins

POM stands for Project Object Model. Every Maven project has a `pom.xml` at its root. Here is a trimmed version of Samar's order service.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <groupId>in.shipfast</groupId>
  <artifactId>order-service</artifactId>
  <version>1.4.0-SNAPSHOT</version>
  <packaging>jar</packaging>

  <properties>
    <maven.compiler.release>21</maven.compiler.release>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>

  <dependencies>
    <dependency>
      <groupId>com.fasterxml.jackson.core</groupId>
      <artifactId>jackson-databind</artifactId>
      <version>2.18.2</version>
    </dependency>
    <dependency>
      <groupId>org.junit.jupiter</groupId>
      <artifactId>junit-jupiter</artifactId>
      <version>5.11.4</version>
      <scope>test</scope>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-surefire-plugin</artifactId>
        <version>3.5.2</version>
      </plugin>
    </plugins>
  </build>
</project>
```

*A minimal but real pom.xml. Every artifact in the Maven world is identified by groupId, artifactId and version.*

- **Coordinates:** `groupId:artifactId:version`, often called GAV. `in.shipfast:order-service:1.4.0-SNAPSHOT` names this exact build.
- **SNAPSHOT:** a version that is still changing. Maven may fetch a newer copy of a snapshot at any time. A version without `-SNAPSHOT` is a release and must never change once published.
- **Dependencies:** libraries your code needs. Maven also pulls their dependencies, called *transitive* dependencies.
- **Scope:** `compile` (default, everywhere), `test` (only for tests), `provided` (the server supplies it at runtime), `runtime` (not needed to compile).
- **Plugins:** do the actual work. Compiling is the compiler plugin, tests are the Surefire plugin, the jar comes from the jar plugin.

---

## 3. The Build Lifecycle

Maven has three built in lifecycles: `clean`, `default` and `site`. The default lifecycle is the one you use all day. It is an ordered list of phases, and when you ask for one phase, Maven runs every phase before it.

![The Maven default lifecycle in order. First row: validate checks the pom is correct, compile turns src/main/java into classes, and test runs unit tests with Surefire, highlighted. Second row: package builds the jar or war, verify runs integration tests and checks, highlighted, and install copies the artifact to the local ~/.m2 repository. Finally deploy, in black, uploads the artifact to Nexus or Artifactory.](../images/ci-cd-maven/1796033692552-109658886.png)

*Asking for a later phase always runs every earlier phase first.*

So `mvn package` runs validate, compile, test and package. `mvn clean verify` first runs the clean lifecycle, which deletes `target/`, and then the default lifecycle up to verify.

| Command | What runs | When to use it |
|---|---|---|
| mvn compile | validate, compile | Quick check that code compiles |
| mvn test | up to test | Run unit tests locally |
| mvn package | up to package | Produce the jar in target/ |
| mvn verify | up to verify | The right default for CI pull request builds |
| mvn install | up to install | Share a module with other local projects |
| mvn deploy | the full lifecycle | Publish a release to a repository manager |

> **Note**
> 
> Many pipelines run `mvn install` out of habit. On a fresh CI runner nobody will read the local repository afterwards, so `verify` gives the same safety and skips a pointless copy.

---

## 4. How Maven Finds Your Dependencies

When the build needs `jackson-databind`, Maven first looks in the local repository at `~/.m2/repository`. If the jar is there, it is used straight away. If not, Maven asks the remote repositories, which is Maven Central by default, or your company mirror if `settings.xml` configures one.

![How Maven resolves one dependency, top to bottom. The pom.xml asks for jackson-databind 2.18.2. A yellow check asks whether it is in the local repo at ~/.m2/repository. If yes, Maven uses the cached jar with no network call. If no, it asks the mirror, a company Nexus or Maven Central, then saves the jar, pom and checksum to ~/.m2, and uses it. Finally, in black, Maven builds the classpath for compile and test.](../images/ci-cd-maven/1796033694625-886639406.png)

*A warm ~/.m2 means no downloads. A cold one on every CI run is why Samar's builds were slow.*

This is exactly why Samar's builds took 14 minutes. Every GitHub Actions runner starts empty, so every build downloaded about 600 MB of jars from scratch.

#### Pointing Maven at a company mirror

```xml
<settings>
  <mirrors>
    <mirror>
      <id>company-nexus</id>
      <mirrorOf>*</mirrorOf>
      <url>https://nexus.shipfast.in/repository/maven-public/</url>
    </mirror>
  </mirrors>
  <servers>
    <server>
      <id>company-nexus</id>
      <username>${env.NEXUS_USER}</username>
      <password>${env.NEXUS_TOKEN}</password>
    </server>
  </servers>
</settings>
```

*~/.m2/settings.xml. The server id matches the mirror id, and credentials come from environment variables, never from the repository.*

---

## 5. Everyday Commands and What They Show

These outputs come from Samar's project on an Ubuntu 24.04 GitHub Actions runner with Temurin JDK 21, with a few lines trimmed. Your plugin versions, counts and times will differ.

#### A clean CI build

```bash
./mvnw -B -ntp clean verify
```

*`-B` is batch mode with no interactive prompts. `-ntp` (no transfer progress) stops thousands of download lines flooding the log.*

```plaintext
[INFO] Scanning for projects...
[INFO] ----------------------< in.shipfast:order-service >----------------------
[INFO] Building order-service 1.4.0-SNAPSHOT
[INFO] --------------------------------[ jar ]---------------------------------
[INFO] --- clean:3.4.0:clean (default-clean) @ order-service ---
[INFO] --- compiler:3.13.0:compile (default-compile) @ order-service ---
[INFO] Compiling 84 source files with javac [debug release 21] to target/classes
[INFO] --- surefire:3.5.2:test (default-test) @ order-service ---
[INFO] Tests run: 212, Failures: 0, Errors: 0, Skipped: 0
[INFO] --- jar:3.4.1:jar (default-jar) @ order-service ---
[INFO] Building jar: /home/runner/work/order-service/order-service/target/order-service-1.4.0-SNAPSHOT.jar
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  52.418 s
```

#### Who pulled in that library?

```bash
./mvnw -B dependency:tree -Dincludes=com.fasterxml.jackson.core
```

*Prints the dependency tree, filtered to one group. This answers "why is this version on my classpath" in seconds.*

```plaintext
[INFO] in.shipfast:order-service:jar:1.4.0-SNAPSHOT
[INFO] \- com.fasterxml.jackson.core:jackson-databind:jar:2.18.2:compile
[INFO]    +- com.fasterxml.jackson.core:jackson-annotations:jar:2.18.2:compile
[INFO]    \- com.fasterxml.jackson.core:jackson-core:jar:2.18.2:compile
```

#### Flags you will use often

| Flag | What it does | Typical use |
|---|---|---|
| -B | Batch mode, no prompts, plain log output | Always in CI |
| -ntp | Hides download progress lines | Keeps CI logs readable |
| -U | Forces a check for updated snapshots | When a snapshot looks stale |
| -o | Offline, uses only ~/.m2 | Air gapped or flaky network |
| -pl api -am | Builds one module plus what it needs | Large multi module repos |
| -T 1C | One build thread per CPU core | Faster multi module builds |
| -DskipTests | Compiles tests but does not run them | Packaging a jar you already tested |
| -Dmaven.test.skip=true | Does not even compile tests | Rarely; hides broken test code |

---

## 6. Maven Inside a CI Pipeline

Three habits make Maven fast and predictable in CI. Use the **Maven Wrapper**, cache `~/.m2/repository`, and run in batch mode.

The wrapper is a small script, `mvnw`, plus `.mvn/wrapper/maven-wrapper.properties`, committed to the repository. It downloads the exact Maven version the project expects, so a laptop and a runner never disagree about the Maven version. You add it once with `mvn wrapper:wrapper`.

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
          cache: maven
      - name: Build and test
        run: ./mvnw -B -ntp clean verify
      - uses: actions/upload-artifact@v4
        with:
          name: order-service-jar
          path: target/*.jar
```

*.github/workflows/build.yml. The cache: maven option of setup-java caches ~/.m2/repository keyed on a hash of your pom.xml files.*

When the pom does not change, the next run restores the cache in a few seconds instead of downloading hundreds of megabytes. When someone bumps a dependency, the key changes and a fresh cache is saved.

> 💡 **What a release build adds**
> 
> A pull request build stops at `verify`. A release job also runs `./mvnw -B -ntp deploy` with credentials from CI secrets, so the tested jar lands in Nexus, Artifactory or GitHub Packages with a fixed release version. Release versions never end in SNAPSHOT, and the repository manager should refuse to overwrite them.

---

## 7. Samar's Pipeline, Fixed Properly

Over one week Samar rebuilt the pipeline step by step, measuring each change.

1. **Pin the tool:** added the Maven Wrapper so every laptop and runner used the same Maven 3.9 release.
2. **Cache dependencies:** turned on `cache: maven` in setup-java. Download time fell from about 7 minutes to under 20 seconds on a cache hit.
3. **Clean up the log:** added `-B -ntp`, so build logs shrank from 9,000 lines to about 300 and errors became easy to spot.
4. **Stop the snapshot surprise:** asked the other team to publish `1.3.0` as a release and changed the dependency to that fixed version.
5. **Use the right phase:** replaced `mvn install` with `verify` for pull requests and kept `deploy` only for tagged releases.
6. **Use the cores:** added `-T 1C` for the four module build, which saved another minute.

Builds dropped from 14 minutes to just over 4. Runner usage fell by roughly 70%, and the Friday style failure could not happen again because nothing in the release build pointed at a moving snapshot.

---

## 8. Common Myths

**✅ Pros**

- Reality: Maven is still the most common build tool in Java enterprise projects and job descriptions.
- Reality: a clean pom with sensible conventions is short and easy to review.
- Reality: most slow Maven builds are slow because of downloads, which caching fixes.
- Reality: Spring Boot, Quarkus and Micronaut all support Maven fully.

**❌ Cons**

- Myth: Maven is outdated and nobody uses it any more.
- Myth: every pom.xml is thousands of lines of unreadable XML.
- Myth: Maven is slow by nature, so you just have to wait.
- Myth: modern frameworks only work with Gradle.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Depending on SNAPSHOT versions in releases | Builds change without any code change | Release builds use fixed release versions only |
| No dependency cache in CI | Every build downloads hundreds of MB | Cache ~/.m2/repository keyed on pom.xml |
| Using system mvn instead of mvnw | Laptop and CI run different Maven versions | Commit the wrapper and always call ./mvnw |
| Passwords inside pom.xml | Secrets end up in Git history | Use settings.xml with env variables from CI secrets |
| Using -Dmaven.test.skip=true to go faster | Broken tests stay hidden for weeks | Fix slow tests; skip only when packaging tested code |
| Running install on every CI job | Wasted time copying into a throwaway ~/.m2 | Run verify for pull requests, deploy for releases |

---

## 10. Interview Questions on This Topic

Maven comes up in almost every DevOps interview for teams that ship Java services.

| Question | What a strong answer includes |
|---|---|
| What is the Maven lifecycle? | Phases in order, and that a phase runs all earlier phases |
| package vs install vs deploy? | target/ jar, local ~/.m2 copy, upload to a remote repository |
| What is a SNAPSHOT? | A changing version; releases are immutable; never ship snapshots |
| How do you speed up Maven in CI? | Cache ~/.m2, -B -ntp, -T, -pl -am, a nearby mirror |
| How do you debug a version conflict? | mvn dependency:tree, nearest definition wins, dependencyManagement to pin |
| Where do repository credentials live? | settings.xml servers block with values from CI secrets |

#### A weak answer and a strong one

> Maven is a build tool for Java. You write pom.xml and run mvn clean install to build the project.

> Maven manages dependencies and runs a fixed lifecycle from validate to deploy, where each phase runs the earlier ones. In CI I call the wrapper with -B -ntp clean verify, cache ~/.m2 keyed on the pom, and only run deploy on tagged releases with credentials from settings.xml. On my last team that took our build from 14 minutes to about 4, and we removed snapshot dependencies from release builds after one broke a Friday release.

The strong answer shows the candidate understands phases, has run Maven in a real pipeline and can talk about a measured result.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing. You need a JDK 17 or newer and a free GitHub account.

- **Create a project:** `mvn archetype:generate -DgroupId=com.example -DartifactId=demo -DarchetypeArtifactId=maven-archetype-quickstart -DinteractiveMode=false`
- **Add the wrapper:** inside `demo`, run `mvn wrapper:wrapper` and check that `mvnw` appears.
- **Build twice:** run `./mvnw clean verify`, note the time, then run it again and see how much faster it is with a warm ~/.m2.
- **Read the tree:** run `./mvnw dependency:tree` and find which dependencies are test scope.
- **Push to CI:** push the project to GitHub, add the workflow from section 6, and compare the first run with the second cached run.

---

## 12. Key Takeaways

- Maven builds Java projects from one pom.xml using GAV coordinates, dependencies and plugins.
- The default lifecycle runs validate, compile, test, package, verify, install and deploy in order.
- Dependencies come from ~/.m2 first, then your mirror or Maven Central, so caching ~/.m2 in CI saves minutes.
- Use ./mvnw -B -ntp clean verify for pull requests and deploy only for real releases.
- Snapshots change; release builds must depend only on fixed release versions.
- Next up is **Gradle**, which builds Java and Kotlin projects with a code based build script, incremental builds and a powerful build cache.
