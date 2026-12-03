# Space-Based Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/space-based-architecture

A music festival in Shillong sells 40,000 tickets every year. Tickets go on sale at 10 AM and about 300,000 fans try to buy within the first few minutes. Each fan picks a seat block and the system must never sell the same seat twice.

The ticket site runs many app servers behind a load balancer. Adding more app servers did not help. Every request still went to one database to lock and update a seat row. At 10 AM the database hit 100% CPU and lock waits piled up. Pages timed out and fans refreshed which made it worse. Tickets that should have sold in ten minutes took two hours.

The app tier could scale. The single database in the middle of every request could not.

![Fans reach a messaging grid that routes to processing units each holding app code and seats in memory and replicating over the data grid while a data pump and data writer save changes to the database off the hot path](../images/space-based-architecture/overview.png)

*Space based architecture keeps hot data in memory and the database off the request path*

This topic explains **space based architecture**. You will learn how it removes the central database from the request path by keeping data in memory inside processing units. You will also learn its components and how data replicates and how changes reach the database and when this pattern is worth its complexity.

---

## 1. What Is Space Based Architecture?

Space based architecture is a pattern for systems with extreme and unpredictable spikes in concurrent users. Instead of every request reading and writing a central database each server keeps the data it needs in memory. Servers share changes with each other through an in memory data grid. The database is updated in the background and is no longer on the critical path of a request.

The name comes from the idea of a tuple space. That is a shared memory space where processes put and take data. It was first described in the Linda language in the 1980s and later used by products such as JavaSpaces and GigaSpaces. Mark Richards and Neal Ford describe the modern pattern in their books on software architecture.

> 💡 **Think of a Railway Reservation Counter Before Computers**
> 
> Imagine several clerks selling tickets for one train. If every clerk had to walk to one central register for each ticket the queue would stretch out of the station.
> 
> Instead each clerk keeps a copy of the seat chart on the desk and shouts each sale to the others who update their charts. At the end of the day one clerk copies all sales into the main register.
> 
> **Space based architecture works like those clerks. Each server keeps its own copy and shares changes quickly while the main register is updated later.**

---

## 2. The Problem It Solves

A typical web system scales its app servers easily but all of them talk to one database. As load grows the database becomes the bottleneck.

- **Adding app servers stops helping:** they all queue on the same database.
- **Caching helps reads:** but writes and the checks that must be correct such as seat availability still hit the database.
- **Scaling the database is slow and costly:** bigger machines have limits and sharding takes time to build.
- **Spikes are short:** a system built for the 10 AM peak sits mostly idle the rest of the year.

Space based architecture moves both reads and writes into memory spread across many servers. The database becomes a durable backup that is updated asynchronously.

---

## 3. The Components

The pattern has a few named parts.

| Component | Job |
|---|---|
| Processing unit | Runs application code and holds data in memory with a replication engine |
| Messaging grid | Receives requests and routes each to a processing unit |
| Data grid | Replicates data changes between processing units |
| Processing grid | Coordinates requests that need several kinds of processing units |
| Deployment manager | Starts and stops processing units as load changes |
| Data pump | Sends data changes from processing units to the database side usually through a queue |
| Data writer | Reads changes from the pump and writes them to the database |
| Data reader | Loads data from the database into processing units when they start |

Processing units are the heart of the system. Each one is a complete copy of the application logic for its area with the data it needs already in memory. Adding more units adds both compute and data capacity.

### 3.1 Inside a Processing Unit

- **Application code:** the business logic such as checking a seat and creating an order.
- **Local data:** the slice of data this unit needs such as seat blocks and prices.
- **Replication engine:** sends each change to other units that hold the same data and applies changes it receives from them.
- **Optional web layer:** some units also serve pages while others only handle back end work.

A unit does not remember a fan between requests. It only holds shared data such as seats. So the messaging grid can send a fan to whichever unit owns the seats that fan wants.

### 3.2 How the Messaging Grid Routes

In a replicated grid the messaging grid can pick any healthy unit using round robin or least connections. In a partitioned grid it must find the owner. It hashes the key such as the seat block id and looks up which unit owns that partition. This is the same idea as the **Consistent Hashing** topic where each key maps to one node and only a few keys move when nodes join or leave.

---

## 4. How a Request Flows

Follow one seat reservation from the moment a fan taps the button until it is saved in the database.

![A fan asks a processing unit to reserve seat C14 and the unit checks and marks the seat in memory and replicates the change then replies in about 5 ms and sends the change to the data pump without waiting while a data writer saves it to the database later](../images/space-based-architecture/request.png)

