# Dead Letter Queues

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/dead-letter-queues

A message queue is delivering an order event, but one message is broken. Its JSON is malformed, so every time a worker picks it up, the worker throws an error and the message goes back on the queue. It is tried again, and again, forever. Worse, while workers keep choking on this one bad message, real orders pile up behind it.

Failures are not the exception in a large system, they are a constant background rate, so a plan for them is not optional.

That single poisonous message can stall an entire pipeline. The fix is a dead letter queue, a separate place to put messages that cannot be processed, so they stop blocking everything else.

A dead letter queue, or DLQ, is the safety net of any messaging system. It catches the messages that fail too many times, sets them aside for a human to look at, and lets the healthy messages keep flowing.

If you have read the message queue and pub sub pages, you have met the DLQ in passing. This page zooms in on it, because handling the messages that fail is where a lot of real reliability work actually lives.

The idea is small but the impact is large: one place for the failures means the other ninety nine percent of messages never suffer for the one that is broken.

You can think of the whole page as answering one question in depth: what should happen to a message that cannot be processed right now.

It is also a favourite interview follow up, because asking what happens when a message fails quickly separates people who have run systems from those who have only drawn them.

So it is worth having a crisp, confident answer ready.

![A message that keeps failing is moved into a dead letter queue, out of the way](../images/dead-letter-queues/1785396028793-160297248.png)

---

## 1. What a Dead Letter Queue Is

A dead letter queue is a separate queue where messages are sent after they fail to be processed a set number of times. Instead of retrying a hopeless message forever, the system gives up on it and parks it in the DLQ.

The name comes from the postal idea of dead letter mail, letters that cannot be delivered and cannot be returned, so they are set aside in a dead letter office. A DLQ is the same concept for messages.

It does two jobs at once. It removes a failing message from the main flow so it stops blocking others, and it preserves that message instead of discarding it, so you can investigate and often recover it later.

- A separate queue for messages that repeatedly fail
- Reached automatically after a message exceeds its retry limit
- Keeps the failed message safe instead of losing it
- Frees the main queue so healthy messages keep moving

> **The one line version**
> 
> A dead letter queue is where a message goes when it has failed too many times, so it stops blocking the pipeline and waits safely for someone to investigate.

Think of it like a returns shelf in a warehouse. A package that cannot be delivered does not clog the conveyor belt, it is set aside on a shelf where someone can look at it later and decide what to do.

Crucially, the message is not lost. In a system without a DLQ, a message that exhausts its retries is often simply discarded, and with it goes whatever that message represented, perhaps a payment or an order.

So a DLQ is really a promise: we will not silently drop your work, even when we cannot process it right now.

That promise is what lets you run a queue with confidence, knowing failures are contained and visible rather than hidden and gone.

---

## 2. Why Messages Fail

Before designing around failures, it helps to know why a message fails in the first place. The causes fall into a few broad groups.

- Bad data: the message is malformed, missing fields, or references something that no longer exists
- Bugs: the consumer code throws an error on certain inputs
- Downstream failures: a database or external service the consumer needs is down
- Timeouts: the work takes too long and the message is redelivered before it finishes
- Poison messages: a message that will never succeed no matter how many times it is tried

The crucial distinction is between temporary and permanent failures. A downstream service being briefly down is temporary, and retrying will succeed once it recovers. A malformed message is permanent, and retrying will fail every single time.

This distinction is exactly why you need both retries and a dead letter queue. Retries handle the temporary failures, and the DLQ catches the permanent ones after retries have been exhausted.

> **Temporary versus permanent**
> 
> Retries are for problems that fix themselves, like a brief outage. A dead letter queue is for problems that will not, like bad data, so the system stops wasting effort on them.

A concrete way to tell them apart is to ask, if I try this exact message again in five minutes, could it succeed. If yes, it is transient and belongs in a retry. If no, it is permanent and belongs in the DLQ.

Downstream outages are the classic transient case. The payment provider is briefly unreachable, so the charge fails, but the very same message will go through fine once the provider is back.

