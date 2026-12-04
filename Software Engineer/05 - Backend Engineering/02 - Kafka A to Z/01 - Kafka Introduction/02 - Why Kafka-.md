# Why Kafka?

*Kafka A to Z › Kafka Introduction*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-1-kafka-introduction/kafka-a-to-z-why-kafka

The last topic showed you what Kafka is built out of. This one is about something different. It is about why a team staring at a real problem would reach for Kafka specifically instead of the ten other tools sitting on the shelf next to it.

This is not the topic that compares Kafka line by line against RabbitMQ or a plain database. Those comparisons come later in this series once you have more vocabulary to make them fair. This topic stays at a higher level. It asks what Kafka is actually good at and why that same answer keeps showing up across completely unrelated companies.

Five reasons keep coming up whenever an engineer explains why they picked Kafka. None of them sound flashy on their own. Stacked together they explain why Kafka ended up running underneath so much of the internet.

Read through all five before deciding whether any of them apply to a problem you actually have. A tool earning its reputation for good reasons is not the same thing as a tool being the right fit for everything.

---

## 1. It Swallows Huge Volume Without Slowing Down

Most messaging tools were built around the idea of one message moving through one pipe. That works fine until the volume climbs past what one pipe can carry. At that point the pipe becomes the ceiling on how fast your whole business can move.

Kafka sidesteps this by never treating a topic as one pipe in the first place. A topic is already split into partitions and each partition can be written to and read from independently. Add more partitions spread across more brokers and the total throughput climbs almost in a straight line.

This is not a small effect at the scale real companies operate at. LinkedIn has talked publicly about moving trillions of messages through Kafka every single day. Netflix and Uber report similar numbers. No single pipe design could carry that kind of traffic no matter how well it was built.

![A single pipe hitting a throughput ceiling next to six Kafka partitions working in parallel](../images/kafka-a-to-z-why-kafka/1788724407935-240301674.png)

*One pipe has a ceiling no matter how well you build it. Six partitions working at once simply do not.*

The practical takeaway is simple even if the engineering behind it is not. When someone says a system needs to handle a huge and growing amount of traffic Kafka is usually one of the first names that comes up precisely because this problem was solved into its foundation rather than bolted on later.

### 1.1 A Number Worth Sitting With

A trillion messages a day sounds abstract until you break it down. Spread evenly across twenty four hours that works out to well over ten million messages every single second sustained around the clock without a break for maintenance windows or quiet nights.

A single well tuned traditional queue on a single machine realistically tops out somewhere in the tens of thousands of messages a second before it starts falling behind. That gap between tens of thousands and ten million is not a gap you close by tuning harder. It is a gap you close by changing the shape of the system entirely.

This is the number that explains why companies operating at that scale never seriously debate whether to shard their own custom queue instead of adopting Kafka. The math simply does not work out in favor of building it yourself.

---

## 2. It Remembers Long After The Message Was Delivered

You already know from the last topic that Kafka keeps messages on disk instead of deleting them right after delivery. This topic is about why that single decision turns out to matter so much in practice.

Picture a company that wants to launch a brand new search feature. The feature needs to understand every product a customer has ever viewed going back months. If the old messaging system had already thrown that history away there would be no way to build the feature without waiting months for fresh data to accumulate all over again.

Because Kafka keeps the full history sitting in the log a new consumer can simply start reading from the very beginning and rebuild months of understanding in an afternoon. This is sometimes called backfilling and it is one of the most quietly powerful things Kafka offers.

