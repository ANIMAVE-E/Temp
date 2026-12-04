# CommonErrorHandler

*Kafka A to Z › Error Handling*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-15-error-handling/kafka-a-to-z-commonerrorhandler

CommonErrorHandler is the modern Spring Kafka interface a team should actually reach for today and replaces the deprecated ErrorHandler this Module just covered. What specifically does it solve. One single interface that cleanly handles both single record listeners and batch listeners and closes exactly the limitation ErrorHandler already struggled with.

ErrorHandler's own topic already explained why Spring Kafka moved past that older design. This topic covers the actual interface that took its place and the built in implementation most teams end up using directly.

This is the fifth topic in Module 15. Retry handling comes right after this one and goes deeper into the automatic retry behavior CommonErrorHandler's default implementation already provides out of the box.

---

## 1. One Interface Covering Both Listener Types

CommonErrorHandler was designed from the start to work consistently whether a listener processes one record at a time or a whole batch together.

![CommonErrorHandler branching to cover both single record listeners and batch listeners through the same shared interface](../images/kafka-a-to-z-commonerrorhandler/1790185688259-194703923.png)

*This unified design is exactly what ErrorHandler's own topic already flagged as the gap the older interface never cleanly closed. A single implementation now covers both listener types without needing separate incompatible designs.*

---

## 2. The Actual Methods A Custom Implementation Overrides

CommonErrorHandler exposes different methods depending on whether the failure happened during single record processing or batch processing and the container calls the appropriate one automatically.

![The container calling handleOne on a single record failure and calling handleBatch on a batch failure with shared recovery logic running either way inside the same implementation](../images/kafka-a-to-z-commonerrorhandler/1790185688605-839323503.png)

*A team implementing this interface directly can share common logic such as logging format or alerting across both methods while still tailoring the actual recovery behavior to each specific scenario.*

> 💡 **Think**
> 
> A listener configured for batch consumption experiences a failure. Does the container ever call handleOne on a CommonErrorHandler configured for that same listener.

No. A batch mode listener's failures always route through the batch specific method. The single record method only applies to listeners actually configured for single record processing.

---

## 3. DefaultErrorHandler As The Built In Implementation

Most teams never write a CommonErrorHandler implementation entirely from scratch since Spring Kafka already ships DefaultErrorHandler as a ready to use implementation covering the most common needs.

![DefaultErrorHandler offering built in retry with backoff and a pluggable recoverer that runs once retries are exhausted](../images/kafka-a-to-z-commonerrorhandler/1790185688725-219694361.png)

*DefaultErrorHandler alone handles automatic retry with configurable delay between attempts. This is exactly the behavior Retry handling and Backoff cover in much greater depth right after this topic.*

---

## 4. Plugging In A Custom Recoverer

A ConsumerRecordRecoverer lets a team decide exactly what happens once DefaultErrorHandler's retries are genuinely exhausted rather than accepting whatever the framework's own default recovery behavior does.

![Retries exhausted triggering a ConsumerRecordRecoverer which can log only or route the failed record elsewhere](../images/kafka-a-to-z-commonerrorhandler/1790185688799-429136814.png)

*Recovery's own dedicated topic later in this Module goes much deeper into what a recoverer can actually do and includes the dead letter topic pattern Module 16 explores in full.*

---

## 5. A Short Summary Of The Migration Story

ErrorHandler served its purpose well for many years before its limitations around batch handling became clear enough to justify a cleaner replacement.

New Spring Kafka projects should reach for CommonErrorHandler and its DefaultErrorHandler implementation by default without ever needing to look at the old interface.

---

## 6. A Quick Checklist Before Wiring One Into A Container Factory

Decide first whether the goal is skip after retry or blocking retry before writing any recoverer code since that choice shapes everything downstream.

Confirm the exception types worth retrying are actually transient and not going to fail forever no matter how many attempts are made.

Pick a backoff shape that fits the downstream dependency being called and pair it with a recoverer that fits the team's monitoring setup.

---

## 7. Configuring DefaultErrorHandler Through A Bean

A DefaultErrorHandler bean gets wired into a containerFactory exactly the same way a custom ErrorHandler already was and keeps the migration path from the older interface genuinely simple.

A team migrating from ErrorHandler often finds this step is the easiest part of the whole migration since the containerFactory wiring pattern itself never actually changed between the two interfaces.

---

## 8. A Word On Reading Spring Kafka's Own Source

DefaultErrorHandler's own source code is reasonably approachable and reading it directly often clarifies an edge case faster than searching through scattered documentation or forum posts.

---

## 9. Distinguishing Retriable From Non Retriable Failures

DefaultErrorHandler can be configured to treat certain exception types as never worth retrying and immediately routes them to the recoverer instead of wasting time on attempts that will fail identically every time.

This maps directly onto the transient versus permanent error distinction Consumer errors already introduced and lets configuration reflect that distinction rather than leaving it to ad hoc logic scattered inside every listener.

---

## 10. A Realistic Order Event Example

Picking the order event example back up handleOrderEvent's failures now flow through a DefaultErrorHandler that retries automatically before finally calling a custom recoverer that logs and alerts once those retries are exhausted.

![handleOrderEvent failing and DefaultErrorHandler retrying with a custom recoverer logging and alerting once retries continue to fail](../images/kafka-a-to-z-commonerrorhandler/1790185688875-895511233.png)

*This replaces the simpler legacy OrderErrorHandler ErrorHandler's own topic already showed and gains automatic retry entirely for free without writing any custom retry loop by hand.*

