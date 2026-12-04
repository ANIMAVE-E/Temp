# Leader & Follower

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-leader-follower

Leader and follower have shown up in nearly every topic so far as a quick footnote to explain how a partition survives a crash. They deserve a full topic of their own because the actual mechanics underneath them explain several behaviors that otherwise look mysterious.

By the end of this topic the phrase acks equals all will mean something concrete rather than just a setting you were told to trust, and a rebalance moving leadership around for no obvious crash will stop looking like a bug.

Everything here builds directly on the cluster and partition topics from earlier in this module, so it is worth having the leader epoch and the basic idea of an in sync replica set fresh before continuing.

---

## 1. Followers Fetch, They Are Not Pushed To

A natural first guess is that a leader actively pushes new data out to its followers the moment it arrives. Kafka actually works the other way around entirely.

![A follower broker sending a fetch request to the leader asking for everything after offset forty, receiving the records, and appending them to its own local replica](../images/kafka-a-to-z-leader-follower/1788854109918-279565597.png)

*A follower behaves exactly like a regular consumer toward its leader. It asks for data starting from a specific offset rather than waiting to be handed anything.*

A follower runs its own continuous fetch loop against the leader, asking for records starting right after whatever it has already replicated, in a pattern that should look familiar from the consumer topic earlier in this module.

Every broker in a cluster can be a leader for some partitions and a follower for others simultaneously, exactly as the earlier broker topic already described. Nothing here treats a leader and a follower as different kinds of machine, only as different roles a broker plays per partition.

This design choice keeps Kafka's replication logic simple by reusing the same fetch mechanism for two different purposes. A consumer fetching for an application and a follower fetching for replication are, under the hood, remarkably similar conversations with a broker.

A follower's fetch requests never pause for application level processing the way a consumer's poll loop can. There is no equivalent of max.poll.interval.ms to worry about here, since a follower's only job is copying data as fast as it reasonably can.

---

## 2. The High Watermark: What A Consumer Is Actually Allowed To See

A leader can have data sitting in its own log that no consumer is allowed to read yet. This sounds strange until you see exactly why Kafka holds some of the newest data back on purpose.

