# DLT consumer

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-dlt-consumer

DLT consumer covers how a team actually reads and acts on whatever lands on the dead letter topic Dead Letter Topic just described. Why does Spring Kafka give this its own dedicated annotation rather than just a regular listener.

The short answer is that a dead letter topic without a real consumer behind it quietly turns into a graveyard nobody visits. This topic exists to stop that from happening.

Because this consumer plays a different role from every other listener in an application. It exists purely to handle failure rather than to process the normal happy path a main listener handles every day.

This is the sixth topic in Module 16. Recovery strategies and Failed message handling come right after this one and build on top of whatever a DLT consumer actually decides to do with a record.

---

## 1. The DltHandler Annotation

The annotation itself does almost nothing clever. It simply tells Spring Kafka which method should receive records from one specific listener's dead letter topic.

Spring Kafka offers @DltHandler as a method annotation living right alongside the @RetryableTopic listener it pairs with and automatically wires to the dead letter topic that listener's configuration created.

![A RetryableTopic listener method paired with a DltHandler method in the same class and automatically wired to the auto created dead letter topic](../images/kafka-a-to-z-dlt-consumer/1791096044577-804670520.png)

*This pairing keeps the whole retry and recovery story for one listener in a single class and makes the full picture easy to find rather than scattered across several unrelated files.*

---

## 2. What It Can Do

There is no restriction here beyond what Java itself allows. A method body can call any service or write to any store or make any decision the rest of the application already relies on.

Once a DLT handler method receives a record it can take any action a regular method body can though most real implementations fall into a handful of common patterns.

![A DLT consumer logging for manual review or alerting on call or storing in a review table or republishing to the main topic to reprocess](../images/kafka-a-to-z-dlt-consumer/1791096044926-806182538.png)

*A single DLT handler often combines more than one of these actions and logs a structured record while also incrementing a metric that feeds into a monitoring dashboard.*

> 💡 **Think**
> 
> A DLT handler method simply logs every record and does nothing else. What is the realistic long term outcome for that application's dead letter topic.

Records keep accumulating with nobody ever reviewing them past the initial log line. A log-only handler technically satisfies the annotation's requirement but rarely satisfies the actual operational need behind it.

---

## 3. Reprocessing Safely

Reprocessing is the one action here that reaches back out into the live system rather than just recording what happened. That extra reach is exactly why it deserves extra caution.

A DLT consumer can republish a record back onto the main topic once a team confirms whatever originally caused the failure has actually been fixed.

![The underlying issue confirmed fixed while the DLT consumer republishes the record to orders and the record flows through the main listener again with a risk of looping straight back to orders.DLT if the same bug is still present](../images/kafka-a-to-z-dlt-consumer/1791096045055-141254682.png)

*This path carries a real risk worth watching closely. Republishing a record whose underlying bug was never actually fixed simply sends it straight back through the whole chain to land right back here again.*

A transient failure that already succeeded once its backing dependency recovered is a much safer candidate for automatic reprocessing than one caused by bad data that will fail identically every time. The kafka_dlt-exception-fqcn header gives a handler exactly the signal it needs to make this distinction without guessing.

Even a confirmed-safe reprocessing path benefits from a rate limit so a sudden burst of dead lettered records does not immediately flood the main topic all at once. Spacing reprocessing out over time gives a team room to notice a growing problem before every record gets pushed back through the pipeline simultaneously.

---

## 4. DltHandler Versus A Plain Listener

Neither option is universally better. The choice usually comes down to how an organization prefers to own this kind of responsibility whether close to the original listener or inside a shared team.

A team can skip @DltHandler entirely and instead write an ordinary @KafkaListener pointed directly at the dead letter topic's name.

![DltHandler living inside the same class as its paired RetryableTopic listener versus a plain KafkaListener on the DLT topic living flexibly in a separate service](../images/kafka-a-to-z-dlt-consumer/1791096045235-574331936.png)

*The plain listener approach suits a team wanting dead letter handling centralized in a dedicated service rather than scattered across every listener's own class.*

---

## 5. Manual Acknowledgment

This single rule explains why a crashed DLT consumer never silently loses a record it was in the middle of handling. The unacknowledged record simply waits.

Manual acknowledgement's rules apply here exactly as they do on any other listener. A DLT handler should only acknowledge once its chosen action has actually completed successfully.

An unacknowledged dead lettered record simply gets redelivered to the DLT handler again and this is a reasonable safety net as long as the handler's actions are themselves idempotent.

---

## 6. A Human Review Workflow

A workflow like this does not need to be elaborate to be useful. A simple internal page listing open records with a resolve button already covers most real needs.

Many teams pair a simple DLT consumer with a lightweight internal tool letting a support engineer browse failed records and read the attached failure headers and decide manually whether to reprocess or permanently dismiss each one.

This human-in-the-loop pattern avoids the risk of blind automatic reprocessing while still giving a team a clear repeatable path for actually resolving dead lettered records rather than letting them pile up forever.

A DLT consumer configured for batch consumption can group many dead lettered records together and this often suits a periodic review process better than reacting to each failure the instant it arrives.

---

## 7. Permissions

It is easy to overlook this detail until a deployment fails because the DLT consumer tries to write somewhere it was never actually granted access to.

Since a DLT consumer may need to republish records back onto the main topic it needs write access there in addition to read access on the dead letter topic itself.

A team provisioning access for this consumer should grant exactly the permissions its chosen actions actually require rather than defaulting to broad access across every topic in the cluster.

