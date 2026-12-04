# Async callbacks

*Kafka A to Z › Spring Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-13-spring-kafka-producer/kafka-a-to-z-async-callbacks

Async callbacks are the functions attached to the CompletableFuture a send call returns and let application code react once the broker actually responds. What choices exist for attaching one. Java's CompletableFuture offers several methods each suited to a slightly different situation.

KafkaTemplate's own topic in Module 12 already introduced onSuccess and onFailure at a survey level. This topic goes much deeper into the full CompletableFuture API those two callbacks sit on top of.

This is the fifth topic in Module 13. Headers comes right after this one and shifts focus toward attaching metadata to a record rather than reacting to its outcome.

---

## 1. The Full CompletableFuture API Surface

A send call's returned future supports more than just a plain success and failure split. whenComplete and thenAccept and exceptionally each serve a distinct purpose.

![CompletableFuture branching into whenComplete which sees both outcomes and thenAccept which runs only on success and exceptionally which runs only on failure](../images/kafka-a-to-z-async-callbacks/1789803466745-89290493.png)

*whenComplete always runs regardless of outcome and receives both a result and an exception where one of them is always null. thenAccept only runs on success and never sees the exception at all.*

Choosing the right method depends on whether a callback genuinely needs to know about both outcomes or only cares about one of them specifically.

---

## 2. Watching A Callback Fire End To End

Following a single send call with a registered callback shows exactly when that callback actually runs relative to the network round trip.

![OrderService sending a record and immediately receiving a CompletableFuture then registering whenComplete then KafkaTemplate delivering the record to the broker and the callback firing once an acknowledgement or error arrives](../images/kafka-a-to-z-async-callbacks/1789803467075-666465440.png)

*The callback registration itself happens instantly. The callback's actual body only executes later once the broker has responded and that is exactly why the calling thread never blocks waiting for it.*

> 💡 **Think**
> 
> A callback is registered with whenComplete right after a send call. Does the calling thread wait for that callback to finish running before moving on to the next line of code.

No. Registering a callback never blocks. The calling thread continues immediately and the callback body runs later whenever the future actually completes.

---

## 3. Handling Failure Specifically With exceptionally

A dedicated exceptionally handler runs only when a send fails and never fires at all on a successful send.

![A send failing then an exceptionally handler running then a decision of whether the failure is recoverable leading to a retry or fallback on yes and logging plus an alert on no](../images/kafka-a-to-z-async-callbacks/1789803467238-512774020.png)

*This separation keeps failure specific logic such as deciding whether to retry cleanly apart from the success path rather than mixing both concerns inside one combined handler.*

A team building a retry strategy on top of exceptionally should be careful not to retry indefinitely since Producer retries already covers why the underlying client itself has its own bounded retry behavior.

---

## 4. Chaining Multiple Async Steps Together

thenCompose lets one async operation trigger another only after the first one succeeds. This is useful when a second Kafka send should only happen once the first one is confirmed.

![Sending an order created event through thenCompose into sending a separate order confirmation email event followed by a final whenComplete log](../images/kafka-a-to-z-async-callbacks/1789803467354-893655753.png)

*This chaining pattern keeps two related sends properly sequenced without ever blocking a thread to wait between them and preserves the async advantage the whole callback approach is built around.*

A team reaching for this pattern should keep the chain short and easy to follow. A very long chain of dependent sends often reads better as a dedicated method with clear step names instead.

---

## 5. Which Thread Actually Runs A Callback

A callback registered with whenComplete or thenAccept typically runs on the same thread that completed the future. For a Kafka send that is usually an internal producer network thread rather than the original calling thread.

Doing slow blocking work directly inside a callback can stall that internal thread the same way @KafkaListener already warned about stalling a listener thread. Heavy work should be handed off elsewhere instead.

---

## 6. Combining Callbacks With Message Ordering

A callback firing does not itself guarantee anything about message ordering. Message ordering already established that ordering comes entirely from key based partitioning rather than from when a callback happens to run.

---

## 7. Using An Explicit Executor For A Callback

The Async variant of each method such as whenCompleteAsync accepts an optional Executor argument that runs the callback on a different thread pool entirely rather than the default one.

A team whose callback does meaningful work such as writing to a database often reaches for this Async variant specifically to keep that work off the internal Kafka client threads.

---

## 8. A Realistic Order Event Example

Picking the order event example back up OrderService.placeOrder calls send and attaches a whenComplete callback that logs the partition and offset on success or logs and alerts on failure.

![kafkaTemplate.send on the orders topic feeding into whenComplete which logs partition and offset on success or logs an error and raises an alert on failure](../images/kafka-a-to-z-async-callbacks/1789803467448-329368139.png)

*This single whenComplete call replaces what would otherwise be two separate onSuccess and onFailure registrations and keeps both outcomes visible together in one place.*

---

