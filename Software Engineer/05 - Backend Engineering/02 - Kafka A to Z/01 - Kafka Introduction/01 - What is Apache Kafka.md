# What is Apache Kafka

*Kafka A to Z › Kafka Introduction*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-1-kafka-introduction/kafka-a-to-z-what-is-apache-kafka

Before you write a single line of code the picture in your head needs to be correct. This topic builds that picture from the ground up and it does not skip the parts most guides rush past.

![Four systems named Website Search Fraud Check and Recommendations all connected directly to each other forming a tangle of six separate point to point pipes](../images/kafka-a-to-z-what-is-apache-kafka/1788723534206-46639028.png)

*Four systems needing to reach each other directly already means six separate pipes. Add a fifth system and it jumps to ten.*

---

## 1. Before Kafka There Was A Mess

Picture a mid sized company somewhere around 2010. It runs a website. It runs a mobile app. It runs a search system. It runs a fraud check on every login. It runs a recommendation engine on the home page. Every one of these systems needs to know what the others are doing in something close to real time.

The website needs to tell the fraud system that a user just logged in from a new country. The recommendation engine needs to know what a user clicked five seconds ago. The search system needs fresh data or it keeps showing results nobody wants anymore.

So an engineer does the obvious thing. They write a small script that pulls rows out of the website database and pushes them into the fraud system database. Then a different engineer does the same thing for search. Then another one for recommendations.

Within a year there are dozens of these point to point pipes running between systems. Nobody remembers exactly which pipe feeds which service anymore. When one database changes its structure three unrelated teams find out because their pipe quietly breaks in production.

This is not a made up story. It is close to exactly what happened inside LinkedIn before Kafka was built there around 2010 and 2011. The engineering team counted their point to point connections and stopped counting once the number got embarrassing.

Every new system added to a company multiplies the number of pipes needed instead of adding just one clean connection. Ten systems that all need to reach each other can easily need close to a hundred separate pipes once you work out the math.

Fixing one broken pipe at two in the morning never fixes the real problem underneath it. What the company actually needed was one shared place where an event gets written once and read by anyone who needs it without a brand new custom pipe every time.

That exact gap is what Kafka was built to close. Not a database. Not a queue built for one task at a time. A shared record of everything happening across a business that any team can read from the moment they need it.

---

## 2. What Kafka Actually Is

Strip away every buzzword and Kafka is a system that lets one part of your software drop off a message and lets many other parts of your software pick that message up whenever they happen to be ready.

The part dropping off a message is called a **producer**. The parts picking it up are called **consumers**. Kafka sits in the middle and its entire job is to hold that message safely until someone comes looking for it.

What sets Kafka apart from a plain message board is that dropping off a message does not remove it once one reader sees it. Ten separate teams can each read the same message on their own schedule and none of them ever get in each other's way.

Kafka also does not throw a message away right after delivering it. It keeps messages around for a set stretch of time so a brand new reader that starts up next month can still walk back through everything that happened last week.

Under the hood Kafka is really just a very well built append only log. New data lands at the end. Nothing in the middle ever gets edited. That one design choice is behind most of the speed and most of the reliability Kafka is known for.

An append only log sounds almost too plain to be the backbone running behind companies like Netflix Uber and LinkedIn. But plain and carefully built things tend to outlast clever and complicated ones. Kafka is a good example of that.

Once you accept that Kafka is at heart a log everything else about it starts falling into place. Every unfamiliar term you meet later exists only to answer one question. How do we split this log up store it safely and let many readers move through it at their own pace.

Keep that single sentence close as you read the rest of this topic. Kafka is a shared log. Producers add to it. Consumers walk through it. Everything else you will learn is just detail sitting on top of that one idea.

> 💡 **A small piece of trivia worth knowing**
> 
> The software is named after the writer Franz Kafka. One of its original authors has said the name was chosen simply because the system was built for writing and a tool for writing seemed like a fitting place to borrow a writer's name from. There is no deeper meaning buried in it so do not go looking for one.

