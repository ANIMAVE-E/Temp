# Service Decomposition

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/service-decomposition

A company in Meerut sells cricket bats and sports goods online. Its store began as one Rails application and grew to 40 engineers. Deploys became slow and teams kept stepping on each other. So the company decided to move to microservices.

The team created one service for every important database table. Soon there were 30 services such as a product service and a price service and an address service and a coupon service. Nobody felt any faster. A single checkout now made 14 network calls in a chain. Adding a gift wrap option needed changes in five services and all five had to go live on the same evening. When the coupon service slowed down checkout stopped for everyone.

The team had built a **distributed monolith**. It had all the coupling of the old system and all the network problems of a new one. A year later they redrew the lines around business capabilities rather than tables. Thirty services became seven and most features now touch only one of them.

![The online store monolith is split by business capability into seven services named catalog and cart and orders and payments and inventory and shipping and notifications](../images/service-decomposition/overview.png)

*Seven services drawn around business capabilities*

This topic explains **service decomposition**. You will learn how to decide where one service ends and the next begins. You will also learn the good and bad ways to split a system and how to test a boundary and how to size a service. Finally you will see a safe process for splitting a real monolith step by step.

---

## 1. What Is Service Decomposition?

Service decomposition is the design work of breaking a system into separate services. It decides which responsibilities go together and which data each service owns. It also decides how the services talk to each other.

This is the most important decision in a microservices system. Code inside a service is easy to change. A boundary between services is hard to change because it involves two teams and two databases and a network API. A good boundary lets a team work alone for weeks. A bad one forces meetings for every small feature.

> 💡 **Think of a College Splitting Into Departments**
> 
> A college with 200 teachers cannot be run as one group. So it forms departments such as Physics and Chemistry and Mechanical. Each department runs its own classes and labs and marks. Physics can change a course without asking Chemistry.
> 
> Now imagine the college split people by task. One group only reads answer sheets. One group only writes marks. One group only prints results. To change a single course all three groups must meet. That is a poor split even though each group looks tidy.
> 
> **Split services the way a college forms departments. Group by what is taught and not by the kind of paperwork.**

---

## 2. What a Good Split Gives You

Decomposition is a means to an end. Before drawing any lines be clear about what you want from them.

| Goal | What It Means | How You Can Tell It Works |
|---|---|---|
| Independent deploys | A team ships without asking other teams | Most releases touch one service |
| Team autonomy | A team owns its code and data and pager | Few cross team meetings for a feature |
| Independent scaling | Busy parts scale alone | Catalog can grow without scaling payments |
| Fault isolation | One failure stays small | Shipping being down does not stop checkout |
| Technology choice | Each service can pick fitting tools | Search can use a search engine |

If your team is small and these goals do not hurt yet then a **Modular Monolith** may serve you better. Decomposition has real costs which the rest of this topic will show.

---

## 3. Ways to Find Boundaries

There are several accepted ways to find good boundaries. Teams usually combine them.

### 3.1 By Business Capability

A business capability is something the business does to earn value such as managing a catalog or taking payments or shipping parcels. Capabilities are stable. A store has sold products and shipped them for hundreds of years even as software has changed many times. Services built around capabilities therefore tend to keep their shape.

### 3.2 By Subdomain

Domain-Driven Design splits a business into subdomains and gives each a **bounded context** where words have one clear meaning. In the sales context a product has a price and a description. In the warehouse context the same product has a shelf and a weight. Two contexts with different meanings for one word are a strong sign of two services. The Domain-Driven Design section covers this idea in depth.

### 3.3 By Team

Conway's Law says a system's structure copies the communication structure of the team that built it. So service boundaries should match teams. A service owned by three teams will be slow and a team owning twelve services will be stretched. Many companies shape teams first and let the architecture follow. This is called the **inverse Conway manoeuvre**.

### 3.4 By Forces Inside the System

Some parts deserve their own service for technical or legal reasons.

| Force | Why Split | Example |
|---|---|---|
| Different load | One part needs far more machines | Search during a sale |
| Different change rate | One part changes daily while others rarely change | Promotions |
| Security or law | Sensitive data needs a smaller audit scope | Payments under PCI rules |
| Different technology | One part needs special tools | Image processing on GPUs |
| Failure isolation | A risky part must not hurt the core | A third party tax API |

---

## 4. Ways That Usually Go Wrong

Some splits look neat on a whiteboard and fail in production.

