# Topic concept

*Kafka A to Z › Kafka Topics*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-4-kafka-topics/kafka-a-to-z-topic-concept

The last two modules covered a topic from the inside. How it is configured. How it is created. How it is described and deleted from a terminal. None of that answers a genuinely harder question. What should actually become a topic in the first place.

This module steps back from mechanics and spends real time on modeling. Getting a topic's shape right at the design stage saves far more pain later than any configuration flag ever could.

None of the ideas here require any new Kafka command or setting. They are entirely about how you think before you ever type kafka-topics.sh --create. That is exactly why this topic reads differently from anything else in this series so far.

---

## 1. What Topic Concept Actually Means Here

Topic concept is the modeling question sitting underneath every topic you will ever create. Not how a topic works but what it should actually represent before you ever run a create command.

In plain terms this topic is about deciding what shape a piece of business data has (an event a command or a state) how wide or narrow a topic's boundary should be and who else needs a say before a shared topic gets built.

---

## 2. Events Commands And State: Three Shapes Of Content

Almost everything a topic ever carries falls into one of three distinct shapes. Mixing them up without realizing it is one of the most common early modeling mistakes.

![An event reading order was placed as a fact that already happened. A command reading please ship this order as a request not yet done. Entity state reading order 42 is now shipped as a current compacted snapshot](../images/kafka-a-to-z-topic-concept/1788866706192-183159628.png)

*Three genuinely different kinds of content. Each one implies a different kind of topic and a different kind of consumer.*

An event describes something that has already happened. It is a fact nobody can take back. An order was placed. A payment was processed. Events are naturally append only and naturally suit the delete cleanup policy from the topic module since old facts simply age out on their own schedule.

A command describes a request for something to happen. It is aimed at exactly one intended recipient rather than broadcast as a fact for anyone to react to. Ship this order is fundamentally different from an order was shipped even though both might mention shipping.

Entity state represents the current condition of something right now. It does not care how it got there. Order 42 is shipped. This shape naturally suits the compact cleanup policy covered in the topic module since only the latest state per key actually matters.

---

## 3. A Topic Versus A Database Table

The very first topic in this entire series drew a light comparison between a topic and a database table. Revisiting that comparison now with real modeling stakes in view reveals something genuinely important.

