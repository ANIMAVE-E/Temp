# Offset reset

*Kafka A to Z › Partitions & Offsets*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-5-partitions-offsets/kafka-a-to-z-offset-reset

Offset already explained what an offset structurally is. Offset management already explained how a consumer deliberately commits one. This topic covers the one situation those two topics both quietly assumed away. What happens the moment a consumer has no valid committed offset to resume from at all.

This is not a rare edge case. Every brand new consumer group hits this exact situation on its very first read and a badly handled reset can silently reprocess an entire topic's history or silently skip a large amount of real data.

Understanding this topic well means never again being surprised by a new consumer's starting position or by an old consumer group unexpectedly jumping to the latest offset after being offline for a while.

---

## 1. What Offset Reset Means Here

Offset reset is the decision Kafka makes on a consumer's behalf whenever it has no committed offset to actually resume from. It is not something a consumer chooses per message. It is a fallback policy that only kicks in at specific well defined moments.

In plain terms think of it as the answer to one question. If this consumer genuinely does not know where it left off where should it actually start reading from instead.

Getting comfortable with this question now pays off immediately in the message replay topic right after this one since deliberate replay is really just a controlled deliberate version of the exact same underlying mechanism.

---

## 2. The Three Reset Policies

auto.offset.reset is the single setting controlling this fallback behavior and it accepts exactly three meaningfully different values.

![auto.offset.reset set to earliest starting from the oldest available data set to latest starting from only the newest data and set to none throwing an exception instead of guessing](../images/kafka-a-to-z-offset-reset/1789111440329-549995307.png)

*Each policy answers the same missing offset question completely differently and choosing the wrong one for a given consumer can cause real damage.*

earliest tells the consumer to start reading from the very oldest offset still available on the partition which for a compacted or retention limited topic means whatever the earliest surviving segment happens to hold rather than necessarily the true beginning of history.

latest tells the consumer to start reading from the current log end offset meaning it will only ever see messages produced from this exact moment forward and will never see anything already sitting on the partition before it started.

none tells Kafka to throw an exception instead of guessing at all which forces the application itself to decide explicitly what to do rather than silently picking a default that might not match what the situation actually calls for.

Different Kafka client libraries ship with different defaults for this setting. Some default to latest and others to earliest which is exactly why explicitly setting this value rather than trusting whatever a specific library happens to default to is worth doing for any consumer where the choice genuinely matters.

> 💡 **Why does none even exist if a consumer could just pick a sensible default itself**
> 
> Silently picking a default hides a genuine problem behind normal seeming behavior. A consumer that quietly resets to latest because its offset fell out of range looks completely healthy from the outside even though it just skipped real data. none turns that silent skip into a loud visible failure forcing a human to actually notice and decide rather than the problem going unnoticed indefinitely.

---

## 3. Exactly When A Reset Actually Triggers

A reset does not happen on every restart of a healthy consumer. It only happens in two specific well understood situations.

![A brand new consumer group with no committed offset yet existing compared to a committed offset that has become out of range because retention already deleted the data it pointed to](../images/kafka-a-to-z-offset-reset/1789111440720-844422153.png)

*Both situations share the same underlying problem. There is no valid position left for the consumer to resume from.*

A brand new consumer group reading a topic for the very first time has no committed offset anywhere since nothing has ever been committed under that specific group id before. This is the most common trigger and happens constantly whenever a new service or a renamed group starts up.

A committed offset that genuinely exists can still become invalid if the message it pointed to has since been deleted through retention while that consumer group was offline for an unusually long stretch. The committed number itself did not disappear. It simply no longer points at anything the partition still holds.

Both scenarios are handled by the exact same auto.offset.reset setting even though they arise from genuinely different root causes which is worth knowing since diagnosing which one actually happened matters for understanding whether a reset was expected or a symptom of a deeper operational problem.

