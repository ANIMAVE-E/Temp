# Kafka use cases

*Kafka A to Z › Kafka Introduction*

Source: https://algorithmxlr8.io/software-engineer/kafka/kafka-a-to-z/module-1-kafka-introduction/kafka-a-to-z-kafka-use-cases

The last topic covered why teams reach for Kafka in the first place. This one gets concrete. It walks through the actual places Kafka shows up inside real systems so the five reasons from before stop being theory and start being something you can picture.

None of these use cases are made up for this topic. Every one of them is a real pattern running inside real companies right now. Some of them might even be running underneath an app sitting on your phone at this exact moment.

Notice as you read through these that the same shape keeps repeating. One event gets written once and several completely different systems react to it. That is not a coincidence. It is the whole reason this topic exists right after the last one.

Seven examples follow. Read them as seven flavors of the same underlying idea rather than seven unrelated stories.

---

## 1. Website And App Activity Tracking

This is the use case Kafka was originally built for. Every click every page view every search and every scroll on a website is an event and a busy site can generate an enormous number of these events every second.

Before Kafka a company wanting to use this data for search results recommendations and analytics had to build a separate pipe from the website into each of those systems. LinkedIn hit exactly this wall which is part of why Kafka exists at all.

![User clicks and page views flowing into an activity topic which feeds a search index a recommendation engine and an analytics dashboard](../images/kafka-a-to-z-kafka-use-cases/1788757409566-161377415.png)

*One stream of clicks. Three completely different systems learning from it at the same time.*

With Kafka in the middle the website writes one activity event and search recommendations and analytics all read the same stream independently. Add a fourth system next year and the website never needs to change at all.

### 1.1 What LinkedIn Actually Faced

The engineers who built Kafka were not solving a hypothetical. LinkedIn's own systems had grown into dozens of custom point to point pipes just to move activity data around and every new pipe made the next change riskier than the last.

Once activity tracking moved onto Kafka a new consumer could be added by writing a small piece of code that read an existing topic. No pipe had to be built or torn down and no other team had to be looped in first.

---

## 2. Log Aggregation Across Hundreds Of Services

A modern company rarely runs one big application. It runs dozens or hundreds of small services and every one of them produces log lines describing what it is doing and what might be going wrong.

Collecting those logs onto one central dashboard used to mean either logging into dozens of machines by hand or running a fragile custom script that broke every time a new service got added.

![Four separate services all writing into one logs topic which a log processor reads to build one central dashboard](../images/kafka-a-to-z-kafka-use-cases/1788757410028-525043041.png)

*Every service writes to the same logs topic the same way. Adding service number five hundred changes nothing about how the pipeline works.*

Kafka turns this into the same producer and consumer pattern you already know. Every service writes its logs to one shared topic and a log processing tool reads that topic to build the dashboard engineers actually search through during an incident.

### 2.1 Why This Matters At Three In The Morning

When something breaks at three in the morning the engineer on call does not have time to check fifty different machines one at a time. A single searchable stream of every log line from every service turns a frantic multi hour hunt into a five minute search.

---

## 3. Real Time Fraud Detection

Every card swipe and every online payment is an event that needs to be evaluated for risk within a few hundred milliseconds. Wait too long and a fraudulent purchase goes through before anyone can stop it.

Banks and payment companies stream every transaction through Kafka the moment it happens. A scoring service reads that stream and decides in real time whether a purchase looks normal or worth flagging for review.

![A card transaction flowing into a transactions topic read by a real time risk scoring service which either approves the purchase or flags it for review](../images/kafka-a-to-z-kafka-use-cases/1788757410147-311507449.png)

*The scoring decision happens in the same moment the transaction is written. There is no overnight batch job waiting to catch fraud the next day.*

The same event can also feed a completely separate analytics team studying spending patterns and a compliance team building the audit trail regulators require. None of those three consumers slow each other down.

### 3.1 The Cost Of Being Too Slow

A fraud check that takes ten minutes instead of two hundred milliseconds is not a fraud check at all. The purchase has already gone through by the time the answer comes back and the money may already be gone.

This is exactly why fraud detection leans so heavily on Kafka's throughput story from the last topic. The scoring service needs to keep pace with every transaction the business processes without ever becoming the bottleneck that slows checkout down for honest customers.

---

## 4. E-Commerce Orders And Inventory

