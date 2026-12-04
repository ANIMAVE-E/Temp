# Follower replica

*Kafka A to Z › Replication & Fault Tolerance*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-9-replication-fault-tolerance/kafka-a-to-z-follower-replica

A follower replica is a copy of a partition sitting on a different broker than the leader. What is a follower replica doing all day. Copying the leader's data as fast as it can and nothing else.

Leader replica already named followers as the copies trailing behind the leader without going into how the copying actually happens. That gap gets closed here.

A follower never accepts writes from a producer. It never serves reads to a consumer under normal conditions either.

Its single job is staying close enough to the leader that it could take over instantly if it ever had to.

---

## 1. What A Follower Spends Its Time Doing

A follower runs a background thread whose only task is fetching new records from the leader. Nothing about producing or consuming touches this thread directly.

![A producer writing to the leader replica a consumer reading from the leader replica and follower replicas quietly copying data on the side](../images/kafka-a-to-z-follower-replica/1789236618177-798189543.png)

*Followers sit outside the main read and write path entirely. Their whole role plays out between them and the leader.*

Picture three brokers holding one partition. One is the leader. The other two are followers and each one runs its own private copy of that fetch thread.

That thread does not wait for something interesting to happen. It keeps asking the leader for whatever is new over and over for as long as the broker stays up.

---

## 2. The Fetch Loop

A follower asks the leader for records the same way a consumer would through a fetch request. Sending Messages back in Module 6 covered this request shape from the producer side.

![A follower sending fetch requests to the leader and appending each batch of returned records to its own local log](../images/kafka-a-to-z-follower-replica/1789237557409-828101296.png)

*The follower names the offset it already has. The leader replies with everything newer than that.*

Say a follower's log ends at offset 40. Its fetch request tells the leader exactly that and the leader hands back records 41 onward.

The follower appends whatever comes back straight onto its own log then immediately sends the next fetch request naming its new highest offset.

This loop never really stops. Even a follower that has fully caught up keeps asking anyway so it can receive the instant something new lands on the leader.

#### 1. Why Not Push Instead Of Pull

A leader could in theory push new records out to every follower itself. Kafka does not build it that way.

Pulling puts each follower in control of its own pace. A slow broker with heavy disk load can fetch less often instead of getting flooded by a leader that has no idea it is struggling.

#### 2. Tuning How Often A Follower Fetches

Two broker settings shape the fetch loop's rhythm. fetch.min.bytes tells the leader how much new data to wait for before replying. replica.fetch.wait.max.ms caps how long the leader waits even if that amount never arrives.

Waiting for a bigger batch cuts down on wasted round trips during quiet periods. It also adds a small delay before a follower sees the newest record.

> **Note**
> 
> A follower's fetch request is nearly identical in shape to a consumer's fetch request. Kafka reuses the same request type for both under the hood.

---

## 3. How A Leader Tracks Every Follower

A leader does not just answer fetch requests and forget about them. It keeps a running record of exactly which offset each follower last confirmed.

That running record is what lets the leader calculate the high watermark: the highest offset copied onto every in-sync replica. A consumer's default read never goes past that point.

Say a leader sits at offset 100 and its slowest in-sync follower has only reached offset 96. The high watermark stays at 96 even though the leader itself already holds more.

> 💡 **Think**
> 
> Why would Kafka hide records the leader already has just because a follower has not copied them yet. Think about what a consumer reading past that point would lose if the leader failed one second later.

Hiding those extra records protects consumers from ever reading something that could vanish. If the leader failed right then a promoted follower would not have those records at all.

#### 1. Every Fetch Request Doubles As A Progress Report

Each time a follower sends a fetch request it is quietly telling the leader how far it has gotten. The leader uses that to update its per-follower tracking and recompute the high watermark.

A follower that stops sending fetch requests stops reporting progress too. That silence is exactly what eventually gets it marked as lagging and removed from the in-sync set.

---

## 4. Being Caught Up Versus Falling Behind

A follower is caught up when its log offset matches the leader's offset or sits very close to it. Anything meaningfully behind that counts as lagging.

![One follower one record behind the leader counting as caught up and another follower forty records behind counting as lagging](../images/kafka-a-to-z-follower-replica/1789236618709-237816051.png)

*Small gaps are normal and expected. Large or growing gaps are the sign something is wrong.*

A small gap of a few records is completely normal. Network time and processing time alone guarantee a follower is never perfectly identical to the leader at every instant.

Kafka tracks two things per follower to decide how far behind is too far: how many records it trails by and how much time has passed since its last successful fetch.

The setting replica.lag.time.max.ms controls that time-based check. Miss that window and the broker gets treated as lagging regardless of the raw record count.

---

## 5. What Happens When A Follower Falls Behind

A follower that stops fetching on time gets removed from the in-sync set of replicas for that partition. ISR is up next and covers exactly what that set means and why it matters.

![A slow follower losing its in sync status then recovering and quietly rejoining once it catches back up](../images/kafka-a-to-z-follower-replica/1789236618824-710673433.png)

*Falling behind is not permanent or fatal. It is a temporary state a healthy broker usually recovers from on its own.*

The replica does not vanish and it does not stop copying data. It keeps fetching in the background exactly like before.

