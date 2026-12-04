# Kafka Cluster

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-kafka-cluster

One broker sitting alone on one machine can already accept messages and hand them back out. So why does every real Kafka setup you will ever touch run as a group of machines instead of just one. This topic answers that question properly before the rest of the series starts assuming you already know it.

![A Kafka cluster made of three brokers with the orders topic spread across all three and the payments topic spread across two of them](../images/kafka-a-to-z-kafka-cluster/1788851864276-557573409.png)

*One cluster. Two topics. The partitions belonging to each topic get spread across whichever brokers make sense rather than sitting on just one machine.*

---

## 1. One Broker Was Never The Plan

Go back to the mailroom picture from the very first topic. One mailroom with one staff member works fine right up until the building gets busy. Packages start piling up faster than one person can sort them and the moment that one person goes home sick nothing moves at all.

A single Kafka broker has the exact same two problems. It can only push through so many reads and writes before the machine underneath it runs out of disk speed network bandwidth or memory. And if that one machine crashes every topic living on it goes down with it.

A cluster is Kafka's answer to both problems at once. Instead of one mailroom you open several branches that all agree to work as a single system. A customer never needs to know which branch actually holds their package. They just need to know the system as a whole always has it.

That is the whole idea behind a Kafka cluster in one sentence. A group of brokers that behave like one large broker from the outside while spreading the real work and the real risk across many machines on the inside.

---

## 2. What Actually Ties A Cluster Together

A cluster is not a pile of brokers that happen to run near each other. Every broker in a cluster shares the same cluster id and constantly talks to the others so that all of them agree on one single picture of what topics and partitions exist and where every one of those partitions currently lives.

Remember from the first topic that a topic gets split into partitions and that those partitions get spread across machines. A cluster is the thing that makes that spreading possible in the first place. Without a cluster there is nowhere to spread a partition to.

This is also why adding a broker to a cluster is such a small ceremony compared to standing up a brand new independent broker. A new broker just needs to know how to reach the cluster. Once it connects it learns the full picture from the cluster itself instead of needing to be told by hand.

- Every broker in the cluster shares one cluster id
- Every broker knows about every topic and every partition in the cluster
- Every partition lives on one or more of the brokers not on all of them
- Clients only need to know how to reach the cluster not any specific broker

That last point matters more than it looks. A producer or a consumer connects to the cluster once and Kafka itself tells that client exactly which broker to talk to for whichever partition it cares about. Nobody hardcodes a broker address into application code and expects it to still be correct a year later.

---

## 3. The Controller: One Broker With An Extra Job

Every broker in a cluster does the same core job of storing partitions and answering producers and consumers. But at any given moment exactly one broker in the cluster also carries an extra responsibility. That broker is called the controller.

The controller watches the health of every other broker in the cluster. The moment a broker disappears the controller is the one deciding which partitions that broker was responsible for and who should take over leadership of each of them.

The controller also handles the bookkeeping work nobody else in the cluster wants to duplicate. Creating a topic assigning its partitions to brokers and recording which broker leads which partition all flow through the controller first before the rest of the cluster hears about it.

![Broker 1 acting as the active controller sending metadata updates to Broker 2 and Broker 3 while both send heartbeats back](../images/kafka-a-to-z-kafka-cluster/1788851864571-848060251.png)

*The controller pushes out metadata changes. Every other broker sends a steady heartbeat back so the controller always knows who is still alive.*

Being the controller does not mean that broker stops doing normal broker work. It still stores partitions and still serves producers and consumers exactly like every other broker. The controller role just rides on top of one broker's regular job rather than needing a dedicated machine of its own.

### 3.1 Choosing A Controller

A cluster does not pick its controller by hand and it does not vote in some elaborate election every single time. The brokers in a cluster run a small group among themselves called the controller quorum and that quorum agrees on exactly one active controller at a time using a well studied consensus method called Raft.

If the active controller crashes or loses contact with the rest of the quorum the remaining members notice within seconds and agree on a new active controller among themselves. Producers consumers and every other broker in the cluster keep working the entire time without needing to be told anything changed.

