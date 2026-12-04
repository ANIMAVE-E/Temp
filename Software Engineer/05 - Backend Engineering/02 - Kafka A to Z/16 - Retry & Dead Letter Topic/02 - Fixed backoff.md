# Fixed backoff

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-fixed-backoff

Fixed backoff applies a constant wait to every stage in the retry topic chain Retry concept just introduced. How is this genuinely different from Module 15's FixedBackOff already covered inside DefaultErrorHandler.

The wait itself works the same way but where it lives is completely different. This delay governs the gap between retry topics in a non blocking chain rather than the gap between in place attempts on the same partition.

This is the second topic in Module 16. Exponential backoff comes right after this one and covers the growing delay alternative for the exact same retry topic chain.

---

## 1. The Same Wait At Every Stage

A fixed backoff configuration waits the identical amount of time between every retry topic stage regardless of how many stages a record has already passed through.

![A record moving through orders-retry-0 then orders-retry-1 then orders-retry-2 with an identical five second wait at every stage before finally landing on orders.DLT](../images/kafka-a-to-z-fixed-backoff/1790444106824-250484760.png)

*This predictability makes the total retry window easy to calculate. Multiplying the fixed wait by the number of configured stages gives the full duration a record spends retrying before reaching the dead letter topic.*

---

## 2. How The Delay Actually Gets Enforced

A retry topic's consumer does not simply sleep on arrival. It checks a due time header attached to the record and holds off processing until that time actually arrives.

![A record arriving on orders-retry-0 carrying a due time header while the consumer reads that header and pauses until the due time and finally invokes the listener](../images/kafka-a-to-z-fixed-backoff/1790444107270-553466512.png)

*This header based approach lets a single consumer thread manage many delayed records without needing to block on each one individually while waiting for its specific delay to pass.*

> 💡 **Think**
> 
> A record arrives on a retry topic with a due time already in the past because of a brief consumer restart. What happens next.

The consumer processes it right away since the due time has already passed. There is no minimum wait beyond the due time itself. It only guarantees processing will not happen before it.

---

## 3. Fixed Backoff Compared To What Comes Next

Fixed backoff keeps things simple by never changing the wait duration while Exponential backoff grows that wait at each successive stage instead. That topic comes right after this one.

![FixedBackOff for retry topics keeping the same wait at every stage versus ExponentialBackOff growing the wait at each stage covered next in this Module](../images/kafka-a-to-z-fixed-backoff/1790444107521-748019749.png)

*Choosing between the two here mirrors the same choice Module 15's Backoff topic already walked through just applied to a completely different delivery mechanism.*

---

## 4. Configuring Fixed Backoff On A Listener

Spring Kafka's @RetryableTopic annotation exposes a straightforward way to configure this without hand building the retry topic chain from scratch.

![The RetryableTopic annotation setting attempts for the number of tries and backoff for a fixed delay value while Spring Kafka creates the retry topics automatically](../images/kafka-a-to-z-fixed-backoff/1790444107695-312361537.png)

*This single annotation handles topic creation and consumer wiring and delay enforcement together. This is exactly the built in support Retry concept already previewed.*

---

## 5. Choosing The Right Fixed Interval

A short interval works well for dependencies that recover within seconds while a longer interval suits dependencies that typically need more time before a retry has any real chance of succeeding.

Setting the interval too short wastes retry topic stages on attempts that were never going to succeed yet. Setting it too long delays a record's eventual success far more than actually needed.

---

## 6. Fixed Backoff And Topic Naming

Spring Kafka names each retry topic stage using the original topic name plus a suffix that typically includes both the word retry and the stage number so the naming stays traceable back to its source.

A team can customize this naming pattern through the same annotation configuration though most teams stick with the default since it already reads clearly in a monitoring dashboard.

---

## 7. Interaction With Partition Count On Retry Topics

Each retry topic can be created with its own partition count independent of the main topic's partition count and most setups use a single partition since retry volume is usually far lower than main topic volume.

A single partition retry topic also keeps ordering simple for records that do end up needing to retry even though the original per key ordering guarantee is already broken once a record leaves the main topic.

---

## 8. Total Retry Window With Fixed Backoff

The total time a record can spend retrying equals the fixed interval multiplied by the number of configured attempts. This makes capacity planning around that window fairly straightforward.

A team wanting a two minute total retry window with four attempts would configure roughly a thirty second fixed interval to land close to that target.

---

## 9. Monitoring A Fixed Backoff Chain

Since every stage waits the same amount of time an unusually long delay showing up in monitoring almost always points to a consumer lag problem rather than the backoff configuration itself.

A team can compare the observed time a record actually spends on a stage against the configured fixed interval to spot exactly this kind of consumer lag quickly.

---

## 10. Comparing Fixed Backoff Costs Across Different Interval Choices

A very short fixed interval keeps records moving quickly through the chain but risks retrying before a dependency has genuinely recovered and wastes an attempt on each stage.

