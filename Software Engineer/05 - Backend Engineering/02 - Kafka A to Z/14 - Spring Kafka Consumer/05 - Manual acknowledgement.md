# Manual acknowledgement

*Kafka A to Z › Spring Kafka Consumer*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-14-spring-kafka-consumer/kafka-a-to-z-manual-acknowledgement

Manual acknowledgement lets a listener method decide exactly when to commit an offset rather than trusting the container's own timer. What problem does this actually solve. It closes the gap between a record being received and that record actually being safely processed since those two moments are not always the same.

@KafkaListener's own topic already introduced Acknowledgment as one of several method signature options and enable.auto.commit back in Module 10 already explained why timer based commits carry a real silent skip risk on crash.

This is the fifth topic in Module 14. Batch consumption comes right after this one and applies this exact same acknowledgment control to a whole group of records at once rather than a single one.

---

## 1. auto Versus manual ack-mode

Setting spring.kafka.listener.ack-mode to manual switches away from the container's default timer based commit entirely.

![ack-mode branching into auto where the container commits on a timer and manual where the listener method itself calls acknowledge](../images/kafka-a-to-z-manual-acknowledgement/1789822708411-889913965.png)

*auto mode is the default and matches the enable.auto.commit behavior Module 10 already described. manual mode hands that exact same responsibility over to application code instead.*

A team reaching for manual mode is explicitly choosing precise control over exactly when a record counts as done at the cost of writing a bit more code in every listener method.

---

## 2. Watching A Manual Acknowledgment End To End

Following one record through a manually acknowledged listener method shows exactly where the commit decision actually happens.

![The container invoking a listener method with an Acknowledgment parameter then the method saving an order to a database and getting confirmation back then the method calling acknowledgment.acknowledge then the container committing the offset only at that point](../images/kafka-a-to-z-manual-acknowledgement/1789822708844-213584446.png)

*The offset commit happens strictly after the database save confirms success. If that save had failed the method could simply never call acknowledge at all and leave the offset uncommitted.*

> 💡 **Think**
> 
> A listener method receives an Acknowledgment parameter and successfully finishes all its processing but the code path never actually calls acknowledge.acknowledge anywhere. What happens to that record.

It gets redelivered. Manual mode commits nothing automatically so forgetting to call acknowledge even after successful processing leaves that record uncommitted and eligible for reprocessing later.

---

## 3. What Happens On A Crash Before Acknowledging

A crash occurring after a record was processed but before acknowledge was called leaves that record's offset uncommitted and the next instance to take over that partition reprocesses it.

![A method processing a record then the application crashing before acknowledge gets called then the offset never getting committed then the record getting redelivered on restart](../images/kafka-a-to-z-manual-acknowledgement/1789822708977-593476684.png)

*This is exactly the at least once delivery guarantee Module 10's enable.auto.commit topic already framed. Manual acknowledgment does not remove this possibility and simply narrows the window where it can happen.*

---

## 4. Verifying ack-mode Took Effect

Spring Boot's actuator endpoints already mentioned back in Kafka configuration can confirm which ack-mode a running listener actually resolved to and catch a typo the same way that endpoint already caught other property mistakes.

---

## 5. Negative Acknowledgment With nack

Acknowledgment also exposes a nack method for a listener that wants to explicitly signal failure and trigger a controlled redelivery rather than silently leaving the offset uncommitted.

![Processing failing then checked against whether nack is called instead of acknowledge with yes leading to a redelivery after a configurable sleep and no leaving the offset uncommitted until the next poll cycle](../images/kafka-a-to-z-manual-acknowledgement/1789822709059-135603966.png)

*nack accepts a sleep duration and gives a listener a way to introduce a deliberate pause before that same record gets redelivered rather than retrying immediately in a tight loop.*

---

## 6. A Short Note On Configuring ack-mode

ack-mode is set once per containerFactory at the property level so every listener using that same factory shares the same acknowledgment behavior unless a separate containerFactory is defined specifically for it.

---

## 7. Acknowledging Only After A Successful Side Effect

The whole point of manual acknowledgment is tying the commit to a real outcome such as a database write actually completing rather than to the simple fact that the method was called at all.

A method wrapping its acknowledge call inside a try block and calling it only after a successful save while skipping it entirely on an exception achieves exactly this outcome-based commit behavior.

---

## 8. Manual Acknowledgment And The Container's Poll Loop

Listener container's own poll loop diagram already showed commit as one step in a repeating cycle. Manual acknowledgment simply moves control of that specific step from the container to the method.

Every other part of the loop including polling and dispatching still happens exactly the way the container already manages it without manual acknowledgment changing anything else.

---

## 9. A Realistic Order Event Example

Picking the order event example back up handleOrderEvent now accepts an Acknowledgment parameter and only calls acknowledge after the order has actually been saved to the database.

![handleOrderEvent saving the order to a database then calling acknowledgment.acknowledge with the offset committed only after the save succeeds](../images/kafka-a-to-z-manual-acknowledgement/1789822709177-56419817.png)

*A failed save simply skips the acknowledge call entirely and leaves that exact order event to be redelivered and retried on the next poll rather than silently disappearing.*

