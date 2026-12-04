# enable.auto.commit

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-enableautocommit

enable.auto.commit is the consumer setting that decides whether Kafka tracks offset progress on its own or waits for the application to say when it is safe to move forward. What is really at stake here. Whether a crash mid batch quietly skips work or the application controls that risk directly.

Consumer configuration's survey already named enable.auto.commit as one of the offset behavior settings alongside auto.offset.reset. This topic gives it the full dedicated depth.

Every deep dive so far in Module 10 covered a producer or a consumer performance knob. This one moves into something different. How progress itself gets tracked and what can go wrong while tracking it.

---

## 1. The Default Behavior

enable.auto.commit defaults to true. Left alone a consumer commits its offset automatically on a fixed schedule without any extra code from the application.

![enable auto commit true starting a timer running every auto commit interval ms that commits the latest returned offset automatically on each tick](../images/kafka-a-to-z-enableautocommit/1789366538858-920166054.png)

*The commit here is tied purely to a timer. It has no idea whether the application has actually finished processing anything.*

That timer runs on auto.commit.interval.ms which defaults to five thousand milliseconds. Every tick commits whatever offset the consumer's client library last returned from poll.

Setting this in code follows the same pattern as every other consumer setting covered so far. A Java consumer sets it through ConsumerConfig with the key enable.auto.commit. A Python or Go client exposes the same setting as a plain constructor argument or configuration field.

The client library handles the timer internally. There is no separate thread the application has to manage or poll itself to make this happen.

The commit itself travels to a special internal topic Kafka maintains called __consumer_offsets. That topic is what actually stores every consumer group's committed position durably.

This internal topic is itself replicated the same way any other Kafka topic is so a committed offset survives a broker failure the same way any other written record does.

Module 9's coverage of replication factor and ISR applies here just as it does to any regular data topic since __consumer_offsets is not a special case in how durability actually works.

---

## 2. The Real Risk Hidden Inside Auto Commit

The timer commits on its own schedule regardless of whether the application has finished working through every record already handed to it.

![A consumer receiving five hundred records committing offset five hundred through the auto commit timer while still processing record three hundred then crashing leaving records three hundred through five hundred unprocessed and skipped](../images/kafka-a-to-z-enableautocommit/1789366539150-627601355.png)

*The crash here does not just delay processing. It permanently skips every record between where processing actually stopped and where the last auto commit landed.*

This is the quiet failure mode most teams never notice until an audit shows records that should have triggered some downstream action never did.

The technical term for this pattern is at-most-once processing. Offset moves forward regardless of whether the matching work actually completed so a crash can leave real work permanently undone.

The opposite pattern is at-least-once processing. It commits only after work finishes and instead risks reprocessing the same record twice rather than skipping it. Manual commit done carefully lands in this second category.

---

## 3. How max.poll.records Makes This Worse Or Better

The last topic covered max.poll.records as a batch size cap for processing time risk. That same setting also shapes how much data can be silently lost under auto commit.

![A larger max poll records value increasing the potential loss window on crash while a smaller max poll records value shrinks that same window](../images/kafka-a-to-z-enableautocommit/1789366539260-680438387.png)

*A smaller batch size limits how much work a single crash can wipe out on top of the rebalance-risk reason covered in the previous topic.*

> 💡 **Think**
> 
> A team wants to minimize both rebalance risk and silent data loss risk at the same time. Does lowering max.poll.records help with both goals at once.

Yes. A smaller max.poll.records shrinks the processing time per batch and thereby lowers rebalance risk. It also shrinks the loss window per crash and thereby lowers auto commit risk. Both concerns point in the same direction here.

---

## 4. Manual Commit As The Alternative

Setting enable.auto.commit to false hands full control to the application. Nothing gets committed until the code explicitly calls commitSync or commitAsync.

![enable auto commit true offering simple setup with commit timing not tied to processing versus enable auto commit false requiring more code but only committing after processing genuinely finishes](../images/kafka-a-to-z-enableautocommit/1789366539336-571748687.png)

*Manual commit trades convenience for precision. The commit now happens exactly when the application decides work is actually done.*

A consumer calling commitSync right after finishing a record or a small batch of records never risks committing progress ahead of real work the way the automatic timer can.

Turning enable.auto.commit off in code is simple. Set it to false in the same configuration object used for every other consumer setting then add an explicit commit call at the point in the application logic where processing is genuinely finished.

---

## 5. The Cost Of Manual Commit

Manual commit is not free either. Calling commitSync too often adds real overhead since each call is a network round trip back to the broker's group coordinator.

A consumer calling commitSync after every single record processes correctly but pays that round trip cost thousands of times more often than one that commits after a modest batch of records.

Finding the right commit frequency is its own small tuning problem separate from max.poll.records entirely. Too frequent wastes throughput and too infrequent widens the reprocessing window on a crash.

Many teams land on a middle ground. They use commitAsync for routine progress and reserve commitSync for a final commit right before shutting the consumer down cleanly.

commitAsync does not block waiting for a broker response the way commitSync does. That keeps throughput higher at the cost of losing the guarantee that a commit actually succeeded before moving on.

---

## 6. A Concrete Example Of The Loss Window

Say a consumer has max.poll.records set to one thousand and auto.commit.interval.ms left at its default of five thousand.

The consumer polls receives one thousand records and starts processing them one by one. Halfway through processing record four hundred the five second auto commit timer fires and commits offset one thousand as the current position.

