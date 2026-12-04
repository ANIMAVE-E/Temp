# Create topic

*Kafka A to Z › Kafka Installation & Setup*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-3-kafka-installation-setup/kafka-a-to-z-create-topic

The topic module spent an entire lesson on partitions replication factor and cleanup policy as abstract decisions. This is where those decisions turn into an actual command you type and an actual topic that exists on your cluster.

Everything in this topic runs through kafka-topics.sh, the same script briefly introduced in the CLI topic. Here it finally gets the full attention its most important operation deserves.

Following along on your own local cluster from the previous topics as you read is worth doing here specifically, since typing this command yourself and seeing a real topic appear is genuinely more convincing than reading about it.

---

## 1. Anatomy Of The Create Command

A complete create command is really just four pieces stitched together, each one answering exactly one question about the topic you want.

![kafka-topics.sh --create broken into four flags, bootstrap server pointing at localhost 9092, topic naming it orders, partitions set to four, and replication factor set to three](../images/kafka-a-to-z-create-topic/1788863722897-946687155.png)

*Four flags cover the entire decision. Which cluster, what name, how many pieces, and how many copies.*

--bootstrap-server answers which cluster to talk to, exactly the same flag covered in the CLI topic. --topic gives the new topic its name. --partitions and --replication-factor are the exact two settings the topic module spent so long explaining the tradeoffs behind.

Seeing these four flags side by side is a genuinely satisfying moment in this series. Two entire modules of theory about clusters partitions and replication compress down into two short numbers you type directly into one line.

Leaving out the partitions or replication factor flag does not fail the command. It quietly falls back to whatever the cluster's own defaults are configured to, which is precisely the auto creation style outcome this topic argues against later.

Always typing both flags explicitly, even when a value happens to match the cluster default anyway, is a small habit that keeps every create command self documenting and unambiguous to whoever reads it later.

---

## 2. What Actually Happens After You Press Enter

The topic module's own creation diagram already covered this flow from a conceptual angle. Seeing it again here, framed around the exact command you just typed, closes the loop between theory and practice.

![The create command sending a request to the controller which decides broker assignment then tells the brokers to create partition logs before confirming the topic was created back to the command line](../images/kafka-a-to-z-create-topic/1788863723259-771651682.png)

*Every step here is the same controller driven process covered back in the controller topic, just triggered this time by a command you ran yourself.*

The command does not return until the controller has actually confirmed every assigned broker created its share of the partition logs successfully, which is why a create command that succeeds is genuinely proof the topic is ready to use immediately.

There is no meaningful delay between a create command succeeding and a producer being able to write to that topic. The moment the command line prints its success message, the topic is genuinely open for business.

---

## 3. Setting Configuration At Creation Time

Waiting until after creation to apply topic level overrides is not necessary. The --config flag lets you set them in the very same command that creates the topic.

![Creating a topic called audit-log while passing two config flags setting retention.ms to seven days worth of milliseconds and cleanup.policy to compact](../images/kafka-a-to-z-create-topic/1788863723367-692398372.png)

*A topic can be born already configured exactly the way you intend rather than needing a separate follow up command to fix its defaults.*

Each --config flag takes one key value pair, and the flag can be repeated as many times as needed for however many settings you want to override at creation time, exactly the same settings covered in the topic module's overrides section.

Nothing about this flag is specific to retention or cleanup policy. Any topic level configuration key from the topic module's overrides section works exactly the same way here at creation time.

Doing this at creation time rather than afterward avoids a topic ever existing, even briefly, with the wrong retention or cleanup behavior, which matters more than it sounds like it should for a topic that starts receiving real data immediately.

kafka-configs.sh, covered in the CLI topic, remains the tool for changing these settings on a topic that already exists. --config on create is purely for getting the starting configuration right from the very first moment.

---

## 4. Trying To Create A Topic That Already Exists

Kafka refuses to silently overwrite an existing topic's configuration just because someone ran create again with different flags, which is exactly the safety net this section demonstrates.

![Attempting to create a topic named orders that already exists resulting in a topic exists exception with nothing changed](../images/kafka-a-to-z-create-topic/1788863723433-362555165.png)

*A repeated create command is a safe no-op from the cluster's point of view. It fails loudly rather than silently changing anything.*

This exception is genuinely good news the first time you encounter it. It means a script or a teammate accidentally running create twice cannot accidentally corrupt an existing topic's settings without an explicit, deliberate change command instead.

