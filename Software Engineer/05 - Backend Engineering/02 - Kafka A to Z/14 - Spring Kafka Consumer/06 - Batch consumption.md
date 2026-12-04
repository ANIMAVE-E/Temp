# Batch consumption

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-batch-consumption

Batch consumption switches a listener method from receiving one record at a time to receiving an entire poll batch in one call. What actually changes about the method itself. Its parameter type turns from a single value into a List and every design decision this topic covers follows directly from that one change.

@KafkaListener's own topic already flagged this exact scenario as belonging to this Module and max.poll.records back in Module 10 already explained the property controlling how large that batch can actually get.

This is the sixth topic in Module 14. Record consumption comes right after this one and zooms back into the single record case this topic temporarily sets aside.

---

## 1. A First Look At What Changes

Nothing about the topic subscription or the broker connection changes at all when switching to batch mode. Only how records get grouped and handed to the method actually differs.

---

## 2. Turning On Batch Mode

Setting spring.kafka.listener.type to batch changes a listener method's expected parameter shape from a single value to a List of that same type.

![batch-listener set to true changing the method parameter to a List of ConsumerRecord with one invocation happening per whole batch rather than per record](../images/kafka-a-to-z-batch-consumption/1790005230164-139166874.png)

*Every record from one poll cycle arrives together in a single method call rather than triggering separate invocations and fundamentally changes how the method actually processes its input.*

A method that was written for a single value needs its signature updated to accept a List before this switch works. This is not an optional configuration flag layered on top of an unchanged method.

---

## 3. Watching A Batch Invocation End To End

Following one poll cycle through a batch listener shows exactly how many records arrive together and how the commit decision applies to all of them.

![The broker returning ten records from one poll then the container invoking the listener method once with the full list then the method processing every record in that list then the method acknowledging the whole batch at once](../images/kafka-a-to-z-batch-consumption/1790005230492-828729560.png)

*This single acknowledgment covering every record in the batch is the key tradeoff Batch consumption introduces compared to Manual acknowledgement's own per-record granularity.*

> 💡 **Think**
> 
> A batch of ten records arrives and a listener method successfully processes the first nine but throws an exception on the tenth. Does the batch acknowledge partially for the nine successful records.

No not by default. A thrown exception anywhere during batch processing typically leaves the entire batch unacknowledged so even the nine already successfully processed records get redelivered on the next attempt.

---

## 4. The Partial Failure Problem

Batch consumption's single biggest design challenge is deciding what happens when only some records in a batch actually fail rather than the whole batch failing together.

![Record five of ten failing and branching into a whole batch approach where the entire batch gets redelivered and a per record recovery approach where only record five gets redelivered](../images/kafka-a-to-z-batch-consumption/1790005230617-76922165.png)

*Spring Kafka's batch error handling supports identifying exactly which record within a batch caused a failure and allows a configured recovery strategy to redeliver only that specific record rather than the entire batch.*

Module 15's dedicated Error Handling module goes much deeper into configuring this kind of partial batch recovery than this introductory coverage needs to.

---

## 5. A Note On Batch Listener Method Shape

A batch listener method can still accept a plain List of the deserialized value type rather than a List of ConsumerRecord when the extra per-record metadata is not actually needed.

---

## 6. Controlling Batch Size

max.poll.records already covered back in Module 10 directly controls the upper bound on how many records can arrive in a single batch.

![max.poll.records setting an upper bound on batch size per poll with the actual batch sometimes coming back smaller depending on what is actually available](../images/kafka-a-to-z-batch-consumption/1790005230742-703336889.png)

*A batch rarely arrives at exactly max.poll.records every single time. The broker returns whatever records are actually available up to that ceiling so batch size naturally varies with traffic.*

---

## 7. A Short Word On Method Complexity

A batch listener method handling several distinct outcomes per record tends to grow long quickly. Extracting a small private helper method for per-record logic keeps the overall method readable.

---

## 8. Why Batch Processing Improves Throughput

Processing ten records inside one method call often costs far less overhead than ten separate method invocations especially when a shared expensive operation like a single bulk database insert replaces ten individual ones.

This throughput gain is the entire reason batch consumption exists. A team not actually benefiting from batching this way should stick with the simpler single record model instead.

---

## 9. Batch Consumption And Manual Acknowledgment Together

Batch mode combined with manual acknowledgment lets a listener explicitly decide when the whole batch counts as done and follows the exact same outcome based discipline Manual acknowledgement already established for a single record.

A batch aware Acknowledgment still exposes acknowledge and nack. Only now those calls apply to the entire batch as one unit rather than one record at a time.

---

## 10. A Realistic Order Event Example

Picking the order event example back up a batch aware handleOrderEventBatch method receives a List of order records and performs one single bulk database insert rather than ten separate save calls.

![handleOrderEventBatch receiving a List of order records and performing a single bulk database insert for the whole batch](../images/kafka-a-to-z-batch-consumption/1790005230815-315862413.png)

*This bulk insert pattern is exactly the kind of throughput win batch consumption exists for and trades per-record granularity for meaningfully better database performance under real load.*

---