| Bad Split | What Happens |
|---|---|
| By technical layer | A UI service and a logic service and a data service must all change for every feature |
| By database table | Entity services hold no real logic and every use case becomes a chain of calls |
| By code size | Lines of code say nothing about what changes together |
| Nano services | So many tiny services that network and operations costs swamp any benefit |
| By verb | Separate services to create and read and bill an order split one concept across many |

The Meerut team fell into the table trap. A price service sounds tidy but price means nothing alone. Each business rule then needs data from four other services so the logic spreads into call chains.

### 4.1 The Distributed Monolith

A distributed monolith has separate deployments but no real independence. Watch for these signs.

- Services must be released together in a fixed order.
- One small feature changes several repositories.
- A shared library update forces every service to redeploy.
- Services read each other's tables directly.
- Testing anything needs the entire system running.

---

## 5. Testing a Boundary

The aim is **high cohesion** inside a service and **low coupling** between services. Cohesion means things that change together live together. Coupling means how much one service must know about another. These questions help test a proposed boundary.

| Question | Good Sign | Warning Sign |
|---|---|---|
| What changed in the last 20 features? | Most fit inside one service | Most cross two or more |
| Who owns the data? | One service writes each table | Two services write one table |
| How often do these two talk? | A few calls per request | Chatty calls in a loop |
| Must they commit together? | Eventual consistency is acceptable | Business needs one atomic transaction |
| Can it be deployed alone? | Yes with a compatible API | Only with its partner |
| Can one team own it? | One team and one pager | Three teams argue over it |

Git history is a useful guide. If two folders change together in most commits they probably belong in one service. Tools can mine this pattern from your repository. The result is real evidence rather than a guess on a whiteboard.

---

## 6. How Small Is Small Enough?

There is no correct number of lines. A useful rule is that one small team of about five to nine people should own a service and be able to understand all of it. Amazon calls this a two pizza team.

Every split also has a price. Each network hop adds latency and a new way to fail. If every service is up 99.9 percent of the time then a request that needs several services in a row succeeds less often.

![A bar chart where a request through one service succeeds 99.9 percent of the time and through three services 99.7 percent and through five 99.5 percent and through 14 services 98.6 percent and through 30 services 97.0 percent](../images/service-decomposition/availability.png)

*Each extra synchronous call lowers the chance of success*

At 14 services the chance of success falls to 98.6 percent. That is about 10 hours of failed requests each month even though every single service looks healthy on its own dashboard. Latency adds up in the same way. So keep synchronous call chains short and start with fewer services than you think you need. Splitting a service later is much easier than merging two.

| Too Big | About Right | Too Small |
|---|---|---|
| Several teams share it | One team owns it fully | One team owns twenty of them |
| Releases need coordination | Releases happen daily and alone | Every feature touches many services |
| Holds unrelated concepts | Holds one business capability | Holds half of a concept |

---

## 7. A Safe Process for Splitting a Monolith

Never split everything at once. A big rewrite stops feature work for a year and usually fails. Move one piece at a time.

![Six steps from listing capabilities to mapping data to finding seams then picking an easy first service then extracting code and data behind an API and finally measuring and repeating or stopping](../images/service-decomposition/process.png)

*Split one piece at a time and measure after each step*

1. **List capabilities:** write down what the business does in plain words with people from product and operations.
2. **Map data:** note which tables each capability reads and writes.
3. **Find seams:** look for places where few calls cross a line. Inside the monolith first move the code into clear modules.
4. **Pick an easy first:** choose something with few links and low risk such as notifications. Early success teaches the team how to deploy and monitor services.
5. **Extract code and data:** put an API in front and route traffic with the **Strangler Fig Pattern**. Then move its tables out.
6. **Measure and repeat:** check deploy frequency and failure rate. Stop when the pain is gone. Leaving a core monolith in place is a fine result.

Move the data last and with care. Code can be copied in a day but a shared table can tie two services together for years. The **Database per Service** topic covers that step.

---

## 8. Transactions Across Boundaries

The toughest test of a boundary is a transaction. Inside one database you get atomic commits. Across two services you do not.

- **Keep it together:** if two things must always succeed or fail as one then they may belong in one service.
- **Use a saga:** a chain of local transactions where each failure triggers a compensating step such as a refund.
- **Accept eventual consistency:** the order is placed now and the loyalty points arrive a few seconds later.