---

## 10. A Note On Acknowledgment And Exception Propagation

A listener method that lets an exception propagate out rather than catching it entirely bypasses the acknowledge call by definition since the method never reaches that line of code at all.

This natural behavior often makes explicit try catch logic unnecessary. Simply placing acknowledge as the very last line after every risky operation achieves the same outcome without extra ceremony.

---

## 11. Manual Acknowledgment Across Multiple Partitions

A single container thread handling several partitions manages acknowledgment independently per record regardless of which partition it came from so no special handling is needed just because multiple partitions are involved.

---

## 12. Testing Manual Acknowledgment

The embedded broker testing support Spring Kafka introduction described lets a test simulate a failed save and confirm the offset genuinely stays uncommitted rather than assuming that behavior works correctly.

A mocked Acknowledgment object in a narrower unit test can verify a listener method calls acknowledge exactly once and only along the successful code path.

---

## 13. Manual Acknowledgment And Idempotent Processing

Manual acknowledgment reduces the window for redelivery but never eliminates it entirely so a listener method handling a record with a real side effect should stay idempotent regardless of which acknowledgment mode is configured.

> 💡 **Think**
> 
> A listener saves an order and then crashes before calling acknowledge. On redelivery the exact same save runs again. Does this cause a problem if the save uses the order id as its primary key.

Not usually. An upsert keyed on the order id simply overwrites the same row with the same data the second time and makes the redelivered save harmless rather than creating a duplicate record.

---

## 14. Manual Acknowledgment With Multiple Steps

A listener method performing several distinct actions such as saving an order and then publishing a downstream event needs to decide carefully at which point acknowledging actually makes sense.

Acknowledging only after every step succeeds keeps the strongest guarantee though a team sometimes deliberately accepts a weaker guarantee for a less critical secondary step to avoid blocking the main commit on it.

---

## 15. Comparing Manual Mode To record Ack Mode

Spring Kafka also offers a record ack-mode that commits automatically after each record rather than on a timer and sits between the fully automatic timer based approach and fully manual control.

A team wanting per-record commit timing without writing any explicit acknowledge call can reach for record mode instead of manual mode when that simpler tradeoff fits the situation.

---

## 16. Logging Around Acknowledgment Decisions

Logging both the decision to acknowledge and the decision to skip it gives a team a clear audit trail during an incident investigation and is especially useful when diagnosing unexpected reprocessing.

---

## 17. Manual Acknowledgment In A Batch Aware Container

A container also configured for batch consumption changes how acknowledgment actually behaves since a whole batch rather than a single record becomes the unit being committed.

Batch consumption's own dedicated topic covers exactly this combination and the specific tradeoffs it introduces.

---

## 18. Common Mistakes With Manual Acknowledgment

Calling acknowledge unconditionally at the very top of a method before any real processing happens defeats the entire purpose and behaves no differently than auto mode.

Forgetting to call acknowledge at all after successful processing causes unnecessary redelivery even when nothing actually went wrong.

Calling acknowledge multiple times for the same record in certain error handling paths can produce confusing behavior depending on the exact container configuration in use.

---

## 19. Where This Fits In The Bigger Picture

Listener container's own poll loop diagram already showed commit as one repeating step. Manual acknowledgment is the first topic in this Module to take direct control of that specific step away from the container.

Batch consumption picks up this same thread next and applies the identical idea of deliberate application-controlled commit timing to a whole batch rather than one record at a time.

---

## 20. A Quick Recap

Manual acknowledgment shifts the commit decision from the container's timer to the listener method itself and ties that decision to a genuine outcome like a successful database write. nack adds a way to explicitly signal failure with a controlled delay before redelivery.

Batch consumption comes up next and applies this exact same acknowledgment discipline to a whole batch of records processed together in one invocation.

---

## 21. Common Questions

#### 1. Does Manual Acknowledgment Guarantee Exactly Once Processing

No it still provides an at least once guarantee. A crash between processing and acknowledging can still redeliver a record already fully processed.

#### 2. Can A Batch Of Records Be Partially Acknowledged

Batch consumption's own dedicated topic covers this exact scenario in depth since ordinary manual acknowledgment on a single record does not directly apply to a whole batch.

#### 3. Does Switching To Manual Mode Require Changing The Method Signature

Yes the method needs an Acknowledgment parameter added to actually receive the object it calls acknowledge or nack on.

#### 4. Is Manual Acknowledgment Slower Than Auto Commit

Not meaningfully. The acknowledge call itself is lightweight and any performance difference comes from application logic added around it rather than the mechanism itself.

#### 5. Can nack Be Called After acknowledge Has Already Been Called For The Same Record

No calling nack after acknowledge has no meaningful effect since that offset has already been committed and moved past that point.

#### 6. Does Manual Mode Work The Same Way Across Every Container Concurrency Setting

Yes each concurrent thread manages its own acknowledgment independently regardless of how many threads Listener concurrency's own topic later configures for a given listener.

---

Manual acknowledgment gives a listener method precise control over when a record truly counts as done. Batch consumption extends that same control to a whole group of records handled together.

