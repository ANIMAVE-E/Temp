# JVM Architecture

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jvm-architecture

JDK, JRE, JVM sketched the JVM's internals in three rough pieces: a class loader, some runtime data areas, and an execution engine. Class Loading Process and Class Loader, the first two topics of this module, then went deep on the first piece.  
This topic lays out the complete official picture the JVM specification actually describes, all four major subsystems, including one piece nothing so far has touched at all: the Native Method Interface. The next three topics in this module, Memory Areas, Garbage Collectors, and JIT Compiler, each zoom into one part of the picture this topic draws.

---

## 1. The Four Major Subsystems, One Picture

Every conforming JVM implementation, whatever vendor built it, is organized around the same four major subsystems, connected in the same order every single time a program runs.

![Class Loader Subsystem feeds the Runtime Data Areas, the Execution Engine operates on those areas, and the Native Method Interface bridges out to native libraries](images/jvm-architecture/1784368783477-362188271.png)

*This is the complete shape the JVM specification describes, every implementation from every vendor follows this same outline.*

- **Class Loader Subsystem**: locates, loads, links, and initializes classes, exactly the algorithm Class Loading Process and Class Loader already covered in depth.
- **Runtime Data Areas**: the memory regions the JVM organizes itself into while a program runs, covered in full later in this topic.
- **Execution Engine**: the component that actually runs loaded bytecode, combining an interpreter, a JIT compiler, and the garbage collector.
- **Native Method Interface**: the bridge that lets Java code call into platform specific native libraries when pure bytecode is not enough.

---

## 2. Class Loader Subsystem: Already Covered in Depth

This module already spent two full topics on this first subsystem, so this section is deliberately brief. Class Loading Process covered the parent delegation algorithm and the difference between ClassNotFoundException and NoClassDefFoundError. Class Loader went one level deeper, the actual ClassLoader class, writing a custom one, and why Tomcat gives every deployed application its own loader instance.

| What This Subsystem Does | Where It Is Covered |
|---|---|
| Loading, Linking, Initialization stages | Introduced in How Java Works, revisited throughout this module |
| Parent delegation algorithm | Class Loading Process |
| Writing a custom ClassLoader, loadClass vs findClass | Class Loader |
| Per application isolation, Tomcat's loader hierarchy | Class Loader |

---

## 3. Runtime Data Areas, the Complete Five

JVM Memory Model, back in Module 18, already unified three of these into one coherent picture: the **Method Area**, the **Heap**, and the per-thread **Stack**. The official JVM specification actually names five runtime data areas in total, and the two this course has not named yet, the **PC Register** and the **Native Method Stack**, get their real technical treatment in Memory Areas, immediately after this topic.

![Method Area and Heap are shared once per JVM, while Java Stack, PC Register, and Native Method Stack each exist once per thread](images/jvm-architecture/1784368785631-52438485.png)

*Five regions total, but only two genuinely shared ones, the other three are created fresh for every thread the JVM starts.*

| Region | Scope | Covered In Depth |
|---|---|---|
| Method Area | One per JVM | JVM Memory Model, Module 18 |
| Heap | One per JVM | JVM Memory Model, Module 18 |
| Java Stack | One per thread | How Java Works, JVM Memory Model |
| PC Register | One per thread | Memory Areas, next in this module |
| Native Method Stack | One per thread | Memory Areas, next in this module |

> **Why Three of These Are Per Thread**
>
> A Java Stack, a PC Register, and a Native Method Stack all track something specific to one thread's own execution: its call frames, its current instruction, and its own native call state. Sharing any of these across threads would make concurrent execution impossible to reason about, which is exactly why the JVM gives each thread its own private copy of all three.

---

## 4. Execution Engine: Interpreter, JIT Compiler, and Garbage Collector

How Java Works already introduced the interpreter and the JIT compiler together, as tiered compilation: bytecode starts out interpreted, and methods called often enough get promoted to compiled native code. Garbage Collection, in Module 18, covered the reachability rule the collector uses to decide what memory to reclaim.  
The JVM specification groups all three of these, interpreter, JIT compiler, and garbage collector, into one subsystem: the **Execution Engine**. JIT Compiler and Garbage Collectors, later in this module, each dedicate a full topic to one of the two pieces this course has only touched briefly so far.

![Verified bytecode flows through either the Interpreter or the JIT Compiler on its way to native machine instructions, while the Garbage Collector operates on the heap alongside them](images/jvm-architecture/1784368787288-243997507.png)

*Three components, one subsystem, all working on the same loaded, verified bytecode.*

