# JVM Memory Model

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/jvm-memory-model

Five topics in this module each looked at one piece of the JVM's memory picture in isolation. Stack Memory covered per-thread call frames, Heap Memory covered where objects actually live, Garbage Collection covered how the JVM decides an object is done for, Object Lifecycle traced one object through that whole story, and Memory Leaks covered what goes wrong when reachability outlives intent.  
This closing topic puts every one of those pieces into a single picture, and fills in the one piece none of them covered yet.

---

## 1. One Module, One Coherent Memory Picture

Every running JVM process organizes its memory into a small number of major regions, each with its own scope, its own contents, and its own rules for when data in it gets freed.

![One JVM process holding a private stack per thread, one shared heap, and one shared Method Area for class level data](images/jvm-memory-model/1784365307938-243665287.png)

*Everything this module has covered so far lives somewhere inside this exact picture.*

---

## 2. The Missing Piece: the Method Area and Metaspace

Alongside the stack and the heap, the JVM keeps a third major region, called the **Method Area**, holding data that belongs to a loaded class itself rather than to any single object or method call: the class's structural metadata, its compiled method bytecode, its runtime constant pool, and its static variables.  
Since Java 8, HotSpot implements the Method Area as **Metaspace**, native memory outside the regular heap, sized dynamically rather than fixed at a small default the way its predecessor was.

![The Method Area holds class metadata, compiled bytecode, static variables, and the runtime constant pool](images/jvm-memory-model/1784365309765-722618917.png)

*None of this belongs to any single object instance, it belongs to the class itself, shared by every instance of it.*

| Method Area Content | What It Is |
|---|---|
| Class metadata | The class's structure: its superclass, implemented interfaces, and modifiers |
| Method bytecode | The compiled instructions for every method the class defines |
| Static variables | Fields declared static, shared by every instance of the class rather than belonging to any one of them |
| Runtime constant pool | Compile time constants and symbolic references, covered in more depth next |

> **If You Have Ever Seen PermGen Space in an Error**
>
> Before Java 8, HotSpot implemented the Method Area as PermGen, a region with its own small, fixed maximum size that regularly ran out on applications loading a lot of classes, throwing java.lang.OutOfMemoryError: PermGen space. Metaspace replaced it specifically to fix that, growing using native memory instead of a small fixed reservation, though -XX:MaxMetaspaceSize can still cap it if needed.

```bash
java -XX:MaxMetaspaceSize=256m OrderService
```

---

## 3. The Runtime Constant Pool: Where Constants and Symbolic References Live

Every loaded class carries its own **runtime constant pool**, part of the Method Area, holding compile time constants like string and numeric literals, plus symbolic references, method and field names stored as text, that get resolved to real memory addresses during the linking stage How Java Works described.  
String literals specifically get **interned** here: two identical literal strings anywhere in the program end up sharing the exact same entry rather than existing as separate objects.

```java
String a = "OrderService";
String b = "OrderService";
System.out.println(a == b); // true, both literals reference the same interned constant pool entry
```

![Two identical OrderService string literals both end up referencing the same single entry stored once in the runtime constant pool](images/jvm-memory-model/1784365311406-744599726.png)

*This sharing is exactly why two separately written literal strings can compare equal with ==, no matter how far apart in the code they appear.*

> **== Compares References, Interning Makes That Easy to Forget**
>
> Because identical String literals share one interned entry, comparing two literals with == can appear to work correctly by coincidence. The moment either String comes from anywhere other than a literal, new String(...), user input, or file contents, that same == comparison silently breaks, equals() is the comparison that actually checks the characters rather than relying on interning.

---

## 4. Where One Line of Code Actually Puts Its Data

A short, concrete example makes all three regions visible in one place.

```java
public class Config {
    static final String APP_NAME = "OrderService"; // string literal, interned in the runtime constant pool
    static int requestCount = 0;                    // static variable, lives in the Method Area / Metaspace

    static void handleRequest(int userId) {          // userId is a local variable, lives in this call's stack frame
        requestCount++;
        Order order = new Order(userId); // the Order object itself lives on the heap
        System.out.println(APP_NAME + " handled request for user " + userId);
    }
}

class Order {
    private final int userId;

    Order(int userId) {
        this.userId = userId;
    }
}
```

