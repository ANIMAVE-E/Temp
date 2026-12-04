# Partition assignment

*Kafka A to Z › Consumer Groups*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-8-consumer-groups/kafka-a-to-z-partition-assignment

Partition assignment is the actual computation that decides which specific partition goes to which specific consumer inside a group. What is partition assignment in plain terms. It is the concrete algorithm that turns the group coordinator's raw membership list into a real working split of partitions.

Consumer group concept and Group ID both mentioned exclusive ownership and assignment only at a survey level. Each promised this topic would open the real mechanics up fully. This topic finally delivers on that.

Nothing here changes how an application calls subscribe(). It only explains the protocol and the algorithms running behind that call once several consumers share a group.

Understanding this mechanism thoroughly turns a mysterious uneven workload into a diagnosable configuration choice worth revisiting deliberately.

---

## 1. The JoinGroup And SyncGroup Protocol

Assignment is not computed by the coordinator broker itself. It happens through a specific two phase exchange between the coordinator and one particular member of the group.

![Members sending JoinGroup with their supported strategies then the coordinator picking a group leader then that leader computing the actual assignment then the leader sending it back through SyncGroup and finally the coordinator distributing it to every member](../images/kafka-a-to-z-partition-assignment/1789208653807-490145844.png)

*This protocol runs every time membership changes. This is exactly the moment a rebalance is happening underneath the surface.*

Every member sends a JoinGroup request listing which assignment strategies it supports. The coordinator collects these and designates one member as the group leader responsible for computing the real assignment.

The leader receives the full membership list and topic metadata from the coordinator. It runs the actual assignment algorithm locally and sends the completed result back through a SyncGroup request.

The coordinator then distributes that same computed assignment to every other member through their own SyncGroup responses. Every consumer ends up with a consistent view of who owns what as a result.

---

## 2. Why A Regular Member Computes The Assignment

This design choice surprises many people the first time they learn it. The coordinator broker deliberately does not compute the assignment itself.

> 💡 **Why push this computation onto a client rather than the broker**
> 
> Keeping assignment logic on the client side lets an application plug in a custom assignor without ever needing a broker upgrade or configuration change. It also keeps the broker's coordinator role simpler and focused purely on tracking membership and relaying messages rather than running potentially complex assignment algorithms itself.

This is exactly why an application can configure a custom partition.assignment.strategy on the client side alone. This would be far harder to support if the broker owned this computation instead.

---

## 3. The Range Assignor

The Range assignor is one of the oldest and simplest strategies. It assigns contiguous blocks of partition numbers to each consumer.

![A topic with six partitions and two consumers where Range assigns Partitions 0 through 2 to Consumer 1 and Partitions 3 through 5 to Consumer 2](../images/kafka-a-to-z-partition-assignment/1789208654301-461326672.png)

*This contiguous block approach is simple to reason about but has a real weakness covered fully in the multi topic section below.*

Range sorts a topic's partitions numerically and divides them into contiguous ranges one range per consumer. Each consumer gets a clean unbroken block of partition numbers this way.

This approach works fine for a single topic but becomes uneven once a consumer subscribes to several topics at once. The multi topic skew section below walks through this limitation in detail.

---

## 4. The RoundRobin Assignor

RoundRobin takes a different approach. It spreads partitions across consumers one at a time in sequence rather than in contiguous blocks.

![The same six partitions and two consumers where RoundRobin assigns Partitions 0 2 and 4 to Consumer 1 and Partitions 1 3 and 5 to Consumer 2](../images/kafka-a-to-z-partition-assignment/1789208654416-938248632.png)

*This distribution pattern generally balances partition count more evenly across consumers than Range does once multiple topics are involved.*

RoundRobin lists every partition across every subscribed topic together and hands them out to consumers one at a time in a repeating cycle. This spreads the total load more evenly than treating each topic separately.

The tradeoff is that RoundRobin requires every consumer in the group to subscribe to the exact same set of topics since it works from one combined partition list shared across the whole group.

---

## 5. The Multi Topic Skew Problem

Range's per topic contiguous block approach creates a genuine imbalance once a consumer group subscribes to more than one topic at the same time.

