# JIT Compiler

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/jit-compiler

How Java Works introduced tiered compilation as a single idea: bytecode starts out interpreted, and methods called often enough get promoted to compiled native code, which is why long running Java programs tend to get faster the longer they run.  
That description quietly hid two entirely separate compilers working together inside HotSpot, a real detection mechanism deciding exactly when a method counts as hot, and a specific set of optimizations that promotion actually unlocks. This topic opens up all three.

---

## 1. Recap: Interpreter and JIT, One Level Up

JVM Architecture placed the JIT compiler inside the Execution Engine, alongside the interpreter and the garbage collector. What both that topic and How Java Works called simply the JIT compiler is actually two distinct compilers, with genuinely different jobs, sitting inside HotSpot.

---

## 2. C1: The Client Compiler, Built for Fast Startup

C1 compiles quickly and applies comparatively light, safe optimizations. Its name comes from its original purpose, serving short lived, client side desktop applications, where a program might exit before a slower compiler ever finished its work.  
Inside modern tiered compilation, C1 does something extra: it inserts lightweight profiling instrumentation directly into the native code it produces, quietly counting things like which branch a condition usually takes or which concrete type usually shows up at a given call site.

---

## 3. C2: The Server Compiler, Built for Peak Performance

C2 compiles more slowly and applies far more aggressive optimizations, using exactly the profiling data C1's instrumented code gathered along the way. Its name reflects its original purpose too, long running server applications, where the extra time spent compiling pays for itself many times over across a long process lifetime.

![The same bytecode can go to C1 for a fast, lightly optimized result, or to C2 for a slower but far more aggressively optimized one](images/jit-compiler/1784369235263-47905662.png)

*Two different compilers, two different tradeoffs, both compiling the exact same source bytecode.*

| Aspect | C1, Client Compiler | C2, Server Compiler |
|---|---|---|
| Compile speed | Fast, optimized for reaching native code quickly | Slower, spends real time analyzing and optimizing |
| Optimization level | Lighter, safe, general purpose optimizations | Aggressive, uses runtime profiling data to specialize code |
| Profiling | Inserts lightweight instrumentation to gather data for C2 | Consumes that profiling data, does not typically reprofile further |
| Historical role | Used alone for short lived, client side applications | Used alone for long running server applications |
| Role in tiered compilation | Handles tiers 1 through 3 | Handles tier 4, the final optimized form |

---

## 4. Tiered Compilation: Using Both Together

Since Java 8, HotSpot defaults to using C1 and C2 together rather than picking just one, through five levels a method can climb as the JVM learns more about how it actually behaves.

