# Describe topic

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-describe-topic

List answers what exists. This topic covers the command that answers everything else. How many partitions a topic actually has, which broker leads each one, and whether its replication is currently healthy.

If the previous topic was about discovery, this one is about diagnosis, which is exactly why so much of the operational advice from earlier modules keeps resurfacing here in a directly usable, command line form.

The ISR topic already showed a simplified version of this output to explain replicas versus ISR. This topic gives the full command the complete, dedicated attention it deserves as a real everyday tool.

By the end of this topic, glancing at a describe output should feel less like reading a cryptic report and more like checking a familiar dashboard you already know how to read.

---

## 1. Anatomy Of The Describe Output

Describing a topic produces two distinct kinds of information stacked together, one summarizing the topic as a whole and one repeating once for every partition it has.

![kafka-topics.sh describe for the orders topic producing a topic level line showing partition count four replication factor three and configs, followed by one line per partition showing partition leader replicas and isr](../images/kafka-a-to-z-describe-topic/1788864670054-765239878.png)

*The first line is a summary. Every line after it is one partition telling its own story about leadership and replication.*

The topic level line answers the big picture questions. How many partitions, what replication factor, and any configuration overrides currently in effect, exactly the settings covered across the topic module and the previous create topic topic.

Configs specifically only shows settings that have actually been overridden away from the cluster default, exactly the topic level override concept from the topic module, rather than printing every single possible setting whether or not it was touched.

Every line after that zooms into one specific partition, and this is where the real operational detail lives. A topic with eight partitions produces eight of these lines, one after another.

A topic created with the worked example numbers from the previous topic, eight partitions and replication factor three, would produce exactly eight of these detail lines here, each one worth checking individually the first time you run this command against a brand new topic.

---

## 2. Reading One Partition Row

A single partition row packs four separate facts into one line, and reading it fluently is one of the most useful small skills covered anywhere in this module.

![A single partition row reading partition zero, leader one, replicas one two three, isr one two three](../images/kafka-a-to-z-describe-topic/1788864670428-305656100.png)

*Four numbers. Which partition, who leads it, who is assigned to it, and who is actually caught up right now.*

Partition is simply the partition number, matching the numbering covered in the partition topic. Leader names the one broker currently serving reads and writes for it, exactly the leader concept from the leader and follower topic.

None of these four fields are new ideas being introduced here. Every single one was already fully explained in an earlier module. This command is simply where they all show up together in one place you can actually query on demand.

Replicas lists every broker assigned to hold a copy, in the order Kafka originally assigned them. Isr lists which of those assigned brokers are currently caught up enough to count, exactly the distinction the ISR topic spent an entire lesson establishing.

Reading these four fields together as one connected story, rather than as four isolated numbers, is what turns this row from a piece of trivia into a genuinely useful diagnostic snapshot of that one partition's health.

---

## 3. Three Ways To Scope A Describe Call

This command does not force you to choose between seeing everything or seeing one topic. A few flags let you scope the output to exactly the question you are actually asking.

![Three variations of the describe command, one scoped to a single topic named orders, one with no topic flag returning every topic in the cluster, and one filtered to only under replicated partitions](../images/kafka-a-to-z-describe-topic/1788864670490-208481994.png)

*The same underlying command adapts to three very different situations just by changing or dropping one flag.*

Naming a specific topic with --topic gives you exactly what this section has covered so far. Omitting that flag entirely returns the same detailed output for every topic in the cluster at once, which is useful for a broad health sweep but can be a lot of text on a busy cluster.

Combining the no topic form with the filtering habit from the list topics topic, piping through a text search for a specific name pattern, is a practical middle ground between checking one topic and checking absolutely everything.

--under-replicated-partitions is the one worth remembering above the others. It filters the output down to only partitions whose ISR does not currently match their full replica list, turning a wall of text into a short, actionable list during an actual incident.

A related flag limits output to topics without a leader at all, surfacing the more urgent condition covered in the note further down this topic, which is worth knowing exists even though it comes up far less often than the under replicated filter.

Between these two filters and a plain named topic lookup, nearly every real world describe question a team ever asks is covered without needing to memorize any flag beyond these three.

---

## 4. Spotting Trouble At A Glance

Once you can read a partition row fluently, spotting a problem in it becomes almost automatic, which is exactly the payoff for learning this format properly.

![A partition with replicas one two and three but an isr list of only one and three, with broker two clearly missing from the isr](../images/kafka-a-to-z-describe-topic/1788864670555-60700948.png)