---

## 11. A Note On Legacy Consumer Aware Handlers

ErrorHandler's own topic already mentioned a family of related deprecated variants aware of the consumer or the listener container. CommonErrorHandler consolidates all of those separate variants into a single interface without needing several parallel designs.

---

## 12. DefaultErrorHandler And Seek Behavior

Retrying a failed record internally relies on seeking the consumer back to the failed offset before attempting again and DefaultErrorHandler manages that mechanism automatically without the listener method needing any awareness of it.

That automatic seeking is exactly why a listener method never needs to manually reset its own position after a caught and retried failure since the framework already handles that positioning correctly on its own.

---

## 13. Testing CommonErrorHandler Behavior

The embedded broker testing support Spring Kafka introduction described lets a test confirm both the retry attempts actually happen and the recoverer actually fires once those attempts are exhausted.

A narrower unit test can exercise a custom recoverer directly with a manually built failed record and confirms its logic without needing a running broker or a full retry cycle at all.

---

## 14. CommonErrorHandler And Container Level Interceptors

Listener container already described container level interceptors running before or after every record dispatch. CommonErrorHandler operates at a slightly different point in that same pipeline since it reacts only once an exception has actually occurred.

A team can combine both freely and uses an interceptor for uniform cross cutting concerns while CommonErrorHandler handles specifically the failure path that interceptor never needs to touch.

---

## 15. Exception Classification In Practice

DefaultErrorHandler's exception classification typically treats deserialization failures as non retriable by default since retrying a malformed record produces the exact same failure every single time.

> 💡 **Think**
> 
> A team explicitly configures a network timeout exception as non retriable inside DefaultErrorHandler. Is this generally a good idea given what Consumer errors already established about transient failures.

Generally not a good idea. A network timeout is exactly the kind of transient error that legitimately benefits from a retry and classifying it as non retriable throws away recovery opportunities that would likely have succeeded.

---

## 16. Combining CommonErrorHandler With Manual Acknowledgment

A listener using manual acknowledgment still benefits from DefaultErrorHandler's automatic retry since the container itself manages the redelivery cycle independently of when the listener method eventually calls acknowledge.

This combination lets a team keep precise commit control at the method level while still getting automatic retry handling at the container level and the two concerns work together rather than conflicting.

---

## 17. Monitoring CommonErrorHandler Activity

DefaultErrorHandler exposes metrics covering retry attempts and recovery invocations and lets a team watch exactly how often failures actually occur and how many eventually reach the configured recoverer.

A sudden spike in recoverer invocations is often the clearest early signal that something upstream has started producing consistently bad data worth investigating right away.

---

## 18. Common Mistakes With CommonErrorHandler

Writing a fully custom CommonErrorHandler implementation from scratch when DefaultErrorHandler already covers the exact same need duplicates work the framework already provides for free.

Forgetting to configure a recoverer at all leaves the default recovery behavior in place and it may not match what a team actually intended once retries are genuinely exhausted.

Assuming every exception should be retried the same number of times ignores the retriable versus non retriable distinction this topic already covered and wastes retry attempts on failures that will never succeed.

---

## 19. Where This Fits In The Bigger Picture

Exception handling established the general principle. ErrorHandler showed the original attempt at implementing it. CommonErrorHandler is where that same principle finally gets a design that actually holds up across both single record and batch listeners.

Retry handling and Backoff and Recovery each zoom into one specific piece of what DefaultErrorHandler already does automatically and build directly on the foundation this topic just established.

---

## 20. A Quick Recap

CommonErrorHandler is the modern interface covering both single record and batch listener failures through one consistent design. DefaultErrorHandler is the ready to use implementation most teams reach for directly and combines automatic retry with a pluggable recoverer for once those retries genuinely run out.

Retry handling comes up next and goes much deeper into exactly how that automatic retry behavior actually gets configured and tuned.

---

## 21. Common Questions

#### 1. Does CommonErrorHandler Replace The Try Catch Discipline Exception Handling Already Covered

No it complements it. A local try catch still fits business logic a method can decide on its own while CommonErrorHandler covers everything that genuinely needs to propagate.

#### 2. Can DefaultErrorHandler Be Used Without Ever Configuring A Custom Recoverer

Yes it falls back to a sensible default recovery behavior typically logging though most production teams configure a recoverer deliberately rather than relying on that default.

#### 3. Does CommonErrorHandler Apply To Producer Side Errors Too

No this interface is specifically for the consuming side. Producer errors already covered how the sending side handles failures through an entirely different mechanism.

#### 4. Is DefaultErrorHandler Thread Safe For Use Across Concurrent Listener Threads

Yes a single DefaultErrorHandler instance can safely serve every concurrent thread Listener concurrency already described without any additional synchronization needed.

#### 5. Can A Team Combine DefaultErrorHandler With A Fully Custom CommonErrorHandler Elsewhere

Yes different listeners can use different containerFactory beans with some backed by DefaultErrorHandler and others by a fully custom implementation entirely independently of each other.

#### 6. Does CommonErrorHandler Interact With The Retry Mechanism Producer Retries Already Covered

No these are entirely separate mechanisms on opposite sides of the pipeline. Producer retries governs sending failures while CommonErrorHandler governs consuming failures.

---

CommonErrorHandler closes the gap ErrorHandler could never quite close and gives every listener one consistent way to handle failure. Retry handling now goes deep into the automatic retry behavior sitting at its core.

