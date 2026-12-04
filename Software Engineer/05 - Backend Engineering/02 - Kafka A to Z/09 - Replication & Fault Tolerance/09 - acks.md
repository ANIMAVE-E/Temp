# acks

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-acks

acks is the producer setting that decides how many replicas must confirm a write before the producer considers it done. What does picking a value here actually cost or save. Speed on one side and safety on the other.

Data durability already introduced acks=1 and acks=all to explain where a record can silently get lost. The full picture including the third option that section skipped entirely comes next.

Every Kafka producer in existence sets this value one way or another whether the developer writing that code realized it or just accepted a default.

---

## 1. acks=0: Fire And Forget

acks=0 means the producer sends a record and moves on immediately without waiting for any response from the leader at all.

![A producer sending a record under acks zero and moving on instantly without waiting to hear back from the leader at all](../images/kafka-a-to-z-acks/1789276187160-531922309.png)

*The producer has zero confirmation the record ever reached anywhere. It might have. It might not have.*

This is the fastest possible option since there is nothing to wait for. It is also the riskiest since a lost network packet or a dead leader means the record simply vanishes with no error raised anywhere.

> **Note**
> 
> acks=0 is genuinely useful for workloads generating so much data that losing a small fraction barely registers such as raw sensor telemetry sampled at very high frequency.

---

## 2. acks=1: Leader Only

acks=1 means the producer waits for the leader alone to write the record before considering it done without waiting on any follower.

![A producer sending a record under acks one getting acknowledged the moment the leader writes it while followers copy it afterward unwaited on](../images/kafka-a-to-z-acks/1789276187521-922705969.png)

*Followers still copy the record. The producer just does not wait around to hear back from them.*

Data durability already walked through the exact risk here: a leader crashing right after acknowledging but before any follower copies the record loses it silently.

acks=1 sits as a middle ground. It runs faster than waiting on every replica and stays safer than not waiting on anyone at all.

---

## 3. acks=all: Every Current ISR Member

acks=all means the leader waits for every replica currently in the ISR to confirm the write before acknowledging the producer.

![A producer sending a record under acks all with the leader waiting for both followers to confirm before acknowledging back to the producer](../images/kafka-a-to-z-acks/1789276187683-487223398.png)

*The producer only hears back once the record genuinely exists on more than one broker.*

ISR already explained that this waits on the current ISR rather than the full replication factor. min.insync.replicas exists specifically to stop that ISR from shrinking too far for this setting to mean much.

---

## 4. The Real Cost Difference

Every step from acks=0 toward acks=all trades speed for safety in a very direct way. There is no free option that gives both.

![acks zero as lowest latency and highest throughput with no durability moving up through acks one to acks all as highest latency and strongest durability](../images/kafka-a-to-z-acks/1789276187795-423645972.png)

*A producer sending millions of tiny records per second feels this tradeoff far more than one sending a few records per minute.*

acks=0 adds essentially no latency at all. acks=1 adds one network round trip to the leader. acks=all adds however long the slowest current ISR member takes to confirm.

> 💡 **Think**
> 
> A cluster has a slow follower sitting right at the edge of falling out of the ISR. How would that specific follower affect acks=all latency compared to acks=1 latency for the exact same write.

acks=1 would not notice that slow follower at all since it never waits on followers in the first place. acks=all would feel every bit of that follower's slowness directly since the leader cannot acknowledge until it confirms.

---

## 5. How acks Interacts With Retries

A producer's retry behavior depends heavily on which acks value is set since retries only make sense when a producer actually knows something went wrong.

![A producer under acks all either getting a timeout an explicit NotEnoughReplicas error or a successful acknowledgment each triggering different retry behavior](../images/kafka-a-to-z-acks/1789276187886-865684366.png)

*acks=0 gives a producer nothing to retry against since it never learns whether anything failed in the first place.*

acks=1 and acks=all both give the producer a real signal such as a timeout or an explicit error that something needs retrying. That signal is exactly what acks=0 gives up in exchange for its speed.

---

## 6. How To Actually Set acks In Code

A Java producer sets it through the acks property in its configuration and accepts the string values 0 or 1 or all rather than a plain number for the last option.

Most other language clients follow this exact same naming since acks is a wire-protocol level concept rather than something each client library reinvents on its own.

> **Note**
> 
> Some older documentation still shows acks=-1 instead of acks=all. Both mean exactly the same thing since -1 was the original numeric value all later got aliased to for readability.

---

## 7. A Note On Kafka Streams And Connect

Higher-level tools built on top of the plain Kafka producer such as Kafka Streams and Kafka Connect generally default to the strongest acks setting internally to protect the guarantees they promise on top.

A developer using those tools rarely configures acks directly at all since the framework itself already made that call as part of its own reliability contract.

Overriding that default usually requires deliberately opting out of a stronger guarantee the framework was built specifically to provide.

---

## 8. Choosing acks For A Specific Workload

A good starting question is simple: what actually happens if this specific record gets lost. The answer usually points straight at the right acks value.

A lost order confirmation could mean real financial or legal trouble. A lost debug log line means almost nothing to anyone.

