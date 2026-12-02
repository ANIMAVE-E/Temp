# Threads

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/threads

Every Java program run so far in this course has executed as a single, sequential stream of instructions from the first line of main to the last. **Multithreading** breaks that single stream apart, letting a program do more than one thing at the same time.

This topic introduces the **thread**, the unit multithreading is built from, explains why a program would ever want more than one of them, and previews the two ways Java lets code create one. Module 17 spends its next several topics building this idea up into a full picture of concurrent programming in Java.

---

## 1. What Is a Thread?

A **thread** is a unit of execution within a process, the smallest sequence of instructions that the operating system schedules to run on a CPU. A **process** is a running program, together with the memory and system resources it owns. Every process contains at least one thread, and can contain many.

Threads belonging to the same process are not isolated from each other the way separate processes are. They share the process's **heap**, the memory where objects and static fields live, so one thread can read or modify data another thread created. Each thread does keep one thing entirely its own: its **call stack**, the record of which methods it is currently inside and their local variables.

![A process holds a shared heap plus several threads, each with its own private stack](images/threads/1784305490150-252826524.png)

*Threads inside one process share the heap but never share a call stack.*

| Concept | What it owns |
|---|---|
| Process | Its own memory space, file handles, and one or more threads |
| Thread | Its own call stack and program counter, shared access to the process heap |

> **A Thread Is Not a Process**
>
> A new thread is far cheaper to create than a new process. Threads in the same process share memory directly, so passing data between them needs no interprocess communication, just a shared object reference. That low cost is a big part of why multithreading is used so heavily inside a single Java application.

---

## 2. Why Multithreading Matters: Responsiveness

A single-threaded program can only do one thing at a time. If that one thing is slow, a network call, a large file read, a long computation, the entire program is stuck waiting for it, unable to respond to anything else until it finishes.

Running that slow work on a **separate thread** keeps the rest of the program free to keep going. A desktop application can keep redrawing its window and reacting to clicks while a background thread downloads a file. A server can keep accepting new connections while other threads finish handling earlier ones. This property, staying able to react while other work is in progress, is called **responsiveness**.

---

## 3. Why Multithreading Matters: Parallelism on Multi-Core CPUs

Modern CPUs almost always ship with multiple **cores**, each capable of executing instructions independently. A single-threaded program can only ever use one core at a time, no matter how many the machine has, leaving the rest sitting idle.

Splitting a computation across multiple threads lets the operating system schedule those threads onto different cores, so they genuinely run at the same instant. This is called **parallelism**, and it is distinct from **concurrency**: concurrency is multiple tasks making progress over the same span of time, which a single core can already fake by rapidly switching between tasks, while parallelism is multiple tasks executing at the literal same instant, which requires multiple cores.

![A single core interleaves task slices to look concurrent, multiple cores run tasks in true parallel](images/threads/1784305492000-438572980.png)

*Concurrency can happen on one core through fast switching, parallelism needs more than one core.*

| Term | What it means |
|---|---|
| Concurrency | Multiple tasks making progress over the same period, possibly by interleaving on one core |
| Parallelism | Multiple tasks executing at the exact same instant, on separate cores |

> **Concurrency Does Not Require Multiple Cores**
>
> A single-core machine can still run a multithreaded program, the operating system just switches between threads so quickly that they appear to run at once. Real parallelism, actual simultaneous execution, needs multiple cores. Multithreaded code benefits from both: it stays responsive on a single core and gets genuinely faster on many.

---

## 4. The Main Thread

Every Java program already runs on a thread, whether or not it ever creates another one. When the JVM starts a program, it creates a thread named **main** and uses it to run the **main** method. Every line of code executed so far in this course, unless stated otherwise, has run on that one main thread.

![The JVM creates the main thread, runs main on it, and exits once no non-daemon threads remain](images/threads/1784305493536-443588168.png)

*main is a real thread like any other, it simply happens to be the one the JVM starts automatically.*

```java
public class MainThreadDemo {
    public static void main(String[] args) {
        Thread current = Thread.currentThread();
        System.out.println("Running on: " + current.getName());
    }
}
// Output: Running on: main
```

**Thread.currentThread()** returns a reference to whichever thread is executing that line of code, and **getName()** returns its name. The JVM does not exit the instant main returns either, it waits until every **non-daemon thread** the program created has also finished, a detail that matters the moment a program starts spawning threads of its own.

---

## 5. A Real-World Analogy

Picture a restaurant kitchen. With one chef, every task happens strictly in order: chop vegetables, then boil the stock, then plate the dish, one step fully finished before the next begins. Add a second chef and both can work at once, one chopping while the other boils, both finishing sooner than either could alone.

The two chefs still share the same kitchen, the same pantry, the same stove, exactly like threads sharing one process's heap. But each chef also has a private cutting board and a private sequence of steps they are following, exactly like each thread's own private call stack.

![Two chefs share one pantry and stove but each works from their own private workspace](images/threads/1784305495119-208698416.png)

*Shared kitchen resources map to the shared heap, each chef workspace maps to a private thread stack.*

---

## 6. Preview: Ways to Create a Thread in Java

Java gives code two classic ways to define what a new thread should run: **extending the Thread class** and overriding its run method, or **implementing the Runnable interface** and handing an instance of it to a Thread. Both end the same way, calling **start()** to actually launch a new thread of execution.

![Extending Thread or implementing Runnable both lead to calling start to launch the new thread](images/threads/1784305496671-176024725.png)

*Both paths end at start, the next topic covers exactly how each is written and why one is usually preferred.*

The next topic, Creating Threads, walks through both approaches in full, including a distinction that trips up almost everyone the first time they meet it: the difference between calling **start()** and calling **run()** directly.

---

## 7. Key Takeaways

- A **thread** is a unit of execution within a process, threads in the same process share the heap but each keeps its own private call stack.
- Multithreading improves **responsiveness**, keeping a program able to react while slow work happens elsewhere, and enables **parallelism**, using multiple CPU cores at once for genuinely simultaneous work.
- **Concurrency** is tasks making progress over the same period, possibly on one core, **parallelism** is tasks running at the exact same instant, which requires multiple cores.
- Every Java program already runs on the **main** thread, created automatically by the JVM before main executes.
- Java offers two classic ways to create a thread, extending Thread or implementing Runnable, both are covered next in Creating Threads.
