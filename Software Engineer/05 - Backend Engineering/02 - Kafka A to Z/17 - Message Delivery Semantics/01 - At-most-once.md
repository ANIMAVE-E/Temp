# At-most-once

*Kafka A to Z › Message Delivery Semantics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-17-message-delivery-semantics/kafka-a-to-z-at-most-once

What is at-most-once delivery. It is the first of three delivery guarantees every Kafka application ends up choosing between whether a team names that choice out loud or not.

This Module builds directly on the retry and recovery work the last two Modules already covered. Everything there assumed delivery was already settled. This Module is where that assumption finally gets examined.

A message gets delivered zero times or exactly one time and never more than once. The rule is simple. Avoiding duplicates comes first even if that occasionally means a message disappears entirely.

At-least-once covers the opposite trade right after this topic and favors never losing a message over the rare chance of seeing one twice.

---

## 1. The Three Guarantees

None of the three guarantees is correct on its own. Each one simply protects against a different failure and a team picks the one that matches what actually matters for a specific piece of data.

Every Kafka application lands on one of three delivery guarantees depending on exactly when an offset gets committed relative to when processing actually happens.

![At-most-once promising zero or one delivery and never more while At-least-once promises one or more deliveries and never fewer and Exactly-once promises exactly one logical effect](../images/kafka-a-to-z-at-most-once/1791061165744-551499400.png)

*This Module covers all three in turn. At-most-once is the simplest to set up and also the easiest one to pick by accident without realizing the trade being made.*

---

## 2. How It Works

The order of two steps decides everything here. A consumer can commit the offset first and process second or process first and commit second. At-most-once always picks the first order.

A consumer commits its offset immediately after polling a record and before that record's actual processing even begins.

![A consumer polling a record and committing the offset immediately and beginning processing then losing the record for good if a crash happens before processing finishes](../images/kafka-a-to-z-at-most-once/1791061166146-277765060.png)

*Once that offset is committed Kafka treats the record as delivered. A crash right after the commit but before processing finishes means the record is gone since nothing will ever send it again.*

> 💡 **Think**
> 
> A consumer commits offset 500 and then crashes before handling that record at all. What happens to it when the consumer restarts.

Nothing happens to it. The consumer resumes from offset 501 since Kafka already marked 500 as done. The record at offset 500 simply never gets processed.

One common path into this behavior is auto commit. When enable.auto.commit is true with a short interval offsets move forward on a timer no matter whether processing actually finished. A team relying on this setting without realizing the trade often only discovers it after a real crash leaves a visible gap in the data.

---

## 3. Producer Side Too

A producer only takes on this risk when retries are turned off or acks is set to zero. With retries and a stronger acks setting the producer behaves closer to at-least-once instead. The next topic covers that case.

A producer configured with acks set to zero fires a message without waiting for any confirmation the broker received it. This is the same trade showing up on the sending side instead of the reading side.

![A producer sending with acks zero and never waiting for broker confirmation so a silent write failure means the message never arrives and the producer never finds out](../images/kafka-a-to-z-at-most-once/1791061166297-960482985.png)

*Producer configuration already covered acks back in Module 6 and Module 10. This connects that earlier setting directly to the guarantee it actually produces.*

A listener on the consumer side can also end up with this guarantee entirely on its own while the producer feeding it uses a completely different setting. Each hop in a pipeline should be thought about on its own rather than assuming one guarantee applies everywhere.

---

## 4. Partitions And Rebalancing

This isolation is a real benefit at scale. A single struggling partition under this guarantee stays contained to the instance that owns it rather than threatening the whole application.

Each partition tracks its own committed offset on its own. A crash on one consumer instance only risks the specific partitions that instance happened to own at the time.

Other partitions handled by other instances keep running normally and carry no risk from a crash happening somewhere else in the group.

A partition rebalance does not add any new risk either. An offset that was already committed stays committed no matter which instance ends up owning that partition afterward. The real risk still sits in the same place it always did: the gap between commit and processing.

---

## 5. Compared With Manual Acknowledgment

A team debugging an unexpected loss or an unexpected duplicate should check this one detail first. Nine times out of ten the surprise traces back to exactly when the commit happens.

Manual acknowledgement already showed the opposite order. Acknowledging only after processing finishes removes this exact loss risk and accepts the chance of a duplicate instead.

Looking at both approaches side by side makes the trade concrete rather than abstract. The two setups differ by nothing more than when the commit happens relative to processing.

---

## 6. When To Use It

A simple question settles most cases quickly. If this one record vanished tomorrow with nobody noticing until a customer complained would that be a serious problem. A yes points away from this guarantee entirely.

This guarantee fits cases where an occasional missed message costs far less than the effort of guaranteeing it never happens and where a duplicate would actually cause real trouble.

A metrics pipeline sampling periodic health signals is a common fit. Losing one sample out of thousands barely matters while a duplicate could skew an average in a way nobody wants.

It fits poorly anywhere a single record has a real business cost such as a financial transaction or an order confirmation. That distinction is exactly what Data loss covers later in this Module in far more depth.

---

## 7. The SMS Example

The example is kept simple on purpose. The same shape applies just as well to a shipping update or a low priority push notification anywhere a missed message barely registers.