Bad data is the classic permanent case. A message missing a required field will fail identically on every attempt, so retrying it is pure waste.

Real systems see a mix of both at once, which is exactly why you need retries and a DLQ working together rather than either alone.

---

## 3. Poison Messages and the Retry Loop

The problem a DLQ really solves is the poison message. A poison message is one that can never be processed successfully, usually because of bad data or a bug that is triggered by its specific content.

Without a DLQ, a poison message creates an infinite retry loop. The consumer fails, the message goes back on the queue, another consumer fails, and so on forever. This wastes resources and, worse, can block the messages behind it, especially if ordering means the queue will not move past it.

This is sometimes called a poison pill, because one bad message can bring down the processing for everyone. A single malformed event can effectively take a whole consumer group out of action.

- A poison message fails on every attempt, so retrying never helps
- It wastes worker time and capacity on doomed processing
- It can block healthy messages queued behind it
- Left unchecked, it can stall or crash the whole pipeline

The DLQ breaks this loop. After a fixed number of attempts, the poison message is moved aside, the workers move on, and the pipeline recovers immediately.

This is the single most important reason to have a DLQ. It is not really about the one bad message, it is about protecting all the good messages behind it.

In an ordered queue the danger is sharpest, because the queue will not advance past a stuck message. One poison pill can freeze the entire stream until it is moved aside.

Even in an unordered queue, a poison message wastes a slice of your workers on every cycle, quietly eating capacity that should be serving real traffic.

Moving it to the DLQ is like clearing a jam. The workers immediately get back to useful work, and the failure is preserved for later rather than lost in the churn.

---

## 4. How Dead Lettering Works

Dead lettering is driven by a simple rule attached to the queue: a maximum number of delivery attempts. Every time a message is delivered and not acknowledged, its attempt count goes up. When it crosses the limit, the broker routes it to the DLQ instead of the main queue.

![Each main queue is paired with a dead letter queue, with alerting on top](../images/dead-letter-queues/1785396029030-700569990.png)

1. You configure a main queue with a maximum receive count, for example five
2. Each failed delivery increments the message attempt counter
3. When the counter exceeds the limit, the broker moves the message to the DLQ
4. The DLQ is just another queue, so you can read from it and inspect the messages
5. Alerts on the DLQ tell you when something has started failing

The important design point is that a DLQ is not special magic, it is simply another queue that the broker routes failed messages to. That means all the normal tools apply: you can read it, measure its depth, and process it.

In every one of these systems, the DLQ is best treated as core infrastructure, provisioned and monitored with the same care as the main queue itself.

> **Set the retry limit thoughtfully**
> 
> Too low, and a couple of transient blips dead letter a message that would have succeeded. Too high, and a poison message wastes a lot of effort before it is set aside. A handful of attempts, often three to five, is a common balance.

The counter is usually tracked by the broker, not your code, which is what makes dead lettering reliable even if a consumer crashes mid message.

It is worth pairing the attempt limit with backoff. Five instant retries all fail in a second and dead letter a message that a few seconds of delay would have saved during a brief blip.

A subtle point with batch consumers: if you fetch ten messages and one fails, be careful not to let that one failure send all ten toward the DLQ. Track success per message, not per batch.

Getting these details right is the difference between a DLQ that catches genuine failures and one that fills up with messages that simply needed a moment.

---

## 5. The Message Lifecycle

It helps to see a message move through all its possible states, because the DLQ is one destination among several.

![A message moves from queued to processing, then to done, retry, or the dead letter queue](../images/dead-letter-queues/1785396029032-366845266.png)

A message starts queued, gets picked up into processing, and then either succeeds and is done, or fails. On failure, if attempts remain it goes back to queued for a retry, and if not it is moved to the dead letter queue.

From the dead letter queue there is one more path that many people forget: redrive. Once the underlying problem is fixed, a dead lettered message can be sent back to the main queue and processed normally. So reaching the DLQ is not always the end of the story.

