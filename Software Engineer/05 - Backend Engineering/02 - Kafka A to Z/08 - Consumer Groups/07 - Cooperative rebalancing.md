# Cooperative rebalancing

*Kafka A to Z › Consumer Groups*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-8-consumer-groups/kafka-a-to-z-cooperative-rebalancing

Cooperative rebalancing is a newer protocol that avoids making every consumer stop at once. What is cooperative rebalancing in plain terms. Only the partitions that actually need to move get revoked. Everyone else just keeps reading.

Rebalancing already walked through the classic stop the world protocol step by step. This topic builds directly on that. It only covers what actually changes under the newer approach.

Nothing here contradicts anything Rebalancing already said about triggers or callbacks. Those stay exactly the same. What changes is the middle part: how partitions actually move between members.

Keep that earlier topic fresh in mind while reading this one. Everything here is a variation on it rather than a fresh start.

---

## 1. Eager Versus Cooperative Side By Side

Seeing both approaches next to each other makes the real difference obvious fast.

![The eager stop the world approach where every member revokes everything first compared to the cooperative approach where members keep their unaffected partitions and only the changed ones actually move](../images/kafka-a-to-z-cooperative-rebalancing/1789232986506-365844652.png)

*Same end result. Very different path to get there. Cooperative simply skips the unnecessary churn.*

Eager treats every rebalance as a clean slate. Every member gives up every partition even when its own final assignment barely changes at all.

That waste is exactly what motivated the cooperative design in the first place. A protocol that pauses everyone for a change affecting almost no one clearly had room to improve.

Cooperative asks a sharper question first: which partitions actually need new owners. Only those get touched. Everything else stays put.

It's a small shift in thinking with a real payoff. Less unnecessary work every single time membership changes.

---

## 2. The Two Round Protocol

Cooperative rebalancing spreads the work across two rounds instead of one big stop.

![Round one computing the assignment and letting members identify exactly which partitions they must give up then only those specific partitions getting revoked then round two reassigning just the revoked partitions](../images/kafka-a-to-z-cooperative-rebalancing/1789232986894-313179459.png)

*Members figure out their own losses in round one. Only those losses get revoked. Round two hands them to their new owners.*

In round one the coordinator computes a full new assignment the same way it always has. Each member compares that new assignment against what it currently owns.

A member only revokes the specific partitions missing from its new assignment. Partitions it keeps under both the old and new assignment never stop being read at all.

Round two then hands the freshly revoked partitions to whoever needs them. A short second exchange. Nowhere near the full pause eager rebalancing requires.

> **A member can still be reading most of its partitions during round one**
> 
> This is the entire point. Under eager rebalancing a consumer owning ten partitions and losing only one still stops reading all ten. Under cooperative rebalancing it keeps reading the other nine the whole time.

---

## 3. CooperativeStickyAssignor

Partition assignment already covered Sticky as an assignor focused on minimal disruption. Cooperative rebalancing pairs naturally with that same idea. Kafka ships a single assignor combining both.

![CooperativeStickyAssignor combining Sticky's minimal disruption assignment logic with the cooperative protocol's incremental revocation](../images/kafka-a-to-z-cooperative-rebalancing/1789232987036-453304347.png)

*Two separate ideas working together here. Sticky decides which partitions actually need to move. Cooperative decides how gently to move them.*

Sticky already minimizes how many partitions change hands in the first place. Layering the cooperative protocol on top means even the partitions that do move cause the smallest possible disruption while moving.

This combination is why CooperativeStickyAssignor has become the practical default recommendation for most new consumer groups rather than the older Range or RoundRobin assignors.

Most teams starting a project fresh today would be better off just picking this assignor up front rather than starting with an older one and migrating later.

---

## 4. Migrating From Eager To Cooperative

Switching an existing group over cannot happen all at once. Every member needs to agree on the same protocol during any single rebalance.

![All members starting on the eager protocol then rolling CooperativeStickyAssignor out to every member one at a time then one final eager rebalance happening during the rollout itself then every future rebalance running cooperative](../images/kafka-a-to-z-cooperative-rebalancing/1789232987173-354978501.png)

*The rollout itself still needs one last old style rebalance to finish. After that every member is speaking the same new protocol.*

A team rolls the new assignor out to instances gradually the same way any configuration change reaches a fleet over time.

The very last eager rebalance happens once every member has picked up the new assignor. The group briefly contains a mix of old and new configuration during the rollout window.

From that point forward every rebalance in the group runs cooperative. No further migration step is ever needed again.

---

## 5. When The Difference Actually Shows Up

Cooperative rebalancing is not free. It adds real protocol complexity for a benefit that matters more in some situations than others.

![A large group with frequent scaling saving the most real pause time from cooperative rebalancing compared to a small stable group where the difference is barely noticeable](../images/kafka-a-to-z-cooperative-rebalancing/1789232987312-255784683.png)

*Bigger groups and busier scaling patterns feel the improvement most directly.*

A large group scaling up and down often (exactly the pattern Consumer scaling already described for autoscaling workloads) benefits the most since every avoided pause adds up across many members and many events.

A small stable group that rarely changes membership sees little practical difference either way. Eager rebalancing was already cheap for a group that size.

---

## 6. Why The Protocol Took Two Rounds To Design

A single round sounds simpler. It genuinely cannot work here though.

A member cannot safely keep reading a partition while also not knowing yet whether the coordinator is about to hand that same partition to someone else. The two round split exists specifically to remove that uncertainty before anything actually moves.

> 💡 **Could Kafka have skipped the safety check and just moved partitions directly**
> 
> Skipping the check risks two consumers briefly believing they both own the same partition. That would break the exclusive ownership guarantee this whole course keeps coming back to. The two round design trades a small amount of extra protocol overhead for keeping that guarantee airtight even during a rebalance.

