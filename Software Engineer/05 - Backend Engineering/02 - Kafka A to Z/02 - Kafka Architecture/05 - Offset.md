# Offset

*Kafka A to Z › Kafka Architecture*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-2-kafka-architecture/kafka-a-to-z-offset

The very first topic in this series introduced an offset as a simple position number and left it there. That was enough to get moving. It is nowhere near enough to actually operate a consumer safely in production which is exactly what this topic fixes.

Almost every serious Kafka incident involving lost or duplicated data traces back to a misunderstanding about exactly when and how an offset gets committed. Getting this topic right is worth more than most of the flashier ones in this series.

---

## 1. A Quick Recap Of Where An Offset Actually Lives

An offset is a plain increasing number marking a position inside one specific partition. Offset zero is the first message that partition ever received and the number climbs by exactly one with every message after it.

![A partition holding five messages from offset zero to offset four with consumer A having committed offset three](../images/kafka-a-to-z-offset/1788853023679-285404038.png)

*The offset itself is just a position marker sitting inside the partition's own numbering. What a consumer has committed is a separate fact recorded elsewhere.*

The offset number belongs to the partition. What a consumer has actually finished reading is a completely different fact and that fact gets tracked in the internal consumer offsets topic covered back in the topic about topics.

Keeping these two ideas separate in your head matters. The partition does not know or care which consumers have read how far. It just keeps counting upward. Tracking progress through that count is entirely the consumer's job.

Every section from here forward is really just different angles on that one job. How progress gets recorded when it gets recorded and what happens when that recording goes wrong.

---

## 2. What Committing An Offset Actually Means

Committing an offset is a consumer sending a small message of its own saying in effect I have finished everything up through this point for this partition. Please remember that for me.

![A consumer polling a partition for messages up to offset five then processing them and committing offset six back to the internal consumer offsets topic which acknowledges the commit](../images/kafka-a-to-z-offset/1788853023967-504127750.png)

*A commit is just another write into Kafka. It goes through the exact same durability machinery as any regular message.*

That commit is not some special internal Kafka operation happening outside the normal system. It is a regular message written into the consumer offsets topic covered earlier which means it gets replicated and persisted exactly the way any other message does.

This is also why a consumer's progress survives a restart. The new consumer instance simply asks Kafka what the last committed offset was for its group and picks up exactly where the previous instance left off.

> **A commit records a group's progress not one specific consumer instance's**
> 
> Offsets are tracked per consumer group per partition not per individual consumer process. If one consumer instance in a group dies and another instance in the same group takes over that partition during a rebalance the new instance picks up from the group's last committed offset with no separate handoff required.

---

## 3. Auto Commit Versus Manual Commit

Kafka clients ship with an auto commit option turned on by default which quietly commits the latest offset it has handed to your code on a fixed timer running in the background.

This is convenient and it is also a common source of quiet data loss. Auto commit does not know or care whether your code actually finished processing a message. It only knows the message was handed off to your code which are two very different things.

Picture a consumer that receives a batch of ten messages starts processing them and crashes halfway through after message six. If auto commit already fired on its timer before the crash the group's recorded progress can already claim messages the code never actually finished handling.

Manual commit hands that decision back to your own code. You call commit explicitly only after your code has genuinely finished whatever it needed to do with a message which closes exactly the gap auto commit leaves open.

- Auto commit is simpler to set up and fine for workloads that can tolerate the occasional reprocessed or skipped message
- Manual commit gives precise control over exactly when progress gets recorded relative to real work finishing
- Manual commit costs a small amount of extra code and a small amount of extra network traffic for the commit calls themselves
- Financial or otherwise sensitive workloads almost always choose manual commit for this exact reason

### 3.1 Synchronous Versus Asynchronous Manual Commits

Manual commit itself comes in two flavors that trade speed against certainty. A synchronous commit waits for Kafka to confirm the commit was received before your code moves on to anything else.

An asynchronous commit fires the commit request and immediately continues without waiting which is faster but means your code finds out about a failed commit later if at all rather than immediately.

A common real world pattern uses fast asynchronous commits after most batches for speed and a slower synchronous commit right before a consumer shuts down cleanly to make absolutely sure that final piece of progress is not lost.

---

## 4. Committing To Kafka Versus Committing Somewhere Else

Everything so far assumed a consumer commits its offset back into Kafka's own internal consumer offsets topic which is by far the most common approach and the right default choice for most systems.

Some systems instead store the offset themselves inside whatever external database they are already writing processed results into. A payment processor writing transaction records into its own database might store the corresponding offset in that same database rather than in Kafka.

The appeal here is atomicity. If the offset and the actual processed result get written together in one single database transaction there is no window at all where one succeeds and the other does not which closes the crash timing gap covered earlier in this topic completely.

