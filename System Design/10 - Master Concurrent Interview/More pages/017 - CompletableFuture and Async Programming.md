# CompletableFuture and Async Programming

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/java-completablefuture-and-async-programming

*Picture an endpoint that needs to fetch a user profile then fetch that user's recent orders then call a pricing service and finally combine everything into one response. Writing this the naive way means blocking on each network call one after another which adds up every single wait into one long sequential delay even though several of these calls have no dependency on each other at all. CompletableFuture exists precisely to let you describe this entire pipeline as a chain of steps that run asynchronously and combine cleanly without ever forcing a thread to sit around doing nothing while it waits on a slow network call.*

---

## 1. The Problem With A Plain Future

The Future interface covered in the previous topic only offers a blocking get method with no way to attach a callback or chain additional work onto it once the result becomes available.

![A caller thread calling get on a plain future and sitting completely idle until the underlying task finishes since there is no way to attach further work to it](../images/java-completablefuture-and-async-programming/1788697417496-868078281.png)

This forces a thread to either block and waste its time waiting or to constantly poll the future in a loop which is clumsy and wastes CPU cycles for no real benefit.

Neither option scales well once a pipeline needs several dependent steps since blocking on each one in sequence adds up every wait time instead of overlapping them.

---

## 2. What CompletableFuture Adds

CompletableFuture implements the same Future interface while adding a rich set of methods for attaching callbacks chaining further work and combining multiple asynchronous results together without ever blocking a thread unnecessarily.

> 💡 **Definition**
> 
> CompletableFuture represents a value that will become available at some point in the future along with a way to describe what should happen next once it does.

---

## 3. Creating A CompletableFuture

A CompletableFuture can wrap an existing asynchronous computation or can be completed manually from any thread whenever the actual result becomes ready.

**java**

```java
CompletableFuture<User> future = CompletableFuture.supplyAsync(() -> fetchUser(userId));
```

*Running fetchUser asynchronously on a background thread and returning immediately with a future representing its eventual result*

---

## 4. Manually Completing A Future

A CompletableFuture created through its plain constructor starts out incomplete and any thread holding a reference to it can call complete to supply its value whenever that value actually becomes ready from some external source.

**java**

```java
CompletableFuture<String> future = new CompletableFuture<>();
// on some other thread once the result is known
future.complete("result value");
```

*Completing a future manually from whichever thread happens to produce the answer rather than from a supplyAsync call*

This manual completion style is exactly how CompletableFuture bridges cleanly with older callback based APIs that were never built with futures in mind at all.

---

## 5. Bridging An Old Callback API

A legacy client library that only offers a callback style method can still be wrapped in a CompletableFuture by simply calling complete inside that callback which then unlocks every chaining method covered in this topic for code built on top of it.

**java**

```java
CompletableFuture<Response> future = new CompletableFuture<>();
legacyClient.sendAsync(request, response -> future.complete(response));
future.thenAccept(response -> handleResponse(response));
```

*Wrapping a legacy callback based client so the rest of the codebase can work with it through CompletableFuture instead*

---

## 6. Chaining Work With ThenApply And ThenCompose

ThenApply transforms a result once it arrives while thenCompose chains onto another asynchronous operation that itself returns a CompletableFuture rather than a plain value.

