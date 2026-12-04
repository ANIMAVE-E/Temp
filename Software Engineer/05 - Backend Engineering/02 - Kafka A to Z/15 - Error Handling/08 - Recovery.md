# Recovery

*Kafka A to Z › Error Handling*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-15-error-handling/kafka-a-to-z-recovery

Recovery is what actually happens once Retry handling and Backoff have both run their course and a record still has not succeeded. What choices does a team actually have at this final point.

Several. Log the failure and move on. Alert someone. Store the record somewhere for later review. Publish it to a dedicated topic. This topic covers all of these paths and how a team wires the right one in.

This is the eighth topic in Module 15. Record-level error handling closes the Module right after this one and narrows recovery down to the per record case inside a failing batch.

---

## 1. Where Recovery Sits In The Whole Failure Path

Once maxAttempts or maxElapsedTime is finally reached the record stops retrying entirely and control passes to whatever recoverer a team has configured on DefaultErrorHandler.

![Retries exhausted branching into log only or alerting or publishing to a dead letter topic or storing in a failed records table](../images/kafka-a-to-z-recovery/1790440026467-267618514.png)

*None of these four options are mutually exclusive. A real production recoverer often does more than one of them in sequence rather than picking just a single action.*

---

## 2. The ConsumerRecordRecoverer Interface

A custom recoverer implements a single method receiving the failed ConsumerRecord itself alongside the exception that ultimately caused every attempt to fail.