A very long fixed interval avoids that waste but leaves a record sitting unresolved for a much longer stretch. This may not fit a use case where timely resolution actually matters.

---

## 11. Fixed Backoff And Non Retryable Exceptions

The retryable versus non retryable exception classification CommonErrorHandler already introduced still applies here. A non retryable exception skips the retry topic chain entirely and heads straight to the dead letter topic.

---

## 12. Testing A Fixed Backoff Configuration

An integration test using an embedded broker can force a failure and measure the actual elapsed time before the record reaches the next retry topic stage.

Comparing that measured time against the configured fixed interval confirms the annotation or bean configuration is actually producing the delay a team expects.

---

## 13. A Realistic Order Event Example

Picking the order event example back up handleOrderEvent now uses a three second fixed backoff across its retry topic chain so every stage waits the same short interval.

![handleOrderEvent failing on the main orders topic while orders-retry-0 waits three seconds and orders-retry-1 waits three seconds and the order finally succeeds](../images/kafka-a-to-z-fixed-backoff/1790444107869-761214518.png)

*A short fixed interval like this fits a brief database blip well. A longer or growing delay would only add unnecessary wait time for a dependency that typically recovers within a few seconds.*

---

## 14. Fixed Backoff In A Multi Instance Deployment

Each running application instance enforces the same fixed interval independently since the due time header travels with the record itself rather than living in any single instance's memory.

A record can be picked up by a different instance than the one that originally published it and the delay still enforces correctly because the timing information rides along on the record.

---

## 15. Adjusting Fixed Backoff After Real Production Data

Watching how long a dependency actually takes to recover during a real incident is a far better guide to picking the fixed interval than any estimate made before the system has seen real traffic.

A team should revisit its chosen interval periodically as traffic patterns and downstream dependencies change over time rather than treating an initial choice as permanent.

---

## 16. Common Mistakes With Fixed Backoff

Picking a fixed interval far shorter than a dependency's real recovery time burns through every retry topic stage before the dependency ever actually has a chance to recover.

Copying a fixed interval value from an unrelated listener without checking whether it fits the new listener's own dependency often produces a mismatch nobody notices until an incident exposes it.

Assuming fixed backoff behaves identically to Module 15's in place FixedBackOff overlooks that this delay applies between separate topics rather than between attempts on the same partition.

---

## 17. A Note On Documentation For The Team

Recording why a specific fixed interval was chosen next to the @RetryableTopic annotation saves the next engineer from guessing whether the number was deliberate or simply copied from an example.

---

## 18. Where This Fits In The Bigger Picture

Retry concept introduced the non blocking retry topic chain. Fixed backoff is the simplest way to space out that chain's stages. Exponential backoff covers the growing alternative right after this.

---

## 19. A Final Note On Simplicity As A Feature

Fixed backoff earns its place in a real production system not by being clever but by being easy for anyone on the team to reason about at three in the morning during an incident.

---

## 20. A Quick Recap

Fixed backoff waits the same duration between every stage in a retry topic chain and enforces that wait through a due time header rather than a blocking sleep on the consumer thread.

The total retry window equals the fixed interval multiplied by the number of stages. @RetryableTopic offers a simple way to configure this without hand building the topic chain.

---

## 21. Common Questions

#### 1. Can Fixed Backoff Be Combined With A Dead Letter Topic

Yes a dead letter topic almost always sits at the end of the chain regardless of whether the stages before it use fixed or exponential backoff.

#### 2. Does Changing The Fixed Interval Require Recreating The Retry Topics

No the interval is a runtime configuration value read when processing a record. The underlying topics themselves do not need to change.

#### 3. Is Fixed Backoff A Good Default Choice For A New Listener

It is a reasonable starting point for dependencies with fairly predictable recovery times though Exponential backoff often suits less predictable dependencies better.

#### 4. Does The Due Time Header Survive A Broker Restart

Yes the header is stored as part of the record itself on the retry topic so it survives a broker restart exactly like any other message data.

#### 5. Can Different Listeners Use Different Fixed Intervals

Yes each listener configures its own @RetryableTopic settings independently so different listeners can use entirely different fixed intervals.

#### 6. Does A Retry Topic Consumer Need To Poll Continuously While Waiting For The Due Time

Yes the consumer keeps polling but simply defers processing any record whose due time has not arrived yet rather than blocking the whole poll loop.

#### 7. Can Fixed Backoff Coexist With Blocking Retry On The Same Application

Yes different listeners in the same application can independently choose blocking retry from Module 15 or non blocking fixed backoff from this Module.

#### 8. Does A Longer Fixed Interval Increase Storage Usage On The Retry Topic

Slightly since records sit on the retry topic longer before being consumed though this effect is usually small unless retry volume is unusually high.

---

Fixed backoff keeps a retry topic chain's spacing simple and predictable and suits dependencies with a fairly consistent recovery time. Exponential backoff now covers the growing alternative for less predictable cases.

Both approaches share the same underlying due time header mechanism this topic covered. Only the math behind that header's value actually changes between the two.

