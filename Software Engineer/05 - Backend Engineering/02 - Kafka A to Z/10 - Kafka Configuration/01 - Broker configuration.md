# Broker configuration

*Kafka A to Z › Kafka Configuration*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-10-kafka-configuration/kafka-a-to-z-broker-configuration

Broker configuration is the set of settings a Kafka broker reads on startup that control how it behaves as part of a cluster. What actually lives in these settings. Everything from a broker's own identity to how much disk space it will use before deleting old data.

Kafka Installation back in Module 3 briefly touched a broker's startup file without explaining what most of it meant. This topic opens that file up properly.

A firm grasp of this material pays off immediately once actually running or troubleshooting a real Kafka cluster rather than just a local single-broker test setup.

Every setting explored across the rest of this module traces back to a config value living somewhere in this same broker file or its topic-level overrides.

Nothing here is purely academic. Every value covered has a direct visible effect on how a real cluster behaves under real traffic.

---

## 1. Where Broker Settings Actually Live

Every broker reads its settings from a file called server.properties at startup. Whatever is written there becomes that broker's active configuration the moment it joins the cluster.

![The server properties file being read on startup then applied to a running broker before it joins the cluster](../images/kafka-a-to-z-broker-configuration/1789278002992-855509371.png)

*Nothing in this file matters until the broker process actually starts. Editing it later needs a restart unless the specific setting supports dynamic updates.*

A brand new broker ships with reasonable defaults for most settings so a small test cluster can run with almost no configuration changes at all.

---

## 2. The Main Categories Worth Knowing

Broker settings fall into a handful of natural groups: identity and network and storage and replication defaults being the four most important to understand early.

![Broker configuration branching into identity settings network settings storage settings and replication default settings](../images/kafka-a-to-z-broker-configuration/1789278003322-260161661.png)

*Almost every setting a new Kafka operator touches falls into one of these four buckets.*

#### 1. Identity Settings

broker.id gives each broker a unique number within the cluster. Two brokers can never share the same ID and this value stays static for the life of that broker.

#### 2. Network Settings

listeners controls which addresses and ports a broker accepts connections on. Getting this wrong is one of the most common reasons a fresh Kafka setup fails to connect at all.

advertised.listeners works alongside it and tells clients how to actually reach a broker from outside its own network. That distinction trips up many first-time cloud deployments.

Checking a setting's dynamic status before attempting a live change avoids the surprise of finding out it needed a restart only after the change already failed to apply.

#### 3. Storage Settings

log.dirs points at the directories on disk where a broker actually stores partition data. Partition failure back in Module 9 already covered what happens when one of these directories fails.

Listing more than one directory here is exactly what enables the JBOD-style isolation that same topic described in detail.

#### 4. Replication Defaults

default.replication.factor sets what new topics use automatically when nobody specifies a value explicitly. Replication factor back in Module 9 covered what this number actually controls.

---

## 3. Static Versus Dynamic Configuration

Some broker settings only take effect on startup and require a full restart to change. Others can be updated live on a running broker with no downtime at all.

![A static setting like broker id needing a file edit and restart while a dynamic setting like log retention can be changed live with kafka-configs.sh](../images/kafka-a-to-z-broker-configuration/1789278003436-394912241.png)

*Knowing which category a setting falls into saves an operator from unnecessarily restarting a healthy broker.*

broker.id is a classic static setting since changing a broker's identity mid-flight would confuse the entire cluster. Many performance-tuning settings support dynamic updates instead specifically so operators can tune a live cluster safely.

> **Note**
> 
> kafka-configs.sh --describe against a running broker shows exactly which of its current settings are dynamic and which ones would need a restart to change.

---

## 4. How A Broker Default Relates To A Topic Override

Many broker-level settings act purely as defaults. A topic created without specifying its own value simply inherits whatever the broker currently has configured.

![A broker wide default value and a topic level override both feeding into the actual effective setting with the topic override winning whenever it exists](../images/kafka-a-to-z-broker-configuration/1789278003534-300563624.png)

*min.insync.replicas back in Module 9 already showed this exact pattern in action for one specific setting.*

This same override pattern repeats across many broker settings and not just replication-related ones. Topic configuration comes up soon in this module and covers exactly how that override mechanism works in general.

Recognizing this pattern early makes every later per-topic setting far easier to reason about instead of feeling like a brand new rule each time.

> 💡 **Think**
> 
> A broker's default.replication.factor gets changed after a hundred topics already exist on the cluster. What happens to those existing topics' replication factor.

Nothing changes for them. A default only applies at the moment a new topic gets created. Existing topics keep whatever replication factor they were originally given.

Changing an already-created topic's replication factor afterward requires a separate reassignment step entirely rather than simply updating the broker default.

---

## 5. Consistency Across A Real Cluster

Most broker settings should stay identical across every broker in a cluster. A few such as broker.id and the specific network address must be unique to each machine by design.

![Three brokers in one cluster sharing the same log directory pattern and replication defaults while each keeping its own unique broker id](../images/kafka-a-to-z-broker-configuration/1789278003645-150280960.png)

*Mismatched settings across brokers are a common source of confusing hard-to-diagnose cluster behavior.*

