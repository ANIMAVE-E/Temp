# Topic retention

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-retention

Module 2 introduced retention.ms and retention.bytes as the two settings deciding how long data survives. This topic treats retention as what it actually is in a real organization. Part infrastructure setting. Part legal decision. Part cost decision. All at once.

Nobody picks a retention number in a vacuum. Every real choice balances how long replay value actually matters against how much that history costs to keep and increasingly what the law actually requires either way.

---

## 1. What This Topic Means By Retention

Retention at this level is not just retention.ms and retention.bytes as two numbers in a config file. It is the full real decision behind those numbers: how long data should actually live once you weigh cost compliance and how much replay value that history genuinely has.

In plain terms this topic treats retention the way a real organization actually treats it. Partly an engineering setting partly a legal requirement and partly a cost decision all rolled into one number.

---

## 2. When Time And Size Both Apply

The topic module already introduced retention.ms and retention.bytes as two separate limits. Understanding exactly how they interact when both are set on the same topic matters more than treating either one in isolation.

![retention.ms reaching seven days old and retention.bytes reaching five hundred gigabytes total both leading to a segment becoming eligible for deletion](../images/kafka-a-to-z-topic-retention/1788933840213-448628.png)

*Whichever limit is hit first wins. Setting both is not redundant. It is a genuine safety net against whichever constraint turns out to matter more in practice.*

Setting only retention.ms risks unbounded disk growth if traffic unexpectedly spikes well beyond what was originally planned for. Setting only retention.bytes risks losing data faster than intended during a quiet period since a slow moving topic would take a long time to naturally roll data out on time alone.

Setting both together sized around your genuine expectations for each gives a topic protection against both failure modes at once. That is exactly why most production topics carrying meaningful volume set both rather than relying on just one.

---

## 3. Tiered Storage: Splitting Local From Full Retention

Recent Kafka versions support a feature that fundamentally changes the cost equation behind long retention windows by separating what stays on a broker's own expensive local disk from what a topic is still logically allowed to serve.

