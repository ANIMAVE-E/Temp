# ISR

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-isr

ISR has been sitting quietly behind almost every guarantee this series has made so far. acks all, clean leader election, and the high watermark all lean directly on this one list without ever fully explaining what actually belongs on it.

This topic gives ISR the full attention it has earned. By the end, three letters that used to feel like broker jargon will read as a precise, concrete idea you can reason about during a real incident.

Building on the leader and follower topic directly before this one, everything here assumes you already have the high watermark and the basic leader crash sequence fresh in mind.

---

## 1. Replicas Versus ISR: Two Different Lists

A partition has an assigned replica list decided the moment it was created or last reassigned, naming every broker that is supposed to hold a copy. This list barely ever changes and only does so through a deliberate reassignment.

![A partition assigned to brokers one two and three where broker one leads and sits in the in sync replica set, broker three follows and sits in the in sync replica set, but broker two is a follower that has fallen out of the in sync replica set](../images/kafka-a-to-z-isr/1788854492104-965586682.png)

*Being an assigned replica and being in sync are two different facts about a broker. A broker can hold a full copy of a partition and still not count as in sync at this exact moment.*

ISR, the in sync replica set, is a live, constantly updated subset of that assigned list containing only the replicas the leader currently trusts as caught up enough to count toward durability guarantees like acks all.

A replica falling out of ISR does not lose its data or get removed from the cluster. It keeps its copy of everything it had already replicated and keeps trying to catch back up. It simply stops counting for the moment.

Thinking of ISR as a live scoreboard rather than a fixed configuration value is the single mental shift that makes the rest of this topic click into place.

---

## 2. How A Replica Actually Falls Out Of Sync

The leader and follower topic already introduced replica.lag.time.max.ms as the setting controlling this. Looking closer at exactly what it measures clears up a detail that trips people up.

This setting is time based, not message count based. A follower is considered caught up as long as it has fetched from the leader within that time window, not based on how many messages of lag currently sit between it and the leader.

This matters because a follower fetching frequently but always trailing by a large but stable number of messages can still count as in sync, while a follower that simply stops fetching at all quickly falls out even if the actual message gap was small at the moment it stalled.

This design choice reflects what Kafka actually cares about protecting against, a replica that has genuinely stopped participating, rather than one that is merely a little behind on a busy but healthy partition.

> **Being in sync is about keeping pace, not about being perfectly caught up**
> 
> A busy leader constantly accepting new writes means followers are almost always trailing by at least a small amount just from network and processing delay. ISR membership was never meant to require a follower matching the leader byte for byte at every instant. It only requires that the follower keeps actively fetching and closing that gap within the allowed time window.

---

## 3. Watching ISR Shrink And Expand Over Time

ISR membership for a healthy partition is not a fixed, permanent list. It genuinely shrinks and expands over the life of that partition as real conditions change on the brokers involved.

![An ISR of one two and three shrinking to one and two when broker three slows down, then expanding back to one two and three once broker three catches back up](../images/kafka-a-to-z-isr/1788854491639-132516918.png)

*A shrink is not necessarily an emergency. It is often just Kafka correctly reacting to one broker temporarily struggling, and it self heals as soon as that broker recovers.*

A brief shrink caused by a garbage collection pause, a short network blip, or a rolling restart is completely normal and usually resolves itself within seconds as the affected broker catches back up and rejoins.

A shrink that persists for minutes or keeps recurring on the same broker is the real warning sign, usually pointing at a genuinely overloaded or failing machine rather than an ordinary momentary hiccup.

IsrShrinksPerSec and IsrExpandsPerSec, mentioned briefly in the previous topic, are exactly the metrics that turn this shrink and expand pattern from an invisible background process into something a team can actually monitor and alert on.

---

## 4. min.insync.replicas: The Real Safety Net

acks all on its own only promises a producer that every current ISR member has confirmed a write. It says nothing about how large that ISR actually needs to be at the moment of writing, which is exactly the gap min.insync.replicas closes.

![A producer sending with acks all where the broker checks whether the current ISR size meets min.insync.replicas, accepting the write if it does and throwing a not enough replicas exception if it does not](../images/kafka-a-to-z-isr/1788854491912-511573647.png)

*min.insync.replicas is the floor below which Kafka refuses to accept a write at all under acks all, rather than silently accepting one with a weaker guarantee than expected.*

Without this setting, an ISR that has shrunk down to just the leader itself would still satisfy acks all trivially, since the leader is always in its own ISR. That single copy would then be the only thing standing between that data and total loss.

min.insync.replicas draws a hard line refusing new writes the moment ISR shrinks below it, trading a temporary loss of availability for never silently degrading a producer's durability guarantee below what it was promised.

---

## 5. Choosing Replication Factor And min.insync.replicas Together

