# Key System Design Terminology

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/key-system-design-terminology

Riya joined a payments startup in Hyderabad as a fresher. In her first week she sat in on a short meeting about an outage from the night before. She opened her notebook and got ready to learn.

The tech lead spoke fast. QPS tripled at 7 PM. The p99 went from 200 ms to 4 seconds. One replica fell behind and failover took two minutes. Retries were not idempotent so a few test accounts were charged twice. We are still inside our SLO for the month. Riya wrote down every word she did not know. By the end she had eleven words and almost no idea what had happened.

Nobody in that room was showing off. Each of those words packs a whole idea into one short label so engineers can talk quickly. Once you know about thirty of them you can follow most design discussions and most interview questions.

![Six groups of terms branch out from the core vocabulary of system design](../images/key-system-design-terminology/overview.png)

*The six groups of terms in this lesson*

**Key system design terminology** is the shared vocabulary that engineers use to describe how a system behaves and how it is built. This lesson is a glossary in six groups. Each term gets a plain meaning and a tiny everyday example. When a term has its own full lesson we link to it and stop there so you can go deeper later.

---

## 1. How to Read This Glossary

Do not try to memorise sixty definitions in one sitting. Learn the groups first. Each group answers one question about a system.

> 💡 **Think of Cricket Commentary**
> 
> A new cricket fan hears the required run rate is 9 and the economy rate is 6 and the bowler has a good strike rate. It sounds like noise. Each phrase is really one number with one meaning.
> 
> After a few matches the fan hears the same lines and understands the whole state of the game in seconds.
> 
> **System design terms work the same way. Each one is a short name for a number or an idea. Learn them once and every design discussion becomes easy to follow.**

### 1.1 Three Questions for Every Term

1. **What does it describe?** Speed or uptime or data or growth or messages or running the system.
2. **How is it measured?** Many terms have a unit such as milliseconds or requests per second or a percentage.
3. **What is a good value?** A term means little until you attach a target to it.

| Group | Question It Answers |
|---|---|
| Traffic and performance | How much load and how fast |
| Reliability | How often it works and what happens when parts fail |
| Data | How data is copied and split and kept correct |
| Scaling | How the system grows with more users |
| Communication | How services talk to each other |
| Operations | How the team runs and measures it |

---

## 2. Traffic and Performance Terms

These terms describe how much work arrives and how quickly the system answers. You will use them in the first five minutes of almost every interview.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| QPS or RPS | Queries or requests per second. The rate at which work arrives. | A tea stall that serves 2 cups a minute at 7 AM and 20 a minute at 5 PM |
| Latency | The time one request takes from start to finish. See [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth). | The 15 minutes between ordering a dosa and getting it |
| p50 and p99 | Percentiles. p50 is the time that half the requests beat. p99 is the time that 99 out of 100 beat. See [Latency Percentiles and Tail Latency](/hld/topic/latency-percentiles-and-tail-latency). | Most buses come in 10 minutes but 1 in 100 takes an hour |
| Throughput | How many requests the system finishes per second. | A toll plaza that clears 600 cars an hour |
| Bandwidth | The most data a link can carry per second. | A 100 Mbps home broadband plan |
| Concurrency | How many requests are in progress at the same moment. See [Concurrency vs Parallelism](/hld/topic/concurrency-vs-parallelism). | Eight customers being served at eight bank counters at once |

Averages hide pain. Say 99 requests take 100 ms and one takes 5 seconds. The average is about 149 ms and looks fine. Yet one user in every hundred waits 5 seconds. That is why teams quote p99 and not the average.

QPS numbers come from simple division. 1 crore requests a day is about 116 per second on average. Peaks are often 2 to 10 times higher so you might plan for 600 QPS. The full method is in [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation).

---

## 3. Reliability Terms

These terms describe how often the system works and what happens when a piece of it breaks. Things will break. Good designs plan for it.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| Availability | The share of time the system is up and answering. See [Availability](/hld/topic/availability). | A shop that is open 364 days of the year |
| The nines | A short way to say availability. Three nines means 99.9% and four nines means 99.99%. | Calling a student a 99 percenter |
| Reliability | How often the system gives the correct result without failing. See [Reliability](/hld/topic/reliability). | A watch that always shows the right time |
| Fault tolerance | The system keeps working even when a part fails. See [Resilience](/hld/topic/resilience). | A car that drives on with a spare tyre after a puncture |
| Redundancy | Keeping extra copies of a part so one can take over. See [Active Active vs Active Passive](/hld/topic/active-active-vs-active-passive). | A hospital with a backup generator |
| Failover | Switching traffic from a failed part to its backup. See [Failover Strategies](/hld/topic/failover-strategies). | The backup generator starting when the power goes |
| SPOF | Single point of failure. One part whose failure stops everything. See [Single Point of Failure](/hld/topic/single-point-of-failure). | A wedding hall with only one gate |

