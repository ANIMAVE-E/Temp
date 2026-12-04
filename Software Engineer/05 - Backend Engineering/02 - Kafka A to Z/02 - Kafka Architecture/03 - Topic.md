# Topic

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-topic

Every topic so far in this series has been treated as a simple named shelf. That picture was good enough to get started and it is about to fall apart the moment you actually try to create one and Kafka asks you seven questions you were not expecting.

A topic is not just a name. It is a name attached to a real set of decisions about how many pieces it splits into how many copies it keeps and how long it holds onto anything at all. This topic walks through every one of those decisions properly.

---

## 1. A Topic Is A Name Not A File

Nowhere on any broker's disk is there a single file called orders sitting neatly in one place. What actually exists on disk is a folder for every partition that topic owns spread across whichever brokers the cluster assigned them to.

The topic itself lives only as an entry in the cluster's metadata. It is the label that ties a group of otherwise separate partition folders together into one thing a producer or a consumer can refer to by a single simple name.

This distinction matters the first time you go looking for your data on an actual broker's disk and cannot find anything called orders anywhere. You will find orders dash zero orders dash one and so on. Each of those is a partition folder. The topic is the idea holding them together not a file itself.

Keep this picture in mind for the rest of this topic. Every configuration setting you are about to read about is really a rule that gets applied to every one of those separate partition folders at once rather than to some single central file.

This is also why deleting a topic is not a single quick operation on a busy cluster. Every broker holding any of that topic's partitions has to remove its own local copy of those folders and a topic with many partitions spread across many brokers takes a moment to fully disappear rather than vanishing the instant the delete command returns.

---

## 2. What Configuration Actually Lives On A Topic

Creating a topic means answering a short list of real questions whether you type them out explicitly or quietly accept Kafka's defaults without realizing you made a choice at all.

![Topic orders shown with its configuration of four partitions replication factor three retention of seven days and delete cleanup policy feeding into four separate partitions](../images/kafka-a-to-z-topic/1788852422080-399591202.png)

*A topic is really just a name attached to this small handful of decisions. Everything downstream follows from these four settings.*

- partitions decides how many pieces the topic splits into
- replication.factor decides how many copies of each partition the cluster keeps
- retention.ms decides how long data sits around before Kafka considers clearing it
- cleanup.policy decides whether old data gets deleted outright or compacted down to the latest value per key

None of these four settings are permanent in exactly the same way. Some can be changed freely after the fact. Others are painful enough to change later that getting them right at creation time saves real trouble down the road.

A small development topic used only for local testing might reasonably use one partition one replica and a short retention window. The exact same topic name serving real production traffic a month later usually needs several partitions three replicas and a retention window measured in days rather than minutes.

Treat these four settings as a short conversation to have on purpose rather than a form to click through as fast as possible. The next few sections walk through each one in enough depth to actually have that conversation with confidence.

---

## 3. Two Ways A Topic Cleans Up After Itself

Data cannot sit on disk forever without a plan. Kafka gives every topic exactly one of two cleanup strategies and picking the wrong one for the wrong kind of data is a genuinely common early mistake.

### 3.1 Delete: Simply Age Data Out

The delete policy is the more familiar one. Kafka tracks how old each chunk of a partition's log is and once a chunk crosses the retention window the whole chunk gets removed regardless of what was inside it.

This is exactly the right fit for event style data such as page views or raw sensor readings where last week's individual event stops being useful once enough time has passed and nobody needs to look up any specific old record by key.

![A partition holding four messages of different ages where the two oldest messages past the seven day retention window get deleted leaving only the two newer messages behind](../images/kafka-a-to-z-topic/1788852422393-945494011.png)

*Delete does not care what is inside a message. It only cares how old it is. Once the clock runs out the data is gone regardless of content.*

### 3.2 Compact: Keep Only The Latest Per Key

The compact policy plays a completely different game. Instead of caring about age it cares about the key attached to each message. For any key that shows up more than once Kafka eventually throws away every older value and keeps only the newest one.