![A ninety day partition log where a live consumer reads today's events while a brand new search index reads from day one](../images/kafka-a-to-z-why-kafka/1788724408304-587453231.png)

*The live consumer and the brand new consumer read the exact same log. One just started reading from further back.*

The same ability shows up during incidents. If a bug shipped last week corrupted some calculation an engineer can replay the exact same messages from that week through a fixed version of the code and see precisely what should have happened instead. Very few systems let you rerun the past this cleanly.

### 2.1 Backfilling A New Feature

Go back to that search feature for a moment because it is worth walking through what the alternative actually looks like. Without a replayable log the team has exactly two options and neither one is pleasant.

Option one is to wait. Turn on logging today and come back in three months once enough fresh history has piled up naturally. Option two is to run a risky one time export straight out of a production database that was never designed to be queried this way hoping it does not slow down the very systems customers are using right now.

With Kafka already holding the history neither option is necessary. The new consumer just points itself at offset zero and reads through months of real events at whatever pace the new service can handle. This is exactly how backfilling actually gets done inside companies that already run Kafka rather than a hypothetical.

### 2.2 Replaying Through A Bug Fix

The incident scenario deserves the same level of detail. Say a pricing bug shipped on a Monday and nobody notices until Friday. By then thousands of orders have gone through the broken calculation and finance wants to know exactly which ones and by how much.

An engineer checks out the fixed version of the code points it at Monday's offset in the orders topic and replays five days of real orders through it. The output is not a guess or a sample. It is the exact correct number for every single affected order because the exact same events that caused the problem are still sitting right there in the log.

Some teams call this shadow replay. Others just call it Tuesday. Either way it depends entirely on the log never having thrown those events away in the first place.

---

## 3. It Decouples Every Team From Every Other Team

Volume and history explain a lot of Kafka's technical appeal. This next reason explains a lot of its organizational appeal and it is often the one that actually convinces a company to adopt it.

Without a shared event log every new team that wants to react to an event has to ask the team that produces it for a direct integration. The producing team now has to test against every consumer before they can safely change anything. Ship a new field and three unrelated teams might quietly break.

With Kafka in the middle the producing team writes to a topic once and never needs to know who is listening. A new team can start consuming that topic tomorrow without a single conversation with the team that writes to it. Removing a consumer is just as painless since the producer never depended on it existing.

![Four services fully wired to each other before Kafka compared to the same four services all connected through one Kafka topic after Kafka](../images/kafka-a-to-z-why-kafka/1788724408435-330821752.png)

*Before Kafka every service had to know about every other service. After Kafka every service only has to know about the topic.*

This is why the pitch for Kafka inside a growing company is rarely just about speed. It is just as often about letting ten different teams move independently without a single shared meeting to coordinate every change.

### 3.1 What This Looks Like Day To Day

Picture a fraud team that just got funded to start watching every transaction the company processes. Before Kafka their first task is a round of meetings with the checkout team to agree on an API contract a rate limit and a deployment schedule that does not step on anyone else's release.

After Kafka their first task is subscribing to a topic that already exists. The checkout team never even needs to know the fraud team exists let alone schedule anything around them. Six months later if the fraud team's whole approach changes they can rewrite their consumer from scratch without a single conversation on the other side.

The same independence runs in the other direction. The checkout team can add a new field to every order event ship it on their own schedule and never worry about breaking a consumer they have never met. Consumers that care about the new field will notice it. The ones that do not simply ignore it.

---

## 4. It Scales By Adding Machines Not By Getting Clever

Plenty of systems can technically handle more load if an engineer is willing to spend weeks tuning them. Kafka's answer to more load is usually far less dramatic. You add another broker and spread the partitions across it.

This is called horizontal scaling and it stands in contrast to vertical scaling where you buy a bigger and more expensive single machine until you eventually run out of bigger machines to buy. Kafka was designed around the assumption that horizontal scaling is the only kind that actually holds up long term.

![A single broker growing into three brokers and then into ten or more brokers as traffic increases over time](../images/kafka-a-to-z-why-kafka/1788724408563-415426214.png)

*The same topic and the same application code keep working as brokers get added. Nothing about the design has to change.*

A small team can start with a single broker running on a laptop and years later be running the same topic across dozens of machines without rewriting a single line of the code that writes to it or reads from it. Very few pieces of infrastructure age that gracefully.

### 4.1 Horizontal Versus Vertical

Vertical scaling means buying a bigger machine every time the current one struggles. It works for a while and it is simple to reason about but it runs into a hard ceiling. Eventually there is no bigger machine left to buy and the ones that exist cost far more per unit of extra capacity than the last upgrade did.

Horizontal scaling sidesteps the ceiling entirely by never depending on any single machine being powerful enough on its own. A cluster of ten ordinary machines working together can absorb far more load than one extraordinary machine costs to buy and the tenth machine costs roughly the same as the first one did.

Kafka was built with this assumption from day one rather than having it added later. That is a meaningfully different design decision than a system that was originally built to run on one machine and had clustering bolted on afterward.

---

## 5. It Becomes The Shared Nervous System Of A Company

Put the first four reasons together and something bigger starts to happen inside a company. Kafka stops being one tool among many and starts becoming the place where a business's most important events all pass through on their way to everywhere they are needed.

A single order event might need to trigger a shipping label a fraud check a recommendation update an analytics dashboard refresh and a search index update all at the same time. Without a shared event log that is five separate direct integrations to build and maintain. With Kafka it is five teams reading the same topic.

![One orders event at the center connected out to shipping fraud detection recommendations analytics search and accounting](../images/kafka-a-to-z-why-kafka/1788724408651-377447291.png)

*One event written once. Six completely different systems react to it without ever talking to each other directly.*

This is the shape almost every large tech company eventually converges on. Not because Kafka is magic but because once a business has more than a handful of systems reacting to the same events a shared log stops being a nice to have and starts being the only design that does not collapse under its own coordination cost.

### 5.1 A Day In The Life Of One Event

It helps to watch this play out on a single order rather than talk about it in the abstract. A customer clicks buy at nine in the morning and the checkout service writes one order event into the orders topic.

By nine oh one the shipping service has read that same event and printed a label. At almost the exact same moment the fraud detection service has read it too and scored the transaction for risk without waiting on shipping to finish anything.

The recommendation engine reads it a little later and quietly updates what it thinks this customer might want to buy next. The analytics pipeline picks it up on its own ten minute batch schedule and folds it into a dashboard an executive will glance at that afternoon.

The accounting system reads it whenever it next runs and books the revenue. None of these five systems waited for each other. None of them even know the others exist. They all just read the same one event off the same one topic in their own time.

That is the whole idea in miniature. One write. Five completely independent reactions. Zero coordination required between any of them.

---

## 6. Why Kafka Is Sometimes The Wrong Answer

Everything above is a real and well earned reputation. It is also exactly the kind of reputation that gets a tool reached for when it is not actually needed. Being honest about that here will save you real pain later.

If a project sends a handful of messages a day and only ever needs one worker to handle each one Kafka brings partitions replication and monitoring that nobody asked for and nobody has time to operate properly. A simple queue or even a database table will solve the same problem in an afternoon.

> **A caution worth repeating**
> 
> Reaching for Kafka because it is well known rather than because the problem actually needs it is common enough that engineers have a name for the general pattern. Resume driven development builds systems shaped by what looks good to have used rather than what the problem in front of you actually calls for. Kafka earns its place on hard problems. It does not need to earn a place everywhere.

The honest test is not whether Kafka could technically handle your problem. Kafka can handle almost anything given enough machines. The real test is whether your team can operate a distributed log day after day and whether the volume history decoupling or scale you actually have justifies that ongoing cost.

A common version of this mistake looks like a three person startup standing up a full Kafka cluster in their first month because a blog post from a company one thousand times their size made it sound essential. Six months later most of their engineering time is going into keeping brokers healthy instead of building the product that was supposed to justify all of it.

### 6.1 A Quick Gut Check Before You Reach For It

None of these questions have a passing or failing score attached to them. They are just the honest checklist worth running through before a team commits to operating a distributed log for the next several years.

- Is the volume actually growing past what a single queue or a database table can comfortably carry
- Does more than one team need to react to the same event independently
- Would replaying history actually solve a real problem you already have
- Does someone on the team have the time and the appetite to operate Kafka day to day

A yes to most of these is a strong signal. A no to most of them is not a failure. It usually just means the honest answer for right now is a simpler tool and that Kafka can wait until the shape of the problem actually changes.

---

## 7. Quick Answers To The First Questions

#### 1. Is Kafka always the right choice for messaging

No. It is the right choice once volume history decoupling or scale become real constraints. Below that line a simpler tool usually serves you better with far less operational weight.

#### 2. Does more throughput automatically mean Kafka is faster than a queue

Not for a single message. A traditional queue can often deliver one message with lower latency. Kafka wins once you are moving a large and growing volume of messages rather than a handful.

#### 3. Can a small startup use Kafka from day one

Technically yes but it is rarely the best use of a small team's time. Most startups are better served waiting until volume history or decoupling actually become a felt problem before taking on the operational cost.

#### 4. Does replaying old messages cost anything extra

Reading a message never removes it so replaying history costs nothing beyond the normal cost of reading. The only limit is how long your retention setting keeps that history around before clearing it out.

#### 5. What happens if nobody consumes a topic for a long time

Nothing breaks. Messages simply sit in the log until retention expires them. A consumer that shows up later just starts reading from wherever it left off or from the beginning if it has never read before.

#### 6. How is Kafka different from a database

A database is built to answer questions about the current state of your data through flexible queries. Kafka is built around an ordered stream of events that many independent readers move through at their own pace. Some teams end up using both side by side rather than picking one over the other.

#### 7. Do I need Kafka if my current message queue is working fine

If it is genuinely working fine there is no rush. The honest signal to watch for is a queue that is starting to struggle under volume or a growing list of teams that all need their own copy of the same events. Neither of those problems means you failed to plan ahead. They just mean the shape of the problem has changed.

#### 8. Is Kafka only useful for huge companies

The famous examples are huge companies because that is where the numbers get dramatic enough to make headlines. The underlying reasons volume history decoupling and scale show up at far smaller sizes too. What matters is whether your problem has that shape not how many employees your company has.

#### 9. Does adopting Kafka mean giving up on simpler tools entirely

No. Most real companies run Kafka next to a database and often next to a simpler queue for the handful of cases that genuinely fit that shape better. Adopting Kafka is not an all or nothing decision for your whole architecture. It is a decision about which specific problems it is the right fit for.

The next topic in this series moves from why teams choose Kafka into the concrete places it actually gets used inside a real system. Keep the five reasons from this topic close by since every one of those use cases traces back to one or more of them.

---

That is five real reasons a caution worth taking seriously and a checklist to run through before deciding either way.

Everything else in this series builds on top of these same five ideas so it is worth genuinely understanding why each one matters rather than memorizing the list.

**Key Takeaways**

- Kafka handles huge volume because a topic is already split into partitions that can be written to and read from in parallel.
- Kafka keeps history on disk instead of deleting it after delivery so a new consumer can replay months of the past in an afternoon.
- Kafka decouples every team from every other team because a producer only needs to know about the topic and never about who is consuming it.
- Kafka scales by adding machines rather than by squeezing more out of one machine.
- Put together these reasons turn Kafka into a shared nervous system that a company's most important events flow through.
- None of this makes Kafka the right answer by default. It earns its place on real volume real history or real decoupling needs.