These two settings are not independent choices made in isolation. They work together to define exactly how much a partition can tolerate before either losing durability or refusing writes altogether.

![A configuration of replication factor three min.insync.replicas two and acks all tolerating one broker being down while still requiring two of three replicas confirmed before acknowledging](../images/kafka-a-to-z-isr/1788854491996-724229706.png)

*Replication factor three with min.insync.replicas two is the most common real world balance between durability and availability for a serious production topic.*

Replication factor three with min.insync.replicas two is the industry standard starting point for a reason. It survives a single broker failure while still requiring genuine confirmation from more than just the leader alone.

Setting min.insync.replicas equal to the full replication factor removes all tolerance for even one broker being down, since losing any single replica immediately blocks every write. Most teams find this too fragile for routine operations.

Setting min.insync.replicas to one effectively gives up the extra safety acks all was meant to provide, since a lone in sync leader alone would already satisfy it, quietly behaving close to acks equals one in the worst case.

A topic carrying data that genuinely cannot tolerate any loss sometimes reaches for replication factor five with min.insync.replicas three, tolerating two broker failures at once at the cost of extra storage and replication traffic across the cluster.

---

## 6. Tuning replica.lag.time.max.ms

This single setting controls a real tradeoff and there is no value that is simply correct for every cluster. Understanding both directions helps explain why Kafka's own default sits where it does.

Setting it too low means brief, harmless hiccups such as a short garbage collection pause start dropping followers out of ISR constantly, which can trigger unnecessary write rejections under min.insync.replicas even though nothing was actually wrong for more than a moment.

Setting it too high means a genuinely struggling follower gets to keep counting as in sync for longer than it should, quietly weakening the real safety behind acks all without any error or warning showing up anywhere.

Kafka's own default strikes a reasonable middle ground for most workloads, and most teams never need to touch it directly unless real monitoring shows either symptom clearly playing out on a specific cluster.

---

## 7. A Worked Example: Watching min.insync.replicas Kick In

Walking through one concrete sequence of events ties every piece of this topic together the same way the previous topic's worked scenario did for leader election.

A partition runs with replication factor three, min.insync.replicas two, and acks all. Brokers one, two, and three are all healthy and fully in sync, with broker one leading.

Broker three's disk starts struggling and its fetch requests slow down enough to exceed replica.lag.time.max.ms. The leader drops it from ISR, which now contains only brokers one and two.

Producers using acks all keep writing successfully without any visible change, since two in sync replicas still satisfies min.insync.replicas set to two. Nobody outside the operations team monitoring IsrShrinksPerSec would notice anything happened yet.

Now broker two also starts struggling for an unrelated reason and also falls out of ISR. The set now contains only broker one, the leader itself, which is below min.insync.replicas of two.

Every subsequent write from a producer using acks all now fails immediately with a not enough replicas exception rather than being silently accepted with a much weaker guarantee. Kafka is refusing to pretend a durability promise it can no longer actually keep.

Once either broker two or broker three recovers and catches back up, ISR expands again, min.insync.replicas is satisfied once more, and writes resume succeeding automatically with no manual intervention required at any point in this whole sequence.

---

## 8. Seeing ISR For Yourself

ISR is not a hidden internal detail. Standard admin tooling exposes it directly for any partition, and reading that output correctly is a genuinely useful everyday operational skill.

![A describe topic command output for orders partition zero showing leader one, replicas one two three, and isr one three](../images/kafka-a-to-z-isr/1788854492048-393119976.png)

*Replicas lists everything assigned. Isr lists what actually counts as caught up right now. A gap between the two is worth investigating.*

In this example broker two is a fully assigned replica but currently missing from the ISR list. Someone monitoring this cluster should immediately be asking why broker two has fallen behind rather than treating this as ordinary output.

Checking this output during an actual incident is usually one of the very first steps, since it directly tells you whether a particular partition is currently running with a full safety net or a thinner one.

Scripting a regular scan across every partition in a cluster comparing replicas against ISR is a simple, low effort way to surface exactly this kind of quiet degradation before it grows into a real incident.

---

## 9. What Happens When ISR Shrinks To Just The Leader

The most fragile state a partition can be in without being completely offline is an ISR containing only its leader, with min.insync.replicas set low enough to still allow writes.

Every write in this state is one leader crash away from being lost entirely, since there is no other in sync copy to promote cleanly. This is exactly the scenario a properly configured min.insync.replicas is meant to prevent by refusing writes before things get this fragile.

Seeing a partition sitting in this state for any real length of time deserves urgent attention regardless of whether writes are technically still succeeding, since the actual safety margin at that moment is effectively gone.