> **This trades Kafka's simplicity for your own database's guarantees**
> 
> Storing offsets externally means your consumer takes on the responsibility of managing that storage correctly including surviving its own restarts and rebalances. It is a legitimate advanced pattern used by systems that already need strong transactional guarantees elsewhere. It is not something most ordinary consumers need to reach for.

Whichever storage a consumer chooses the underlying idea from this entire topic stays exactly the same. An offset is only as trustworthy as the discipline behind when and how it gets recorded relative to the real work it claims to represent.

---

## 5. Offset Retention: Old Commits Expire Too

A committed offset does not sit in the consumer offsets topic forever untouched. Kafka eventually expires an old committed offset for a consumer group that has not been active in a long time.

This matters more than it sounds like it should. A consumer group that goes offline for an extended maintenance window longer than the configured offset retention period can come back to find its old committed offset has already expired and quietly disappeared.

When that happens the group effectively looks brand new to Kafka the next time it reconnects which means auto.offset.reset decides its starting point all over again exactly as if it had never run before.

Teams running consumers that legitimately pause for long stretches such as a batch job that only runs once a week need to be aware of this setting specifically so a routine pause does not accidentally turn into a surprise replay of the entire topic history.

Raising offset retention for a known slow moving consumer group is a simple and cheap fix once the risk is understood. The mistake is never checking this setting at all until a long paused job comes back and starts reprocessing far more data than anyone expected.

---

## 6. What A Brand New Consumer Group Does With No History

A consumer group that has never committed an offset for a partition before has nothing to resume from. Kafka needs a rule for what that group should do the very first time it shows up.

![A brand new consumer group with no committed offset checking the auto offset reset setting which sends it to either offset zero for earliest or the newest offset for latest](../images/kafka-a-to-z-offset/1788853024085-970244788.png)

*This one setting decides whether a brand new consumer group sees a partition's entire history or only whatever arrives from this moment forward.*

Setting auto.offset.reset to earliest tells a brand new group to start from offset zero and read the partition's entire available history before catching up to live traffic.

Setting it to latest tells a brand new group to skip straight to whatever is newest right now and only see messages produced from this moment onward. Anything written before the group's first connection is simply never seen by it.

This setting only matters the very first time a group connects with no prior committed offset. Once a group has committed anything at all Kafka always resumes from that committed position regardless of what auto.offset.reset says.

---

## 7. Consumer Lag: The Most Important Number You Will Watch

Lag is simply the gap between the newest offset a partition has and the offset a consumer group has actually committed. It answers the one question everyone eventually asks. Is this consumer keeping up.

![A partition whose latest offset is one hundred while a consumer has committed offset eighty two showing a lag of eighteen messages](../images/kafka-a-to-z-offset/1788853024155-976832451.png)

*Lag is nothing more than subtraction. Latest offset minus committed offset equals how far behind a consumer group currently sits.*

A small amount of lag that stays roughly flat is completely normal and simply reflects the natural delay between a message being produced and a consumer getting around to processing it.

Lag that keeps climbing over time is the real warning sign. It means messages are arriving faster than the consumer group can process them and without intervention that gap only grows larger.

The two usual fixes are adding more consumer instances to the group up to the partition count ceiling covered in the previous topic or making each individual consumer instance faster at whatever processing it does per message.

Watching lag trend over time rather than checking it once catches a slow decline long before it turns into an actual backlog anyone notices from outside the team running the consumer.

---

## 8. Crash Recovery And The Timing That Actually Matters

Everything about offsets ultimately comes down to one timing question. Did the commit happen before or after the actual work it represents finished. Watching a crash play out makes this concrete.

![A consumer that processed offsets zero through nine and committed offset ten before crashing then resuming from committed offset ten after restart, with a note that crashing before that commit would replay offsets zero through nine again](../images/kafka-a-to-z-offset/1788853024224-442123228.png)

*Committing after work finishes means a crash can cause replaying already processed messages. Committing before work finishes risks skipping messages that never actually got handled.*

Committing only after processing genuinely finishes means the worst case after a crash is reprocessing a small number of already handled messages. This pattern is called at least once delivery and it is the far more common and far safer choice.

Committing before processing finishes or relying on a timer based auto commit that fires regardless of actual progress risks the opposite failure. A crash at the wrong moment can leave messages permanently skipped since the group's recorded position already moved past them. This pattern is called at most once delivery.

Neither pattern gives you exactly once processing purely through offset timing alone. Genuine exactly once semantics require additional machinery covered later in this series involving idempotent producers and transactions working together with careful offset handling.

---

## 9. Seeking And Rewinding On Purpose

Because an offset is just a number a consumer is not limited to only ever moving forward through it. Kafka's client libraries expose a seek operation that lets a consumer jump to any specific offset it chooses.