## 11. Batch Size Versus Processing Time Tradeoff

A larger max.poll.records value reduces the number of poll round trips but increases the time a single invocation takes to finish and this matters when session.timeout.ms limits how long a container can go between polls.

> 💡 **Think**
> 
> A team sets max.poll.records very high and notices occasional unexpected rebalances during heavy traffic. What is a likely cause worth checking first.

The batch is probably taking too long to process relative to session.timeout.ms and this causes the broker to assume that consumer instance has failed. Lowering the batch size or raising the timeout both address this directly.

---

## 12. Batch Consumption With Filtering

A batch listener can filter out uninteresting records at the very start of the method body before doing any real work and avoid wasted processing on records the application does not actually care about.

This filtering happens entirely in application code since Spring Kafka itself delivers the full batch exactly as received from the broker without any built in filtering step.

---

## 13. Testing Batch Consumption

The embedded broker testing support Spring Kafka introduction described lets a test send several records at once and confirm they all arrive together in one method invocation as a List.

A test specifically simulating a partial failure where one record fails among several successful ones is worth writing explicitly since this scenario is exactly where batch consumption gets genuinely tricky.

---

## 14. Batch Consumption And Ordering Within The Batch

Records inside one batch still preserve their original per-partition order since a batch is simply the same ordered stream Message ordering already described only delivered together rather than one at a time.

A team processing a batch sequentially in a plain loop naturally respects this ordering. Processing records in parallel within the batch would break that guarantee and needs careful thought before doing so.

---

## 15. Combining Batch Consumption With Batch Sending

A listener consuming a batch of order events and then producing one downstream event per order can reuse everything Async callbacks already covered for the actual sends since each individual send inside the loop is still an ordinary single record operation.

> 💡 **Think**
> 
> A batch listener consumes ten records and sends ten downstream events in response inside a simple for loop. Does this downstream sending need to be batch aware on the producing side too.

No. KafkaTemplate.send already batches internally at the producer level through batch.size and linger.ms regardless of how the calling code happens to be structured. The listener side batching and the producer side batching are two entirely separate mechanisms.

---

## 16. Choosing Batch Mode Deliberately

A team should reach for batch consumption only after confirming a real bottleneck exists in per-record processing rather than adopting it upfront on the assumption that batching is always faster.

A simple listener doing lightweight work per record such as updating a single cached value often sees no meaningful benefit from batching and only gains extra complexity for no real gain.

---

## 17. Batch Consumption And Monitoring

Consumer lag metrics still apply the same way to a batch listener as to a single record one though a team should expect lag to move in larger discrete jumps rather than smoothly since offsets commit per batch rather than per record.

---

## 18. Common Mistakes With Batch Consumption

Switching to batch mode without actually changing the processing logic to take advantage of batching such as still looping and calling a single-record database method per item gives up the throughput benefit entirely.

Assuming a partial failure automatically means only the failed record gets redelivered without configuring recovery explicitly is a common misunderstanding of the default all-or-nothing behavior.

Setting max.poll.records unreasonably high without considering memory usage can strain an application processing very large or complex records in one batch.

---

## 19. Where This Fits In The Bigger Picture

Listener container's own poll loop diagram already showed one dispatch step per poll cycle. Batch consumption is the choice that decides whether that single dispatch delivers one record or the whole cycle's worth at once.

Manual acknowledgement's own per-record discipline still applies conceptually here just scoped to the entire batch as one unit rather than one record at a time.

---

## 20. A Quick Recap

Batch consumption trades per-record processing for a List parameter carrying an entire poll batch at once and unlocks real throughput gains for operations like bulk database writes. The tradeoff is a harder partial failure story that needs deliberate recovery configuration to handle well.

Record consumption comes up next and returns focus to the single record case and covers exactly what a ConsumerRecord actually exposes to a listener method.

---

## 21. Common Questions

#### 1. Can A Listener Switch Between Batch And Single Record Mode At Runtime

No this is a startup time configuration decision tied to the containerFactory a listener uses rather than something toggled dynamically while running.

#### 2. Does Batch Mode Change How Deserialization Works

No each record inside the batch still goes through the exact same deserializer configured in Consumer configuration. Only the delivery shape to the method itself changes.

#### 3. Is Batch Consumption Compatible With Multiple Listeners In One Class

Yes each listener method independently chooses batch or single record mode through its own containerFactory regardless of what other methods in the same class use.

#### 4. Does A Smaller Batch Ever Arrive Even When Plenty Of Data Is Available

Yes the poll timeout can return a smaller batch if the timeout elapses before max.poll.records worth of data becomes available even under heavy traffic.

#### 5. Can Batch Consumption Be Combined With Listener Concurrency

Yes multiple concurrent threads each independently poll and process their own batches and Listener concurrency's own dedicated topic covers exactly how that concurrency actually works.

#### 6. Does A Batch Listener Method Ever Receive An Empty List

No. The container only invokes a batch listener when at least one record is actually available so an empty list never reaches the method body.

---

Batch consumption is a deliberate throughput trade worth making only when the processing logic actually benefits from operating on many records at once. Record consumption now returns to the everyday single record case.

