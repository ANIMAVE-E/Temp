# Record-level error handling

*Kafka A to Z › Error Handling*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-15-error-handling/kafka-a-to-z-record-level-error-handling

Record-level error handling closes Module 15 by narrowing recovery down from the whole batch to just the single record that actually failed inside it. Why does this narrowing matter so much for a batch listener.

Batch consumption already flagged that an exception thrown while processing a batch fails the entire batch by default even if only one record out of many was the actual problem. This topic covers the mechanism that fixes exactly that.

This is the ninth and final topic in Module 15. Module 16 picks up right where Recovery left off and goes deep into the dead letter topic pattern this Module previewed several times.

---

## 1. The Whole Batch Problem Revisited

Without any special handling a batch listener throwing partway through processing forces the container to retry every record in that batch including the ones that already succeeded.

![A batch of ten records where record five fails and the default behavior retries the entire batch including records one through four that already succeeded](../images/kafka-a-to-z-record-level-error-handling/1790442181634-834054411.png)

*Reprocessing records that already succeeded is wasteful at best and genuinely dangerous at worst if that reprocessing is not fully idempotent on the downstream side.*

---

## 2. BatchListenerFailedException As The Fix

A batch listener can throw a BatchListenerFailedException carrying the index of the specific record that actually failed rather than letting a generic exception fail the whole batch indiscriminately.

![The listener throwing BatchListenerFailedException with index five while the container commits records one through four and only records five onward get retried](../images/kafka-a-to-z-record-level-error-handling/1790442182145-964901706.png)

*The container uses that index to commit everything before the failure point as genuinely done and only redelivers the failed record plus whatever came after it in the same batch.*

> 💡 **Think**
> 
> A batch listener processes ten records and record five fails. What happens to records six through ten under BatchListenerFailedException handling.

They get redelivered along with record five since the container only knows everything up to index five succeeded. Records after the failure point were never actually confirmed as processed in the first place.

---

## 3. Recovering Just The One Failed Record

Once record five specifically exhausts its own retry attempts the configured recoverer runs for that single record while the rest of the batch continues normally afterward.

![Record five going to the recoverer once its retries are exhausted while records six through ten continue processing normally](../images/kafka-a-to-z-record-level-error-handling/1790442182332-178461797.png)

*This is exactly the same recoverer mechanism Recovery already covered. Record-level error handling simply narrows which record actually reaches that recoverer.*

---

## 4. Comparing The Two Approaches Directly

Seeing whole batch retry and record level handling side by side makes the practical difference between them much easier to appreciate.

![Whole batch retry reprocessing nine already good records needlessly versus record level handling giving special treatment to only the one genuinely bad record](../images/kafka-a-to-z-record-level-error-handling/1790442182510-384516206.png)

*The difference grows with batch size. A batch of one hundred records with a single bad entry near the end wastes far more effort under whole batch retry than under record level handling.*

---

## 5. Enabling This Behavior On A Batch Listener

A batch listener method needs to explicitly catch its own per record processing exceptions and translate them into a BatchListenerFailedException with the correct index rather than letting the original exception propagate directly.

DefaultErrorHandler recognizes this specific exception type automatically and applies its index aware recovery logic without any additional configuration beyond what a single record listener already needs.

---

## 6. Getting The Index Right

The index passed into BatchListenerFailedException must match the position of the failed record within the current batch list exactly or the container commits the wrong set of records as done.

A common approach loops through the batch with an explicit counter and catches exceptions per record and throws BatchListenerFailedException with that counter's current value the moment a failure happens.

---

## 7. Interaction With Backoff And Retry Handling

The failed record identified by BatchListenerFailedException still goes through the exact same retry and backoff cycle Retry handling and Backoff already covered before ever reaching the recoverer.

Nothing about record level targeting changes how many attempts happen or how long the wait between them lasts. It only changes which records actually need to go through that cycle at all.

---

## 8. Combining This With A Custom Recoverer

A recoverer configured for record level handling receives just the single failed record rather than the whole batch so its logic can stay focused on that one record's key and value and headers.

This is a genuinely simpler recoverer to write compared to one that would otherwise need to inspect an entire batch to figure out which entry actually caused the original failure.

---

## 9. Performance Considerations At Scale

Record level targeting adds a small amount of bookkeeping overhead compared to letting an exception propagate freely. This cost is negligible next to the wasted reprocessing whole batch retry causes on a large batch.

A high throughput listener processing large batches benefits the most from this mechanism precisely because the potential waste from whole batch retry scales directly with batch size.

---

## 10. A Note On Manual Acknowledgment With Batches

Manual acknowledgement already covered acknowledging a whole batch at once. Record level error handling works alongside that same manual acknowledgment model without requiring a different acknowledgment approach.

---

## 11. Testing Record Level Recovery

A test can build a batch where one specific entry is deliberately malformed and assert that only that entry ends up at the recoverer while every other entry in the batch is confirmed processed.

This kind of test catches a common implementation mistake where the index passed into BatchListenerFailedException is off by one from the record that actually failed.

