# Dead Letter Topic

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-dead-letter-topic

Dead Letter Topic is the final destination every retry topic chain this Module has been building eventually reaches once every attempt actually runs out. What exactly is sitting there once a record arrives.

The short answer is nothing mysterious. Just a topic like any other topic this course has already covered and it carries a little extra context about why it exists.

A real Kafka topic holding the original failed record plus a set of headers describing exactly why it ended up there. Nothing about the record's own value changes. Only what rides alongside it changes.

This is the fifth topic in Module 16. DLT consumer comes right after this one and covers how a team actually reads and reprocesses whatever lands on this topic.

---

## 1. How A Record Gets Here

A team reading this topic for the first time can think of a dead letter topic simply as a safety net sitting below the whole retry chain this Module has already built.

Once every retry topic stage Retry topics described has been exhausted DeadLetterPublishingRecoverer republishes the original record onto the dead letter topic rather than discarding it.

![Every retry topic stage exhausted while DeadLetterPublishingRecoverer runs and the original record republishes to orders.DLT with failure headers attached](../images/kafka-a-to-z-dead-letter-topic/1791096519661-589907389.png)

*This recoverer is the exact same ConsumerRecordRecoverer concept Recovery already covered and simply applies automatically at the end of this Module's non blocking retry chain instead of a hand written custom implementation.*

This same class also works as a custom recoverer inside Module 15's blocking approach. Whichever path a record arrives through the destination topic itself behaves identically once a record actually lands there.

---

## 2. The Headers It Carries

Each header name starts with the same kafka_dlt prefix and this makes them easy to spot and easy to filter for when writing code that reads from this topic.

A handful of standard headers attach automatically and carry enough context to understand what actually went wrong without needing to dig through application logs separately.

![A dead lettered record carrying kafka_dlt-exception-fqcn and kafka_dlt-exception-message and kafka_dlt-original-topic and kafka_dlt-original-offset headers](../images/kafka-a-to-z-dead-letter-topic/1791096520017-16358559.png)

*These headers alone often answer most of the obvious questions an engineer would ask when first looking at a dead lettered record well before opening any log file.*

> 💡 **Think**
> 
> A record on a dead letter topic carries a kafka_dlt-original-offset header showing offset 4512. Does this mean the original record still sits at offset 4512 on the main topic.

Yes the main topic's record at that offset is untouched. The header is only a pointer back to where the failure originally happened and it stays there for reference and investigation.

---

## 3. Retention

A thirty day retention window is a common starting point for a dead letter topic though some teams go even longer for data where investigations might not start right away.

A dead letter topic typically sees far less volume than its main topic and that often makes a longer retention period both affordable and useful for later investigation.

![The main orders topic running standard retention at high volume while orders.DLT runs longer retention at low volume for investigation purposes](../images/kafka-a-to-z-dead-letter-topic/1791096520103-269584040.png)

*A team investigating an incident from weeks ago benefits directly from a dead letter topic configured to hold onto records far longer than the main topic ever needs to.*

---

## 4. Naming Conventions

A name that still shows which topic it belongs to even after a quick glance saves real time when a cluster carries dozens of dead letter topics side by side.

The default convention appends DLT to the original topic name though a team can configure a different suffix if that fits an existing naming standard better.

![orders defaulting to orders.DLT or customizing to a name like orders-dead-letter depending on configuration](../images/kafka-a-to-z-dead-letter-topic/1791096520194-331739913.png)

*Whatever convention a team picks staying consistent across every listener in an application matters more than which specific pattern gets chosen.*

---

## 5. It Does Not Process Itself

This passive nature is easy to forget after spending so much time on the automatic retry chain leading up to this point. The automation stops right here.

Nothing automatically happens to a record once it lands on a dead letter topic. It simply sits there until some process actually reads and acts on it such as a dedicated consumer.

DLT consumer covers exactly that reading and reprocessing step right after this topic since a dead letter topic with nobody watching it is barely better than discarding the record outright.

---

## 6. Shared Vs Separate Topics

There is no universal right answer here. A small application with a handful of listeners often does fine sharing one topic while a large application usually benefits from separating them.

A team can route every listener's failures into one shared dead letter topic or give each listener its own dedicated one. The right choice depends mostly on how many listeners exist and how differently their failures need to be handled.

A shared topic simplifies monitoring down to a single place to watch but mixes failures from unrelated listeners together and that can make filtering slightly more work when investigating a specific one. A dead letter topic generally needs far fewer partitions than its main topic since only a small fraction of traffic ever reaches it.

A staging environment's dead letter topic should stay entirely separate from production's since mixing failures across environments makes investigation confusing. Following the same naming convention across every environment still helps even when the underlying topics stay isolated from each other.

---

## 7. Access Control

It is easy to treat a dead letter topic as an afterthought from a security standpoint simply because it only exists due to a failure. That instinct is exactly backwards.

A dead letter topic carries the exact same payload the original topic carried so any sensitive fields in that payload travel right along with it onto the dead letter topic as well.

A team should apply the same access controls to a dead letter topic that it applies to the original topic rather than treating it as a lower stakes destination just because records only arrive there on failure.

---

## 8. Monitoring And Dashboards

None of this monitoring needs to be elaborate on day one. A single chart and a single owner already beats having neither in place at all.

