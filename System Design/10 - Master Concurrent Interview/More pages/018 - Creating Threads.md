# Creating Threads

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/java-creating-threads

*Picture an interview where the candidate is asked to write two versions of the exact same piece of Java code that prints numbers from a background thread. The first version extends the Thread class directly and the second version implements the Runnable interface instead. Both versions print the exact same numbers in the exact same way and yet the interviewer keeps asking follow up questions as if there were a meaningful difference hiding underneath. There is a real difference and it has nothing to do with the output on screen. It has everything to do with what that class is still allowed to do afterward and how the rest of a large codebase is expected to grow around it. This topic walks through every common way a thread actually gets created in Java and exactly why experienced engineers reach for one approach far more often than the other.*

---

## 1. Two Ways To Create A Thread In Java

Java gives you two classic ways to define the work a thread should run. You can extend the built in Thread class directly or you can implement the Runnable functional interface and hand that implementation to a plain Thread object.

Both approaches ultimately end up calling the same start method underneath and both approaches are fully supported by the language today. The choice between them is almost entirely about design rather than about raw capability.

A third style built on top of these two using lambdas has become the everyday default in modern codebases which this topic covers in detail once the two classic approaches are fully understood.

---

## 2. Extending The Thread Class

Extending Thread means your own class becomes a thread itself by inheriting every method Thread already provides and overriding its run method with whatever work you want that thread to actually perform.

![A class that extends Thread and overrides run being instantiated and started so the overridden run method executes on a brand new call stack](../images/java-creating-threads/1788696240378-334368011.png)

**java**

```java
class GreeterThread extends Thread {
    public void run() {
        System.out.println("hello from a thread");
    }
}

GreeterThread t = new GreeterThread();
t.start();
```

*A class extending Thread directly and overriding run before being started*

---

## 3. Extending Thread Step By Step

The class declaration itself signals to every future reader that this object is a thread first and whatever task it performs second which can be misleading once the task grows more complex than a single print statement.

1. Declare a class using the extends keyword against Thread
2. Override the run method with the actual work that thread should perform
3. Instantiate the class exactly like any ordinary object
4. Call start on that instance rather than calling run directly

---

## 4. Why Extending Thread Has A Real Cost

Java only allows a class to extend one parent class at a time. The moment your class extends Thread that single inheritance slot is permanently spent and your class can never extend anything else afterward.

This becomes a real problem the day that class also needs to inherit shared behavior from some other base class in your application since Java offers no way to extend two classes at once.

> **Practical Note**
> 
> This single inheritance limitation is the single biggest reason senior engineers steer away from extending Thread directly in anything beyond a small throwaway example.

---

## 5. A Concrete Single Inheritance Conflict

Imagine a class named ReportGenerator that already extends a shared BaseTask class used across an entire reporting pipeline for logging and retry behavior. Making that same class also extend Thread is simply impossible in Java.

**java**

```java
class ReportGenerator extends BaseTask {
    // cannot also extend Thread here
}
```

*A class that already has a meaningful parent cannot additionally extend Thread since Java forbids extending two classes at once*

Implementing Runnable instead sidesteps this conflict completely since implementing an interface never consumes the one available parent class slot a Java class is given.

---

## 6. Implementing The Runnable Interface

Implementing Runnable keeps the work you want to run completely separate from the mechanics of threading itself. Your class only needs to provide a run method and a plain unrelated Thread object is responsible for actually executing it.

![A class implementing Runnable being wrapped inside a plain Thread object which is then started so the run method executes on a new call stack](../images/java-creating-threads/1788696241311-442718787.png)

**java**

```java
class GreeterTask implements Runnable {
    public void run() {
        System.out.println("hello from a thread");
    }
}

Thread t = new Thread(new GreeterTask());
t.start();
```

*The same behavior as before but the work itself never touches the Thread class at all*

---

## 7. Implementing Runnable Step By Step

1. Declare a class using the implements keyword against Runnable
2. Provide a run method containing the actual work that needs to execute concurrently
3. Wrap an instance of that class inside a plain Thread object
4. Call start on the wrapping Thread object rather than on the task itself

---

## 8. Why Runnable Is Usually The Better Choice

Because your class never extends Thread it remains free to extend any other class your application actually needs while still being fully runnable on a background thread.