![A method starts interpreted at tier 0, moves through C1 compiled tiers 1 through 3 with increasing profiling, and finally reaches tier 4, C2's fully optimized output](images/jit-compiler/1784369237670-10501565.png)

*Every method starts at the bottom of this ladder, only the ones that stay hot enough long enough climb all the way to the top.*

1. **Tier 0**: plain interpretation, no compiled code exists for this method yet.
2. **Tier 1**: compiled by C1 with no profiling instrumentation, for methods that turn out simple enough not to need it.
3. **Tiers 2 and 3**: compiled by C1 with increasing amounts of profiling instrumentation added.
4. **Tier 4**: compiled by C2, using the profiling data gathered in the tiers below, the most aggressively optimized form a method can reach.

> **Why Not Just Always Use C2**
>
> C2 needs real profiling data to make good speculative decisions, and compiling with C2 takes meaningfully longer than C1. Tiered compilation gets a program running on decent C1 code almost immediately, and only pays C2's higher compile cost once a method has proven, through actual profiling, that it is worth the investment.

---

## 5. Detecting a Hot Method

HotSpot decides a method is hot using two separate counters, not one. An **invocation counter** increments every time the method is called from the start. A **back-edge counter** increments every time a loop inside that method jumps back to repeat itself.

![An invocation counter tracks calls, a back-edge counter tracks loop iterations, either one crossing its threshold queues the method for compilation, and a hot loop alone can trigger On-Stack Replacement](images/jit-compiler/1784369239925-192617804.png)

*Two independent triggers, because a method called only once with a million iteration loop inside it is just as worth compiling as one called a million times.*

A method that is only ever called once but contains a loop running millions of times would never look hot by invocation count alone, which is exactly what the back-edge counter exists to catch. When a running loop's own back-edge counter crosses its threshold, HotSpot can perform **On-Stack Replacement**, swapping the still executing interpreted loop for compiled code without waiting for the enclosing method to return and be called again.

> **Thresholds Are Deliberately Approximate**
>
> The exact invocation and back-edge thresholds, tunable through flags like -XX:CompileThreshold, have shifted across JDK releases and behave differently under tiered compilation than they did in older, single tier JVMs. The number that matters conceptually is simple: on the order of thousands of calls or iterations, not tens, and not millions.

---

## 6. Common JIT Optimizations

Once a method reaches C2, several concrete optimizations become available that the interpreter, and even C1, either cannot or will not attempt.

```java
public class Account {
    private double balance;

    public double getBalance() { // tiny method, an ideal inlining candidate
        return balance;
    }
}

public class Reporter {
    public double totalOf(Account[] accounts) {
        double total = 0;
        for (Account account : accounts) {
            total += account.getBalance(); // JIT can replace this call with the field read itself
        }
        return total;
    }
}
```

![A call to the tiny getBalance method gets replaced entirely by the field read it performs, removing the call itself](images/jit-compiler/1784369242002-221849804.png)

*Inlining removes call overhead outright, and lets the compiler optimize across what used to be a method boundary.*

```java
// What you write:
for (int i = 0; i < arr.length; i++) {
    sum += arr[i];
}

// Conceptually, closer to what compiled, unrolled code behaves like,
// the JIT does this automatically, you never write it this way yourself:
for (int i = 0; i < arr.length - 3; i += 4) {
    sum += arr[i];
    sum += arr[i + 1];
    sum += arr[i + 2];
    sum += arr[i + 3];
}
// plus a small leftover loop for whatever does not divide evenly by four
```

![The JIT proves a locally created object never leaves the method, so it allocates it on the stack instead of the heap, or removes the allocation altogether](images/jit-compiler/1784369243972-23669846.png)

*Fewer heap allocations here means less pressure on whichever collector Garbage Collectors covered ends up running.*

| Optimization | What It Does | Why It Helps |
|---|---|---|
| Inlining | Replaces a method call with that method's own compiled body directly | Removes call overhead entirely, and exposes more code for further optimization at once |
| Loop unrolling | Repeats a loop's body several times per pass of the loop's own counter | Spends proportionally less time on the loop's own condition check relative to real work done |
| Escape analysis | Proves an object never escapes the method that created it | Lets the JIT allocate it on the stack, or skip the allocation entirely, instead of the heap |

---

## 7. Deoptimization: When a Speculative Optimization Breaks

Many of C2's best optimizations are **speculative**, built on an assumption the profiling data supports so far, not one the compiler can prove will always hold. Inlining across an interface call is a common example, if only one implementing class has ever actually shown up at that call site, C2 may inline that one implementation directly, betting the assumption holds.

```java
interface Shape {
    double area();
}

class Circle implements Shape {
    double radius;
    public double area() { return Math.PI * radius * radius; }
}

class Square implements Shape {
    double side;
    public double area() { return side * side; }
}
// While only Circle ever appears at a given call site, C2 can speculatively
// inline area() directly. A Square showing up later at that same call site
// breaks that assumption.
```

![A speculative inline assumes one implementation, a second implementation later shows up, the compiled code is discarded, execution falls back to the interpreter, and the JIT may recompile with updated assumptions](images/jit-compiler/1784369245887-400476616.png)

*Deoptimization is the safety valve that makes speculative optimization safe to attempt in the first place.*

> **Deoptimization Is Normal, Not a Bug**
>
> Seeing a method's compiled code get discarded and fall back to the interpreter is an ordinary, correct part of how HotSpot works, not a sign anything went wrong. It is the price of letting C2 make aggressive bets most methods never actually break.

---

## 8. Key Takeaways

- What How Java Works called simply the JIT compiler is really two compilers inside HotSpot, C1, fast and lightly optimizing, and C2, slower and far more aggressive.
- Tiered compilation, the default since Java 8, climbs a method through five levels, interpreter, three C1 tiers with increasing profiling, and finally C2's fully optimized tier.
- HotSpot detects hot code with two counters, an invocation counter for calls and a back-edge counter for loop iterations, and On-Stack Replacement can compile a hot loop mid-call without waiting for the method to be called again.
- Inlining removes call overhead by substituting a method's body directly at its call site; loop unrolling reduces relative loop overhead; escape analysis can skip heap allocation entirely for objects proven not to escape.
- C2's best optimizations are often speculative, built on profiling assumptions rather than proofs, and deoptimization safely discards compiled code and falls back to the interpreter whenever one of those assumptions breaks.
- Garbage Collectors covered how collectors reclaim heap memory; escape analysis in this topic is a direct example of the JIT reducing how much memory ever needs collecting in the first place.