---

## 7. Reading The Assignor Name Correctly

The name CooperativeStickyAssignor tells you exactly what it does if you read it in order.

Cooperative describes the rebalance protocol itself. Sticky describes the actual assignment algorithm running inside that protocol. Two separate ideas packed into one combined name.

Kafka also ships a plain StickyAssignor without the cooperative prefix. That one still minimizes disruption in its assignment logic but still runs under the older eager protocol underneath.

---

## 8. Common Cooperative Rebalancing Mistakes

- Assuming cooperative rebalancing eliminates pauses entirely rather than just shrinking them for unaffected partitions
- Rolling the new assignor out to only some instances and expecting cooperative behavior before the rollout actually completes
- Choosing CooperativeStickyAssignor for a tiny stable group with no real scaling or churn to actually benefit from
- Forgetting that one final eager rebalance during migration is expected rather than a sign something went wrong

Every mistake here comes from underestimating how the migration window actually works or overestimating what the protocol change alone can fix.

Checking this list before rolling out a new assignor saves a confusing debugging session mid migration.

A quick mention of these points in a migration plan or runbook keeps the whole team calm the moment that one final eager rebalance shows up in the logs.

---

## 9. Checking Which Protocol A Group Is Actually Using

It helps to confirm a migration actually worked rather than assuming it did once the deployment finishes.

Standard cluster tooling can show a group's current assignment protocol directly. Checking this after a rollout confirms every member really is on the new protocol and not still stuck on the old one.

This same check is worth running before a migration too. A team might discover a group they assumed was already cooperative is actually still running eager under an old configuration.

A quick script run once a quarter across every group in a cluster keeps this kind of drift from going unnoticed for months.

---

## 10. How This Fits Alongside Everything Else In This Module

This topic closes out the rebalancing side of consumer groups. A quick look back ties the pieces together.

Partition assignment covered how an assignment gets computed. Rebalancing covered the classic protocol driving that computation. This topic covered the newer protocol that makes the whole process gentler.

Static membership covers a completely different way to avoid triggering rebalances at all rather than making them cheaper once triggered. That is the next topic in this module.

---

## 11. A Worked Example Adopting Cooperative Rebalancing

The order fulfillment group from earlier in this module already scales frequently thanks to its autoscaler. The team decides to move from RoundRobin to CooperativeStickyAssignor.

The team updates one instance at a time across a routine deployment. They watch the rebalance logs Rebalancing already recommended turning on to confirm each restart behaves as expected.

One final eager rebalance runs once the last instance picks up the new assignor exactly as this topic predicted. After that every autoscaling event triggers a noticeably shorter pause.

The team measures the improvement directly by comparing average rebalance duration before and after the switch. That confirms the change actually helped rather than just assuming it did.

---

## 12. Quick Answers To The First Questions

#### 1. Does cooperative rebalancing change how onPartitionsRevoked and onPartitionsAssigned fire

They still fire. Just for a smaller set of partitions per round. A consumer keeping most of its partitions sees these callbacks fire only for the small subset actually changing.

#### 2. Can a group mix CooperativeStickyAssignor with Range or RoundRobin

Not meaningfully across members that need to coordinate together. Every member should converge on the same assignor for the group to behave predictably.

#### 3. Does cooperative rebalancing affect committed offsets differently than eager rebalancing

No. Offset handling stays exactly the same either way. Only how partitions physically move between members changes.

#### 4. Is there a downside to just always using CooperativeStickyAssignor by default

Very little for most workloads. It costs a small bit of extra protocol complexity that rarely matters in practice given the disruption it avoids.

#### 5. Does static membership through group.instance.id still matter once cooperative rebalancing is in use

Yes. The two solve overlapping but different problems. Static membership avoids triggering a rebalance at all during a brief restart. Cooperative rebalancing shrinks the pause once one does happen.

#### 6. How long does the migration window from eager to cooperative typically take

As long as a normal rolling deployment takes for that specific fleet. There is no fixed timeline beyond getting every instance updated.

#### 7. Does cooperative rebalancing require a specific broker version

It requires a broker version recent enough to support the protocol. Worth confirming before planning a migration on an older cluster.

#### 8. Can this topic's ideas apply to a group already using a custom assignor

A custom assignor would need to explicitly implement the cooperative protocol itself to get this same benefit rather than inheriting it automatically.

#### 9. Does checking the current protocol require stopping the group

No. Standard tooling can read a group's metadata without touching its running consumers at all.

#### 10. Is it safe to run this check regularly as part of normal monitoring

Yes. It reads existing metadata rather than triggering anything and adds no real load to the cluster.

#### 11. Should a brand new consumer group just start on CooperativeStickyAssignor directly

Yes. Since there is no existing group to migrate a new one can simply start with the modern assignor from day one and skip the whole migration story this topic covered.

---

**Key Takeaways**

- Cooperative rebalancing only revokes the specific partitions that actually need new owners rather than stopping every member at once.
- The protocol runs in two rounds. First it identifies and revokes only the necessary partitions. Then it reassigns them.
- CooperativeStickyAssignor combines Sticky's minimal disruption assignment logic with the cooperative protocol's incremental revocation.
- Migrating from eager to cooperative requires rolling the new assignor out to every member before it takes full effect.
- One final eager rebalance always happens during migration. This is expected rather than a sign of a problem.
- Large frequently scaling groups benefit the most. Small stable groups see little practical difference.
- Offset handling and the two rebalance callbacks work exactly the same way under both protocols.
- Static membership and cooperative rebalancing solve different but complementary problems and work well together.