![A leader's log with offsets zero to seventy nine fully replicated to every in sync replica sitting behind a high watermark at offset eighty, while offsets eighty to ninety nine are written but not yet visible to consumers](../images/kafka-a-to-z-leader-follower/1788854110262-986929431.png)

*The high watermark is the boundary between data that is safely replicated and data that is still exposed to being lost if the leader crashed right now.*

The high watermark marks the highest offset that every current in sync replica has confirmed it holds. Kafka only ever lets a consumer read up to that point, never past it, no matter how much newer data the leader itself has already written.

This exists specifically to protect against a leader crashing right after accepting a write but before followers finished replicating it. If consumers could already see that unreplicated data and the leader then vanished, that data could disappear from under a consumer that already believed it had read it.

Under healthy conditions with fast followers this delay is small enough that nobody notices it. It only becomes visible during exactly the kind of replication slowdown the note below describes.

> **The high watermark advances only as fast as the slowest in sync replica**
> 
> If every follower in the in sync replica set is keeping up well the high watermark trails the leader's actual log by only a small, healthy amount. A follower that is struggling to keep pace directly slows down how quickly new data becomes visible to consumers, which is one more reason a struggling replica is everyone's problem and not just its own.

---

## 3. The Write Path From Producer To Acknowledgment

Tracing one write end to end through leadership and replication ties the producer topic's acks setting directly to the mechanics this topic has been building up.

![A producer using acks all writing a message to the leader which appends it locally, followers fetching and replicating it, the leader advancing its high watermark once the in sync replica set has caught up, and only then acknowledging the write back to the producer](../images/kafka-a-to-z-leader-follower/1788854110539-749188662.png)

*acks all is really just a producer agreeing to wait for the exact moment this topic has been describing, the high watermark catching up to the offset it just wrote.*

The leader appends the message to its own log immediately. Followers pick it up on their own next fetch cycle exactly as described earlier. Once enough of them have replicated it to satisfy the in sync replica set, the high watermark moves past that offset.

Only once that happens does the leader send its acknowledgment back to a producer using acks all. A producer using acks one never waits for any of this and gets acknowledged the moment the leader alone has the data, well before the high watermark necessarily catches up.

Seeing this full path laid out end to end is usually the moment acks all stops feeling like an arbitrary setting and starts feeling like a direct, sensible consequence of how replication actually works underneath it.

---

## 4. Preferred Leaders And Leadership Imbalance

Leadership does not only change hands during a crash. Kafka assigns every partition a preferred leader when the topic is first created, and under healthy conditions that preferred replica is the one actually leading.

![Broker two temporarily leading partitions that used to belong to broker one after it restarted, until a preferred leader election runs and moves leadership back to broker one](../images/kafka-a-to-z-leader-follower/1788854110377-137466740.png)

*A broker coming back online after a restart does not automatically reclaim leadership. A separate step has to actually move it back.*

When a broker restarts after routine maintenance, the partitions it used to lead have already been reassigned to other brokers during its absence. It comes back only as a follower, even for partitions it was originally meant to lead.

Left alone this quietly concentrates leadership onto whichever brokers happened to stay up the whole time, unevenly loading them with more client traffic than brokers that only hold follower replicas. A preferred leader election is the deliberate fix, moving leadership back to each partition's originally intended leader once it is healthy again.

Most production clusters run this check automatically on a schedule so leadership naturally rebalances back to normal after routine restarts without anyone needing to trigger it by hand every time.

Leadership imbalance is easy to miss since every partition individually still works fine. It only shows up as one broker running noticeably hotter than its neighbors despite the cluster otherwise looking perfectly healthy.

---

## 5. When A Follower Falls Behind

A follower's fetch requests can slow down or stop entirely for reasons ranging from a genuinely crashed broker to a machine simply struggling under heavy load without actually being down.

![A follower that stops fetching for too long exceeding replica.lag.time.max.ms and getting removed from the leader's in sync replica set](../images/kafka-a-to-z-leader-follower/1788854110476-613219173.png)

*Falling too far behind has a real consequence separate from crashing outright. A slow but technically alive follower still gets dropped from the safety net.*

replica.lag.time.max.ms sets how long a follower is allowed to go without catching up before the leader gives up on counting it as in sync. This protects the durability guarantee behind acks all from being quietly weakened by one chronically slow replica.

This is deliberately a separate concern from the leader epoch and clean leader election covered in the partition and cluster topics. Falling out of the in sync set is about ongoing pace. Leader election is about who takes over when a leader is actually gone. The next topic in this series covers the in sync replica set itself in full depth.

A follower that falls out of sync is not thrown away permanently. It keeps fetching in the background and, once it genuinely catches back up, rejoins the in sync replica set on its own without needing any manual recovery step.

---

## 6. Replica Placement: Not Just Any Broker Will Do

Choosing which brokers hold a partition's replicas is not a random draw across the cluster. Kafka's default placement logic actively tries to avoid putting every copy of a partition in a position where one shared failure could take all of them out together.

A cluster that tells Kafka about its rack layout through a broker's rack configuration lets the assignment logic spread a partition's replicas across different racks on purpose, so a single rack losing power does not simultaneously take down the leader and every follower for the same partition.

Cloud deployments extend this same idea to availability zones. Spreading replicas of one partition across three separate availability zones means a single zone outage still leaves at least one replica standing, keeping the partition alive and able to elect a new leader.

> **Rack awareness has to be configured, it is not automatic**
> 
> Kafka only spreads replicas intelligently across racks or zones if every broker is actually told which rack or zone it lives in through configuration. A cluster running without that configuration set can end up with all three replicas of a critical partition sitting in the same rack purely by chance, quietly defeating the entire purpose of a replication factor of three.

Checking replica placement against real physical or cloud topology is a worthwhile exercise the first time a cluster moves from a single rack test environment into a real multi rack or multi zone production deployment.

This same placement awareness also factors into the partition reassignment work covered in the cluster topic, since a manually triggered reassignment can just as easily undo careful rack spreading if the person running it is not paying attention to broker topology.

---

## 7. Monitoring Leader Health In Practice

A handful of metrics specifically about leadership and replication tend to catch problems well before they turn into a real incident, complementing the broker level metrics covered in the earlier broker topic.

- LeaderCount per broker shows whether leadership is spread evenly or concentrated unhealthily onto a few machines
- OfflinePartitionsCount should read zero, since anything above that means some partition currently has no leader at all
- UnderReplicatedPartitions revisited here specifically flags partitions where the in sync replica set has shrunk
- IsrShrinksPerSec and IsrExpandsPerSec churning constantly hints at a flaky follower repeatedly falling out and rejoining the in sync set

OfflinePartitionsCount deserves particular attention since it is one of the few metrics that directly represents active data unavailability rather than a leading indicator of a future problem. Any value above zero warrants immediate attention.

A LeaderCount that stays lopsided for a long stretch after a broker restart is usually a sign that automatic preferred leader election either is not enabled or is not running on a frequent enough schedule for that cluster's needs.

Dashboards tracking these metrics per broker rather than only as cluster wide averages tend to catch a single struggling machine far sooner than an aggregate view that can hide one bad broker among many healthy ones.

---

## 8. A Worked Failure Scenario From Start To Finish

Tying every piece from this topic together in one concrete walk through makes the whole mechanism click far better than treating each piece in isolation.

Partition zero of the orders topic sits at leader epoch four with broker two as leader. Its high watermark reads offset two hundred, and brokers one and three are both fully caught up as in sync followers.

Broker two suddenly loses power. Brokers one and three both notice its heartbeats have stopped, and the controller confirms broker two is unreachable through the mechanisms covered in the cluster topic.

The controller checks the in sync replica set, finds both broker one and broker three fully caught up, and promotes broker one to leader, stamping this change as leader epoch five for this partition.

Producers and consumers that were talking to broker two receive an error indicating it is no longer the leader, look up the current leader, and redirect to broker one without any manual intervention required.

Broker three, now a follower of broker one instead of broker two, continues fetching exactly as before, simply pointed at a different leader. The high watermark keeps advancing from wherever it left off, and no already acknowledged data under acks all was lost anywhere in this sequence.

Hours later broker two comes back online, rejoins the cluster, and starts catching up as a follower of broker one. Once it is fully caught up and the next scheduled preferred leader election runs, leadership moves back to broker two since it remains the preferred replica for this partition.

Every mechanism covered separately in this topic, fetch based replication, the high watermark, leader epochs, and preferred leader election, appeared together in this one ordinary sequence of events. None of it required a human to intervene at any step.

---

## 9. Leader Election In Practice

The cluster topic already covered the basic shape of leader election following a crash. Seeing it again with the high watermark in view fills in one detail that was missing earlier.

The controller only promotes a replica that was part of the in sync set at the moment of the crash, which by definition means it had already caught up to the high watermark. This is exactly why a clean leader election never loses any data that had already been acknowledged under acks all.

This is also why a partition with only one in sync replica left, itself the leader, has genuinely nothing left to promote if that last replica fails. Maintaining a healthy in sync replica set is what keeps a clean election actually possible when it matters.

A cluster can be configured to allow an out of sync replica to become leader anyway during a severe outage where no in sync replica survives at all. This is called an unclean leader election and it trades availability for durability by definition, since that replica is missing some already acknowledged data.

Picture a partition where every in sync replica's broker fails at once, an unlikely but real scenario during something like a whole data center outage. Without unclean leader election that partition simply stays unavailable until at least one of its original replicas comes back.

> 💡 **Unclean leader election is a choice, not a default anyone should assume**
> 
> Kafka disables unclean leader election by default in modern versions specifically because silently losing already acknowledged data is a serious consequence most systems should not accept without a very deliberate decision. Enabling it trades a rare total outage for the risk of quiet data loss during that same rare event, and that tradeoff deserves a real conversation rather than a default nobody thought about.

---

## 10. Common Leader And Follower Misconceptions

- Assuming a follower receiving pushed data from the leader rather than actively fetching it
- Assuming acks all waits for every replica ever assigned rather than just the current in sync set
- Assuming a restarted broker automatically reclaims its old leadership immediately
- Confusing falling out of the in sync replica set with a broker being completely down

Every one of these misconceptions leads to the same kind of surprise, expecting stronger or different guarantees than Kafka is actually providing in a specific situation.

Revisiting this list after reading the worked scenario above tends to make each misconception noticeably easier to spot in real monitoring output or real incident logs going forward.

---

## 11. Quick Answers To The First Questions

#### 1. Can a follower serve a fetch request from a consumer directly

By default no, consumers read from the leader. Newer Kafka versions support follower fetching for consumers in specific topologies such as reading from a geographically closer replica, though this remains a deliberate opt in rather than the default behavior.

#### 2. Does the high watermark ever move backward

No. It only ever advances forward as replication catches up, consistent with every other offset based concept in this series that only ever counts upward.

#### 3. What happens to in flight fetch requests when leadership changes

A follower or consumer whose request was in flight against the old leader receives an error indicating it is no longer the leader and simply redirects its next request to whichever broker is now leading, without any special handling required from application code.

#### 4. Is a partition ever without any leader at all

Briefly yes, during the short window between a leader failing and the controller finishing the election of a replacement. Writes and reads for that specific partition pause during that narrow window until a new leader is confirmed.

#### 5. Does every partition in a cluster share the same leader

No. Leadership is assigned per partition individually, which is exactly what spreads both write load and read load across every broker in a healthy cluster rather than concentrating it on one machine.

#### 6. Does rack awareness slow down replication

It can add a small amount of network latency compared to replicas sitting physically close together, which is a reasonable and deliberate tradeoff for the durability gained from surviving a whole rack or zone failure.

#### 7. Can a preferred leader election be triggered manually

Yes. Standard admin tooling can trigger it on demand rather than waiting for an automatic scheduled run, which is useful right after a maintenance window where leadership needs to be rebalanced back sooner.

#### 8. Does a follower ever reject data sent from a leader during a fetch

Under normal operation no, since the follower is the one requesting that exact data. A leader epoch mismatch during a leadership change can cause a follower to truncate its own log to a common point before resuming, which is a safety check rather than an ordinary occurrence.

---

**Key Takeaways**

- Followers replicate by actively fetching from the leader on their own schedule, the same mechanism a regular consumer uses, rather than having data pushed to them.
- The high watermark marks the boundary of what every in sync replica has confirmed, and consumers can never read past it regardless of how much newer data the leader has already written.
- acks all on a producer is really just waiting for the high watermark to catch up to the offset it just wrote, tying the producer topic directly to the mechanics covered here.
- A restarted broker does not automatically reclaim leadership. A preferred leader election is the deliberate step that rebalances leadership back to normal afterward.
- Falling out of the in sync replica set through replica.lag.time.max.ms is a separate concern from a broker crashing outright, and it directly protects the durability guarantee behind acks all.
- Clean leader election only ever promotes a replica that was already in sync. Unclean leader election trades that guarantee for availability during a severe outage and is disabled by default for good reason.
- Replica placement matters as much as replica count. Rack or availability zone awareness has to be configured deliberately or a replication factor of three can still fail together as one shared point of failure.
- OfflinePartitionsCount and LeaderCount are the two metrics most worth watching for leadership health, catching both active unavailability and unhealthy leadership concentration.

