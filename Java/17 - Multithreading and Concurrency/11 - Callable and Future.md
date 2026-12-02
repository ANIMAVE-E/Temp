# Callable and Future

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/callable-and-future

Runnable Interface closed with a forward reference to **Callable**, noting that Runnable's run() has a real limitation: it cannot return a value, and any checked exception it might throw has to be caught right there, inside run() itself, since run() is not declared to throw anything. This topic picks that thread up in full.

**Callable<V>** is Runnable's value-returning cousin, and **Future<V>** is what an ExecutorService hands back when a Callable, or even a plain Runnable, is submitted to it: a handle to a result that will exist later, once the task actually finishes running.

---

## 1. Callable: Runnable That Can Return a Value

**Callable<V>** lives in **java.util.concurrent** and is, like Runnable, a functional interface, meaning a lambda can implement it directly. Its single abstract method is **call()**, not run(), and call() returns a value of type **V**, the type parameter fixing exactly what kind of result this particular Callable produces.

![Runnable run returns void and cannot throw a checked exception, Callable call returns a value of type V and is declared to throw Exception](images/callable-and-future/1784306800126-728540520.png)

*Two differences, a return value and a declared checked exception, are the entire distinction between the two interfaces.*

```java
import java.util.concurrent.Callable;

// A Callable<Integer>: its call() method returns an int, boxed to Integer.
Callable<Integer> sumTask = () -> {
    int sum = 0;
    for (int i = 1; i <= 100; i++) {
        sum += i;
    }
    return sum;
};

// A Callable<String>.
Callable<String> greetingTask = () -> "Hello from a Callable";
```

---

## 2. The Second Difference: Checked Exceptions

Runnable's run() method is not declared to throw any checked exception, so a lambda implementing Runnable that calls code capable of throwing one, reading a file, for instance, has to catch it inline, wrapping it in an unchecked exception or swallowing it. Callable's **call()** is declared **throws Exception**, so it can propagate a checked exception straight out, without that forced local handling.

```java
import java.util.concurrent.Callable;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;

// Runnable forces IOException to be caught right here, inside run().
Runnable readFileRunnable = () -> {
    try {
        String content = Files.readString(Paths.get("data.txt"));
        System.out.println(content);
    } catch (IOException e) {
        throw new RuntimeException(e); // must wrap it to satisfy run()
    }
};

// Callable lets the checked exception propagate naturally.
Callable<String> readFileCallable = () -> Files.readString(Paths.get("data.txt"));
```

| Aspect | Runnable | Callable |
|---|---|---|
| Abstract method | run() | call() |
| Return type | void | V, generic result type |
| Checked exceptions | Cannot declare any, must catch internally | Declared throws Exception, can propagate one |
| Package | java.lang | java.util.concurrent |
| Typical submission method | execute() or submit() on ExecutorService | submit() on ExecutorService |

> **Callable Is Not a Replacement for Runnable**
>
> Plenty of tasks genuinely have no result to return and no checked exception to propagate, a Runnable is still the right, simpler tool for those. Reach for Callable specifically when a task needs to hand a value back to the caller, or needs to let a checked exception surface naturally instead of forcing it to be caught inside the task itself.

---

## 3. Future: A Result That Will Exist Later

Submitting a Callable to an ExecutorService, from the previous two topics, does not block the calling thread waiting for the task to finish. Instead it returns immediately with a **Future<V>**: an object representing a result that is not necessarily ready yet, but will be, once the task completes on whichever worker thread picks it up.

![A Callable is submitted to an ExecutorService, a worker thread runs it in the background while a Future is handed back immediately](images/callable-and-future/1784306802186-160133697.png)

*The calling thread is free to keep doing other work while the task runs, the Future is how it eventually collects the result.*

```java
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

ExecutorService executor = Executors.newSingleThreadExecutor();

Callable<Integer> sumTask = () -> {
    int sum = 0;
    for (int i = 1; i <= 100; i++) sum += i;
    return sum;
};

Future<Integer> future = executor.submit(sumTask);
System.out.println("Task submitted, doing other work while it runs...");
```

---

## 4. get(): Blocking Until the Result Is Ready

**Future.get()** is how the actual result gets collected. If the task has already finished by the time get() is called, it returns the stored result immediately. If the task is still running, get() **blocks**, pausing the calling thread until the task completes, then returns the result.

![Calling get on a Future that has already finished returns immediately, calling it on one still running blocks the caller until it finishes](images/callable-and-future/1784306805016-514562717.png)

*This blocking behavior is the exact limitation the next topic, CompletableFuture, is built to solve.*

```java
try {
    Integer result = future.get(); // blocks here if sumTask has not finished yet
    System.out.println("Sum: " + result);
} catch (InterruptedException e) {
    Thread.currentThread().interrupt();
} catch (java.util.concurrent.ExecutionException e) {
    // Wraps any exception the Callable's call() actually threw.
    System.out.println("Task failed: " + e.getCause());
}

executor.shutdown();
```

![A Future moves from submitted, to running, to done with a stored result, get returns that result once it reaches done](images/callable-and-future/1784306803601-280051331.png)