> **The DLQ is a state, not a grave**
> 
> A message in the DLQ is paused, not deleted. Understanding that it can loop back to the main queue after a fix is what turns a DLQ from a dumping ground into a real recovery tool.

This lifecycle view also clarifies where responsibility sits. The broker handles queued, retry, and the move to the DLQ automatically, while redrive is usually a deliberate human or operational action after a fix.

Some teams automate redrive for known transient categories, but for genuine failures a human in the loop is safer, because blindly redriving a still broken message just sends it straight back to the DLQ.

The healthy shape is a loop that almost never runs: messages flow queued to done, and the failed and dead letter states stay empty except during a real incident.

---

## 6. Redrive: Recovering Messages

Catching failed messages is only half the value. The other half is getting them processed once the problem is solved, and that process is called redrive.

![Inspect the dead-lettered messages, fix the cause, then redrive them back to the main queue](../images/dead-letter-queues/1785396028630-42255844.png)

1. Inspect the messages in the DLQ to understand why they failed
2. Fix the root cause, whether a code bug, a configuration error, or bad data
3. Redrive the messages, sending them from the DLQ back to the main queue
4. The messages are then processed normally, as if they had just arrived

Many managed systems provide redrive as a built in feature. Amazon SQS, for example, has a redrive action that moves messages from a DLQ back to their source queue with a click or an API call.

Redrive is why a DLQ is so valuable for reliability. A deploy with a bug might dead letter thousands of messages, but once you roll back and redrive, none of that work is lost. Without a DLQ, those messages would have been dropped or stuck forever.

Redrive can be done all at once or selectively. After a bug fix you might redrive the whole DLQ, while for mixed failures you might inspect and redrive only the messages you know are now safe.

Be careful to fix the cause before redriving. Redriving into the same bug just cycles the messages back to the DLQ, wasting effort and muddying your metrics.

It is also good practice to redrive gradually if the DLQ is large, so a sudden flood of thousands of reprocessed messages does not overwhelm the freshly recovered system.

Done well, redrive turns a scary incident, thousands of failed messages, into a routine recovery: fix, redrive, watch the DLQ drain back to zero.

That drain back to zero is the satisfying signal that an incident is truly over, not just paused.

---

## 7. Monitoring and Alerting

A dead letter queue is only useful if someone notices when messages land in it. An unwatched DLQ silently collects failures that no one ever fixes, which is almost as bad as having no DLQ at all.

- Alert on any DLQ activity, since a healthy system dead letters almost nothing
- Track the DLQ depth over time, so a sudden rise is caught immediately
- Include the failure reason in the message so alerts are actionable
- Treat a growing DLQ as an incident, because it usually means a bug or a broken dependency

The DLQ depth is one of the highest signal metrics in a messaging system. In normal operation it should be at or near zero. Any sustained growth is an early, precise warning that something is wrong, often before users feel it.

> **An empty DLQ is the goal**
> 
> Unlike the main queue, where some depth is normal, a DLQ should almost always be empty. That is exactly what makes it such a clean signal: anything in it deserves attention.

A practical alert is simply DLQ depth greater than zero for more than a few minutes. In a healthy system that alert should almost never fire, so when it does, you know it is real.

Pair the count alert with a rate alert. A slow trickle into the DLQ might be a rare edge case, while a sudden spike usually means a bad deploy or a downstream outage, and the two deserve different urgency.

Dashboards help too: a graph of DLQ depth over time, annotated with deploys, often points straight at the change that started the failures.

---

## 8. DLQ Design Choices

When you add dead letter queues to a system, a few design decisions come up repeatedly.

- Per queue DLQ: each main queue has its own dedicated DLQ, which keeps failures separated and easy to trace
- Shared DLQ: several queues funnel failures into one DLQ, which is simpler but mixes unrelated failures together
- Retention: DLQ messages should be kept long enough to investigate and redrive, often longer than normal messages
- Access: the DLQ must be easy to read and replay, since debugging depends on inspecting real failed messages

A rough rule is to keep dead lettered messages for at least a week, long enough to survive a weekend and a Monday morning investigation.

