# ISR

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-isr-m9

ISR stands for in-sync replicas. What is ISR really pointing at. It is the exact group of replicas Kafka currently trusts as fully caught up for a given partition.

Follower replica already showed a follower either staying close to the leader or falling behind without giving that trusted group a formal name. ISR is that name.

The leader itself always counts as a member of its own ISR. A follower earns a spot only by staying close enough for long enough.

Two of Kafka's biggest promises rest on this one list. Which replica can safely take over and when a write can safely be called durable both trace straight back to it.

---

## 1. What The ISR List Actually Contains

For any single partition the ISR is a small set of broker IDs. It always includes the current leader plus zero or more followers.

![A leader and one caught up follower inside the in sync replica set while a second slower follower sits outside it](../images/kafka-a-to-z-isr-m9/1789237157045-193953208.png)

*Membership is not about existing as a replica. It is about proving you are close enough to the leader right now.*

A partition with replication factor three could easily run with an ISR of only two members for a while. The third replica still exists on disk. It is just not trusted yet.

Replication factor set the maximum possible size of this list. The ISR itself can be smaller at any given moment depending on how healthy every follower currently is.

---

## 2. Who Decides Membership

The leader decides. It watches every follower's fetch requests and measures how far behind each one has fallen in both record count and time.

![The leader tracking follower fetch progress deciding ISR membership and publishing that list to the controller and cluster metadata](../images/kafka-a-to-z-isr-m9/1789237159918-726110757.png)

*The leader is the only broker with the real-time fetch data needed to make this call correctly.*

Whenever that membership changes the leader reports the update to the Kafka Controller. The controller stores the current ISR in cluster metadata for everyone else to see.

Client-side leader discovery in Leader replica already covered how clients read cluster metadata. ISR membership rides along in that exact same metadata.

---

## 3. Shrinking And Growing Over Time

A follower drops out the moment it misses the lag window controlled by replica.lag.time.max.ms. It rejoins automatically once it closes the gap and stays caught up.

![A follower dropping out of the ISR after missing fetch requests then catching back up and rejoining automatically](../images/kafka-a-to-z-isr-m9/1789237611571-947365949.png)

*Nobody has to intervene by hand. The leader adds and removes members purely based on observed fetch behavior.*

A brief network hiccup might shrink an ISR for a few seconds and grow it right back with zero visible impact on producers or consumers.

A broker stuck under sustained heavy load can sit outside the ISR for a long stretch on the other hand until whatever is slowing it down actually gets fixed.

> **Note**
> 
> kafka-topics.sh describe shows both the full replica list and the current ISR side by side so shrinking is easy to spot from the command line.

#### 1. Two Separate Failure Signals

Kafka checks lag using time and not just record count on purpose. A follower could look far behind by record count during a sudden traffic spike while still fetching perfectly on schedule.

replica.lag.time.max.ms asks a simpler question instead: has this follower sent a fetch request recently. A follower answering yes stays trusted even during a burst of new records.

Older Kafka versions also checked a maximum message count a follower could trail by. That count-based check was removed because it punished followers unfairly during normal traffic spikes.

---

## 4. Why ISR Shrinking Is Not An Outage

Losing a follower from the ISR sounds alarming the first time you see it happen. In practice it barely registers to anyone using the cluster.

Producers keep writing to the leader exactly as before. Consumers keep reading from the leader exactly as before. Only the safety margin around durability shrinks a little.

A single follower dropping out with replication factor three still leaves two members in the ISR: the leader and the other follower. Losing all three at once is what real trouble looks like and that scenario belongs to Broker failure later in this module.

---

## 5. How ISR Defines The High Watermark

The high watermark is the highest offset that every current ISR member has copied. A consumer's default read never goes past it.

![The leader at offset one hundred the slowest ISR member at offset ninety six setting the high watermark at ninety six](../images/kafka-a-to-z-isr-m9/1789237159573-272503472.png)

*The leader can sit ahead of the high watermark. Consumers simply do not see that extra bit yet.*

Shrink the ISR down to just the leader and the high watermark can jump straight to the leader's own latest offset. There is nobody left to wait on.

> 💡 **Think**
> 
> A fast producer keeps writing while one follower quietly falls behind. Does the high watermark move at the fast producer's pace or the slow follower's pace. Think about what happens to a consumer reading right at that boundary.

It moves at the slower pace. Kafka would rather delay visibility slightly than ever let a consumer read something that could disappear if the leader failed a second later.

---

## 6. How ISR Connects To acks

A producer setting acks=all is not really waiting on every replica that exists. It is waiting on every replica currently inside the ISR.

![A producer sending a record with acks all the leader writing it then waiting for confirmation from every current ISR member before acknowledging](../images/kafka-a-to-z-isr-m9/1789237159677-492612184.png)

*Shrink the ISR and acks=all effectively asks less of the cluster because fewer replicas need to confirm.*

That is exactly why min.insync.replicas exists as a separate setting. It stops the ISR from shrinking so far that acks=all quietly stops meaning very much.

acks comes up soon in this module and walks through the full acknowledgment tradeoff. min.insync.replicas right after it covers that safety floor directly.

---