Distinguishing the two after the fact usually just means checking whether the consumer group id has ever existed before at all. A group id nobody has ever used before points clearly to the first scenario while a group id with real history points toward the second and deserves a closer look at why it was offline long enough for its offset to fall out of range.

The second scenario in particular deserves genuine investigation rather than simply accepting the reset and moving on since a consumer group offline long enough for retention to catch up to it often points to a real operational problem such as a crashed deployment nobody noticed for an extended period.

---

## 4. Manually Resetting Offsets Through The CLI

Beyond the automatic fallback a team can also deliberately reset a consumer group's offsets on purpose using a dedicated CLI tool built exactly for this.

![kafka-consumer-groups.sh reset-offsets supporting to-earliest to-latest to-datetime and shift-by as ways to choose the new offset position](../images/kafka-a-to-z-offset-reset/1789111440823-399056577.png)

*A manual reset gives far more precise control than the blunt earliest or latest fallback since it can target an exact timestamp or shift by a specific number of messages.*

--to-earliest and --to-latest work exactly like the automatic policy but applied deliberately on demand which is useful for intentionally replaying an entire topic's history or intentionally skipping a backlog a team has decided is no longer worth processing.

--to-datetime resets to whatever offset corresponds most closely to a specific point in time which is genuinely useful when a team knows an incident started at a known moment and wants to reprocess only from just before it rather than the entire history.

--shift-by moves the current committed offset forward or backward by a specific number of messages which suits a narrow correction such as skipping past one known bad message without touching anything else in the consumer's overall position.

A shift by value can be negative just as easily as positive letting a team move a committed offset backward to reprocess a small handful of recent messages without needing to reach for the heavier to earliest or to datetime options.

Combining these tools thoughtfully covers nearly every realistic scenario a team will actually face. A full replay uses to earliest or to datetime. A single bad message correction uses a small negative shift by. Skipping a known bad stretch entirely uses a positive shift by covering that exact range.

---

## 5. Dry Run Safety Before Actually Resetting Anything

Because a reset can be genuinely destructive in effect even though it never deletes any actual data the CLI tool defaults to a safe preview mode rather than applying a change immediately.

![The dry run flag showing exactly what the planned new offsets would be with nothing actually changing compared to the execute flag which actually applies the reset](../images/kafka-a-to-z-offset-reset/1789111440893-141236377.png)

*Seeing the planned result before committing to it is the single most effective safeguard against a reset that turns out to target the wrong group or the wrong partitions.*

Running the reset command with dry run shows precisely which partitions would change and exactly what their new offsets would become without touching anything real which gives a team a genuine chance to catch a mistyped group name or an unintended partition range before it actually matters.

Only after reviewing that dry run output carefully should the same command be run again with execute to actually apply the change which is a small extra step that costs almost nothing and has saved countless teams from a genuinely painful accidental reset.

Making dry run the default behavior in whatever internal tooling or runbook a team builds around this command rather than requiring someone to remember to add the flag themselves removes the single most common way this safeguard accidentally gets skipped under time pressure.

Requiring a second person to review the dry run output before anyone runs the execute version is a lightweight but genuinely effective additional safeguard for any consumer group whose data is important enough that this topic's earlier consequences section would actually cause real harm.

> **A reset can only be applied while the consumer group is not actively running**
> 
> Kafka refuses to reset offsets for a consumer group that currently has active members connected since doing so while a live consumer is reading would create an immediate conflict between the group's real time position and the newly requested one. Stopping the consumer application first is a required step and not an optional precaution.

---

## 6. The Real Consequences Of Getting A Reset Wrong

Both directions a reset can go carry a real and genuinely different risk and understanding both clearly before running any reset command matters enormously in production.

![Resetting to earliest causing the entire history to be reprocessed compared to resetting to latest causing everything produced while the consumer was behind to be silently skipped](../images/kafka-a-to-z-offset-reset/1789111440962-327048072.png)

*Neither direction is inherently safer. Each one causes damage in an opposite way depending entirely on what the consumer actually does with the data it reads.*

