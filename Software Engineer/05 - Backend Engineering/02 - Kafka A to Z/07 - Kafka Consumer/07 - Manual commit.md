# Manual commit

*Kafka A to Z › Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-7-kafka-consumer/kafka-a-to-z-manual-commit

Manual commit is the mode where an application explicitly tells Kafka when to save its reading progress rather than leaving that decision to a fixed timer. What is manual commit in plain terms. It is the deliberate choice to call commitSync or commitAsync only once the application actually knows processing has genuinely finished.

Auto commit already walked through the risk created by committing on a timer regardless of processing progress. This topic covers the alternative every team reaches for once that risk becomes unacceptable.

Nothing here introduces a new offset concept. It uses the exact same commitSync and commitAsync methods Consumer API already named just called deliberately rather than left to a background timer.

Reading this topic alongside Auto commit rather than in isolation makes the real contrast between the two approaches much clearer than reading either one alone.

---

## 1. Committing After Processing Rather Than On A Timer

The entire point of manual commit is moving the commit call to a specific place in the code right after processing has actually completed rather than whenever an interval happens to elapse.

![poll() returning records which the application fully processes before explicitly calling commitSync or commitAsync letting the offset advance only after processing is confirmed complete](../images/kafka-a-to-z-manual-commit/1789200538846-682112530.png)

*This single change in placement is what closes the exact data loss gap Auto commit spent considerable time explaining.*

Since the commit call happens after processing in the application's own code a crash before that call simply means the same records get reprocessed on restart rather than silently skipped.

This is the at least once guarantee Auto commit already introduced conceptually. It is now achieved deliberately through explicit placement rather than left to chance based on timer alignment.

This deliberate placement is the whole reason a team reaches for manual commit at all once auto commit's default timing becomes an unacceptable risk for a given workload.

---

## 2. commitSync Versus commitAsync

Consumer API already named both methods without covering their real tradeoffs. Here is the full picture of when each one actually fits.

![commitSync() blocking until the broker confirms and automatically retrying on failure compared to commitAsync() returning immediately with a callback reporting success or failure later](../images/kafka-a-to-z-manual-commit/1789200539193-233224970.png)

*Neither method is universally better. The right choice depends on whether an application can tolerate the blocking wait commitSync introduces.*

commitSync blocks the calling thread until the broker confirms the commit succeeded. It also automatically retries a retriable failure internally before finally giving up and throwing an exception.

commitAsync returns immediately without blocking. It reports success or failure later through an optional callback rather than making the calling thread wait for network confirmation.

> **commitAsync never automatically retries the way commitSync does**
> 
> This is a deliberate design choice worth understanding fully. The next section explains exactly why blind automatic retrying would actually be dangerous for commitAsync specifically.

---

## 3. Committing Specific Partitions

A commit call does not always need to cover every partition a consumer currently owns. Both methods accept an optional map specifying exactly which partitions and offsets to commit.

![commitSync called with a map of partition to offset committing only the specified partitions compared to commitSync called with no arguments committing all currently consumed offsets at once](../images/kafka-a-to-z-manual-commit/1789200539255-209021882.png)

*This flexibility matters for an application processing partitions at meaningfully different speeds. It lets an application commit progress on a fast partition without waiting on a slower one.*

Passing no arguments commits the current position for every partition the consumer has already returned records for since the last commit. This mirrors exactly what Auto commit's timer based commit covers all at once.

Passing an explicit map lets an application commit only specific partitions at a specific offset. This is useful for fine grained control when different partitions finish processing at genuinely different times.

---

## 4. The Real Risk Of Blindly Retrying commitAsync

The earlier note flagged this without explaining why. Here is the exact scenario that makes naive automatic retrying of a failed commitAsync call genuinely dangerous.