This fits data that represents the current state of something rather than a stream of independent events. A topic tracking a user's current profile only ever needs the latest version of that profile. Every older version becomes pure clutter the moment a newer one arrives.

![A partition holding four messages where key A appears three times and key B once before compaction, and after compaction only the newest value for key A and the single value for key B remain](../images/kafka-a-to-z-topic/1788852422490-50692272.png)

*Compaction does not care how old a message is. It only cares whether a newer message with the same key has already replaced it.*

> **Compaction does not run the instant a newer value shows up**
> 
> Log compaction is a background process that runs periodically rather than the moment a duplicate key is written. This means a compacted topic can briefly hold more than one value for the same key right after a write and a consumer reading through it quickly enough can genuinely see an old value before compaction has had a chance to clean it up. Compacted topics guarantee you will eventually only see the latest value per key. They do not guarantee you will never see an older one for a short while first.

---

## 4. Topics Kafka Creates For Itself

Not every topic in a cluster gets created by a human on purpose. Kafka relies on a handful of its own internal topics to keep the whole system working and most engineers never even notice they exist until they go looking.

![A consumer committing its offset into the internal consumer offsets topic and a transactional producer recording its transaction state into the internal transaction state topic](../images/kafka-a-to-z-topic/1788852422582-14126657.png)

*Kafka eats its own dog food here. It stores its own bookkeeping using the exact same topic and partition mechanism it hands to every regular producer and consumer.*

The consumer offsets topic is the most commonly encountered one. Every time a consumer commits how far it has read that commit is itself a message written into this internal topic which happens to use the compact cleanup policy since only the latest committed offset per consumer group and partition actually matters.

The transaction state topic plays a similar bookkeeping role for producers using Kafka's transactional guarantees. It tracks which transactions are still open and which have already been committed or aborted so the cluster can recover cleanly if a producer crashes mid transaction.

These internal topics follow the exact same rules as any topic you would create yourself. They have partitions. They have a replication factor. The only thing marking them as special is the double underscore Kafka prefixes onto their names and a strong unwritten rule that nobody should be manually producing into them by hand.

---

## 5. Creating A Topic Properly

Topics can technically spring into existence automatically the first time a producer writes to a name that does not exist yet if a cluster has auto creation turned on. Almost every production cluster turns that behavior off on purpose.

![An admin client sending a create topic request with name partitions and replication factor to the controller which decides broker assignment then tells the brokers to create the partition logs before confirming back to the admin client](../images/kafka-a-to-z-topic/1788852422641-756986953.png)

*Creating a topic on purpose runs through the controller exactly once. Auto creation skips this deliberate step and lets the first careless producer decide your topic's shape by accident.*

Auto creation sounds convenient until a single typo in a producer's code accidentally spins up a brand new topic nobody intended to create using whatever default partition count and replication factor the cluster happens to have configured.

- Explicit creation lets a team choose partition count and replication factor deliberately
- Explicit creation avoids typo topics polluting the cluster with junk nobody meant to create
- Auto created topics inherit cluster wide defaults that are rarely right for every single use case
- Most production clusters set auto.create.topics.enable to false for exactly this reason

Creating a topic on purpose through an admin client or a command line tool runs through the exact same controller path covered in the earlier controller topic. The controller decides which brokers host each partition and only confirms success back once every assigned broker has the partition log ready.

A topic creation request either fully succeeds or fails outright. There is no partial state where three out of four partitions exist and the fourth is still pending. Either the controller could satisfy every part of the request or the whole request gets rejected.

---

## 6. Changing A Topic After It Already Exists

A topic is not frozen the moment it gets created but it is also nowhere near as flexible to edit as most people expect the first time they need to change one.

Adding partitions to an existing topic is fully supported and reasonably common as traffic grows. Removing partitions from an existing topic is not supported at all. Once a partition exists the only way to get rid of it is deleting the entire topic and recreating it from scratch.