### 3.1 What the Nines Really Mean

Each extra nine cuts the allowed downtime by ten times. It usually costs far more than the last one because you need more backups and more automation.

![Each step from two nines to five nines cuts the allowed yearly downtime by ten times](../images/key-system-design-terminology/nines.png)

*Allowed downtime for each level of nines*

| Availability | Downtime per Year | Downtime per Month |
|---|---|---|
| 99% (two nines) | About 3.65 days | About 7.3 hours |
| 99.9% (three nines) | About 8.8 hours | About 44 minutes |
| 99.99% (four nines) | About 53 minutes | About 4.4 minutes |
| 99.999% (five nines) | About 5 minutes | About 26 seconds |

---

## 4. Data Terms

These terms describe how data is stored and copied and split and kept correct. Most hard design questions end up here.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| Replication | Keeping the same data on more than one machine. See [Read Replicas](/hld/topic/read-replicas). | Photocopies of your marksheet kept at home and with your parents |
| Partitioning | Splitting one big dataset into smaller pieces. See [Sharding vs Partitioning](/hld/topic/sharding-vs-partitioning). | A library that puts books A to M on one shelf and N to Z on another |
| Sharding | Partitioning where each piece lives on its own machine. See [Sharding](/hld/topic/sharding). | Each shelf moved into a separate room with its own librarian |
| Consistency | Whether every reader sees the same latest data. See [Consistency Models](/hld/topic/consistency-models). | You change your delivery address and every screen shows the new one |
| Durability | Once a write is confirmed it is not lost even after a crash. See [How Databases Guarantee Durability](/hld/topic/database-durability). | A signed register that survives a power cut |
| Idempotency | Doing the same request twice has the same effect as doing it once. See [Idempotency](/hld/topic/idempotency). | Pressing the lift button five times still calls the lift once |
| Schema | The planned shape of your data such as fields and their types. See [Database Schema Design](/hld/topic/database-schema-design). | An admission form with fixed boxes for name and date of birth |

Idempotency matters most for money. Networks drop replies so clients retry. If a payment call is idempotent the retry carries the same request id and the server charges only once. If it is not then a retry can charge the user twice. That is exactly what hit Riya's team.

---

## 5. Scaling Terms

These terms describe how a system grows when more users arrive. See [Scalability](/hld/topic/scalability) for the full picture.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| Scalability | The system can handle more load by adding resources. | A restaurant that can add tables when more guests come |
| Vertical scaling | Scale up. Make one machine bigger with more CPU and memory. See [Vertical vs Horizontal Scaling](/hld/topic/vertical-vs-horizontal-scaling). | Buying a bigger tawa so one cook makes more dosas |
| Horizontal scaling | Scale out. Add more machines that share the work. | Hiring three more cooks with three more tawas |
| Stateless | A server keeps no user data between requests so any server can serve anyone. See [Stateful vs Stateless Architecture](/hld/topic/stateful-vs-stateless-architecture). | Any bank clerk can help you because your file is in the central record room |
| Stateful | A server keeps user data in its own memory so the user must return to it. | A tailor who keeps your measurements only in his own notebook |
| Elasticity | Adding and removing resources automatically as load changes. See [Autoscaling](/hld/topic/autoscaling). | A caterer who hires extra staff in wedding season and lets them go after |

Stateless servers are what make horizontal scaling easy. If no server holds anything special you can add ten more and the load balancer can send any request to any of them.

---

## 6. Communication Terms

