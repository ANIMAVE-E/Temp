# Message replay

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-message-replay

Offset reset covered the CLI tool for manually moving a consumer group's committed position and the real consequences of getting that wrong. This final topic in the module covers the other half of the same story. How a consumer application itself deliberately replays messages through code rather than through an external command.

Replay is really the single most powerful capability this entire module has been building toward. Everything covered about partitions offsets and ordering exists partly to make replay a safe reliable operation rather than a risky improvisation.

Closing out this module on replay is deliberate. It ties every earlier idea together into one genuinely practical capability worth actually using rather than leaving each topic feeling like an isolated fact learned for its own sake.

---

## 1. What Message Replay Means Here

Message replay is deliberately reading messages a consumer has already seen before either to reprocess them fresh or to let an entirely new consumer build up state it never had a chance to see the first time around.

In plain terms this is the constructive controlled cousin of the offset reset topic. That topic was mostly about the accidental or emergency case. This one is about doing the exact same underlying thing on purpose as a genuine feature.

Every technique below shares the same underlying goal. Move a consumer's read position deliberately and safely to somewhere other than wherever it happened to be next in line.

---

## 2. The Seek APIs A Consumer Calls Directly

A consumer client exposes a small set of methods letting application code move its own read position directly rather than only ever advancing forward through normal polling.

![seek to a specific offset seekToBeginning seekToEnd and offsetsForTimes by timestamp all shown as the consumer position APIs](../images/kafka-a-to-z-message-replay/1789112811178-137389067.png)

*Every one of these methods changes where the next poll call actually reads from without needing any external tool or CLI command at all.*

seek moves a consumer's position to one specific offset on one specific partition which suits a narrow targeted replay such as reprocessing exactly one known problematic message once its exact offset has already been identified.

seekToBeginning and seekToEnd move a consumer's position to the earliest or latest available offset on a set of partitions which mirrors the earliest and latest reset policies from the previous topic but triggered deliberately by application code rather than as an automatic fallback.

offsetsForTimes looks up the offset corresponding most closely to a specific timestamp which lets application code replay from an exact point in time programmatically the same way the CLI's to datetime option does manually from the command line.

All four of these calls only change a consumer's in memory position. None of them actually commit anything to Kafka on their own which means a consumer performing a replay controls precisely when if ever that replayed position becomes the group's new committed offset.

---

## 3. Replaying Through A Brand New Consumer Group

The single safest and most common way to replay a topic's history is spinning up an entirely new consumer group id rather than touching an existing production group's committed position at all.

![The production consumer group left completely untouched keeping its existing position while a brand new replay group reads the same topic starting from earliest](../images/kafka-a-to-z-message-replay/1789112811563-159842269.png)

*A new group id reading the same topic never interferes with an existing group's progress since consumer groups already track their positions completely independently.*

Because the consumer group topic already established that every group tracks its own committed offset independently a brand new group id can freely seek to the beginning and replay an entire topic's history without ever touching or even being aware of what any other group's position currently is.

This approach is dramatically safer than resetting an existing production group's offset since a mistake in the new replay group's logic simply affects that one throwaway group rather than disturbing a real system that depends on the original group continuing to move forward normally.

Even a genuinely buggy replay consumer crashing repeatedly or writing incorrect output only ever affects its own throwaway data destination. Production traffic keeps flowing through the original group completely undisturbed the entire time.

Once a replay finishes serving its purpose the temporary group can simply be deleted through the same group deletion tooling the consumer group topic already covered leaving no lasting trace behind on the cluster.

Naming the temporary group clearly at creation time (something like replay-incident-2451 rather than a generic placeholder) makes it immediately obvious to anyone browsing the cluster's consumer groups later exactly what it was for and whether it is safe to delete.

A short lived group that lingers unnamed and unexplained is exactly the kind of thing a future cluster audit flags as a mystery worth investigating which a clear naming habit avoids entirely at essentially no cost.

---

## 4. Shadow Consumers For Safely Testing New Logic

A particularly valuable application of a brand new replay group is validating a new version of processing logic against real historical data before ever trusting it with production traffic.

![The same topic read by a production consumer running old logic and a shadow consumer running new logic being tested with their outputs compared against each other](../images/kafka-a-to-z-message-replay/1789112811660-378628423.png)

*A shadow consumer reads exactly the same real data as production while writing its output somewhere separate purely for comparison rather than for real use.*

A shadow consumer runs new candidate processing logic against a full replay of real historical data writing its results to a separate throwaway location rather than the actual production destination which lets a team compare the new logic's output against what production actually produced for the exact same messages.

This gives genuine confidence in a logic change using real production data rather than only synthetic test cases before ever letting the new logic anywhere near a real production consumer group or a real downstream system.