![The failed ConsumerRecord and its exception both flowing into ConsumerRecordRecoverer's accept method where custom recovery logic runs once](../images/kafka-a-to-z-recovery/1790440027009-594461170.png)

*Having the original record available inside this method matters. A recoverer can inspect the key and the value and every header exactly as they existed when the failure happened.*

> 💡 **Think**
> 
> A recoverer implementation throws its own exception while trying to log a failed record. What happens to that record afterward.

The framework generally still advances past the record even if the recoverer itself misbehaves since the retry cycle has already been fully exhausted at that point. A recoverer should still be written defensively to avoid this scenario entirely.

---

## 3. The Simplest Option Logging Only

DefaultErrorHandler falls back to a logging recoverer if nothing else is configured and this simply writes the failure to the application log without taking any further action.

This is rarely enough on its own for production traffic since a logged failure that nobody reads is functionally the same as data quietly disappearing.

---

## 4. Publishing To A Dead Letter Topic

Spring Kafka ships DeadLetterPublishingRecoverer as a ready made implementation that republishes a failed record onto a separate topic rather than discarding it.

![A failed record from the orders topic being published by DeadLetterPublishingRecoverer onto an orders DLT topic for later reprocessing](../images/kafka-a-to-z-recovery/1790440027139-918698933.png)

*Module 16 goes deep into exactly this dead letter topic pattern including how a team reprocesses records from it later. This topic only previews the mechanism as one available recovery option.*

---

## 5. Chaining Several Recovery Actions Together

A custom recoverer implementation can perform several steps inside the same method body since the interface places no restriction on doing just one thing.

![A custom recoverer logging a structured error then incrementing a failure metric then publishing to a dead letter topic in sequence](../images/kafka-a-to-z-recovery/1790440027250-807987182.png)

*This chained pattern is common in production. Logging alone helps debugging. A metric helps monitoring notice a spike. A dead letter topic preserves the actual data for reprocessing later.*

---

## 6. Storing Failed Records For Manual Review

Some teams write a failed record into a database table instead of or alongside a dead letter topic. This gives a support team a queryable view of exactly what failed and why.

This approach trades the replay convenience a dead letter topic naturally offers for the richer querying and reporting a relational table typically supports.

---

## 7. Alerting As Part Of Recovery

A recoverer can trigger a notification to an on call channel the moment a record genuinely exhausts every retry attempt rather than waiting for someone to notice a rising metric later.

Alerting on every single failure can become noisy fast on a busy topic so many teams alert only once a failure rate crosses some threshold rather than on each individual occurrence.

---

## 8. Recovery And Idempotency Downstream

Retry handling already stressed idempotency as the safety net beneath repeated attempts. That same discipline matters again once a record moves into recovery especially if it later gets reprocessed from a dead letter topic.

A recoverer that republishes a record for reprocessing should assume that record might eventually be processed more than once and design the downstream logic accordingly.

---

## 9. Recovery Metrics Worth Tracking

A recovery invocation counter tagged by topic tells a team exactly which topics are producing genuinely unrecoverable failures over time rather than treating every failure as a single undifferentiated number.

Watching this metric trend upward over several days often surfaces a slow degrading upstream issue long before anyone notices it through manual log review.

---

## 10. Recovery And Compliance Requirements

Some domains require every failed record to be retained for audit purposes regardless of what other recovery action a team takes on top of that requirement.

A recoverer built with this constraint in mind should treat durable storage as a mandatory step rather than an optional nice to have layered on afterward.

---

## 11. Configuring A Recoverer On DefaultErrorHandler

A custom ConsumerRecordRecoverer instance passes directly into DefaultErrorHandler's constructor alongside whatever BackOff shape Backoff's topic already covered.

Different listeners can each be wired with an entirely different recoverer since every containerFactory bean owns its own independent DefaultErrorHandler configuration.

---

## 12. Recovery Behavior Across Multiple Listener Instances

Each running application instance handles recovery independently for the partitions it currently owns so a failure on one instance never blocks or interferes with recovery happening on a different instance.

A dead letter topic naturally aggregates failures from every instance into one place and this makes it a convenient single location for reviewing failures across the whole deployment rather than checking each instance's logs separately.

---

## 13. Deciding When A Simpler Recoverer Is Actually Enough

Not every listener needs the full chained logging plus alerting plus dead letter topic treatment. A low volume internal tool might genuinely be fine with just a clear log line and nothing more.

Matching recovery complexity to how much a specific data stream actually matters avoids over engineering a recoverer for a listener where a lost record has almost no real consequence.

---

## 14. Testing A Custom Recoverer In Isolation

A focused unit test can construct a fake failed ConsumerRecord and a fake exception and call a recoverer's accept method directly without needing a running broker or a full retry cycle at all.

This isolated testing style confirms the recovery logic itself works correctly separate from whether the retry loop leading up to it behaves as expected.

---

## 15. A Realistic Order Event Example

Picking the order event example back up handleOrderEvent's custom recoverer now logs the failed order and sends an alert and publishes the order onto orders.DLT for later review once retries are exhausted.

![handleOrderEvent's retries exhausted with a custom recoverer logging the failure and alerting on call and publishing the order to orders.DLT](../images/kafka-a-to-z-recovery/1790440027359-207428582.png)

*This gives the team both immediate visibility through the alert and a durable record of the failure sitting on the dead letter topic that Module 16 will show how to reprocess.*

---

## 16. Reprocessing Recovered Records Later

A record sitting on a dead letter topic or inside a failed records table is not gone forever. A team can build a separate process that reads it back and retries the original operation once the underlying issue is fixed.

Module 16 covers exactly this reprocessing step in depth and closes the loop this topic only opens by getting the failed record safely out of the main pipeline first.

---

## 17. Common Mistakes With Recovery

Relying on the default logging recoverer in production without ever reviewing those logs effectively means failed records simply vanish from anyone's attention.

Publishing to a dead letter topic without a plan for actually reprocessing it eventually just moves the failure somewhere else without ever truly resolving it.

Writing a recoverer that itself can throw an unhandled exception risks losing visibility into the very failure the recoverer exists to capture.

---

## 18. Where This Fits In The Bigger Picture

Retry handling counted the attempts. Backoff shaped the wait between them. Recovery is the final step deciding what happens once that whole cycle has genuinely run its course.

Record-level error handling closes the Module by applying this same recovery thinking to a single record failing inside an otherwise successful batch.

---

## 19. A Quick Recap

Recovery runs once retries are exhausted and a team can log only or alert or publish to a dead letter topic or store for manual review or chain several of these together inside one custom recoverer.

DeadLetterPublishingRecoverer is the built in option worth knowing about even though Module 16 covers the full dead letter topic pattern in much greater depth.

---

## 20. Common Questions

#### 1. Can A Recoverer Modify The Record Before Publishing It Elsewhere

Yes a custom recoverer can transform the record however it needs to before publishing. It might for example add a header noting the original failure reason.

#### 2. Does DeadLetterPublishingRecoverer Require Any Special Topic Naming Convention

By default it appends DLT to the original topic name though this naming can be customized when constructing the recoverer if a team prefers a different convention.

#### 3. Is Recovery Only Relevant For Consumer Side Failures

Yes this specific mechanism applies to consumer side processing failures. Producer errors already covered how the sending side handles its own separate failure scenarios.

#### 4. Can A Recoverer Access The Original Headers On A Failed Record

Yes the full ConsumerRecord passed into the recoverer includes every header exactly as Headers already described them appearing on the original message.

#### 5. Does Configuring A Custom Recoverer Disable The Default Logging Behavior

Yes providing a custom recoverer replaces the default logging behavior entirely so a team wanting both should explicitly include logging inside its own custom implementation.

#### 6. Can A Recoverer Route Different Exception Types To Different Actions

Yes since the recoverer receives the exception directly it can branch on its type and send a validation failure one way while sending a genuine outage a completely different way.

#### 7. Is There A Risk In Publishing Sensitive Data To A Dead Letter Topic

Yes a team should apply the same access controls and retention rules to a dead letter topic that it applies to the original topic since the same sensitive fields usually travel along with the record.

---

Recovery is the final decision point once retries genuinely run out and getting it right often matters as much as the retry logic leading up to it. Record-level error handling now closes the Module by applying this same thinking inside a failing batch.

Consumer errors opened this Module by naming the categories a listener can face. Recovery answers what a team actually does once every earlier defense in that chain has been exhausted for a single record.