*A request is served from memory and saved later*

1. A request arrives at the messaging grid which picks a processing unit.
2. The unit reads and updates data in its own memory such as marking seat C14 as reserved.
3. The data grid replicates the change to other units that hold the same data.
4. The unit replies to the user without waiting for the database.
5. The unit sends the change to a data pump which queues it.
6. A data writer takes changes from the queue and saves them to the database.

Memory operations take microseconds and replication within a data centre takes about a millisecond. A reservation finishes in a few milliseconds no matter how busy the database is.

---

## 5. Replicated and Partitioned Data

Processing units can hold data in two ways.

![In replicated mode every unit holds every seat block from A to F while in partitioned mode unit 1 owns A and B and unit 2 owns C and D and unit 3 owns E and F with each backing up a neighbour](../images/space-based-architecture/cache-modes.png)

*Replicated caches copy everything while partitioned caches split the data*

| Mode | How It Works | Good For | Weakness |
|---|---|---|---|
| Replicated | Every unit holds a full copy | Small data and very fast reads | Memory per unit and more update conflicts |
| Partitioned | Each unit owns part of the data with backups elsewhere | Larger data sets | Requests must reach the owning unit |

Partitioned grids route each request to the unit that owns the key such as the seat block. Only one unit updates a given seat so conflicts disappear. Replicated grids let any unit answer any request but two units may update the same item at nearly the same time.

### 5.1 Update Collisions

With replication there is a short window where a change has not reached other units. Two units might reserve the same seat in that window. Richards and Ford give a rough estimate. The collision rate grows with the number of units and the square of the update rate and the replication delay and shrinks with the size of the data. Fast replication and partitioning by key keep it near zero. For seats the safest design gives each seat block a single owning unit.

---

## 6. Getting Data In and Out

The database is still the system of record. Space based systems need careful paths in and out.

- **Cold start:** when the first processing unit starts a data reader loads the needed data from the database. Later units copy from units already running.
- **Async writes:** data pumps usually use a durable queue so changes survive if a writer is slow or down.
- **Ordering:** changes to the same item must reach the database in order. Partitioning the queue by key keeps that order.
- **Reporting:** reports read from the database or a warehouse and never from the grid.

If every processing unit holding some data crashes before the change reaches the queue that change can be lost. Grids reduce this risk by keeping backups on other units and by writing to the queue quickly.

---

## 7. Scaling and Failures

Spikes are the whole reason for this pattern. Adding and removing units must be smooth and a crashed unit must not lose sales.

### 7.1 Scaling Out and In

The deployment manager watches load such as requests per second or CPU. When load rises it starts new processing units. A new unit joins the data grid and copies its share of data from units already running. In a partitioned grid some partitions move to the new unit so each unit owns less. When the rush ends the manager stops units and their partitions move back to the units that remain.

Starting a unit is not instant. Copying data and warming up code takes time. Teams therefore start extra units a few minutes before a known sale and let automatic scaling handle surprises.

### 7.2 When a Unit Crashes

If a unit crashes its backup copies on other units take over. The grid promotes a backup partition to owner and creates a fresh backup on another unit. Requests for those seats go to the new owner after a pause of a second or two.

Changes that lived only in the crashed unit and had not reached a backup or the queue are lost. That is why the unit should copy each change to its backup before it replies to the fan. This adds about a millisecond and turns a possible lost sale into a safe one.

### 7.3 Network Splits

If the network splits the grid into two groups both groups may think they own the same partition. This is the **Split Brain Problem**. Good grids let only the group with a majority of members keep accepting writes for a partition. The smaller group stops writing until the network heals.

---

## 8. Products

In memory data grids provide the core of this pattern.

| Product | Notes |
|---|---|
| Hazelcast | In memory data grid with partitioned maps and compute |
| Apache Ignite | Distributed memory store with SQL and compute |
| GigaSpaces | Commercial platform built directly on space based ideas |
| Oracle Coherence | Long standing commercial data grid |
| Infinispan | Open source data grid from Red Hat |

---

## 9. When to Use It

Space based architecture is powerful and complex. Use it where its strengths matter most.

| Good Fit | Poor Fit |
|---|---|
| Ticket sales and flash sales with sharp spikes | Steady traffic that a database handles fine |
| Online auctions with many bids on the same items | Very large data sets that do not fit in memory |
| Multiplayer game state and live leaderboards | Workloads needing complex queries and joins |
| Trading front ends that must answer in milliseconds | Systems that need every write durable before replying |

