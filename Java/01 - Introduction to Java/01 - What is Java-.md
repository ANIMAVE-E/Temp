# What is Java?

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/what-is-java

**Java** is a general purpose, object oriented programming language, first released by Sun Microsystems in 1995 and now owned and maintained by Oracle.  
It was designed around one central promise: write your code once, and run it anywhere, on any device, without rewriting it for every operating system.

That promise is why Java has stayed one of the most widely used languages in the industry for three decades. It runs on billions of devices today, from Android phones to enterprise banking servers to the control systems inside smart cards, and it is still one of the top languages asked about in software engineering interviews.

---

## 1. A Short History of Java

Java did not start out as a language for web servers and Android apps. It began in 1991 as an internal Sun Microsystems project called **"Oak"**, named after an oak tree outside the lead engineer James Gosling's office.  
The original goal was much narrower than what Java became: Sun wanted a language for embedded consumer electronics, things like set-top boxes and interactive television, where the underlying hardware could vary wildly from device to device.

That embedded-device requirement is what forced the "run anywhere" design from day one. Oak was renamed **Java** in 1995 and released publicly, and it quickly found a much bigger home than television boxes: the early World Wide Web, where the same "write once, run anywhere" idea meant an applet could run inside any user's browser regardless of their operating system.

![Timeline of major Java releases from Oak in 1991 to Java 21 LTS](images/what-is-java/1784200039676-313639133.png)

*Java has had a major release roughly every year since 1996, with periodic Long-Term-Support (LTS) versions like 8, 11, 17 and 21 that most companies standardize on.*

> **Why the version numbers look odd**
>
> Java jumped from version 1.5 to just "5", and it now ships a new numbered release every six months (Java 17, 18, 19...), with only a few of those marked as LTS. In interviews and job listings, when someone says "we use Java 17" they almost always mean an LTS release.

---

## 2. What "Write Once, Run Anywhere" Actually Means

This is the single idea that defines Java, so it is worth understanding precisely rather than just memorizing the slogan.  
When you compile a C program on Windows, the compiler produces machine code that only that specific processor and operating system can execute. To run the same program on Linux, you need to recompile it from source on a Linux machine.

Java compiles to something different: an intermediate format called **bytecode**, stored in **.class** files. Bytecode is not native machine code for any real processor, it is instructions for a hypothetical machine called the Java Virtual Machine (JVM). Every operating system that has a JVM built for it can run that exact same bytecode file, unmodified.

![One Java source file compiling to one bytecode file that runs unmodified on Windows, macOS and Linux](images/what-is-java/1784200042151-213324405.png)

*The same HelloWorld.class file runs on any operating system that has a matching JVM installed.*

So the portability is not magic, it is a deliberate two-step design: **you** compile once to bytecode, and a **JVM** written specifically for each operating system translates that bytecode into whatever that machine actually understands. The next topic, JDK/JRE/JVM, breaks down exactly which tool does which part of that job.

---

## 3. Compiled, Interpreted, or Both?

Programming languages are often grouped into "compiled" languages like C and C++, and "interpreted" languages like Python and JavaScript. Java does not fit cleanly into either box, and that is intentional.

- **Compiled languages** (C, C++, Go) translate source code directly into machine code for one specific CPU and OS ahead of time. Fast to run, but not portable.
- **Interpreted languages** (Python, Ruby) read and execute source code line by line at run time. Portable, but generally slower.
- **Java is a hybrid.** The compiler translates source into portable bytecode, and then the JVM interprets that bytecode, while also compiling the "hot" parts (code that runs very often) into real machine code on the fly. This second step is called Just-In-Time, or JIT, compilation.