Alerting specifically on this exact condition, an ISR shrunk down to exactly one member, tends to be one of the highest value alerts a team running Kafka can set up, since it flags real fragility rather than just noisy routine fluctuation.

---

## 10. ISR And Unclean Leader Election Revisited

The previous topic's unclean leader election makes far more sense once ISR is fully understood. An unclean election only ever becomes a real question when ISR has shrunk to nothing at all, not merely below min.insync.replicas.

If any in sync replica survives a leader's crash, Kafka always promotes it cleanly with zero data loss, exactly as described earlier. Unclean election only enters the picture in the genuinely rare case where every single in sync replica is gone at once.

Keeping ISR healthy through good replica placement and monitoring is therefore the real first line of defense, making the far riskier unclean election path something a well run cluster almost never actually needs to reach for.

Framed this way, most of the effort a team spends on rack awareness, monitoring shrink metrics, and choosing sensible replica.lag.time.max.ms values is really effort spent keeping the far riskier unclean path permanently unnecessary.

---

## 11. Common ISR Mistakes

- Setting acks to all without also setting a sensible min.insync.replicas, leaving the guarantee weaker than assumed
- Treating every ISR shrink as an emergency rather than distinguishing a brief self healing dip from a persistent problem
- Setting min.insync.replicas equal to the full replication factor and being surprised by frequent write failures during routine maintenance
- Never actually checking a describe topic output until already deep into an incident

Most of these come from treating ISR as an invisible internal detail rather than as a live piece of state worth watching and understanding, exactly like the offsets and lag covered earlier in this module.

Building a habit of glancing at ISR health during routine checks, not only during an active incident, is what turns this from an abstract topic into a genuinely useful operational instinct.

---

## 12. Quick Answers To The First Questions

#### 1. Can the leader itself ever be removed from ISR

No. The leader is always considered part of its own in sync replica set by definition. Only followers can be added to or dropped from ISR.

#### 2. Does a larger replication factor always mean a safer ISR

Not automatically. A higher replication factor gives more replicas that could potentially be in sync, but the actual safety depends on min.insync.replicas and on those replicas genuinely keeping up, not on the raw count alone.

#### 3. Is ISR tracked per partition or per broker

Per partition. Each partition has its own independent ISR list, and a single broker can simultaneously be in sync for some partitions it follows while lagging behind on others.

#### 4. Does min.insync.replicas affect consumers reading a topic

No. It is purely a producer side write guarantee enforced under acks all. Consumers reading already committed data are unaffected by this setting directly.

#### 5. Can ISR ever contain more replicas than the assigned replica list

No. ISR is always a subset of the assigned replica list for that partition. It can equal that full list when everything is healthy but can never exceed it.

#### 6. Does a NotEnoughReplicasException mean data was lost

No. It means the write was rejected outright before ever being accepted, precisely to avoid a scenario where data might later be lost. The producer knows immediately that the write did not succeed and can retry once ISR recovers.

#### 7. Does raising replication factor alone fix a chronically shrinking ISR

No. Adding more replicas gives more potential members but does nothing about whatever underlying issue, such as a slow disk or an overloaded broker, is actually causing followers to fall behind in the first place.

#### 8. Is ISR information available to consumers directly

Not directly through the consumer API itself. It is exposed through admin and monitoring tooling rather than through the ordinary produce and consume client paths applications use day to day.

#### 9. Can two different partitions on the same broker have different sized ISRs

Yes. ISR is tracked independently per partition, so one partition on a broker can be fully in sync while another partition on that exact same broker is currently shrunk, depending on each partition's own replication traffic and health.

---

**Key Takeaways**

- The assigned replica list and the in sync replica set are two different things. A broker can hold a full copy of a partition without currently counting as in sync.
- Falling out of ISR is time based through replica.lag.time.max.ms, measuring whether a follower keeps fetching within an allowed window rather than counting a fixed number of missed messages.
- ISR shrinking and expanding is normal, ordinary behavior. A brief self healing shrink is very different from a persistent one and the two deserve very different levels of concern.
- min.insync.replicas is what actually gives acks all teeth, refusing writes once ISR shrinks below a safe floor instead of silently accepting them with a weaker guarantee.
- Replication factor three with min.insync.replicas two is the common balanced default, tolerating one broker down while still requiring genuine confirmation beyond the leader alone.
- Unclean leader election only becomes a real question once ISR has shrunk to nothing at all. A healthy, well monitored ISR is what keeps a cluster from ever needing to reach for that far riskier fallback.
- replica.lag.time.max.ms trades false alarms against a weaker real guarantee. Setting it too low causes noisy unnecessary shrinks, while setting it too high lets a genuinely struggling follower count as in sync for too long.
- A NotEnoughReplicasException is Kafka refusing to accept a write it cannot honestly guarantee, not evidence that data was actually lost.

