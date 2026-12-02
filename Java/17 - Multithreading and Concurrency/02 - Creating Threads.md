# Creating Threads

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/creating-threads

The previous topic introduced the thread and previewed that Java gives code two classic ways to define what a new one should run. This topic writes both out in full, extending the **Thread** class and implementing the **Runnable** interface, and then covers the single most commonly confused detail in all of thread creation: the difference between calling **start()** and calling **run()**.

It closes by explaining why the Runnable approach is the one seen far more often in real Java code.

---

## 1. Two Ways to Create a Thread

Java needs some way to know what code a new thread should actually execute once it begins running. Both classic approaches funnel down to the exact same method: **run()**, a method with no arguments and no return value that holds the logic the thread will perform.

The two approaches differ only in how that run method gets supplied: by **subclassing Thread** and overriding run directly on the subclass, or by **implementing Runnable**, a separate interface with that one method, and handing an instance of it to a plain Thread object.

---

## 2. Extending the Thread Class

The first approach declares a class that **extends Thread** and overrides its **run()** method with whatever logic the thread should perform. Creating an instance of that subclass and calling **start()** on it launches a new thread that executes the overridden run method.

![Extending Thread means overriding run on the subclass, then constructing it and calling start](images/creating-threads/1784305606147-990287296.png)

*The subclass itself is a Thread, so start is called directly on the object created.*

```java
class CounterThread extends Thread {
    @Override
    public void run() {
        for (int i = 1; i <= 3; i++) {
            System.out.println(Thread.currentThread().getName() + ": " + i);
        }
    }
}

public class ExtendThreadDemo {
    public static void main(String[] args) {
        CounterThread worker = new CounterThread();
        worker.start();
    }
}
```

---

## 3. Implementing the Runnable Interface

The second approach declares a class that **implements Runnable** and provides its one required method, **run()**. That class is not a Thread at all, it is simply a description of a task. A separate, plain **Thread** object is then constructed, given an instance of that task through its constructor, and started.

![Implementing Runnable means the class only describes a task, a separate Thread object is constructed to run it](images/creating-threads/1784305607851-226982220.png)

*Runnable never extends Thread, it is handed to one instead.*

```java
class CounterTask implements Runnable {
    @Override
    public void run() {
        for (int i = 1; i <= 3; i++) {
            System.out.println(Thread.currentThread().getName() + ": " + i);
        }
    }
}

public class RunnableDemo {
    public static void main(String[] args) {
        Thread worker = new Thread(new CounterTask());
        worker.start();
    }
}
```

| Aspect | Extending Thread | Implementing Runnable |
|---|---|---|
| What the class is | A Thread itself, an is-a relationship | A plain task, a has-a relationship with the thread that runs it |
| Can extend another class too | No, Java allows only one superclass | Yes, the class is free to extend anything else |
| Who calls start() | The subclass instance itself | A separate Thread object built from the task |

---

## 4. start() vs run(): the Critical Difference

This is the single detail that trips up nearly everyone the first time they write threaded code. **run()** is, syntactically, just a method like any other. Calling it directly, **worker.run()**, does exactly what calling any other method does: it executes immediately on whichever thread made the call, and that calling thread waits for it to return before moving to the next line.

**start()** is entirely different. It asks the JVM to create a genuinely new thread of execution, and it is that new thread, not the one that called start, which goes on to invoke run(). start() itself returns almost immediately, without waiting for run() to finish, letting the calling thread and the new thread proceed at the same time.

![Calling run directly stays on the main thread, calling start branches execution onto a genuinely new thread](images/creating-threads/1784305609875-823941241.png)

*The code inside run is identical either way, only how it gets invoked changes everything.*

```java
class GreetingTask implements Runnable {
    @Override
    public void run() {
        System.out.println("Running on: " + Thread.currentThread().getName());
    }
}

public class StartVsRunDemo {
    public static void main(String[] args) {
        Runnable task = new GreetingTask();

        Thread t1 = new Thread(task);
        System.out.println("Calling run() directly:");
        t1.run();

        Thread t2 = new Thread(task);
        System.out.println("Calling start():");
        t2.start();
    }
}
// Output:
// Calling run() directly:
// Running on: main
// Calling start():
// Running on: Thread-1
```

| Aspect | Calling run() directly | Calling start() |
|---|---|---|
| New thread created | No | Yes |
| Which thread executes run() | Whatever thread made the call | The newly created thread |
| Caller waits for it to finish | Yes, exactly like any normal method call | No, start() returns right away |
| Calling it a second time | Runs again, just like calling any method twice | Throws IllegalThreadStateException, a thread cannot restart once started |

> **This Mistake Compiles and Runs, It Just Runs Wrong**
>
> Writing worker.run() instead of worker.start() is not a syntax error and produces no exception, the program simply runs entirely on the calling thread instead of concurrently. That makes it a genuinely easy bug to miss: the code appears to work, it just never gains any of the concurrency it was written for.

---

## 5. What start() Does Internally

Calling **start()** triggers a short sequence handled by the JVM together with the operating system. The JVM allocates a new native thread and its own call stack, registers that thread with the OS scheduler, and returns control to the calling thread right away. Whenever the OS scheduler actually gives that new thread CPU time, it invokes **run()** on it.

![start allocates a new thread and stack, then returns immediately while the OS schedules run to execute separately](images/creating-threads/1784305613500-51002123.png)

*The gap between calling start and run actually executing is exactly what makes the calling thread free to continue.*

---

## 6. Why Runnable Is Generally Preferred: Single Inheritance

Java allows a class to **extend only one superclass**. A class that extends Thread has already spent its one available superclass slot, it can never extend anything else again. A class that implements Runnable spends nothing, interfaces can be implemented in any number, so the class remains completely free to extend whatever superclass its actual design calls for.

![A class extending Thread cannot also extend Vehicle, a class implementing Runnable can extend Vehicle freely](images/creating-threads/1784305611882-53891408.png)

*Single inheritance is the core reason Runnable is favored in most real Java code.*

```java
class Vehicle {
    void describe() {
        System.out.println("A vehicle in the simulation");
    }
}

// Cannot compile: Car already extends Vehicle, Java allows only one superclass,
// so it has no room left to also extend Thread.
// class Car extends Vehicle, Thread { }

// Compiles fine: implementing Runnable costs nothing, Car keeps extending Vehicle.
class Car extends Vehicle implements Runnable {
    @Override
    public void run() {
        System.out.println("Car is running as a background task");
    }
}
```

> **Runnable Also Separates the Task From the Thread**
>
> Beyond the inheritance argument, a Runnable is a plain description of work, it says nothing about threads at all. The same Runnable instance can be handed to a brand new Thread, or later, as Part B of this module covers, submitted to a reusable thread pool instead. Extending Thread ties the task and the thread together permanently.

---

## 7. Key Takeaways

- Both ways to create a thread, extending **Thread** or implementing **Runnable**, come down to supplying a **run()** method holding the thread's logic.
- Calling **run()** directly is a normal method call, it executes on the calling thread and blocks it, no new thread is created.
- Only calling **start()** actually creates a new thread, and it returns immediately, letting the calling thread and the new thread proceed at the same time.
- A Thread object can be started only once, calling start() a second time throws **IllegalThreadStateException**.
- Implementing Runnable is generally preferred because Java allows only **single inheritance**, extending Thread permanently uses up a class's one superclass slot, implementing Runnable does not.