![Three execution models: fully compiled, fully interpreted, and Java's hybrid bytecode plus JVM approach](images/what-is-java/1784200050257-515029492.png)

*Java trades a small amount of startup overhead for full portability, then recovers most of the speed at run time through JIT compilation.*

---

## 4. Core Features That Made Java Popular

Sun's original design documents for Java listed a set of goals, and most of them are still the reasons companies choose Java today.

![Six core Java features branching from the language itself](images/what-is-java/1784200044477-656223268.png)

*Object oriented design, platform independence, a deliberately small and familiar syntax, strong safety guarantees, built-in multithreading, and solid runtime performance.*

| Feature | What it means in practice |
|---|---|
| Object Oriented | Everything you write lives inside a class. This forces a consistent structure across huge codebases maintained by large teams. |
| Platform Independent | Compile once, and the same .class file runs on Windows, macOS, Linux, and anywhere else a JVM exists. |
| Robust | No manual pointer arithmetic, mandatory array bounds checking, and a strict compiler catch a large class of bugs before the program ever runs. |
| Secure | The JVM runs bytecode inside a sandbox with a security manager, which is part of why Java was trusted to run untrusted applet code inside browsers in the 1990s. |
| Multithreaded | Support for running multiple threads of execution is built directly into the language and its core library, not bolted on afterward. |
| High Performance | The JIT compiler translates frequently executed bytecode into native machine code while the program is running, closing most of the gap with fully compiled languages. |

---

## 5. Automatic Memory Management

One of the biggest practical differences between Java and a language like C++ is who is responsible for cleaning up memory.  
In C++, when you allocate an object, you are also responsible for freeing it. Forget to free it and you get a **memory leak**. Free it twice, or use it after freeing it, and the program can crash or behave unpredictably.

Java removes that responsibility from the programmer entirely through a background process called the **Garbage Collector (GC)**. The GC periodically scans memory, finds objects that nothing in your program can reach anymore, and reclaims that memory automatically. You never call a "free" function in Java.

> **Trade-off, not a free lunch**
>
> Automatic garbage collection removes an entire category of bugs, but it costs some control: GC runs periodically and briefly pauses your program, which is why extremely latency-sensitive systems (like high-frequency trading) still spend real engineering effort tuning JVM garbage collection settings.

---

## 6. Java Has Three Editions

"Java" is really an umbrella term for a family of related platforms, each targeting a different kind of application.

![Java SE, Jakarta EE and Java ME branching from the Java platform, each aimed at a different class of application](images/what-is-java/1784200046332-654273893.png)

*Java SE is the foundation every other edition builds on; Jakarta EE adds enterprise web capabilities, Java ME targets small embedded devices.*

| Edition | Full name | Typical use |
|---|---|---|
| Java SE | Standard Edition | The core language, JVM, and standard library. This is what you install first and what this entire course is built on. |
| Jakarta EE | Enterprise Edition (formerly Java EE) | Adds servlets, REST APIs, and enterprise-grade tools for large web backends. Frameworks like Spring build on top of this world. |
| Java ME | Micro Edition | A stripped-down runtime for resource-constrained embedded devices and older feature phones. |

Almost everything a backend or Android developer touches day to day sits on top of **Java SE**, so that is the edition this course focuses on.

---

## 7. Where Java Is Actually Used Today

It is easy to think of Java as an "old" language, but it remains one of the most deployed languages in production software, for reasons that are worth understanding rather than taking on faith.

![Five real-world domains where Java is used in production today](images/what-is-java/1784200048273-625798062.png)

*From Android app internals to backend REST APIs, banking systems, big data infrastructure and trading platforms.*

- **Android development**: Android apps are built on the JVM ecosystem (Kotlin, the modern default, is fully interoperable with Java and compiles to the same bytecode format).
- **Backend web services**: frameworks like Spring Boot make Java one of the most common choices for REST APIs and microservices at large companies.
- **Enterprise and banking software**: strong typing, mature tooling, and decades of battle-tested libraries make Java a default choice for systems that must not fail, like core banking platforms and insurance systems.
- **Big data infrastructure**: Hadoop, Kafka, and large parts of Spark are themselves written in Java, and the tools built around them lean heavily on the JVM.
- **Trading and financial systems**: predictable performance, mature concurrency tools, and the JIT compiler make tuned Java a real option even in latency-sensitive finance code.

---

## 8. Key Takeaways

- Java compiles source code into portable **bytecode**, which any operating system's JVM can execute unmodified. That is the entire mechanism behind "write once, run anywhere".
- Java is a **hybrid** of compiled and interpreted execution: compiled to bytecode ahead of time, then interpreted and JIT-compiled by the JVM at run time.
- Automatic **garbage collection** removes manual memory management from the programmer, at the cost of some run-time control.
- **Java SE** is the foundation edition this entire course is built on; Jakarta EE and Java ME extend it toward enterprise web and embedded use cases respectively.
- Java still powers a huge share of production software today: Android internals, enterprise backends, banking systems, and big data infrastructure.

The next topic breaks down the three acronyms every Java developer hears on day one, JDK, JRE, and JVM, and explains exactly what each one is responsible for.