Resetting to earliest on a topic holding months of history for a consumer that sends a real side effect for every message it processes (an email a payment a notification) can trigger an enormous flood of duplicate actions the moment that consumer starts back up.

Resetting to latest on a consumer that genuinely needs to process every single message without gaps silently and permanently skips everything the consumer would otherwise have replayed which can leave a downstream system missing real data with no error or warning of any kind.

The correct default for any given consumer follows directly from the same reprocessing cost question the offset management topic already raised. A consumer where reprocessing is cheap and safe can lean toward earliest. A consumer where reprocessing is genuinely dangerous should lean toward none and force an explicit human decision instead.

It is worth noting that both directions can also cause damage even when a team fully understands the tradeoff simply because human judgment under the pressure of an active incident is not always as careful as it would be during calm planning. Documentation and the dry run habit exist precisely to compensate for exactly that pressure.

A team that has genuinely thought through both directions in advance and written the reasoning down finds itself making a calmer better decision during an actual incident than a team encountering this exact tradeoff for the very first time while already under pressure.

---

## 7. Offset Reset And Rewinding For A Bug Fix

A deliberate manual reset is also the standard tool for a specific operational need this series has already referenced. Reprocessing recent history after fixing a bug that produced incorrect output for a known window of time.

Using --to-datetime targeting the moment just before the buggy code shipped lets a team reprocess exactly the affected window through the corrected logic without touching anything before that point which the earlier disaster recovery discussion in the retention topic already assumed was possible.

This kind of targeted rewind is precisely why sizing retention generously enough to cover a realistic detection and fix timeline matters so much. A reset command is only ever as useful as the data retention has actually kept available for it to reach back into.

A team that discovers a bug after retention has already deleted the affected window has no reset option left at all regardless of how good its manual reset tooling is which is exactly why retention planning and reset capability need to be considered together rather than as two unrelated concerns.

Coordinating this kind of intentional rewind with any downstream consumer that already processed the affected window the first time around matters too since that consumer may also need to reprocess or explicitly ignore the replayed data to avoid double counting its effects.

Announcing this kind of planned replay to every known downstream stakeholder ahead of time (the same courtesy the retention topic recommended for a shrinking retention window) avoids a confused report of duplicate data landing in someone's inbox mid replay.

---

## 8. Documenting A Consumer's Reset Policy As Part Of Its Design

Given how consequential this single setting can be it deserves the same documentation treatment the earlier topics in this series recommended for naming conventions and partition keys.

A short note alongside a consumer's other configuration stating which reset policy it uses and why gives a future engineer everything needed to judge whether that policy still makes sense as the consumer's actual purpose evolves over time.

This is a small amount of writing that pays for itself the very first time someone considers changing a consumer's reset policy without knowing the original reasoning behind whichever choice is already in place.

It also gives an on call engineer facing an unexpected exception from a none policy immediate context on what that exception actually means and what decision they are genuinely being asked to make rather than treating it as a confusing unexpected crash.

---

## 9. A Worked Example Choosing The Right Default

A team runs two different consumer groups on the same orders topic. One builds a real time dashboard showing recent order volume. The other charges a customer's payment method for every order it sees.

The dashboard consumer sets auto.offset.reset to latest since missing a handful of historical orders during a rare reset event has essentially no real consequence and starting from the most recent data keeps the dashboard relevant regardless.

The payment consumer sets auto.offset.reset to none deliberately choosing to fail loudly and page an engineer rather than risk either double charging every customer from history or silently skipping real orders that genuinely need to be charged.

This single example shows why there is no universally correct default for this setting. The right choice depends entirely on what a specific consumer actually does with the data and how expensive each direction of getting it wrong genuinely is for that specific use case.

Both consumers document their choice and the reasoning behind it directly alongside their other configuration so that a future engineer reviewing either one understands immediately why they diverge rather than assuming one of them simply forgot to configure this setting deliberately.

