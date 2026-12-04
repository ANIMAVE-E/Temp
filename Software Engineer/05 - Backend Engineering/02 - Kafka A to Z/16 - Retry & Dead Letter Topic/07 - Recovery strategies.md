# Recovery strategies

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-recovery-strategies

Recovery strategies steps back from the specific mechanics DLT consumer just covered to ask a wider question. Beyond logging and alerting and replaying what other ways exist to actually resolve a failed record.

Nothing here replaces anything already covered. It widens the set of tools a team can reach for once a record actually lands on a dead letter topic.

Several ways exist and the right one depends on what kind of failure actually happened and how critical the record really is to the business. This topic walks through the full range of options a team can reach for.

This is the seventh topic in Module 16. Failed message handling closes the Module right after this one and ties every strategy covered here into one practical decision process.

---

## 1. The Five Strategies

None of these five is better in some absolute sense. Each one protects against a different downside and costs a different amount to run.

Every recovery strategy a team actually uses tends to fall into one of five broad categories and each one suits a different mix of severity and replayability.

Naming them up front makes the rest of this topic easier to follow since every section after this one just goes deeper on one of these five.

![A record that cannot be processed branching into skip and log or alert and page or dead letter and replay or manual review queue or a compensating action instead](../images/kafka-a-to-z-recovery-strategies/1791062578634-426147695.png)

*DLT consumer already covered the first three of these in detail. This topic rounds out the picture with manual review queues and compensating actions and both solve a different kind of problem.*

---

## 2. Choosing One

Keeping this to only two questions is deliberate. A longer checklist sounds thorough but tends to slow a team down exactly when a quick consistent call matters most.

Two questions drive most of the actual decision. How critical is this specific record to the business and can it be replayed safely once whatever caused the failure is fixed.

![Low criticality records getting a simple skip and log while high criticality records split further into safely replayable going to dead letter and replay or not safely replayable going to a compensating action or manual review](../images/kafka-a-to-z-recovery-strategies/1791062578970-614477694.png)

*This framework stays deliberately simple because the goal is a quick repeatable decision a team can make consistently rather than a long debate for every single failure category.*

> 💡 **Think**
> 
> A failed record represents a customer payment that absolutely cannot be silently replayed since replaying it risks charging the customer twice. Which strategy fits best.

A compensating action or manual review rather than a straight replay. Payment data is exactly the kind of high criticality not-safely-replayable case this framework flags for extra caution.

---

## 3. Manual Review Queues

A good queue shows the same failure headers Dead Letter Topic already described right next to a clear set of possible actions a reviewer can take without needing to dig through code.

Some failures need a human decision no automated system should make on its own and a manual review queue gives a support team exactly that control point.

This differs from simply dumping records onto a dead letter topic and hoping someone looks. A proper manual review queue tracks status explicitly such as pending or reviewed or resolved so nothing silently falls through the cracks.

---

## 4. Compensating Actions

The word compensating comes from accounting. A mistake in one column gets balanced by a matching entry elsewhere rather than erasing the original mistake directly.

A compensating action undoes or adjusts for a failure's consequences rather than trying to make the original operation succeed through another attempt.

![A payment event that cannot be applied while retrying is unable to fix a permanent rejection so a refund gets issued as a compensating action and the system reaches a consistent state without ever reprocessing](../images/kafka-a-to-z-recovery-strategies/1791062579238-361747165.png)

*This pattern fits situations where the original operation is permanently impossible to complete as intended but the system still needs to reach a correct end state some other way.*

---

## 5. Circuit Breaker For Spikes

A health check deciding when to resume the paused listener is just as important as the threshold deciding when to pause it. A premature resume can trigger the same spike all over again.

When failures spike across many records at once pausing the listener entirely can protect a struggling downstream dependency far better than letting every record individually retry against it.

![A failure rate crossing a threshold while the listener container pauses entirely and the dependency gets time to recover without additional load before the container resumes once a health check passes](../images/kafka-a-to-z-recovery-strategies/1791062579140-910449278.png)

*This strategy addresses a different scale of problem than the per-record strategies covered elsewhere in this topic. It responds to a systemic issue rather than one isolated bad record.*

---

## 6. Combining Strategies

Think of each strategy as a tool in a shared toolbox rather than a single answer every listener must pick once and use forever. Different parts of the same application can reach for different tools.

A single listener can even combine strategies within itself. A failure might get logged first and then alert on call and then still land in a manual review queue for a final human decision.

A real production system rarely relies on a single strategy for everything. A typical setup might skip and log low stakes validation errors while routing payment failures straight to manual review.

Classifying failures by exception type exactly the way CommonErrorHandler's retryable versus non retryable split already did is a natural way to route different categories to different strategies automatically.

---

## 7. Idempotency Still Matters

A strategy can run more than once by accident just as easily as the original processing step can and that is exactly why this same requirement keeps showing up across the course.

Every strategy here eventually assumes the underlying operation can tolerate being applied more than once. Dead letter and replay obviously needs this but even a compensating action needs the same guarantee if it ever runs twice by mistake.

A team should confirm this before building out any elaborate recovery strategy since no strategy on top of a non idempotent operation can fully protect against duplicate side effects.

---

## 8. Ownership And Cost

Ownership and cost are really the same question asked twice. Who pays attention when this breaks and how much effort should that attention actually require.