Once it closes the gap and stays close enough for long enough the leader quietly adds it back. No manual step is needed on either side.

A slow disk or a burst of network congestion or a broker under heavy load are the usual reasons a follower slips behind in a real cluster.

---

## 6. Why Being Caught Up Actually Matters

Only a caught-up follower is eligible to become the new leader if the current leader fails. A lagging one gets skipped even if it is the only other replica alive.

![A caught up follower becoming the new leader after a failure while a lagging follower outside the in sync set gets passed over](../images/kafka-a-to-z-follower-replica/1789236618916-369634252.png)

*Promoting a replica that is missing recent records would silently lose data. Kafka refuses to do that by default.*

Promoting a follower that is far behind would mean the new leader is missing records producers already got acknowledgment for. That silently breaks the durability guarantee the whole replication design exists to protect.

Leader election is a few topics ahead and walks through exactly how Kafka picks among the eligible followers once a leader actually fails.

This is the real payoff for keeping every follower caught up in the first place. It is not busywork. It is what makes failover safe.

---

## 7. Where A Follower's Data Actually Lives

A follower stores its copy on disk in the exact same log segment format the leader uses. Nothing about the file layout marks it as a follower's copy versus a leader's copy.

This matters during a leader failure. The moment a follower gets promoted its existing files are already in the right shape so there is no conversion step and no rebuilding from scratch.

![A caught up follower becoming the new leader after a failure while a lagging follower outside the in sync set gets passed over](../images/kafka-a-to-z-follower-replica/1789236618916-369634252.png)

*A promoted follower simply starts accepting writes on the log it already had. Its files do not change shape at all.*

Broker failure comes up soon in this same module and walks through this promotion moment step by step from the cluster's point of view.

#### 1. Disk Space Cost Of Being A Follower

A follower needs roughly the same disk space as the leader for that partition since it is holding a full copy. Replication factor already covered this cost at the whole-cluster level.

Three followers for one partition means three extra full copies sitting on three separate brokers. Each one grows and shrinks in step with the leader's own retention settings.

---

## 8. A Quick Recap

A follower replica copies a partition's data from its leader through a continuous pull-based fetch loop. It stays either caught up or briefly lagging and only a caught-up follower ever qualifies to take over as leader.

Leader replica explained the side that accepts writes. Follower replica explains the side that quietly keeps a backup ready. ISR next names the exact group these caught-up followers belong to.

---

## 9. Common Questions

#### 1. Can A Follower Ever Serve Reads

Not by default. Newer Kafka versions added an optional feature letting nearby followers serve reads for latency reasons but writes still always go through the leader.

#### 2. Does A Follower Store The Exact Same Data As The Leader

Yes once it is caught up. A follower's log is a byte-for-byte copy of the leader's log for that partition and it is only delayed by however long the fetch loop takes.

#### 3. What If Every Follower Falls Behind At Once

Then no replica besides the leader is eligible for promotion. Broker failure is coming up soon and covers what Kafka does in that exact situation.

#### 4. Does Increasing Replication Factor Mean More Fetch Traffic

Yes. Each extra follower runs its own independent fetch loop against the leader so a higher replication factor means more network and disk work on that leader broker.

#### 5. Is A Follower's Copy Ever Ahead Of The Leader

No. A follower can only ever match the leader or trail behind it. The leader is always the source every record originates from first.

#### 6. Can A Follower Become A Leader For A Different Partition

Yes and this is completely normal in a real cluster. A broker commonly leads some partitions while following others at the exact same time.

#### 7. What Tool Shows Which Replicas Are Followers Right Now

The kafka-topics.sh describe command lists every replica for a partition along with which one is the current leader. Consumer group management earlier already walked through a similar command for checking group state.

That same output also shows the current ISR list side by side with the full replica list. Comparing the two instantly reveals which followers are caught up and which ones are not.

#### 8. Can A Follower Read Its Own Copied Data For Anything

Internally yes. Kafka uses a follower's local copy for its own internal checks and for the newer follower-fetching feature. A normal application still talks to the leader unless that feature is turned on.

#### 9. Does A Follower Need The Same Hardware As The Leader

In practice yes. Since a follower could be promoted to leader at any moment it should be provisioned with the same disk and network capacity as any other replica of that partition.

---

## 10. Followers Are Spread Across Different Brokers On Purpose

Kafka never places two replicas of the same partition on the same broker. Every follower for a partition sits on a physically separate machine from the leader and from every other follower.

That placement is the entire point of replication. A single broker crashing should never be able to take down more than one copy of any given partition at once.

> **Note**
> 
> Kafka's rack awareness setting takes this a step further by trying to spread replicas across separate physical racks or availability zones and not just separate brokers.

---

## 11. A Simple Way To Remember This

A follower is a student copying notes from the one person actually writing on the board. It copies quickly and stays quiet and only gets called on to teach the class if the original teacher suddenly leaves.

Stay close enough and that student is ready the moment it matters. Fall too far behind and the class simply will not call on it.

That single idea carries through every topic left in this module. Every guarantee Kafka makes about not losing data traces straight back to followers doing exactly this job well.

ISR is where that idea gets a formal name. It is the exact group of replicas Kafka trusts enough to call fully caught up at any given moment.

