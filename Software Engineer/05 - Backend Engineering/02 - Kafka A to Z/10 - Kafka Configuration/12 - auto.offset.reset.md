# auto.offset.reset

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-autooffsetreset

auto.offset.reset is the consumer setting that decides where reading starts when there is no valid committed offset to fall back on. What is really being answered here. A brand new consumer group or one whose old position has expired needs some starting point and this setting picks it.

Consumer configuration's survey already named auto.offset.reset alongside enable.auto.commit as one of the offset behavior settings. enable.auto.commit closed out asking what counts as current position. This topic answers what happens when that position simply does not exist yet.

This is the last topic in Module 10. Once it wraps up every configuration surface introduced in the survey topics will have received its full dedicated depth.

---

## 1. When This Setting Actually Kicks In

auto.offset.reset is not consulted every time a consumer starts. It only matters when there is no usable committed offset for the group to resume from.

![A consumer starting up checking whether a committed offset exists and is still valid resuming from it if so or letting auto offset reset decide the starting point if not](../images/kafka-a-to-z-autooffsetreset/1789367259316-639941095.png)

*Most consumer restarts skip this setting entirely because a valid committed offset already exists from before the restart.*

Two situations trigger it specifically. A consumer group that has never committed anything before. Or a consumer group whose committed offset has fallen outside what the broker still retains.

A fresh topic partition with no consumer group attached to it yet does not force this decision until a consumer actually shows up asking to read from it.

A brand new topic created moments before a consumer connects to it behaves identically here regardless of auto.offset.reset since earliest and latest point at the same empty position when nothing has been written yet.

---

## 2. The Two Common Values: earliest And latest

earliest starts reading from the oldest record still retained on the partition. latest starts reading from whatever gets written next and skips the entire existing backlog.

![auto offset reset earliest starting at the oldest retained record and reading the full backlog before catching up versus auto offset reset latest starting at the newest record onward and skipping the entire existing backlog](../images/kafka-a-to-z-autooffsetreset/1789367260535-466359250.png)

*Neither option is universally correct. The right choice depends entirely on whether the historical backlog matters for what this consumer does.*

> 💡 **Think**
> 
> A brand new consumer group is being deployed to process a topic that already holds several years of historical orders. Should this group most likely use earliest or latest.

It depends on the use case. A group computing lifetime order totals needs earliest to see the full history. A group only reacting to new orders as they arrive should use latest and skip the years of old data entirely.

latest is the client library default across most Kafka consumer implementations. earliest requires explicitly setting the value rather than relying on the out of the box behavior.

---

## 3. Retention Expiry: The Other Trigger

A consumer paused for a long stretch can come back to find its old committed offset no longer points at anything real because retention.ms already deleted the segment holding that offset.

![A long paused consumer polling with an old committed offset after retention ms expired the matching segment resulting in an OffsetOutOfRangeException with auto offset reset then deciding the new starting point](../images/kafka-a-to-z-autooffsetreset/1789367260838-9114604.png)

*This is the moment Module 3's retention coverage connects directly to consumer behavior. Deleted data does not just vanish quietly. It forces a real decision here.*

A very short retention.ms paired with a consumer that goes offline occasionally makes this scenario common rather than rare. Worth keeping in mind when sizing retention for a topic real consumers depend on.

Once this exception fires the consumer typically cannot simply resume where it left off. auto.offset.reset chooses a fresh starting point since the original position is genuinely gone from the broker.

A monitoring alert on a large gap between the oldest retained offset and a consumer group's last committed offset gives early warning before the actual exception ever fires.

---

## 4. The Third Option: none

Setting auto.offset.reset to none tells the consumer to throw an exception instead of guessing a starting point on its own.

![auto offset reset none checking for a valid committed offset resuming normally if found or throwing an exception and stopping the consumer if not found](../images/kafka-a-to-z-autooffsetreset/1789367260927-784663170.png)

*This forces a human or an operator to make the starting point decision explicitly rather than letting a default quietly choose for them.*

Teams running strict pipelines where guessing a wrong starting point could mean real financial or compliance impact often prefer none specifically for this reason.

The tradeoff is availability. A consumer set to none simply stops working the moment this scenario arises until someone investigates and manually resets or removes the stale offset.

Manually resetting an offset is typically done through Kafka's command line consumer group tools or an equivalent admin client call specifying the exact partition and target position.

Choosing none is effectively choosing to trade convenience for a hard stop that forces a real human decision instead of a default guess.

---

## 5. Why The Choice Matters More For A New Production Group

The riskiest moment for this setting is deploying a brand new consumer group against a topic that already has a long history sitting on it.

![A new consumer group deployed to production choosing earliest and reprocessing the entire existing topic history or choosing latest and skipping everything written before that moment](../images/kafka-a-to-z-autooffsetreset/1789367260981-926873226.png)

*Picking earliest by accident here can mean reprocessing months of old records all at once. That is an outcome most teams did not intend or expect.*

Picking latest by accident carries the opposite risk. It silently skips records a new consumer group was actually supposed to see and process from the start.

A safe rollout pattern for a brand new group against a large historical topic is deliberately choosing earliest but running the consumer with generous compute resources for the initial backlog catch-up before scaling back down to steady state levels.

---

## 6. Configuring It In Code

Setting this value follows the same pattern as every other consumer setting covered across Module 10. A Java consumer sets it through ConsumerConfig with the key auto.offset.reset. A Python or Go client passes the same string value through its own configuration object.

