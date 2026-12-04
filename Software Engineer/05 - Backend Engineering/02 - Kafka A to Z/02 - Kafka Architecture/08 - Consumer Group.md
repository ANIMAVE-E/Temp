# Consumer Group

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-consumer-group

Every earlier topic mentioned a consumer group in passing as the thing that lets several consumers split up a topic's partitions. That was enough to keep moving forward. It skipped entirely how that split actually gets decided and what happens the moment it needs to change.

A consumer group is really a small coordination protocol running on top of ordinary consumers and understanding it properly explains a huge share of the strange behavior people encounter with rebalances and stuck partitions.

---

## 1. What A Consumer Group Actually Coordinates

A consumer group is simply a set of consumers sharing the same group id and cooperating to divide up the work of reading a topic's partitions so that each partition is only ever handled by one member of that group at a time.

![A consumer group called checkout-service with three consumers each owning two of the topic's six partitions](../images/kafka-a-to-z-consumer-group/1788853796612-425676646.png)

*Every partition has exactly one owner inside a group at any moment. No two consumers in the same group ever process the same partition at the same time.*

This single rule, one partition per group member at a time, is the entire reason a consumer group can scale reading throughput. Adding another member to the group means Kafka can hand it a partition nobody else in that group is currently reading.

A group is identified purely by its group id, a plain string every member configures identically. There is no separate registration step beyond simply connecting with that shared id.

Remember that this rule only applies within one group. A second completely separate consumer group reading the exact same topic gets its own independent full copy of every partition assignment with no relationship to the first group at all.

---

## 2. The Group Coordinator: One Broker Per Group

Somebody has to actually track group membership and decide the assignment. That job falls to one specific broker per group called the group coordinator, chosen by hashing the group's id.

![The orders-service consumer group hashing to broker two as its coordinator while the payments-service group hashes to broker three](../images/kafka-a-to-z-consumer-group/1788853797205-590149798.png)

*Different groups can and usually do end up with different coordinator brokers, spreading this coordination work across the cluster rather than piling it onto one machine.*

The coordinator is where every heartbeat from the previous topic actually lands. It is also the broker that decides when a member has gone quiet long enough to be removed and the one that runs the rebalance whenever group membership changes.

A consumer discovers its group's coordinator automatically as part of joining and simply reconnects to a different broker if that coordinator ever changes, with no manual configuration required on the application's part.

This is a different responsibility from the cluster wide controller covered earlier in this series. The controller manages cluster metadata for every broker and every topic. A group coordinator only manages the membership and assignment for the one specific consumer group it was chosen for.

A busy cluster running thousands of consumer groups naturally spreads their coordinators across many brokers through this hashing scheme rather than concentrating all of that coordination traffic onto one unlucky machine.

---

## 3. Assignment Strategies: How Partitions Actually Get Split

Deciding which specific consumer gets which specific partition is not a fixed rule built into Kafka. It is a pluggable strategy and different strategies make different tradeoffs.

- Range assigns partitions based on partition number ranges per topic, which can unevenly load a consumer subscribed to several topics
- Round robin spreads partitions across consumers evenly regardless of which topic they came from
- Sticky tries to keep as much of the previous assignment intact as possible when membership changes to minimize disruption
- Cooperative sticky builds on sticky assignment while also changing how the rebalance itself is carried out, covered in the next two sections

Most teams never need to choose between these by hand since modern client defaults lean toward the sticky family specifically because minimizing needless partition movement during a rebalance tends to be the right instinct for most workloads.

Switching assignment strategy on an already running group is not something to do casually since every member of a group needs to agree on the same strategy to coordinate correctly together.

---

## 4. Eager Rebalancing: The Original Stop The World Approach

Kafka's original rebalancing protocol takes a blunt approach the moment group membership changes for any reason including a consumer joining leaving or simply being deemed dead.

![Consumer three leaving triggers every consumer in the group to revoke all of its partitions before the coordinator reassigns everything from scratch across the remaining consumers](../images/kafka-a-to-z-consumer-group/1788853796924-680247784.png)

*Eager rebalancing throws away the entire existing assignment first even for partitions that never needed to move at all.*

Every single member of the group revokes every partition it currently owns, even ones that have nothing to do with whatever change triggered the rebalance. Only after that full revocation does the coordinator compute a brand new assignment from scratch.

This means a group of ten consumers where just one crashes still pauses all ten of them briefly while the whole group re-coordinates, even though nine of those consumers were working perfectly fine the entire time.

---

## 5. Cooperative Sticky Rebalancing: A Kinder Rebalance

A newer rebalancing protocol called cooperative rebalancing fixes exactly this waste by only touching the specific partitions that actually need to move rather than revoking everything from everyone.

![Consumer three leaving triggers only its own partitions to be revoked while consumer one and consumer two keep processing without interruption before the freed partitions move to them](../images/kafka-a-to-z-consumer-group/1788853797015-987888127.png)

*Only the partitions actually affected by the membership change ever pause. Every unaffected consumer keeps working the entire time.*

The two consumers that were never going to lose or gain a partition in this rebalance simply keep processing the whole time. Only the specific partitions changing hands go through a brief pause.

> **Cooperative rebalancing usually takes more than one round**
> 
> Rather than reshuffling everything in one atomic step cooperative rebalancing can take a couple of back and forth rounds with the coordinator to settle on a final assignment. This is a deliberate tradeoff. It sacrifices doing everything in one single step in exchange for never pausing a consumer that does not actually need to be touched.

Modern Kafka clients default to a cooperative sticky assignor specifically because this reduced disruption tends to matter more in practice than finishing a rebalance in the fewest possible steps.

---

## 6. What Actually Triggers A Rebalance

- A new consumer joining the group for the first time
- An existing consumer leaving cleanly through a graceful shutdown
- A consumer being declared dead after missing heartbeats past session.timeout.ms
- A consumer being declared stuck after exceeding max.poll.interval.ms between polls
- The topic itself gaining new partitions that need to be distributed

Notice how many of these are ordinary and expected events rather than failures. A rolling deployment restarting consumers one at a time triggers a rebalance for every single restart which is exactly the scenario the next section addresses directly.

---

## 7. Static Membership: Skipping Unnecessary Rebalances

A rolling deployment that restarts consumer instances one at a time for an ordinary code update can accidentally trigger a full rebalance for every single restart even though every consumer is coming right back within seconds.

![A consumer restarting quickly with the same configured instance id rejoining the group coordinator which recognizes it and returns its exact same partitions without triggering a rebalance](../images/kafka-a-to-z-consumer-group/1788853797115-231100847.png)

*Giving a consumer a stable identity lets the coordinator recognize it is the same member coming right back rather than treating it as a brand new one.*

Setting group.instance.id gives a consumer a stable identity that survives a restart. When that consumer reconnects quickly enough the coordinator recognizes it as the same member returning rather than a departure followed by a fresh arrival.

This identity is typically tied to a specific deployment slot such as pod three of a Kubernetes deployment rather than to any single running process, since the whole point is recognizing the same logical worker across restarts.

This lets a whole rolling deployment finish with far fewer disruptive rebalances since each restarting instance quietly resumes its prior assignment instead of triggering the group to reshuffle every single time.

Static membership is not free of tradeoffs. A statically registered consumer that never comes back at all still occupies its assigned partitions until a separate timeout eventually gives up on it, which is longer than the ordinary departure path would take.

This tradeoff is usually worth accepting for any deployment that restarts frequently and predictably, since the disruption saved across many routine restarts tends to far outweigh the slightly slower recovery from the rare case of a genuine permanent loss.

---

## 8. Watching A Rebalance Happen In Practice

Client libraries expose listener hooks that fire right before partitions are revoked from a consumer and right after new partitions are assigned to it, giving application code a chance to react to a rebalance rather than being caught off guard by it.

A common use for the revoke hook is committing any in progress offset immediately before losing a partition so no already processed work gets silently replayed by whichever consumer picks that partition up next.

A common use for the assign hook is initializing any per partition local state such as an in memory cache that needs to start fresh for a partition this consumer has not previously owned.

Both hooks fire synchronously as part of the rebalance itself, which means slow code inside either one directly delays how quickly the rest of the group can finish rebalancing and resume normal processing.

Ignoring these hooks entirely is fine for simple stateless processing. Any consumer keeping meaningful local state per partition should treat these hooks as required rather than optional.

---

## 9. Diagnosing A Group Stuck In Constant Rebalancing

A group that never seems to settle into a stable assignment and instead rebalances over and over is one of the more disruptive patterns a team can run into since consumption barely makes forward progress between rebalances.

The most common cause traces directly back to the previous topic. One or more consumers are exceeding max.poll.interval.ms repeatedly, getting kicked out, rejoining, getting assigned partitions, and promptly exceeding the interval again.

- Check whether any consumer's per batch processing time is close to or exceeding max.poll.interval.ms
- Check whether consumers are crash looping due to an unrelated application bug and repeatedly leaving and rejoining
- Check whether two unrelated deployments are unintentionally sharing the same group id
- Check whether static membership would help if this is a frequent rolling deployment scenario

Fixing the underlying cause almost always resolves the constant rebalancing entirely since the rebalancing itself is a symptom, not the root problem, in nearly every real case like this.

---

## 10. Consumer Groups And The Publish Subscribe Pattern

A single topic read by several independent consumer groups is exactly how Kafka implements the classic publish subscribe pattern where one event needs to reach several completely different systems.

A fraud detection group and an analytics group can both read every message in an orders topic in full, entirely independently, each one splitting the work across its own members without ever interfering with the other group's progress.

This is the same idea from the very first topic in this series expressed with the vocabulary this topic just built. Multiple consumer groups reading the same topic is the shared shelf model in action.

Nothing about the producer writing that one message changes based on how many groups end up reading it. A producer writes into a topic exactly once regardless of whether one group or twenty groups are subscribed to it.

---

## 11. Sizing A Consumer Group Correctly

The partition topic already established that a topic's partition count sets a hard ceiling on how many members a group can usefully have. A group with more members than partitions leaves some members permanently idle.

The reverse extreme also has a real cost. A group with far fewer members than partitions means each member is juggling several partitions worth of processing which can be perfectly fine or can become a bottleneck depending on how heavy the per message work actually is.

A healthy group size sits close enough to the partition count that consumer lag stays flat under normal load while leaving a small amount of headroom for one member briefly being slow or restarting without the whole group falling behind.

Revisiting group size is worth doing whenever traffic grows meaningfully rather than treating whatever size a team started with as permanent. A group sized correctly a year ago can easily be undersized for today's real volume.

---

## 12. Common Consumer Group Mistakes

- Running more consumer instances than a topic has partitions and leaving some permanently idle
- Two unrelated applications accidentally sharing the same group id and splitting work neither one intended to share
- Assuming a rebalance is always a sign of failure rather than an ordinary part of scaling or deploying
- Skipping static membership for a frequently restarted deployment and paying for unnecessary rebalances repeatedly

Most of these surface as either mysteriously idle consumers or unexpectedly frequent rebalances, both of which trace back to the group's membership and sizing rather than to any deeper bug in application code.

A short review of current group size, group id naming, and rebalance frequency during a regular operational check catches nearly all of these well before they turn into a real incident.

---

## 13. Quick Answers To The First Questions

#### 1. Can a consumer belong to more than one consumer group at once

Yes. A single consumer instance can subscribe under different group ids in separate client instances if an application genuinely needs that, though most applications keep one consumer instance tied to exactly one group for simplicity.

#### 2. Does the group coordinator store the actual messages being consumed

No. The coordinator only tracks membership heartbeats and assignment. The actual committed offsets live in the internal consumer offsets topic covered in the earlier offset topic, separate from the coordinator's own bookkeeping.

#### 3. What happens if the broker acting as group coordinator crashes

Another broker is chosen as the new coordinator for that group using the same hashing scheme, and members re-discover it automatically the next time they need to communicate with the coordinator.

#### 4. Is cooperative rebalancing automatically used just by upgrading the Kafka broker version

No. The client library's consumer configuration decides which assignor and rebalance protocol gets used. A broker upgrade alone does not change what an existing consumer application is already configured to do.

#### 5. Does a consumer group need to be created explicitly before use

No. A consumer group comes into existence the moment the first consumer connects using that group id. There is no separate creation step the way there is for a topic.

#### 6. Can a consumer group have more members than a topic has partitions

Yes, though the extra members simply sit idle with no partitions assigned. Kafka never splits one partition across two consumers in the same group no matter how many members are waiting.

#### 7. Do the revoke and assign listener hooks fire during every rebalance

Yes, for whichever consumer is actually gaining or losing partitions in that particular rebalance. A consumer unaffected by a cooperative rebalance simply never has either hook triggered for it.

#### 8. Is a consumer group specific to one topic

No. A single consumer group can subscribe to and split the partitions of several different topics at once, with its overall membership shared across all of them rather than tracked separately per topic.

---

**Key Takeaways**

- A consumer group ensures each partition has exactly one owner within that group at a time, which is the entire mechanism behind scaling read throughput across several consumers.
- One broker per group, chosen by hashing the group id, acts as its coordinator tracking membership and running rebalances for that group specifically.
- Eager rebalancing revokes every partition from every member on any membership change. Cooperative sticky rebalancing only touches the partitions actually affected, leaving unaffected consumers running.
- A rebalance triggers on joins, clean departures, missed heartbeats, exceeded poll intervals, and topic partition growth. Most of these are ordinary events rather than failures.
- Static membership through group.instance.id lets a quickly restarting consumer resume its prior assignment without triggering a full rebalance, which matters a lot during rolling deployments.
- Multiple independent consumer groups reading the same topic is exactly how Kafka implements publish subscribe fan out, with each group's progress entirely separate from every other group's.
- Revoke and assign listener hooks let application code react to a rebalance, which matters most for a consumer holding meaningful per partition local state.
- A group stuck in constant rebalancing is almost always a symptom of consumers exceeding max.poll.interval.ms or crash looping rather than a Kafka level bug.