A script that always tries to create a topic before using it, without first checking whether it already exists, is a common and safe pattern precisely because of this behavior. The script simply ignores this specific exception and moves on, treating an already existing topic as success.

---

## 5. Why Explicit Creation Beats Auto Creation

The topic module already argued that most production clusters disable automatic topic creation. Seeing the actual comparison side by side makes the reasoning concrete rather than abstract advice.

![A topic name being needed branching into either running kafka-topics.sh create with deliberate partitions and replication or a careless producer writing first and letting cluster defaults decide the shape](../images/kafka-a-to-z-create-topic/1788863723501-298651294.png)

*Both paths end with a topic existing. Only one of them ends with a topic shaped by an actual decision rather than by accident.*

A typo in a producer's topic name on a cluster with auto creation enabled silently creates a brand new, unwanted topic using whatever defaults the cluster happens to have, exactly the scenario the topic module's common mistakes list warned about.

That accidental topic then sits on the cluster indefinitely, consuming resources and cluttering the topic list, until someone eventually notices it and has to figure out whether it is safe to delete, exactly the delete topic operation covered two topics from now.

Running create explicitly, every time, means every topic that exists on a cluster was put there on purpose by someone who thought about its partition count and replication factor first, which is worth the extra few seconds of typing.

This is one of the simplest, highest value habits in this entire series. It costs almost nothing and it directly prevents one of the most common real world Kafka operational headaches.

---

## 6. Choosing Partition Count And Replication Factor At The Command Line

The partition topic's worked example of starting from realistic consumer parallelism and rounding up modestly applies exactly as written the moment you actually type a partitions number into this command.

Replication factor cannot exceed the number of brokers currently in the cluster, exactly as the ISR topic's FAQ already covered. Trying to create a topic with replication factor three on a two broker cluster fails immediately rather than creating a partially replicated topic.

This exact error is the first thing most people hit the moment they try to bring the ISR topic's replication factor three min.insync.replicas two example onto their own local three broker cluster from the earlier local setup topic, so seeing it is a sign your numbers are correct and the cluster is simply too small yet.

> **There is no create time flag for min.insync.replicas by itself outside --config**
> 
> min.insync.replicas is set the same way any other topic level override is, through a --config flag at creation time, rather than through its own dedicated command line flag. It is easy to look for a special flag specifically named after it and miss that it lives inside the same general config mechanism as retention or cleanup policy.

---

## 7. Naming A Topic Correctly The First Time

The topic module's naming section already covered the dot versus underscore collision risk and the domain dot event convention. This is simply the moment those conventions actually get typed into a real command for the first time.

Because renaming a topic is not a supported operation, exactly as covered earlier in this series, getting the name right in this one create command matters more than almost any other single decision in this whole topic.

Taking thirty extra seconds to check a proposed name against your team's actual naming convention before running create is consistently cheaper than living with an inconsistently named topic for the rest of its life or going through a painful create and migrate cycle later.

---

## 8. Creating Many Topics At Once

A single invocation of kafka-topics.sh only creates one topic. Standing up a whole set of standard topics for a new project means running the command multiple times, commonly wrapped in a small script exactly as the CLI topic suggested.

Some teams instead manage topic creation through infrastructure as code tooling that calls the same underlying admin client operations this script uses, which scales better once the number of topics a team manages grows into the dozens or hundreds.

Either approach benefits from the same underlying discipline this whole topic has been building toward. A topic's shape should come from a deliberate list somewhere, reviewable by a team, rather than existing only as scattered commands typed once and forgotten.

---

## 9. Permissions And Who Is Allowed To Create A Topic

On a cluster with access control configured, creating a topic is a permission of its own, separate from simply being able to produce or consume from existing topics.

A local learning cluster with no security configured has no such restriction, which is exactly why every command in this series so far has worked without needing to think about permissions at all. A real production cluster almost always restricts this ability to a small number of trusted accounts or automated pipelines.

This restriction exists for a good reason. Topic creation directly shapes cluster capacity through partition count and replication factor, so an organization typically wants some review or automation gate in front of it rather than letting anyone with cluster access create topics freely.

---

## 10. A Worked Example From An Empty Cluster To A Ready Topic

Walking through one complete, realistic example ties every piece of this topic together the way the worked scenarios in earlier modules did.

A team building a new order processing service decides they need a topic called orders.created, expecting roughly six consumer instances at peak load, and wanting seven days of retention on delete cleanup policy.

Following the partition topic's worked example, six expected consumers rounds up to eight partitions for headroom. Following the ISR topic's standard balance, replication factor three with min.insync.replicas two on a three broker cluster is the sensible default.