## 9. A Note On Exception Types

The exception passed into a callback wraps the actual underlying cause so a team inspecting it should check getCause rather than the wrapper exception itself to find the real reason a send failed.

Different underlying causes call for different handling. A network timeout might reasonably retry while a serialization failure almost never will since retrying it produces the exact same failure again.

---

## 10. Testing Async Callback Behavior

The embedded broker testing support Spring Kafka introduction described lets a test send a real record and assert on whether the correct callback branch actually fired.

A narrower unit test can mock KafkaTemplate entirely and manually complete a CompletableFuture with a chosen success or failure result to test each callback branch in isolation.

---

## 11. Combining A Callback With Manual Blocking

A team can still call get on the same future even after attaching a callback though this reintroduces the blocking behavior Sending messages already described and largely defeats the purpose of using a callback in the first place.

A more common combination pairs a callback for logging purposes with a separate blocking get call only in a narrow context like a startup health check where waiting briefly is actually acceptable.

---

## 12. Callbacks And Retry Logic

A team wanting automatic retry beyond what Producer retries already provides can implement it manually inside exceptionally by recursively calling send again after a failure.

> 💡 **Think**
> 
> A manual retry loop inside exceptionally calls send again immediately after every single failure with no delay at all. What risk does this introduce.

It risks overwhelming the broker or the network with a tight retry loop during an outage and makes the underlying problem worse rather than better. A short backoff between manual retries avoids this risk.

---

## 13. A Note On Memory Leaks From Long Lived Callbacks

A callback that captures a large object by reference keeps that object alive in memory until the callback actually runs. This is worth remembering for a send with an unusually long delivery timeout.

---

## 14. Callback Ordering When Multiple Are Registered

Several callbacks registered on the same future generally run in the order they were registered though a team should not build critical logic around strict ordering guarantees between unrelated callbacks.

Treating each registered callback as independent rather than relying on execution order keeps code easier to reason about as more callbacks get added over time.

---

## 15. Async Callbacks In A Reactive Style Application

A team already using Project Reactor or a similar reactive library elsewhere in an application can wrap a Kafka send's CompletableFuture into a Mono and let it participate in a larger reactive pipeline consistently.

This wrapping step is straightforward since CompletableFuture and reactive types share the same fundamentally asynchronous nature underneath even though their APIs look different on the surface.

---

## 16. Logging Best Practices Inside A Callback

Including the record's key and target topic in every log line inside a callback makes a specific failure far easier to trace back to the exact business event that caused it.

A structured logging format that a monitoring system can parse automatically turns a raw log line into something an alerting rule can actually act on.

---

## 17. Common Mistakes With Async Callbacks

Forgetting that a callback runs asynchronously and writing code right after send that assumes the callback has already run is a common and subtle mistake.

Doing slow work inside a callback without an explicit executor can quietly degrade throughput for every other send sharing the same internal thread pool.

Swallowing an exception inside exceptionally without logging it anywhere means a real failure disappears completely with no trace for anyone to investigate later.

---

## 18. Where This Fits In The Bigger Producer Picture

Every earlier topic in Module 13 described how to build and send a record. Async callbacks is the first one to focus entirely on what happens after that send call returns.

Headers and Custom message objects both come after this and continue building on the send call itself rather than the outcome handling this topic just covered.

---

## 19. A Quick Recap

Async callbacks give application code a way to react to a send's outcome without ever blocking the calling thread. whenComplete and thenAccept and exceptionally each fit a slightly different need and chaining with thenCompose keeps dependent sends properly sequenced.

Headers comes up next and covers attaching extra metadata to a record rather than reacting to how that record's send actually turned out.

---

## 20. Common Questions

#### 1. Does whenComplete Return A New CompletableFuture

Yes it returns a new future carrying the same result as the original which allows further chaining after whenComplete if additional steps are needed.

#### 2. Can Multiple Callbacks Be Registered On The Same Future

Yes. Registering several callbacks on one future is completely valid and each one runs independently once that future completes.

#### 3. Does thenAccept Ever See An Exception

No. thenAccept only runs on success and is simply skipped entirely if the future completed with an exception instead.

#### 4. Is There A Way To Set A Timeout On How Long A Callback Waits

The timeout that actually matters is delivery.timeout.ms on the send itself. Once the future completes the callback runs immediately with no separate waiting period of its own.

#### 5. Can An Async Callback Trigger Another Kafka Send Safely

Yes this is a common and safe pattern as long as the callback avoids blocking the thread it runs on while waiting for that second send to complete.

#### 6. Does Calling thenApply Instead Of thenAccept Change Anything Meaningful

thenApply transforms the result into a new value and returns a future carrying it while thenAccept simply consumes the result without producing anything new to chain further.

---

Async callbacks turn a fire and forget send into something a team can actually observe and react to. Headers extends what a single record can carry beyond just its key and value.