The common recommendation is a dedicated DLQ per main queue. It costs a little more to set up, but when something fails you know exactly which flow it came from, and you can redrive it back to the right place.

Retention matters more than people expect. If DLQ messages expire quickly, you can lose the evidence before anyone investigates, so DLQs are often given a longer retention window than the queues they protect.

There is even a question of what happens if the DLQ itself overflows or its messages expire. For truly critical data, some teams archive dead lettered messages to durable storage so nothing is ever lost, even if the DLQ is not drained in time.

The guiding principle is that the DLQ is your last line of defense, so it should be at least as durable and well retained as the data it is protecting.

---

## 9. Dead Letter Queues in Real Systems

The concept is universal, and most messaging systems support it, though the details differ.

| System | How it does DLQ | Notable |
|---|---|---|
| Amazon SQS | Set a redrive policy with a max receive count | Built in redrive back to the source queue |
| RabbitMQ | Dead letter exchange routes rejected or expired messages | Flexible routing to a DLQ |
| Kafka | No native DLQ, apps write failures to a separate topic | A dead letter topic pattern is common |

SQS makes it easiest, with a simple policy that says after this many failures, send the message to that queue, plus a redrive button. RabbitMQ uses a dead letter exchange, which routes failed or expired messages to another queue with full routing control.

Kafka is different because it has no built in DLQ. The common pattern is for the consumer to catch a failure and publish the bad message to a separate dead letter topic, so the idea is the same even though you build it yourself.

> **The pattern is portable**
> 
> Even where a DLQ is not a native feature, the pattern, a separate place for messages that failed too many times, applies everywhere. If your system lacks one, you build it with an extra queue or topic.

Because Kafka retains messages anyway, some teams lean on offsets and reprocessing instead of a classic DLQ, but a dead letter topic is still the cleanest way to isolate genuinely bad records.

Whatever the system, the operational shape is the same: a separate destination, a retry limit that routes to it, and a way to inspect and reprocess what lands there.

---

## 10. What to Put in a Dead-Lettered Message

A dead lettered message is only useful for debugging if it carries enough context. A bare payload with no clues about why it failed leaves you guessing.

- The original message, so you can reprocess it after a fix
- The failure reason or error message, so the cause is obvious
- The number of attempts made before it was dead lettered
- Timestamps, so you can correlate it with logs and deploys
- Which queue or consumer it came from, especially with a shared DLQ

Many systems attach this information automatically as metadata when a message is dead lettered. If yours does not, it is worth adding it yourself, because that context is the difference between a quick fix and a long investigation.

> **Context turns failures into fixes**
> 
> A dead lettered message that says exactly what went wrong, when, and how many times, can often be fixed in minutes. One with only a payload can take hours of guessing.

A neat trick is to wrap the original message rather than replace it. The dead lettered entry contains the untouched original plus an envelope of failure metadata, so redrive can strip the envelope and reprocess the original cleanly.

Avoid one temptation though: do not log sensitive data into the DLQ in plain text just for debugging. The DLQ is still storage, and it needs the same care around secrets and personal data as anywhere else.

---

## 11. Retry Strategies

Dead lettering works hand in hand with retries, and how you retry matters as much as when you give up.

The key technique is exponential backoff. Rather than retrying immediately, you wait a little after the first failure, longer after the second, and longer still after the third. This gives a struggling downstream service time to recover instead of being hammered.

**javascript**

```javascript
// wait longer between each attempt, then dead letter
const delay = Math.min(baseDelay * 2 ** attempt, maxDelay);
if (attempt >= maxAttempts) {
  sendToDeadLetterQueue(message, { reason, attempts: attempt });
} else {
  retryAfter(delay);
}
```

- Retry immediately only for the mildest, most transient errors
- Use exponential backoff so retries spread out and ease pressure on a failing dependency
- Add jitter, a little randomness, so many clients do not retry in sync
- Cap the attempts, and dead letter once the cap is reached

The combination is what makes the system both resilient and safe. Backoff and retries absorb temporary problems, and the attempt cap plus the DLQ make sure a permanent problem is contained rather than retried forever.

