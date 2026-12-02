# Packaging JAR

*Java › Build Tools*

Source: https://algorithmxlr8.io/languages/java/module-23-build-tools/packaging-jar

Compilation Process covered exactly what javac produces, a .class file per class. Maven Basics and Gradle Basics both ended in the same place, a distributable jar landing in target or build. This topic closes Module 23 by covering that jar itself properly: what it actually is as a file, what makes one runnable, and the difference between building one by hand and letting a build tool do it automatically.

---

## 1. Recap: From Compiled Classes to a Distributable Artifact

JDK, JRE, JVM introduced **jar** as one of the JDK's core tools, alongside javac and java, described simply as packaging many .class files into a single distributable archive. Every topic in this module has been building toward actually using it well.

> **Nothing new is being compiled in this topic**
>
> Everything here assumes .class files already exist, produced by javac exactly as Compilation Process described. Packaging is a separate step that happens after compilation succeeds, never instead of it.

---

## 2. What a JAR File Actually Is: A Structured ZIP

A **.jar file** is, quite literally, a **.zip file** with a different extension and one required addition. Renaming any .jar file to .zip and opening it with an ordinary archive tool works exactly as you would expect, showing the same .class files, arranged in the same package folder structure they were compiled into.

![A jar file is a zip archive holding compiled class files in their package folders, plus one required extra folder named META-INF](images/packaging-jar/1784370496676-320065689.png)

*There is no special binary jar format underneath, it is genuinely the well known zip format, with one specific folder every valid jar carries.*

> **This is easy to verify yourself**
>
> Copy any .jar file, rename the copy to end in .zip, and open it with a normal archive tool. It opens instantly, showing the exact folder structure a jar always has.

---

## 3. Inside META-INF: The MANIFEST.MF File

Every jar contains a folder named **META-INF**, and inside it, a plain text file named **MANIFEST.MF**. This is metadata about the jar itself, not application code, read by the JVM and by tools before anything inside the jar actually runs.

```bash
Manifest-Version: 1.0
Main-Class: com.algorithmxlr8.orderservice.OrderService
```

![MANIFEST.MF holds a fixed version line, an optional Main-Class attribute naming the entry point class, and an optional Class-Path attribute pointing at additional jars](images/packaging-jar/1784370498483-370562411.png)

*Main-Class is the single most important attribute for a jar meant to be run directly, covered next.*

---

## 4. Making a JAR Runnable: Main-Class

A jar becomes runnable with **java -jar** specifically because of the **Main-Class** attribute in its manifest. When you run java -jar order-service.jar, the JVM opens the jar, reads MANIFEST.MF, finds Main-Class, and loads and runs that class's main method, exactly as if you had typed the fully qualified class name yourself.

![java -jar reads Main-Class out of META-INF/MANIFEST.MF to find which class to run, then loads and runs it exactly like running a plain compiled class](images/packaging-jar/1784370500121-198527484.png)

*Without a Main-Class entry, the JVM has a jar full of valid classes and genuinely no idea which one to start with.*

```bash
java -jar order-service.jar
no main manifest attribute, in order-service.jar
```

> **This exact error means one thing specifically**
>
> no main manifest attribute means the jar was built without a Main-Class entry in its manifest. The jar itself is otherwise perfectly valid, the JVM simply has nothing telling it which class's main method to run.

---

## 5. Building a JAR Manually with the jar Command

Continuing directly from javac, building a runnable jar by hand is a short, two-step process: compile, then package with an entry point.

![javac compiles source into class files, jar packages those class files and a manifest into one jar file, then java -jar runs the result](images/packaging-jar/1784370501972-173422009.png)

*This is the exact same javac and jar sequence Maven and Gradle both run internally, just typed by hand instead of triggered by one build command.*

```bash
javac -d out src/main/java/com/algorithmxlr8/orderservice/OrderService.java

jar cfe order-service.jar com.algorithmxlr8.orderservice.OrderService -C out .

java -jar order-service.jar
```

The **jar** command's flags read almost like a sentence: **c**reate an archive, name the output **f**ile, using the given **e**ntry point class, from the compiled classes in the given **-C** directory. The e flag specifically tells jar to generate the Main-Class attribute for you, without writing a manifest file by hand at all.

The same result can also be built with an explicit manifest file, useful once a manifest needs more than just Main-Class.

```bash
jar cfm order-service.jar manifest.txt -C out .
```

