# Static membership

*Kafka A to Z › Consumer Groups*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-8-consumer-groups/kafka-a-to-z-static-membership

Static membership is a way for a consumer to keep the same identity across a restart instead of looking brand new every time. What is static membership in plain terms. A returning consumer gets recognized rather than treated as a stranger.

Consumer configuration and Consumer timeout both already covered group.instance.id from a practical angle. This topic will not repeat that. It goes straight to how the coordinator actually treats a static member differently underneath.

Rebalancing and Cooperative rebalancing both already explained what a rebalance costs and how it runs. Static membership is really about skipping that cost entirely for a specific kind of interruption.

Reading those two topics first makes this one click faster since every comparison here leans on that shared background.

---

## 1. Dynamic Versus Static At The Identity Level

Every consumer needs some identity inside the group. The real difference between dynamic and static membership comes down to how that identity behaves across a restart.

![A dynamic member getting a brand new member ID on every restart which triggers a rebalance compared to a static member keeping the same identity across restarts which makes the coordinator wait instead](../images/kafka-a-to-z-static-membership/1789233531511-334508258.png)

*Same physical machine restarting either way. The coordinator's reaction depends entirely on which identity model that consumer is using.*

A dynamic member gets a fresh internal member ID from the coordinator every time it joins. Restart it and the coordinator sees a stranger rather than the same consumer coming back.

A static member carries its group.instance.id across the restart. The coordinator recognizes that value and treats the return as the same member picking up where it left off.

---

## 2. What The Coordinator Actually Stores

The coordinator is not doing anything mysterious here. It keeps a simple table. Static membership just changes one thing about how that table gets used.

