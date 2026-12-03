# Cell-Based Architecture

*Master High Level Design › Architectural Patterns*

Source: https://algorithmxlr8.io/hld/cell-based-architecture

A payments company in Aurangabad gives 100,000 small shops a QR code and a sound box that announces every payment. All shops shared one big system. There was one fleet of app servers and one main database cluster and one queue for settlement jobs.

One Diwali evening a bad config change went out to the settlement service. It started retrying failed jobs in a tight loop. The queue filled up and the database CPU hit 100%. Within four minutes every one of the 100,000 shops stopped getting payment alerts. Shopkeepers asked buyers to show their phone screens and long queues formed at counters across Maharashtra. The rollback took 40 minutes.

After that night the team split the system into four **cells**. Each cell is a full copy of the stack with its own servers and database and queue serving 25,000 shops. A thin router sends each shop to its cell. Changes now go to one cell first. When a later bad change slipped through it hit one cell and 25,000 shops for six minutes while 75,000 shops never noticed.

![Shop apps call a cell router that keeps a merchant to cell map and forwards traffic to one of four cells where each cell runs app servers and a database and a queue with workers for 25,000 merchants and when cell 3 is down only its merchants are affected](../images/cell-based-architecture/overview.png)

*Each cell is a full copy of the stack serving a slice of users*

This topic explains **cell-based architecture**. You will learn what a cell is and why splitting a system into cells limits the damage of any failure. You will also learn how the router assigns users to cells and how to size cells and roll out changes cell by cell. Finally you will see how AWS and Slack and others use cells and what this design costs.

---

## 1. What Is Cell-Based Architecture?

Cell-based architecture splits a system into many independent copies called **cells**. Each cell runs the full stack needed to serve its users including app servers and databases and caches and queues. Every user or customer is assigned to exactly one cell. A thin routing layer sends each request to the right cell.

Cells do not share databases or queues and they do not call each other on the normal request path. So a failure inside one cell stays inside that cell. The share of users hurt by any single failure is called the **blast radius**. Cells exist to keep the blast radius small.

> 💡 **Think of Watertight Compartments in a Ship**
> 
> A large ship is divided into watertight compartments. If the hull is breached water floods one compartment but the walls stop it from reaching the others. The ship stays afloat.
> 
> A ship with one big open hull sinks from a single hole. A ship with twenty compartments can lose one or two and still reach port.
> 
> **Each cell is one compartment. A bug or overload floods one cell and the walls keep the rest of the system working.**

---

## 2. Why Shared Systems Fail Together

Most systems scale by making each layer bigger. More app servers sit behind one load balancer and talk to one database cluster. This works well until something goes wrong in a shared part.

- **Bad deploys:** a new version or config reaches every server and every user at once.
- **Poison requests:** one odd request that crashes a server can be retried across the whole fleet and crash all of it.
- **Noisy customers:** one large customer running a heavy report slows the shared database for everyone.
- **Hidden limits:** a connection limit or a queue size limit is reached for all users at the same moment.
- **Growth surprises:** a system tested at today's size behaves differently at twice that size.

Redundancy such as **Multi-AZ Deployment** protects you from machines and data centres failing. It does not protect you from your own code and config because every zone runs the same version. Cells add a different kind of wall that limits how many users any one change or overload can touch.

![Three rows of twenty squares showing that a failure in one shared system hits all users while the same failure in one of 4 cells hits 25 percent and in one of 20 cells hits 5 percent](../images/cell-based-architecture/blast.png)

*More cells mean a smaller share of users hit by any one failure*

---

## 3. The Parts of a Cell-Based System

A cell-based system has three main parts.

| Part | Job | Design Goal |
|---|---|---|
| Cell | A full copy of the stack that serves a fixed group of users | Independent and identical to every other cell |
| Cell router | Forwards every request to the owning cell | As thin and simple as possible |
| Control plane | Creates cells and assigns users and moves users between cells | Not on the request path |

### 3.1 The Cell

A cell holds everything needed to serve a request. In the Aurangabad system each cell has its own app servers and its own PostgreSQL cluster and its own Kafka topics and settlement workers. Every cell runs the same code and the same infrastructure templates. Only the data and the users differ.

A cell has a fixed maximum size. When it gets close to that size you stop adding users to it and create a new cell. Cells grow in number and not in size.

### 3.2 The Cell Router

The router is the only shared part on the request path so it must be extremely simple and reliable. It reads a key from each request such as the merchant id. It looks up which cell owns that key and forwards the request. It does no business logic and holds no business data.

Many teams build the router from DNS or a plain load balancer with rules or a tiny proxy service. The mapping table is small and cached in memory so a lookup takes microseconds.

### 3.3 The Control Plane

