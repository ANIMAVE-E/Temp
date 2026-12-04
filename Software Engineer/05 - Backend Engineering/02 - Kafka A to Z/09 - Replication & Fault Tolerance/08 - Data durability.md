# Data durability

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-data-durability

Data durability is the actual promise Kafka can make about a record surviving failures once it has been written. What does that promise really depend on. Three separate settings working together rather than any single one alone.

Replication factor and ISR and acks each showed up earlier in this module as separate pieces. None of them alone tells the full story about whether a record is truly safe.

Understanding how these three combine is the difference between assuming your data is safe and actually knowing it.

---

## 1. The Three Settings That Decide Durability

Replication factor decides how many copies of a partition exist at all. ISR decides which of those copies are currently trusted as caught up. acks decides how many of those trusted copies must confirm before a write counts as done.

![Replication factor ISR and acks each feeding into the single combined guarantee called data durability](../images/kafka-a-to-z-data-durability/1789261490417-385431005.png)

*None of these three settings alone determines durability. The actual guarantee only emerges from all three together.*

A high replication factor means nothing if acks lets a producer move on before any copy besides the leader has the record.

---

## 2. Where A Record Can Actually Get Lost

acks=1 tells a producer to consider a write done the instant the leader alone has it without waiting for any follower.

![A producer getting acknowledged by the leader alone under acks equals one then the leader crashing before any follower copied the record](../images/kafka-a-to-z-data-durability/1789261490761-731330205.png)

*The producer believes the record is safe. It never actually made it anywhere but the one broker that just died.*

Broker failure already covered what happens to the cluster when a leader dies. This is the specific case where that failure also erases a record nobody thought was at risk.

> 💡 **Think**
> 
> A producer sets acks=1 and replication factor 5. Does that high replication factor protect against the exact scenario in the diagram above.

No. The record never reached any follower in the first place so having five possible copies does not help when only one ever existed to begin with.

---

## 3. Closing The Gap With acks=all

acks=all tells the leader to wait for every current ISR member to confirm the write before acknowledging the producer at all.

That single change removes the exact gap the previous section described since the record now exists on more than just the leader before the producer ever moves on.

acks is the next topic in this module and goes deeper into the full acks=0 versus acks=1 versus acks=all comparison this section only sketched.

---

## 4. Why ISR Size Still Matters Even With acks=all

acks=all only waits for the current ISR and not the full replication factor. A shrunk ISR quietly weakens the guarantee even with acks set correctly.

![A write being rejected once the ISR shrinks below min.insync.replicas versus accepted when the ISR still meets that floor](../images/kafka-a-to-z-data-durability/1789261491098-416668065.png)

*min.insync.replicas exists specifically to stop acks=all from silently becoming acks=1 in disguise.*

If the ISR ever shrinks down to just the leader acks=all technically still works. It is now only waiting on that one broker though and that is exactly the risky scenario from earlier in this topic.

min.insync.replicas sets a hard floor. If the ISR drops below that floor Kafka rejects the write outright with a NotEnoughReplicas error rather than quietly accepting a weaker guarantee.

---

## 5. Putting Together A Genuinely Durable Configuration

Replication factor 3 plus acks=all plus min.insync.replicas 2 together form one of the most common strong durability setups in real production clusters.

![A write requiring confirmation from at least two of three replicas surviving even if the leader itself later fails](../images/kafka-a-to-z-data-durability/1789261490911-390896766.png)

*Any single broker failing even the leader itself still leaves a confirmed durable copy behind.*

This combination survives exactly one broker failure without any risk of silently losing an acknowledged record. That is the specific guarantee most production systems actually need.

---

## 6. The Real Tradeoff Behind All Of This

Stronger durability settings mean waiting on more brokers before acknowledging a write. That extra waiting shows up as real added latency for the producer.

![A spectrum from acks zero with weakest durability and highest throughput up to acks all with min insync replicas two as the strongest durability with added latency](../images/kafka-a-to-z-data-durability/1789261491011-123125643.png)

*There is no setting that gives maximum durability and zero cost at the same time. Every step up this spectrum trades a bit of speed for a bit more safety.*

A metrics pipeline tolerating an occasional lost record might happily run acks=1 for speed. A payment system almost never should.

---

## 7. A Practical Way To Test Your Own Durability Settings

The strongest way to verify a durability configuration is to actually kill a broker in a staging cluster mid write and check whether every previously acknowledged record survives.

Broker failure already covered chaos testing for availability. Aiming that same practice specifically at checking for lost records afterward verifies durability instead.

> **Note**
> 
> Reading through raw partition logs after a simulated failure and comparing them against what a producer believed it successfully sent is the most direct way to catch a durability gap before production ever does.

---

## 8. Durability Versus Availability

min.insync.replicas trades durability for availability directly. A stricter floor rejects more writes during a partial outage in exchange for a stronger guarantee on the writes that do succeed.

A looser floor keeps accepting writes through more kinds of trouble but quietly weakens what acks=all actually protects during that same trouble.

> **Note**
> 
> Neither choice is universally correct. The right floor depends entirely on whether an application would rather briefly reject writes or briefly accept a weaker guarantee during a partial failure.