These terms describe how one service talks to another and what happens when one side is slower than the other.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| Synchronous | The caller waits for the reply before moving on. See [Synchronous Communication](/hld/topic/synchronous-communication). | A phone call where you wait on the line for an answer |
| Asynchronous | The caller sends the work and moves on. The reply or result comes later. See [Asynchronous Communication](/hld/topic/asynchronous-communication). | A WhatsApp message that gets a reply an hour later |
| Fan out | One event is sent to many receivers. See [Fan Out and Fan In](/hld/topic/fan-out-and-fan-in). | One message in a class group reaching 60 students |
| Backpressure | A slow receiver tells the sender to slow down. See [Backpressure Handling](/hld/topic/backpressure-handling). | A busy kitchen asking waiters to stop taking orders for ten minutes |
| Timeout | The longest a caller will wait before giving up. | Hanging up after the phone rings for a full minute |
| Retry | Sending the same request again after a failure or a timeout. | Calling again when the call drops |

Retries and idempotency go together. A retry without idempotency can repeat a side effect such as an extra order. Message queues are the usual tool for async work and you can read about them in [Message Queues](/hld/topic/message-queues).

---

## 7. Operations Terms

These terms describe how a team promises quality and measures it and recovers when a change goes wrong.

| Term | Plain Meaning | Everyday Example |
|---|---|---|
| SLI | Service level indicator. A number you actually measure such as the share of requests under 300 ms. See [SLOs SLIs SLAs](/hld/topic/slos-slis-slas). | The share of parcels a courier really delivered in one day |
| SLO | Service level objective. The internal target for an SLI. | The courier aims to deliver 99% of parcels in one day |
| SLA | Service level agreement. A promise to customers with a penalty if it is broken. | The courier refunds the fee if delivery takes over three days |
| Observability | How well you can tell what the system is doing from its logs and metrics and traces. See [Three Pillars of Observability](/hld/topic/three-pillars-of-observability). | A car dashboard that shows speed and fuel and engine warnings |
| Alert | An automatic message to the team when a number crosses a limit. See [Alerting and Monitoring](/hld/topic/alerting-and-monitoring). | A smoke alarm that rings when there is smoke |
| Rollback | Going back to the last working version after a bad release. | Undoing a bad edit in a document |

A simple way to remember the three S terms. The SLI is what you measure. The SLO is what you aim for. The SLA is what you promise and pay for if you miss it. The SLO is usually stricter than the SLA so the team gets a warning before customers are owed anything.

---

## 8. Terms Beginners Often Confuse

Some pairs sound alike and mean very different things. Interviewers love to test them.

### 8.1 Latency vs Throughput

Latency is how long one request takes. Throughput is how many requests finish each second. Picture a water pipe. Latency is how long one drop takes to travel from end to end. Throughput is how much water comes out each second. Bandwidth is the width of the pipe which caps throughput.

![A pipe shows latency as travel time and throughput as output per second and bandwidth as width](../images/key-system-design-terminology/pipe.png)

*Latency and throughput and bandwidth as a pipe*

They can move apart. A long highway can carry thousands of cars an hour while each car still takes two hours to cross it. That is high throughput with high latency.

### 8.2 Availability vs Reliability

Availability asks whether the system is up. Reliability asks whether it gives the right result every time. An ATM that is switched on but shows the wrong balance is available and not reliable. A server that restarts for one second every hour is still about 99.97% available but a job that needs two hours without a break will never finish on it.

### 8.3 Replication vs Sharding

Replication copies the same data to many machines. It helps with reads and survives the loss of a machine. Sharding splits different data across machines. It helps when the data or the writes are too big for one machine. Big systems often do both.

![Replication puts the same data on three machines while sharding puts different users on each machine](../images/key-system-design-terminology/replsharding.png)

*Replication copies and sharding splits*

### 8.4 Consistency in ACID vs Consistency in CAP

The same word means two different things. In ACID consistency means a transaction leaves the data valid by your rules. A bank transfer never creates or loses money and a balance never goes below zero. See [ACID Transactions](/hld/topic/acid-transactions). In CAP consistency means every node returns the latest write so a read right after a write sees the new value. See [CAP Theorem](/hld/topic/cap-theorem).

### 8.5 Scale Up vs Scale Out

Scale up means a bigger machine. It is simple and needs no code change but there is a top limit and the machine is still a single point of failure. Scale out means more machines. It has almost no limit and survives a crash but the servers must be stateless and you need a load balancer in front.

---

## 9. Decoding a Real Design Description

Here is a short paragraph like the ones you will read in a design doc. TrainGo is a hypothetical ticket app.

> 💡 **The Paragraph**
> 
> *TrainGo serves 3,000 QPS at peak with p99 latency under 400 ms. Stateless app servers scale out behind a load balancer when Tatkal booking opens. Bookings go to a primary database with two replicas and the data is sharded by user id. The payment call is idempotent. Emails are sent async through a queue. The SLO is 99.95% availability.*

