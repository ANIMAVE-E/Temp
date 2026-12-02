# How Java Works

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/how-java-works

The previous topic introduced JDK, JRE, and JVM as three nested layers. This topic zooms into what actually happens, step by step, from the moment you save a **.java** file to the moment your program prints something to the screen.  
Understanding this pipeline is what turns "Java just works" into something you can actually reason about when things go wrong.

---

## 1. The Full Pipeline, End to End

Running a Java program is really two separate phases: a **compile-time** phase that happens once, and a **run-time** phase that happens every time you execute the program.

![Source code compiles to bytecode once, then every run loads, verifies, and executes that bytecode](images/how-java-works/1784200235129-466231818.png)

*javac only runs once per code change. The java launcher, verifier, and execution engine run every single time you start the program.*

- **Compile time** (once, whenever your source changes): **javac** reads your **.java** file, checks it for syntax and type errors, and produces a **.class** bytecode file.
- **Run time** (every time you run the program): the **java** launcher starts a fresh JVM process, which loads your bytecode, verifies it, and executes it.

---

## 2. The Class Lifecycle Inside the JVM

When the JVM needs a class, it does not just "load and run it" in one step. It moves that class through a well-defined sequence of stages, and each stage catches a different category of problem.

![A class moves through Loading, Linking (Verify, Prepare, Resolve), Initialization, Use, and eventually Unloading](images/how-java-works/1784200237370-575870521.png)

*Linking itself is three sub-steps: verifying the bytecode is valid, preparing memory for static fields, and resolving symbolic references to real memory addresses.*

| Stage | What happens |
|---|---|
| Loading | The class loader locates the .class file (on disk, in a jar, or over a network) and reads its raw bytes into memory. |
| Linking - Verify | The bytecode verifier checks the class follows JVM rules and cannot corrupt memory or bypass security. |
| Linking - Prepare | Memory is allocated for the class's static fields, set to default values (0, null, false). |
| Linking - Resolve | Symbolic references (like a method name as text) are resolved to actual memory locations. |
| Initialization | Static initializer blocks and static field assignments actually run, in the order they appear in the source. |
| Use | Your program actually runs: objects are created, methods are called. |
| Unloading | Once nothing references the class anymore, it becomes eligible for garbage collection like any other unused object. |

---

## 3. What Happens When You Type "java HelloWorld"

It helps to see this as a literal sequence of events across the different actors involved, from your keyboard to text appearing on screen.

![Sequence of events from typing java HelloWorld in a terminal to the JVM printing output and exiting](images/how-java-works/1784200240566-947847258.png)

*Each run of "java HelloWorld" starts a brand new JVM process; nothing is kept running between separate invocations by default.*

```bash
java HelloWorld
```

That single command does five distinct things behind the scenes: it asks the operating system to start a new JVM process, that JVM locates and loads **HelloWorld.class**, the bytecode verifier checks it, the execution engine runs the **main** method, and finally the JVM process exits once **main** returns.

---

## 4. The Bytecode Verifier: Java's Built-In Bouncer

Because Java was originally designed to run untrusted code downloaded from the internet (applets, in the 1990s), the JVM never simply trusts a .class file just because it has the right file extension.  
Every single time a class is loaded, the **bytecode verifier** checks it against a strict set of rules before allowing it to run.

![Incoming bytecode is checked by the verifier; it either gets rejected with a VerifyError, or is allowed to run](images/how-java-works/1784200246991-339448468.png)

*This is a real security boundary, not just a formality, it is part of why Java was trusted to run inside web browsers for years.*

- No instruction can access memory outside the bounds of an array.
- No instruction can convert one object type into an unrelated type without a legal cast.
- The stack cannot underflow or overflow in a way that would corrupt memory.
- Access modifiers like **private** and **final** are actually enforced, not just suggestions.

---

## 5. Interpreting vs JIT Compiling: How Java Gets Fast

The execution engine does not treat every line of bytecode the same way. It starts cautious and gets progressively smarter about which code deserves extra optimization effort.

![A method starts out interpreted; once it is called frequently enough, the JIT compiler converts it into native machine code](images/how-java-works/1784200242832-537060369.png)

*This strategy is called tiered compilation: pay almost nothing for code that only runs once or twice, spend real optimization effort only on code that actually matters.*

This is why long-running Java programs (like a backend server) often get **faster** the longer they run: the JVM keeps identifying "hot" methods, ones called thousands of times, and replacing their interpreted execution with optimized native machine code.

> **Why your program feels slightly slow to start**
>
> A short-lived script pays the interpretation cost without ever benefiting from JIT compilation, which is part of why Java historically has a reputation for slower startup compared to some other languages, even though its steady-state performance is very competitive.

---

## 6. The Call Stack: How Method Calls Are Tracked

Every time your code calls a method, the JVM needs to remember where to return to, and where that method's local variables live. It does this using a **stack frame**, pushed onto a per-thread call stack.

![main() calls calculateTotal(), which calls addTax(); each call pushes a new stack frame, and each return pops one off](images/how-java-works/1784200244900-992393675.png)

*When addTax() finishes, its frame is discarded and execution resumes exactly where calculateTotal() left off.*

```java
public class Billing {
    public static void main(String[] args) {
        int total = calculateTotal(200);
        System.out.println("Total: " + total);
    }

    static int calculateTotal(int amount) {
        return addTax(amount);
    }

    static int addTax(int amount) {
        return amount + (amount * 18 / 100);
    }
}
```

This is also exactly what a stack trace shows you when an exception is thrown, the chain of frames that were active at the moment something went wrong, printed from the innermost call outward.

---

## 7. Key Takeaways

- Compilation (**javac**) happens once per code change; loading, verification, and execution happen fresh every single time you run the program.
- Every class moves through **Loading, Linking (verify, prepare, resolve), Initialization** before your code in it ever runs.
- The **bytecode verifier** is a real security boundary that rejects malformed or unsafe bytecode before it can execute.
- The JVM starts by **interpreting** bytecode and promotes frequently-called methods to **JIT-compiled** native code, trading a little startup time for strong steady-state performance.
- Every method call pushes a **stack frame** onto the call stack; this is exactly what a stack trace is showing you when your program crashes.