![The coordinator's membership table mapping a group.instance.id to a member ID and its current assignment where a rejoining static member matches its existing row instead of a new one being created](../images/kafka-a-to-z-static-membership/1789233531913-871128112.png)

*This table is the same one already backing ordinary dynamic membership. A static ID just gives the coordinator a stable key to look a returning member up by.*

Every member (static or not) has a row in this table holding its current partition assignment. For a dynamic member that row gets discarded the moment the member disconnects.

For a static member the row stays. A rejoining instance presenting the same group.instance.id gets matched straight back to its old row and its old assignment. No new computation needed.

---

## 3. The Real Wait Window

Static membership does not mean a consumer can vanish forever without consequence. There is a specific window where the coordinator actually waits before giving up.

![A static member disconnecting. If it reconnects within session.timeout.ms it silently resumes with the same assignment and no rebalance. If it does not reconnect in time the coordinator gives up and triggers a rebalance exactly like it would for a dynamic member](../images/kafka-a-to-z-static-membership/1789233532063-458908677.png)

*Consumer timeout already covered session.timeout.ms in depth. This is the exact setting governing that same wait window here.*

Inside that window a static member's absence looks like a brief pause rather than a departure. Nothing gets reassigned and nothing gets logged as unusual.

From the rest of the group's perspective the disconnected member's partitions simply sit quiet for a moment before reading resumes right where it left off.

Past that window the coordinator treats a static member exactly like it would treat a dynamic one that stopped responding. The static identity buys time. It does not buy an unlimited pass.

Thinking of it as a grace period rather than a guarantee keeps expectations realistic when sizing session.timeout.ms for a real deployment.

---

## 4. What Happens With A Duplicate Static ID

Static identity only works if it stays unique. Kafka actively defends against the case where it does not.

![Two instances starting up with the same group.instance.id where the coordinator fences the older one and forces it to shut down with a fatal error](../images/kafka-a-to-z-static-membership/1789233532259-377477740.png)

*This fencing behavior exists specifically to stop two physical processes from both believing they are the same logical static member at once.*

If a new instance shows up claiming a group.instance.id already in use the coordinator assumes the older holder is being replaced deliberately.

The older instance gets fenced out with a fatal error rather than being allowed to keep running silently alongside its replacement. Letting both run would risk two processes reading the same partitions at once.

This fencing behavior is a safety net rather than a normal expected event. Seeing it fire regularly is a strong sign something in a deployment process needs a closer look.

> **This is exactly why group.instance.id needs the same naming discipline as group.id**
> 
> Group ID already covered naming collisions for group.id itself. A duplicate group.instance.id causes a very different but equally real problem: a genuinely running instance getting shut down by mistake because a new one accidentally reused its identity.

---

## 5. When This Genuinely Pays Off

Static membership is not free complexity added for its own sake. It solves a specific real cost. That cost only shows up under specific conditions.

![Frequent short restarts and rolling deployments benefiting directly from static membership compared to consumers that rarely restart seeing little practical benefit](../images/kafka-a-to-z-static-membership/1789233532409-861327027.png)

*The value here scales with how often a consumer actually restarts. It has nothing to do with the workload's data volume or complexity.*

A consumer restarting often during rolling deployments benefits the most since each restart would otherwise cost a full rebalance. Rebalancing already used exactly this scenario as its worked example.

The busier the deployment schedule the bigger this benefit compounds over a month of routine releases.

A consumer that starts once and runs for months barely touches this benefit at all. It was never going to trigger many rebalances from restarts in the first place.

---

## 6. Choosing A group.instance.id Value

A static identity only works if it stays the same across every restart of a given physical instance. That puts real weight on how it gets generated.

A hostname or a pod name from an orchestration platform makes a natural choice. Those values already stay stable across a routine restart on most deployment platforms.

A randomly generated value chosen fresh at startup defeats the entire purpose. It changes every restart just like a dynamic member ID would. Nothing is left to actually match against.

---

## 7. Watching Static Membership Actually Working

Rebalancing already recommended turning on rebalance logs. Those same logs are the fastest way to confirm static membership is doing its job here too.

A restart that produces no rebalance log entry at all is static membership working exactly as intended. A restart that still triggers one is worth investigating against the timing and identity issues this topic already covered.

> 💡 **Why does silence in the logs count as success here**
> 
> Most features prove themselves by producing visible output. Static membership proves itself by producing nothing at all where a rebalance would normally show up. That absence is the actual signal worth watching for. It makes this an easy thing to overlook if nobody is specifically checking for it.

---

## 8. Common Static Membership Mistakes

- Setting group.instance.id but leaving session.timeout.ms too short for a real restart to actually finish inside the wait window
- Reusing the same group.instance.id across genuinely different physical instances and triggering unexpected fencing
- Assuming static membership removes rebalances entirely rather than only skipping them for restarts inside the timeout window
- Applying static membership to a consumer that almost never restarts and gaining nothing for the added configuration

Every mistake here comes from treating group.instance.id as a simple switch rather than something with a real timing window and a real uniqueness requirement behind it.

Checking this list before rolling static membership out to a fleet catches most of these before a confusing fencing error shows up in production.

A short review pass with a teammate before the rollout is usually enough to catch anything on this list a single person might miss.

---

## 9. Static Membership And Manual Partition Assignment

Consumer group concept already covered assign() as an alternative to subscribe() that bypasses group membership entirely.

Static membership only applies to a consumer using subscribe() and joining a real group. A consumer using assign() never joins a group at all. There is no identity for the coordinator to track in the first place.

This is worth checking early if static membership seems to have no effect at all. The likely cause is the consumer never actually being a group member to begin with.

A quick check of which method the consumer actually calls settles this question fast and avoids chasing a configuration that was never going to apply.

---

## 10. What A Static Member Looks Like From Outside The Group

Standard cluster tooling that lists a group's members shows the group.instance.id alongside each entry for anyone with a static identity configured.

This makes a static member easy to spot in an operator's toolkit compared to a dynamic member showing only a generated member ID with no obvious link back to the physical instance behind it.

During an incident this small readability win saves real time. Nobody has to cross reference a generated ID against a deployment log just to know which machine is which.

A team naming their group.instance.id values sensibly using the same hostname convention already recommended above gets this readability for free during any real investigation.

---

## 11. A Worked Example Sizing The Wait Window Correctly

The order fulfillment group already using static membership from earlier in this module starts seeing occasional rebalances during deployments that should have been avoided entirely.

Checking the numbers shows session.timeout.ms set fairly low from an earlier tuning pass focused purely on fast failure detection. That value sits well under how long a real restart actually takes on that platform.

Raising session.timeout.ms to comfortably exceed the platform's real restart time lets every routine restart finish inside the wait window from then on.

The team documents this specific interaction clearly. A future engineer tuning session.timeout.ms down again for faster failure detection would otherwise unknowingly break the exact benefit static membership was set up to provide.

---

## 12. Quick Answers To The First Questions

#### 1. Does static membership require a specific broker version

Yes. It needs a broker version recent enough to support the feature. Worth confirming the same way Cooperative rebalancing already flagged checking broker support before adopting it.

#### 2. Can static membership be combined with cooperative rebalancing

Yes and the two combine well. Static membership avoids triggering a rebalance during a brief restart. Cooperative rebalancing shrinks the pause whenever one does still happen.

#### 3. Does a static member still send heartbeats

Yes. It is exactly the same heartbeat mechanism Consumer timeout already described. Static membership changes what happens when heartbeats stop rather than whether they get sent at all.

#### 4. Is group.instance.id sent with every request or only at startup

It is set once at consumer construction and included consistently from then on. That lets the coordinator recognize the same identity across the entire life of that instance.

#### 5. Does static membership affect committed offsets in any way

No. Offset storage and commit behavior stay exactly the same. Static membership only changes how the coordinator treats a temporary disconnection.

#### 6. Can a group mix static and dynamic members together

Yes. Some members can use group.instance.id while others do not. Each is treated according to its own identity model independently.

#### 7. Does fencing an older instance also close its network connections immediately

The fatal error forces that instance to shut down through its own error handling. That shutdown response should already include closing its connections normally.

#### 8. Should every consumer in a production fleet use static membership by default

Not automatically though it is a reasonable default for anything deployed through routine rolling restarts. A consumer that almost never restarts gains little from the extra configuration.

#### 9. Does static membership work the same way for every client library

The core concept is consistent across languages though exact configuration names may differ. Check the specific client's documentation for the equivalent setting.

#### 10. Can group.instance.id change while a consumer is running

No. It gets set once during construction and stays fixed for the life of that instance. Changing it means restarting with a new configuration entirely.

#### 11. Does the coordinator ever clean up a static member's row if it never comes back

Yes eventually through the same session.timeout.ms expiry already covered. A permanently gone static member is treated the same as any other member that stops responding for good.

---

**Key Takeaways**

- A static member keeps its identity across a restart while a dynamic member gets treated as brand new every time.
- The coordinator matches a returning static member back to its existing row in its own membership table.
- A static member still has to reconnect within session.timeout.ms or the coordinator eventually triggers a rebalance anyway.
- Two instances claiming the same group.instance.id causes the coordinator to fence out the older one with a fatal error.
- The real payoff scales with restart frequency. It matters most for rolling deployments and autoscaling rather than long lived stable consumers.
- session.timeout.ms needs to comfortably exceed real restart time or static membership never actually gets a chance to help.
- Static membership and cooperative rebalancing solve different problems and combine cleanly together.
- Offset handling and heartbeats work exactly the same way with or without a static identity in place.