An online store checkout is one of the clearest examples of Kafka's shared nervous system idea from the last topic. A single order needs to reach shipping inventory fraud checks and customer notifications almost simultaneously.

Inventory in particular depends on getting this right. If two customers buy the last unit of a popular item at nearly the same moment the inventory system needs to see both order events in a strict and reliable order to avoid selling something that no longer exists.

### 4.1 What Happens During A Big Sale

During a major sale event order volume can spike to many times its normal rate within minutes. Because Kafka scales by adding partitions and brokers rather than by clever tuning a store's engineering team can absorb that spike by adding capacity ahead of time rather than praying the old system holds.

---

## 5. Ride Sharing And Live Location

A ride sharing driver's phone sends a location update every few seconds. Multiplied across tens of thousands of drivers in one city that is an enormous continuous stream of tiny events that several systems all need at once.

![A driver app location ping flowing into a location topic read by a matching engine a surge pricing service and the rider app map](../images/kafka-a-to-z-kafka-use-cases/1788757410214-373476456.png)

*The same location ping powers matching pricing and the map you see on your phone all from one stream.*

The matching engine reads that stream to find the closest available driver. The pricing engine reads the same stream to decide whether demand in an area justifies surge pricing. The rider's own app reads it too just to draw the moving car on the map. Three very different jobs pulling from one shared stream of events.

---

## 6. Video Streaming And Recommendations

Every time you press play pause or skip on a streaming service that action is an event. Multiplied across millions of viewers that becomes one of the largest event streams any company operates.

That stream feeds several systems that never talk to each other directly. One system adjusts video quality based on how many people are straining a region's network right now. Another studies viewing patterns to decide what to recommend next. A third simply counts views for royalty payments to the people who made the show.

None of these three systems were necessarily built by the same team or even built at the same time. Kafka is what lets a completely new team build a fourth system next year that reads the exact same viewing events without asking anyone's permission.

### 6.1 One Stream Three Unrelated Teams

It is worth pausing on how rarely the video quality team the recommendation team and the royalty accounting team would ever sit in the same meeting. Their goals do not overlap and their code bases do not overlap either.

The only thing connecting them is the topic. None of them needed to negotiate a shared API or agree on a release schedule. They simply agreed on what a playback event looks like and built independently from there.

---

## 7. Messaging Between Backend Services

Not every use case is customer facing. A huge amount of Kafka traffic inside a typical company is simply one backend service telling another backend service that something happened without either one calling the other directly over an API.

Picture an account service that needs to notify a billing service an email service and an analytics service every time a new user signs up. A direct API call to three separate services means the signup request has to wait on all three finishing plus it means the account service breaks if any one of them is briefly down.

Publishing one signup event to Kafka instead means the account service finishes its job immediately. Billing email and analytics each pick up the event whenever they are ready and a brief outage in one of them never blocks a new user from signing up.

This pattern shows up so often that it has its own name. Event driven microservices are simply services that talk to each other primarily through a shared event log like Kafka rather than through direct calls to one another. A later topic in this series goes much deeper into this exact pattern.

Even teams that never touch a customer facing feature end up depending on this pattern daily since so much of a company's internal plumbing quietly runs through the same kind of event.

---

## 8. IoT And Sensor Data At Scale

A factory floor a fleet of delivery trucks or a smart building can easily have thousands of sensors each reporting a small reading every few seconds. Temperature vibration location and battery level all become a constant stream of tiny events.

![Thousands of sensors feeding a telemetry topic read by both an anomaly detector and a live dashboard](../images/kafka-a-to-z-kafka-use-cases/1788757410285-632422530.png)

*One sensor reading is nothing on its own. A stream of millions of them is what makes real time anomaly detection possible.*

An anomaly detection service reads that stream looking for a reading that suddenly looks wrong such as a machine vibrating far outside its normal range. A separate dashboard reads the exact same stream just to show a live operations view to a human watching the floor.

Sensor data also benefits enormously from the replay ability covered in the last topic. A new predictive maintenance model trained next year can replay a full year of sensor history to learn from failures that already happened long before that model existed.

### 8.1 Why A Single Database Struggles Here

A traditional database can technically store sensor readings but it was never built to accept a continuous flood of small writes from thousands of independent sources while also serving a live dashboard and a machine learning pipeline at the same time.