![A Range assignor applied separately across two topics giving Consumer 1 the low numbered partitions of both topics while Consumer 2 gets the high numbered partitions of both leaving Consumer 1 with more total partitions overall](../images/kafka-a-to-z-partition-assignment/1789208654487-654306547.png)

*This skew happens purely because Range computes its ranges independently per topic rather than considering the combined total across every subscribed topic.*

Since Range always gives the earlier numbered partitions to the earlier consumers within each topic independently the same consumer can end up first in line for every single topic's range. It accumulates a consistently larger total share this way.

RoundRobin avoids this specific problem by working from one combined list across every topic rather than computing separate ranges per topic. This is exactly why it usually balances multi topic subscriptions more evenly than Range does.

---

## 6. The Sticky Assignor's Minimal Disruption Goal

Both Range and RoundRobin recompute an assignment from scratch every time potentially reshuffling partitions that did not actually need to move. Sticky was designed specifically to avoid this.

![A prior assignment where a new assignment computed by Sticky keeps most of the prior pairings intact reassigning only the partitions that belonged to a member that actually changed](../images/kafka-a-to-z-partition-assignment/1789208654564-940575916.png)

*This minimal disruption goal directly reduces the real cost of a rebalance since a consumer keeping its existing partitions never has to pause and restart processing on them.*

Sticky tries to preserve as much of the previous assignment as possible while still achieving a fair balance. It only moves partitions away from a member that actually left or reduces an especially overloaded member's share.

This matters directly for the rebalance cost Consumer architecture already flagged as a real operational concern. Fewer partitions actually changing hands means less processing interruption during any given rebalance.

> **Sticky still fully recomputes assignment it just optimizes differently**
> 
> Sticky is not a partial update mechanism. It still runs a complete assignment computation on every rebalance the same way Range and RoundRobin do. It simply optimizes that computation to minimize how many partitions change owners compared to the previous assignment.

---

## 7. Configuring An Assignor In Practice

partition.assignment.strategy accepts a list of fully qualified assignor class names. This lets a consumer list several options in order of preference the same way it lists any other pluggable component.

Listing more than one strategy gives the JoinGroup protocol room to negotiate a common choice across a mixed group where different instances may have been deployed with slightly different configuration during a rolling update.

A team migrating from Range to Sticky can list both during a transition period letting older instances still running Range coexist briefly with newly deployed instances already configured for Sticky.

---

## 8. Writing A Custom Assignor

For a workload with genuinely unusual balancing needs beyond what the built in assignors offer implementing a custom one is a supported and fairly approachable path.

A custom assignor implements a straightforward interface receiving the full member and topic metadata and returning a partition to member mapping. This mirrors the same kind of interface based extensibility Deserialization already covered for custom deserializers.

> 💡 **When does a genuinely custom assignor actually make sense**
> 
> Most workloads are served well by Range RoundRobin or Sticky. A custom assignor earns its complexity when partitions carry meaningfully different real world weight and the built in assignors' pure partition-count balancing no longer reflects actual processing load fairly. Some partitions consistently holding much larger records than others is a good example of when this happens.

---

## 9. Common Partition Assignment Mistakes

- Using RoundRobin across consumers subscribed to different sets of topics and getting an unexpected or invalid assignment
- Assuming Range balances evenly across multiple topics without checking for the accumulation skew this topic already covered
- Never switching to Sticky for a workload where rebalance disruption is a real measured cost worth reducing
- Assuming the coordinator broker itself computes assignment rather than understanding the leader based client side computation this topic described

Every one of these traces back to picking an assignor without understanding the specific tradeoff each algorithm actually makes.

Reviewing this list before choosing partition.assignment.strategy for a new consumer group catches most of these before they ever cause a real imbalance.

---

## 10. Observing An Assignment In Practice

Standard Kafka tooling can display the actual current assignment for any consumer group showing exactly which partition each member currently owns at that moment.

Checking this output directly is the most reliable way to confirm whether a suspected imbalance is real rather than relying purely on downstream symptoms like uneven processing metrics across instances.

The Consumer group management topic later in this module covers this tooling in full practical depth including how to read and interpret its output for a real running cluster.

Building a habit of checking this output whenever a rebalance strategy changes confirms the new assignor is actually behaving the way its documented algorithm promises rather than assuming it based on theory alone.

