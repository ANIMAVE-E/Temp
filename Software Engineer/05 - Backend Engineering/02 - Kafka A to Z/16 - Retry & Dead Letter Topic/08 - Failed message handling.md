# Failed message handling

*Kafka A to Z › Retry & Dead Letter Topic*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-16-retry-dead-letter-topic/kafka-a-to-z-failed-message-handling

Failed message handling closes Module 16 by tying Retry concept through Recovery strategies into one practical process a team can actually run. What does the whole journey look like from start to finish.

This topic does not introduce anything brand new. It arranges everything this Module already built into one shape a team can actually follow during a real incident.

A message fails and moves through the retry topic chain. If every attempt there runs out it lands on a dead letter topic. A DLT consumer picks it up and finally resolves it through whichever recovery strategy actually fits.

This is the eighth and final topic in Module 16. Message Delivery Semantics opens Module 17 right after this and shifts focus from handling failure toward guaranteeing delivery in the first place.

---

## 1. The Full Journey

A team reading this Module one topic at a time might lose sight of how the pieces connect. Laying them end to end here is meant to fix exactly that.

Nothing in this picture is new. Every arrow in the diagram below points to a mechanism already covered earlier in this Module in its own dedicated topic.

Seeing every piece from this Module laid out in sequence makes the whole system's shape far easier to hold in your head at once.

![A message failing and moving through the retry topic chain and landing on the dead letter topic and reaching a DLT consumer before finally getting resolved or escalated through a recovery strategy](../images/kafka-a-to-z-failed-message-handling/1791061955360-147769844.png)

*Every piece in this chain was its own topic across this Module. Seeing them connected end to end is what makes the design intent behind each one click into place.*

---

## 2. Classifying A Failure

Exception type tells a team whether a failure is likely to succeed on a retry or a replay at all. Business criticality tells a team how much effort that failure actually deserves.

A dead lettered record should be classified along two dimensions before any strategy gets applied to it at all.

![A dead lettered record classified first by exception type and then by business criticality before a strategy from Recovery strategies actually gets picked](../images/kafka-a-to-z-failed-message-handling/1791061960580-463996306.png)

*Skipping this step and jumping straight to an action is exactly the mistake Recovery strategies already warned against. Classification is what makes the strategy choice deliberate instead of accidental.*

> 💡 **Think**
> 
> A team skips classification entirely and applies the same strategy to every dead lettered record. What risk does this create.

Low stakes failures get the same costly manual review as critical ones. Or critical failures get silently skipped alongside harmless validation errors. Either direction wastes effort or loses something that mattered.

---

## 3. The Five Step Process

None of these five steps is complicated on its own. Detection often happens through an alert. Classification reads a header. Verification checks a downstream effect actually took place.

Detect it. Classify it. Apply a strategy. Verify the outcome. Document what happened. Five simple steps cover the bulk of real failed message handling work.

![Detecting the failure then classifying by type and criticality then applying the matching strategy then verifying the outcome and finally documenting and closing out](../images/kafka-a-to-z-failed-message-handling/1791061960813-709156501.png)

*This shape repeats no matter which specific strategy gets applied at step three. The surrounding process stays the same even as that one middle step changes case by case.*

---

## 4. Tracking Time To Resolution

Time to acknowledge measures how fast a human or an automated step first touches a failed record. Time to resolve measures how long it takes from there to a real final outcome.

Watching both numbers separately matters since a fast acknowledgment followed by a slow resolution still leaves a record stuck for a long time overall.

Measuring how long a dead lettered record takes to reach a resolved state gives a team a real signal for whether the whole process is working.