Kafka separates the writing from the reading entirely. Sensors only ever write. Every consumer reading that data does so completely independently of the sensors and of each other which is exactly the separation a database was not designed to provide at this volume.

---

## 9. Event Sourcing And Audit Trails

Some systems go a step further and treat the event log itself as the primary record of truth rather than just a pipe carrying data between other systems. This pattern is called event sourcing.

Instead of storing only the current balance of a bank account for example the system stores every deposit and withdrawal as its own event. The current balance is simply calculated by replaying every event from the beginning whenever it is needed.

> **Why this appeals to regulated industries**
> 
> Banks insurance companies and healthcare systems often need to prove exactly what happened and when for years after the fact. An event sourced system built on Kafka already has that full history sitting in the log rather than needing a separate audit system bolted on afterward.

Event sourcing is a deeper pattern than this introductory topic needs to cover fully. It gets its own dedicated attention later in this series once you have more of the underlying vocabulary in place.

For now the important idea to hold onto is simpler. Once you already have a durable ordered log sitting underneath your system treating that log as the actual record of truth is a natural next step rather than a strange one.

Notice too that this is the same durability idea from the last topic showing up again here in a slightly different costume.

---

## 10. The Common Thread Across All Of These

Seven very different industries and seven very different problems just walked past. A website an incident dashboard a bank a store a rideshare app a streaming service and a factory floor.

Every single one of them reduced to the same shape. Something happens once. It gets written to Kafka once. Multiple independent systems read it at their own pace without ever needing to know about each other.

That repetition is not this topic running out of new ideas. It is the actual reason Kafka spread across so many unrelated industries in the first place. The pattern is genuinely that general.

Keep this list nearby as you move through the rest of this series. Every architectural concept still to come exists to make one or more of these exact use cases work reliably at scale.

---

## 11. Quick Answers To The First Questions

#### 1. Do all of these use cases need the full scale of a company like Netflix

No. A small e-commerce store or a single factory floor can run the exact same pattern at a tiny fraction of that scale. The shape of the problem matters far more than the size of the company running it.

#### 2. Can one Kafka cluster support several of these use cases at once

Yes. Most companies run one shared cluster with many different topics rather than a separate cluster for every use case. Activity tracking fraud detection and log aggregation can all live on the same cluster side by side.

#### 3. Is event sourcing required to get value out of Kafka

No. Event sourcing is one specific and fairly advanced pattern built on top of Kafka. Every other use case in this topic gets real value from Kafka without going anywhere near event sourcing.

#### 4. Which of these use cases should I study first as a beginner

Activity tracking and e-commerce orders are usually the easiest to picture since almost everyone has been the user clicking around a website or checking out an order. Start there before moving on to the more specialized examples.

#### 5. Do these use cases ever combine inside one company

Often. A single large retailer might run activity tracking fraud detection inventory events and log aggregation all on the same Kafka cluster at the same time simply because it is the same company facing several of these problems at once.

#### 6. Is event driven messaging between services the same thing as a queue

It is similar in spirit but the earlier topics in this series already covered why a shared log behaves differently from a queue. Multiple services can read the same signup event independently which a queue built for one worker at a time cannot offer.

#### 7. Do small companies really need log aggregation

Even a company with only a handful of services benefits the moment debugging means checking more than one machine by hand. The value shows up earlier than most teams expect.

#### 8. Can Kafka replace a database for storing sensor readings

Not entirely. Kafka is excellent at moving and briefly retaining a flood of readings but most teams still write the readings that matter long term into a proper database or data warehouse read out of a Kafka consumer built for exactly that job.

---

**Key Takeaways**

- Activity tracking was Kafka's original use case and still looks exactly like the shared nervous system pattern from the last topic.
- Log aggregation turns hundreds of scattered services into one searchable stream that makes debugging an incident dramatically faster.
- Fraud detection and IoT anomaly detection both depend on reacting to an event within moments of it happening rather than waiting for a batch job.
- E-commerce ride sharing and video streaming all reduce to the same shape of one event read independently by several unrelated systems.
- Event sourcing treats the log itself as the source of truth which appeals strongly to regulated industries that must prove exactly what happened and when.
- Event driven microservices use Kafka to let backend services notify each other without direct API calls so one service being briefly down never blocks the rest.
- The specific industry changes from example to example but the underlying pattern of one write and many independent reads stays exactly the same.