A cluster where one broker quietly runs different storage or replication defaults than its neighbors can behave unpredictably in ways that are genuinely difficult to trace back to the actual cause.

Configuration management tools built for Kafka deployments exist specifically to keep this kind of drift from happening across a large fleet of brokers.

---

## 6. A Few More Settings Worth Knowing Early

num.partitions sets the default partition count for a new topic when nobody specifies one. It echoes the same default-versus-override pattern already seen with replication factor.

log.retention.hours controls how long Kafka keeps data around before deleting it. Almost every real deployment ends up tuning this away from its default at some point.

auto.create.topics.enable decides whether Kafka silently creates a topic the first time a producer writes to a name that does not exist yet. Many production teams deliberately turn this convenience off.

> **Note**
> 
> Leaving auto.create.topics.enable on can quietly create typo topics no one intended. That is exactly why many teams disable it and require topics to be created explicitly.

---

## 7. Reading And Changing Broker Configuration Safely

kafka-configs.sh --describe --broker 1 shows every current setting for that specific broker including both its own overrides and whatever value it inherited from a default.

Changing a setting on one broker at a time and confirming its effect before rolling the same change out cluster-wide avoids surprising an entire production cluster at once.

That cautious rollout habit matters even more for a setting affecting performance broadly since a bad value can quietly degrade every partition on that broker at once.

---

## 8. A Quick Recap

Broker configuration lives in server.properties. It splits into identity and network and storage and replication categories. It changes either statically or dynamically depending on the setting and often acts as a default a topic can override.

Producer configuration comes up right after this and moves from the broker's own settings to the settings a client actually controls when writing data.

---

## 9. A Simple Way To Picture Broker Configuration

Think of server.properties as an employee's onboarding paperwork. Some fields like an employee ID never change once assigned. Others like a work schedule can be updated any time without starting a whole new job.

Company-wide policies apply to every employee by default. A specific team can still override certain policies for its own needs exactly the way a topic can override a broker default.

---

## 10. Config Files Versus Command-Line Tools

server.properties covers startup configuration. kafka-configs.sh covers changes to a broker or topic that is already running.

A new cluster typically gets most of its identity and network settings through the startup file. It then gets fine-tuned afterward through the command-line tool as real traffic patterns become clear.

#### 1. Why Not Just Use One Tool For Everything

Some settings genuinely cannot change without a restart such as broker.id and the storage directories a broker was originally pointed at. The two tools exist because the underlying settings behave differently.

Forcing every setting through one single mechanism would either make static settings feel unnecessarily rigid or make dynamic settings unnecessarily disruptive to change.

---

## 11. Common Questions

#### 1. Can I Change broker.id After A Broker Is Already Running

Not safely. broker.id is meant to be fixed for the life of that broker. Changing it effectively creates what the cluster sees as a brand new broker identity.

#### 2. Do All Brokers In A Cluster Need The Exact Same Kafka Version

Not strictly during a rolling upgrade though running mismatched versions for longer than necessary is generally discouraged. Broker failure back in Module 9 already covered why upgrades happen one broker at a time.

#### 3. Where Can I See Every Available Broker Setting At Once

The official Kafka documentation lists every broker configuration key along with its default value and whether it supports dynamic updates. That makes it the most reliable reference to check against.

Bookmarking that reference early saves considerable time later when a specific setting name needs looking up during real troubleshooting.

#### 4. Does Changing A Dynamic Setting Affect Every Broker At Once

Only if applied cluster-wide through the right kafka-configs.sh command. A per-broker dynamic change only affects that one specific broker unless explicitly targeted at the whole cluster.

#### 5. Should auto.create.topics.enable Stay On In Production

Most production teams turn it off. Requiring explicit topic creation catches typos and naming mistakes early instead of quietly creating a stray topic nobody meant to create.

A staging or local development environment often keeps it on purely for convenience while iterating quickly during early development.

Switching it off once moving toward production is a small but meaningful step in tightening up a cluster's overall configuration discipline.

#### 6. Does A Higher num.partitions Default Always Help Performance

Not automatically. More partitions can improve parallelism but also add real overhead for the controller and every consumer group. Partition assignment back in Module 8 already covered the cost side of that tradeoff.

#### 7. Is There A Way To See Which Settings Differ Across Brokers

Running kafka-configs.sh --describe against each broker individually and comparing the output by hand is the most direct way since Kafka does not ship a built-in cross-broker diff tool.

Many teams script this comparison themselves once a cluster grows large enough that manual checking becomes impractical.

---

## 12. Why This Topic Comes First In Module 10

Every other topic in this module builds on the vocabulary introduced here: what a setting is and where it lives and how a default relates to an override.

Producer configuration and Consumer configuration and Topic configuration each apply this exact same mental model to their own specific corner of Kafka.

Understanding broker configuration well first makes every one of those later topics feel familiar rather than like an entirely new set of rules to learn.

Producer configuration is the very next stop and moves the focus from the broker's own settings to what a client writing data actually gets to control.

Getting comfortable with kafka-configs.sh describe on a test cluster before ever touching a production broker pays off enormously once real settings actually need adjusting.

That comfort turns configuration from a source of anxiety into just another routine part of running Kafka well.