Ask the business how long a gap they can accept. People often find that a few seconds of delay is fine. Stock counts and points can lag. Taking money twice cannot happen. That conversation tells you where the hard boundaries are.

### 8.1 Prefer Events Over Long Call Chains

When Orders finishes it does not need to call Shipping and Notifications directly. It can publish an order placed event and let them react. Checkout stays fast and a slow Notifications service cannot hurt it. Keep synchronous calls for cases where the caller truly needs the answer now. The **Event-Driven Architecture** topic explains this style.

---

## 9. A Worked Example

Here is the Meerut store before and after the second split.

> 💡 **Dry Run**
> 
> - **Before:** 30 services split by table. Checkout makes 14 synchronous calls in a chain.
> - **Latency:** about 8 ms per hop adds 112 ms before any real work happens.
> - **Availability:** 0.999 to the power 14 is about 98.6 percent. That is about 10 hours of failed checkouts a month.
> - **Coupling check:** of the last 20 features 15 needed changes in three or more services.
> - **New boundaries:** seven capabilities each owned by one team of about six people.
> - **New checkout:** three synchronous calls which are Orders then Payments and Inventory reserve. Shipping and Notifications and Loyalty react to an event.
> - **New latency:** 3 hops at 8 ms adds 24 ms.
> - **New availability:** 0.999 to the power 3 is about 99.7 percent or about 2 hours a month.
> - **Delivery:** teams now ship daily without coordination and 17 of the next 20 features touched a single service.

| Measure | 30 Services by Table | 7 Services by Capability |
|---|---|---|
| Synchronous calls in checkout | 14 | 3 |
| Latency added by hops | 112 ms | 24 ms |
| Failed checkout time per month | About 10 hours | About 2 hours |
| Features touching one service | 5 of 20 | 17 of 20 |
| Release coordination | Five services on one evening | Each team alone |

---

## 10. Real World Examples

Well known companies have shared these lessons openly.

| Company | What Happened |
|---|---|
| Amazon | Moved from a large monolith to services owned by small two pizza teams |
| Netflix | Runs hundreds of services split by business capability |
| Uber | Grouped about 2,200 microservices into about 70 domains because so many separate services became hard to reason about |
| Segment | Merged over a hundred tiny services back into one because the cost outweighed the benefit |
| Shopify | Kept a modular monolith and enforced boundaries inside it |

The pattern across these stories is clear. Service count is not a goal. The right number depends on team size and on how clean the boundaries are.

---

## 11. Common Mistakes

These mistakes turn decomposition into a long and costly detour.

- **Splitting too early:** the domain is not understood yet so the boundaries will be wrong.
- **Splitting by table:** entity services create chains of calls.
- **Sharing a database:** two services on one schema are still one system.
- **Sharing business logic in a library:** a change forces every service to redeploy.
- **Long synchronous chains:** availability and latency get worse with each hop.
- **Rewriting everything at once:** feature work stops and the new system never catches up.
- **Ignoring the team map:** a boundary that crosses teams creates constant meetings.

---

## 12. Questions Interviewers Ask

Decomposition comes up in almost every microservices discussion. These answers cover the usual follow ups.

- **How would you split this monolith?** By business capability and bounded context and then test boundaries against change history and data ownership.
- **What is a distributed monolith?** Separate deployments that must change and release together.
- **Why not one service per table?** Logic spreads across chains of calls and every use case touches many services.
- **What is Conway's Law?** A system's structure mirrors the communication structure of the team that builds it.
- **How big should a service be?** Small enough for one small team to own and understand fully.
- **How do you handle a transaction across services?** Keep it in one service if it must be atomic or use a saga with compensating steps.
- **Which service do you extract first?** One with few dependencies and low risk so the team learns safely.

> **Golden Rule**
> 
> Draw boundaries around what the business does and let one team own each one. If most features still cross a boundary then the line is in the wrong place.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Decide what each service does and owns |
| Goal | Independent deploys and teams and scaling and failures |
| Best methods | Business capability and bounded context |
| Conway's Law | Systems copy team communication |
| Bad splits | By layer or by table or by code size |
| Danger | Distributed monolith |
| Boundary test | High cohesion and low coupling |
| Size | One small team can own it |
| Cost | Each hop adds latency and failure |
| Process | One piece at a time with Strangler Fig |
| Transactions | One service or a saga |
| First service | Few links and low risk |