Runnable also separates the idea of what needs to run from the idea of how it gets executed. That same Runnable object can later be handed to a thread pool instead of a raw Thread without changing a single line of the task itself.

> 💡 **Definition**
> 
> Runnable represents a unit of work that knows nothing about threads at all while Thread represents the actual execution mechanism that can run that work concurrently.

---

## 9. Creating A Thread With A Lambda

Because Runnable has exactly one abstract method it qualifies as a functional interface which means modern Java lets you skip writing a whole named class and instead supply the run logic as a short lambda expression.

**java**

```java
Thread t = new Thread(() -> System.out.println("hello from a thread"));
t.start();
```

*A lambda expression standing in for an entire Runnable implementation since Runnable has only one abstract method*

This lambda style has become the default way most Java engineers spin up a quick background thread today simply because it removes almost all of the surrounding ceremony seen in the two earlier examples.

---

## 10. Method References As Runnables

An existing method that already matches the shape run expects can be handed straight to a Thread constructor as a method reference instead of writing a new lambda wrapping a call to it.

**java**

```java
Thread t = new Thread(fileProcessor::processAll);
t.start();
```

*Reusing an existing method directly as the thread's task through a method reference*

---

## 11. Comparing All Three Approaches

| Aspect | Extends Thread | Implements Runnable | Lambda Or Method Reference |
|---|---|---|---|
| Inheritance | Uses up the one available parent class slot | Leaves the class free to extend anything else | No class is declared at all so nothing is spent |
| Reusability | The task is tightly bound to being a thread | The same task can be reused with a thread pool later | Same reuse benefit with the least surrounding code |
| Common Usage Today | Mostly seen in small examples or legacy code | A solid explicit choice for named reusable tasks | The everyday default for quick background work |

---

## 12. The Difference Between Start And Run

Calling start on a Thread object is what actually asks the operating system to allocate a new thread of execution and schedule it to run independently alongside the rest of your program.

Calling run directly on that same object does something completely different. It simply executes the run method like any ordinary method call on the exact same thread that made the call.

![Calling start allocating a brand new call stack that runs independently compared with calling run directly which executes on the caller own existing thread with no new call stack at all](../images/java-creating-threads/1788696241957-700765442.png)

---

## 13. What Actually Happens When Start Is Called Internally

Calling start triggers native code inside the JVM that asks the underlying operating system to allocate a fresh thread and give it its own stack memory and its own program counter separate from the calling thread entirely.

Only after that native allocation succeeds does the JVM invoke run on the newly created thread. This is exactly why start can only ever be called once per Thread object and calling it twice throws an exception.

---

## 14. A Classic Mistake Calling Run Directly

A remarkably common beginner mistake is writing code that looks correct because it compiles cleanly and even produces the expected output while never actually creating a second thread at all.

**java**

```java
GreeterThread t = new GreeterThread();
t.run();  // still runs on the current thread and blocks it entirely
```

*A bug that is invisible from the output alone since the printed text looks identical either way*

The only way this mistake usually surfaces is when the surrounding code assumes it can keep doing other work while the thread runs in the background and instead finds itself blocked until that work finishes first.

---

## 15. Why The Compiler Never Catches This Mistake

Run is an ordinary public method from the compiler's point of view and calling any ordinary public method is completely legal Java. Nothing in the type system distinguishes calling run from calling start.

This is exactly why this mistake tends to survive code review too since the code reads naturally and the bug only reveals itself through a timing dependent symptom rather than a compile error.

---

## 16. Passing Data Into A Thread

Data reaches a thread through whatever fields or constructor arguments its Runnable or Thread subclass captures before start is ever called. Nothing magical happens afterward since a thread simply reads whatever state it already has access to.

**java**

```java
int userId = 42;
Thread t = new Thread(() -> processUser(userId));
t.start();
```

*The lambda captures userId from the surrounding scope so the thread has everything it needs the moment it begins running*

---

## 17. Passing Data Back Out Of A Thread

A plain Thread has no built in return value which is exactly why simple background printing examples never need one but real tasks that compute a result usually reach for a Future backed executor instead which is covered later in this section.

**java**

```java
AtomicReference<String> result = new AtomicReference<>();
Thread t = new Thread(() -> result.set(computeSummary()));
t.start();
t.join();
System.out.println(result.get());
```

