# retries

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-retries

retries is the producer setting that controls how many times a failed send gets attempted again before the producer finally gives up. What actually decides whether a single blip becomes a real failure. Usually this one number sitting quietly in a config file.

Producer configuration already listed retries as one of the reliability settings alongside acks and enable.idempotence. This topic gives it the full dedicated treatment those other two already received.

acks just covered in this same module decides whether a producer even learns something failed. retries decides what the producer does the moment it learns that.

---

## 1. What A Retry Actually Looks Like

When a send attempt hits a retriable error the producer does not surface that failure to the application right away. It quietly tries again on its own first.

![A producer send attempt failing twice with retriable errors before finally succeeding on the third attempt](../images/kafka-a-to-z-retries/1789288817791-443250063.png)

*The application code never even sees the first two failures. The producer absorbs them internally.*

Only once every allowed retry has been exhausted does the producer finally report a failure back to the calling application code.

A well designed application still treats that final failure seriously rather than silently swallowing it as if nothing happened.

Logging that failure with enough context to actually investigate later is a small habit that pays off during any real incident.

---

## 2. Spacing Attempts With retry.backoff.ms

Retrying instantly and repeatedly would just hammer an already struggling broker even harder. retry.backoff.ms adds a deliberate pause between attempts instead.

![A failed attempt waiting for retry backoff ms before trying again and repeating that cycle until it eventually succeeds](../images/kafka-a-to-z-retries/1789288819801-532762301.png)

*That small pause gives a struggling broker or a brief network issue a real chance to recover before the next attempt lands.*

Some client libraries also support an exponential backoff variant that grows the wait time with each successive failed attempt.

> 💡 **Think**
> 
> A cluster is dealing with a brief but real overload. Would setting retry.backoff.ms very low help the producer succeed sooner or actually make the overload worse.

It would make things worse. Retrying too fast during a real overload just adds even more load onto a broker already struggling. That delays recovery for everyone instead of speeding it up.

A modest backoff acts almost like a courtesy toward a system that is already having a hard time.

That small courtesy costs a producer almost nothing while genuinely helping the cluster recover sooner.

---

## 3. Retries Without Idempotence Can Create Duplicates

A write can genuinely succeed on the broker while its acknowledgment gets lost on the way back to the producer. Without protection the producer sees that as a failure and retries anyway.

![A successful write with a lost acknowledgment causing a duplicate record without idempotence but the broker recognizing the retry by sequence number with idempotence enabled](../images/kafka-a-to-z-retries/1789288819880-563713600.png)

*The record was never actually lost. The producer just could not tell the difference between a real failure and a lost response.*

This exact ambiguity is unavoidable in any distributed system where confirmation travels back over the same unreliable network as the original write.

Kafka's answer to this ambiguity is not to prevent it but to make it safe through idempotence instead.

That is a genuinely elegant way to sidestep a problem no distributed system can actually eliminate outright.

Understanding this design choice makes the rest of Kafka's reliability story feel far less mysterious.

Every piece so far has quietly been building toward this same theme: accept that failures happen and design around them honestly.

linger.ms next shifts that same honest attention toward a very different kind of tradeoff entirely.

That shift moves the conversation from failure handling toward the everyday cost of squeezing more throughput out of a healthy producer.

enable.idempotence already introduced in acks solves exactly this by having the broker track sequence numbers per producer and silently ignore a retry it can recognize as a duplicate.

---

## 4. Retries Can Also Reorder Records

A retry does not happen in isolation. If multiple batches are in flight at once a retried batch can land after a later batch that succeeded on its first try.

![Batch one failing and retrying while batch two sent afterward lands first reversing the intended order until idempotence prevents this](../images/kafka-a-to-z-retries/1789288820009-663303220.png)

*This is exactly the ordering risk Producer configuration flagged with max.in.flight.requests.per.connection.*

Enabling idempotence closes this gap too since it tracks the correct sequence per partition and reassembles records in their original order even when a retry lands out of turn.

---

## 5. The Overall Ceiling: delivery.timeout.ms

retries alone does not decide when the producer finally stops trying. delivery.timeout.ms sets a hard overall ceiling covering every attempt and every backoff combined.

![Several retry attempts plus their backoff periods all counted against delivery timeout ms until either the record succeeds or the ceiling is reached and failure is reported](../images/kafka-a-to-z-retries/1789288820110-756841894.png)

*A high retries count means very little if delivery.timeout.ms is too short to actually let all those attempts play out.*

Modern Kafka producers default retries to a very high number specifically because delivery.timeout.ms is the setting actually meant to bound how long this whole process can run.

This design keeps the two settings from stepping on each other's job. One counts attempts. The other bounds total elapsed time.

Understanding this split avoids the confusion of tuning retries expecting it alone to control how long a producer keeps trying overall.