If the process crashes right after that commit records four hundred through one thousand are marked as done from the broker's point of view even though six hundred of them never actually finished processing.

A restart picks up cleanly at offset one thousand and one completely unaware that a real gap exists behind it.

---

## 7. Idempotent Processing As A Partial Safety Net

Some teams accept auto commit's risk but design their downstream processing to be idempotent. Running the same record twice this way causes no harm.

Idempotent processing protects against duplicate processing under manual commit retries. It does nothing at all for the skip risk under auto commit since a skipped record is never sent through the processing logic a second time to begin with.

This distinction matters because teams sometimes assume idempotent design alone makes enable.auto.commit safe. It only solves the opposite problem.

---

## 8. Watching It Through Metrics

Consumer clients expose a commit-rate metric showing how often offsets are actually being committed whether automatically or manually.

A commit-latency-avg metric alongside it shows how long each commit call takes to complete. This is useful for spotting a coordinator under load or a network issue slowing commits down.

#### 1. A Note On Rebalance Timing

A rebalance can also trigger an implicit commit depending on the client library's configuration. That adds another timing dimension worth knowing about beyond just the periodic timer.

Some client libraries commit the current offset automatically right before giving up a partition during a rebalance. That is generally a safer moment to commit than a pure fixed interval timer since it lines up with a natural handoff point.

---

## 9. Troubleshooting Records That Seem To Go Missing

Start by checking whether enable.auto.commit is true and whether the consumer has crashed or restarted recently around the time the missing records were expected.

A pattern of missing records clustering right after a restart strongly points at auto commit having advanced the offset past work that never actually finished.

The fix is almost always switching to manual commit for that specific consumer or shortening auto.commit.interval.ms as a partial mitigation while keeping automatic commits.

---

## 10. A Realistic Guideline For Choosing Between The Two Modes

Analytics dashboards counting events over time can usually tolerate the occasional skipped record and lean toward the simplicity of the default true setting.

Payment processing pipelines financial ledgers and anything feeding a compliance system should almost always run with enable.auto.commit set to false and a carefully placed manual commit.

A useful rule of thumb is asking whether a single missing record would ever need to be explained to someone outside the engineering team. If yes manual commit is worth the extra code.

---

## 11. Why This Pairs With auto.offset.reset

Both of these settings only matter once Kafka needs to answer the same underlying question. What counts as this consumer group's current position.

![A consumer starting up checking whether a committed offset exists for its group resuming from that offset if one exists or falling back to auto offset reset to decide the starting point if none exists](../images/kafka-a-to-z-enableautocommit/1789366539402-36788131.png)

*enable.auto.commit controls how that committed offset gets written. auto.offset.reset controls what happens when there is no committed offset to read back at all.*

auto.offset.reset is the very next topic and picks up exactly here. It covers what happens for a brand new consumer group or one whose committed offset has fallen out of the broker's retained history.

---

## 12. A Note On Testing This In Practice

Simulating a crash mid batch in a staging environment is the most reliable way to confirm exactly how a given consumer behaves under enable.auto.commit true.

Killing the consumer process partway through a large batch and then checking which records actually got processed against the committed offset reveals the real loss window rather than the theoretical one.

This kind of chaos test is worth running once whenever a team is deciding between auto and manual commit for a new pipeline since the actual measured gap often looks different from the back of envelope estimate.

---

## 13. A Quick Recap

enable.auto.commit decides whether offset progress gets tracked automatically on a timer or manually by application code. It trades convenience against a real silent data loss risk on crash and interacts directly with max.poll.records in shaping how large that risk window gets.

auto.offset.reset picks up the other half of this same question. What a consumer does when no committed offset exists for it to read back at all.

---

## 14. A Closing Thought On Defaults

Kafka ships enable.auto.commit as true precisely because it is the easier setting to reach for when building a first working consumer.

That same convenience becomes a liability the moment a pipeline moves from a prototype into something people actually rely on for correctness. Revisiting this setting during that transition is worth the small effort it takes.

A short line in a code review checklist asking whether enable.auto.commit was considered deliberately catches most of these oversights before they ever reach production.

---

## 15. Common Questions

#### 1. Is enable.auto.commit Safe To Leave At Its Default For Every Use Case

No. It is fine for use cases where an occasional skipped record on crash is acceptable such as rough analytics counting. It is risky for anything requiring exact processing guarantees such as billing or order fulfillment.

#### 2. Does Setting enable.auto.commit To False Guarantee No Data Loss

No by itself. It only removes the timer-based risk. The application still has to call commit correctly after processing finishes and still has to handle its own crash-recovery logic properly.

#### 3. Can auto.commit.interval.ms Be Tuned Instead Of Switching To Manual Commit

Yes. Shortening it reduces the loss window somewhat though it can never fully close the gap the way manual commit after confirmed processing does. It is a partial mitigation and not a complete fix.

#### 4. Does Manual Commit Slow Down A Consumer Noticeably

It can particularly with frequent commitSync calls. commitAsync avoids most of that cost and batching commits after a group of records instead of every single one further reduces the overhead.

#### 5. Does A Consumer Group Share One Auto Commit Timer Across All Members

No. Each consumer instance in the group runs its own independent timer and commits its own assigned partitions' offsets separately from every other member.

#### 6. Is There A Way To See The Currently Committed Offset Directly

Yes. Kafka's command line consumer group tools and most admin client libraries expose a call to fetch the latest committed offset per partition for a given group at any time.