Changing the replication factor after creation is possible but nowhere near as simple as flipping a setting. It requires a partition reassignment that physically copies data onto new broker replicas which takes real time and real network bandwidth proportional to how much data already exists.

> **Increasing partitions can quietly break key based ordering**
> 
> Remember that a message's key decides which partition it lands in through hashing. Adding partitions to a topic changes how that hash maps onto partition numbers which means messages sharing the same key can start landing in a different partition than they used to the moment the partition count changes. Any consumer relying on all of one customer's events staying in a single partition needs to think carefully before increasing partition count on a topic already carrying that kind of key dependent ordering.

Renaming a topic outright does not exist as an operation at all. The only real path is creating a brand new topic under the new name copying data across using a tool built for that purpose and eventually retiring the old name once every consumer has switched over.

---

## 7. Naming A Topic Well

A topic name looks like a small detail right up until a company has three hundred of them and half the team can no longer tell what half the topics actually contain just by reading their names.

A common convention groups a topic name by domain then event or entity such as orders.created or payments.failed. This keeps related topics sitting next to each other alphabetically and makes a new engineer's first guess about a topic's purpose far more likely to be correct.

> 💡 **The dot versus underscore trap**
> 
> Kafka technically allows both dots and underscores inside a topic name and many teams pick whichever one they personally prefer without a second thought. The catch is that Kafka's internal metric reporting replaces dots with underscores when building metric names which means a topic called orders.created and a topic called orders_created can quietly collide inside monitoring dashboards even though Kafka itself treats them as two completely different topics. Most style guides settle on picking one separator and banning the other cluster wide specifically to avoid this.

Whatever convention a team lands on the real goal is consistency rather than any one scheme being objectively correct. A predictable naming pattern followed everywhere beats a clever scheme only the person who invented it actually remembers.

---

## 8. Overriding Cluster Defaults Per Topic

A cluster sets sensible broker wide defaults for things like retention and cleanup policy so that nobody has to type out every setting by hand for every single topic they ever create.

Any individual topic can override almost every one of those defaults on its own without touching anything cluster wide. A general retention default of seven days across the cluster does not stop one specific topic from keeping data for a full year if that topic genuinely needs to.

- retention.ms and retention.bytes are commonly overridden per topic based on how long that specific data stays useful
- cleanup.policy is overridden whenever a topic needs compaction instead of the cluster wide delete default
- min.insync.replicas can be raised on a topic carrying data that genuinely cannot tolerate any loss
- max.message.bytes is occasionally raised for a topic that legitimately needs to carry larger messages than most

min.insync.replicas deserves a special mention here because of how it interacts with a producer's own acks setting which the upcoming producer topic covers in full. Raising it on a topic without every producer writing to that topic also using acks set to all can quietly turn into writes failing more often than anyone expected.

> **An override nobody remembers is worse than no override at all**
> 
> A topic quietly overridden months ago to behave differently from every other topic in the cluster becomes a trap for whoever investigates a strange issue later without knowing that override exists. Documenting per topic overrides somewhere a team actually looks is not optional busywork. It is the only thing standing between a reasonable customization and a very confusing debugging session six months from now.

---

## 9. Common Mistakes When Creating A Topic In A Hurry

A topic created in thirty seconds during a rushed sprint tends to carry the exact same small handful of regrets almost every single time.

- Creating a topic with only one partition and finding out later it cannot handle real traffic without a painful partition increase
- Leaving replication factor at one on a topic that turns out to matter and discovering that the hard way after a single disk failure
- Picking delete cleanup for data that actually needed compact and only noticing once storage costs start climbing
- Skipping a naming convention entirely and leaving the next engineer to guess what a vaguely named topic is even for

None of these mistakes are exotic. They are the same four decisions from earlier in this topic made carelessly under time pressure rather than deliberately. A few extra minutes spent thinking through partitions replication cleanup policy and naming before running the create command is consistently cheaper than fixing any of these after real data has already started flowing in.