### 2.1 The Mailroom Picture

> 💡 **Picture This**
> 
> Here is an image that tends to stick. Picture a large office building running one central mailroom instead of every department keeping its own private courier.
> 
> When the sales team wants to send something to finance they do not walk down the hall and hand it over in person. They drop it in the slot labeled for finance. Finance checks that slot whenever they are ready and takes what is waiting.
> 
> Now say three other departments also want a copy of what sales just sent. Instead of sales making three extra trips they simply label the same package for a shared shelf. Marketing legal and finance can each walk past that shelf and take their own copy without touching anyone else's work.
> 
> The mailroom does not care how fast finance reads its mail. It does not care if legal is out for two weeks straight. The package sits on the shelf waiting patiently. When legal finally returns they pick up reading from exactly where they stopped.
> 
> That shelf is a **topic**. The department dropping off the package is a **producer**. The departments picking things up are **consumers**. The mailroom staff keeping every shelf organized and labeled correctly plays the part of a Kafka **broker**.

![Sales drops a package onto a shared shelf which marketing legal and finance each pick up their own copy from independently](../images/kafka-a-to-z-what-is-apache-kafka/1788724018459-574753051.png)

*The mailroom picture mapped onto Kafka. Sales never talks to the other departments directly. Everyone only ever deals with the shelf in the middle.*

No analogy about a distributed system is ever perfect and this one is no exception. But it gets one thing exactly right. The sender and the receiver never speak to each other directly. They only ever speak to the mailroom sitting between them.

That single layer of indirection is what let LinkedIn move from a hundred fragile point to point pipes down to one shared system that any new team could plug into on their very first day of work.

Keep this mailroom picture close by. Every term in the next section maps onto something you just read about here.

---

## 3. The Words You Need First

Six words carry almost the entire weight of Kafka. Learn these properly now and every later topic in this series moves twice as fast.

- Producer
- Topic
- Partition
- Broker
- Consumer Group
- Offset

### 3.1 Producer

A producer is any piece of code that sends data into Kafka. It might be a web server logging every page view. It might be a payment service logging every transaction. It might be a sensor on a factory floor logging a temperature reading once a second.

A producer does not know or care who will eventually read its message. It does not sit around waiting for a consumer to confirm they saw it. It writes the message and moves straight on to its next task.

This small detail carries a large effect. Because a producer never waits on a consumer a slow reader downstream can never slow a producer down. The two sides stay fully separated from each other and that separation is deliberate.

### 3.2 Topic

A topic is the named shelf from the mailroom story. It is the category a message belongs to. Common topic names inside a real company might be orders or page views or payment events.

A producer always writes into a specific topic and a consumer always reads from a specific topic. Nobody writes into empty space and nobody reads without already knowing what they are looking for.

You can think of a topic almost like a table name in a database except what lives inside is an ordered stream of events rather than rows you go back and update in place.

### 3.3 Partition

Here is where Kafka starts pulling away from a simple message board. A topic is not stored as one single file sitting on one single machine. It is split into pieces called partitions.

Splitting a topic into partitions is exactly what lets Kafka scale. A topic with six partitions can have those six pieces spread across three machines with two on each. That means six separate readers could pull from that topic all at the same moment.

Every message inside one partition keeps its order forever. Message four always sits after message three inside that same partition. But Kafka makes no promise at all about order between two different partitions.

This tradeoff catches a lot of newcomers off guard. If you need strict order across an entire topic you either accept a single partition or you design your message keys so related events always land in the same one.

### 3.4 Broker And Cluster

A broker is one Kafka server. It stores some of the partitions belonging to some of the topics and it answers requests from producers and consumers looking for that data.

A cluster is simply a group of brokers working together as one system. A small cluster might run on three machines. A large company might run clusters with well over a hundred brokers handling trillions of messages a day.

