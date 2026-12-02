# Runnable Interface

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/runnable-interface

The previous topic used **Runnable** as one of the two ways to create a thread without looking closely at the interface itself. This topic looks closely: Runnable turns out to be a **functional interface**, exactly the kind of type Module 14's Lambda Expressions topic built up from scratch, which means every lambda technique from that module applies to it directly.

This topic rewrites Runnable using a lambda, works through a realistic multi-thread example, and closes with a forward look at **Callable**, Runnable's cousin that can actually return a result.

---

## 1. Runnable as a Functional Interface

**Runnable** declares exactly one abstract method, **run()**, taking no arguments and returning nothing. An interface with exactly one abstract method is, by the definition built up in Functional Interfaces, a **functional interface**, and the JDK's own source marks it with **@FunctionalInterface** for exactly that reason.

![Runnable declares one abstract method, run, which is exactly what qualifies it as a functional interface a lambda can target](images/runnable-interface/1784305705206-73835367.png)

*This single fact is why a lambda can be used anywhere a Runnable is expected.*

```java
@FunctionalInterface
public interface Runnable {
    void run();
}
```

Because Runnable qualifies as a target type, its target-typing rules from Lambda Expressions apply without any special case: wherever a Runnable is expected, a lambda whose parameter list is empty and whose body performs the task can be written directly, no class, no @Override, no method signature repeated.

---

## 2. From Anonymous Class to Lambda

The Creating Threads topic implemented Runnable with a small named class. Lambda Expressions showed the same idea with an anonymous inner class, and the general pattern for collapsing one into a lambda. Applied to Runnable specifically, the parameter list is always empty, since run takes no arguments, leaving only the body to write.

![An anonymous Runnable buries one real line inside class syntax, a lambda keeps only that one line](images/runnable-interface/1784305707031-439834428.png)

*The behavior is identical either way, only the ceremony required to say it changes.*

```java
// anonymous inner class
Runnable verbose = new Runnable() {
    @Override
    public void run() {
        int sum = 0;
        for (int i = 1; i <= 5; i++) {
            sum += i;
        }
        System.out.println("Sum: " + sum);
    }
};

// lambda expression, identical behavior
Runnable concise = () -> {
    int sum = 0;
    for (int i = 1; i <= 5; i++) {
        sum += i;
    }
    System.out.println("Sum: " + sum);
};

new Thread(concise).start();
```

> **A Lambda Can Be Passed Directly to new Thread()**
>
> The lambda does not need to be assigned to a Runnable variable first. new Thread(() -> System.out.println("running")).start(); is perfectly valid, the compiler infers the target type straight from the Thread constructor's parameter, exactly the target-typing mechanism Lambda Expressions covered.

---

## 3. A Real Example: One Lambda Task per Thread

A realistic use of Runnable spawns several threads, each handling a distinct piece of work described by its own lambda. The example below simulates processing a batch of files, one thread per file, each thread's lambda capturing which file it is responsible for.

```java
import java.util.List;

public class FileProcessor {
    public static void main(String[] args) {
        List<String> files = List.of("a.txt", "b.txt", "c.txt");

        for (String file : files) {
            Runnable task = () ->
                System.out.println("Processing " + file + " on " + Thread.currentThread().getName());
            new Thread(task).start();
        }
    }
}
```

> **Output Order Is Not Guaranteed**
>
> The three threads above run independently, exactly the concurrency idea introduced in Threads. Their println calls can interleave in any order the scheduler happens to choose, running this program twice can print a.txt, b.txt, c.txt in a different order each time.

---

## 4. A Pitfall Carried Over From Lambdas: Capturing Loop Variables

The example above relies directly on the **effectively final** capture rule from Lambda Expressions. Because **file** comes from an **enhanced for loop**, each iteration introduces a fresh, effectively final copy of it, so every thread's lambda safely captures the exact value that iteration held, never a shared, changing variable.

![Each loop iteration gives file a fresh effectively final value, so each spawned thread captures its own correct copy](images/runnable-interface/1784305708585-934016770.png)

*This is the same rule Lambda Expressions covered, applied here to a real multi-thread scenario.*

An old-style indexed for loop reuses one mutable variable across every iteration, so it is not effectively final and cannot be captured this way at all, the code above would simply fail to compile if rewritten with one. This is exactly the trap that rule was built to prevent: without it, every spawned thread could end up reading whatever value the shared variable happened to hold by the time it actually ran, not the value from the iteration that launched it.

---

## 5. Runnable Beyond Threads

Runnable is not tied to Thread specifically, it is simply the JDK's standard shape for **a task with no arguments and no result**. Anywhere that shape is needed, Runnable is the type used, including places that have nothing to do with manually creating a Thread at all.

![Runnable is accepted by new Thread, GUI toolkits like invokeLater, and later by ExecutorService.execute](images/runnable-interface/1784305710068-755917951.png)

*The same lambda syntax works no matter which of these actually receives it.*

GUI toolkits accept a Runnable to schedule work on their event thread, and, as Part B of this module covers, an **ExecutorService** accepts a Runnable through its execute method as a more managed alternative to creating a raw Thread by hand every time.

---

## 6. Callable: A Forward Reference

Runnable's run() has a real limitation: it cannot return a value, and it cannot declare a checked exception, any checked exception thrown inside run() must be caught right there. **Callable<V>**, added alongside the rest of java.util.concurrent, fixes both: its single abstract method, **call()**, returns a value of type V and is declared to throw **Exception**.

```java
@FunctionalInterface
public interface Callable<V> {
    V call() throws Exception;
}
```

| Aspect | Runnable | Callable |
|---|---|---|
| Abstract method | void run() | V call() throws Exception |
| Returns a value | No | Yes, of type V |
| Can declare a checked exception | No | Yes |
| Accepted directly by new Thread() | Yes | No |

![Runnable returns nothing and cannot throw checked exceptions, Callable returns a value and can throw them](images/runnable-interface/1784305711536-734283636.png)

*Callable is Runnable, shaped for tasks that need to hand back a result.*

> **Callable Needs an Executor, Not a Plain Thread**
>
> A plain Thread has no built-in way to hand back whatever call() returns. Running a Callable and collecting its result requires an ExecutorService and a Future, both covered fully in Part B's Callable and Future topic. For now, the shape of the interface itself is the important part.

---

## 7. Key Takeaways

- **Runnable** declares exactly one abstract method, run(), which makes it a **functional interface** and a valid lambda target type.
- A lambda replacing a Runnable always has an **empty parameter list**, since run() takes no arguments, and can be passed straight into new Thread() without a variable in between.
- Spawning one thread per loop iteration relies on the **effectively final** capture rule, an enhanced for loop supplies a fresh, safely capturable copy of its variable on every iteration.
- Runnable is a general shape, **no arguments, no return value**, used far beyond Thread, including GUI event queues and, in Part B, ExecutorService.
- **Callable<V>** is Runnable's counterpart for tasks that need to return a value or throw a checked exception, at the cost of needing an executor rather than a plain Thread to run it.