---

## 9. Durability Is About Producers Not Consumers

Everything covered so far in this topic concerns what happens on the write side the moment a producer sends a record.

A consumer reading an already durable record faces a completely separate set of concerns mostly around offset management and delivery guarantees rather than replication settings.

#### 1. Where That Gets Covered

Exactly once semantics and offset commit strategies both appear later in this course and pick up that consumer side of the reliability story in full.

Keeping these two halves separate in your head avoids a common mix-up: a durable record is not automatically a record every consumer will process exactly once.

---

## 10. A Quick Recap

Data durability is not one setting. Replication factor decides how many copies can exist. ISR decides which of those copies are trustworthy right now. acks decides how many of them must confirm before a producer moves on.

acks comes right after this and breaks down the full acks=0 versus acks=1 versus acks=all comparison in depth. min.insync.replicas closes out this module by covering that floor setting in full detail.

---

## 11. A Simple Way To Picture Data Durability

Think of signing for a package delivery. A driver leaving it on your porch and driving off is like acks=1 which is technically delivered but nobody actually confirmed it arrived safely.

Requiring a signature from you personally before the driver leaves is like acks=all. It is a stronger promise that costs the driver a little extra time at your door.

Requiring signatures from two separate household members before counting it delivered is like acks=all with min.insync.replicas 2. That is an even stronger promise reserved for something genuinely important.

---

## 12. What Real Teams Actually Choose

Financial transactions and order records and anything tied to money or compliance almost always use acks=all with a min.insync.replicas floor of at least 2.

Log aggregation and metrics and clickstream data frequently use acks=1 or even acks=0. They accept the small risk of loss in exchange for meaningfully higher throughput.

#### 1. Mixed Workloads Are Common

A single company running Kafka often configures different topics with different durability settings entirely to match each topic's actual business cost of losing a record.

Getting this per-topic decision right usually takes more thought than any single technical setting discussed elsewhere in this module.

> 💡 **Think**
> 
> A single Kafka cluster hosts both a payment-events topic and a page-view-clicks topic. Should both topics share identical acks and min.insync.replicas settings.

No. Payment events justify the strongest possible settings given the real cost of losing one. Page view clicks rarely justify that same cost since losing a few barely matters at that scale.

---

## 13. Common Questions

#### 1. Is acks=all Always The Right Choice

Not always. It is the right choice whenever losing a record would be genuinely costly. A workload that can tolerate occasional loss for the sake of speed is a legitimate reason to choose something weaker.

#### 2. Does Kafka Ever Silently Downgrade Durability On Its Own

No. Kafka always honors the exact settings configured. Any weakening of durability comes from an operator's own configuration choice rather than anything Kafka decides for itself behind the scenes.

min.insync.replicas is the final topic in this module and closes out that operator-facing configuration story in full detail.

#### 3. Does Increasing Replication Factor Alone Improve Durability

Only if acks and min.insync.replicas are actually configured to take advantage of those extra copies. A high replication factor paired with acks=1 barely uses the extra copies for durability at all.

#### 4. Can A Record Ever Be Lost Even With The Strongest Settings

Yes in the rare case where every single replica in the ISR fails at the exact same moment. No configuration can protect against every replica disappearing simultaneously.

#### 5. Should min.insync.replicas Ever Equal The Replication Factor

Rarely. Doing so means a single lagging follower can block every write on that partition entirely. That trades nearly all availability for a marginal durability gain most workloads do not actually need.

#### 6. Does This Topic Apply The Same Way To Every Kafka Deployment

The mechanics stay the same everywhere. The actual numbers chosen for replication factor and acks and min.insync.replicas should still reflect each deployment's own tolerance for risk.

#### 7. Does Data Durability Affect Read Performance Too

Not directly. These settings shape what happens during a write. Reads are governed by separate concerns like the high watermark already covered back in ISR.

#### 8. Does A Higher min.insync.replicas Always Mean Better Durability

Up to a point. Setting it equal to or higher than the actual replication factor makes every single write fail the moment even one replica falls behind. That usually hurts availability more than it helps durability.

#### 9. Can These Settings Be Changed On An Existing Topic

Yes. Replication factor requires a partition reassignment to change safely. acks is set per producer rather than per topic. min.insync.replicas can be updated directly on an existing topic's configuration.

#### 10. Does Durability Guarantee Ordering Too

No. Message ordering back in Module 5 is a completely separate guarantee about the sequence records arrive in. A record can be perfectly durable and still arrive out of order if ordering was never configured correctly.

#### 11. What Should A Team New To Kafka Start With

Start with acks=all and a min.insync.replicas of at least 2 on any topic carrying important data. Relax those settings deliberately later only where a measured throughput need actually justifies it.

---

## 14. Why This Topic Sits Where It Does

Every prior topic in this module quietly built toward this exact moment. Replication factor introduced copies. Leader and Follower replica explained how those copies stay in sync. ISR named the trusted subset. Leader election and Broker failure and Partition failure covered what happens when things go wrong.

Data durability is the payoff question all of that machinery exists to answer: once a producer gets an acknowledgment how much can it actually trust that answer.