A short checklist read once before creating any topic meant to carry real traffic catches almost all of these regrets before they ever happen. Slowing down for two minutes at creation time is consistently cheaper than any fix available afterward.

---

## 10. What Happens When Two Teams Fight Over The Same Topic

A topic sitting inside a shared cluster is a shared resource the moment more than one team starts producing to it or consuming from it and shared resources need an owner even when nobody wrote that rule down anywhere formal.

A common real world problem looks like this. Team A owns a topic and quietly changes its message format to add a new field. Team B has been consuming that topic for months using code that never expected the new field and starts failing in ways nobody on Team A even knew to look for.

Kafka itself enforces none of this coordination. It will happily let any producer with the right permissions write any shape of data into any topic it can reach. Keeping topic contracts stable is a team process problem that no broker setting can solve on its own.

Teams that avoid this pain early usually agree on a schema contract and a change process before more than one team starts depending on the same topic rather than discovering the need for one only after the first breaking change already shipped.

---

## 11. Quick Answers To The First Questions

#### 1. Can two different topics share the same partition

No. A partition belongs to exactly one topic. Two topics can end up with partitions sitting on the same broker but each individual partition folder only ever holds data for one specific topic.

#### 2. What happens to a compacted topic if a key's latest value is a delete marker

Kafka supports writing a null value for a key as an explicit tombstone. Compaction eventually removes even that tombstone after a configurable delay which lets downstream consumers still get a chance to see the deletion before it disappears for good.

#### 3. Is there a limit to how many partitions a topic can have

There is no small hard limit baked into Kafka itself but every partition carries real overhead in metadata memory and file handles across the cluster. Thousands of partitions per topic is technically possible and almost never actually a good idea.

#### 4. Does lowering retention.ms delete old data immediately

Not instantly. Kafka checks retention periodically rather than continuously so there is usually a short delay between changing the setting and old data actually being cleared off disk.

#### 5. Can a topic use both delete and compact behavior at once

Yes. Setting cleanup.policy to compact,delete applies both rules together which is occasionally useful for a topic that wants to keep only the latest value per key while still enforcing a hard outer age limit on top of that.

#### 6. Do all partitions in a topic have to use the same configuration

Yes. Configuration such as retention and cleanup policy applies at the topic level and every partition belonging to that topic follows the same rules. There is no way to configure one partition of a topic differently from another.

#### 7. Can a topic be created with more replicas than there are brokers

No. Kafka will refuse the request outright since it has nowhere to place the extra copies. A replication factor of three genuinely requires at least three brokers available in the cluster to satisfy it.

#### 8. Does a topic enforce any schema on the messages written to it

No. Kafka itself treats every message as a plain sequence of bytes and has no opinion about structure. Teams that want schema enforcement layer a separate schema registry on top rather than relying on the topic itself to check anything.

#### 9. Can you list every topic currently sitting in a cluster

Yes. Any admin client or command line tool with the right permissions can list every topic in a cluster along with its partition count and replication factor. Nothing about topic metadata is hidden by default.

The next topic zooms further into a single partition itself and looks at exactly how that append only log is actually stored as real files on disk.

---

**Key Takeaways**

- A topic is a name in cluster metadata tying together a set of partition folders spread across brokers. It is not a single file sitting anywhere on disk.
- Partitions replication factor retention and cleanup policy are the four real decisions behind every topic whether you set them explicitly or accept the defaults without noticing.
- Delete cleanup removes data purely by age. Compact cleanup keeps only the latest value per key regardless of age. Picking the wrong one for your data shape causes real problems later.
- Kafka relies on its own internal topics like consumer offsets and transaction state to run itself using the exact same mechanism it hands to every regular user.
- Adding partitions later is easy. Removing them is not possible at all. Changing replication factor requires a real data copy. Plan partition count and replication factor deliberately at creation time.
- Almost every cluster wide default can be overridden per topic. An undocumented override is a trap for whoever debugs that topic next.
- A shared topic is a shared contract between every team touching it. Kafka enforces none of that coordination on its own.