---

## 11. Assignment And Rebalance Frequency Together

The choice of assignor interacts directly with how often a group actually rebalances since Sticky specifically was designed with frequent rebalancing scenarios in mind.

A group with genuinely stable long lived membership sees little practical benefit from Sticky's minimal disruption goal since rebalances rarely happen there in the first place.

A group scaling up and down frequently in response to changing load benefits meaningfully more from Sticky since each scaling event triggers exactly the kind of rebalance Sticky optimizes for. Consumer scaling later in this module covers this pattern in depth.

---

## 12. A Worked Example Fixing An Uneven Assignment

A team runs a consumer group subscribed to three different topics using the default Range assignor and notices one consumer instance consistently handling noticeably more traffic than the others.

Investigating the actual assignment reveals the exact skew pattern this topic already described. The same consumer lands in the earlier position across all three topics' independently computed ranges.

Switching partition.assignment.strategy to RoundRobin redistributes the combined partition list more evenly across every consumer. This immediately smooths out the traffic imbalance the team had been seeing.

The team later revisits this choice and moves to Sticky once they notice frequent membership changes during routine scaling events. They want to also minimize how many partitions actually move during each of those events.

---

## 13. Quick Answers To The First Questions

#### 1. What happens if the group leader itself fails right after being chosen

The coordinator detects this the same way it detects any member failure and triggers a fresh round of the JoinGroup protocol. It chooses a new leader from the remaining members to compute the assignment again.

#### 2. Can a group use more than one assignment strategy at once

A consumer can list several supported strategies in its JoinGroup request. The coordinator picks one that every member in the group actually supports in common.

#### 3. Does a custom assignor require changes on the broker side

No. Assignment computation happens entirely on the client side through the group leader so a custom assignor only needs to be added to the consumer application itself.

#### 4. Is Sticky always the better choice compared to Range or RoundRobin

Not universally though it is a reasonable default for most workloads. A team with very stable membership that rarely changes may see little practical difference from any of the three assignors.

#### 5. Does the assignment strategy affect which partitions get read first

No. The strategy only decides ownership rather than reading order. Poll mechanism already covered how records get fetched and returned once a consumer actually owns a given partition.

#### 6. Can the group leader see every member's individual configuration

It sees the metadata the coordinator forwards which is primarily subscribed topics and supported strategies rather than each member's full private configuration.

#### 7. Does changing partition.assignment.strategy require restarting every consumer in a group

Yes practically since every member needs to support and agree on a common strategy for the JoinGroup protocol to succeed cleanly during the next rebalance.

#### 8. Is the Cooperative rebalancing topic later in this module a different assignor entirely

It builds on these same assignor concepts but changes the surrounding rebalance protocol itself to reduce disruption even further. That topic covers this in its own full depth.

#### 9. Does the group leader role ever get reused across multiple rebalances

Not necessarily. A new JoinGroup round can designate a different member as leader each time depending on which members are present and how the coordinator selects among them.

#### 10. Can an assignment computation itself fail

Yes if the leader's assignor implementation throws an exception. This is treated as a JoinGroup failure and triggers the protocol to retry rather than leaving the group without any assignment at all.

#### 11. Does a larger group take noticeably longer to compute an assignment

For the built in assignors the computation itself stays fast even for a fairly large group since the underlying algorithms are simple list operations rather than anything computationally expensive.

---

**Key Takeaways**

- Partition assignment is computed by a designated group leader (a regular member) rather than by the coordinator broker itself.
- The JoinGroup and SyncGroup exchange is how the leader receives membership data and distributes the finished assignment to everyone.
- Range assigns contiguous partition blocks per topic while RoundRobin distributes one combined list across every subscribed topic.
- Range can accumulate a real imbalance once a group subscribes to multiple topics. RoundRobin generally avoids this issue.
- Sticky recomputes a full assignment on every rebalance but optimizes to preserve as many existing pairings as possible.
- Preserving existing pairings during a rebalance directly reduces the real processing disruption a partition reassignment causes.
- A custom assignor only requires client side changes since assignment computation never touches the broker's own logic.
- Choosing an assignor deliberately based on topic subscription pattern and rebalance frequency avoids most of the mistakes this topic covered.