A steady trickle of records landing on a dead letter topic is often normal for a busy system but a sudden spike almost always signals something upstream has actually broken. Alerting on the rate of records arriving catches this far earlier than waiting for a slowly accumulating total to cross some fixed threshold.

A simple count-over-time chart per dead letter topic already covers most of what a team needs for day to day monitoring. Breaking that count down by exception type using the kafka_dlt-exception-fqcn header adds real diagnostic value without much extra dashboard effort.

Whoever owns a listener should also own reviewing its dead letter topic since nobody else has the context needed to decide whether a specific failed record deserves reprocessing or permanent dismissal. A clear ownership assignment prevents records from quietly piling up unreviewed.

---

## 9. Testing It

Writing this test even once early on builds confidence that the whole chain actually ends where everyone assumes it does rather than discovering a gap only during a real incident.

An integration test can force a persistent failure through the full retry chain and confirm the record actually lands on the dead letter topic carrying the expected headers.

This kind of test catches a common mistake where a dead letter topic was configured but never actually verified to receive records under a real failure scenario.

---

## 10. The Order Event Example

Every piece from earlier in this topic shows up in this one example at once. The headers and the naming convention and the retention choice all live together on the same record.

Picking the order event example back up a malformed order that exhausts every stage of the retry topic chain finally lands on orders.DLT carrying the headers needed to understand what went wrong.

![A malformed order exhausting orders-retry-2 and publishing to orders.DLT with headers carrying the original offset and partition and exception message and available for later review](../images/kafka-a-to-z-dead-letter-topic/1791096520278-808894857.png)

*A support engineer reviewing this dead lettered order can immediately see which original offset failed and why without needing to reconstruct that context from scattered application logs.*

---

## 11. Common Mistakes

Treating this topic as a one time setup rather than part of an application's ongoing operational surface leaves it stale as traffic and stakes change over time.

Assuming a dead letter topic is the end of the story rather than a waypoint leaves truly important failed records sitting unreviewed indefinitely.

Sharing one dead letter topic across unrelated applications without a clear reason makes ownership and filtering noticeably harder than keeping each application's failures separate.

Forgetting to apply the same retention and access control policies that protect the main topic leaves a dead letter topic as an overlooked gap in an otherwise carefully governed system. A team should treat it as part of the application's ongoing operational surface rather than a forgotten corner nobody checks until something forces them to look.

---

## 12. Where This Fits

Thinking of this Module as a chain of fences helps. Retry topics catch most things first. Dead Letter Topic is the final fence everything else eventually lands against.

Retry concept through Retry topics built the entire chain a record moves through. Dead Letter Topic is where that chain finally ends. DLT consumer covers what happens to a record once it actually lands here.

---

## 13. Quick Recap

Every piece a team needs to investigate a failure now travels with the record itself rather than living only in whatever logs happened to still be around.

Before going live confirm the topic is actually being created and receiving records and confirm retention and access control match what a production incident will actually require and confirm someone owns watching it.

A dead letter topic is a real Kafka topic holding failed records alongside standard headers describing the original topic and offset and exception. It gets created automatically by DeadLetterPublishingRecoverer once every retry attempt is exhausted.

It needs the same access controls as the main topic and often benefits from longer retention and does nothing on its own until a dedicated consumer actually reads from it.

---

## 14. Common Questions

#### 1. Can a dead letter topic receive records from multiple different main topics

Yes if a team deliberately configures several listeners to share one dead letter topic rather than giving each its own.

#### 2. Does the dead letter topic preserve the original record's key

Yes the key travels unchanged along with the value so any downstream partitioning or filtering logic works the same way it would on the original topic.

#### 3. Is there a limit to how many times a record can be dead lettered

No a dead lettered record stays there until something actively consumes and resolves it with no automatic re-dead-lettering unless a team builds that behavior deliberately.

#### 4. Can a team inspect a dead letter topic without writing a consumer

Yes a simple command line consumer or UI tool can browse records on a dead letter topic just like any other topic without needing a dedicated application.

#### 5. Does publishing to a dead letter topic count as a successful delivery

Yes the original offset gets committed once the dead letter publish succeeds and this is exactly what lets the main partition move forward past the failed record.

#### 6. Does a dead letter topic name need to match a specific pattern

Only when relying on the default naming convention. A custom name works fine as long as the configuration points DeadLetterPublishingRecoverer at it correctly.

#### 7. Can two unrelated applications share the same dead letter topic

Technically yes though this is rarely a good idea since mixing unrelated failures together makes ownership and investigation far harder than keeping them separate.

#### 8. Does a dead letter topic need its own retry mechanism

Not usually. A team can wire a DLT consumer's own listener with retry configuration though most setups prefer a simpler manual review step instead.

#### 9. Can a dead letter topic grow unbounded if nobody reviews it

Yes until retention eventually expires records on its own. Setting a sensible retention window matters even for a topic a team intends to review regularly.

#### 10. Should the same person who caused a bug also review its dead lettered records

Not necessarily though they are often well positioned to help since familiarity with the listener's logic usually speeds up understanding what actually went wrong.

---

Dead Letter Topic holds every record this Module's retry chain could not successfully process and carries enough context to understand what happened. DLT consumer now covers how a team actually acts on what lands here.

Nothing covered in this topic matters without someone actually watching it. The next topic turns that watching into a concrete actionable process.

Keep the headers and the retention and the access control in mind together going forward. All three decide how useful this topic actually turns out to be once it is finally needed.

