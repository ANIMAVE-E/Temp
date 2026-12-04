# Partition failure

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-partition-failure

Partition failure is a single partition's replica breaking on a broker that is otherwise completely healthy. What is really going wrong here. Not the whole machine and just one specific piece of data on it.

Broker failure already covered a whole machine disappearing and dragging every partition it held down with it. This is the narrower and honestly more common case.

A disk going bad or a corrupted log segment or a full disk running out of space can all take out one partition's replica while the broker keeps running everything else fine.

---

## 1. Why This Is Different From A Broker Failure

A broker holds many partition replicas at once often spread across several separate disks or log directories on that same machine.

![One broker running three partitions where only one hits a disk error while the other two keep working normally](../images/kafka-a-to-z-partition-failure/1789244004119-418977731.png)

*The blast radius here is one partition and not the whole broker and everything it carries.*

A broker crashing takes down every partition it touches at once. A single bad disk usually takes down only the partitions stored on that specific disk.

---

## 2. How Kafka Organizes Storage Across Disks

A broker can be configured with multiple log directories often called a JBOD setup. That setup spreads partition replicas across several independent disks rather than one.

![A broker with multiple log directories where one disk failing takes offline only the partitions stored on it while other log directories keep serving](../images/kafka-a-to-z-partition-failure/1789244004492-477991861.png)

*That layout limits how much damage one bad disk can cause across the whole broker.*

Kafka Installation back in Module 3 briefly touched on log directory configuration. Partition failure is exactly where that setup choice starts to matter in practice.

---

## 3. What Saves The Data

Every partition that matters has replicas sitting on other brokers entirely. That is the whole reason replication factor exists in the first place.