*A simple way to retrieve a value produced on a background thread without reaching for the executor framework yet*

---

## 18. Naming A Thread

Every thread carries a name that defaults to something generic unless you explicitly set one yourself. A clear name becomes enormously valuable the moment you are staring at a stack dump trying to figure out which thread is stuck.

**java**

```java
Thread t = new Thread(() -> doWork(), "order-processor");
t.start();
```

*Giving a thread a descriptive name that will show up in logs and thread dumps instead of a generic default*

---

## 19. Reading Thread Metadata

A running thread can inspect its own identity and state through a handful of built in methods which is especially useful inside logging statements shared across many different background tasks.

**java**

```java
System.out.println(Thread.currentThread().getName());
System.out.println(Thread.currentThread().getId());
```

*Reading the current thread's own name and identifier from inside the code that thread is running*

---

## 20. Thread Priority

Java lets you suggest a priority level for a thread but this is only a hint passed along to the underlying operating system scheduler rather than a guarantee about execution order.

Relying on thread priority to enforce correctness is a mistake since two different operating systems and even two different JVM versions are free to honor that hint very differently or effectively ignore it altogether.

> **Interview Tip**
> 
> If asked whether thread priority can guarantee one thread always runs before another the correct answer is no since priority is only ever a scheduling suggestion.

---

## 21. Why Priority Is Platform Dependent

The Java specification only guarantees ten priority levels exist and leaves the actual mapping onto real operating system scheduling classes entirely up to each platform's own JVM implementation.

A priority difference that noticeably changes scheduling behavior on one operating system can produce almost no observable difference at all on another which is precisely why priority should never be load bearing for correctness.

---

## 22. Daemon Threads

A daemon thread is a background thread that never keeps the program alive by itself. The moment every remaining user thread finishes the JVM shuts down immediately and any daemon thread still running gets killed mid execution with no warning.

![The JVM staying alive while a regular user thread keeps running but exiting immediately and killing any daemon thread the instant only daemon threads remain](../images/java-creating-threads/1788696242577-58007813.png)

**java**

```java
Thread t = new Thread(() -> monitorHealth());
t.setDaemon(true);
t.start();
```

*Marking a thread as a daemon so it never prevents the JVM from exiting on its own*

---

## 23. Setting A Thread As Daemon Correctly

SetDaemon must be called before start since changing that flag on a thread that is already running throws an exception rather than silently taking effect.

Garbage collection and background monitoring tasks are classic examples of daemon threads since neither one should ever be the reason a program refuses to exit.

---

## 24. Waiting For A Thread To Finish With Join

Calling join on a thread object blocks the calling thread until that target thread finishes running completely which is exactly what you need whenever later code depends on a background computation being fully done first.

![The main thread calling join and blocking until the worker thread finishes its own independent work before the main thread is allowed to continue](../images/java-creating-threads/1788696243242-242793860.png)

**java**

```java
Thread worker = new Thread(() -> loadConfig());
worker.start();
worker.join();
startApplicationUsingLoadedConfig();
```

*The main thread waiting for the worker to finish loading configuration before continuing*

---

## 25. Join With A Timeout

Join also accepts an optional timeout in milliseconds so the calling thread waits only up to that bounded amount of time rather than potentially waiting forever on a thread that never finishes.

**java**

```java
worker.join(3000);
if (worker.isAlive()) {
    handleStillRunning();
}
```

*Waiting at most three seconds for the worker and checking isAlive afterward to detect whether it actually finished*

---

## 26. Handling Exceptions Thrown Inside A Thread

An uncaught exception thrown inside a thread never propagates back to whichever code called start. It simply terminates that one thread silently unless you register an explicit handler for exactly this situation.

**java**

```java
Thread t = new Thread(() -> riskyWork());
t.setUncaughtExceptionHandler((thread, ex) -> logFailure(thread, ex));
t.start();
```

*Registering a handler so a failure inside the thread actually gets reported somewhere instead of vanishing*

---

## 27. A Global Default Exception Handler

A single default handler can be registered once for every thread in the entire application rather than repeating the same handler setup on every individual Thread object created throughout the codebase.

**java**

```java
Thread.setDefaultUncaughtExceptionHandler((thread, ex) -> logFailure(thread, ex));
```

*Registering one handler that applies to any thread that does not already have its own explicit handler set*

---

