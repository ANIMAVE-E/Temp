# Topic partitions

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-partitions

Module 2's partition topic explained what a partition is and how to pick a starting count. This topic picks up from there and asks the operational question. What happens months later once real traffic tells you that starting number was wrong.

Every idea here assumes the partition mechanics from Module 2 are already solid ground under you. This is about managing partitions over a topic's real ongoing life rather than understanding them for the first time.

A partition count decided once at creation is rarely the final word. The rest of this topic treats that number as something a healthy team revisits deliberately as real traffic teaches them more than any upfront estimate ever could.

Treat every number in this topic as a starting point for your own real workload rather than a fixed rule to apply blindly since the right answer always depends on the specific traffic a specific topic actually carries.

---

## 1. What This Topic Means By Managing Partitions

This topic is not re-explaining what a partition is (Module 2 already did that). It is about the ongoing operational job of keeping a topic's partition count and load actually healthy once real traffic starts flowing through it.

In plain terms that means knowing when and how to grow partition count why you can never shrink it how to size for real throughput and what to do when one partition is quietly carrying far more load than the rest.

---

## 2. Increasing Partitions On A Live Topic

kafka-topics.sh supports an alter operation specifically for changing an existing topic's partition count and it behaves asymmetrically in a way worth understanding clearly before you ever reach for it.

![Running kafka-topics.sh alter with partitions set to eight on a topic currently at four partitions which succeeds compared to the same command setting partitions to two which gets rejected](../images/kafka-a-to-z-topic-partitions/1788868433334-553647629.png)

*Growing a topic's partition count is a supported routine operation. Shrinking it is not supported at all for reasons rooted in how partitions physically store data.*

Increasing partition count triggers the controller to create the new empty partitions and update cluster metadata. That is exactly the same controller driven process covered throughout this series for any structural topic change.

Existing partitions and every message already sitting in them are completely untouched by this operation. Only the new additional partitions are genuinely empty and waiting for their first message going forward.

---

## 3. Why Decreasing Is Never Allowed

The rejected command in the diagram above is not an arbitrary restriction. It reflects a genuine physical limitation in how a partition's data actually lives on disk.

A partition's messages are not tagged with metadata saying which future smaller partition count they would belong to. Merging two partitions back into one would mean interleaving two separate ordered logs while somehow preserving a sensible combined order. Kafka has no defined way to do this safely.

This is exactly the same underlying reasoning already established in the partition topic's explanation of why key based hashing depends on a fixed partition count. Both restrictions come from the same core fact. A partition's ordering guarantee is only meaningful relative to a stable known partition count.

This is exactly why the only real path to a smaller partition count is the full repartitioning process covered later in this topic. It means creating a new topic with the desired count rather than ever shrinking an existing one in place.

Understanding this reasoning rather than simply memorizing that shrinking is not allowed is what makes the equivalent restriction on nearly every other distributed log system feel familiar rather than arbitrary the next time you encounter it elsewhere.

