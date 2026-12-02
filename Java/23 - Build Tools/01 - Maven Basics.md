# Maven Basics

*Java › Build Tools*

Source: https://algorithmxlr8.io/languages/java/module-23-build-tools/maven-basics

Compilation Process covered exactly what **javac** does to a single file, and Installing Java covered getting **javac** and **jar** onto your PATH in the first place.  
Neither topic answers a question that shows up the moment a project grows past a handful of files: who runs javac for every file in the right order, resolves the libraries the project depends on, runs the tests, and produces a distributable jar, every single time, the same way. That is the job of a **build tool**, and Maven is the oldest and still most widely used one in the Java ecosystem.

---

## 1. The Problem: Why Not Just javac and jar?

A single-file learning exercise compiles fine with one **javac** call. A real application rarely stays that small for long: it grows into dozens or hundreds of source files spread across packages, some of which depend on external libraries that were never written in-house at all.  
Compiling that by hand means listing every source file (or relying on a wildcard), getting the classpath right so javac can find every library jar, running any tests separately, and then invoking **jar** a final time to package everything into a single distributable file. Miss a step, or run them in the wrong order, and the build is simply wrong.

![Manually running javac and jar for a real multi file project stops scaling; a build tool runs the same steps consistently every time](images/maven-basics/1784369781825-995456692.png)

*This is the exact gap Maven, and every other Java build tool, exists to close.*

> **This is not about replacing javac and jar**
>
> Maven does not invent a new way to compile or package Java code. Under the hood it still calls the same javac compiler and produces the same kind of jar file. What it adds is a consistent, repeatable process for calling them correctly, every time, without you typing the commands by hand.

---

## 2. Convention Over Configuration

Maven's central design idea is **convention over configuration**: instead of requiring you to specify where your source code lives, where compiled output should go, or how tests are organized, Maven simply assumes a standard project shape. As long as your project follows that shape, almost no configuration is needed at all.  
This is a deliberate tradeoff. Older, more free-form build setups let every project organize itself however it liked, which meant every project also needed its own hand-written instructions for how to build it. Maven trades that flexibility for consistency: learn the standard shape once, and you already know how to build any Maven project you encounter afterward.

![Maven assumes a standard project shape by default, so configuration is only needed for what genuinely differs from that default](images/maven-basics/1784369783887-842923841.png)

*The payoff of this tradeoff is that every Maven project you open already makes sense.*

---

## 3. Project Coordinates: groupId, artifactId, version

Every Maven project identifies itself with three values, together called its **coordinates**. These are not cosmetic labels, they are how Maven, and every other Maven project that might depend on this one, refers to it unambiguously.

| Coordinate | Meaning | Example |
|---|---|---|
| groupId | A reverse-domain style identifier for the organization or team that owns the project | com.algorithmxlr8 |
| artifactId | The name of this specific project or module | order-service |
| version | The release version of this exact build | 1.0.0 |

> **The same three values are how you depend on other jars too**
>
> When Dependency Management covers declaring a dependency in more depth, the same groupId, artifactId, and version trio is exactly what identifies the jar you are pulling in. Coordinates are how every Maven artifact in existence, yours included, is referred to unambiguously.

---

## 4. The pom.xml File

Every piece of Maven configuration for a project lives in one file at its root, called the **Project Object Model**, or **pom.xml**. It is plain XML, and it is the single file Maven reads before doing anything at all.

![pom.xml holds three broad kinds of information: the project coordinates, its dependencies, and its build settings](images/maven-basics/1784369785594-710707499.png)

*Everything Maven needs to know about a project is declared here, nothing is inferred from outside this file.*

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.algorithmxlr8</groupId>
    <artifactId>order-service</artifactId>
    <version>1.0.0</version>
    <packaging>jar</packaging>

    <properties>
        <maven.compiler.release>21</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>5.10.2</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