Teams shipping a meaningful rewrite of core processing logic lean on this pattern precisely because synthetic test data almost never captures the full messy variety real production traffic actually contains over time.

Once the shadow consumer's output matches expectations closely enough the new logic can be promoted to the actual production consumer with far more confidence than a change validated only through unit tests and synthetic sample data.

Keeping a shadow consumer running for a genuine stretch of live traffic rather than only a one time historical replay also catches an edge case that might only show up in real time production data patterns not present anywhere in the historical window that was replayed.

This combined approach (a historical replay first followed by a live shadow period) gives a team both fast retrospective confidence and ongoing real time validation before finally cutting over to the new logic for real.

---

## 5. Backfilling A Newly Added Consumer

A consumer added to an existing system long after a topic already has months of history needs a way to catch up on everything it missed before it can usefully start operating going forward.

![A new consumer joining an existing topic replaying its full history to build its own state then catching up to live traffic](../images/kafka-a-to-z-message-replay/1789112811751-674555051.png)

*A new consumer's very first job is often not processing live traffic at all but rebuilding the same state every existing consumer already has.*

Starting a brand new consumer group at earliest lets it read a topic's entire retained history sequentially building up whatever internal state or cache it needs exactly the same way it would have if it had been running from the very beginning.

This is precisely the same underlying replay capability covered throughout this topic applied to a genuinely routine and common situation rather than an emergency or a deliberate test which shows how central replay actually is to normal Kafka based system design.

For a topic holding a very large amount of history this initial backfill can take real time to complete which is worth planning for explicitly rather than assuming a new consumer will be caught up and useful immediately the moment it starts.

A consumer's health checks or readiness signal deserves explicit thought here too. A backfilling consumer might report unhealthy or not ready to receiving traffic until it has genuinely caught up to the live stream rather than being marked healthy the instant its process simply starts running.

---

## 6. Why Replay Always Depends On Idempotency

Every single pattern covered in this topic shares one unavoidable requirement. Whatever a consumer does with a replayed message needs to produce a safe correct result even if that exact message was already processed once before.

![An idempotent downstream write producing the exact same end state after being replayed twice compared to a non idempotent write producing duplicated side effects](../images/kafka-a-to-z-message-replay/1789112811808-773110513.png)

*Replay itself is always safe from Kafka's point of view. Whether replay is safe overall depends entirely on what the consumer actually does with the data it reads.*

A consumer writing its latest computed value into a database keyed by a stable identifier handles replay naturally since writing the exact same value again simply overwrites itself with an identical result producing no observable difference at all.

A consumer sending an email or charging a payment for every message it processes does not naturally handle replay at all since reprocessing the same message triggers that same real world action a second time which is exactly the offset management topic's reprocessing cost concern showing up again here in a different context.

This is precisely why offset management already recommended building idempotency into any consumer performing a real side effect. That earlier advice was not only about crash recovery. It is the exact same property that makes deliberate replay safe to actually use as a genuine tool.

A consumer that never expects to need replay might reasonably skip this extra design effort. Given how often replay turns out to be genuinely useful in practice for bug fixes backfills and testing new logic building it in from the start is almost always worth the modest upfront cost.

> **A shadow consumer sidesteps the idempotency requirement entirely**
> 
> Since a shadow consumer writes to a separate throwaway destination rather than a real production system it can safely replay data as many times as needed even if its logic is not yet idempotent at all. This is one more reason shadow testing is such a safe way to validate new logic before it ever needs to satisfy replay's usual idempotency requirement for real.

---

## 7. Replaying At Scale Without Overloading The Cluster

Replaying a very large volume of history all at once through one hungry consumer can put real strain on brokers already serving live production traffic which is worth planning around deliberately rather than discovering the hard way.

Throttling a replay consumer's read rate deliberately rather than pulling data as fast as the client library technically allows keeps it from crowding out normal production traffic sharing the same brokers during the replay window.

Running a large replay during a known quiet traffic period when the cluster naturally has more spare capacity is a simple low effort way to reduce the real risk of a replay accidentally degrading production performance for everyone else.

Parallelizing a large replay across multiple consumer instances within the same temporary group (exactly the same partition assignment mechanics the consumer group topic already covered) can also meaningfully cut down total replay time for a topic with many partitions.

---

## 8. Deciding Between A Full Replay And A Narrow One

Not every replay situation actually calls for reading an entire topic's history. Being precise about exactly how much actually needs replaying saves real time and real cluster load.

A narrow seek to one specific offset suits a single known bad message. offsetsForTimes suits a known incident window. seekToBeginning suits a genuinely new consumer that needs everything a topic has ever held.

Defaulting to the narrowest replay that actually solves the real problem rather than reaching for a full history replay out of convenience is a habit worth building since it directly reduces both replay time and the load placed on the cluster while it runs.