---

## 8. Testing It

Testing a DLT handler this way is often faster to write than testing the full chain leading up to it since no retry attempts need to actually run first.

A test can publish a record directly onto a dead letter topic and verify the DLT handler's chosen action actually ran without needing to trigger the entire upstream retry chain first.

This isolated testing style confirms the handler's own logic independently of whether the retry mechanism leading up to it is working correctly.

---

## 9. The Order Event Example

Watching this one order's path through the handler shows exactly how the three actions this topic covers can sit together inside a single method without conflicting.

Picking the order event example back up handleOrderEvent's paired @DltHandler method now logs the malformed order and alerts on call and stores it in a review table for a human to inspect later.

![A DltHandler method receiving the malformed order and logging structured details and alerting on call and storing it in a review table for a human to inspect](../images/kafka-a-to-z-dlt-consumer/1791096045324-751638826.png)

*A support engineer can later open that review table and read exactly why the order failed through the attached headers Dead Letter Topic already described before deciding whether reprocessing makes sense.*

---

## 10. Documenting And Monitoring

Both of these habits share the same goal. Make the invisible visible before it quietly turns into a real problem nobody noticed early enough to fix cheaply.

A short comment near the DltHandler method describing exactly which actions it takes and why saves the next engineer from guessing whether a given record will actually get reprocessed or just logged.

A DLT consumer that stops running entirely is easy to miss since the main listener keeps processing normally and nothing on the happy path signals that failures are now piling up unattended. A dedicated health check tied specifically to this consumer's own activity catches that blind spot early.

---

## 11. Common Mistakes

Copying a DLT handler from one listener to another without actually checking whether its reprocessing logic fits the new listener's own risk profile is another trap worth watching for.

Treating this handler as a one time setup task rather than code that deserves the same ongoing attention as the main listener leaves it stale as the system around it changes.

Writing a log-only DLT handler and assuming that alone constitutes proper failure handling leaves dead lettered records effectively unmanaged in practice.

Granting a DLT consumer broad write access across many topics rather than exactly what its actions need widens the blast radius of any bug inside that handler itself.

Automatically republishing every dead lettered record back to the main topic without confirming the underlying issue is fixed risks an endless loop between the two topics.

Forgetting idempotency inside a DLT handler's own actions can cause duplicate alerts or duplicate database rows if a record gets redelivered to the handler more than once. A handler that tries to do too much inside one method also quickly becomes hard to reason about so splitting distinct actions into small clearly named helper methods pays off.

---

## 12. Where This Fits

Thinking of this Module as a pipeline helps. The retry chain tries to fix things automatically first. This topic covers the step that finally brings a human or a deliberate decision back into the loop.

Dead Letter Topic described where a record ends up. DLT consumer is what finally gives that record a path forward. Recovery strategies comes next and covers broader patterns for deciding what that path should actually look like.

---

## 13. Quick Recap

A well built DLT consumer turns a pile of silent failures into a short list a team can actually work through with confidence.

A DLT consumer reads from the dead letter topic through either @DltHandler paired with its listener or a plain @KafkaListener pointed at the topic directly.

Logging and alerting and storing for review and reprocessing through republishing are the main patterns. Reprocessing specifically carries a real loop risk if the underlying issue was never actually fixed.

A DLT consumer is effectively the last line of defense for a record that failed every earlier safeguard in this Module. Treating it with the same care as the main listener itself is what actually makes that defense real.

---

## 14. Common Questions

#### 1. Can a single class contain multiple DltHandler methods for different listeners

Yes as long as each DltHandler method is paired correctly with its own RetryableTopic listener inside the same class.

#### 2. Does a DLT consumer need its own separate group.id

Typically yes since it runs as its own listener container with its own consistent group identity separate from the main listener.

#### 3. Can a DLT consumer trigger a completely different downstream system

Yes a DLT handler can call any downstream system it needs to including creating a support ticket instead of or alongside reprocessing the record.

#### 4. Does DLT consumer logic need to be reviewed as carefully as the main listener

Yes since it is the last safety net left. A bug here means an actually failed record has nowhere else left to go.

#### 5. Is there a risk in letting a DLT consumer run with high concurrency

Generally low since dead letter volume is usually small though a handler performing heavy external calls should still be sized thoughtfully like any other listener.

#### 6. Does reprocessing through republishing preserve the original record's key

Yes a DLT consumer republishing a record typically keeps the original key intact so any downstream partitioning behaves exactly as it would have the first time.

#### 7. Does a DLT handler need to live in the same Spring bean as its paired listener

Yes @DltHandler specifically expects to live in the same class as the RetryableTopic listener it pairs with. A plain KafkaListener approach has no such restriction.

#### 8. Can a DLT consumer write its review table entries to the same database the main listener uses

Yes there is no requirement for a separate database though some teams prefer isolating failure data for independent access control and retention policies.

#### 9. Should a DLT consumer log every record it receives even when taking a more substantial action too

Yes a log line costs almost nothing and gives a searchable trail even when the more substantial action is the one that actually resolves things.

---

DLT consumer gives a dead lettered record an actual path forward instead of leaving it sitting unreviewed. Recovery strategies now covers the broader patterns for deciding what that path should look like.

Everything this Module has built so far ends up pointing at one simple idea. A failure should always have somewhere to go and someone who eventually sees it.

Keep the handler simple and the permissions tight and the acknowledgment honest. Those three habits alone prevent most of the real problems teams actually run into here.