![A record landing on the dead letter topic while time to acknowledge gets tracked and time to resolve gets tracked and both get measured against a team's own SLA target](../images/kafka-a-to-z-failed-message-handling/1791061961399-866299882.png)

*A record sitting unresolved for weeks is a strong signal the process itself needs attention apart from whether any single failure was handled correctly.*

Two numbers matter most here. Time to resolution and dead letter volume by listener. Together they show how fast failures get handled and whether that volume is growing or shrinking over time. Adding more metrics beyond these two often adds noise before it adds real insight.

---

## 5. Building A Runbook

The goal of a runbook is not perfection. A rough page that answers the main questions during a real incident beats a polished document nobody finishes reading in time.

A team should review and update a runbook after every incident it actually gets used in. A runbook that never changes is usually a sign nobody is really using it.

Writing the five step process down as an actual runbook with examples from real past incidents turns an abstract idea into something a new team member can follow without rediscovering it from scratch.

A runbook can start as one page naming a listener and its common failure modes and which strategy applies to each one. Elaborate tooling can come later once the simple version proves useful. Referencing this Module's actual mechanics such as the kafka_dlt-exception-fqcn header or the DltHandler pairing grounds the process in real tools a team already has.

---

## 6. Automating And Scaling

A good rule of thumb is to automate anything where a wrong automated decision is easy to spot and cheap to undo. A human should stay in the loop anywhere a wrong decision is hard to reverse.

A shared dashboard also helps a team spot a pattern across listeners that would be invisible if each team only watched its own small slice of the system.

Detection and classification are often fully automatable since both rely on information already attached to a record through headers. Verification and documentation sometimes need a human touch depending on the strategy applied.

A team should automate as much of this process as is safe while keeping a human in the loop wherever a decision carries real consequences. An application with many listeners benefits from one shared process and one shared dashboard rather than each listener inventing its own approach.

---

## 7. Learning From Incidents

A blameless review focuses on the process rather than the person. The goal is never to find who to blame. The goal is to find the gap in the process that let the incident grow as large as it did.

A short write up covering what happened and what changed afterward is often enough. It does not need to be long to be useful.

When a dead letter backlog grows large enough to count as a real incident a short blameless review afterward usually surfaces gaps in classification or strategy choice nobody noticed while things were calm.

Feeding those findings back into the runbook keeps the process improving over time. Walking a new engineer through one real past record end to end from its original failure to its resolution also teaches this Module's ideas far better than documentation alone.

A quarterly review of dead letter trends across every listener often surfaces a slow growing problem that no single incident would have flagged. It is also a good moment to check whether each listener's chosen strategy still fits how its traffic and stakes have changed.

---

## 8. The Order Event Example

This order's story has run since Module 11. Watching it finally reach a documented resolution here closes a thread this course has carried across dozens of topics.

Picking the order event example back up for the final time a failed order now travels the complete path this Module has built from the original failure all the way to a documented resolution.

![An order failing processing then retrying through the orders-retry chain then landing on orders.DLT then getting classified and routed by the DltHandler and finally reaching a resolved state with its outcome documented](../images/kafka-a-to-z-failed-message-handling/1791061961600-504894723.png)

*This one order's journey touches Retry handling's attempts and Backoff's delay shape and Retry topics' chain and Dead Letter Topic's headers and DLT consumer's actions and Recovery strategies' decision framework all in one place.*

---

## 9. Common Mistakes

Writing a runbook once and never looking at it again is another common pattern. A runbook earns its keep only if someone keeps it current as the system around it changes.

Building excellent retry and dead letter mechanics while leaving the human process around them undefined wastes most of the value this Module's technical pieces provide.

Expecting a brand new team member to understand this process from a single conversation with no written record to check later sets that person up to repeat mistakes already solved once before.

Skipping a blameless review after a real backlog throws away a cheap chance to improve things for next time. Measuring only whether a record eventually got resolved without measuring how long that took hides a slowly degrading process behind a misleadingly clean success rate.

Treating this as a one time setup task rather than an ongoing practice leaves the process stale as traffic and stakes change. A failure traced back to a shared upstream dependency also often needs coordination across teams rather than one team chasing it alone. Flagging that early during classification saves real wasted effort.

---

## 10. Where This Fits

Looking back across the whole Module it becomes clear that every single topic fed directly into this closing one. Nothing was covered for its own sake.

This Module built every piece needed to handle a failure gracefully from the first retry attempt through a documented resolution. Every piece across Module 16 exists for one reason. A failure should never simply vanish without anyone knowing it happened.

Message Delivery Semantics opens Module 17 right after this by shifting focus toward preventing certain failures from mattering in the first place.

---

## 11. Quick Recap

The whole process boils down to one sentence. Find the failure and understand it and act on it and confirm the action worked and write down what happened.

Failed message handling ties Retry concept through Recovery strategies into one repeatable five step process. Detect it. Classify it. Apply a strategy. Verify it. Document it.

Tracking time to resolution and building a real runbook turns this from an abstract idea into something a team can actually run day after day.

---

## 12. Module 16 Complete

Every topic here answered a different piece of one question. What should actually happen once something goes wrong. Together they form a complete answer.

Retry concept introduced non blocking retry as a different mechanism from Module 15's blocking approach. Fixed backoff and Exponential backoff covered the delay strategies. Retry topics tied them into a deployable configuration.

Dead Letter Topic and DLT consumer covered where a record ends up and how a team acts on it. Recovery strategies widened the toolbox beyond simple logging. This topic closed the loop with a practical process spanning all of it. Nine topics in Module 15 built the foundation and eight topics here turned it into a repeatable process worth carrying forward.

---

## 13. Common Questions

#### 1. Does every application need the full five step process

Not necessarily a heavy one. A low stakes application might collapse several steps together while a business critical one benefits from treating each step on its own.

#### 2. Does this process apply to blocking retry from Module 15 too

Yes. The same detect-classify-apply-verify-document shape works whether a record reached its recovery point through blocking or non blocking retry.

#### 3. Should time to resolution targets be the same for every listener

No. A listener handling critical payment data usually deserves a tighter target than one handling low stakes internal logging.

#### 4. Does automating classification remove the need for human review

No. Automated classification only decides which strategy applies. Some strategies such as manual review still need an actual human at the final step.

#### 5. Can a team start with just logging and add more later

Yes. Starting simple and adding structure as volume and stakes grow is a perfectly reasonable path rather than building the full process too early.

#### 6. Should a team build custom tooling or use off the shelf options

Either can work. Many teams start with simple internal scripts and only build dedicated tooling once dead letter volume actually justifies it.

#### 7. Who should own this process for a given listener

Whoever owns that listener's business logic. They understand its failure modes best and should drive both the strategy choice and the runbook content.

#### 8. Does this process ever stop changing once it is set up

No. It should keep evolving through blameless reviews and periodic checks as traffic and business stakes shift over time.

#### 9. Is a dashboard required to run this process well

No but it helps a lot. A dashboard turns a process that lives only in people's heads into something anyone on the team can check at a glance.

#### 10. Can this whole process run across a company with many independent teams

Yes as long as every team agrees on a shared set of conventions such as header names and naming patterns so the pieces still line up across teams.

---

Failed message handling turns everything Module 16 built into one process a team can run consistently every time something fails. Message Delivery Semantics now shifts focus toward the delivery guarantees that shape how often failure happens at all.

The next Module picks up right where this one leaves off and asks a sharper question. Instead of handling every failure well can some failures be prevented from mattering at all.

Hold onto the five step process from this topic. It will resurface in spirit even after the vocabulary of this course shifts toward delivery guarantees next.