![Fetching a user then fetching that user's orders then computing a total spend then returning the final result as one continuous chain of asynchronous steps](../images/java-completablefuture-and-async-programming/1788697418384-112891810.png)

**java**

```java
CompletableFuture.supplyAsync(() -> fetchUser(userId))
    .thenCompose(user -> fetchOrdersAsync(user))
    .thenApply(orders -> computeTotalSpend(orders))
    .thenAccept(total -> sendResponse(total));
```

*Chaining four dependent asynchronous steps together without ever blocking a thread while waiting between them*

---

## 7. ThenAccept And ThenRun For Side Effects

ThenAccept receives the result of the previous stage and returns nothing itself while thenRun ignores the result entirely and simply runs some follow up action once the previous stage finishes.

**java**

```java
fetchUserAsync(userId)
    .thenAccept(user -> logAccess(user))
    .thenRun(() -> incrementRequestCounter());
```

*Reacting to a result without producing a new value and then running a final action that does not need the result at all*

Choosing the narrowest method that matches what a stage actually needs to do makes a long chain considerably easier to read than reaching for thenApply everywhere regardless of whether a new value is actually produced.

---

## 8. Combining Independent Results

ThenCombine merges the results of two entirely independent asynchronous operations the moment both of them finish rather than forcing one to wait for the other unnecessarily.

![Two independent asynchronous calls running at the same time and their results being combined together into a single response once both complete](../images/java-completablefuture-and-async-programming/1788697418996-221111295.png)

**java**

```java
CompletableFuture<Price> priceFuture = CompletableFuture.supplyAsync(() -> fetchPrice(itemId));
CompletableFuture<Integer> stockFuture = CompletableFuture.supplyAsync(() -> fetchStock(itemId));
priceFuture.thenCombine(stockFuture, (price, stock) -> buildResponse(price, stock));
```

*Running two independent lookups in parallel and combining their results as soon as both are ready*

---

## 9. Waiting For Several Futures At Once

AllOf waits for a whole collection of independent futures to finish together while anyOf resolves the moment any single one of them finishes first among the group.

**java**

```java
CompletableFuture.allOf(future1, future2, future3).join();
```

*Waiting for three independent asynchronous operations to all finish before continuing past this line*

AllOf itself returns a CompletableFuture of void rather than a combined list of results so collecting the individual results afterward usually means calling join on each original future once allOf itself completes.

**java**

```java
CompletableFuture.allOf(f1, f2, f3).thenApply(v ->
    List.of(f1.join(), f2.join(), f3.join())
);
```

*Collecting the individual results only after allOf confirms every one of them has already finished*

---

## 10. Handling Exceptions In A Chain

An exception thrown anywhere inside a chain skips every remaining normal stage until it reaches a stage specifically built to handle a failure such as exceptionally or handle.

![An asynchronous chain checking whether a stage threw an exception and either recovering with a fallback value through exceptionally or handle or continuing normally otherwise](../images/java-completablefuture-and-async-programming/1788697419674-605000346.png)

**java**

```java
fetchUserAsync(userId)
    .exceptionally(ex -> getDefaultUser())
    .thenAccept(user -> processUser(user));
```

*Supplying a fallback user whenever the asynchronous fetch fails instead of letting the exception silently propagate*

---

## 11. Handle Versus Exceptionally

Exceptionally only runs when the previous stage actually failed while handle runs in both the success and the failure case and receives either a result or an exception depending on which one actually occurred.

**java**

```java
fetchUserAsync(userId).handle((user, ex) -> {
    if (ex != null) return getDefaultUser();
    return user;
});
```

*Handle covering both the success and failure path in a single stage rather than needing a separate exceptionally stage*

---

## 12. WhenComplete For Observing Without Changing The Result

WhenComplete runs after a stage finishes for logging or cleanup purposes but passes the original result or exception straight through unchanged to whatever stage comes next in the chain.

**java**

```java
fetchUserAsync(userId)
    .whenComplete((user, ex) -> logCompletion(user, ex))
    .thenAccept(user -> processUser(user));
```

*Logging the outcome of a stage without altering the value or exception that continues on to the next stage*

---

## 13. CompleteExceptionally For Manual Failure

A manually created CompletableFuture can be failed directly through completeExceptionally which is the failure counterpart to calling complete and propagates that exception to every dependent stage exactly like a thrown exception would.

**java**

```java
CompletableFuture<String> future = new CompletableFuture<>();
future.completeExceptionally(new TimeoutException("upstream timed out"));
```

*Failing a manually created future explicitly so every chained stage downstream sees the failure*

---

## 14. Timeouts On A CompletableFuture

OrTimeout fails a chain with a TimeoutException if it has not completed within a given duration while completeOnTimeout instead supplies a fallback value rather than failing the chain at all.

**java**

```java
fetchUserAsync(userId)
    .orTimeout(2, TimeUnit.SECONDS)
    .exceptionally(ex -> getDefaultUser());
```

*Failing the chain after two seconds and immediately recovering with a default value through the existing exceptionally stage*

These timeout methods remove the need to hand roll a separate scheduled task purely to cancel a slow asynchronous operation after a fixed deadline.

---

## 15. Choosing Which Thread Pool Runs Each Stage

Every chained stage runs somewhere and by default that somewhere is a shared common fork join pool. Using the Async variant of a method with an explicit executor argument lets you control exactly which thread pool actually runs that stage instead.

![A chained stage running on the shared common fork join pool when using the plain method compared with running on a dedicated executor when using the async variant with an explicit executor argument](../images/java-completablefuture-and-async-programming/1788697420375-623072653.png)

**java**

```java
future.thenApplyAsync(result -> heavyComputation(result), dedicatedExecutor);
```

*Running this particular stage on a dedicated executor instead of quietly sharing the common pool with every other asynchronous task in the JVM*

> **Practical Note**
> 
> Blocking IO calls placed inside a stage that runs on the shared common pool can starve every other unrelated asynchronous task in the same JVM competing for that same limited pool.

---

## 16. Avoiding Callback Hell

Nesting callback inside callback inside callback quickly becomes unreadable and hard to maintain as more asynchronous steps get added over time.

![Deeply nested callbacks growing harder to read with every additional step compared with a flat readable chain of asynchronous stages expressed through CompletableFuture](../images/java-completablefuture-and-async-programming/1788697421108-420103363.png)

CompletableFuture's chaining methods flatten this same logic into a single readable sequence of steps that reads almost like ordinary sequential code despite running entirely asynchronously underneath.

---

## 17. CompletableFuture Versus Async Await Style Languages

Languages with native async and await syntax achieve a very similar readability goal by letting asynchronous code visually resemble ordinary sequential code while still avoiding any blocking wait underneath.

Java's chaining style accomplishes the same underlying goal without dedicated language syntax which is exactly why understanding the chain of methods well enough to read it fluently matters so much here.

---

## 18. Cancelling A CompletableFuture

Calling cancel on a CompletableFuture marks it as cancelled and causes get to throw an exception but it does not forcibly stop whatever underlying computation is already running on its own thread.

Genuinely stopping in flight work usually requires the task itself to periodically check an interrupt flag or a shared cancellation signal rather than relying on cancel alone to halt it.

---

## 19. A Common Pitfall Creating Futures Inside A Loop

Calling get or join on each future one at a time inside the very loop that creates them accidentally turns a supposedly parallel pipeline back into a sequential one since each iteration blocks before the next future is even created.

**java**

```java
// accidentally sequential
for (Long id : ids) {
    results.add(fetchAsync(id).get());
}

// actually parallel
List<CompletableFuture<Result>> futures = ids.stream()
    .map(id -> fetchAsync(id))
    .toList();
futures.forEach(f -> results.add(f.join()));
```

*Starting every future first and only blocking afterward instead of blocking inside the same loop that creates them*

---

## 20. Testing Asynchronous Code

A test that calls join or get on the future under test can assert against its result exactly like ordinary synchronous code once the asynchronous chain has actually completed.

**java**

```java
CompletableFuture<Integer> future = service.computeAsync(5);
assertEquals(25, future.join());
```

*Blocking only inside the test itself which is an acceptable and common exception to the general rule against blocking on a future*

---

## 21. Real World Example Aggregating Several Microservices

A single endpoint that needs data from three separate microservices with no dependency between them is a textbook case for launching all three calls asynchronously and combining their results the moment every one of them finishes.

---

## 22. Real World Example A Resilient External API Call

A call to a flaky third party API can chain a timeout an exceptionally stage supplying a cached fallback and a final logging stage all without ever blocking the calling thread while waiting on the network.

---

## 23. Real World Example Fan Out Fan In Aggregation

A search endpoint that queries five independent backend shards and merges whichever results come back can launch all five calls as separate futures and combine them with allOf rather than querying each shard one after another.

---

## 24. Real World Example A Cache Aside Pattern

A cache lookup that falls back to a slower database call on a miss can be expressed as one chain where the cache check runs first and thenCompose triggers the database call only when the cache genuinely has nothing to offer.

---

## 25. Common Mistakes Engineers Make

- Calling join or get immediately after starting an async chain which defeats the entire purpose of chaining asynchronously
- Running blocking input output work on the shared common pool and starving unrelated asynchronous tasks
- Forgetting to handle exceptions anywhere in a long chain and letting failures propagate silently
- Building deeply nested chains that become just as unreadable as the callback hell this tool was meant to avoid
- Blocking inside the very loop that creates several futures and accidentally serializing work meant to run in parallel
- Assuming cancel actually stops an in flight computation rather than merely marking the future as cancelled

---

## 26. A Short Checklist For Reviewing Async Code

1. Confirm every future that can run independently is actually started before any of them are blocked on
2. Confirm every chain has at least one stage that handles failure rather than letting it propagate silently
3. Confirm blocking work never runs on the shared common pool without an explicit dedicated executor
4. Confirm a timeout exists anywhere the chain depends on a call that could hang indefinitely

---

## 27. CompletableFuture And Virtual Threads Together

Virtual threads from the previous topic and CompletableFuture solve overlapping problems through different styles. A virtual thread lets ordinary blocking code scale while CompletableFuture lets independent asynchronous steps be expressed explicitly as a pipeline.

Many teams today write simple sequential looking code on virtual threads for straightforward request handling while still reaching for CompletableFuture whenever a specific endpoint genuinely needs to fan out to several independent calls and combine their results explicitly.

---

## 28. Supplying A Custom Executor Everywhere

A service that wants every single asynchronous stage to run on one dedicated executor rather than the shared common pool can pass that executor explicitly to every async method call throughout the entire pipeline.

**java**

```java
Executor ioExecutor = Executors.newFixedThreadPool(20);
CompletableFuture.supplyAsync(() -> fetchUser(userId), ioExecutor)
    .thenApplyAsync(user -> enrichUser(user), ioExecutor);
```

*Keeping every stage of this pipeline on one dedicated executor instead of quietly relying on the shared common pool*

---

## 29. Why Interviewers Test This

This topic checks whether a candidate can design an efficient asynchronous pipeline rather than defaulting to blocking calls chained together with plain sequential code.

A strong candidate can explain precisely when two independent calls should run in parallel through thenCombine rather than being chained sequentially through thenCompose for no real reason.

---

## 30. How To Explain This Cleanly In An Interview

1. Define CompletableFuture as a future that also supports chaining callbacks without ever blocking a thread
2. Explain thenApply and thenCompose as the tools for chaining dependent asynchronous steps
3. Explain thenCombine and allOf as the tools for combining independent asynchronous steps
4. Mention exceptionally and handle as the tools for recovering cleanly from a failure anywhere in the chain

---

## 31. Common Misconceptions

- Calling get or join right after starting a chain blocks the calling thread just like a plain future would
- ThenCompose is not interchangeable with thenApply since thenCompose is specifically for chaining another asynchronous operation
- The shared common pool is not infinite and blocking work placed on it can starve unrelated tasks across the entire JVM
- CompletableFuture does not automatically run independent steps in parallel unless they are actually started independently
- Calling cancel does not forcibly stop an already running computation and only marks the future itself as cancelled
- WhenComplete does not let you replace the result the way handle does and only lets you observe it

Keeping these distinctions straight is exactly what separates a chain that merely compiles from one that behaves correctly under real failure and load conditions.

---

## 32. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What real problem does CompletableFuture solve that a plain Future cannot solve on its own
2. What is the difference between thenApply and thenCompose
3. Why can placing blocking work on the shared common pool harm unrelated parts of an application
4. How would you combine the results of two completely independent asynchronous calls
5. What is the difference between handle and exceptionally
6. Why can a loop that blocks on each future before creating the next one accidentally serialize supposedly parallel work

> 💡 **Self Check**
> 
> If you can design a multi step asynchronous pipeline from scratch using the right chaining method at each step you have genuinely internalized this topic.

---

## 33. Key Terminology Recap

- CompletableFuture extends a plain future with chaining callbacks and combining multiple results
- ThenApply and thenCompose chain dependent asynchronous steps together in sequence
- ThenCombine and allOf combine or wait on independent asynchronous steps running in parallel
- Exceptionally and handle recover cleanly from a failure raised anywhere earlier in a chain

---

## 34. Key Takeaway

1. CompletableFuture lets asynchronous pipelines be described as a readable chain rather than nested callbacks
2. Independent work should run in parallel through methods like thenCombine rather than being chained needlessly
3. Every chain needs an explicit exception handling stage since failures do not simply disappear on their own
4. Choosing the right thread pool for each stage matters since the shared common pool is a limited shared resource
5. Timeouts cancellation and careful executor choice round out what it takes to run a production ready asynchronous pipeline

This closes out the Java section of this course. Every language specific section that follows revisits these same underlying concurrency ideas through a different language's own tools and idioms.