This is genuinely useful during an incident. A bug that corrupted downstream data for the last hour can often be fixed by seeking a consumer group back to an offset from before that hour started and replaying everything since then with corrected code.

Seeking forward on purpose is also possible though far less common. A team choosing to deliberately skip a known bad batch of messages rather than reprocess them might seek a group forward past the offending range.

Seeking can also target a specific timestamp rather than a raw offset number thanks to the time index file covered in the partition topic which lets you say start from roughly two hours ago without knowing the exact offset number involved.

> 💡 **Replay is a feature most systems simply do not have**
> 
> Think back to the traditional queue comparison from the very first topic in this series. A classic queue that already handed a message to a worker generally cannot hand that same message out again on request. Kafka's offset model turns replay into an ordinary supported operation rather than a heroic recovery effort, which is a genuinely large part of why so many companies lean on it for anything they might need to reprocess later.

---

## 10. Common Offset Mistakes

- Leaving auto commit on for a workload where losing or duplicating a message actually matters
- Committing an offset before confirming the corresponding work actually succeeded
- Assuming auto.offset.reset controls behavior for a group that has already committed before
- Ignoring consumer lag until it has already grown large enough to cause a real backlog

Every one of these traces back to treating offset commits as a minor implementation detail instead of the actual mechanism deciding whether your system loses data duplicates data or handles both cleanly.

A short review of these four points before shipping any new consumer catches almost every one of them well before real production data is on the line.

---

## 11. Quick Answers To The First Questions

#### 1. Can two consumers in different groups commit different offsets for the same partition

Yes. Offsets are tracked per consumer group so two separate groups reading the exact same partition keep entirely independent progress with no interaction between them at all.

#### 2. Does committing an offset delete the messages before it

No. Committing an offset only records a consumer group's progress. Whether old messages get removed depends entirely on the topic's own retention or compaction settings covered in the topic about topics and has nothing to do with any consumer's committed offset.

#### 3. What happens if a consumer commits an offset that does not exist yet

This does not normally happen through the standard client since commits always reference offsets the consumer has actually already received. A manually constructed commit pointing past the current end of a partition simply waits there until real messages catch up to it.

#### 4. Is lag measured in messages or in time

Most commonly in messages as the raw difference between latest and committed offset. Some monitoring tools additionally estimate a time based lag by combining that offset gap with the rate at which new messages are arriving.

#### 5. Can auto commit and manual commit be mixed on the same consumer

Technically the client allows disabling auto commit and calling manual commit entirely on your own terms which is the recommended approach. Mixing both on the same consumer at once mostly just creates confusion about which commit actually took effect last.

#### 6. Does seeking to an old offset affect other consumers in the same group

A seek only changes the position of the specific consumer instance calling it for the partitions currently assigned to it. Other members of the group and their own progress on their own assigned partitions are untouched.

#### 7. What happens to committed offsets if a topic gets deleted and recreated

The old committed offsets become meaningless since they referred to a partition that no longer exists in the same form. A recreated topic starts fresh and any consumer group reading it behaves as brand new with no prior history to resume from.

#### 8. Is there a way to see how far behind every consumer group in a cluster currently is

Yes. Standard admin tooling can list every consumer group's committed offset alongside each partition's latest offset which is exactly how lag gets calculated and is usually the first thing anyone checks when a consumer looks like it might be falling behind.

#### 9. Can a consumer commit an offset for a partition it does not currently own

No. A consumer group coordinator rejects a commit for a partition that is not currently assigned to the consumer attempting it which prevents two consumers from stepping on each other's recorded progress for the same partition.

#### 10. Does compaction ever apply to the consumer offsets topic itself

Yes. The consumer offsets topic uses the compact cleanup policy covered in the topic about topics since only the latest committed offset per group and partition actually matters and every older commit becomes safe to discard once a newer one replaces it.

---

**Key Takeaways**

- An offset is a position inside a partition. A commit is a separate fact recorded per consumer group tracking how far that group has actually progressed through it.
- A commit is an ordinary durable write into Kafka's internal consumer offsets topic which is exactly why a restarted consumer can resume from where it left off.
- Auto commit is convenient and risks committing progress for work that never actually finished. Manual commit trades a little extra code for precise control over that timing.
- auto.offset.reset only matters the very first time a consumer group connects with no prior committed offset. Every reconnection after that resumes from the last real commit.
- Lag is simply latest offset minus committed offset. Flat lag is healthy. Steadily climbing lag means a consumer group cannot keep up with incoming traffic.
- Committing after work finishes risks reprocessing on a crash. Committing before work finishes risks skipping messages entirely. Neither alone delivers exactly once processing without additional machinery.
- Committed offsets themselves eventually expire if a consumer group stays inactive long enough, which can quietly make a long paused group look brand new again on its return.