![A first commitAsync call failing while a second commitAsync call already in flight succeeds where blindly retrying the first failed call could overwrite the second call's result with a stale offset](../images/kafka-a-to-z-manual-commit/1789200539320-987544769.png)

*This ordering problem is subtle enough that it catches many teams off guard the first time they implement retry logic for commitAsync without understanding this risk.*

Because commitAsync calls do not block an application can issue several of them in quick succession. If an earlier one fails and a later one succeeds blindly retrying the earlier failed call could commit its older now stale offset after the newer correct one already landed.

The standard fix tracks a monotonically increasing sequence number alongside each commitAsync call and ignores a retry whose sequence number is older than the last successfully committed one. This avoids this exact overwrite.

---

## 5. The Hybrid Pattern Most Production Consumers Use

Given the real tradeoffs of each method most production consumers do not pick just one exclusively. They combine both deliberately for different parts of the consumer's lifecycle.

![The normal operation loop using commitAsync for speed while the shutdown sequence uses commitSync for one final guaranteed commit](../images/kafka-a-to-z-manual-commit/1789200539378-329689576.png)

*This hybrid approach gets the throughput benefit of commitAsync during normal operation while still guaranteeing a reliable final commit exactly when it matters most.*

During normal operation commitAsync's non blocking nature keeps the consuming loop fast since an occasional failed commit there gets naturally superseded by the next successful one shortly after.

During shutdown a final commitSync call guarantees the very last bit of progress is genuinely saved before the process exits since there is no future commit coming to compensate for a failure at that point.

---

## 6. Manual Commit And Multiple Partitions Revisited

The per partition commit ability described earlier becomes especially valuable once a consumer processes several partitions with genuinely different workloads or priorities.

An application could commit a critical high priority partition immediately after every single batch while committing a lower priority partition less frequently all through the same commit methods with different arguments.

This flexibility does not exist with auto commit at all since Auto commit already established that its automatic timer covers every assigned partition together as one unit rather than allowing this kind of per partition tuning.

---

## 7. Testing Manual Commit Logic

Commit placement is exactly the kind of logic worth verifying with a real test rather than trusting by inspection alone given how easy it is to accidentally commit too early.

Using MockConsumer already introduced back in Consumer API a test can simulate a processing failure partway through a batch and assert that no commit call happened for the unprocessed portion.

A second test simulating successful processing can assert the expected commit call actually happened with the correct offset. This confirms the commit placement logic works exactly as intended in both directions.

---

## 8. Common Manual Commit Mistakes

- Calling commitSync inside a tight per record loop and turning every single record into a blocking network round trip
- Blindly retrying a failed commitAsync call without any sequence number protection against overwriting a newer successful commit
- Committing before processing genuinely finishes and accidentally reintroducing the exact risk manual commit was meant to avoid
- Never using commitSync during shutdown and relying only on commitAsync's best effort callback for the final critical commit

Every one of these traces back to using the two commit methods without understanding the specific tradeoff each one was actually designed around.

Reviewing this list before writing manual commit logic for a new consumer catches most of these before they ever reach production.

A quick pairing session where one engineer walks another through exactly where each commit call sits relative to processing is often enough to catch a placement mistake before it ships.

---

## 9. Manual Commit And Idempotent Processing

Manual commit alone provides at least once delivery. This means the same record can genuinely be processed more than once if a crash happens right after processing but before the commit lands.

This means the actual processing logic itself should ideally be idempotent. Running it twice on the same record should produce the same end result as running it once rather than causing a duplicate side effect.

A simple example is an upsert style database write keyed by the record's own identifier rather than a plain insert. Running an upsert twice with the same data leaves the database in exactly the same state either way.

> 💡 **Does this mean manual commit alone provides exactly once processing**
> 
> No. Manual commit alone provides at least once delivery only. True exactly once processing requires combining this with idempotent processing logic on the consumer side or with Kafka's own transactional guarantees covered later in this course for workloads reading from one topic and writing to another.

---

## 10. Manual Commit And Monitoring

The same consumer lag concept Auto commit already introduced applies identically here. A consumer using manual commit still needs its committed offset watched relative to the latest available offset on each partition.

A consumer stuck failing to process a batch and therefore never reaching its commit call shows up as growing lag exactly the same way a slow auto commit consumer would.

This shared monitoring approach across both commit strategies is a useful reminder that lag reflects real consumption progress regardless of which mechanism actually advances the committed offset underneath.

A dashboard built once for this purpose therefore serves any consumer in a fleet equally well whether it happens to use auto commit or the manual approach this topic covers.

---

## 11. A Worked Example Building A Reliable Consumer

The order update consumer from the earlier Auto commit worked example now gets rebuilt properly using the hybrid pattern this topic just covered.

During its normal processing loop it calls commitAsync right after each batch is fully processed and durably written downstream. This keeps the loop fast without ever committing before processing finishes.

It tracks a simple increasing counter alongside each commitAsync call and ignores any retry callback reporting a counter lower than the last one it already saw succeed.

The team also writes their downstream database logic as idempotent upserts so any rare reprocessing caused by a crash between processing and committing produces no visible duplicate effect at all.

This combination of the hybrid commit pattern and idempotent processing gives the team a genuinely reliable consumer without needing the added complexity of full transactional guarantees for this particular workload.

In its shutdown hook it calls commitSync one final time before closing. This guarantees the very last processed batch's progress is genuinely saved even if the process exits immediately afterward.

This same shutdown hook pattern connects directly to the wakeup() mechanism KafkaConsumer already introduced. The Consumer shutdown topic later in this module ties this together into one complete reliable sequence.

---

## 12. Quick Answers To The First Questions

#### 1. Does manual commit require disabling enable.auto.commit

It should be disabled to avoid confusing overlapping behavior between the automatic timer and the explicit calls even though technically both could remain enabled at once.

#### 2. Can commitSync throw an exception even after its internal retries

Yes. If every retry attempt for a retriable failure is exhausted or if the failure is non retriable to begin with commitSync throws an exception the application must handle explicitly.

#### 3. Does commitAsync guarantee the commit eventually succeeds if the callback reports success

Yes for that specific call. A successful callback confirms the broker genuinely accepted that commit. The risk this topic covered only applies to blindly retrying a call that already failed.

#### 4. Is there a performance reason to prefer commitAsync during normal operation

Yes directly. Since it does not block the calling thread it avoids adding network round trip latency to every commit. This matters a great deal for a high throughput consuming loop.

#### 5. Does manual commit change how a rebalance affects a consumer

Not fundamentally. A rebalance still happens the same way Consumer architecture already described. Manual commit only changes when offsets get saved which affects how much gets reprocessed after a rebalance rather than whether one occurs.

#### 6. Should a callback passed to commitAsync ever do heavy work

No. Callback already covered that callbacks run on a shared thread on the producer side and the same caution applies here. A slow commitAsync callback can delay the consumer's own progress.

#### 7. Can manual commit be combined with manual partition assignment through assign()

Yes. Both commit methods work identically regardless of whether partitions came from subscribe() or assign() as long as a group.id exists for the commit to actually be stored against.

#### 8. Is manual commit strictly better than auto commit in every case

Not strictly since it adds real code complexity a simple low stakes pipeline may not need. Auto commit still fits genuinely low risk workloads well as Auto commit already covered in detail.

#### 9. Does manual commit require processing logic to be idempotent

Not strictly required but strongly recommended. Without idempotent processing the at least once guarantee manual commit provides can produce a visible duplicate side effect during the rare reprocessing scenario.

#### 10. Can commitAsync's callback be used to trigger application level retry logic

Yes. A failed commit reported through the callback can trigger custom retry logic guarded by the sequence number pattern this topic already covered rather than letting the failure pass silently.

#### 11. Does the hybrid pattern add meaningful complexity compared to using just one method

A small amount yes mainly the sequence number tracking for safe commitAsync retries and the explicit shutdown hook calling commitSync. Most teams find this complexity worthwhile given the reliability it buys.

---

**Key Takeaways**

- Manual commit places the commit call explicitly after processing finishes rather than leaving it to a fixed timer.
- commitSync blocks and automatically retries a retriable failure while commitAsync returns immediately and reports results through an optional callback.
- Both methods accept an optional map to commit only specific partitions rather than always committing everything at once.
- Blindly retrying a failed commitAsync call risks overwriting a newer successful commit with a stale offset unless guarded with a sequence number.
- Most production consumers use commitAsync during normal operation for speed and commitSync during shutdown for a guaranteed final commit.
- Calling commitSync inside a tight per record loop turns every record into a blocking network round trip and should be avoided.
- Manual commit does not change rebalance mechanics itself and only affects how much gets reprocessed afterward based on when the last commit landed.
- Auto commit still fits genuinely low stakes workloads so manual commit is a deliberate tradeoff rather than a universally correct default.

