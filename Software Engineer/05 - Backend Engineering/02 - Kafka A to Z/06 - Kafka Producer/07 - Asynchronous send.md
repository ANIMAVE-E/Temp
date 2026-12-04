# Asynchronous send

*Kafka A to Z › Kafka Producer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-6-kafka-producer/kafka-a-to-z-asynchronous-send

Synchronous send covered standing at the counter and waiting. This topic covers the buzzer instead. Send the record and walk away letting the outcome resolve on its own timeline rather than blocking your own thread for it.

This is the pattern that actually unlocks most of a producer's real throughput. It is also the pattern most likely to hide a real problem if used carelessly without any way of ever learning about a failure.

Getting comfortable with exactly where that line sits between genuinely fine and genuinely risky is the real goal of everything covered below.

None of this means asynchronous sending is inherently dangerous. It means the details genuinely matter and this topic exists to spell every one of them out clearly.

Every remaining section here walks through one specific angle of that same underlying idea in turn.

---

## 1. What Asynchronous Send Means Here

This topic covers not blocking on the future send returns. That splits further into two genuinely different sub patterns worth telling apart clearly right away.

In plain terms this is the buzzer approach from the earlier restaurant picture. You take the buzzer and walk away. Whether you actually check it when it goes off is exactly the distinction this topic spends most of its time on.

Nothing about the underlying send call changes between the two sub patterns. Only what happens with the value it hands back actually differs.

That single distinction runs through nearly every section below and is genuinely worth internalizing before moving on to the specific mechanics.

---

## 2. Two Genuinely Different Async Patterns

Not calling get does not automatically mean not caring about the outcome at all. Two sub patterns exist here and confusing them is a genuine source of real production risk.

![send called with the returned future never inspected meaning any eventual failure is simply discarded with zero visibility](../images/kafka-a-to-z-asynchronous-send/1789192160539-137599335.png)

*This is pure fire and forget. No mechanism anywhere in this code path ever learns whether the record actually succeeded.*

Pure fire and forget calls send and does nothing else at all. No get. No callback. The returned future sits there unused and any eventual failure vanishes completely with nothing in the application ever noticing it happened.

The recommended alternative registers a callback right there in the send call itself. This keeps the calling thread just as free as pure fire and forget while still guaranteeing something in the code actually learns the eventual outcome once it is known.

Reaching for this recommended alternative by default and reserving pure fire and forget only for a deliberately identified case is a sound general habit to build into any new producer code from the very start.

![send called with a callback registered where the calling thread continues immediately while the callback fires later reporting success or failure](../images/kafka-a-to-z-asynchronous-send/1789192160915-735871334.png)

*This pattern keeps all of pure fire and forget's throughput benefit while closing the visibility gap that makes pure fire and forget genuinely risky.*

---

## 3. The Real Throughput Benefit This Pattern Unlocks

Not blocking after send is exactly what lets the producer batching topic's entire design actually do its job the way it was intended to.

![Many records sent back to back with no waiting in between letting batches fill completely and producing high overall throughput](../images/kafka-a-to-z-asynchronous-send/1789192161008-457911004.png)

*This is the direct mirror of synchronous send's own throughput cost diagram. The same mechanism that hurt throughput there is exactly what helps it here.*

A loop calling send repeatedly without ever waiting on the previous call's result lets the accumulator genuinely fill batches under batch.size and linger.ms as those settings were actually designed to work rather than being starved one record at a time the way synchronous send's tight loop forces.

This is exactly why the fix for synchronous send's anti pattern the previous topic already covered was simply removing the get call from the loop. Nothing else about the code needs to change for throughput to recover dramatically.

Teams that make this exact one line change often see the largest single throughput improvement they will ever get from tuning a producer purely because it stops actively fighting the batching mechanism already built to help it.

This single fact alone is worth remembering above nearly everything else in this topic since it explains the majority of real throughput problems teams actually encounter with a Kafka producer in practice.

---

## 4. Why Pure Fire And Forget Is Genuinely Risky

The danger with pure fire and forget is not that failures happen more often under this pattern. It is that when a failure does happen absolutely nothing in the application ever finds out about it.

A record that fails every retry and is ultimately dropped produces no exception anywhere in application code. No log line. No metric increment. Nothing at all since nothing ever actually looked at the future or registered a callback to be told.

This makes pure fire and forget one of the quietest possible ways to lose real data. A system can run for months silently dropping a small percentage of messages with every dashboard looking perfectly healthy the entire time.

This kind of quiet loss is often discovered accidentally during an unrelated investigation rather than through any deliberate monitoring which is exactly why the fits well section below draws such a clear line around when this pattern is actually appropriate.

