# JDK, JRE, JVM

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/jdk-jre-jvm

Almost every Java beginner hits the same wall in the first ten minutes: three acronyms, **JDK**, **JRE**, and **JVM**, that all sound related and are all required to get "Hello World" running.  
They are not three competing options. They are three nested layers, each one built on top of the last, and each one responsible for a different job.

---

## 1. The One-Sentence Version

The **JVM** is the engine that actually runs your compiled code. The **JRE** is the JVM plus the standard library your code depends on. The **JDK** is the JRE plus the developer tools (like the compiler) you need to actually write and build that code in the first place.

![JDK contains the JRE, and the JRE contains the JVM, like three nested boxes](images/jdk-jre-jvm/1784200145120-641405870.png)

*Each layer is a strict superset of the one inside it: JDK is a superset of JRE, JRE is a superset of the JVM.*

---

## 2. JDK: The Developer's Toolbox

**JDK** stands for **Java Development Kit**. This is what you install when you intend to write Java code, not just run someone else's compiled program.  
It bundles everything a developer needs: the full JRE underneath it, plus a set of command-line tools for turning your source files into something runnable.

![javac compiles Code.java into Code.class, then the java launcher runs it, with javadoc and jar as supporting tools](images/jdk-jre-jvm/1784200153359-861470161.png)

*javac (compiler) and java (launcher) are the two commands you will type constantly as a beginner.*

| Tool | What it does |
|---|---|
| javac | Compiles .java source files into .class bytecode files. |
| java | Launches the JVM and runs a compiled .class file (or a runnable .jar). |
| javadoc | Generates HTML API documentation directly from specially formatted comments in your source code. |
| jar | Packages many .class files (and resources) into a single distributable .jar archive. |
| jdb | A command-line debugger for stepping through running Java code. |

> **If you only remember one thing from this section**
>
> To write and run Java code on your own machine, you always install the **JDK**, never just the JRE. The JDK includes the JRE, so you are never missing anything by installing the bigger one.

---

## 3. JRE: What You Need to Run (Not Write) Java Programs

**JRE** stands for **Java Runtime Environment**. It is everything needed to **execute** an already-compiled Java program, but nothing needed to create one.  
Historically, if you only wanted to run Java applications on a machine, say, a company installing a Java-based accounting tool on office computers, you only needed the smaller JRE, not the full JDK.

![JRE contains the JVM, the standard class libraries, and supporting configuration files](images/jdk-jre-jvm/1784200147229-201646804.png)

*The JRE is the JVM plus the java.lang, java.util, java.io and other standard libraries your compiled code calls into at run time.*

The standard library matters more than it sounds. Your compiled bytecode constantly calls into classes like **String**, **ArrayList**, and **System**, and those classes live in the standard library the JRE ships with, not inside your own .class files.

> **A historical detail worth knowing**
>
> Oracle stopped shipping a standalone public JRE download after Java 11. Today almost everyone, developers and end users alike, installs a full JDK. The JRE still exists conceptually as "the part of the JDK you need to run code", it is just no longer offered as a separate smaller download for most use cases.

---

## 4. JVM: The Engine That Actually Executes Your Code

**JVM** stands for **Java Virtual Machine**. This is the innermost, most important layer, and it is the piece that makes "write once, run anywhere" possible.  
The JVM is not a physical machine, it is a specification: a description of an abstract computer that Oracle (and other vendors) implement in actual software for each real operating system.

When you run **java HelloWorld**, you are not running your program directly on your CPU. You are starting a JVM process, and that JVM process reads your **.class** bytecode file and executes it on your behalf, translating it into instructions your actual CPU understands.

![JVM architecture: class loader, runtime data areas (heap, stack, method area), and the execution engine with an interpreter and JIT compiler](images/jdk-jre-jvm/1784200148866-988455822.png)

*A .class file is loaded, its data is organized into memory regions, and the execution engine turns bytecode into real machine instructions.*

- **Class Loader**: finds your .class files and loads them into memory, verifying the bytecode is well-formed before anything runs.
- **Runtime Data Areas**: memory regions the JVM manages for you, including the **Heap** (where objects live), the **Stack** (method calls and local variables), and the **Method Area** (class-level metadata).
- **Execution Engine**: the part that actually runs bytecode, using an **Interpreter** for a quick first pass and a **JIT Compiler** to convert frequently used bytecode into fast native machine code.

---

## 5. How Class Loading Actually Works

The class loader is not one single component, it is a small hierarchy, and understanding it explains why you can never accidentally overwrite a core class like **java.lang.String** even if you name your own class the same thing.

![Three class loaders in a hierarchy: bootstrap loads core Java classes, platform loads JDK extensions, application loads your own code](images/jdk-jre-jvm/1784200151407-366028258.png)

*Requests to load a class travel up this hierarchy first, so core classes are always resolved before your own code gets a chance to.*

1. **Bootstrap ClassLoader**: written in native code, loads the core **java.lang.*** and **java.util.*** classes that ship inside the JDK itself.
2. **Platform ClassLoader**: loads JDK-provided extension classes that are not part of the absolute core.
3. **Application (System) ClassLoader**: loads the classes you actually wrote, from your project's compiled output or classpath.

---

## 6. Which One Do You Actually Install?

![A simple decision flow: whether writing or just running Java code, modern practice is to install the JDK](images/jdk-jre-jvm/1784200155365-231672016.png)

*Since the JDK already includes a complete JRE and JVM, installing the JDK is never the wrong choice, even if you only intend to run programs today.*

The practical answer today is simple: install the **JDK**. It fully contains the JRE and JVM underneath it, so there is no scenario where installing the JDK leaves you missing something a standalone JRE would have given you. The next topic in this course walks through that installation step by step, for Windows, macOS, and Linux.

---

## 7. Checking What You Have Installed

Once installed, you can confirm the JDK version from a terminal at any time. This is the very first command most Java developers run on a new machine.

```bash
java -version
javac -version
```

If both commands print a version number instead of a "command not found" error, your JDK is installed and correctly available on your system PATH.

---

## 8. Key Takeaways

- **JVM**: the engine that executes bytecode. **JRE**: the JVM plus the standard class libraries. **JDK**: the JRE plus developer tools like the compiler.
- Each layer is a strict superset of the one inside it, JDK contains JRE, JRE contains JVM.
- The JVM is a specification implemented differently per operating system, which is the actual mechanism behind Java's portability.
- Class loading follows a strict bootstrap to platform to application hierarchy, which is why your own classes can never silently override core Java classes.
- In modern Java development, you always install the full **JDK**, regardless of whether you plan to write code or just run existing Java applications.