## 7. ISR And Choosing A New Leader

When a leader fails Kafka needs to pick a replacement fast. It does not consider every replica for the job. It only looks inside the current ISR.

A replica sitting outside the ISR might be missing recent records the old leader had already acknowledged to producers. Promoting it would quietly throw those records away.

This is why staying inside the ISR is not just a health indicator. It is literally the eligibility list for who gets to lead next.

#### 1. What If The ISR Only Has The Leader When It Fails

Then no clean promotion is possible without risking data loss. Leader election covers the two paths Kafka can take here: wait for a follower to catch up or accept the risk and promote an out-of-sync replica anyway.

Neither option is pleasant. Waiting means downtime for that partition. Promoting an out-of-sync replica means quietly accepting lost records. Keeping followers healthy in the first place is exactly why this tradeoff rarely comes up.

---

## 8. A Simple Way To Picture ISR

Think of the ISR as a live attendance list for a study group. Everyone on that list has actually kept up with the material being covered right now.

Fall behind on the reading and your name quietly comes off the list. Catch back up and your name goes right back on it with no argument needed.

Only names on that current list ever get picked to lead the next session if the regular leader cannot make it.

That single picture explains almost everything ISR does across the rest of this module. Every later topic just adds detail on top of this same idea.

---

## 9. A Setting That Controls Every Broker's Patience

replica.lag.time.max.ms is not something you set per topic or per partition. It applies broker-wide and shapes how forgiving or strict every partition on that broker gets about lagging followers.

The default value works fine for most clusters. A cluster running on slower disks or a noisier network sometimes raises it slightly so brief hiccups do not trigger unnecessary ISR shrinking.

Set it too high though and a genuinely struggling follower stays trusted for too long. That directly weakens what acks=all is supposed to guarantee.

---

## 10. Watching ISR Health In Production

A healthy cluster spends nearly all of its time with every replica sitting inside the ISR. Constant shrinking and growing is a warning sign worth investigating.

Kafka exposes a metric called UnderReplicatedPartitions that counts exactly this: partitions whose ISR is smaller than their full replica count right now.

> **Note**
> 
> A nonzero UnderReplicatedPartitions count for more than a few seconds is one of the first things an operator checks when something feels off in a Kafka cluster.

A cluster that repeatedly shows this metric spiking usually points to one specific broker struggling with disk or network or CPU pressure rather than a Kafka configuration problem.

Most monitoring setups wire an alert straight to this metric. Catching a shrinking ISR early is far cheaper than discovering it during an actual broker failure.

---

## 11. A Quick Recap

ISR is the live constantly updated set of replicas the leader trusts as fully caught up. It decides who is eligible for promotion and where the high watermark sits and what acks=all actually waits for.

Leader election next explains exactly how a new leader gets picked from among this same trusted set once the current leader fails.

---

## 12. Common Questions

#### 1. Can The ISR Ever Contain Only The Leader

Yes. If every follower falls behind at once the ISR shrinks down to just the leader by itself. It stays that way until at least one follower catches back up.

#### 2. Does A Bigger Replication Factor Mean A Bigger ISR

Not automatically. A bigger replication factor raises the maximum possible ISR size but the actual size still depends entirely on how many followers are truly caught up right now.

#### 3. Is ISR Membership Stored Permanently Somewhere

It lives in cluster metadata and gets updated continuously. It reflects the current moment rather than a fixed permanent record because membership can change within seconds.

#### 4. What Happens If The ISR Shrinks To Zero

It cannot. The leader always counts as a member of its own ISR so the smallest an ISR can ever get is exactly one: the leader alone.

#### 5. Does Adding More Followers Automatically Improve Durability

Only if those new followers actually stay caught up. A follower sitting outside the ISR most of the time adds disk cost without adding any real safety.

A well tuned cluster with replication factor three usually beats a poorly tuned cluster with replication factor five. More copies mean nothing if they cannot keep pace with the leader.

#### 6. Can Two Partitions On The Same Topic Have Different ISR Sizes

Yes and this is completely normal. Each partition tracks its own ISR independently based on how its own specific followers are performing at that moment.

A topic with fifty partitions spread across a busy cluster might show most of them at full ISR while a handful sit temporarily shrunk. That mixed picture is expected in day to day operation.

#### 7. Is There A Way To Force A Follower Back Into The ISR Faster

Not directly. The only way back in is genuinely catching up on the actual data. Kafka does not offer a shortcut around that because the whole point is trust earned through real replication.

A faster disk or a less congested network on that broker is usually the real fix. There is no configuration flag that fakes being caught up.

#### 8. Does A Consumer Ever See Records Below The High Watermark Disappear

No. Once a record is visible below the high watermark it stays visible. The high watermark only ever moves forward and never back.

#### 9. Why Not Just Trust Every Replica And Skip ISR Entirely

Because a replica silently missing recent data is worse than one openly known to be behind. ISR turns an invisible risk into a tracked visible fact the whole cluster can act on.

Skipping this check would make every durability guarantee in the rest of this module meaningless. Every later topic depends on ISR being an honest and current list.

Leader election is next and shows exactly how that list gets used the moment a leader actually goes down.