This same narrow first instinct also makes a replay faster to review before running it. A reviewer can quickly confirm a specific offset or timestamp target makes sense while confirming a full history replay actually needs to be that broad takes real additional thought every time.

---

## 9. Testing Replay Logic Before Ever Running It Against Production

Because a replay can touch a large volume of real data testing the replay logic itself against a small controlled sample first is worth doing before pointing it at an entire topic's history.

Running the exact same seek and consume logic against a short lived disposable test topic seeded with a handful of representative messages confirms the mechanics work correctly before the same code ever runs against real production data at scale.

This small test also catches an easy mistake to make under pressure. Accidentally targeting the wrong topic or the wrong consumer group entirely which a quick dry run against disposable test data surfaces immediately rather than after real production data has already started flowing through the wrong pipeline.

---

## 10. A Worked Example Recovering From A Processing Bug

A team discovers a bug that caused a downstream aggregation service to compute incorrect totals for the past six hours after a bad deployment went out.

After fixing and deploying the corrected logic the team creates a brand new temporary consumer group and uses offsetsForTimes to seek every partition to the exact moment the bad deployment went live six hours earlier.

The temporary consumer replays that six hour window through the now corrected logic writing results into the same aggregation store using the same stable identifiers the original correct logic would have used which means the replayed values simply overwrite the incorrect ones already sitting there.

Because the aggregation writes were already idempotent by design from the very beginning this replay resolves the entire incident cleanly with no special recovery code needed beyond the temporary consumer group and the seek call itself.

---

## 11. Common Message Replay Mistakes

- Replaying through an existing production consumer group instead of a dedicated new one meant specifically for the replay
- Assuming replay is always safe without first confirming the downstream logic actually handles reprocessing correctly
- Forgetting to clean up a temporary replay consumer group once its job is finished
- Underestimating how long replaying a large amount of retained history will actually take before planning around it

Every one of these traces back to treating replay as a casual quick fix rather than the same kind of deliberate operation offset reset already taught should be handled with real care.

A short written checklist covering exactly these four points and kept alongside whatever runbook a team already maintains for offset reset turns replay from a case by case improvisation into a repeatable well understood operation anyone on the team can execute confidently.

---

## 12. Quick Answers To The First Questions

#### 1. Does calling seek immediately commit the new position to Kafka

No. seek only changes a consumer's in memory next read position. Nothing about the committed offset stored in Kafka changes until the consumer explicitly calls commit afterward.

#### 2. Can replay read data that has already been deleted by retention

No. Replay can only ever reach back as far as retention has actually kept the data available. This is exactly why the retention topic's advice about sizing retention around realistic detection and recovery timelines matters directly for replay capability.

#### 3. Does a shadow consumer affect production consumer lag or performance

Not directly since it is an entirely separate consumer group reading independently. It does add real read load to the brokers serving both consumers which is worth accounting for if replaying an especially large volume of historical data.

#### 4. Is it possible to replay just a subset of partitions rather than an entire topic

Yes. Both the seek APIs and a manually assigned consumer can target specific partitions directly which is useful when only certain partitions actually need reprocessing rather than the entire topic.

#### 5. Does replay work the same way on a compacted topic as on a plain event topic

Mostly yes though a replay of a compacted topic only sees whatever survived compaction rather than every single historical update that was ever originally produced which the topic compaction topic already explained as compaction's fundamental tradeoff.

#### 6. Does replaying from a brand new consumer group ever affect the production group's consumer lag metric

No. Consumer lag is measured entirely per group. A separate replay group reading the same topic has its own independent lag number that has no effect whatsoever on the production group's own reported lag.

#### 7. Should every consumer be designed with eventual replay in mind from the very start

Yes as a general habit. Building idempotent processing logic from day one costs very little extra effort upfront and means replay remains a genuinely safe available option whenever a team actually needs it later rather than a risky operation nobody trusts.

---

**Key Takeaways**

- The seek family of methods lets application code move a consumer's read position directly to a specific offset the beginning the end or a specific timestamp.
- Replaying through a brand new dedicated consumer group is dramatically safer than resetting an existing production group's committed offset.
- A shadow consumer validates new processing logic against real historical data by writing to a separate throwaway destination purely for comparison.
- Backfilling a newly added consumer is really the same replay capability applied to an ordinary routine situation rather than an emergency.
- Replay is always safe from Kafka's own point of view. Whether it is safe overall depends entirely on whether the consumer's downstream logic is actually idempotent.
- A shadow consumer sidesteps the idempotency requirement entirely by writing somewhere throwaway rather than into a real production destination.
- Replay can never reach back further than retention has actually kept data available which ties replay capability directly to retention planning decisions made much earlier.
- Designing every consumer's downstream logic to be idempotent from the very start keeps replay a genuinely safe tool available whenever a team needs it rather than a risky last resort.