> **Pure fire and forget is almost never actually the intended choice**
> 
> Most real occurrences of pure fire and forget in production code are accidental rather than deliberate. A developer simply never got around to adding a callback rather than genuinely deciding this specific data was safe to silently lose. Treating pure fire and forget as a deliberate choice worth actually documenting rather than a default that happens by omission catches this exact mistake.

---

## 5. Where Pure Fire And Forget Genuinely Fits

None of this means pure fire and forget is always wrong. It is the right deliberate choice for a genuinely narrow category of data worth naming clearly.

![Pure fire and forget fitting high volume metrics non critical debug logs and data where an occasional loss is truly acceptable](../images/kafka-a-to-z-asynchronous-send/1789192161136-977456673.png)

*Every one of these shares one honest trait. Losing an occasional individual record genuinely does not matter to anyone.*

High volume metrics feeding an aggregated dashboard rarely suffer from losing an occasional individual data point since the aggregate picture stays accurate even with a small amount of genuine gaps.

Non critical debug logging produced purely for optional troubleshooting is another reasonable fit since the entire point of this data is convenience rather than a guarantee anyone actually depends on for a real decision.

The deciding question is always the same one offset management already raised for a different context. What actually happens if this specific message never arrives. If the honest answer is genuinely nothing pure fire and forget is a legitimate deliberate choice rather than an oversight.

Writing that honest answer down directly in code comments or design documentation next to a deliberate fire and forget call turns a silent assumption into something a future reader can actually verify rather than simply trust.

---

## 6. Backpressure Still Applies Even Here

A common misconception assumes not waiting on send removes all limits on how fast an application can produce. The producer architecture topic's backpressure mechanism still applies fully regardless of which calling pattern is actually used.

![Producing faster than brokers can absorb still filling up buffer.memory causing send itself to block or throw even without get or a callback ever being involved](../images/kafka-a-to-z-asynchronous-send/1789192161072-316777539.png)

*Backpressure lives inside send itself. Neither skipping get nor skipping a callback changes whether the underlying buffer can actually fill up.*

If an application calls send in a loop fast enough to genuinely outpace how quickly brokers can actually absorb data buffer.memory eventually fills regardless of whether anything downstream is waiting on a future or a callback at all.

This means even a pure fire and forget loop can still block on send itself once max.block.ms is reached. This is exactly the same backpressure the producer architecture topic already described. Async sending changes when you learn about a result. It never removes this specific limit entirely.

Recognizing this specific behavior avoids a confusing moment where a supposedly non blocking producer suddenly appears to hang. This is exactly what a buffer full backpressure event actually looks like from the outside.

---

## 7. Combining Asynchronous Send With A Periodic Flush

A pattern worth naming directly sits between pure fire and forget and constant per message confirmation. Sending many records without waiting then calling flush once on a schedule rather than after every single record.

This approach still gets the full batching benefit of not waiting between individual sends while still giving an application a periodic checkpoint confirming everything sent so far has genuinely been delivered before moving on to whatever comes next.

A batch processing job that reads a large file and produces one record per line is a natural fit for this pattern. It sends every line without blocking then calls flush once at the very end confirming the entire file was delivered successfully before reporting the job complete.

This periodic flush pattern effectively gives a bulk operation the same all or nothing confidence as calling get per record while paying almost none of the throughput cost that calling get per record actually carries.

---

## 8. How Async Send Interacts With Application Shutdown

A subtle risk with asynchronous sending shows up specifically during application shutdown. Records still sitting in the accumulator need a genuine chance to actually leave before the process exits.

An application that simply exits immediately after its last async send call risks losing whatever records were still buffered and not yet handed off to a broker since nothing forced those records to actually leave before the process itself terminated.

Calling flush or close deliberately during a clean shutdown sequence (exactly the pattern the KafkaProducer topic already recommended) closes this specific gap by giving the Sender thread a real chance to finish its work before the application actually stops running.

Skipping this step is a genuinely easy mistake to make since an application without it usually works fine during ordinary testing where shutdown rarely happens under real production load with genuinely buffered records still waiting.

---

## 9. A Worked Example Choosing The Right Pattern

A service ingesting a high volume clickstream produces one event per user interaction and needs to decide deliberately between pure fire and forget and async with a callback.

Given the genuine volume involved and the fact that losing an occasional click event has no real business consequence the team deliberately chooses pure fire and forget for this specific data after explicitly documenting that decision.

That same service also produces a separate much lower volume stream recording completed purchases where losing even one record has a genuine real business cost. This stream uses async send paired with a callback that alerts on any failure immediately.