The control plane manages cells. It creates new cells from templates and decides which cell gets each new customer. It also moves customers between cells when needed. It runs off the request path so a control plane outage stops new signups and moves but not payments.

---

## 4. How a Request Is Routed

Each request finds its cell in a few short steps.

![The shop app sends a request for merchant M8812 to the cell router which looks up the cell map and finds cell 3 and forwards the request to cell 3 which holds separate servers and a database and a queue and the response returns through the router](../images/cell-based-architecture/route.png)

*The router finds the cell and forwards the request*

1. The request carries a **partition key** such as the merchant id or account id.
2. The router looks up that key in its cell map.
3. It forwards the request to the cell that owns the key.
4. The cell handles everything and replies through the router.

### 4.1 Choosing the Partition Key

The partition key decides which data lives together. Pick the unit that most requests stay inside. For a payments app it is the merchant. For a chat app such as Slack it is the workspace. For a SaaS product it is usually the tenant. A good key means almost no request needs data from two cells.

### 4.2 Mapping Keys to Cells

| Method | How It Works | Strength | Weakness |
|---|---|---|---|
| Hash | Cell is hash of key mod number of cells | No table to store | Adding a cell moves many keys |
| Consistent hashing | Keys map onto a ring of cells | Adding a cell moves few keys | Less control over where a key lands |
| Lookup table | A table stores the cell for every key | Full control and easy moves | Table must be stored and cached |

Most cell-based systems use a lookup table. It lets the control plane put a big customer in its own cell and move a single customer when needed. The table is small even for millions of keys and the router caches it.

---

## 5. Sizing Cells

Cell size is a trade between safety and cost.

| Choice | Effect |
|---|---|
| Small cells | Small blast radius but more copies of fixed overhead such as databases and monitoring |
| Large cells | Lower overhead but each failure hurts more users |
| Fixed maximum size | Each cell can be load tested at that size so behaviour is known |

A useful rule is to set the maximum cell size well below the point where you have tested the stack. If load tests show the stack is healthy at 40,000 merchants then cap cells at 25,000. A cell then never reaches an untested size and growth simply means more cells.

Some teams also keep a few special cells. A very large customer can get a cell of its own so its load never affects others. A small **canary cell** with internal or test accounts receives every change first.

---

## 6. Rolling Out Changes Cell by Cell

Cells turn every deploy into a staged rollout.

1. Deploy to the canary cell and watch error rates and latency.
2. If healthy deploy to one real cell and wait.
3. Then deploy to a growing number of cells in waves such as 1 then 2 then the rest.
4. Stop and roll back the moment any cell looks unhealthy.

A bad change is caught while it affects one cell. This is the main reason AWS uses cells for many of its services. Its guidance on cell-based architecture describes the goal plainly as reducing the scope of impact of any failure including failed deployments.

---

## 7. Moving Customers Between Cells

Sometimes a customer must move. A cell may be too full or a customer may grow big enough to need its own cell. A move must copy data without losing writes.

1. Copy the customer's data from the old cell to the new cell while it keeps serving traffic.
2. Stream new changes to the new cell until it is nearly in sync.
3. Pause writes for that customer for a few seconds.
4. Copy the last changes and update the router map to point at the new cell.
5. Resume writes and later delete the old copy.

This is similar to a live shard move in the **Sharding** topic. Teams usually automate it in the control plane and test it often so it works when needed.

---

## 8. Things That Do Not Fit Inside a Cell

Some data and features cross customers. These need care.

- **Global data:** login accounts and billing and the cell map itself. Keep this in a small separate service that is replicated and changes rarely.
- **Cross-cell features:** a payment from a shop in cell 1 to a shop in cell 3 needs both. Use async messages between cells and avoid synchronous calls on the hot path.
- **Reporting:** company wide reports read from a data warehouse that copies data from every cell.
- **Search across all customers:** build a separate index fed by every cell.

Every shared piece weakens the walls between cells. Keep shared services few and small and protect them as carefully as the router.

---

## 9. A Worked Example

Here is the Aurangabad payments system before and after cells.

> 💡 **Dry Run**
> 
> - **Before:** 100,000 merchants on one stack. The Diwali settlement bug took down all of them for 40 minutes. That is 4,000,000 merchant minutes lost.
> - **Cell plan:** load tests show one stack is healthy up to 40,000 merchants. Cells are capped at 25,000 so the company starts with four cells.
> - **Routing:** the router holds a table of 100,000 merchant ids. At about 40 bytes each that is 4 MB which every router instance keeps in memory.
> - **Deploys:** each change goes to a canary cell with 500 staff and test merchants then to cell 1 then cells 2 to 4 after one hour each.
> - **Next incident:** a bad build reaches cell 1. Error alarms fire in two minutes and rollback takes four more. 25,000 merchants for 6 minutes is 150,000 merchant minutes lost.
> - **Improvement:** 150,000 against 4,000,000 is about 27 times less harm. The other 75,000 merchants saw nothing.
> - **Cost:** four databases and four queues instead of one of each. Infrastructure cost rose about 20%.
> - **Growth:** once the count passes 100,000 merchants the control plane opens a fifth cell and sends new signups there.