The engineer who owns a listener's business logic usually understands its failure modes best and should drive the strategy choice rather than leaving it to whoever happens to be on call during the first incident.

That same person should sit somewhere in the on call rotation that actually responds when the strategy's alerts fire. This keeps whoever designed a strategy accountable for how it performs under real conditions.

Skip and log costs almost nothing to run but risks silently losing something that mattered. Manual review costs real human time but gives the highest confidence in the outcome. A team should match a strategy's cost to the record's actual importance.

Writing down which strategy a listener uses and why right alongside its error handling configuration keeps that decision visible. A strategy chosen when traffic was low may no longer fit once volume grows so revisiting the choice periodically is worth doing.

---

## 9. Testing Strategies

A manual review queue is worth testing too. A simple check that a failed record actually appears in the queue with the right status catches a surprisingly common wiring mistake.

A compensating action strategy can be tested by verifying the compensating operation actually runs correctly given a known failed input entirely separate from testing the retry mechanics leading up to it.

A circuit breaker strategy benefits from a dedicated test simulating a failure spike and confirming the listener actually pauses and later resumes as expected.

---

## 10. The Order Event Example

This same split applies far beyond orders. Any dead lettered record carrying the kafka_dlt-exception-fqcn header can be routed the same way once that header names a transient or permanent exception type.

Picking the order event example back up a failed order on orders.DLT now gets routed to one of two strategies depending on whether the failure was transient or caused by bad data.

![An order event landing on orders.DLT and branching into dead letter and replay for a transient timeout or a manual review queue for bad data](../images/kafka-a-to-z-recovery-strategies/1791062579330-367354264.png)

*This two way split reuses the exact same transient versus permanent distinction Consumer errors introduced back at the start of Module 15 and now applies it as the actual routing logic for choosing a recovery strategy.*

---

## 11. Common Mistakes

Treating this topic as a one time setup rather than an ongoing practice is its own common mistake. Strategies need the same periodic attention everything else in this course does.

Defaulting to the same strategy for every single failure ignores that different failures carry different risk and cost profiles.

Picking a strategy once and never revisiting it even as traffic and stakes change leaves a system running on decisions that may no longer fit reality.

Choosing manual review for every failure overwhelms a support team with low stakes noise that a simple skip and log would have handled just fine. A simple strategy correctly matched to a low stakes failure beats an elaborate one nobody has the bandwidth to maintain.

Forgetting that a compensating action itself can fail leaves a gap in the system's consistency guarantee exactly where it was supposed to be strongest.

---

## 12. Where This Fits

Thinking of this Module as a funnel helps. Retry handles the quick recoverable failures. Dead lettering catches what retry could not fix. This topic decides what happens to everything that lands there.

DLT consumer covered the mechanics of acting on a dead lettered record. Recovery strategies broadens that into the full menu of approaches available. Failed message handling closes the Module by tying all of it into one practical process.

---

## 13. Quick Recap

The real skill this topic teaches is not memorizing five labels. It is matching a failure's actual stakes to a response that costs roughly the same amount to run.

Five broad strategies exist for resolving a failed record. Skip and log or alert and page or dead letter and replay or manual review or compensating actions. A circuit breaker addresses systemic spikes separately.

Choosing the right strategy depends mainly on a record's criticality and whether it can be replayed safely. Most real systems combine several strategies rather than relying on just one.

---

## 14. Common Questions

#### 1. Can a single listener use different strategies for different failure types

Yes routing by exception type is exactly how most real production listeners combine several strategies within one listener.

#### 2. Does a circuit breaker replace the retry topic chain this Module already covered

No it complements it. The retry chain handles individual record failures while a circuit breaker addresses a systemic spike across many records at once.

#### 3. Is a manual review queue always a database table

Not necessarily though a queryable store of some kind is common. Some teams use a dedicated internal tool instead of a raw database table directly.

#### 4. Can a compensating action itself be retried if it fails

Yes a compensating action is still an operation that can fail and benefits from the same retry thinking this Module already covered for the original operation.

#### 5. Should every listener in an application use the same strategy

No different listeners handle different data with different stakes so each one should choose strategies that fit its own specific failure risk.

#### 6. Can a manual review queue feed records back through the retry chain

Yes a reviewer approving a record for another attempt can republish it onto the main topic just like a DLT consumer's own reprocessing path already does.

#### 7. Does a circuit breaker need its own separate monitoring

Yes watching how often it trips and how long it stays open tells a team whether a downstream dependency is becoming a recurring problem.

#### 8. Does adding more recovery strategies always improve reliability

Not automatically since every added strategy also adds operational complexity that someone has to understand and maintain going forward.

#### 9. Can a compensating action depend on another downstream service

Yes and that dependency needs real thought since a compensating action failing due to its own outage recreates the exact problem it was meant to solve.

#### 10. Should a team measure whether a chosen strategy is actually working

Yes tracking how many dead lettered records get resolved versus how many sit unreviewed is a direct signal of whether a strategy is functioning as intended.

---

Recovery strategies widens the toolbox beyond simple logging and replay into manual review and compensating actions and systemic circuit breaking. Failed message handling now ties every one of these into a single practical process.

Every strategy covered here answers the same underlying question in a different way. What is the least costly path back to a correct and consistent system given exactly what actually failed.

