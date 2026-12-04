# min.insync.replicas

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-mininsyncreplicas

min.insync.replicas is the minimum number of replicas that must be in the ISR before Kafka accepts a write under acks=all. What problem does this one setting actually close. The exact gap where acks=all quietly loses its meaning as the ISR shrinks.

ISR and Data durability and acks all mentioned this setting as the floor protecting acks=all without ever showing its syntax or defaults. That coverage finally arrives here.

Being the final topic in this module it also ties replication factor and ISR and acks back together one more time before the course moves on.

---

## 1. What This Setting Actually Enforces

Replication factor sets the maximum size the ISR could ever reach. min.insync.replicas sets a hard minimum the ISR must stay at or above for acks=all writes to succeed at all.

![Replication factor three setting the ceiling and min.insync.replicas two setting the floor the ISR must stay above for writes to succeed](../images/kafka-a-to-z-mininsyncreplicas/1789277106247-916110639.png)

*An ISR sitting anywhere between the floor and the ceiling is perfectly healthy. Dropping below the floor is where trouble starts.*

A common setup runs replication factor 3 with min.insync.replicas 2. That lets the ISR shrink down to 2 members and still accept writes normally.

---

## 2. What Happens Below The Floor

If the ISR drops below min.insync.replicas any producer using acks=all gets its write rejected immediately with a NotEnoughReplicasException rather than a silent weaker acknowledgment.

![An ISR shrinking below the configured floor causing the leader to reject an incoming write with a NotEnoughReplicasException instead of accepting it](../images/kafka-a-to-z-mininsyncreplicas/1789277106579-902058561.png)

*Kafka refuses to quietly pretend a weaker guarantee is the one the producer actually asked for.*

That rejection is Kafka choosing honesty over availability at that exact moment. A producer sees the failure clearly and can decide how to react instead of trusting a silently degraded acknowledgment.

> 💡 **Think**
> 
> Without min.insync.replicas would acks=all still technically work if the ISR shrank down to just the leader. Think about what that acknowledgment would actually be worth at that point.

Yes it would still technically work but it would only be waiting on that one broker. That is exactly the risky single point of failure Data durability already warned about with acks=1. This route just arrives at it silently through ISR shrinkage instead.

---

## 3. Where This Setting Actually Lives

min.insync.replicas can be set as a broker-wide default applying to every topic or overridden individually on a specific topic's own configuration.

![A broker wide default min.insync.replicas value being overridden by a per topic configuration that takes priority for that specific topic](../images/kafka-a-to-z-mininsyncreplicas/1789277106702-192363291.png)

*A per-topic override always wins and lets different topics run different floors even on the exact same cluster.*

Setting it with kafka-configs.sh on a specific topic looks like: kafka-configs.sh --alter --topic orders --add-config min.insync.replicas=2.

Reading back the current value for that same topic uses the describe flag instead of alter. That confirms the override actually took effect before relying on it in production.

This per-topic flexibility is exactly what acks already flagged as important: not every topic deserves the same durability floor.

A cluster running dozens of topics might end up with just as many different floor values each one tuned to that specific topic's actual needs.

---

## 4. Working Through A Concrete Example

Replication factor 3 with min.insync.replicas 2 tolerates exactly one broker failure while still accepting writes normally.

![One broker failing leaving two replicas which still meets the floor of two while a second broker failing drops the count to one and writes get rejected](../images/kafka-a-to-z-mininsyncreplicas/1789277106825-879279639.png)

*A second simultaneous failure is what actually crosses the line from degraded but working into fully blocked.*

That second failure is not a design flaw. It is min.insync.replicas doing exactly its job: refusing to pretend a single remaining replica offers the durability acks=all promised.

Once at least one more replica catches up and rejoins the ISR the floor is met again and writes resume automatically with no manual intervention needed.

---

## 5. Wrapping Up Module 9

Every topic in this module built toward one single idea. min.insync.replicas is the piece that finally locks it into a hard enforceable rule rather than just a hope.

![Replication factor feeding into ISR feeding into acks feeding into min insync replicas together forming the full data durability guarantee](../images/kafka-a-to-z-mininsyncreplicas/1789277107002-24677734.png)

*Every one of these five topics only makes real sense once seen together like this.*

Broker failure and Partition failure showed what actually breaks. Leader election showed how Kafka recovers. Data durability and acks and this topic showed exactly what promise survives all of that.

---

## 6. Monitoring This Setting In Practice

kafka-topics.sh describe shows a partition's current ISR size right alongside its replica list. That makes it easy to spot when a partition sits dangerously close to its configured floor.

A well run cluster alerts an operator well before the ISR actually crosses the floor. That gives time to investigate a struggling broker before any writes start failing.

> **Note**
> 
> Watching UnderReplicatedPartitions from ISR alongside the specific min.insync.replicas value configured per topic gives a much clearer picture than checking either number alone.

---

## 7. Choosing The Right Floor For A Given Replication Factor

A useful rule many teams follow: set min.insync.replicas to replication factor minus one. That tolerates exactly one failure while still rejecting writes once things get worse than that.

Replication factor 3 with min.insync.replicas 2 follows this rule exactly. Replication factor 5 with min.insync.replicas 4 would follow the same pattern for a cluster wanting to survive two simultaneous failures instead of one.

#### 1. Why Not Just Always Use Replication Factor Minus One