---

## 10. Common Offset Reset Mistakes

- Leaving auto.offset.reset at its client library default without ever deciding deliberately what a specific consumer actually needs
- Running a manual reset directly with execute without first reviewing a dry run of the exact same command
- Assuming a reset only ever happens for a brand new consumer group and never checking for the retention driven out of range scenario
- Choosing earliest for a consumer whose reprocessing cost is genuinely high enough to cause real customer facing harm

Every one of these traces back to treating this one setting as a minor technical default rather than a deliberate decision with real consequences worth thinking through for each specific consumer.

Adding this specific setting to whatever code review or onboarding checklist a team already keeps for new consumers ensures the question actually gets asked deliberately rather than quietly inheriting whatever a library's own default happens to be.

---

## 11. Quick Answers To The First Questions

#### 1. Should a consumer's reset policy ever change after it has been running in production for a while

It can and sometimes should as a consumer's actual purpose evolves. A dashboard consumer originally set to latest for convenience might later need to switch to none once it starts feeding a report where missing data silently would actually matter to someone.

#### 2. Does auto.offset.reset ever apply to a consumer that already has a valid committed offset

No. This setting only ever applies when no valid offset exists at all whether because none was ever committed or because a previously valid one has since fallen out of range. A healthy consumer with a valid offset ignores this setting completely.

#### 3. Can a manual reset target just one partition rather than an entire topic

Yes. The CLI tool accepts a specific topic and partition combination allowing a narrow correction targeting exactly the partitions that actually need it rather than forcing a reset across an entire topic.

#### 4. Does resetting offsets ever delete any actual message data

No. A reset only ever changes where a consumer group's committed position points to. It never touches the underlying messages themselves which remain completely untouched regardless of which direction a reset moves that position.

#### 5. Is none ever a reasonable default for every consumer a team runs

It is a reasonable default specifically for consumers where an unhandled reset would cause genuine harm. For a low stakes consumer forcing every restart to fail loudly and require manual intervention adds unnecessary operational overhead for no real benefit.

#### 6. Does the reset policy apply differently across different partitions of the same topic

No. auto.offset.reset applies uniformly to every partition a given consumer needs to reset within that same consumer configuration. A manual CLI reset can still be scoped narrowly to specific partitions when a targeted correction is actually needed.

#### 7. Does a reset ever need to be coordinated across multiple consumer groups reading the same topic

Not usually since each consumer group's offset is entirely independent of every other group's. Resetting one group's position has zero effect on any other group reading the exact same topic which is one of the real benefits the consumer group topic already described.

#### 8. Can a reset accidentally happen without anyone intending it

Yes and most commonly when a consumer group has been offline long enough for retention to delete the data its committed offset pointed to. This is exactly why monitoring committed offset health (covered in the offset management topic) matters for catching this risk before it actually triggers.

---

**Key Takeaways**

- Offset reset only triggers when no valid committed offset exists either for a brand new consumer group or because retention deleted what a stale committed offset pointed to.
- auto.offset.reset accepts earliest latest or none and each answers the missing offset question in a genuinely different way with different real consequences.
- Manual resets through the CLI support precise targeting including a specific timestamp or a shift by a specific number of messages going well beyond the blunt earliest or latest fallback.
- A dry run before executing any manual reset is the single most effective safeguard against accidentally targeting the wrong group or the wrong partitions.
- Resetting to earliest risks a flood of reprocessing while resetting to latest risks silently skipping real data and neither direction is inherently the safer choice in the abstract.
- The right default for any given consumer follows directly from how expensive reprocessing or skipping a message actually is for that consumer's specific purpose.
- A consumer group cannot be reset while it still has active members connected which forces stopping the application first as a genuine safety requirement rather than an optional step.
- Choosing none deliberately for a high stakes consumer forces an explicit human decision at exactly the moment automatic guessing would otherwise be genuinely dangerous.