---

## 6. What retries Cannot Fix

retries only ever helps with problems that resolve on their own given enough time. It does nothing for a genuinely broken record or a permission error that will fail identically on every single attempt.

Distinguishing between a transient problem and a real one is exactly what determines whether an error is even retriable in the first place.

Kafka handles that classification internally so an application never needs to write custom logic deciding which errors deserve another attempt.

#### 1. Application-Level Errors Are A Different Story

A record rejected because it violates a schema or exceeds a size limit needs a code fix and not another attempt. No retries setting anywhere will ever resolve that on its own.

---

## 7. A Simple Way To Picture Retries

Think of calling a friend who does not pick up. Hanging up and calling once more a moment later is a retry. Calling forty times back to back instantly is not persistence. It is just noise.

retry.backoff.ms is the pause between calls. delivery.timeout.ms is deciding how long you are willing to keep trying before giving up and sending a text instead.

---

## 8. Testing Retry Behavior Deliberately

Simulating a brief broker outage in a staging environment is the clearest way to confirm retries actually behave the way the configuration suggests they should.

> **Note**
> 
> A test that kills a broker for just a few seconds and confirms every in-flight record still lands successfully is a strong signal that retries and idempotence are configured correctly together.

Running this exact test once during initial setup and again after any major configuration change catches regressions early.

---

## 9. A Quick Recap

retries controls how many times a producer tries again after a failure. Attempts get spaced out by retry.backoff.ms. Duplicates or reordering are possible without enable.idempotence. Everything stays bounded by delivery.timeout.ms regardless of the retry count itself.

linger.ms comes up next and moves from failure handling into the batching side of producer performance this module already previewed.

---

## 10. retries And max.in.flight.requests.per.connection Together

Producer configuration already flagged that a value above 1 for max.in.flight.requests.per.connection without idempotence risks reordering. retries is the exact mechanism that turns that theoretical risk into a real one.

Without any retries happening at all in-flight batches would still land in order most of the time since nothing forces a resend out of sequence.

#### 1. Why Idempotence Is The Real Fix

Lowering max.in.flight.requests.per.connection to 1 avoids the reordering risk too but at a real cost to throughput since only one request can be outstanding at a time.

enable.idempotence solves the same problem without giving up that throughput. That is exactly why modern defaults lean on it instead of restricting in-flight requests.

---

## 11. Watching Retry Behavior Through Metrics

A producer exposes a record-retry-rate metric that shows exactly how often retries are actually happening in a running system.

A sudden spike in this metric is often the very first visible sign that something in the cluster is struggling well before any other alert fires.

---

## 12. Common Questions

#### 1. Is A Higher retries Value Always Safer

Not by itself. Without enable.idempotence a higher retries count just means more opportunities for duplicates or reordering. Safety here comes from idempotence and not the raw retry count alone.

#### 2. What Counts As A Retriable Error

Errors like a temporary leader election in progress or a brief network timeout are retriable. Errors like an invalid record size or a serialization failure are not since retrying would just fail the exact same way again.

Kafka client libraries classify each error internally so a producer never has to guess whether a given failure is worth retrying.

This classification happens transparently and rarely needs any manual intervention from application code.

A developer can trust the client library's judgment here rather than second-guessing every single error type manually.

That trust is well placed since this classification logic is thoroughly tested across every officially supported client library.

Custom or community client libraries are worth double checking on this exact point before relying on their retry behavior in production.

#### 3. Does retries Apply To Consumers Too

Not in the same sense. A consumer's own retry behavior around failed processing is typically handled in application code rather than through a single built-in client setting like this one.

#### 4. Can Retries Ever Be Turned Off Completely

Yes by setting retries to 0. This is rarely recommended for anything beyond quick local testing since even a brief and recoverable network hiccup then becomes a hard failure immediately.

#### 5. Does A Higher retries Value Slow Down A Producer Under Normal Conditions

No. A high retries value only matters once something actually fails. A healthy producer talking to a healthy cluster never even touches its retry logic in practice.

#### 6. Should retries And acks Always Be Configured Together

In practice yes. acks decides whether a failure is even detected. retries decides what happens once it is. Configuring one without carefully considering the other leaves a real gap in the overall reliability story.

---

## 13. Why This Setting Rarely Gets Attention Until It Matters

A retry succeeding quietly in the background is completely invisible to most day to day monitoring. That is exactly why this setting is so easy to overlook until something actually goes wrong.

Reviewing it deliberately once rather than trusting whatever default shipped with a library closes that blind spot before it ever becomes a real incident.

That single review takes far less time than the investigation that follows an actual outage caused by a misunderstood default.

A short written note explaining why a team chose its specific retries and backoff values also helps the next engineer who touches that code later.

This small documentation habit costs almost nothing to write yet saves real confusion months down the line.