| Component | Job | Covered In Depth |
|---|---|---|
| Interpreter | Executes bytecode one instruction at a time, no upfront compilation cost | How Java Works |
| JIT Compiler | Compiles frequently executed methods into optimized native machine code | JIT Compiler, later in this module |
| Garbage Collector | Reclaims heap memory occupied by objects no longer reachable | Garbage Collection, Module 18, and Garbage Collectors, later in this module |

---

## 5. Native Method Interface: Bridging Java and Native Code

Not everything the JVM needs to do can be expressed in portable bytecode. Reading the system clock, talking to the operating system's file handles, or reusing an existing library written in C are all things Java reaches for native code to do, through the **Java Native Interface**, JNI for short.  
A method marked **native** has no bytecode body at all. Its implementation lives in a compiled native library, loaded at run time, and the JVM is responsible for crossing that boundary correctly in both directions.

![Java code declares a native method, JNI bridges to a loaded native library, and the result crosses back into the JVM](images/jvm-architecture/1784368789271-504140102.png)

*This exact bridge is how methods like System.currentTimeMillis actually reach the underlying operating system.*

```java
public class NativeMath {
    static {
        System.loadLibrary("nativemath"); // loads a platform specific binary, e.g. libnativemath.so
    }

    public native int add(int a, int b); // implemented in native C or C++, not in Java bytecode
}
```

This is not just a hypothetical mechanism. The JDK's own standard library leans on it constantly. Both of these familiar methods are declared native in the actual java.lang source, with no Java bytecode body of their own.

```java
public final class System {
    public static native long currentTimeMillis(); // reads the OS clock through native code
}

public class Object {
    public native int hashCode(); // implemented natively inside the JVM itself
}
```

> **Native Calls Are Not Free**
>
> Every crossing of the JNI boundary carries real overhead, the JVM has to suspend some of its own bookkeeping while native code runs. JNI is the right tool for talking to the operating system or reusing an existing native library, not something to reach for casually inside ordinary application logic.

---

## 6. Two Paths a Method Call Can Take

How Java Works walked through Billing.calculateTotal calling addTax as an ordinary example of stack frames being pushed and popped. Every regular method call in that example takes one path through this architecture. A native method call, like System.currentTimeMillis, takes a genuinely different one.

![A regular method call uses a Java Stack frame and runs through the Interpreter or JIT compiled code, while a native method call uses a Native Method Stack frame and crosses the JNI boundary instead](images/jvm-architecture/1784368791251-54375493.png)

*Same JVM, same calling thread, two structurally different paths depending on whether the method being called has a bytecode body at all.*

addTax has real bytecode, so it gets a Java Stack frame and runs through the Execution Engine exactly as How Java Works described. currentTimeMillis has no bytecode body at all, so it gets a Native Method Stack frame instead and hands control to native code through the Native Method Interface.

---

## 7. The Complete Architecture, End to End

Put every piece from this topic together, and the four subsystems this course started with resolve into one coherent, complete architecture, exactly the one the JVM specification describes.

![Class Loader Subsystem feeds both the shared Method Area and Heap and the per thread Java Stack, PC Register, and Native Method Stack, all of which the Execution Engine operates on, with the Native Method Interface as its final bridge outward](images/jvm-architecture/1784368793233-242147767.png)

*Every topic in this module so far, and every topic still to come in it, fits somewhere in this exact picture.*

| Subsystem | One Line Summary |
|---|---|
| Class Loader Subsystem | Finds, loads, links, and initializes classes through parent delegation |
| Runtime Data Areas | Five memory regions, two shared per JVM, three private per thread |
| Execution Engine | Runs bytecode through an interpreter and a JIT compiler, backed by the garbage collector |
| Native Method Interface | Bridges Java code to native libraries whenever bytecode alone is not enough |

---

## 8. Key Takeaways

- Every JVM implementation is organized around four major subsystems: the Class Loader Subsystem, the Runtime Data Areas, the Execution Engine, and the Native Method Interface.
- The Class Loader Subsystem was already covered in full by Class Loading Process and Class Loader, both earlier in this module.
- There are five Runtime Data Areas in total: Method Area and Heap, shared once per JVM, plus Java Stack, PC Register, and Native Method Stack, created fresh per thread; the last two get their real technical treatment in Memory Areas, next.
- The Execution Engine bundles the Interpreter, the JIT Compiler, and the Garbage Collector into one subsystem; JIT Compiler and Garbage Collectors, later in this module, each go deep on one of those pieces.
- The Native Method Interface, JNI, is how methods with no bytecode body, like System.currentTimeMillis and Object.hashCode, actually reach native code, and it carries real crossing overhead.
- A regular method call and a native method call take structurally different paths through this same architecture, one through a Java Stack frame and compiled or interpreted bytecode, the other through a Native Method Stack frame and the JNI boundary.