Picking a fresh example for this Module an SMS notification service sending routine alerts is a natural fit for this guarantee since a rare missed text rarely causes real harm.

![An SMS notification event polled with its offset committed right away then the send attempted and the SMS lost with no retry if the consumer crashes before sending](../images/kafka-a-to-z-at-most-once/1791061166484-672146102.png)

*A missed routine alert is a minor inconvenience at worst. The team behind this service accepts that small risk on purpose and never has to worry about sending the same alert twice.*

---

## 8. Spotting A Silent Loss

This matters because there is no log line and no stack trace to search for. Silent loss only shows up as a gap and a gap is easy to miss unless a team is already looking for one.

A lost record under this guarantee produces no error and no exception so a team needs a different signal entirely to notice anything went wrong.

Comparing an upstream count of events sent against a downstream count of events actually processed is a common way to catch this kind of silent gap before it turns into a real business problem.

---

## 9. Testing It

An integration test using a real test broker gives the clearest answer here. A unit test alone cannot see the actual commit timing the way a running consumer against a real broker can.

The test should assert something specific. The consumer restarts cleanly and the next record it processes is the one right after the committed offset and never the one that was lost.

A test can force a consumer crash right after a commit but before processing and confirm the record truly never comes back on restart.

This kind of test proves the real guarantee a configuration produces rather than trusting documentation alone since a small misconfiguration can quietly shift a team toward a different guarantee without anyone noticing.

---

## 10. Common Mistakes

A fourth mistake worth naming is copying this guarantee from one listener to another without checking whether the new listener's data carries the same low stakes as the original one did.

A fifth pattern worth watching is a team that treats every listener the same way instead of judging each one on its own data and its own real cost of loss.

Landing on this guarantee by accident through a default auto commit setting rather than a deliberate decision is probably the single most common mistake teams make here.

Relying only on memory for why a guarantee was chosen instead of writing it down leaves that reasoning at risk of disappearing the moment the original engineer moves on.

Assuming an occasional lost message is always fine without checking the real cost of that loss can turn a small convenience into a real incident later.

A useful habit before picking this guarantee is a short checklist. Confirm the real cost of a lost record is actually low. Confirm a duplicate would actually cause harm. Write the decision down so nobody mistakes it for an oversight. Revisit the choice later if the listener starts handling higher stakes data than it did at the start.

---

## 11. Where This Fits

Every topic that follows in this Module stands on this same simple question. Which matters more for a specific piece of data: never losing it or never seeing it twice.

Every Module before this one quietly assumed some delivery guarantee without ever naming it. This Module makes that choice deliberate and starts here with the simplest and most permissive option.

At-least-once comes next and flips the priority entirely by trading an occasional duplicate for a promise that nothing is lost.

---

## 12. Quick Recap

The whole guarantee comes down to one ordering choice. Commit before processing means an occasional record can vanish without a trace.

At-most-once delivers a message zero or one time and never more. It is typically achieved by committing an offset before processing finishes or by a producer using acks zero.

This guarantee fits workloads where an occasional loss is cheap and a duplicate would actually hurt. It fits poorly anywhere losing even one record has a real business cost.

---

## 13. Common Questions

#### 1. Is this the default behavior in Spring Kafka

Not by default. Spring Kafka's defaults lean toward safer behavior though a misconfigured auto commit setting can still drift a listener toward this guarantee.

#### 2. Can one application mix this guarantee with a different one

Yes. Each listener configures its own acknowledgment behavior on its own so different listeners can use different guarantees side by side.

#### 3. Does this guarantee affect how a topic's retention is set

No. Retention controls how long a broker keeps a record around. This guarantee only controls what happens to a record once a consumer actually reads it.

#### 4. Is there a middle ground between the three guarantees

Not really. A listener always lands on one of the three based on its actual commit timing though the practical risk of any one guarantee can be tuned smaller or larger.

#### 5. Should a brand new listener default to this guarantee

Not usually. At-least-once is the safer starting point for most new listeners while this guarantee stays reserved for data a team has already confirmed is cheap to lose.

#### 6. Does this guarantee mean a message is always lost

No. Most of the time nothing goes wrong and the message is delivered exactly once. The guarantee only describes the rare case where a crash lands at exactly the wrong moment.

#### 7. Does retry handling from earlier modules help here

Rarely in a meaningful way since retrying after an offset is already committed does not actually recover a lost record under this guarantee.

#### 8. Can monitoring alone catch every case of silent loss

Not perfectly. Count comparisons catch aggregate gaps well but may miss a single isolated loss lost inside normal timing noise.

#### 9. Is there a way to shrink the risk without switching guarantees

Yes. Shortening the gap between commit and processing as much as practically possible narrows the exact window where a crash could cause a loss.

#### 10. Does running more consumer instances change the risk per record

No. The risk for a given record still depends only on the commit-before-process timing on whichever instance happens to own that partition.

#### 11. Can a listener switch to this guarantee later if it was not using it before

Yes but that switch should be made on purpose. It usually means moving the commit earlier relative to processing rather than any deep structural change.

---

At-most-once trades occasional loss for simplicity and a promise against duplicates. At-least-once now covers the opposite priority and guarantees nothing is lost at the cost of an occasional duplicate.

Keep the one ordering choice from this topic in mind going forward. It explains almost everything about which guarantee a listener ends up with.