| Measure | One Shared Stack | Four Cells |
|---|---|---|
| Users hit by one bad deploy | 100,000 | 25,000 or fewer |
| Merchant minutes lost in the incident | 4,000,000 | 150,000 |
| Largest tested size | Unknown beyond today | Every cell under 25,000 |
| Infrastructure cost | Base | About 20% more |
| New capacity | Make every layer bigger | Add another cell |

---

## 10. Real World Examples

Cells are common in large cloud services.

| Company or Service | How It Uses Cells |
|---|---|
| Amazon Web Services | Many services such as EC2 control planes and Route 53 are split into cells and AWS publishes guidance on the pattern |
| Slack | Moved to a cellular design per availability zone so a bad zone can be drained without affecting others |
| Salesforce | Runs customers on separate instances called pods that each hold a group of organisations |
| DoorDash | Adopted cell-based architecture to reduce the blast radius of failures |
| Azure | Uses scale units called stamps that each serve a group of customers |

Names differ such as cells and pods and stamps and shards of the whole stack. The idea is the same. Copy the full stack and give each copy a fixed slice of customers.

---

## 11. Comparing With Related Ideas

Cells overlap with several familiar ideas.

| Idea | What It Splits | Difference From Cells |
|---|---|---|
| Sharding | Only the database | App servers and queues are still shared so a bad deploy still hits everyone |
| Multi-AZ | Machines across data centres | Every zone runs the same code so code bugs spread everywhere |
| Bulkhead pattern | Thread pools or connections inside a service | Cells apply the same idea to the whole stack |
| Multi-tenancy silo model | A full stack per tenant | Cells usually hold many tenants each |
| Microservices | The system by business function | Cells split by customer and each cell can contain many services |

---

## 12. Costs and Limits

Cells bring real costs. Weigh them before adopting the pattern.

- **More infrastructure:** every cell repeats databases and caches and monitoring.
- **More automation needed:** creating and deploying and moving cells by hand does not scale.
- **Cross-cell work is harder:** features that touch many customers need async flows or global services.
- **The router is critical:** a router bug can still hit everyone so it must stay tiny and well tested.
- **Uneven cells:** one cell can get unlucky with several heavy customers and needs rebalancing.

Cells make sense when the cost of a full outage is very high and the product splits cleanly by customer. A small startup with one database usually gains more from good testing and staged deploys first.

---

## 13. Common Mistakes

These mistakes quietly break the walls between cells.

- **A shared database behind the cells:** one slow query in it still takes down every cell.
- **Smart routers:** putting business logic in the router turns it into a shared point of failure.
- **Deploying to all cells at once:** it throws away the main benefit.
- **Cells of unknown size:** letting cells grow without a cap until they reach untested limits.
- **Synchronous calls between cells:** a slow cell then drags down the ones that call it.
- **Never practising moves:** the first customer move happens during an emergency and fails.

---

## 14. Questions Interviewers Ask

Cells come up when an interviewer asks how to limit the impact of failures at large scale. These answers cover the usual follow ups.

- **What is a cell?** A full independent copy of the stack that serves a fixed slice of users.
- **What is blast radius?** The share of users affected by a single failure. Cells keep it small.
- **How do requests reach the right cell?** A thin router reads a partition key and looks up the owning cell.
- **How is it different from sharding?** Sharding splits only the data while cells split every layer including code deploys.
- **How do you size a cell?** Cap it well below the size you have load tested and add cells to grow.
- **How do you deploy?** Canary cell first and then waves of cells with automatic rollback.
- **What breaks the isolation?** Shared databases and smart routers and synchronous calls between cells.

> **Golden Rule**
> 
> Copy the whole stack and give each copy a slice of customers. Keep the router dumb and the cells identical and deploy one cell at a time so no single mistake can reach everyone.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Independent full stack copies each serving a slice of users |
| Goal | Small blast radius |
| Cell | App servers and database and queue for its users only |
| Router | Thin and maps a partition key to a cell |
| Control plane | Creates cells and assigns and moves users |
| Partition key | Merchant or tenant or workspace |
| Mapping | Usually a cached lookup table |
| Cell size | Fixed cap below the tested limit |
| Deploys | Canary cell then waves |
| Users hit | One over the number of cells |
| Cost | Repeated infrastructure and more automation |
| Used by | AWS and Slack and Salesforce and Azure |