The accepted values are the literal strings earliest and latest and none. Any other value is rejected at startup rather than silently falling back to a default.

---

## 7. A Concrete Retention Expiry Example

Say a topic has retention.ms set to seven days and a consumer group goes offline for two full weeks due to a deployment freeze.

By the time that consumer group comes back its committed offset points at a segment the broker deleted a week ago. The next poll call fails with an out of range error rather than quietly returning stale data.

auto.offset.reset then decides the fallback. earliest reads from whatever is still the oldest retained record now which is already newer than the original committed position ever was.

A subtle detail is worth remembering here. Even earliest does not recover the deleted week. It only starts from the oldest data that genuinely still exists.

---

## 8. Interaction With A Manually Seeked Offset

Some applications call seek directly to jump a consumer to a specific offset or timestamp rather than relying on the automatic committed-offset lookup at all.

auto.offset.reset never overrides an explicit seek call. It only applies when the client library itself cannot find any starting position on its own.

That distinction matters for teams building custom replay tooling since a deliberate seek to an arbitrary offset works independently of whatever auto.offset.reset happens to be configured.

---

## 9. Watching It Through Metrics And Logs

A sudden jump in records-consumed-total right after a consumer restart is a strong sign auto.offset.reset just triggered and the consumer is working through a large earliest backlog.

Consumer logs typically print an explicit message naming the partition and the reset direction whenever this setting actually activates. That is the fastest way to confirm it fired at all.

A dashboard tracking consumer group lag over time also shows a visible spike right after a reset event since lag briefly balloons to the size of the freshly chosen starting gap.

#### 1. Troubleshooting An Unexpected Reprocessing Event

Start by checking consumer logs around the time the reprocessing began for a reset message naming the affected partitions.

Next check whether retention.ms recently changed on the topic since a shortened retention window is a common cause of an offset falling out of range unexpectedly.

The fix depends on the root cause. A too-short retention.ms usually needs lengthening. A genuinely new consumer group simply needs its auto.offset.reset value reviewed before its next deployment.

---

## 10. A Realistic Guideline For Choosing A Value

A batch analytics job reading a bounded historical dataset almost always wants earliest since missing the beginning defeats the entire purpose of the job.

A real time alerting system reacting only to fresh events almost always wants latest since replaying months of old alerts would flood downstream systems with irrelevant noise.

A financial reconciliation pipeline where every record matters and a wrong guess is unacceptable is the clearest case for none. It forces an explicit human decision every time.

---

## 11. How This Closes The Loop With enable.auto.commit

enable.auto.commit controls how a committed offset gets written once real progress exists. auto.offset.reset controls what happens the moment no such progress exists yet.

Together these two settings cover the full lifecycle of a consumer group's position. From the very first record it ever reads to how that position gets tracked forward from then on.

---

## 12. A Note On Testing This Behavior Deliberately

Deleting a consumer group's committed offsets manually through admin tooling in a staging environment reliably reproduces the no-committed-offset scenario on demand.

Running that test against every candidate value of earliest and latest and none confirms each behaves the way the team actually expects before any of them ever run in production.

This kind of test is cheap to run and catches a wrong assumption about default behavior long before a real deployment surfaces it as an incident.

Automating this check as part of a CI pipeline for consumer services is a small investment that pays off the first time a config change quietly flips the effective default.

---

## 13. A Quick Recap

auto.offset.reset decides where a consumer starts reading when no valid committed offset exists whether from a brand new group or an expired retention window. earliest and latest and none each carry real tradeoffs worth choosing deliberately rather than leaving at a default.

This closes out Module 10. Every configuration surface named across the four survey topics has now received its own dedicated deep dive from broker-level settings all the way through this final consumer offset decision.

---

## 14. A Closing Thought On Module 10

Twelve settings across four configuration surfaces have now each received their own dedicated treatment. That builds from a plain survey of what exists into the mechanics of how each one actually behaves under real conditions.

Module 11 picks up next and moves past individual settings into a new part of the Kafka A to Z course entirely.

Twelve deep dives across four surfaces close a long stretch of granular configuration work. Whatever comes next builds on this same foundation of understanding how Kafka actually behaves under the hood.

---

## 15. Common Questions

#### 1. Does auto.offset.reset Affect A Consumer That Already Has A Valid Committed Offset

No. It is only consulted when no valid committed offset exists. A consumer resuming normally never touches this setting at all.

#### 2. Is earliest The Safer Default Choice

Not automatically. It is safer against missing data but can trigger a large unintended reprocessing event on a topic with a long history. Safety here depends entirely on what the consumer actually needs to see.

#### 3. Can Different Consumer Groups On The Same Topic Use Different auto.offset.reset Values

Yes. This setting is scoped per consumer group rather than per topic so one group can use earliest for full history while another uses latest for only new activity.

#### 4. Does Changing auto.offset.reset Affect An Already Running Consumer Immediately

No. It only takes effect the next time this specific scenario arises meaning no valid committed offset for that consumer to resume from. A running consumer with a valid offset is unaffected by the change until that offset is lost.

#### 5. Does auto.offset.reset Interact With max.poll.records Or enable.auto.commit Directly

Not directly. It only decides the starting point once. Once reading begins normally every other consumer setting covered earlier in Module 10 governs behavior from there onward.

#### 6. Is It Possible To See Which Reset Value A Consumer Group Actually Used After The Fact

Consumer logs at startup usually record this explicitly. Beyond that the only reliable evidence is the resulting offset position itself compared against what the topic's oldest and newest offsets were at that time.