*get simply reads whatever state the Future is currently in, blocking only if that state is not yet done.*

> **get() Has a Timed Overload Too**
>
> future.get(long timeout, TimeUnit unit) waits only up to the given duration, throwing a TimeoutException if the task has not finished by then, rather than blocking indefinitely. This is the safer default in code that cannot afford to wait forever on a task that might hang.

---

## 5. Checking Status Without Blocking: isDone() and cancel()

Not every use of a Future wants to block. **isDone()** reports, without blocking at all, whether the task has finished, successfully, with an exception, or by cancellation. **cancel(boolean mayInterruptIfRunning)** attempts to stop a task, its exact effect depends on what state the task is currently in.

```java
if (future.isDone()) {
    System.out.println("Already finished, safe to call get() without blocking");
} else {
    System.out.println("Still running");
}

// Attempt to cancel; true means "interrupt it if it's already running".
boolean cancelled = future.cancel(true);
System.out.println("Cancel requested, succeeded: " + cancelled);
```

![Cancelling a Future removes it from the queue if not started, interrupts it if running and allowed, or does nothing if already done](images/callable-and-future/1784306806600-431050618.png)

*cancel returns false whenever it could not actually stop the task, most commonly because the task had already finished.*

| Method | Blocks? | What It Reports or Does |
|---|---|---|
| get() | Yes, until the task finishes | Returns the result, or throws if it failed or was interrupted |
| get(timeout, unit) | Yes, up to the given timeout | Same as get(), plus TimeoutException if it runs too long |
| isDone() | No | true if finished, failed, or cancelled, false if still running |
| isCancelled() | No | true only if the task was cancelled before finishing normally |
| cancel(mayInterrupt) | No | Attempts to stop the task, returns whether it actually succeeded |

> **A Cancelled Task Cannot Return a Result**
>
> Calling get() on a Future that was successfully cancelled throws CancellationException rather than returning anything, this is a normal, expected outcome to handle, not necessarily a bug.

---

## 6. A Real Example: Running Independent Callables in Parallel

A realistic use case: fetching prices for three different products from three independent, slow calls, each modeled as a Callable, submitted together so they run concurrently instead of one after another, then their results collected once all three are ready.

![Three independent Callables are submitted to the same ExecutorService and run in parallel, each returning its own Future](images/callable-and-future/1784306808180-781672734.png)

*Submitting all three before calling get on any of them is what makes them run concurrently rather than sequentially.*

```java
import java.util.concurrent.*;
import java.util.*;

public class PriceFetcher {
    static int fetchPrice(String product) throws InterruptedException {
        Thread.sleep(1000); // simulate a slow network call
        return product.hashCode() % 100 + 100; // fake price
    }

    public static void main(String[] args) throws Exception {
        ExecutorService executor = Executors.newFixedThreadPool(3);

        List<Callable<Integer>> tasks = List.of(
                () -> fetchPrice("Laptop"),
                () -> fetchPrice("Phone"),
                () -> fetchPrice("Headphones")
        );

        long start = System.currentTimeMillis();

        List<Future<Integer>> futures = new ArrayList<>();
        for (Callable<Integer> task : tasks) {
            futures.add(executor.submit(task)); // all three start right away
        }

        for (Future<Integer> future : futures) {
            System.out.println("Price: " + future.get()); // blocks only until each is ready
        }

        System.out.println("Took " + (System.currentTimeMillis() - start) + "ms");
        // Roughly 1000ms total, not 3000ms, because all three ran in parallel.
        executor.shutdown();
    }
}
```

Because all three tasks were submitted before any get() call, they run concurrently on the pool's three worker threads, and the total time is close to 1000ms, one task's worth of waiting, rather than 3000ms if each price had been fetched one after another.

---

## 7. Where Future Falls Short

get() being blocking is fine for the price-fetching example above, since the code has genuinely nothing else useful to do until all three prices are in. But Future offers no clean way to say run this next as soon as the result is ready, without an explicit blocking get() call, and no built-in way to combine two Futures' results together other than calling get() on both and combining them manually.

> **This Is Exactly What the Next Topic Solves**
>
> CompletableFuture, covered next, is a newer, richer implementation of the Future interface that adds exactly these capabilities: chaining what happens after a result is ready, and combining multiple independent async results, without ever needing a manually blocking get() call in the middle of the pipeline.

---

## 8. Key Takeaways

- **Callable<V>** is Runnable's value-returning cousin, its **call()** method returns a result of type V and, unlike run(), is declared to throw checked exceptions.
- Submitting a Callable, or a Runnable, to an ExecutorService via **submit()** returns a **Future<V>** immediately, a handle to a result that will be ready once the task finishes.
- **get()** returns the result once available, but **blocks** the calling thread if the task has not finished yet, this is Future's main practical limitation.
- **isDone()** checks completion without blocking, **cancel()** attempts to stop a task, its effect depends on whether the task has not started, is running, or has already finished.
- Submitting several Callables before calling get() on any of them is what makes them run genuinely in parallel rather than sequentially, one at a time.
- Future's blocking get() and lack of chaining or combining is exactly what the next topic, CompletableFuture, was introduced to solve.