*A shorter ISR list than replicas list is the single visual pattern worth training your eyes to catch immediately in this output.*

The moment the Isr list is shorter than the Replicas list, that partition is under replicated, exactly the ISR topic's own definition, and whichever broker is missing from Isr but present in Replicas is the specific broker worth investigating first.

Training this specific visual comparison, Isr length against Replicas length, until it becomes instinctive is worth the small deliberate practice. It is the single fastest read you can perform on this entire output.

> **A missing leader is an even more urgent signal than a shrunk ISR**
> 
> Occasionally a partition row shows no leader at all, typically displayed as a placeholder value rather than a real broker id. This means that partition is currently unavailable for reads and writes entirely, a more serious condition than a merely shrunk ISR, and it deserves immediate attention rather than routine monitoring.

---

## 5. Describing An Internal Topic

Nothing about this command treats Kafka's own internal topics any differently, which makes describing one of them a genuinely interesting way to see real internal configuration up close.

![Describing the internal consumer offsets topic showing a partition count of fifty and a cleanup policy of compact](../images/kafka-a-to-z-describe-topic/1788864670614-449142967.png)

*Fifty partitions by default gives this internal topic plenty of parallelism for tracking offsets across a busy cluster with many consumer groups, and its compact cleanup policy is exactly what the topic module explained it needed.*

Seeing fifty partitions here connects directly back to the offset topic's explanation of why this internal topic uses compaction. A high partition count spreads the load of tracking every consumer group's committed offsets across many brokers at once.

Trying this on your own local cluster is a genuinely satisfying way to confirm a fact from an earlier module with your own eyes rather than simply trusting what this series told you about it.

---

## 6. Confirming A Create Command Actually Worked

The previous topic's create command relies on describe as its natural next step, immediately confirming every flag you passed actually took effect exactly as intended.

Checking partition count replication factor and any --config overrides right after creation catches a typo or a misunderstood flag within seconds, rather than discovering the mistake much later once real data is already flowing through the topic.

Treating create and describe as a matched pair, always running one right after the other, is a small habit worth carrying forward into every future topic you ever create on any cluster.

---

## 7. Using Describe During An Incident

This command is frequently the very first diagnostic step the moment something feels wrong with a specific topic, precisely because it surfaces leadership and replication health in one short output.

Running describe with the under replicated filter across the whole cluster, rather than guessing which specific topic to check first, is often the fastest way to find exactly where a cluster wide problem such as a struggling broker is actually showing up.

This single filtered command frequently replaces what would otherwise be a slow, manual sweep through dozens of individual topics, one of the clearest examples in this whole module of a small CLI flag saving real, meaningful time during a stressful moment.

---

## 8. Describe Versus Real Monitoring

Running this command by hand is perfect for an ad hoc check or an active incident. It is not a substitute for the continuous metrics covered in the broker and leader and follower topics such as UnderReplicatedPartitions and OfflinePartitionsCount.

A real monitoring system watches those metrics continuously and alerts automatically the moment something changes. Describe is what you reach for manually once an alert has already told you where to look, or when exploring a cluster you are not yet monitoring properly.

A cluster with proper monitoring in place still benefits from this command for a different reason. It gives a human a direct, unfiltered look at raw current state, useful for confirming a dashboard's summary matches what is actually happening on the cluster right now.

Neither tool replaces the other. A healthy setup uses continuous monitoring for early warning and this command for direct, hands on confirmation once attention is actually needed somewhere specific.

---

## 9. A Worked Example Diagnosing A Real Problem

Walking through one realistic incident from start to finish shows exactly how the pieces of this topic fit together under real pressure rather than in a calm reading session.

A team notices producer errors mentioning the orders topic. The first command run is describe with the under replicated filter across the whole cluster, immediately narrowing a vague complaint down to a specific, concrete list of affected partitions.

The filtered output shows partition two of the orders topic with Replicas one two three but Isr only one and three. Broker two is the common thread, missing from every affected partition's Isr list across the whole filtered output.

That single observation redirects the entire investigation toward broker two specifically, exactly the way the ISR topic's worked example described this same pattern from the opposite direction, going from a healthy cluster into a degraded one.

Checking broker two's own health, following the broker topic's metrics section, confirms it is struggling under high disk load. Fixing that one broker resolves every affected partition at once without needing to touch orders or any other topic directly.