No single broker holds an entire busy topic by itself. Partitions get spread across the cluster so no one machine turns into a bottleneck and no one machine becomes a single point of failure for the whole system.

Every partition also has exactly one broker acting as its **leader** at any given moment. The leader is the only broker that accepts reads and writes for that partition directly.

Every other broker holding a copy of that same partition is called a **follower**. A follower's only job is to keep copying whatever the leader writes so it stays ready to step in the moment it is needed.

If a leader broker crashes or drops off the network the cluster promotes an up to date follower into the leader role within seconds. Producers and consumers get pointed to the new leader automatically without an engineer touching a config file by hand.

![A producer and a consumer both talk to the leader broker for a partition while two follower brokers continuously copy the leader's data](../images/kafka-a-to-z-what-is-apache-kafka/1788723535080-602621382.png)

*The producer and the consumer only ever deal with the leader. The followers exist purely to take over if the leader goes down.*

### 3.5 Consumer And Consumer Group

A consumer reads messages from a topic. A consumer group is a set of consumers working together as one team to read that topic rather than each reading everything entirely on their own.

Kafka splits a topic's partitions evenly across the consumers sitting inside one group. A topic with six partitions and a group of three consumers ends with each consumer handling two partitions.

This is exactly how Kafka lets you scale reading speed. Add another consumer to the group and Kafka rebalances the partitions across everyone automatically as long as there are still enough partitions to hand out.

Two separate consumer groups reading the same topic never interfere with one another. A fraud detection group and an analytics group can both read every single message in a topic independently and at completely different speeds.

![Before and after diagram: one consumer owns all three partitions, then a second consumer joins the group and Kafka rebalances one partition onto it](../images/kafka-a-to-z-what-is-apache-kafka/1788723535190-993832056.png)

*Adding a consumer to the group does not need any manual reassignment. Kafka rebalances the partitions across whoever is currently in the group.*

### 3.6 Offset

An offset is just a position number. It marks exactly how far into a partition a consumer has read. Offset zero is the very first message ever written and the number climbs by one with every new message that follows.

A consumer saves its offset back to Kafka after it finishes handling a batch of messages. This is called committing the offset and it is how a consumer remembers where it left off after a restart or a crash.

Because the offset lives outside the message itself a consumer can rewind. Push the offset back to zero and that consumer will read through the entire history of the partition again from the very start.

Almost no simple queue can offer this ability to rewind. Once a normal queue hands off a message it is usually gone for good. Kafka leaves the message sitting exactly where it is and only moves a pointer forward as you read through it.

![A single partition shown as five numbered messages from offset 0 to offset 4, with a consumer's committed offset pointer sitting at offset 3](../images/kafka-a-to-z-what-is-apache-kafka/1788723534984-924015877.png)

*The offset is just a pointer into the partition. Everything after it is unread work waiting for the consumer to catch up.*

---

## 4. Following One Message Start To Finish

All of that vocabulary stays a little abstract until you watch one real message move through the whole system. So let's trace exactly what happens when an online store records a single order.

**Step one.** A checkout service finishes processing a payment and builds a small piece of data describing the order. It includes the order id the customer id the items and the total price.

**Step two.** The checkout service acting as a producer sends that order into a topic named orders. It picks a key for the message such as the customer id so that every order from the same customer lands in the same partition.

**Step three.** Kafka takes that key runs it through a hashing function and decides which of the topic's partitions the message belongs in. Say the topic has four partitions and this particular message lands in partition two.

**Step four.** The broker acting as leader for partition two appends the message to the end of that partition's log and hands it the next available offset. The broker then copies the same data over to its follower brokers.

**Step five.** Once enough followers confirm they hold the data the broker sends an acknowledgment back to the checkout service. The checkout service now knows for certain the order will survive even if a machine fails a second later.

**Step six.** Somewhere else in the company a shipping service runs as a consumer inside its own group. It has been polling partition two on a loop asking Kafka for anything new since its last known offset.

**Step seven.** Kafka hands the shipping service the new order. The service reads it starts preparing the shipment and once it finishes it commits offset three back to Kafka meaning everything through message three has now been handled.

**Step eight.** Meanwhile a completely separate analytics service sitting in a different consumer group is also reading partition two on its own schedule. Maybe it only checks in once every ten minutes to batch process orders for a dashboard.

Notice what did not happen anywhere across these eight steps. The checkout service never once had to know a shipping service or an analytics service even existed. It wrote one message into one topic and walked away.

There is one more honest detail worth adding here. If the shipping service crashes right after reading the order but before committing offset three Kafka will hand that same message to another consumer in the group once it notices the crash. This means a message can occasionally be processed more than once and building your consumers to handle that safely is a real skill you will pick up later in this series.

![Kafka architecture diagram: a producer writes an order event into a two partition topic, read independently by two consumer groups](../images/kafka-a-to-z-what-is-apache-kafka/1788723534520-934371405.png)

*One order flows from a single producer into a two partition topic. Consumer group A and consumer group B both read every partition on their own independent schedule.*

Notice that partitions zero and one each feed into both consumer groups without either group waiting on the other. That separation is a large part of why Kafka can absorb heavy traffic without buckling under it.

![Sequence diagram: a producer appends a message to a broker partition, the broker acknowledges the write, then a consumer polls, receives, and commits the offset](../images/kafka-a-to-z-what-is-apache-kafka/1788723534787-977652683.png)

*The exact conversation behind steps four through seven. Kafka's promise to the producer and its delivery to the consumer are two separate conversations sharing one log.*

Notice the acknowledgment step happens before the consumer is even involved in the story. A producer writing successfully and a consumer reading successfully are two separate concerns that just happen to meet inside the same partition.

---

## 5. Why Kafka Writes Everything To Disk

Most engineers assume anything fast has to live entirely in memory. Kafka breaks that assumption on purpose and writes every single message straight to disk before doing anything else with it.

This sounds slow until you learn how Kafka actually writes to disk. It never jumps around to random locations. It only appends to the end of a file which is one of the fastest operations any disk can carry out whether it spins or runs on flash.

Kafka also leans hard on the operating system's own page cache instead of building a separate caching layer of its own. Recently written data tends to stay available in memory automatically without Kafka needing any special caching logic at all.

Because messages sit safely on disk a broker can restart after a crash and lose nothing. Compare that to a purely in memory system where a crash at the wrong second can erase everything that had not been saved yet.

There is a second benefit that surprises people even more than the speed does. Since the data lives on disk instead of vanishing after delivery a brand new consumer built next year can still read data written last month as long as retention allows it.

Retention simply means how long Kafka agrees to hold a message before clearing it out to free space. A team might set retention to seven days on one topic and keep another topic around forever depending on what that data gets used for.

---

## 6. Kafka Next To A Traditional Queue

If you have used something like RabbitMQ or a classic job queue you already understand half of Kafka. The other half is exactly where the two systems genuinely part ways.

A traditional queue is built around a task getting done exactly once. A worker grabs a job the queue marks it as taken and once the worker finishes that job disappears from the queue for good.

Kafka does not think in terms of tasks that get removed. It thinks in terms of a log that many independent readers move through at their own pace. Deleting a message the moment it gets read would break every other consumer group still working through it behind them.

This makes Kafka a poor fit for something like a printer queue where you genuinely want one worker to grab a job and have it vanish once printed. A classic queue is simply the better tool for that specific job.

![Side by side comparison: a traditional queue where the message disappears once one worker reads it, next to a Kafka topic where the same log is read independently by two separate consumer groups](../images/kafka-a-to-z-what-is-apache-kafka/1788723535329-548662532.png)

*A traditional queue removes a message the moment it is read. A Kafka topic keeps it around so more than one reader can go through it on their own schedule.*

Kafka becomes the clear winner the moment more than one system needs to react to the same event. A single order that needs to trigger shipping a fraud check and an analytics update all at once is exactly the shape of problem Kafka was built to solve.

There is also an honest scale difference worth naming. A traditional queue can start to struggle once you push millions of messages a second through it. Kafka was designed from day one with that kind of volume treated as the normal case rather than the extreme one.

Neither system beats the other in every situation. Choosing between them comes down to one real question. Does exactly one worker need to consume this message and remove it or does this event need to reach many independent readers moving through it on their own schedule.

---

## 7. Where This Actually Gets Used

LinkedIn built Kafka to track activity across its own site things like profile views connection requests and news feed updates all flowing through one shared system instead of a hundred custom pipes.

Netflix uses Kafka to move information about what you are watching toward systems that adjust video quality track your viewing history and feed the recommendation engine sitting on your home screen.

Uber uses Kafka to move location and trip data between the rider app the driver app pricing systems and the dashboards that let the company watch what is happening across an entire city in real time.

Banks and payment companies stream every transaction through Kafka to fraud detection systems within milliseconds of a card being swiped rather than waiting on a nightly batch job to flag anything suspicious the next morning.

Even outside big tech a smaller company might use Kafka just to connect its checkout system to its inventory system and its email service so one purchase updates stock and sends a receipt without three separate custom pipes holding it together.

The thread running through every one of these examples is the same one from the very start of this topic. One event needs to reach more than one place and Kafka is the shared shelf that makes this possible without a custom pipe for every pair of systems involved.

---

## 8. What Kafka Is Not Great At

Kafka is not a database in the way you are probably used to. You cannot easily ask it to find every order over fifty dollars placed last Tuesday the way you would with a normal query against a database table.

Kafka is also not the right tool for a single request expecting an instant answer such as a webpage asking whether a username is available right now. That kind of request and response pattern belongs to a regular API and not a log.

Running Kafka well takes real operational effort. Someone on your team needs to understand partitions replication and monitoring or a cluster that looks fine on day one can quietly turn into a mess by day one hundred.

For a small side project sending a handful of messages a day Kafka is usually more machinery than the problem actually calls for. A simple queue or even a plain database table can solve the same problem with far less setup involved.

None of this makes Kafka a poor system. It simply means Kafka was built to solve a specific kind of problem extremely well and reaching for it outside that problem tends to create more work than it ever saves.

---

## 9. Quick Answers To The First Questions

#### 1. Is Kafka a database

Not in the traditional sense. It stores data durably the way a database does but it is built around reading through an ordered stream rather than looking up rows through a flexible query.

#### 2. Is Kafka a message queue

It behaves like one on the surface but a normal queue removes a message once it is consumed while Kafka keeps it in place so many different readers can each move through it on their own.

#### 3. Do messages disappear the instant they get read

No. A message stays inside its partition until its retention period runs out no matter how many consumers have already read it.

#### 4. Can two consumers in the same group read the same partition at once

No. Kafka assigns each partition to exactly one consumer within a group at any given time specifically to avoid that kind of duplicate work.

#### 5. What happens if a consumer crashes mid message

Since the offset only gets committed after processing finishes the message gets handed to another consumer in the group once Kafka notices the crash through a missed heartbeat.

---

**Key Takeaways**

- Kafka is a shared append only log. Producers write to it and consumers read through it at their own pace without ever speaking to the producer directly.
- A topic is a named category of events. A partition is a slice of that topic holding strict order internally. A broker is one server in a cluster storing some of those partitions.
- A consumer group lets many consumers split the work of reading a topic while a separate consumer group can read that exact same topic entirely on its own.
- An offset marks how far a consumer has read and because Kafka keeps data on disk instead of deleting it after delivery a consumer can always rewind and replay history.
- Kafka shines when one event needs to reach many independent systems at high volume. It is the wrong tool for a single instant request or a job that must vanish the moment one worker finishes it.
- Hold onto the mailroom picture from earlier. Every term you learned here maps onto something inside that mailroom and it will make every future topic in this series click faster.