> 💡 **Where the name KRaft actually comes from**
> 
> Older Kafka clusters relied on a separate system called ZooKeeper to elect a controller and store cluster metadata. Kafka eventually replaced that entire dependency with its own built in consensus system based on the Raft algorithm running directly among the brokers. The team named that replacement KRaft simply by mashing Kafka and Raft together. Starting with Kafka 4.0 ZooKeeper was removed from the project completely so every modern cluster runs on KRaft by default.

---

## 4. How The Cluster Remembers Everything

Somewhere the cluster needs to keep a running record of every topic every partition which broker leads it and which brokers are close enough to being caught up that they could safely take over. That running record is called cluster metadata.

The controller quorum owns this metadata and stores it the exact same way a regular topic stores messages. Every metadata change gets appended to an internal log and every broker in the cluster continuously reads that log to keep its own local copy of the metadata up to date.

This is a small piece of elegance worth noticing. Kafka did not invent a brand new storage system just to remember its own cluster state. It pointed its own append only log design back at itself and used it to solve its own bookkeeping problem.

Because every broker keeps its own current copy of the metadata a client asking any broker where a partition lives always gets a fast local answer. Nobody needs to make a slow round trip all the way back to the controller just to find out which broker to talk to next.

---

## 5. What Happens When A Broker Goes Down

This is the moment a cluster earns its keep. Picture partition zero of the orders topic. Broker two leads it. Broker one and broker three each hold a follower copy that stays continuously caught up with whatever broker two writes.

Broker two loses power in the middle of the night. The other brokers notice within seconds because its heartbeats stop arriving. The controller looks at partition zero sees that broker three was fully caught up and promotes broker three to leader without waking a single engineer.

![Before and after diagram showing broker two as leader of partition zero with two followers then broker two going down and broker three becoming the new leader](../images/kafka-a-to-z-kafka-cluster/1788851864652-295919074.png)

*The moment broker two stops sending heartbeats the controller promotes the most caught up follower. Producers and consumers get pointed at broker three automatically.*

Producers that were writing to broker two get a short error back telling them the leader changed. They ask the cluster again get pointed at broker three and carry on. Consumers do the exact same thing. Nobody needed to touch a config file and nobody needed to restart anything by hand.

> **A follower that falls behind cannot just step in**
> 
> Kafka will only promote a follower that was recently caught up with the leader. A follower that fell far behind before the crash sits out of the running until it catches up because promoting it early would quietly throw away messages nobody ever got to read. This is exactly why running with at least three copies of every partition is the normal recommendation rather than two.

While partition zero only has one working follower left instead of two Kafka calls it under replicated. The cluster keeps serving reads and writes the entire time. It simply has less of a safety cushion left until a replacement broker joins and a new copy gets built back up.

---

## 6. Growing A Cluster Without Any Downtime

A cluster that starts with three brokers rarely stays at three forever. Traffic grows a new region opens up or a team simply wants more room before disk space runs low. Kafka lets you add a broker to a running cluster without stopping anything already in flight.

A brand new broker starts up points itself at the existing cluster and announces itself. From that moment the cluster knows it exists. But an empty new broker does not automatically start holding any partitions on its own. Something still has to decide to move work onto it.

![Three brokers each holding two partitions before, then a fourth broker joining and one partition moving over to it after rebalancing](../images/kafka-a-to-z-kafka-cluster/1788851864702-772449057.png)

*Adding a broker does not move anything by itself. A partition reassignment has to be triggered before the new machine starts sharing the load.*

That decision is called a partition reassignment. Someone running the cluster or an automated tool tells Kafka to move specific partitions onto the new broker and Kafka copies the data over in the background while everything keeps serving live traffic the entire time.

Only once the new copy is fully caught up does Kafka switch reads and writes over to it and drop the old copy from wherever it used to live. A well run reassignment is invisible to every producer and consumer using the cluster while it happens.

