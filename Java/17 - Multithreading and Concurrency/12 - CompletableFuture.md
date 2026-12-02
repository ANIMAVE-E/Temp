# CompletableFuture

*Java › Multithreading and Concurrency*

Source: https://algorithmxlr8.io/languages/java/module-17-multithreading-and-concurrency/completablefuture

Callable and Future ended by pointing out where plain **Future** falls short: **get()** blocks the calling thread with no clean way around it, and there is no built-in way to say run this automatically once the result is ready, or combine two independent Futures' results together. **CompletableFuture<V>**, also in java.util.concurrent, is the modern answer to both problems.

It still implements Future, so everything from the previous topic, get(), isDone(), cancel(), still works on one. What it adds is a rich set of methods for **chaining** what happens next and **combining** independent async results, all without a manually blocking get() call sitting in the middle of the logic.

---

## 1. Recapping Where Future Falls Short

Plain Future has exactly three limitations worth naming precisely, since CompletableFuture is built to remove each one specifically. First, **get()** blocks, there is no way to be notified when a result becomes ready other than periodically polling isDone() or simply blocking on get(). Second, there is no way to say do this next automatically, once this Future's result exists, without writing that as an explicit blocking call. Third, combining two independent Futures means calling get() on both and combining the results by hand, with no built-in support for that pattern.

![Plain Future blocks on get, has no built-in way to chain a next step, and no built-in way to combine two independent results](images/completablefuture/1784306891167-912472076.png)

*These three gaps are exactly what CompletableFuture was designed to close.*

---

## 2. CompletableFuture: A Richer Future

**CompletableFuture<V>** implements the same Future interface from the previous topic, so it is a drop-in superset, not a replacement requiring different fundamentals. Everything about get(), isDone(), and cancel() from Callable and Future still applies. On top of that base, it adds two families of methods: ones that **chain** a next step onto a result once it is ready, and ones that **combine** two independent CompletableFutures together.

![CompletableFuture implements Future so get still works, and adds chaining methods like thenApply plus combining methods like thenCombine](images/completablefuture/1784306892966-868864970.png)

*The chaining and combining methods are what actually solve the three gaps plain Future left open.*

```java
import java.util.concurrent.CompletableFuture;

// Runs the given supplier asynchronously on the common ForkJoinPool
// by default, returning a CompletableFuture<Integer> immediately.
CompletableFuture<Integer> future = CompletableFuture.supplyAsync(() -> {
    // simulate work, e.g. a slow calculation or network call
    return 42;
});

System.out.println("Task started, not blocked here");
Integer result = future.get(); // still works, exactly like plain Future
System.out.println("Result: " + result);
```

> **supplyAsync Uses a Shared Default Thread Pool**
>
> Without an explicit ExecutorService argument, supplyAsync and its relatives run on the JVM-wide common ForkJoinPool, shared across the whole application. Passing a second argument, an ExecutorService from Executor Service, runs the task on that pool instead, worth doing for CPU-heavy or long-running tasks that should not compete with other unrelated async work.

---

## 3. Chaining With thenApply, thenAccept, and thenRun

These three methods all run automatically once the CompletableFuture they are called on completes, and each differs only in what it does with the result and what it returns. **thenApply** takes the result and transforms it into a new value, returning a new CompletableFuture wrapping that transformed value. **thenAccept** takes the result but produces no new value, useful for a final step like printing or saving. **thenRun** ignores the result entirely, running a plain action once completion happens.

![thenApply transforms the result into a new value, thenAccept consumes the result with no return value, thenRun ignores the result entirely](images/completablefuture/1784306895940-712436570.png)

*Picking the right one of the three depends only on whether the next step needs the previous result, and whether it needs to produce a new one.*

```java
import java.util.concurrent.CompletableFuture;

CompletableFuture<Integer> orderTotal = CompletableFuture
        .supplyAsync(() -> 250) // fetch raw order total
        .thenApply(total -> total * 100 / 90) // apply a 10% discount, returns a new value
        .thenApply(discounted -> discounted); // still a CompletableFuture<Integer>

orderTotal.thenAccept(finalPrice ->
        System.out.println("Final price: " + finalPrice)); // consumes result, returns nothing

CompletableFuture.supplyAsync(() -> "done")
        .thenRun(() -> System.out.println("Task finished")); // ignores the result entirely
```

![supplyAsync fetches raw order data, two thenApply steps transform it into a discounted total, thenAccept prints the final price](images/completablefuture/1784306894484-454676898.png)

*None of these steps required a single blocking get call, each runs automatically once the step before it completes.*

| Method | Receives Previous Result? | Returns |
|---|---|---|
| thenApply(Function) | Yes | A new CompletableFuture wrapping the transformed value |
| thenAccept(Consumer) | Yes | CompletableFuture, no new value |
| thenRun(Runnable) | No | CompletableFuture, ignores the previous result entirely |

---

## 4. Combining Two Independent Results With thenCombine

Chaining handles one CompletableFuture feeding into the next, but plenty of real work needs two genuinely **independent** async operations combined once both finish, fetching a price from one service and a tax rate from another, for instance, neither depending on the other's result. **thenCombine** is built for exactly this: it takes a second CompletableFuture and a function describing how to merge both results together.

