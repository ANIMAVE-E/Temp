# Topic configuration

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-configuration

Topic configuration is the set of settings that live directly on a specific topic rather than on a broker or a client. What actually belongs at this level. Anything that describes how that one topic's own data should behave regardless of who reads or writes it.

Broker configuration and Producer configuration and Consumer configuration already covered three surfaces. This topic completes the picture with the fourth and final one.

Together all four surfaces form the complete configuration model any real Kafka deployment actually relies on.

Kafka Topics back in Module 4 introduced topics conceptually. This topic covers the actual settings attached to one.

Someone who already understands what a topic is will find this material a natural next step rather than a jump into new unfamiliar territory.

Nothing here requires new mental models beyond what has already been introduced across earlier modules.

---

## 1. Creation Time Versus Anytime Settings

Some topic settings get chosen once at creation and rarely touched again. Others can be changed at any point in a topic's life without any disruption.

![Partition count and replication factor set at topic creation while cleanup policy retention and min insync replicas remain changeable at any time](../images/kafka-a-to-z-topic-configuration/1789283173387-551030174.png)

*Partition count can technically increase later but never decrease. Replication factor changes require a full reassignment. Most other settings are simple to adjust.*

Partition assignment back in Module 8 already covered why changing partition count later can disrupt key-based ordering. That is exactly why this decision deserves real thought upfront.

---

## 2. cleanup.policy: delete Versus compact

cleanup.policy decides how Kafka eventually gets rid of old data on a topic. It offers two genuinely different strategies.

![cleanup policy branching into delete which removes old records after retention passes and compact which keeps only the latest value per key](../images/kafka-a-to-z-topic-configuration/1789283173767-741076837.png)

*delete is about age. compact is about keeping only what still matters per key regardless of age.*

delete removes records once they age past a retention window. compact instead keeps only the most recent record for each key and discards older duplicates even if they are still fairly fresh.

> 💡 **Think**
> 
> A topic stores the current account balance for every user keyed by user ID with a new record written every time a balance changes. Which cleanup.policy fits this topic best.

compact fits perfectly here. Only the latest balance per user actually matters. Compaction keeps exactly that while quietly dropping every stale older value.

---

## 3. Retention: retention.ms And retention.bytes

For a topic using cleanup.policy=delete retention.ms and retention.bytes decide exactly when a record becomes eligible for deletion.

![A record written to a partition aging past retention.ms or the partition exceeding retention.bytes making that record eligible for deletion](../images/kafka-a-to-z-topic-configuration/1789283173882-795887945.png)

*Either limit alone can trigger deletion. Whichever one gets hit first wins.*

retention.ms is time-based and commonly measured in days for most real topics. retention.bytes is size-based and caps how large a single partition's log can grow before older data starts getting removed.

---

## 4. Segment Files And log.segment.bytes

A partition's log is not one giant file. It is broken into segments. log.segment.bytes controls how large each individual segment can grow before Kafka rolls over to a new one.

![An active log segment growing until it reaches log segment bytes then closing while a new active segment starts](../images/kafka-a-to-z-topic-configuration/1789283173961-393617400.png)

*Only closed segments ever get checked for cleanup. The currently active segment is always left alone.*

Smaller segments get cleaned up more often but create more file overhead. Larger segments create less overhead but delay when old data can actually be removed.

Most teams leave this setting at its default and only adjust it after observing a specific real problem tied directly to segment size.

That same measure-first discipline already recommended for producer and consumer settings applies just as well here.

Consistency in approach across all four configuration surfaces makes the whole system easier to reason about as one coherent whole.

---

## 5. Changing Topic Configuration Safely

Most topic-level settings can be changed live through kafka-configs.sh without touching partition data or requiring any downtime at all.

![An operator altering a topic configuration through kafka-configs.sh with the change taking effect immediately then confirming it through describe](../images/kafka-a-to-z-topic-configuration/1789283174105-116950357.png)

*This mirrors the exact same dynamic-configuration pattern Broker configuration already introduced just scoped to one topic.*

> **Note**
> 
> min.insync.replicas already covered in full back in Module 9 is a perfect example of a topic-level setting changed this exact same way.

---

## 6. A Few More Settings Worth Knowing Early

max.message.bytes caps how large a single record on that topic can be. A producer trying to send something larger gets rejected outright.

This limit protects the broker from an unexpectedly huge record overwhelming memory or disk during a single write.

A record hitting this limit almost always signals a design issue upstream rather than a limit worth simply raising without question.

delete.retention.ms applies specifically to compacted topics and controls how long a deletion marker itself sticks around before being removed permanently.

Without this setting a downstream consumer that fell behind might never even see the deletion marker before it disappeared entirely.

Giving that marker a fair window to be seen matters most for consumers that are not always caught up in real time.

> **Note**
> 
> A tombstone record with a null value on a compacted topic signals deletion for that key. delete.retention.ms decides how long that tombstone remains visible before it too gets cleaned up.