```

Reading this file top to bottom: **modelVersion** is a fixed value every pom.xml declares. The three coordinate elements identify this project. **packaging** tells Maven what kind of artifact to produce, jar here, the most common value by far. **properties** configures project-wide settings, here pinning the Java release used to compile. **dependencies** lists the libraries this project needs, covered next.

---

## 5. Declaring Dependencies

The **dependencies** section is where a project lists every library it needs, each identified by the same groupId, artifactId, and version coordinates used to identify the project itself. Notice the example above declares exactly one dependency, a testing library, with **scope** set to test, meaning it is only available while compiling and running tests, never bundled into the final application jar.  
You never download this jar by hand or paste it into a folder yourself. You simply declare the coordinates, and Maven resolves the rest.

![Maven resolves a declared dependency by checking its local cache first, then downloading from a remote repository only if the jar isn't already there](images/maven-basics/1784369787822-914722983.png)

*The next topic, Dependency Management, covers this resolution process, transitive dependencies, and the local cache in full depth.*

> **This is what actually replaces manually downloading jars**
>
> Before build tools were standard practice, adding a library meant finding its jar file somewhere online and placing it on the classpath by hand, version conflicts and all. Declaring a dependency by coordinates and letting Maven fetch it is the direct fix for that entire manual process.

---

## 6. The Standard Directory Layout

Maven's convention over configuration philosophy extends directly to where files live on disk. Application source code goes in **src/main/java**, and test code goes in a separate, parallel tree at **src/test/java**. Maven never needs to be told this, it simply looks in these exact locations.

![Maven expects application source under src/main/java, test source under src/test/java, and writes compiled output into a target folder it manages itself](images/maven-basics/1784369789767-320752031.png)

*Project Structure, later in this module, covers this layout in full, including resources folders and multi-module projects.*

| Path | Purpose |
|---|---|
| pom.xml | Project configuration, at the project root |
| src/main/java | Your application source code |
| src/test/java | Your test source code, kept separate from application code |
| target | Compiled output, generated entirely by Maven, never edited by hand |

> **Never edit anything inside target by hand**
>
> The target directory is regenerated on every build. Anything you place there manually is deleted the next time Maven runs, and it is standard practice to exclude target from version control entirely.

---

## 7. Core Maven Commands

Maven organizes work into a sequence of **phases**, and running a phase always runs every earlier phase first. The three you will type constantly are **compile**, **test**, and **package**.

![Running a later Maven phase always runs every earlier phase first: validate, then compile, then test, then package](images/maven-basics/1784369791749-570209999.png)

*Typing mvn package alone still compiles and tests your code first, nothing is skipped.*

```bash
mvn compile
mvn test
mvn package
```

| Command | What it does |
|---|---|
| mvn compile | Compiles src/main/java into .class files under target, resolving dependencies from pom.xml first |
| mvn test | Compiles application and test code, then runs every test in src/test/java |
| mvn package | Runs compile and test, then bundles the result into a jar (or the packaging type set in pom.xml) under target |

> **mvn clean is worth knowing early**
>
> mvn clean deletes the target directory entirely before a build starts. A common real habit is running mvn clean package together, guaranteeing the build starts from nothing left over from a previous run.

---

## 8. Key Takeaways

- A **build tool** exists because manually running javac and jar stops scaling once a project has more than a handful of files, or depends on outside libraries.
- **Convention over configuration** means Maven assumes a standard project shape by default, and you only configure what genuinely differs from it.
- Every project is identified by three **coordinates**: groupId, artifactId, and version, declared in **pom.xml** along with its dependencies and build settings.
- Application code lives in **src/main/java**, test code in **src/test/java**, and Maven writes all compiled output into a **target** folder it fully manages.
- **mvn compile**, **mvn test**, and **mvn package** are the core commands, and each one also runs every phase that comes before it.
- Gradle Basics, next, covers a newer alternative that solves the same problem with a different configuration style and a different performance model.