> 💡 **Dry Run**
> 
> - **3,000 QPS at peak:** at the busiest moment 3,000 requests arrive each second. If the peak is about ten times the average then the average is 300 QPS. That is about 2.6 crore requests a day.
> - **p99 latency under 400 ms:** 99 out of 100 requests finish in less than 400 ms. One in a hundred may be slower.
> - **Stateless and scale out:** servers hold no session data so the team adds more servers when Tatkal opens and removes them after.
> - **Load balancer:** spreads requests across those servers and skips any that are down.
> - **Two replicas:** two extra copies of the database. They serve reads and one can take over if the primary fails.
> - **Sharded by user id:** different users live on different database machines so no single machine holds everything.
> - **Idempotent payment:** if the app retries after a network drop the user is charged only once.
> - **Async through a queue:** the booking reply does not wait for the email. A worker sends it a few seconds later.
> - **SLO of 99.95%:** the team allows itself about 4.4 hours of downtime a year or about 22 minutes a month.

Seven sentences carried nine design decisions. That is the real power of this vocabulary. Notice also that almost every term came with a number. To see how parts like the load balancer and queue fit together read [Building Blocks of System Design](/hld/topic/building-blocks-of-system-design).

> **Golden Rule**
> 
> Never use a term without a number when a number is possible. Say p99 under 300 ms and not fast. Say 99.9% availability and not always up. Say 5,000 QPS at peak and not a lot of traffic. A term with a number is a decision. A term without one is a buzzword.

---

## 10. Common Mistakes

These slips make a candidate sound unsure even when the design is good.

- **Quoting only the average:** say p50 and p99 because the average hides the slow requests users complain about.
- **Mixing up latency and throughput:** more servers raise throughput but do not make one request faster.
- **Calling replication a backup:** a replica copies a bad delete within seconds. Backups are separate.
- **Using sharding and replication as the same word:** one splits data and the other copies it.
- **Promising five nines casually:** that is about 5 minutes of downtime a year and needs huge effort.
- **Retrying without idempotency:** a retried payment or order can happen twice.
- **Treating SLA and SLO as the same:** the SLO is your internal target and the SLA is the customer promise with a penalty.

---

## 11. Questions Interviewers Ask

Expect these as warm up questions or in the middle of a design.

- **What is the difference between latency and throughput?** Latency is the time for one request. Throughput is the number of requests finished per second.
- **Why do we look at p99 and not the average?** The average hides slow requests. p99 shows what the slowest 1 in 100 users feel.
- **How much downtime does 99.9% allow?** About 8.8 hours a year or about 44 minutes a month.
- **What is the difference between replication and sharding?** Replication copies the same data to more machines. Sharding splits different data across machines.
- **What does idempotent mean and where does it matter?** Repeating a request has the same effect as doing it once. It matters for payments and orders because clients retry.
- **What is a single point of failure?** One part whose failure stops the whole system. You remove it with redundancy and failover.
- **Why are stateless servers easier to scale?** Any server can handle any request so you can add or remove servers freely.

---

## 12. Quick Revision

Revise the whole vocabulary in two minutes.

| Point | Remember This |
|---|---|
| QPS | Requests arriving per second |
| Latency | Time for one request |
| Throughput | Requests finished per second |
| p99 | 99 out of 100 requests are faster than this |
| Availability | Share of time the system is up |
| Each extra nine | Ten times less allowed downtime |
| Replication vs sharding | Copy the same data vs split different data |
| Idempotency | Doing it twice equals doing it once |
| Scale up vs scale out | Bigger machine vs more machines |
| SLI SLO SLA | Measure and target and promise |

---

## 13. Where to Go Next

Every term here has a deeper lesson. Start with these.

- [Latency Numbers Every Engineer Should Know](/hld/topic/latency-numbers-every-engineer-should-know): how long common operations really take.
- [Availability](/hld/topic/availability): how the nines are designed for and measured.
- [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth): the pipe picture in full detail.
- [Vertical vs Horizontal Scaling](/hld/topic/vertical-vs-horizontal-scaling): when to grow a machine and when to add machines.
- [Idempotency](/hld/topic/idempotency): how request ids make retries safe.
- [SLOs SLIs SLAs](/hld/topic/slos-slis-slas): how teams set and track targets.
