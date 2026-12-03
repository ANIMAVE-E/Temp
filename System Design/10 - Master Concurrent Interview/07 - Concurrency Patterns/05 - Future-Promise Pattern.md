# Future/Promise Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/futurepromise-pattern

*Picture dropping off a roll of film at a photo shop decades ago and receiving a numbered claim ticket handed back to you. You do not stand at the counter waiting for the photos to develop. You go run other errands and only come back to redeem that ticket once you actually need the finished prints. The future promise pattern brings this exact claim ticket idea to asynchronous computation. It lets a thread request a result without ever blocking while that result is still being computed.*

---

## 1. The Problem With A Plain Blocking Call

A plain synchronous function call forces the calling thread to sit completely idle until the entire computation finishes. This wastes an opportunity to do other useful work during that entire waiting period.

![A calling thread requesting a result and then sitting completely idle doing nothing else at all until it finally receives that result much later. This wastes the entire waiting period](../images/futurepromise-pattern/1788724546816-125677423.png)

> 💡 **Definition**
> 
> The future promise pattern lets a thread request a result that will be computed asynchronously and retrieved later. A future represents that eventual result while a promise is the producing side that eventually completes it.

---

## 2. How A Future Actually Works

Submitting a task to an executor returns a future immediately without waiting for that task to actually finish. The calling thread can continue doing other useful work and only calls get on the future at the exact moment it genuinely needs the result.

![A calling thread submitting work and immediately receiving a future while a separate background thread computes the actual result. This lets the caller continue with other work and only check the future once the result is actually needed](../images/futurepromise-pattern/1788724547679-232026099.png)

**java**

```java
ExecutorService pool = Executors.newFixedThreadPool(4);
Future<Integer> future = pool.submit(() -> computeExpensiveResult());
doOtherUsefulWork();
int result = future.get(); // blocks here only if the result is not ready yet
```

*Submitting a task that returns a future immediately. This lets the calling thread continue with other work before finally calling get exactly when the result is genuinely needed*

---

## 3. What The Promise Side Actually Represents

A future represents the read only consuming side of an eventual result. A promise represents the writable producing side that some other piece of code eventually completes with either a successful value or a failure. Some languages merge both roles into a single object while others keep them explicitly separate.

![The producing side holding a promise and calling complete or fail on it once the underlying work finishes. This automatically updates the linked future that the consuming side is watching](../images/futurepromise-pattern/1788724548453-311179797.png)

**java**

```java
CompletableFuture<Integer> promise = new CompletableFuture<>();
new Thread(() -> {
    int value = computeExpensiveResult();
    promise.complete(value); // fulfills the promise, resolving the linked future
}).start();

int result = promise.get();
```

*A CompletableFuture acting as both the future and the promise where a background thread eventually calls complete to resolve it once the actual computation finishes*

---

## 4. Chaining Multiple Asynchronous Steps Together

Modern future implementations support chaining additional transformations directly onto a future without ever blocking to retrieve an intermediate value. Each step in the chain only runs once the previous step's future actually resolves.

![A first future resolving with a value then a chained transformation producing a new value then another chained transformation producing a further value. The final result is only delivered once the entire chain completes](../images/futurepromise-pattern/1788724549610-553809759.png)

**java**

```java
CompletableFuture.supplyAsync(() -> fetchUserId())
    .thenApply(userId -> fetchUserProfile(userId))
    .thenApply(profile -> renderWelcomeMessage(profile))
    .thenAccept(message -> display(message));
```

*Chaining several asynchronous steps together where each one runs only once the previous future resolves without any thread ever blocking to wait for an intermediate value along the way*

---

## 5. Handling Failure In A Future Chain

A future can complete with an exception instead of a value if the underlying computation actually failed. Calling get on a failed future rethrows that exception wrapped in an ExecutionException. Chained methods like exceptionally provide a way to recover gracefully without ever needing a blocking try catch around every single step.

**java**

```java
CompletableFuture.supplyAsync(() -> riskyComputation())
    .exceptionally(error -> fallbackValue())
    .thenAccept(result -> display(result));
```

*Recovering gracefully from a failed step in an asynchronous chain using exceptionally rather than wrapping the entire chain in a blocking try catch block*

---

## 6. Future Promise Across The Languages Covered In This Course

Java's Future and CompletableFuture cover this directly with CompletableFuture supporting the chaining shown above. C plus plus provides std future and std promise as a genuinely separate pair. C sharp's Task type merges both roles similarly to CompletableFuture. Go deliberately favors channels and explicit goroutines over a dedicated future type treating a simple result channel as its natural equivalent.

---

## 7. Simulating A Future With A Channel In Go

**go**

```go
resultChan := make(chan int, 1)
go func() {
    resultChan <- computeExpensiveResult()
}()
doOtherUsefulWork()
result := <-resultChan // blocks here only if the result is not ready yet
```

*A buffered channel used as Go's natural equivalent of a future. This lets the calling goroutine continue with other work before eventually receiving the computed result*

---

## 8. Real World Example Parallel API Calls

A service that needs data from three independent external APIs can submit all three requests as separate futures at once and only wait once all three actually complete rather than calling each API one at a time and paying for their combined latency sequentially.

---

## 9. Common Mistakes Engineers Make

- Calling get on a future immediately after submitting it which defeats the entire purpose of not blocking
- Forgetting to handle a failed future and letting an unexpected exception surface far from its actual cause
- Blocking on several futures one at a time sequentially instead of waiting on all of them together
- Assuming every language provides an identical future implementation rather than checking each one's actual API

---

## 10. Why Interviewers Test This

This topic checks whether a candidate understands asynchronous computation as a genuine alternative to both blocking calls and manual thread management. It also reveals whether a candidate can chain asynchronous steps cleanly rather than defaulting back to blocking gets everywhere.

---

## 11. How To Explain This Cleanly In An Interview

1. Define a future as the consuming side of an eventual result and a promise as the producing side that completes it
2. Explain that submitting work returns a future immediately without blocking the calling thread
3. Describe chaining as a way to compose asynchronous steps without ever blocking on an intermediate value
4. Mention that failure handling in a future chain avoids needing a blocking try catch around every step

---

## 12. Common Misconceptions

- A future is not automatically running in the background just because it exists since it depends on how the underlying task was actually submitted
- Calling get on a future does not fail loudly by default since it can also simply block until the result becomes available
- Go's preference for channels over a dedicated future type is a style choice rather than a missing capability
- Chaining futures together does not eliminate the need to handle failure at some point along the chain

---

## 13. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the exact difference between a future and a promise
2. Why does submitting work through a future avoid the waste a plain blocking call introduces
3. How does chaining let multiple asynchronous steps compose without ever blocking on an intermediate value
4. How does Go typically simulate a future given that it favors channels over a dedicated future type

> 💡 **Self Check**
> 
> If you can explain exactly why calling get immediately after submitting a future defeats its entire purpose you have genuinely internalized this topic.

---

## 14. Key Terminology Recap

- A future represents the consuming side of a result that will be computed asynchronously
- A promise represents the producing side that eventually completes that future
- Chaining lets multiple asynchronous steps compose without any thread blocking on an intermediate value
- Go typically uses a buffered channel as its natural equivalent of a dedicated future type

---

## 15. Key Takeaway

1. The future promise pattern lets a thread request a result without blocking while it is still being computed
2. Chaining transforms a sequence of asynchronous steps into a single composed pipeline with no blocking gets in between
3. Failure handling through methods like exceptionally avoids needing a blocking try catch around every single step
4. The next topic covers the fork join pattern which splits a task into parallel subtasks and combines their results
