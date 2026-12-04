# Rebalancing

*Kafka A to Z › Consumer Groups*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-8-consumer-groups/kafka-a-to-z-rebalancing

A rebalance is the event where a consumer group stops and recomputes who owns which partition. What is a rebalance in plain terms. Membership changed. Kafka pauses the group briefly and hands out partitions fresh.

Seven different topics already mentioned this word without stopping to explain it fully. Every one of them pointed here. This topic finally pays that off.

Partition assignment already covered how the actual assignment gets computed once a rebalance starts. Here we cover everything around that computation. What triggers it. What happens to a running application during it. What it actually costs.

---

## 1. What Triggers A Rebalance

Four distinct events can start one. Knowing all four helps spot which situation an application is actually dealing with.

![A consumer joining the group a consumer leaving cleanly a consumer being declared dead or a subscribed topic's partitions changing each independently triggering a rebalance](../images/kafka-a-to-z-rebalancing/1789232349264-48339472.png)

*Any one of these four is enough on its own. A rebalance does not need several things to go wrong at once.*

A new consumer joining with a shared group.id is the most routine trigger. It happens every time a deployment adds an instance.

A consumer leaving cleanly through close() triggers one too. Consumer shutdown already walked through this exact scenario in detail.

A consumer missing too many heartbeats gets declared dead by the coordinator. Consumer timeout already covered session.timeout.ms as the setting behind this exact trigger.

Less commonly a subscribed topic gaining new partitions also forces a rebalance. The group now has new partitions nobody owns yet.

---

## 2. The Stop The World Pattern

The classic rebalance protocol earns its nickname honestly. Every member in the group pauses. Not just the one that changed.

![A rebalance starting with every consumer stopping reading and revoking all partitions then JoinGroup and SyncGroup running to compute a new assignment then every consumer resuming with its new assignment](../images/kafka-a-to-z-rebalancing/1789232349923-492659176.png)

*Notice every single member revokes everything it owns. Even members whose actual assignment barely changes once the dust settles.*

First every consumer stops reading and gives up every partition it currently owns. Even the ones it will likely get back moments later.

Then the JoinGroup and SyncGroup exchange Partition assignment already described runs and computes a brand new assignment from scratch.

Finally every consumer picks up its new assignment and resumes reading. That assignment might match what it had before or look completely different.

---

## 3. Hooking Into A Rebalance With Callbacks

An application is not left blind during this process. Two callbacks fire at the right moments for code to react.

![onPartitionsRevoked firing to commit offsets for partitions about to be lost and onPartitionsAssigned firing to prepare state for newly owned partitions](../images/kafka-a-to-z-rebalancing/1789232350130-93997528.png)

*These two callbacks are the standard hook point for anything an application needs to do exactly at the moment ownership changes.*

onPartitionsRevoked fires right before a consumer gives up a set of partitions. Committing offsets here (using the manual commit pattern already covered back in Module 7) prevents reprocessing more than necessary once those partitions land elsewhere.

onPartitionsAssigned fires once a consumer receives its new set of partitions. Any per partition state a consumer keeps locally (an in memory cache keyed by partition for example) gets initialized here.

> **Skipping the revocation commit is a common source of duplicate processing**
> 
> Auto commit's timer might not fire again before a partition changes hands. Skip an explicit commit inside onPartitionsRevoked and whatever consumer picks up that partition next starts from an older offset than it needs to. It ends up reprocessing records the original owner had already handled.

---

## 4. The Real Cost Of A Rebalance

Consumer architecture and several other topics already called this cost out. Here is exactly where that cost comes from mechanically.

![A stop the world rebalance pausing every member not only the one that actually changed with total pause time growing as group size grows](../images/kafka-a-to-z-rebalancing/1789232350450-404122234.png)

*A ten member group pays this same full pause for a change involving just one member. Group size amplifies the cost directly.*

Every member stopping means every partition in the group goes unread for the length of the pause. Not only the partitions actually changing hands.

A larger group feels this more sharply. More members means more JoinGroup requests for the coordinator to collect and more state for the leader to compute before anyone can resume.

---

## 5. What Actually Decides How Long One Takes

Three separate factors combine to set the real duration. None of them are fixed constants a team just has to accept.

![Rebalance duration shaped by group size the assignor's own computation time and session.timeout.ms together with join timing](../images/kafka-a-to-z-rebalancing/1789232350636-405810964.png)

*Each factor is worth checking independently when a rebalance runs longer than expected instead of assuming the cause without looking.*

Group size sets a rough floor. More members always means more coordination overhead regardless of anything else.

The assignor itself matters too. Partition assignment already showed Sticky costs a bit more to compute than Range or RoundRobin but pays that back by disturbing fewer existing assignments.

session.timeout.ms and how quickly members actually send their JoinGroup requests also shape total duration. The coordinator waits for stragglers before finalizing group membership.

---

## 6. Watching Rebalances In Practice

Most client libraries log something the moment a rebalance starts and finishes. Turning on that logging is the cheapest way to actually see how often a group rebalances.

A team surprised by how often their group rebalances is often surprised because nobody was watching. Once the logs are on the real pattern usually shows up fast.

A simple weekly count of rebalance events is enough to catch a slow creeping problem long before it becomes an obvious one.

> 💡 **Why does watching this matter if rebalances are supposedly rare**
> 
> A team assuming rebalances are rare rarely checks. Turn on the logs and a surprising number of teams find rebalances happening far more often than expected. The cause is usually something ordinary like a slightly too aggressive session.timeout.ms or a deployment tool restarting instances too quickly. You can't fix what you never noticed.

---

## 7. Rebalances And Latency Sensitive Applications

A brief pause barely registers for most workloads. Some applications feel it directly though.

A consumer feeding a real time dashboard or a system with a tight service level agreement should treat rebalance frequency as a first class metric worth watching. Not an afterthought buried under other monitoring.

For these workloads the tools this module already covered stop being nice to have and start being genuinely necessary. group.instance.id for static membership. Sticky for minimal disruption.

---

## 8. Common Rebalancing Mistakes

- Forgetting to commit offsets inside onPartitionsRevoked and discovering duplicate processing only after a real rebalance happens
- Assuming only the member that joined or left actually pauses during a rebalance
- Deploying many instances at once during a rolling update and triggering several back to back rebalances instead of one
- Never checking group size or assignor choice when a rebalance takes longer than expected

Every mistake here traces back to underestimating how disruptive this stop the world pattern really is.

Reviewing this list before a real production rebalance incident saves a lot of confused debugging later.

---

## 9. Testing Rebalance Behavior Before Production

A staging environment is the right place to see a rebalance happen on purpose rather than discovering its behavior live for the first time.

Killing an instance manually in staging and watching the logs shows exactly how long a rebalance takes and whether the callbacks fire the way the code expects.

This same test doubles as a quick sanity check whenever session.timeout.ms or the assignor gets changed later on.

Doing this once during development beats debugging the same behavior for the first time during an actual incident.

A simple staging test like this costs an afternoon. Skipping it can cost a lot more the day something actually breaks.

---

## 10. Rebalances In A Multi Consumer Group Application

One consumer vs multiple consumers already covered why many teams run several instances. Every one of those instances shares the exact same rebalance exposure.

Adding a fourth instance to a three instance group triggers one rebalance covering all four members. The three already running instances feel the pause too. Not just the new one joining.

This is worth remembering before assuming scaling up is a purely additive operation with zero cost to the instances already running.

Consumer scaling already suggested bunching scale up events together where possible. Fewer separate rebalances means less total pause for everyone in the group.

---

## 11. A Worked Example Reducing Rolling Deployment Pain

The order fulfillment group from earlier in this module was triggering six separate rebalances during every rolling deployment. One for each instance restarting in sequence.

The team traces this back to their deployment tool. It restarts instances one at a time with a short gap between each. That gap gives the group just enough time to stabilize before the next restart kicks off another rebalance.

Switching the deployment to restart all instances within a tight window collapses those six separate rebalances into roughly one. The coordinator now sees all the membership churn together rather than spread out.

Pairing this with the group.instance.id static membership already covered back in Consumer configuration removes most of these rebalances entirely. Each restarting instance now reconnects as the same member instead of triggering a fresh one.

---

## 12. Quick Answers To The First Questions

#### 1. Does a rebalance ever fail to complete

Rarely. A badly behaved consumer that never sends its JoinGroup request can stall the whole group though until session.timeout.ms forces it out.

#### 2. Can an application detect that a rebalance is currently in progress

Yes mainly through the revocation and assignment callbacks firing. A consumer's own poll() calls simply pause during this window without any other special signal needed.

#### 3. Does a rebalance ever happen with only one consumer in the group

Yes at minimum once when that single consumer first joins. A lone consumer still runs through the same JoinGroup and SyncGroup exchange even with no one else to coordinate with.

#### 4. Is there any way to prevent rebalances entirely

Not entirely since membership genuinely does change sometimes. Static membership reduces unnecessary ones significantly though. The dedicated Static membership topic later in this module covers this in full.

#### 5. Does the order of onPartitionsRevoked and onPartitionsAssigned ever change

No. Revocation always fires before the new assignment arrives. That gives an application a clean window to save state before losing ownership of anything.

#### 6. Do all consumer group members see the same rebalance at the same moment

Yes. The coordinator drives one shared protocol for the whole group. No member resumes reading until every member has received its part of the new assignment.

#### 7. Does a rebalance affect committed offsets that are not currently being changed

No. Offsets already committed for a partition stay exactly as they were. Only the assignment of which consumer reads that partition next actually changes.

#### 8. Is Cooperative rebalancing a completely different mechanism from what this topic covered

It builds on the same underlying group membership ideas but changes the stop the world pattern itself. The next topic covers exactly how.

#### 9. Does a rebalance ever get triggered by a broker restart

Only indirectly. A broker restart can briefly interrupt heartbeats reaching the coordinator. If that interruption lasts past session.timeout.ms it does trigger one.

#### 10. Can two rebalances overlap or run at the same time

No. One rebalance always finishes before the next one can start. Any new trigger that arrives mid rebalance just gets picked up once the current one completes.

#### 11. Does application code need to call anything special to stay in a rebalance

No. The client library handles the whole exchange automatically behind poll(). The application only needs to implement the two callbacks if it cares about the exact moment ownership changes.

---

**Key Takeaways**

- A rebalance recomputes partition ownership whenever a consumer joins leaves dies or a subscribed topic's partitions change.
- The classic protocol stops every member in the group. Not only the one that actually changed.
- onPartitionsRevoked and onPartitionsAssigned give an application a clean hook to save and restore state around the pause.
- Skipping a commit inside onPartitionsRevoked is a common cause of unnecessary duplicate processing after a rebalance.
- Total pause time grows with group size assignor computation cost and how quickly members send their JoinGroup requests.
- Bunching restarts together during a rolling deployment collapses many small rebalances into far fewer larger ones.
- Static membership through group.instance.id avoids a large share of rebalances that would otherwise happen during routine restarts.
- The next topic covers a newer protocol built specifically to avoid the full stop the world pause this one describes.