![One broker's copy of a partition going offline while two healthy copies on other brokers keep the partition fully available](../images/kafka-a-to-z-partition-failure/1789244004638-826809497.png)

*A single partition failure rarely means real data loss since the surviving replicas already hold everything.*

If the failed replica happened to be the leader Leader election runs exactly the same way it does during a broker failure. It just handles one partition instead of many.

> 💡 **Think**
> 
> A partition has replication factor three spread across three different brokers. One broker's disk for just that partition fails. Roughly how many other partitions on that same broker would you expect to be affected.

None assuming those other partitions live on a different disk. That isolation is exactly the payoff of spreading storage across multiple log directories.

---

## 4. Detecting And Recovering From The Failure

A broker actively checks the health of its own log segments and notices things like checksum mismatches or disk write errors on its own.

![A broker detecting a corrupted log segment reporting the failed replica to the controller then eventually rebuilding a fresh replica from surviving copies](../images/kafka-a-to-z-partition-failure/1789244004786-849319034.png)

*Recovery here looks a lot like replacing a follower that fell far behind. The trigger is corruption this time instead of simple lag.*

The broker reports that replica as failed and the controller removes it from the partition's ISR immediately. ISR already covered this exact removal mechanism for a lagging follower.

Once an operator replaces the bad disk or fixes the underlying issue a brand new empty replica starts fetching a full copy from the surviving replicas and eventually rejoins the ISR.

---

## 5. When Every Replica Fails Together

The genuinely bad outcome is every replica of one partition failing at the same time. That leaves nothing for the controller to promote at all.

![Every replica of a partition failing at once with no leader electable and the partition counted in OfflinePartitionCount](../images/kafka-a-to-z-partition-failure/1789244004963-131013652.png)

*Real visible downtime finally enters the picture in this rare case.*

Kafka exposes exactly this scenario through the OfflinePartitionCount metric. It sits alongside UnderReplicatedPartitions as one of the most important numbers to watch on any cluster.

> **Note**
> 
> A nonzero OfflinePartitionCount is far more urgent than a nonzero UnderReplicatedPartitions count. Under-replicated means degraded. Offline means that partition is actually unavailable right now.

---

## 6. Why This Failure Mode Is So Common

Disks fail far more often than entire servers do in practice. A hard drive or SSD wearing out over years of writes is a routine event on any large fleet of machines.

That is exactly why Kafka treats partition-level failure as its own distinct scenario rather than folding it entirely into broker failure. The two happen for different reasons and at very different rates.

> **Note**
> 
> Cloud environments running Kafka on managed block storage shift some of this risk to the cloud provider but the same broker-side detection and recovery logic still applies underneath.

---

## 7. The Role Of Replica Placement

Replica placement decides which brokers and which disks end up holding copies of the same partition. Getting this wrong can quietly undermine the whole point of replication.

Placing two replicas of the same partition on disks that share a failure domain like the same physical drive array defeats replication even with a healthy replication factor set on paper.

#### 1. Kafka's Own Placement Rules

Kafka's default replica placement already avoids putting two replicas of the same partition on the same broker. Rack awareness extends that same idea to physical racks and zones.

Neither of those rules protects against two replicas sharing the exact same disk within one broker though. That concern lives at a different layer entirely.

---

## 8. Operator Response To A Partition Failure

An operator investigating a partition failure alert usually starts with kafka-topics.sh describe to see the current ISR and full replica list side by side for that specific partition.

A missing broker from the ISR points straight at the failed replica. Broker logs on that specific machine then show the actual disk error or corruption event that triggered it.

This same describe command remains useful throughout the recovery process to confirm the ISR is actually growing back once the fix is in place.

#### 1. Fixing The Underlying Disk

Sometimes the fix is as simple as freeing up disk space. Sometimes it means replacing failing hardware entirely before Kafka can safely use that log directory again.

Neither path is something Kafka itself handles. Both remain squarely an operator's or an infrastructure team's responsibility outside of Kafka's own logic.

Either way the broker itself usually needs a restart or a log directory reassignment before the replica can start fresh and begin catching up again.

A well run cluster tracks disk health metrics ahead of time so this whole process starts before a partition ever actually fails outright.

---

## 9. Reassigning A Partition Away From A Bad Disk

Kafka includes a partition reassignment tool that can move a replica off a failing disk entirely and onto a healthy one without waiting for the disk to be physically repaired first.

That reassignment triggers the exact same full-copy fetch process described earlier. It just aims at a different destination chosen by the operator instead of the original broker.

> 💡 **Think**
> 
> A partition reassignment moves a large replica to a brand new empty location. What do you think happens to read and write availability for that partition while the copy is still in progress.

Nothing changes for availability. The existing healthy replicas keep serving reads and writes normally the entire time the new copy is being built in the background.

Only once the new replica fully catches up does the operator remove the old failing one from the assignment. That completes the move cleanly.

---

## 10. A Quick Recap

Partition failure is the narrow and common case of one replica breaking while its broker stays healthy. It usually stays invisible to applications thanks to surviving replicas on other brokers and only becomes real downtime if every replica fails together.

Data durability comes up next and pulls replication factor and ISR and acks together into the fuller picture of exactly what guarantee Kafka can make about never losing a record.

---

## 11. A Simple Way To Picture Partition Failure

Think of a library where the same book exists in three separate branches. One branch's copy gets water damaged in a leak.

Readers at the other two branches never notice a thing. Someone eventually orders a fresh copy for the damaged branch by photocopying one of the two undamaged ones.

Only if water damaged the copies in all three branches at once would the book actually become unavailable anywhere in the library system.

That library picture captures the entire idea behind this topic in one image. Redundancy quietly absorbs the routine damage before anyone reading the book ever notices.

---

## 12. Partition Failure And Consumer Behavior

A consumer reading from a partition whose leader just failed sees the exact same brief pause and retry pattern already covered for a normal leader election.

Consumer offsets are unaffected by any of this since offsets live independently in the consumer group's committed offset storage rather than inside the partition's replicas themselves.

> **Note**
> 
> A consumer resuming after this kind of failure picks up exactly where its last committed offset left off with no special handling required on the application side.

---

## 13. Common Questions

#### 1. Does Partition Failure Ever Cause Data Loss

Only if every replica of that partition failed together or if the lost replica held data other replicas had not yet copied. A healthy replication factor makes both cases rare in practice.

#### 2. Is A Full Disk The Same As A Corrupted Disk

Not exactly but both can produce the same outcome for Kafka. A full disk can no longer accept new writes for the partitions stored there and gets treated as a failure until space is freed.

#### 3. Can Kafka Detect Corruption Before A Consumer Reads Bad Data

Yes. Every record batch carries a checksum. A broker or client reading a corrupted batch detects the mismatch immediately rather than silently serving damaged data.

#### 4. Does Increasing Replication Factor Reduce The Chance Of Partition Failure

It does not stop disks from failing but it does reduce the chance every single replica fails at the same time. That exact event is what turns into real downtime.

#### 5. Should An Operator Manually Trigger Leader Election After A Partition Failure

Usually not needed. Leader election already runs automatically the moment a leader replica fails so manual intervention is normally reserved for the follow-up cleanup like reassigning a replica to a healthy disk.

#### 6. Does Partition Failure Ever Repeat On The Same Disk

It can if the underlying hardware problem never actually gets fixed. Repeated failures on the same disk are usually a strong signal that the disk itself needs replacing rather than just monitoring.

#### 7. Does Kafka Ever Auto Heal A Partition Without Any Operator Action

Only up to a point. It automatically demotes a bad replica out of the ISR and elects a new leader on its own but it never automatically fixes the underlying disk or hardware problem behind it.

#### 8. Is A Partition Failure Logged Anywhere An Operator Would See It

Yes. Broker logs record the specific error along with which log directory and partition were affected. That gives an operator everything needed to trace the root cause quickly.

#### 9. Does A Consumer Group Rebalance If A Partition Fails

No. A partition-level replica failure has nothing to do with consumer group membership. Rebalancing only happens for the reasons covered back in Module 8.

#### 10. Can Partition Failure Happen On A Brand New Broker

Yes. Age is not a requirement. Bad hardware straight out of the box or a misconfigured disk can trigger the exact same failure pattern on day one of a broker's life.

#### 11. What Is The Single Best Defense Against Partition Failure Turning Into Downtime

A healthy replication factor spread across enough separate brokers and disks. Nothing else in this topic matters as much as simply having genuine independent copies ready to go.