It is a solid default but some teams intentionally choose a lower floor for topics where availability matters more than the marginal extra durability that stricter setting would buy.

A topic tolerating occasional data loss might even run min.insync.replicas 1 despite a replication factor of 3. It prioritizes uptime over the strictest possible durability.

---

## 8. A Quick Recap

min.insync.replicas is the hard floor stopping acks=all from silently weakening as the ISR shrinks. Configurable per broker or per topic it turns a would-be silent risk into a loud honest rejection.

Module 10 Kafka Configuration picks up next and covers the broader set of broker and producer and topic-level settings beyond just this one.

---

## 9. A Simple Way To Picture This Setting

Think of a jury requiring a minimum number of members present before it can deliver a verdict at all. Fewer members than that minimum and the whole process simply pauses.

min.insync.replicas plays that exact same role for a Kafka write. It is the smallest jury size Kafka will accept before calling a record durable.

A larger jury takes longer to assemble but produces a verdict everyone trusts more. A smaller jury reaches a verdict faster with a bit less confidence behind it.

Neither size is universally correct. The right size depends entirely on how much the verdict actually needs to be trusted for the situation at hand.

---

## 10. How This Interacts With Client-Side Retry Logic

A NotEnoughReplicasException is a retriable error by design. A well built producer catches it and retries after a short backoff rather than treating it as a permanent failure.

That retry usually succeeds within seconds once the ISR recovers since these dips tend to be brief unless something is seriously wrong with the cluster.

Building this retry logic well is just as important as picking the right floor value in the first place. A perfect configuration paired with a producer that gives up too early still loses records.

> 💡 **Think**
> 
> A producer keeps hitting NotEnoughReplicasException for several straight minutes rather than just a few seconds. What does that pattern suggest is actually happening in the cluster.

A brief dip recovers almost immediately on its own. Minutes of continuous failures points at a real ongoing problem such as a broker that never came back or a follower that cannot catch up at all.

That distinction matters for an operator deciding whether to wait it out or step in and investigate the cluster directly.

---

## 11. Common Questions

#### 1. What Is The Default Value For min.insync.replicas

The Kafka broker default is 1. That means acks=all technically only requires the leader alone unless this is explicitly raised. Most production clusters deliberately raise it to at least 2.

#### 2. Does This Setting Do Anything If acks Is Not Set To all

No. acks=0 and acks=1 never check this floor at all since neither of them waits on the full ISR in the first place. It only ever matters alongside acks=all.

#### 3. Can Raising min.insync.replicas Ever Hurt A Cluster

Yes if set too aggressively. Setting it equal to the full replication factor means even one lagging follower blocks every write. That trades away almost all availability for a small durability gain.

#### 4. Is There A Recommended Maximum For This Setting

A common guideline caps it at replication factor minus one. That keeps at least one broker of slack available before every single write starts blocking on a healthy cluster.

Going beyond that guideline is a valid choice for a genuinely extreme durability need but it comes with real availability tradeoffs worth understanding first.

#### 5. Is NotEnoughReplicasException The Only Related Error

There is a closely related NotEnoughReplicasAfterAppendException raised when the write itself succeeds on the leader but not enough followers confirm it in time. Both point at the same underlying floor being unmet.

#### 6. Does Changing This Setting Require A Broker Restart

No. A topic-level change through kafka-configs.sh applies immediately without restarting anything. Changing the broker-wide default does require a broker restart to take effect for topics still using that default.

#### 7. Does This Setting Exist On The Consumer Side Too

No equivalent setting exists for consumers. This is purely a producer-facing and broker-enforced concept tied entirely to the write path covered throughout this module.

#### 8. Does A Fresh New Topic Inherit The Broker Default Automatically

Yes. Any topic created without an explicit override simply inherits whatever the broker's current default happens to be at that moment.

Changing the broker default later never retroactively affects topics that already received an explicit per-topic override of their own.

#### 9. Can This Setting Be Different Across Partitions Of The Same Topic

No. It applies at the topic level and covers every partition of that topic identically. There is no way to set a different floor for individual partitions within one topic.

#### 10. Does A Higher min.insync.replicas Slow Down Reads

No. It only affects the write path under acks=all. Reads follow the high watermark rules covered in ISR and never wait on this floor at all.

#### 11. Does This Setting Ever Change Automatically On Its Own

No. It stays exactly at whatever value an operator configured until someone deliberately changes it again. Kafka never adjusts it automatically based on cluster conditions.

#### 12. What Happens If I Never Configure This Setting At All

It quietly stays at the broker default of 1 meaning acks=all offers far weaker protection than most teams assume until someone actually checks the configuration.

Checking this specific value is one of the first things worth verifying on any Kafka cluster claiming to run acks=all for durability.

---

## 12. What A New Kafka User Should Remember

If nothing else from this entire module sticks remember this one combination: replication factor 3 plus acks=all plus min.insync.replicas 2. That single setup covers the vast majority of real production needs.

Everything else in this module explains why that specific combination works. This setting is simply the last piece that makes the promise enforceable rather than optional.

Carrying that single number forward into every new Kafka cluster is worth more than memorizing every detail covered across this entire module.

Module 10 picks up right where this leaves off and moves into the wider world of Kafka configuration beyond just replication.

Nine topics and one closing floor setting later this module has covered exactly what makes Kafka trustworthy even when hardware inevitably fails.