![Calling handleRequest touches all three memory regions at once: a local variable on the stack, a new object on the heap, and a static variable and a literal in the Method Area](images/jvm-memory-model/1784365313079-58490042.png)

*Four pieces of data, four different lifetimes, all inside a single, ordinary method call.*

userId is a local variable, so it lives in handleRequest's stack frame for as long as that one call is running.  
The new Order it creates lives on the heap, exactly as Heap Memory described. requestCount is a static variable, so it lives in the Method Area, alongside Config's own class metadata, for as long as the Config class stays loaded. APP_NAME, a String literal, is interned in the runtime constant pool, shared by every part of the program that ever uses that exact same literal.

---

## 5. Stack vs Heap vs Method Area: One Table to Rule Them All

Laid out side by side, the three regions differ in almost every dimension that matters.

| Region | Scope | What It Holds | When It Is Freed |
|---|---|---|---|
| Stack | One per thread | Local variables, method parameters, stack frames | Automatically, the instant each method call returns |
| Heap | One shared per JVM process | Every object and its instance variables | By the garbage collector, once an object becomes unreachable |
| Method Area / Metaspace | One shared per JVM process | Class metadata, method bytecode, static variables, the runtime constant pool | Only when the owning class, and its classloader, becomes unreachable and is unloaded |

---

## 6. How Garbage Collection Touches Each Region

Garbage Collection's mark and sweep process, and the Young and Old Generation split Heap Memory covered, is squarely about the heap.  
The Method Area can technically be garbage collected too, but only in the rare event that an entire class, every object of that class, and the classloader that loaded it, all become unreachable at once, something that mostly happens when an application server unloads and reloads a deployed application, not during ordinary request handling. How Java Works' class lifecycle table already named this exact case: Unloading, a class becoming eligible for collection once nothing references it anymore.

![A garbage collection pass constantly checks heap objects but only rarely reaches into the Method Area, when a whole class and its classloader become unreachable](images/jvm-memory-model/1784365314651-355375638.png)

*The heap is where almost all of a collector's actual day-to-day work happens.*

| Region | How Often Garbage Collection Reclaims It |
|---|---|
| Heap | Constantly, minor GC on the Young Generation frequently, major or full GC on the Old Generation rarely |
| Method Area / Metaspace | Very rarely, only when an entire class and its classloader become unreachable together |

> **Ordinary Applications Rarely See This Happen**
>
> A typical Java application loads its classes once at startup and keeps them loaded for the entire run, so Method Area cleanup essentially never happens in practice. It becomes relevant mainly in long running servers that dynamically load and unload plugins or redeployed applications without restarting the whole JVM.

---

## 7. Putting It All Together: A Full Request Walkthrough

Tracing Config.handleRequest across many separate calls shows every piece from this module working together at once: a fresh stack frame for each call, a fresh Order object on the heap for each call, one shared static counter and one shared string literal in the Method Area used by every call, and eventually, garbage collection quietly reclaiming each Order once its request is truly finished.

![Repeated calls to handleRequest each push their own stack frame and allocate their own Order object, while sharing the same static counter and literal in the Method Area, and each Order is eventually collected once its request finishes](images/jvm-memory-model/1784365316214-64247163.png)

*This single picture is the whole of Module 18: stack, heap, Method Area, and garbage collection, all working on one ordinary method call.*

---

## 8. Key Takeaways

- The JVM's memory picture has three major regions: the per-thread **stack**, the shared **heap**, and the shared **Method Area**, Metaspace since Java 8, for class level data.
- **Stack Memory** holds local variables and call frames, freed automatically on return; **Heap Memory** holds every object and its instance variables, freed only by the garbage collector once unreachable.
- The **Method Area** holds class metadata, method bytecode, static variables, and the runtime constant pool, including interned String literals.
- **Garbage Collection** works on reachability from GC roots and mostly touches the heap; Method Area data is reclaimed only in the rare case that an entire class and its classloader become unreachable together.
- **Object Lifecycle** and **Memory Leaks** are both really about that same heap and reachability story, one tracing an object doing it right, the other covering what happens when a stray reference keeps it alive too long.
- That is the whole of Module 18, Memory Management: where every piece of data actually lives, and exactly how and when the JVM lets go of each kind.