This is also the honest reason a lot of teams slightly over provision their partition counts up front. Kafka can move an existing partition to a new broker but it cannot split one partition into two later without some real planning. Deciding partition counts too small early on is a common regret worth avoiding.

---

## 7. Small Cluster Next To Big Cluster

A developer running Kafka on a laptop for the first time is usually looking at a cluster of exactly one broker just to keep things simple while learning. That single broker cluster works fine for practice but it carries every weakness this topic already walked through.

A small production cluster for a real but modest company often looks like three brokers running on three separate machines. Three is not a random number. It is the smallest size that lets a partition survive one broker failing while still keeping two healthy copies behind it.

A large company running Kafka at serious scale looks nothing like that. LinkedIn where Kafka was born runs clusters stretching well past a hundred brokers moving trillions of messages every single day across many separate clusters rather than one enormous one.

Uber runs many Kafka clusters split across regions so that a rider app in one city never depends on a broker sitting halfway across the world. Splitting work across multiple smaller clusters instead of one giant one is itself a deliberate design decision many large companies make on purpose.

The lesson underneath all of these numbers is the same one. A cluster is not a fixed size decided once. It is meant to grow one broker at a time as the actual traffic in front of it grows rather than being sized once and left alone forever.

---

## 8. What A Cluster Does Not Protect You From

It is easy to hear all of this and assume a cluster makes Kafka unbreakable. It does not. A cluster protects you from one broker failing. It does nothing on its own if every broker sits in the same data center and that entire data center loses power.

A cluster also will not save you from a mistake made at the application layer. If a producer sends bad data into a topic every broker in the cluster will faithfully store that bad data across every replica exactly as instructed. Replication protects against hardware failure. It does not check whether the data itself makes sense.

Running a cluster also is not free of ongoing attention. Someone still needs to watch disk usage across every broker keep an eye on under replicated partitions and plan capacity before a cluster quietly runs out of room. A cluster removes a single point of failure. It does not remove the need for anyone to watch it.

None of this makes a cluster a weak idea. It simply means a cluster solves the specific problem of one machine failing and leaves every other kind of problem for you to plan around separately.

---

## 9. Quick Answers To The First Questions

#### 1. Can a Kafka cluster run on just one broker

Yes and this is common for local development. It just means every partition has exactly one copy sitting on one machine so there is nothing left to fail over to if that machine goes down.

#### 2. Does every broker in a cluster hold a copy of every partition

No. Each partition lives only on the specific brokers assigned to it. A broker in a large cluster might hold thousands of partitions while never touching most of the topics that exist elsewhere in that same cluster.

#### 3. What happens to the controller role if that broker itself goes down

The remaining members of the controller quorum notice within seconds and agree on a new active controller among themselves. The rest of the cluster keeps running the entire time this happens.

#### 4. Does adding a broker automatically rebalance existing partitions onto it

No. A new broker joins the cluster empty. Moving existing partitions onto it requires a partition reassignment triggered on purpose either by hand or by an automated tool watching the cluster.

#### 5. Is a bigger cluster always a better cluster

No. A cluster should be sized against real traffic and real durability needs. Oversized clusters mostly just add machines somebody has to keep watching without solving a problem that actually exists yet.

---

**Key Takeaways**

- A Kafka cluster is a group of brokers that behave like one large broker from the outside while spreading real work and real risk across many machines on the inside.
- Every broker shares one cluster id and keeps its own up to date copy of the cluster metadata so any broker can answer a client quickly without asking the controller every time.
- The controller is a normal broker carrying an extra job. It tracks broker health and decides who takes over leadership the moment another broker disappears.
- Modern Kafka clusters elect their controller through a Raft based quorum called KRaft rather than the older ZooKeeper dependency the project has now fully removed.
- Adding a broker to a running cluster does not move any data by itself. A partition reassignment is what actually shifts load onto the new machine.
- A cluster protects you from one broker failing. It does not protect you from a whole data center going down or from bad data written by a careless producer.