Notice what never needed to happen anywhere in this sequence. Nobody touched the orders topic's configuration at all. The actual fault lived one layer down, at the broker level, and describe was simply the tool that pointed the investigation in the right direction quickly.

---

## 10. Combining Describe With Other CLI Tools

Describe rarely works alone during a real investigation. Pairing it with kafka-consumer-groups.sh from the CLI topic builds a complete picture spanning both the topic side and the consumer side of a problem.

A topic showing perfectly healthy replication in describe but a consumer group showing climbing lag points the investigation toward consumer side issues covered in the consumer topic rather than anything at the broker or replication level.

Conversely, a consumer group with flat, healthy lag sitting on top of a topic describe showing under replicated partitions tells you the cluster has a real replication problem that simply has not yet caught up to affecting consumers visibly.

Building the habit of checking both sides together, rather than assuming a problem must live in whichever layer you happened to check first, consistently shortens how long a real investigation takes.

---

## 11. Common Describe Topic Mistakes

- Running describe with no topic flag on a huge cluster and getting overwhelmed by output instead of using the under replicated filter
- Not noticing a shorter Isr list compared to Replicas because the columns were not read carefully
- Treating a manual describe check as a substitute for real automated monitoring
- Forgetting this command exists and reaching for a heavier tool to answer a question describe could answer directly

Every one of these gets easier with repetition. Reading this output quickly and confidently is a skill that improves the more often you actually run the command against a real cluster.

Deliberately running describe against a handful of topics on your own local cluster right now, purely for practice with nothing actually wrong, is a low pressure way to build that fluency before you ever need it during a real incident.

---

## 12. Quick Answers To The First Questions

#### 1. Does describe show consumer lag for a topic

No. Lag is tracked per consumer group rather than per topic, and kafka-consumer-groups.sh from the CLI topic is the correct tool for that specific question instead.

#### 2. Can I describe a topic that does not exist

No, this returns a clear error indicating the topic was not found, which is itself a fast, reliable way to confirm a topic genuinely does not exist on the cluster.

#### 3. Does the order of partitions in the output mean anything

They are typically listed in numeric order starting from partition zero, though relying on this for anything beyond easy reading is not necessary since each row is self labeled with its own partition number.

#### 4. Is there a way to see historical describe output from an hour ago

Not through this command directly, since it always reflects live, current state. Historical tracking requires either your own saved snapshots, similar to the list topics topic's inventory habit, or a dedicated monitoring system.

#### 5. Does describing a topic put any load on the cluster

The load is extremely light, reading from already cached broker metadata exactly as the list command does, making it safe to run as often as genuinely needed even on a busy production cluster.

#### 6. Can describe show me which broker is acting as the preferred leader for a partition

The first broker listed in the Replicas column is the preferred leader by convention, exactly the concept covered in the leader and follower topic, even though the output does not label it explicitly as such.

#### 7. Does describe output ever include a topic's message count or total size

No. It reports structural and replication information only. Actual data volume requires either the log directories tooling mentioned in the CLI topic or a dedicated monitoring system tracking that separately.

#### 8. Can I run describe against a topic while it is actively being reassigned

Yes, and this is actually a useful way to watch a reassignment from the cluster topic in progress, seeing the Replicas list temporarily include both the old and new broker until the reassignment fully completes.

#### 9. Is there a shorter version of this command for a quick health glance

The under replicated partitions filter is effectively that shorter, health focused version, returning nothing at all on a perfectly healthy cluster, which is itself a fast, satisfying confirmation everything is fine.

---

**Key Takeaways**

- Describe output has two layers, one topic level summary line and one line per partition showing leader replicas and isr for that specific partition.
- A partition row's four fields, partition, leader, replicas, and isr, map directly onto concepts covered across the partition, leader and follower, and ISR topics.
- The under replicated partitions filter turns a potentially huge output into a short, directly actionable list, and it is the single most valuable flag to remember for real incidents.
- A shorter Isr list than Replicas list is the visual pattern worth training your eyes to spot immediately. A missing leader entirely is an even more urgent signal.
- Describe is the natural, immediate follow up to every create command, confirming every flag actually took effect as intended.
- Manual describe checks complement continuous monitoring. They do not replace the automated alerting a real production cluster needs on top of this command.
- Watching for one broker id repeating across every affected partition's missing Isr entries is a fast way to redirect an investigation from a specific topic toward the actual struggling broker behind it.
- Pairing describe with kafka-consumer-groups.sh builds a complete picture spanning both the replication side and the consumer side of a problem, since either one can be healthy while the other is not.

