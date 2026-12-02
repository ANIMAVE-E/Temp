# Memory Areas

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/memory-areas

JVM Architecture, earlier in this module, named all five official Runtime Data Areas and pointed out that JVM Memory Model, back in Module 18, had already given three of them, the Method Area, the Heap, and the Java Stack, a thorough joint treatment.  
This topic covers the two regions that were only named so far, the **PC Register** and the **Native Method Stack**, and then goes back into the Method Area and Metaspace with more technical depth than the earlier module attempted, down to what its constant pool entries actually are and how Metaspace itself is organized underneath.

---

## 1. The PC Register: One Instruction Address Per Thread

Every thread the JVM runs owns a private **PC Register**, a small piece of state holding the address, really an offset into the current method's bytecode array, of the instruction that thread is about to execute next.  
After each bytecode instruction runs, the JVM advances that thread's own PC Register to point at the next one. Because every thread has its own independent copy, the JVM can freely pause any thread and resume any other without the two ever interfering with each other's position.

![Thread 1 and Thread 2 each carry their own PC Register, pointing into whichever method that specific thread is currently executing](images/memory-areas/1784368948883-469497323.png)

*Nothing about one thread's PC Register says anything about where any other thread currently is.*

> **Undefined During Native Methods**
>
> The JVM specification deliberately leaves a thread's PC Register value unspecified while that thread is executing a native method. Bytecode offsets have no meaning once control has crossed into native code, which is exactly the boundary the Native Method Stack exists to handle instead.

---

## 2. Why the PC Register Matters for Threads

Modern operating systems constantly pause and resume threads to share a limited number of CPU cores across far more running threads than there are cores to run them on. A thread that gets paused mid method and resumed moments later has to continue from the exact instruction it left off at, not from the beginning of the method.

![A descheduled thread resumes and its own PC Register still points at the exact bytecode offset it paused at, so execution continues from precisely there](images/memory-areas/1784368950898-84600364.png)

*This is the entire reason the PC Register exists: correctness across pauses the program itself never asked for.*

This is what makes ordinary multithreaded Java code work at all under the hood. Two threads running the exact same method at the same time are not sharing one position in that method, each has its own PC Register tracking its own independent progress through the exact same bytecode.

---

## 3. The Native Method Stack: A Different Kind of Frame

JVM Memory Model already covered the ordinary **Java Stack** in detail, a private per thread stack of frames, each holding a local variable array and an operand stack, pushed for every bytecode method call. The **Native Method Stack** exists for the other kind of method call, one where there is no bytecode at all.