Both streams share the exact same producer instance and never block the calling thread at all. The only difference between them is whether anything actually looks at the eventual outcome decided deliberately per stream based on what that specific data actually needs.

---

## 10. Testing Code Built Around Asynchronous Send

Testing async send code well requires deliberately waiting for the async work to actually complete before asserting on the outcome rather than checking immediately after the send call returns.

A test that asserts right after calling send without waiting for a callback to fire or a future to resolve is checking a state that has not actually happened yet. This is a classic timing bug that produces flaky intermittent test failures rather than a reliable clear signal.

Most mock producer implementations complete their futures synchronously during the test itself which sidesteps this entire timing problem letting a test written against pure fire and forget code still assert reliably on what was actually sent.

---

## 11. Common Asynchronous Send Mistakes

- Using pure fire and forget by accident rather than as a deliberate documented decision for genuinely low value data
- Assuming async sending removes backpressure entirely rather than simply changing when a result becomes known
- Never distinguishing which specific data streams genuinely tolerate silent loss from which ones genuinely do not
- Treating the absence of any visible error as proof that async sending is working correctly rather than as a genuine blind spot

Every one of these traces back to treating asynchronous sending as simply the fast option without asking what specifically gets given up in exchange for that speed.

Adding an explicit reminder to a code review checklist asking whether a new send call registers a callback or is deliberately fire and forget catches most of these mistakes before they ever reach production.

---

## 12. Quick Answers To The First Questions

#### 1. Is async send with a callback ever slower than pure fire and forget

The overhead of the callback mechanism itself is negligible. Any real slowdown a team observes almost always traces back to slow logic actually running inside the callback rather than the mechanism of registering one at all.

#### 2. Can a producer mix pure fire and forget and callback based sending on the same instance

Yes. This choice is made per individual send call rather than per producer instance. This is exactly what the worked example in this topic already demonstrated across two genuinely different data streams sharing one producer.

#### 3. Does pure fire and forget still respect max.in.flight.requests.per.connection

Yes. That setting governs the underlying network layer entirely independently of which calling pattern application code happens to use exactly as the producer architecture topic already established about that specific layer.

#### 4. Does the periodic flush pattern still work correctly if the application crashes mid batch

No stronger guarantee applies here than pure fire and forget's own limits. Anything still buffered and not yet acknowledged at the moment of a crash is genuinely at risk regardless of how the surrounding flush schedule was structured.

#### 5. Should a team ever retrofit callbacks onto existing pure fire and forget code

Usually yes once a team recognizes the data actually matters more than originally assumed. This is a low risk low cost change since it only adds visibility without altering any of the underlying delivery behavior itself.

#### 6. Does registering a callback slow down the calling thread waiting for send to return

No. Registering a callback is itself a fast synchronous step that simply attaches a reference for later. The actual callback invocation happens afterward on the Sender thread once a real result is known.

#### 7. Does async send ever guarantee delivery order differently than sync send

No. Ordering behavior comes entirely from partitioning key choice and idempotence settings already covered in earlier topics completely independent of whether the calling code happens to block on get or not.

#### 8. Does calling flush periodically remove the throughput benefit of not calling get per record

No if done at a reasonable interval. Batching still happens fully between flush calls. Only the moment flush itself runs briefly waits for outstanding work to finish which is a small occasional cost rather than a per message one.

#### 9. Is there a way to know how much data pure fire and forget has silently lost over time

Only indirectly typically by comparing a producer side count of attempted sends against a consumer side count of actually received messages. Without a callback there is no direct mechanism reporting individual failures as they actually happen.

---

**Key Takeaways**

- Asynchronous send splits into pure fire and forget with no callback at all and the recommended pattern of async send paired with a callback.
- Not blocking after send is exactly what lets a producer's batching settings actually do their job unlocking the real throughput synchronous send's tight loop pattern destroys.
- Pure fire and forget makes a genuine failure completely invisible to the application. That is what makes it risky rather than the failure rate itself changing.
- Pure fire and forget is a legitimate deliberate choice specifically for data where losing an occasional record genuinely has no real consequence.
- Backpressure through buffer.memory still applies fully under asynchronous sending. It only changes when a result becomes known and never removes this underlying limit.
- The right choice between pure fire and forget and callback based sending is made per data stream based on what actually happens if a specific message never arrives.
- Retrofitting a callback onto existing pure fire and forget code is a low risk way to add real visibility without changing any underlying delivery behavior.
- Asynchronous sending never changes ordering or delivery guarantees on its own. Those come entirely from partitioning key choice and idempotence settings covered in earlier topics.