| Flag | Meaning |
|---|---|
| c | Create a new archive |
| f | Specifies the archive file name that follows |
| e | Specifies the entry point class, jar generates Main-Class for you |
| m | Includes a manifest file you wrote yourself, instead of generating one |
| v | Verbose output, listing every file as it is added |
| t | Lists the contents of an existing jar without extracting it |
| x | Extracts the contents of an existing jar |

---

## 6. Letting the Build Tool Do It: mvn package and gradle build

Maven Basics and Gradle Basics both already produce a jar as their normal output, mvn package under target, gradle build under build, with no manual jar command ever typed. Project Structure covered exactly where that output lands.

![mvn package and gradle build both compile source, run tests, and package the result into a jar automatically, the same steps the manual jar command performs by hand](images/packaging-jar/1784370503769-530580115.png)

*This is precisely why Maven Basics and Gradle Basics never needed to mention the jar command at all, the build tool runs it internally.*

> **The automatically produced jar has no Main-Class by default**
>
> Neither mvn package nor gradle build sets Main-Class automatically, since most jars are libraries meant to be depended on, not run directly. Making the produced jar runnable requires explicitly configuring it, shown below.

```xml
<build>
    <plugins>
        <plugin>
            <groupId>org.apache.maven.plugins</groupId>
            <artifactId>maven-jar-plugin</artifactId>
            <configuration>
                <archive>
                    <manifest>
                        <mainClass>com.algorithmxlr8.orderservice.OrderService</mainClass>
                    </manifest>
                </archive>
            </configuration>
        </plugin>
    </plugins>
</build>
```

```groovy
jar {
    manifest {
        attributes 'Main-Class': 'com.algorithmxlr8.orderservice.OrderService'
    }
}
```

---

## 7. Fat and Uber JARs: Bundling Dependencies

A jar built by mvn package, gradle build, or the manual jar command above contains only your own compiled classes, never the classes of any dependency your project declared. Running that jar with java -jar still needs every dependency jar available separately on the classpath, or it fails with a missing class error the moment it is actually used.

A **fat jar**, also called an **uber jar**, solves this by unpacking every dependency's own classes and merging them directly into your jar, producing one single, fully self contained file that runs with nothing else needed alongside it.

![A thin jar needs every dependency present separately on the classpath to run; a fat, or uber, jar bundles every dependency inside the same single file and needs nothing else](images/packaging-jar/1784370505790-536948339.png)

*A fat jar is far larger, sometimes tens of megabytes, but is genuinely all a machine needs to run the application with java -jar and nothing else installed.*

> **This is what the shade and shadow plugins exist for**
>
> Maven's shade plugin and Gradle's shadow plugin both do exactly this: merge every declared dependency's classes into one final jar during packaging. Neither is part of a default mvn package or gradle build, both are added deliberately, specifically for artifacts meant to run standalone.

---

## 8. Module Wrap-Up: Build Tools

This closes Module 23, Build Tools. Maven Basics opened with the exact problem manually running javac and jar for a real project creates, and introduced pom.xml, coordinates, and the standard directory layout. Gradle Basics covered a newer, code based alternative solving the same problem. Dependency Management went deep on where a dependency actually comes from, transitive dependencies, and real version conflicts. Project Structure covered the complete standard layout in full, including multi-module projects. This topic closed the loop, covering exactly what the jar file every one of those tools eventually produces actually is.

![pom.xml or build.gradle declares dependencies, resolved from Maven Central into the standard project structure, compiled and tested, then packaged into a runnable jar, by hand or automatically](images/packaging-jar/1784370507897-840955359.png)

*Every topic in this module is one stage of this same single pipeline, from a declared dependency to a jar you can actually run.*

---

## 9. Key Takeaways

- A **.jar file** is literally a zip archive holding compiled classes plus a required META-INF folder, not a separate binary format.
- **META-INF/MANIFEST.MF** is metadata about the jar itself, and its **Main-Class** attribute is what lets java -jar know which class to run.
- A jar built without Main-Class fails with the exact error no main manifest attribute when run with java -jar.
- The manual **jar** command builds a runnable jar in one step using its e flag, or from an explicit manifest file using its m flag.
- mvn package and gradle build both produce a jar automatically, but neither sets Main-Class by default, that requires explicit plugin configuration.
- A **fat, or uber, jar** bundles every dependency inside the same single file, built with Maven's shade plugin or Gradle's shadow plugin, unlike the thin jar a plain build produces by default.
- This wraps up Module 23, Build Tools: from a declared dependency, through the standard project structure, to a jar that actually runs.