![Calling a native method pauses the caller's Java Stack frame and pushes a Native Method Stack frame instead, following native calling conventions until control returns](images/memory-areas/1784368952603-451335444.png)

*Two different kinds of frames for two structurally different kinds of method, on the same thread.*

```java
public class RequestTimer {
    public static long timeIt() {
        long start = System.currentTimeMillis(); // native call, uses a Native Method Stack frame
        doWork();
        return System.currentTimeMillis() - start;
    }

    private static void doWork() {
        // an ordinary Java method, uses a normal Java Stack frame instead
    }
}
```

A Native Method Stack frame does not follow the JVM's own frame layout at all, it follows whatever calling convention the native language, almost always C, uses on that operating system. The JVM specification does not even require a JVM to keep this as a separate managed region.

---

## 4. Java Stack vs Native Method Stack, Side by Side

Laid out next to each other, these two per thread stacks differ in almost every way that matters, including what happens when either one runs out of room.

| Aspect | Java Stack | Native Method Stack |
|---|---|---|
| Frame format | JVM defined: local variable array, operand stack, frame data | Follows the native language's own calling convention, not JVM defined |
| Created for | Every ordinary bytecode method call | Every native method call, crossing through the Native Method Interface |
| Overflow behavior | Throws a catchable StackOverflowError | Frequently not caught cleanly at all, can crash the process outright |
| In HotSpot specifically | A JVM managed, per thread region | Often just the operating system's own native thread stack, reused rather than separately allocated |

> **Why a Native Stack Overflow Feels Different**
>
> Because a Native Method Stack in HotSpot frequently reuses the operating system's own thread stack rather than a JVM managed region, a native call that recurses too deeply does not always give you a clean, catchable StackOverflowError the way ordinary Java recursion does. It can instead crash the whole JVM process with a native level fault.

---

## 5. The Runtime Constant Pool, One Level Deeper

JVM Memory Model described the runtime constant pool as holding compile time constants and symbolic references, without separating those two categories. They behave quite differently, and the difference matters for understanding what Linking's Resolve step, from How Java Works, actually does.

![A class's constant pool holds already resolved literal entries alongside symbolic references that only get resolved into real memory addresses the first time code actually uses them](images/memory-areas/1784368954627-198097984.png)

*Two categories of entry, one ready to use immediately, the other resolved lazily on demand.*

| Entry Category | Examples | Resolved |
|---|---|---|
| Literal values | Integer, Float, Long, Double, and String constants | Already resolved at compile time, used as is |
| Symbolic references | Referenced classes, fields, and methods, stored as names and descriptors | Resolved lazily, the first time code actually uses that specific reference |

> **Resolution Is Usually Lazy, Not Eager**
>
> How Java Works described Resolve as one step in Linking, but in practice HotSpot resolves most symbolic references lazily, the first time a piece of code actually reaches the instruction that uses them, rather than eagerly resolving every entry up front during Linking.

---

## 6. Metaspace Internals: Chunks, Owned Per Classloader

JVM Memory Model already explained that Metaspace replaced PermGen by growing dynamically out of native memory instead of a small fixed reservation. What it did not cover is how that native memory is actually organized: Metaspace obtains memory from the operating system in chunks, and hands those chunks out to classes grouped by the specific classloader that loaded them.

![Metaspace obtains chunks of native memory from the operating system and hands them out grouped by owning classloader, freeing an entire classloader's chunks together once it is unloaded](images/memory-areas/1784368956540-795611804.png)

*Class Loader's redeploy story depends on exactly this: an owning classloader's metadata is grouped so it can all be reclaimed as one unit.*

This per classloader grouping is precisely what makes the redeploy story from Class Loader work cleanly. When an entire classloader becomes unreachable, every chunk of Metaspace it owns can be reclaimed together, rather than the JVM needing to hunt down scattered class metadata one class at a time.

> **Compressed Class Space, a Related Detail**
>
> On a typical 64-bit JVM with compressed class pointers enabled, the default, a dedicated region called Compressed Class Space, sized by -XX:CompressedClassSpaceSize and defaulting to 1 gigabyte, holds compressed pointers to class metadata separately from the rest of Metaspace. It is a small, usually invisible detail until a very class heavy application actually exhausts it.

---

## 7. A Concrete Walkthrough: One Method, All Five Regions

A single ordinary method that happens to call one native method touches every Runtime Data Area this module has now covered, in one pass.

```java
public class RequestLogger {
    static int requestCount = 0; // static variable, lives in the Method Area

    static void handleRequest(int userId) {
        requestCount++;
        long timestamp = System.currentTimeMillis(); // native call
        LogEntry entry = new LogEntry(userId, timestamp); // heap object
        System.out.println(entry);
    }
}

class LogEntry {
    private final int userId;
    private final long timestamp;

    LogEntry(int userId, long timestamp) {
        this.userId = userId;
        this.timestamp = timestamp;
    }
}
```

![handleRequest's own Java Stack frame holds a PC Register pointing at the call to currentTimeMillis, which runs in its own Native Method Stack frame, while the new LogEntry lands on the Heap and requestCount lives in the Method Area](images/memory-areas/1784368958192-401143744.png)

*Five regions, one ordinary method call, every single one of them doing exactly the job this module assigned it.*

handleRequest gets a Java Stack frame the instant it is called. Its thread's PC Register tracks progress through that frame's bytecode until it reaches the call to System.currentTimeMillis, at which point a Native Method Stack frame takes over instead. The new LogEntry object lands on the Heap. requestCount, a static variable, lives in the Method Area, alongside handleRequest's own class metadata and constant pool entries.

---

## 8. Key Takeaways

- The PC Register is a small, per thread piece of state tracking the exact bytecode offset a thread is about to execute next, which is exactly what lets a paused thread resume correctly.
- A thread's PC Register value is officially unspecified while it is executing a native method, since bytecode offsets have no meaning once control has crossed into native code.
- The Native Method Stack holds frames for native method calls, following native calling conventions rather than the JVM's own frame layout, and in HotSpot it is frequently just the operating system's own native thread stack reused.
- The runtime constant pool holds two genuinely different kinds of entries: already resolved literal values, and symbolic references that typically resolve lazily on first real use rather than eagerly during Linking.
- Metaspace obtains native memory in chunks and groups those chunks by owning classloader, which is exactly what lets an entire classloader's metadata be reclaimed together once it becomes unreachable.
- Garbage Collectors and JIT Compiler, the next two topics in this module, go deep on the two remaining pieces of the Execution Engine that this topic's five memory regions feed into.