The resulting command names the topic, sets eight partitions, sets replication factor three, and passes two --config flags for retention.ms and min.insync.replicas, all in one single deliberate line rather than five separate follow up commands.

Running that command once, then immediately describing the topic to confirm every setting landed exactly as intended, completes the whole cycle from an idea in a planning meeting to a real, correctly configured topic ready for producers and consumers.

---

## 11. Dry Running A Create Command Before Committing

Some teams build a habit of first checking a proposed topic name against the existing topic list, exactly the list command covered in the very next topic, before ever running create for real.

This small extra step catches an accidental near duplicate name, such as a plural versus singular mismatch with an existing topic, before it becomes a second, confusingly similar topic sitting alongside the original.

It also gives you a chance to notice a colleague already created something similar for a related purpose, opening a quick conversation before two nearly identical topics end up serving overlapping needs across a team.

This habit costs one extra command and meaningfully reduces the kind of topic sprawl that makes a cluster's topic list harder to navigate for everyone six months later.

---

## 12. Common Create Topic Mistakes

- Forgetting the replication factor flag and getting a single unreplicated copy by accident
- Requesting a replication factor higher than the number of brokers actually in the cluster
- Creating a topic without setting a needed config override and forgetting to set it afterward
- Choosing a name that collides with an existing topic under the dot versus underscore trap covered in the topic module

Every one of these is caught immediately by either a clear error or a quick describe command, which is exactly why the very next topic in this module covers describing a topic right after this one.

---

## 13. Quick Answers To The First Questions

#### 1. Can I change partition count after creating a topic with the wrong number

You can increase it later using the mechanism covered in the topic module, though decreasing it is not supported at all. Getting it right at creation time avoids needing that path in the first place.

#### 2. Does creating a topic require the topic name to be unique across the whole cluster

Yes. A topic name is unique cluster wide, not per team or per application, which is exactly why the naming convention section in the topic module matters once more than one team shares a cluster.

#### 3. Is there a maximum length for a topic name

Yes, Kafka enforces a maximum character length on topic names, though it is generous enough that ordinary descriptive names following the domain dot event convention never come close to hitting it.

#### 4. Can I create a topic before any broker in the cluster is running

No. The create command needs to reach a running broker through the bootstrap server address to even begin, so at least one broker must already be up and accepting connections first.

#### 5. Does the order of flags in the create command matter

No. Command line flags for this script can generally be given in any order. What matters is that each flag is paired correctly with its own value, not the sequence they appear in.

#### 6. Can two different topics be created with the exact same partitions and replication factor

Yes, without any restriction. Configuration values are not required to be unique across topics. Only the topic name itself has to be unique cluster wide.

#### 7. What happens if the create command is interrupted partway through, such as a network drop

The controller either finished the operation before the interruption, leaving a fully created topic, or it did not start applying it at all. Running create again safely reveals which case happened, either succeeding cleanly or returning the already exists exception.

#### 8. Can I specify exactly which broker hosts which partition during creation instead of letting Kafka choose

Yes, through a manual replica assignment file passed to the same script, bypassing Kafka's automatic broker assignment entirely. This is an advanced option most teams never need outside specific rack aware placement requirements.

#### 9. Does creating a topic immediately make it visible to every existing consumer application

A consumer only sees a newly created topic once it explicitly subscribes to it. Existing consumers subscribed to other topics are completely unaffected by a brand new, unrelated topic being created elsewhere on the cluster.

---

**Key Takeaways**

- A create command boils down to four answers. Which cluster, what name, how many partitions, and how many replicas.
- The command does not return successfully until every assigned broker has actually created its share of the partition logs, making a successful create a real, immediate guarantee.
- Configuration overrides can be set directly at creation time through repeated --config flags, avoiding a topic ever briefly existing with the wrong settings.
- Creating a topic that already exists fails safely with an exception rather than silently changing its configuration, protecting against an accidental repeated command.
- Explicit creation, every time, is what keeps every topic on a cluster shaped by a real decision rather than by whatever a careless producer's auto created defaults happened to be.
- Replication factor can never exceed the number of brokers currently in the cluster, and a topic's name can never be changed later, which is exactly why getting both right at creation time matters so much.
- Working from a real expected consumer count and a real durability need, exactly as the partition and ISR topics described, turns picking numbers for a create command into a deliberate calculation rather than a guess.
- Checking the existing topic list before creating a new one is a cheap habit that prevents confusingly similar duplicate topics from accumulating over time.