---

## 7. Choosing Settings Per Topic Purpose

A high-volume metrics topic and a low-volume compliance-critical topic almost never share the same reasonable settings.

#### 1. A Practical Example

The metrics topic might use short retention and cleanup.policy=delete since old metrics quickly lose value. The compliance topic might use much longer retention and a stricter min.insync.replicas floor.

Neither configuration is right or wrong on its own. Each simply fits the actual business need behind that specific topic.

This same per-topic reasoning already showed up with acks back in Module 9 and continues to apply directly here.

A cluster running dozens of topics might have just as many distinct combinations of these settings tuned individually.

---

## 8. A Quick Recap

Topic configuration covers settings living directly on a topic: creation-time choices like partition count and replication factor plus cleanup.policy choosing delete or compact plus retention limits plus segment sizing plus dynamic changes through kafka-configs.sh.

acks comes up next and returns to a setting already covered in depth back in Module 9 but reframes it specifically within this module's configuration-focused lens.

---

## 9. A Simple Way To Picture Topic Configuration

Think of a topic as a specific storage unit rather than the building it sits in. The broker is the building's shared infrastructure. The topic is the individual unit's own rules about how long tenants can keep things there.

One unit might allow keeping items indefinitely. Another might require clearing out anything older than thirty days. Both units share the exact same building.

That independence is precisely why topic settings deserve their own dedicated attention separate from whatever the broker itself defaults to.

---

## 10. Why This Surface Matters Separately From The Others

A perfectly configured producer and consumer still cannot fix a topic whose retention or cleanup policy does not match what the application actually needs.

Topic-level settings shape the data itself rather than how any single client happens to interact with it.

A misconfigured client can be fixed and restarted. A misconfigured retention policy can quietly delete data before anyone even notices anything is wrong.

> 💡 **Think**
> 
> A team sets acks=all correctly on their producer but the topic itself uses cleanup.policy=compact by mistake for an event log that needs every single event preserved. What actually goes wrong here.

Compaction silently drops older events sharing the same key even though every write was durably acknowledged. The producer did its job perfectly. The topic setting undid it anyway.

---

## 11. Common Questions

#### 1. Can A Topic Use Both delete And compact At Once

Yes. Setting cleanup.policy to both values together runs compaction on top of an eventual delete-based expiration. This suits topics wanting the latest value per key while still eventually removing very old keys entirely.

This combined mode is less common than either strategy alone but genuinely useful for the specific cases that call for it.

Recognizing when a topic actually needs this combination rather than one strategy alone comes with experience over time.

#### 2. Does Changing retention.ms Delete Data Immediately

Not instantly. Kafka checks eligibility periodically rather than continuously so a lowered retention value takes effect within one cleanup cycle rather than the very same second it changes.

Expecting instant deletion the moment a retention setting changes is a common early misconception worth clearing up early.

A brief delay after any retention change is normal behavior and not a sign anything went wrong.

#### 3. Is Partition Count Really Impossible To Decrease

Correct. This is a hard Kafka limitation rather than a configuration choice. The only real workaround is creating a brand new topic with fewer partitions and migrating data over manually.

This is exactly why choosing a reasonable partition count upfront matters more than most other topic decisions.

Erring slightly toward more partitions than needed is usually safer than starting too low and discovering the limitation later.

That small extra margin costs very little upfront compared to the disruption of migrating an entire topic later.

#### 4. Where Do Topic Settings Show Up When Describing A Topic

kafka-topics.sh --describe shows partition count and replication factor directly. kafka-configs.sh --describe --topic shows the full set of configurable settings including any overrides.

#### 5. Can A Topic's Cleanup Policy Change After It Already Has Data

Yes though switching to compact on an existing delete-based topic does not retroactively clean up old duplicates instantly. Compaction still runs on its normal periodic cycle going forward.

The existing data does eventually get compacted just not the moment the setting changes.

Anyone expecting an immediate cleanup after this switch should plan for that natural delay in advance.

#### 6. Does A Higher retention.bytes Always Mean More Disk Usage

Only up to that limit. A quiet topic well under its retention.bytes ceiling uses no more disk than its actual data requires regardless of how high that ceiling is set.

The ceiling only starts mattering once actual data volume approaches it closely enough to trigger cleanup.

Setting this ceiling far above realistic data volume effectively turns it into a safety net rather than an active constraint.

---

## 12. Why This Topic Closes Out The Configuration Trio

Broker configuration and Producer configuration and Consumer configuration and Topic configuration together cover every place a meaningful Kafka setting can live.

Understanding all four surfaces clearly is the real foundation the remaining topics in this module build directly on top of.

Every remaining topic in this module takes one specific setting from these four surfaces and examines it in far greater depth.

acks is the very first of those deep dives and picks up right where this survey leaves off.