---

## 12. A Realistic Order Event Example

Picking the order event example back up a batch of order events now isolates one malformed order at index seven instead of failing the whole batch around it.

![A batch of order events where a malformed order at index seven triggers BatchListenerFailedException while orders zero through six stay committed and order seven gets retried then recovered](../images/kafka-a-to-z-record-level-error-handling/1790442182683-700408099.png)

*Every other order in that batch keeps moving through the pipeline normally. Only the one genuinely bad order goes through the retry and recovery cycle this entire Module has been building toward.*

---

## 13. Logging Differences Between The Two Approaches

A log line from record level handling names the exact failed record and its index while a log line from a generic whole batch failure often only names the batch itself without pointing at any specific entry.

This more precise logging noticeably speeds up debugging since an engineer investigating a failure does not need to manually scan the whole batch to find the actual culprit.

---

## 14. When Whole Batch Retry Is Still Acceptable

A batch where failures genuinely correlate across the whole group such as a shared malformed header affecting every record may not benefit much from record level targeting since most or all records would fail anyway.

Record level handling earns its complexity mainly on batches where failures are isolated to a small number of genuinely bad records rather than affecting the group as a whole.

---

## 15. A Closing Thought On Batch Design

A team designing a new batch listener from scratch should build in record level error handling from the very start rather than treating it as an afterthought added only after a real incident forces the issue.

---

## 16. Common Mistakes With Record Level Error Handling

Passing the wrong index into BatchListenerFailedException silently commits records that never actually succeeded or retries records that already did.

Assuming this mechanism eliminates the need for idempotent processing ignores that a redelivered record can still be processed more than once under ordinary at least once delivery.

Wrapping every possible exception in BatchListenerFailedException even for genuinely batch wide failures adds needless complexity where a simple whole batch retry would have worked just as well.

---

## 17. Where This Fits In The Bigger Picture

Batch consumption first raised the whole batch failure problem. Record-level error handling is where Module 15 finally resolves it using the same retry and recovery foundation built across every earlier topic.

Module 16 picks up from here and goes deep into the dead letter topic pattern that Recovery only previewed while covering both single record and batch scenarios together.

---

## 18. A Quick Recap

BatchListenerFailedException lets a batch listener report exactly which record failed by index so the container commits everything before it and only retries the failed record plus whatever followed.

This closes the whole batch retry gap Batch consumption first raised and reuses the same retry and backoff and recovery mechanisms this Module already built for single record listeners.

---

## 19. Module 15 Complete

Consumer errors and Producer errors surveyed what can actually go wrong. Exception handling gave the general decision framework. ErrorHandler and CommonErrorHandler covered the actual Spring Kafka interfaces. Retry handling and Backoff and Recovery covered the full automatic retry and recovery cycle. Record-level error handling closes the loop for batch listeners specifically.

Every forward pointer this Module carried from earlier topics has now been addressed in full. The running order event example has shown each concept applied to the same concrete scenario throughout.

---

## 20. Common Questions

#### 1. Does BatchListenerFailedException Work With A Manually Configured containerFactory

Yes as long as that containerFactory uses a DefaultErrorHandler or another CommonErrorHandler implementation aware of this specific exception type.

#### 2. Can A Single Batch Contain More Than One BatchListenerFailedException Across Retries

Yes if a second record also fails during a later attempt the listener throws a fresh BatchListenerFailedException with that record's own index at that point.

#### 3. Does Record Level Error Handling Apply To Single Record Listeners Too

No this mechanism is specific to batch listeners. A single record listener already isolates each record naturally since only one record exists per invocation.

#### 4. Is BatchListenerFailedException Part Of The Same Package As CommonErrorHandler

Yes it lives alongside the rest of the Spring Kafka listener error handling classes CommonErrorHandler's topic already introduced.

#### 5. Does This Mechanism Reduce The Value Of Idempotent Processing Logic

No idempotent processing still matters just as much since ordinary at least once delivery can still redeliver a record that already succeeded once.

#### 6. Can A Team Adopt Record Level Error Handling Gradually Across Listeners

Yes each batch listener can adopt this pattern independently and a team can migrate its highest value listeners first before touching lower priority ones.

#### 7. Does Record Level Error Handling Change How Batch Consumption's max.poll.records Setting Behaves

No max.poll.records still governs how many records arrive in each batch. This mechanism only changes what happens once one of those records fails.

#### 8. Should A Team Enable This On Every Batch Listener By Default

It depends on the listener. A listener handling many independent records benefits greatly while a listener whose records genuinely depend on each other may not gain much from the added complexity.

---

Record-level error handling gives a batch listener the same precision a single record listener already had and closes Module 15's arc from naming failures all the way through recovering from them cleanly. Module 16 continues from here with the dead letter topic pattern in full depth.

Nine topics started with naming what can go wrong and ended with a batch listener recovering from a single bad record without losing anything around it. That arc is the real takeaway to carry into Module 16.