![Two independent CompletableFutures, one fetching a price and one fetching a tax rate, are merged together with thenCombine](images/completablefuture/1784306897398-131687032.png)

*Both async operations run concurrently, thenCombine only merges their results once both have actually finished.*

```java
import java.util.concurrent.CompletableFuture;

CompletableFuture<Double> priceFuture = CompletableFuture.supplyAsync(() -> {
    // simulate fetching a price from one service
    return 100.0;
});

CompletableFuture<Double> taxRateFuture = CompletableFuture.supplyAsync(() -> {
    // simulate fetching a tax rate from a different, independent service
    return 0.08;
});

CompletableFuture<Double> finalPriceFuture = priceFuture.thenCombine(
        taxRateFuture,
        (price, taxRate) -> price + (price * taxRate)
);

finalPriceFuture.thenAccept(finalPrice ->
        System.out.println("Total with tax: " + finalPrice));
```

> **thenCombine Does Not Wait for One Before Starting the Other**
>
> priceFuture and taxRateFuture in the example above both start running immediately and concurrently, thenCombine only pauses to merge them once both are actually done. This is the built-in combining support plain Future never had, without it, combining two results meant calling get() on each one manually, one after the other.

---

## 5. Handling Exceptions in a Chain

A checked or unchecked exception thrown inside supplyAsync, or inside any chained thenApply step, skips every remaining thenApply and thenAccept step in that chain, exactly like an exception skipping the rest of a try block. **exceptionally()** catches it and can supply a fallback value, **handle()** receives both the result and the exception, whichever one actually happened, letting one method deal with both success and failure paths.

![An exception thrown inside an async task skips the remaining thenApply chain entirely, exceptionally or handle catches it instead](images/completablefuture/1784306900476-157759388.png)

*This mirrors how an exception skips the rest of a try block, the chain of thenApply steps behaves the same way.*

```java
CompletableFuture<Integer> risky = CompletableFuture.supplyAsync(() -> {
    if (Math.random() < 1.0) { // simulate a task that always fails, for this example
        throw new RuntimeException("Service unavailable");
    }
    return 100;
});

risky.exceptionally(ex -> {
    System.out.println("Falling back after: " + ex.getMessage());
    return 0; // fallback value used instead of the failed result
}).thenAccept(value -> System.out.println("Final value: " + value));

// handle() sees both outcomes and picks which one to act on.
risky.handle((result, ex) -> {
    if (ex != null) {
        return "failed: " + ex.getMessage();
    }
    return "succeeded: " + result;
}).thenAccept(System.out::println);
```

---

## 6. A Complete Async Pipeline

Putting chaining, combining, and error handling together: fetching a user's id, using it to look up two independent pieces of data concurrently, combining them, and printing a final result, entirely without a blocking get() call anywhere in the pipeline.

![supplyAsync fetches a user id, thenApplyAsync looks up a profile, thenCombine merges in a second independent fetch, thenAccept displays the result](images/completablefuture/1784306899008-625380423.png)

*This is the shape most real async pipelines take: one starting point, some transformation, one independent combine, one final consuming step.*

```java
import java.util.concurrent.CompletableFuture;

public class AsyncPipelineDemo {
    static CompletableFuture<String> fetchUserName(int userId) {
        return CompletableFuture.supplyAsync(() -> "User" + userId);
    }

    static CompletableFuture<Integer> fetchLoyaltyPoints(int userId) {
        return CompletableFuture.supplyAsync(() -> userId * 10);
    }

    public static void main(String[] args) {
        int userId = 7;

        CompletableFuture<String> nameFuture = fetchUserName(userId);
        CompletableFuture<Integer> pointsFuture = fetchLoyaltyPoints(userId);

        CompletableFuture<String> summaryFuture = nameFuture.thenCombine(
                pointsFuture,
                (name, points) -> name + " has " + points + " loyalty points"
        );

        summaryFuture
                .thenApply(String::toUpperCase)
                .thenAccept(System.out::println)
                .join(); // waits for the pipeline to finish before main exits
    }
}
```

> **join() vs get()**
>
> join() behaves like get() but throws an unchecked CompletionException instead of a checked one, which is why it can be called without a surrounding try-catch or a throws declaration, it is commonly used at the very end of a pipeline, mainly to keep a short-lived program like this one alive until the async work finishes.

---

## 7. Key Takeaways

- Plain Future's three real gaps, a blocking get(), no way to chain a next step, no way to combine independent results, are exactly what **CompletableFuture** was introduced to close.
- CompletableFuture still implements Future, get(), isDone(), and cancel() from the previous topic all still work on one.
- **thenApply** transforms a result into a new value, **thenAccept** consumes a result with no new value, **thenRun** ignores the result and just runs an action, all three run automatically once the previous step completes.
- **thenCombine** merges two genuinely independent CompletableFutures together once both have finished, something plain Future had no built-in support for at all.
- **exceptionally()** supplies a fallback after a failure, **handle()** reacts to both success and failure in one place, a thrown exception skips the remaining thenApply and thenAccept steps in the chain.
- A real async pipeline chains transformations, combines independent results, and consumes a final value, all without a single manually blocking get() call sitting in the middle of the logic.