This is exactly why sizing generously with real headroom at creation time (exactly as the partition topic's own worked example already recommended) matters more than it might seem. Growing later is easy. Shrinking is never truly possible.

---

## 4. Sizing Partitions By Real Throughput

The consumer count based sizing from Module 2's worked example answers how many parallel readers a topic needs. A second equally valid question asks how much raw data volume a topic actually needs to move and that question deserves its own calculation.

![A target throughput of one hundred megabytes per second divided by a per partition throughput of ten megabytes per second resulting in a minimum of ten partitions needed](../images/kafka-a-to-z-topic-partitions/1788868433782-193675418.png)

*This is a genuinely different sizing question from consumer count and a topic sometimes needs whichever of the two numbers turns out larger.*

Estimating how much sustained throughput one partition can realistically handle (commonly somewhere in the range of ten to twenty megabytes per second depending on message size compression and hardware) then dividing your actual expected total throughput by that number gives a real defensible minimum partition count.

Running a quick real test against your own actual cluster sending realistic sample traffic to a single partition and measuring its genuine sustained rate beats trusting any generic published number since real hardware and real message shapes vary meaningfully between environments.

A topic should be sized against whichever of the two numbers (consumer parallelism or raw throughput) comes out larger since either one alone can understate what a topic genuinely needs under real production load.

Estimating per partition throughput accurately for your own specific workload rather than trusting a generic published number matters more than it sounds like it should since message size compression ratio and hardware all shift that real number meaningfully.

---

## 5. Detecting A Hot Partition

Even a topic sized correctly on paper can end up unevenly loaded in practice. Recognizing that pattern quickly is what turns a slow confusing production issue into an obvious fast fix.

![Four partitions with bytes in rates of two three two and forty megabytes per second with the forty megabyte per second partition clearly standing out as hot compared to its neighbors](../images/kafka-a-to-z-topic-partitions/1788868433864-675642260.png)

*One partition receiving dramatically more traffic than its neighbors is the classic signature of a poorly chosen key and not a cluster problem.*

Per partition byte rate metrics available through the same monitoring approach covered in the broker topic reveal this pattern clearly. One partition running far hotter than its neighbors while overall cluster health looks otherwise fine almost always traces back to key distribution rather than any broker or network issue.

This same pattern also tends to show up as consumer lag concentrated on whichever single consumer instance happens to be assigned that one hot partition. That is exactly the consumer group mechanics covered earlier in this series even while every other consumer in the same group stays comfortably caught up.

This is exactly the hot partition problem the producer topic warned about when covering key strategy. Seeing it here as a real measurable metric pattern makes that earlier warning concrete rather than abstract.

Confirming the pattern with a describe call from Module 3 alongside these metrics rules out a more mundane explanation such as that specific partition's replicas genuinely sitting on a struggling broker rather than a key distribution issue at all.

Recognizing this specific combination (one consumer instance falling behind while its peers stay healthy) is often the very first symptom a team actually notices well before anyone thinks to check partition level throughput directly.

---

## 6. Fixing A Hot Partition With Key Salting

Once a hot partition is confirmed the actual fix usually has nothing to do with partition count at all. It has to do with the key driving traffic onto that one partition in the first place.

![A hot key called popular-product-42 being salted into three variants popular-product-42-1 popular-product-42-2 and popular-product-42-3 spreading traffic across several partitions instead of concentrating it on one](../images/kafka-a-to-z-topic-partitions/1788868433918-187605819.png)

*Deliberately appending a small random or rotating suffix to an overly popular key spreads its traffic across several partitions instead of funneling all of it through one.*

Appending a small random or rotating value to a specific key that is disproportionately popular spreads that key's traffic across several partitions instead of concentrating all of it onto whichever single partition the unmodified key always hashes to.

The number of salt variants chosen does not need to match the topic's full partition count. Splitting one hot key across three or four variants is often enough to bring it back in line with its neighbors even on a topic with many more partitions than that.

> **Salting trades strict per key ordering for load balance**
> 
> Splitting one logical key across several salted variants means a consumer no longer sees every event for that original key in one strict single partition order. This tradeoff is only worth making for a key whose ordering genuinely does not matter as much as its traffic volume. It should never be applied blindly to every key on a topic just because one of them happens to be hot.

A consumer that genuinely needs to reconstruct a full ordered view for a salted key can still do so by reading all of its salted variants and merging them back together itself at the cost of extra application logic Kafka does not provide automatically.

---

## 7. When Repartitioning Is The Only Real Fix

Some situations genuinely cannot be solved by increasing partition count or salting a key alone. Recognizing when a full repartitioning is actually necessary saves time otherwise spent on a fix that was never going to work.

![An old topic with four partitions leading to a newly created topic with sixteen partitions consumers migrating over deliberately and the old topic finally being retired once idle](../images/kafka-a-to-z-topic-partitions/1788868433975-20610642.png)

*This is essentially the same create migrate delete workaround the topic module described for renaming applied here specifically to reach a partition count simple alteration cannot achieve.*

Needing to decrease partition count needing key based ordering preserved while also changing the partition count or wanting a completely different partitioning strategy going forward are all situations where a straightforward alter operation cannot get you where you actually need to be.

Recognizing early that a situation genuinely calls for repartitioning rather than repeatedly trying smaller fixes that were never going to solve the actual problem saves real time compared to discovering this only after several failed attempts.

The process itself mirrors the topic rename workaround from Module 3 closely. Create the new topic with the correct count. Migrate producers and consumers deliberately. Confirm the old topic is genuinely idle. Only then delete it following the exact same caution that topic emphasized throughout.

The one real difference from a plain rename is that data itself often needs to be replayed into the new topic and not just have consumers redirected since the whole point of repartitioning is usually a genuinely different partition count or key structure going forward.

A dedicated tool or a small custom consumer and producer pair reading from the old topic and writing into the new one applying whatever key transformation the new structure needs along the way is the common practical approach for actually carrying out this replay.

---

## 8. A Worked Capacity Planning Exercise

Combining both sizing questions from this topic into one realistic scenario shows how they actually get used together rather than in isolation.

A team expects a new topic to need six consumer instances at peak and to carry roughly eighty megabytes per second of sustained traffic. The consumer based calculation from Module 2 suggests eight partitions with headroom. The throughput calculation here assuming ten megabytes per second per partition suggests a minimum of eight partitions too.

Both numbers agreeing on eight is a genuinely reassuring sign the estimate is sound. Had the throughput calculation instead suggested twelve the team would size for twelve since a topic needs to satisfy both constraints at once and not just whichever one happens to be smaller.

Documenting both numbers and the reasoning behind the final chosen count right alongside the topic's definition in whichever creation pathway from the previous topic was used gives anyone revisiting this decision later the full context rather than just a bare number with no explanation.

This small documentation habit pays for itself the very first time someone questions why a topic has an unusual partition count months later turning what could be a confused guessing exercise into a quick confident answer.

---

## 9. Monitoring Partition Health Over A Topic's Life

Partition sizing is not a decision made once and forgotten. A topic's real traffic pattern evolves and the same metrics that revealed a hot partition earlier in this topic deserve a regular ongoing look rather than only a one time check.

- Per partition bytes in and bytes out rates watched for sustained imbalance rather than brief spikes
- Consumer lag per partition from the CLI topic watched for one partition consistently falling behind its peers
- Overall topic throughput trending upward over months an early signal partition count may need revisiting
- New key patterns introduced by a recent application change a common and easy to miss source of a fresh hot partition

Building a habit of glancing at this picture periodically and not only when something already feels wrong is what catches a slowly developing imbalance while it is still a minor adjustment rather than an urgent incident.

A quarterly or monthly review depending on how quickly a specific topic's traffic tends to change is a reasonable cadence for most teams avoiding both the extreme of never checking and the extreme of monitoring so constantly it becomes noise nobody actually reads.

Tying this review into whatever regular operational check a team already runs for other topic health signals rather than treating it as a separate standalone task is usually the easiest way to actually make it happen consistently.

---

## 10. Partition Count And Producer Batching Interact

The producer topic's batching behavior has a real easy to miss interaction with partition count worth understanding before increasing partitions purely for the sake of a bigger number.

A producer batches messages per partition and not across the whole topic at once. Spreading the same total message volume across more partitions means each individual partition's batch fills more slowly. That can quietly reduce the compression and efficiency benefits the producer topic described batching as providing.

This is not a reason to avoid a partition count a topic genuinely needs. It is a reason to avoid padding partition count well beyond what real throughput and consumer parallelism actually justify exactly the caution the partition topic's own worked example already recommended.

For a topic sitting right at the boundary between two reasonable partition counts this batching interaction is a legitimate tiebreaker worth considering favoring the smaller of two otherwise similarly justified numbers.

---

## 11. Common Partition Management Mistakes

- Sizing a topic only by consumer count and ignoring real throughput requirements entirely
- Reaching for salting on every key rather than only the specific one actually shown to be hot
- Attempting to decrease partition count directly instead of accepting that repartitioning is the only real path
- Increasing partition count on a topic with key dependent ordering without checking the consequence covered back in the partition topic

Every one of these traces back to treating partition count as a single simple number rather than the genuine balancing act between throughput consumer parallelism and ordering guarantees it actually is.

Reviewing this list together as a team before making any partition change to a topic carrying real production traffic catches most of these before they turn into a genuine incident rather than a quick easy fix.

---

## 12. Quick Answers To The First Questions

#### 1. Does increasing partition count on a live topic cause any downtime

No. Existing partitions and their data are completely untouched. New empty partitions simply get added alongside them and producers and consumers continue operating on existing partitions without interruption throughout.

#### 2. Can salting be undone later if a key stops being hot

Yes by simply stopping the salting logic in the producer going forward. Existing salted messages remain salted in the log but new messages can revert to the plain unmodified key at any time.

#### 3. Is there a maximum number of times a topic's partition count can be increased

No hard limit exists on the operation itself though the partition topic's own guidance about the real overhead every additional partition carries across the cluster still applies at any scale.

#### 4. Does a hot partition ever resolve itself without any intervention

Rarely unless the underlying traffic pattern driving it genuinely changes on its own. A hot partition caused by a consistently popular key tends to persist until someone deliberately addresses the key strategy behind it.

#### 5. Should throughput based sizing use average traffic or peak traffic

Peak traffic or a reasonable safety margin above it. Sizing purely for average load risks a topic becoming genuinely under provisioned during exactly the busy periods when its capacity actually matters most.

#### 6. Does adding partitions automatically rebalance existing traffic across all of them

No. Existing keyed traffic keeps hashing according to the new partition count going forward but a producer or consumer restart is not required. The redistribution happens naturally as new messages are produced under the new count.

#### 7. Can two different hot keys require two different salting strategies on the same topic

Yes. Salting is applied per key in producer logic so different hot keys can use different numbers of salt variants based on how much each one individually needs to be spread out.

#### 8. Is repartitioning ever worth doing preemptively before a real problem shows up

Occasionally if a team already has strong confidence a topic will need a very different partition count soon and wants to avoid a rushed migration later. Otherwise waiting for real evidence keeps effort focused on genuine rather than speculative needs.

#### 9. Does partition count affect how long a broker takes to restart

Indirectly yes. A broker holding a very large number of partitions across all its topics generally takes somewhat longer to fully catch up and rejoin after a restart. That is one more reason unnecessarily high partition counts carry a real if modest operational cost.

---

**Key Takeaways**

- Partition count can be increased on a live topic with no downtime but it can never be decreased directly since Kafka has no defined way to safely merge two partitions' ordered logs back into one.
- Sizing a topic by real expected throughput and not only by expected consumer count catches capacity needs the consumer based calculation alone can understate.
- A hot partition visible through per partition byte rate metrics is almost always a key distribution problem rather than a cluster health problem.
- Key salting fixes a hot partition by spreading one overly popular key's traffic across several partitions at the real cost of losing strict ordering across that key's own events.
- Full repartitioning (creating a new topic and migrating deliberately) is the only real path when decreasing partition count or fundamentally changing partitioning strategy is genuinely needed.
- A well sized topic satisfies both its consumer parallelism needs and its real throughput needs at once sizing for whichever of the two numbers actually comes out larger.
- Partition health deserves periodic monitoring throughout a topic's life and not only a one time check at creation since real traffic patterns evolve and can quietly develop a new imbalance over time.
- Spreading the same total volume across more partitions than genuinely needed thins out each partition's producer batches. That is one real reason to size deliberately rather than padding partition count for its own sake.