## 28. Creating Many Threads Directly Is Rarely The Right Answer

Spinning up a brand new operating system thread for every single small task adds real overhead and stops scaling gracefully once the number of tasks climbs into the thousands.

![Creating a fresh thread for every single task compared with a small pool of reused worker threads pulling tasks off a shared queue](../images/java-creating-threads/1788696243874-459311875.png)

This exact limitation is why the java dot util dot concurrent package exists and it gets its own dedicated topic shortly where thread pools solve precisely this problem without giving up any of the concepts introduced here.

---

## 29. Thread Groups A Legacy Idea

Older Java code sometimes organizes threads into a ThreadGroup for bulk operations like interrupting several threads together. Modern code almost never reaches for this feature since thread pools and executors handle the same organizational need far more cleanly.

---

## 30. Real World Example Background Logging Thread

A long running server often dedicates one low priority daemon thread purely to flushing log entries to disk so the main request handling threads never have to pause waiting on slow file input output themselves.

That logging thread is deliberately marked as a daemon since nobody wants a stuck log write to be the reason an entire application refuses to shut down cleanly.

---

## 31. Real World Example Parallel File Processing

A tool that needs to process a thousand independent files might create a handful of worker threads and hand each one a slice of the file list rather than processing every file one after another on a single thread.

Each worker in that design is typically implemented as a plain Runnable precisely so the exact same task logic could be swapped onto a thread pool later without touching a single line of the actual processing code.

---

## 32. Real World Example A Watchdog Thread

A watchdog thread that periodically checks whether the main application is still responsive is a natural fit for a daemon thread combined with a descriptive name so it is instantly recognizable in a thread dump during an incident.

---

## 33. Common Mistakes Engineers Make

- Calling run directly instead of start and never noticing the thread never actually ran concurrently
- Extending Thread out of habit and later discovering the class also needed to extend something else
- Forgetting to mark a background monitoring thread as a daemon and wondering why the program never exits
- Assuming a higher thread priority guarantees that thread will always run before a lower priority one
- Calling setDaemon after the thread has already started and being surprised by the resulting exception

---

## 34. Why Interviewers Test This

This topic looks simple on the surface which is exactly why interviewers use it to separate candidates who have only memorized syntax from candidates who understand what start actually does underneath.

A strong candidate can explain precisely why calling run directly does not create concurrency at all and can justify why Runnable is generally preferred without simply reciting a rule from memory.

---

## 35. How To Explain This Cleanly In An Interview

1. State that Java supports both extending Thread and implementing Runnable to define work for a thread
2. Explain that Runnable is generally preferred since it avoids spending the single inheritance slot on Thread
3. Explain that start creates a new call stack while calling run directly executes on the current thread
4. Mention join for waiting on completion and daemon threads for background work that should not block shutdown

---

## 36. Common Misconceptions

- Calling run instead of start compiles fine and can even produce correct looking output while never creating real concurrency
- Thread priority is only a scheduling hint and never a guarantee about which thread actually runs first
- A daemon thread is not a special kind of thread class and is simply a regular thread flagged before it starts
- Implementing Runnable does not make a task any less capable than extending Thread directly

---

## 37. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does calling run directly on a Thread object fail to create real concurrency
2. What real limitation does extending Thread impose on a class that no other approach imposes
3. Why would you mark a background thread as a daemon thread
4. What does calling join actually block until it returns
5. Why must setDaemon be called before start rather than afterward

> 💡 **Self Check**
> 
> If you can explain why Runnable is usually preferred without mentioning syntax at all and instead talking about inheritance and reuse you have genuinely internalized this topic.

---

## 38. Key Terminology Recap

- Extending Thread makes your own class a thread itself while spending its single inheritance slot
- Implementing Runnable separates the work from the threading mechanism and leaves inheritance free
- Calling start creates a new call stack while calling run directly executes on the caller own thread
- A daemon thread never keeps the JVM alive by itself and is killed the moment only daemons remain

---

## 39. Key Takeaway

1. Java offers extending Thread and implementing Runnable as the two classic ways to define a thread's work
2. Implementing Runnable including its modern lambda form is the idiomatic default in almost all real code today
3. Start actually launches a new thread while calling run directly only executes on the current one
4. Join and daemon threads round out the basic toolkit for coordinating and cleaning up threads you create directly