It also costs more to build and test. Bugs in replication or async writes are hard to reproduce. Teams usually reach for simpler tools first such as caching and queues and sharding and choose space based architecture only when the database cannot keep up with the peak.

---

## 10. Comparing With Familiar Designs

It helps to place this pattern next to designs you already know. The main difference is where the data lives while a request is being served.

| Design | Where Data Lives on the Hot Path | Database Load at Peak |
|---|---|---|
| App servers plus database | Database | Full load |
| App servers plus cache plus database | Cache for reads and database for writes | All writes |
| Space based architecture | Memory in processing units for reads and writes | Smoothed background writes |

The **Distributed Caching** and **Write-Through vs Write-Behind** ideas from caching topics are close cousins. Space based architecture takes write behind caching all the way and makes the grid the primary place where work happens.

---

## 11. A Worked Example

The Shillong festival moves ticket sales to processing units with a partitioned data grid. The venue has 40,000 seats in 80 blocks of 500.

> 💡 **Dry Run**
> 
> - **Peak load:** about 300,000 fans in the first 10 minutes. Each fan makes about 5 requests while browsing and choosing so about 2,500 requests per second.
> - **Before:** every reservation locked a seat row in the database. The database managed about 400 reservations per second and lock waits grew far beyond that.
> - **Partitioning:** 10 processing units each own 8 seat blocks in memory with a backup copy of a neighbour's blocks.
> - **Memory:** 40,000 seats at about 200 bytes each is only about 8 MB. Even with backups it fits easily in each unit.
> - **Speed:** a reservation is checked and marked in memory in under 1 ms and replicated to the backup in about 1 ms. Fans get answers in a few milliseconds.
> - **Database:** changes flow through a queue. Writers save about 1,000 changes per second steadily and catch up within minutes after the rush.
> - **Result:** all 40,000 tickets sell in about 12 minutes with no double sold seats.

| Measure | Database on Every Request | Space Based |
|---|---|---|
| Reservation latency at peak | Seconds and timeouts | A few milliseconds |
| Database load at peak | Saturated | Steady background writes |
| Time to sell out | About 2 hours | About 12 minutes |
| Double sold seats | Prevented by locks but slow | Prevented by one owner per block |

---

## 12. Common Mistakes

Space based systems fail in specific ways.

- **Using it for steady workloads:** paying for complexity a database would have handled.
- **Replicated data with frequent conflicting updates:** collisions cause double bookings.
- **No durable queue for the data pump:** crashes lose changes that users were told succeeded.
- **Data too large for memory:** units swap or crash under load.
- **Reports run against the grid:** heavy queries slow down the hot path.
- **Ignoring cold start:** the first units take minutes to load data right when traffic arrives.

---

## 13. Questions Interviewers Ask

Space based architecture comes up in designs for ticketing and flash sales and auctions. These answers cover the usual follow ups.

- **What is space based architecture?** Processing units keep data in memory and share changes through a data grid while the database is updated asynchronously.
- **What problem does it solve?** A central database becoming the bottleneck during extreme concurrent spikes.
- **What are processing units?** Copies of the application with their data in memory and a replication engine.
- **How do changes reach the database?** Data pumps send them to a queue and data writers save them in the background.
- **How do you avoid two units selling the same seat?** Partition the data so each seat has one owning unit or keep replication very fast.
- **When would you not use it?** For steady loads or very large data or when every write must be durable before replying.
- **What happens when a unit crashes?** A backup copy on another unit is promoted to owner and requests move to it.
- **How does it scale for a spike?** The deployment manager starts more units which take over some partitions and then stops them after the rush.

> **Golden Rule**
> 
> When one database cannot survive the peak move the hot data into memory across many units and let the database catch up in the background. Give each item one owner so the speed never costs correctness.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Data in memory inside processing units and the database off the hot path |
| Origin | Tuple spaces from Linda and JavaSpaces |
| Processing unit | App code plus in memory data plus replication |
| Messaging grid | Routes requests to units |
| Data grid | Replicates changes between units |
| Data pump and writer | Async path to the database |
| Data reader | Loads data on cold start |
| Deployment manager | Starts and stops units with load |
| Unit crash | Backup partition becomes the owner |
| Replicated or partitioned | Full copies or owned slices with backups |
| Best for | Ticketing and auctions and flash sales |
| Avoid for | Steady loads and huge data and strict durability |