There is an important interaction with idempotency here. Because retries can deliver a message more than once, a consumer must be idempotent, otherwise a message that eventually dead letters may already have half applied its effects several times.

So the reliable recipe is the whole toolkit together: idempotent consumers, retries with backoff and jitter, an attempt cap, and a dead letter queue as the backstop.

Each piece covers a different failure mode, and it is their combination, not any one alone, that makes a messaging pipeline genuinely robust.

Skipping any one of them tends to show up later as either duplicated effects, stuck pipelines, or silently lost work.

---

## 12. When to Use a Dead Letter Queue

The short answer is almost always, for any queue that matters. If losing a message would be a problem, a DLQ is how you avoid losing it when processing fails.

- Any pipeline where messages must not be silently dropped
- Systems processing external or user supplied data, which is often malformed
- Flows with downstream dependencies that can be temporarily unavailable
- Anywhere a single bad message could otherwise block the whole queue

There are a few cases where a DLQ adds little. If messages are truly disposable, like a stream of live metrics where a lost point does not matter, the overhead may not be worth it. And for a purely internal, tightly controlled data flow, poison messages may be rare enough that simple logging suffices.

> If a failed message should not just vanish, you want a dead letter queue. For most real pipelines, that is exactly the case.

A quick way to decide in a design is to imagine the message failing and ask, would anyone care if this just disappeared. If the answer is yes, add a DLQ.

For anything touching money, orders, or user data, the answer is almost always yes, which is why DLQs are standard in those systems.

For high volume, low value telemetry, dropping the occasional message is fine, and the simplicity of no DLQ can be the right call.

---

## 13. Common Mistakes

Dead letter queues are simple, but they are easy to set up in a way that quietly fails you.

- No DLQ at all, so poison messages loop forever or are silently lost
- A DLQ that no one monitors, so failures accumulate unnoticed
- A retry limit set too high, wasting effort, or too low, dead lettering recoverable messages
- No context in dead lettered messages, making them hard to debug
- Forgetting redrive, so fixed problems still leave the messages stuck in the DLQ
- Short DLQ retention, so the evidence expires before anyone looks

Almost all of these come down to treating the DLQ as a set and forget feature. A DLQ only delivers its value when it is monitored, its messages carry context, and there is a clear process to fix the cause and redrive.

> **A DLQ needs a process, not just a queue**
> 
> The queue is the easy part. The value comes from the operational habit around it: alert on it, investigate quickly, fix, and redrive. Without that, a DLQ is just a place failures go to be forgotten.

One more mistake worth calling out is never testing the failure path. Teams test the happy path thoroughly and never once send a message that fails, so they discover their DLQ or alerting is misconfigured only during a real incident.

Deliberately injecting a failing message in a test environment, and watching it flow to the DLQ and fire an alert, is the cheapest insurance you can buy for this part of the system.

It is the same discipline as testing backups by restoring them. A DLQ you have never seen catch a message is a DLQ you cannot trust.

Treat the failure path as a first class feature with its own tests, and most DLQ surprises disappear.

---

## 14. HLD Interview: How to Talk About This

When a design has a message queue, mentioning a dead letter queue shows you think about failure, which is exactly what interviewers want to see.

**Name the purpose:** I add a dead letter queue so a message that fails repeatedly is moved aside after a retry limit, which stops a poison message from blocking the pipeline.

**Separate temporary from permanent:** I use retries with backoff for transient failures and a DLQ for permanent ones, so I am not retrying hopeless messages forever.

**Plan recovery:** I attach the failure reason to each dead lettered message, alert on DLQ depth, and use redrive to reprocess them once the cause is fixed.

**Show the instinct:** Whenever I draw a queue, I draw a DLQ beside it, because handling the messages that fail is part of a complete design, not an afterthought.

**Mention the whole toolkit:** I bring up idempotent consumers, backoff, an attempt cap, the DLQ, alerting, and redrive together, because a strong answer treats failure handling as a system, not a single queue.