![Recent segments kept on the broker's own local disk according to local.retention.ms older segments offloaded to cheap remote storage and both still readable by consumers until the full retention.ms actually expires](../images/kafka-a-to-z-topic-retention/1788933840550-112815437.png)

*A topic's true retention window no longer has to live entirely on expensive broker disk. Only the recent actively used portion does.*

local.retention.ms decides how long data stays on a broker's own fast local disk before being automatically offloaded to cheaper remote object storage while retention.ms continues to govern the topic's full overall lifetime regardless of where any specific segment currently physically lives.

A consumer reading from an offloaded segment experiences a slightly higher latency fetching that older data compared to a segment still sitting on local disk. This is a reasonable tradeoff for dramatically reducing the cost of retaining months or years of history that is genuinely rarely accessed.

> **Tiered storage changes cost not the guarantees you already learned**
> 
> Every replication and durability guarantee covered in the leader and follower and ISR topics still applies regardless of whether a segment currently sits on local disk or has been offloaded to remote storage. Tiered storage is purely a cost optimization for where older data physically lives and not a change to any of Kafka's core correctness guarantees.

---

## 4. Retention As A Compliance Decision

For a genuinely large share of real production topics retention is not actually an engineering decision at all. It is a legal or regulatory requirement that engineering simply has to implement correctly.

![A financial audit trail that must be kept for seven years compared to customer personal data that must be deleted within thirty days two genuinely opposite retention drivers](../images/kafka-a-to-z-topic-retention/1788933840658-845947476.png)

*The same cluster can easily need both of these requirements at once on different topics. That is exactly why retention has to be set thoughtfully per topic rather than as one blanket cluster policy.*

Financial and audit related data frequently must be retained for years under regulatory requirements while topics carrying customer personal data increasingly face the opposite pressure: a legal obligation to delete it within a defined often quite short window under privacy regulation.

Getting this wrong in either direction carries real consequences beyond a technical inconvenience. Deleting data too early can violate an audit requirement. Keeping personal data too long can violate a privacy law. Retention here genuinely deserves legal or compliance input and not just an engineering guess.

---

## 5. Projecting When A Topic Runs Out Of Room

A retention setting that looked perfectly reasonable at launch can quietly become a real capacity problem as traffic grows. Catching that trend early is far better than discovering it the hard way when a disk actually fills.

![A topic at sixty percent disk usage today growing five percent per week projected to reach full capacity in about eight weeks at the current retention and growth rate](../images/kafka-a-to-z-topic-retention/1788933840723-620893282.png)

*A simple trend line turns an abstract worry into a concrete actionable deadline worth planning around well before it actually arrives.*

Combining a topic's current disk usage with its recent growth rate gives a rough but genuinely useful projection of when current retention settings will actually become unsustainable turning a vague future concern into a specific number of weeks worth planning around now.

This projection is exactly the kind of check worth folding into the same periodic partition health review the partition topic already recommended since both are really the same underlying discipline of watching real trends rather than only reacting once a real problem hits.

---

## 6. The Real Tradeoff Behind Every Retention Choice

Stripped down to its essentials every retention decision not already dictated by compliance is really one single tradeoff repeated across every topic on a cluster.

![Shorter retention offering lower storage cost with less replay history compared to longer retention offering higher storage cost with more replay history](../images/kafka-a-to-z-topic-retention/1788933840782-776427925.png)

*There is no universally correct point on this dial. The right answer depends entirely on how much a specific topic's replay history is actually worth to your business.*

A topic whose replay value is genuinely high such as one feeding a system that occasionally needs to reprocess months of history after a bug fix justifies a longer and more expensive retention window. A topic that only ever matters in the moment it is produced does not.

---

## 7. Setting Retention Per Topic Versus Cluster Wide

The topic configuration topic's precedence chain applies directly here. A cluster wide dynamic default gives every topic a sensible baseline while a topic level override handles the exceptions that genuinely need to diverge from it.

A reasonable pattern sets a moderate cluster wide default perhaps a week or two then deliberately overrides it upward for the smaller set of topics facing a genuine compliance requirement or a real demonstrated replay need rather than setting an expensive long retention as the default everywhere.

---

## 8. Retention And Compaction Together On The Same Topic

The topic module already covered setting cleanup.policy to compact,delete for a topic wanting both behaviors at once and retention specifically is where that combination genuinely earns its place.

A compacted topic tracking current entity state can still benefit from an outer age limit through retention.ms ensuring even the latest value for a key eventually ages out if that key has not been updated in a very long time rather than assuming compaction alone is enough governance on its own.

This combination is particularly relevant for a topic tracking something like an account or a device that eventually becomes permanently inactive where compaction alone would otherwise keep that stale last known state around indefinitely with no natural expiry of its own.

Teams new to Kafka sometimes assume retention only matters for the raw event topics and forget it applies to compacted topics too then get surprised months later when an audit turns up personal data sitting in a state topic that nobody thought to expire.

Writing down which of these two forces (compaction or the age limit) is expected to actually trigger removal for a given topic makes the intent explicit instead of leaving it as an accident of whatever the default happened to be when the topic was created.

A short review during onboarding of a new topic where someone simply asks out loud what should eventually happen to this data and for how long it should exist catches most of these gaps long before an audit or an incident forces the question.

Retention decisions age just like the data they govern so a policy that made sense when a topic launched can quietly stop making sense a year later once the business use case around that topic has shifted in ways nobody updated the configuration to reflect.

Treating retention as a setting you revisit on a schedule rather than one you set once and forget keeps the gap between what the configuration says and what the business actually needs from growing unnoticed over time.

A simple habit that helps here is tagging each topic with an owning team and a review date at creation time so the periodic retention audit already has a list of who to ask instead of starting from a blank spreadsheet every time.

None of this requires heavy tooling to get started. A shared document listing every topic alongside its retention setting and the reason behind that number is often enough to turn retention from an invisible default into a decision the whole team can see and question.

Once that habit sticks retention stops being a number someone typed in during a rushed topic creation and becomes a small piece of documented reasoning that the next engineer can read trust and build on with confidence.

That is really the whole point of treating retention as a first class decision instead of an afterthought. The cost of getting it wrong only shows up much later when the data you needed is already gone or the data you should have deleted is still sitting there.

---

## 9. Auditing Retention Settings Across A Whole Cluster

A cluster with hundreds of topics accumulated over years rarely has retention set thoughtfully and consistently across all of them without someone deliberately checking. A periodic audit is the practical way to catch drift.

kafka-configs.sh from the CLI topic run across every topic and compared against a documented policy of what each topic's retention should actually be surfaces both topics that were never properly configured and topics whose original justification for a long retention window may no longer even apply.

This same audit is also exactly where a compliance requirement that changed after a topic was originally created gets caught since regulations themselves evolve and a retention setting correct at creation time can quietly become non compliant years later without anyone deliberately changing anything.

---

## 10. A Worked Example Choosing Retention For A Real Topic

Bringing every consideration in this topic together on one concrete example shows how they actually combine into a single defensible decision.

A team building a customer-events topic carrying data that includes personal information faces a thirty day deletion requirement under privacy regulation while their analytics team would ideally like ninety days of history to build meaningful trend reports.

The compliance requirement wins outright here since legal obligations are not negotiable the way an internal preference is. retention.ms gets set to thirty days and the analytics team's need gets solved differently through a separate aggregated topic holding only anonymized summary data with its own longer compliant retention window.

This resolution echoes the topic concept topic's earlier point about content shapes. Raw personal events and anonymized aggregate summaries are genuinely different content types and separating them into two topics each governed by its own appropriate retention is cleaner than forcing one topic to satisfy two conflicting requirements at once.

---

## 11. Retention's Effect On Disaster Recovery Planning

Retention quietly shapes a question most teams only think about during an actual disaster. How far back can we possibly recover from if something goes badly wrong.

A topic with only a few hours of retention offers essentially no recovery window if a downstream consumer's bug goes unnoticed for a day before anyone catches it since the source data needed to reprocess and fix the damage may have already expired by the time the problem is discovered.

Factoring realistic detection time into a retention decision and not just steady state replay needs is worth doing for any topic feeding a system where a silent processing bug is a genuine plausible risk rather than a purely theoretical one.

A reasonable rule of thumb sizes retention against your slowest realistic detection and response time for a genuine incident and not just your fastest optimistic case since the whole point of this safety margin is covering the situation where things go wrong for longer than expected.

---

## 12. Communicating A Retention Change To Consumers

Lowering an existing topic's retention window is a change that can genuinely surprise a consumer that was quietly relying on a longer history being available even though nothing about the topic's structure or schema actually changed.

Treating a meaningful retention reduction with the same care the topic naming topic recommended for a breaking schema change and giving known consumers advance notice avoids a consumer suddenly failing to find data it assumed would still be there.

A short grace period between announcing and actually applying a retention reduction mirroring the version migration pattern from the topic naming topic gives consumers a real chance to adjust before the change actually takes effect.

> **A retention increase rarely needs the same level of caution**
> 
> Raising retention is a much safer lower risk change than lowering it since no existing consumer can be relying on data that is now available for even longer than before. The caution in this section applies specifically to shortening a retention window that consumers may have quietly come to depend on.

---

## 13. Common Retention Mistakes

- Setting only retention.ms or only retention.bytes rather than both together as a combined safety net
- Choosing a retention window without checking whether a compliance requirement should have decided it instead
- Never revisiting a retention setting as a topic's real traffic and disk usage trend changes over time
- Assuming tiered storage removes the need to think about retention at all rather than simply changing its cost profile

Every one of these traces back to treating retention as a one time engineering setting rather than an ongoing decision that spans legal cost and genuine business need together.

---

## 14. Quick Answers To The First Questions

#### 1. Does lowering retention.ms on a topic using tiered storage delete data from remote storage too

Yes. retention.ms governs the topic's full lifetime regardless of where a segment currently lives so lowering it eventually removes data from remote storage exactly as it would from local disk.

#### 2. Can retention be set differently for different partitions of the same topic

No. Retention is a topic level setting applying uniformly across every partition of that topic consistent with the topic module's own explanation that configuration lives at the topic level rather than per partition.

#### 3. Does increasing retention.ms retroactively restore already deleted data

No. Once a segment has actually been deleted increasing retention going forward has no effect on data that is already gone. It only changes how long future data survives from that point onward.

#### 4. Is there a maximum retention.ms value Kafka enforces

No practical maximum exists at the Kafka level itself. A topic can be configured to retain data indefinitely with the real constraint being available disk space or remote storage cost rather than any hard software limit.

#### 5. Should retention decisions be documented the same way naming conventions are

Yes ideally alongside a topic's other definitions in whatever creation pathway a team uses recording not just the retention value but the actual reason behind it: compliance cost or replay need for whoever reviews it later.

#### 6. Does tiered storage require a different retention setting than a topic without it

No. retention.ms and retention.bytes work the same way with or without tiered storage enabled. Tiered storage simply adds local.retention.ms as an additional separate setting controlling where within that overall window data physically lives.

#### 7. Can a compliance driven retention requirement ever conflict with min.insync.replicas or durability settings

Not directly since these settings solve different problems: how long data lives versus how durably it is written. Both can and should be set according to their own separate requirements without one constraining the other.

#### 8. Is it possible to retain a topic's data forever by simply never setting retention at all

Effectively yes by setting an extremely large retention.ms value or explicitly configuring it for infinite retention though real disk or remote storage cost still applies regardless of what any config file says.

#### 9. Does deleting old segments under retention affect a topic's partition count or replication factor

No. Retention only ever removes old data within existing partitions. It has no effect on partition count or replication factor which remain governed entirely by the settings covered in the topic partitions topic.

---

**Key Takeaways**

- retention.ms and retention.bytes work as a race and whichever limit is hit first triggers deletion. Setting both together protects against both unexpected traffic growth and unexpectedly quiet periods.
- Tiered storage separates a topic's full logical retention window from what actually stays on expensive local broker disk changing the cost of long retention without changing any underlying durability guarantee.
- A genuinely large share of real retention decisions are compliance decisions rather than engineering preferences and deserve legal or compliance input rather than an engineering guess alone.
- Projecting disk usage trend against current retention settings turns an abstract future capacity worry into a concrete actionable timeline worth planning around now.
- Every retention choice not already dictated by compliance is fundamentally a tradeoff between storage cost and replay value with no universally correct answer independent of a specific topic's real needs.
- A periodic cluster wide retention audit catches both never properly configured topics and topics whose original justification for a long retention window may no longer actually apply.
- Retention directly shapes how far back a real disaster recovery effort can reach since a bug that takes a day to notice needs at least that much retention still available to fix cleanly.
- Lowering an existing topic's retention deserves the same advance notice to known consumers that a breaking schema change would since a consumer may be quietly relying on history that would otherwise disappear sooner than expected.