![A database table where only today's current row survives and history gets overwritten compared to a Kafka topic where every past state still sits there since nothing gets overwritten and only appended](../images/kafka-a-to-z-topic-concept/1788866706328-398160914.png)

*A table optimizes for answering what is true right now. A topic optimizes for answering everything that has ever happened including everything that used to be true.*

A table update quietly destroys the previous value the moment a new one lands. A topic never does this by default. Every past state remains sitting there in the log. This is an entire history a table structurally cannot keep without deliberate extra effort.

That is not a minor technical footnote. It is the single most important reason to reach for a topic instead of a table when a business genuinely cares about how something changed over time and not only what it currently equals.

---

## 4. Choosing Topic Granularity

Deciding how coarse or how fine grained a topic should be is a real design decision with real consequences on both ends. There is no universally correct answer.

![One coarse topic called all events where every consumer has to filter through everything compared to several focused topics like orders created orders shipped and payments processed where each consumer subscribes only to what it actually needs](../images/kafka-a-to-z-topic-concept/1788866705834-867792758.png)

*Coarse topics push filtering work onto every consumer. Fine grained topics push the decision making work onto whoever is designing the topic layout upfront.*

One enormous topic holding every kind of event a business produces sounds appealingly simple until every single consumer has to filter through traffic it does not care about just to find the small slice that actually matters to it.

Many narrowly scoped topics let each consumer subscribe to exactly what it needs with zero filtering. The cost is more topics for a team to actually track and more decisions to make upfront about where a boundary between two topics should sit.

A reasonable rule of thumb draws topic boundaries around genuinely independent business events that different consumers care about differently rather than around whatever happens to be easiest to produce from one piece of application code.

---

## 5. One Topic Many Event Types Versus One Topic Per Event Type

A closely related decision sits one level down from overall granularity. Even within one clear business area should every event type share one topic or should each get its own.

![One topic carrying many event types distinguished by a type field compared to one topic per event type keeping orders created and orders cancelled fully separate](../images/kafka-a-to-z-topic-concept/1788866706382-551315721.png)

*Sharing a topic preserves a strict combined order across event types. Separating them gives cleaner per type retention and access control at the cost of losing that combined ordering.*

Sharing one topic across several related event types keeps a strict combined order across all of them by using a type field inside each message to tell them apart. This matters when the relative sequence between different event types genuinely matters to a consumer.

Separating them into their own topics allows each one its own retention policy its own access permissions and its own partition count tuned independently. The real cost is losing that guaranteed combined ordering across the split topics.

---

## 6. A Topic As A Contract Between Teams

The topic module already flagged that a shared topic is a shared contract. Framing that idea as a deliberate design decision rather than an afterthought discovered the hard way changes how a topic gets designed from day one.

Treating this conversation as a normal expected part of creating any shared topic rather than an optional extra step is what actually makes the difference in practice.

![A checkout team owning and writing to the orders created topic while the shipping team and the analytics team both read from it independently](../images/kafka-a-to-z-topic-concept/1788866706271-621163182.png)

*Designing a topic well means designing it as a contract on purpose. It means thinking about every consumer's needs upfront rather than discovering them one broken integration at a time.*

A well designed topic considers every team likely to consume it before it is ever created and not only the one team producing it. What fields will shipping actually need. What will analytics eventually want to aggregate. Guessing wrong here is expensive to fix later.

> **A topic designed for one narrow consumer rarely stays that way**
> 
> A topic built quickly to satisfy exactly one known consumer's needs tends to attract more consumers over time as other teams discover useful data sitting inside it. Designing with at least a little room for unknown future consumers rather than the absolute minimum needed today tends to age far better than a topic shaped too tightly around one team's original narrow use case.

---

## 7. Event Sourcing: Taking This Idea To Its Logical End

Some systems push the topic as history idea all the way. They treat a topic not as a supplement to a database but as the actual authoritative source of truth itself. This architectural pattern is called event sourcing.

Instead of storing current state directly an event sourced system stores every event that ever happened and rebuilds current state by replaying that entire history. This leans directly on the replay capability the offset topic already described as one of Kafka's real advantages over a traditional queue.

It is a legitimate and powerful pattern for the right problem and a genuinely heavy commitment for the wrong one. It deserves its own careful evaluation rather than being reached for automatically just because Kafka happens to make it technically possible.

For now simply recognizing it as the natural extreme end of everything covered in this topic rather than a separate unrelated idea is enough context to carry forward into the rest of this series.

---

## 8. When A Topic Is The Wrong Modeling Choice

Not everything belongs as a Kafka topic. Recognizing that boundary is just as much a modeling skill as knowing when a topic genuinely fits.

Data that only ever needs a direct point in time lookup by a known key with no meaningful history and no need for more than one consumer is very often better served by an ordinary database than by a topic. This echoes the topic module's own honest limitations section from two modules ago.

A single request expecting an instant synchronous answer is the same request response pattern the very first topic in this entire series ruled out for Kafka. It still does not belong here regardless of how much modeling care goes into it.

Recognizing these boundaries early saves a team from forcing a genuinely bad fit into Kafka purely because it is the tool already in front of them. That is its own quiet but real cost worth avoiding.

---

## 9. Naming As A Modeling Decision Not Just A Label

The topic module already covered naming conventions as a practical mechanical concern. Revisiting it here reframes naming as part of the actual modeling process rather than something to bolt on after the real decisions are made.

A topic named around the event that happened such as orders.created communicates intent far more clearly than one named around the team that happens to own it such as checkout.topic1. That clarity directly shapes how easily other teams can discover and correctly use it later.

A name that clearly states what happened also tends to survive an internal reorganization far better than a name tied to whichever team currently owns it since the underlying business event rarely changes even when team structures do.

---

## 10. A Worked Modeling Exercise

Walking through one realistic scenario end to end shows how every idea in this topic actually gets applied together rather than considered in isolation.

A team building a ride sharing feature needs to track a ride's entire lifecycle. Requested. Driver assigned. Started. Completed. Cancelled. The content type question comes first. These are clearly events. They are facts about what already happened and not commands or pure state snapshots.

The granularity question comes next. Ride lifecycle stages naturally have a meaningful relative order that many consumers care about together. One shared rides.lifecycle topic with a type field per event rather than five separate topics is the more defensible choice here.

The contract question closes the exercise. Before creating anything the team checks with the billing team the driver notification team and analytics about what fields each of them will actually need. This avoids a second painful redesign a few months later.

Only after all three questions have real answers does the team actually run the create topic command from Module 3. That turns a genuinely considered design into a real running topic rather than a guess typed straight into a terminal.

---

## 11. Modeling For Change Over Time

A business rarely stays still. A topic modeled perfectly for today's requirements can find itself awkwardly stretched the moment a genuinely new kind of event needs to fit somewhere.

Designing an event's shape with a few deliberately optional fields rather than the absolute minimum needed right now gives a topic room to accommodate a closely related future event without immediately forcing a whole new topic into existence.

This is a genuine balancing act. Over engineering every topic for hypothetical future needs wastes real effort today. Under engineering every topic for only today's exact needs guarantees a redesign the moment the business evolves even slightly.

A useful practical heuristic is designing generously for changes you can already see coming on a roadmap while resisting the urge to speculate indefinitely about needs nobody has actually described yet.

---

## 12. Borrowing From Domain Driven Design

Teams already familiar with domain driven design will recognize a topic boundary question as strikingly similar to a bounded context boundary question from that discipline. The same instincts largely transfer directly.

A bounded context in that world is a boundary around a consistent self contained model of part of a business. A well drawn topic boundary tends to follow those exact same natural seams since both are really asking the same underlying question about where a business capability genuinely begins and ends.

Teams with no prior exposure to that discipline do not need to study it formally to model topics well. The same practical instinct of drawing boundaries around genuinely independent business concerns rather than convenient technical ones gets you most of the way there on its own.

For teams that do already work with domain driven design treating one topic per bounded context as a strong starting default and deviating only with a real reason is a genuinely productive shortcut worth adopting.

---

## 13. Common Modeling Mistakes

- Mixing events commands and state together in one topic without realizing they are fundamentally different shapes
- Choosing topic granularity based on what is easiest to code today rather than what different consumers will actually need
- Designing a topic only around its first known consumer and never revisiting that design as new consumers appear
- Naming a topic after an internal team or system rather than after the business event it actually represents

Every one of these is cheap to fix on day one and expensive to fix once real consumers already depend on the original flawed shape.

Reviewing this list together as a team before creating any topic meant to carry real long lived business data is a habit worth adopting alongside the pre creation checklist from Module 3.

---

## 14. Quick Answers To The First Questions

#### 1. Can a topic mix events and entity state safely

Technically yes but it usually confuses both the cleanup policy choice and every consumer's mental model. Keeping event streams and entity state snapshots in separate topics is almost always the clearer more maintainable choice.

#### 2. Is there a maximum reasonable number of topics a system should have

There is no fixed number though the list topics topic's sprawl warning applies directly here. The real limit is whether a team can still reasonably explain what each topic represents and not any specific count.

#### 3. Does choosing events over entity state mean giving up on knowing current state entirely

No. Current state can always be derived by replaying or aggregating events. This sometimes lands in a separate compacted topic or an external database built specifically to answer that current state question efficiently.

#### 4. Should every topic be designed with event sourcing in mind

No. Event sourcing is a deliberate heavier architectural commitment suited to specific problems and not a default posture every topic should assume just because Kafka technically supports it.

#### 5. Who should have the final say on a shared topic's design

Ideally whoever owns the business event the topic represents in consultation with its known consumers rather than whichever team happened to need it first and created it without wider input.

#### 6. Does domain driven design knowledge become required to design good topics

No. It offers a useful vocabulary and a body of prior thinking to borrow from. The same practical instincts covered throughout this topic get a team most of the way to well modeled topics without any formal background in that discipline.

#### 7. Should a topic's shape ever be redesigned once real consumers depend on it

Sometimes yes though it is genuinely costly given the topic module's own limits on renaming and reshaping an existing topic. This is exactly why investing real thought at design time is worth so much more than it might initially seem.

#### 8. Is event sourcing required to get real value out of thinking in events

No. A team can adopt an events first mindset for how it designs topics without ever committing to full event sourcing as an architecture. The modeling habit and the architectural pattern are related but genuinely separate decisions.

#### 9. How do you know if a topic boundary was drawn in the wrong place

A common warning sign is consumers repeatedly needing to filter out a large portion of a topic's messages to find what they actually care about. That usually means that topic is really two or more distinct concerns bundled together.

---

**Key Takeaways**

- Events commands and entity state are three genuinely different shapes of content. Recognizing which one you are actually modeling shapes nearly every other decision in this topic.
- A topic's real advantage over a database table is keeping history rather than only current state. That is exactly why time sensitive business questions belong on a topic and simple current lookups often do not.
- Topic granularity is a real tradeoff between pushing filtering work onto every consumer with one coarse topic versus pushing design work upfront with many focused ones.
- A topic is a contract. Designing it with likely future consumers in mind from day one ages far better than designing it narrowly around whoever asked for it first.
- Event sourcing takes the topic as history idea to its logical extreme by treating events as the authoritative source of truth rather than a supplement to a database. It is a deliberate architectural choice and not a default.
- Naming a topic after the business event it represents rather than the team that owns it is itself part of good modeling and not just a mechanical convention.
- A topic boundary question is strikingly similar to a bounded context boundary question from domain driven design. The same practical instinct of drawing lines around genuine business concerns applies whether or not a team knows that discipline formally.
- Consumers repeatedly filtering out most of a topic's traffic to find what they actually need is a reliable warning sign that its boundary was drawn in the wrong place.