Framing the decision this way turns an abstract configuration choice into a concrete business question anyone on the team can reason about.

#### 1. A Concrete Example

A ride-hailing app might run acks=all for its trip-completion topic while running acks=1 for its driver-location-ping topic since losing one GPS ping barely matters while losing a completed trip record could affect billing.

#### 2. A Practical Rule Of Thumb

Default to acks=all for anything touching money or user data or compliance. Consider acks=1 or acks=0 only after measuring that the extra latency from acks=all is a genuine proven bottleneck.

Guessing at that bottleneck ahead of time usually leads teams to weaken durability for a performance problem that never actually shows up in production.

Measuring first and adjusting later keeps the decision grounded in real numbers rather than assumptions made before the system ever saw real traffic.

---

## 9. A Quick Recap

acks=0 trades away almost all durability for maximum speed. acks=1 offers a practical middle ground with one specific known risk. acks=all closes that risk at the cost of extra latency tied directly to the current ISR's health.

min.insync.replicas closes out this module and covers the floor setting that keeps acks=all honest even when the ISR starts shrinking.

---

## 10. acks And Idempotent Producers

Kafka's idempotent producer feature avoids duplicate records when a producer retries a write that actually succeeded but whose acknowledgment got lost in transit.

This is a subtle but real failure mode acks alone does not fully solve on its own since a producer that never hears back cannot tell success from failure without extra help.

That feature requires acks=all internally. A producer cannot get idempotence guarantees while also running acks=0 or acks=1 at the same time.

Producer idempotence and exactly once semantics both appear later in this course and build directly on top of the acks=all foundation established right here.

#### 1. Why That Restriction Exists

Idempotence relies on the broker tracking exact sequence numbers per producer. That tracking only makes sense if every write is fully confirmed before the producer decides whether to retry.

Without that confirmation the broker could not reliably tell a genuine retry apart from an entirely new record. That would defeat the whole point of idempotence.

---

## 11. A Common Misunderstanding

Some developers assume acks=all guarantees a producer never has to retry anything. That is backwards. acks=all actually increases how often a producer sees a timeout under load since it waits on more brokers.

> 💡 **Think**
> 
> A producer under acks=all sees more timeouts than the same producer running acks=1 against the same cluster. Does that mean acks=all is less reliable overall.

No. Those extra timeouts are the system being honest about how long real confirmation takes. acks=1 hides that same underlying slowness by simply not waiting to notice it.

A cluster feels the exact same underlying load either way. acks=all simply surfaces that reality to the producer instead of quietly absorbing it.

---

## 12. Common Questions

#### 1. Does acks Interact With Batching

Yes indirectly. A producer batching many records together still applies one acks value per batch. The entire batch waits on whatever confirmation level acks demands before any record in it counts as done.

#### 2. Is acks A Broker Setting Or A Producer Setting

It is a producer setting. Different producers writing to the exact same topic can use completely different acks values since the choice lives entirely on the client side.

#### 3. Does acks Affect Consumers At All

Not directly. acks only shapes what a producer waits for before considering a write done. A consumer reading that record later has no visibility into which acks value produced it.

The only indirect effect shows up if a lower acks value ever caused a record to go missing. A consumer would then simply never see that record exist at all.

#### 4. What Is The Default acks Value

Modern Kafka producer clients default to acks=all. That reflects a shift toward safer defaults over the years as durability concerns became better understood industry wide.

Older client versions once defaulted to acks=1 instead so an application still running an old library version may be running a weaker guarantee than a developer might expect.

#### 5. Can acks=all Ever Be As Fast As acks=1

In practice rarely though a cluster with a very small and consistently healthy ISR can come close. The gap only really disappears entirely if there is just one broker meaning no followers to wait on at all.

#### 6. Does Compression Change Anything About acks

No. Compression shrinks the bytes sent over the wire but has nothing to do with how many replicas must confirm a write. The two settings operate completely independently of each other.

#### 7. Does A Higher Replication Factor Slow Down acks=all Even More

Not directly since acks=all only waits on the current ISR and not every replica that exists. A higher replication factor mostly affects how many replicas could join that ISR and not how many it must wait on right now.

#### 8. Should acks Match Across Every Topic In A Cluster

No. Different topics usually carry different levels of importance so setting acks per producer per topic based on that importance makes far more sense than one blanket value everywhere.

#### 9. Does A Producer Need Special Permissions To Use acks=all

No special permission is required. Any producer can request acks=all. The only requirement is that the topic's min.insync.replicas setting must actually be satisfiable by the current cluster.

min.insync.replicas covers exactly what happens when that requirement cannot be met at the moment a write comes in.

---

## 13. A Simple Way To Picture acks

Think of texting a friend to confirm a plan. acks=0 is sending the text and immediately walking away from your phone without checking anything.

acks=1 is waiting just long enough to see the message show as delivered on your own phone. acks=all is waiting until your friend actually replies back confirming they saw it too.

Only that last option tells you the plan is genuinely locked in on both sides. It is also the one that takes the longest to get.

