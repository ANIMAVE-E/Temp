# What is Domain-Driven Design?

*Master High Level Design › Domain-Driven Design*

Source: https://algorithmxlr8.io/hld/what-is-domain-driven-design

A health insurance company in Puducherry processes about 1,500 claims a day. Its claims officers talk about a lapsed policy and a waiting period and pre authorisation and a co payment. Its code talked about Record and Status 3 and Flag B and a table called txn_master.

The gap between those two languages caused real damage. Officers said a policy that lapsed could be revived within 30 days but a cancelled policy could not. In the code both were status 3 with a second flag that only one senior developer understood. After that developer left a change treated them the same way and the company paid claims on cancelled policies for six weeks. It lost about ₹1 crore. Each new rule took three weeks because developers had to guess what the business meant and then hunt through 40 if conditions spread across the system.

The team paused new features for a few weeks. Developers sat with claims officers and doctors and mapped out how a claim really moves. They agreed on one shared set of words and used those words in the code. Status 3 became a Lapsed Policy with a method that says whether it can be revived. New rules now take days and an officer can read a test name and say whether it is right.

![Domain-Driven Design splits into strategic design about where boundaries go with ubiquitous language and subdomains and bounded contexts and context maps and tactical design about how code is shaped with entities and value objects and aggregates and repositories and domain events](../images/what-is-domain-driven-design/overview.png)

*DDD has a strategic side and a tactical side*

This topic explains **Domain-Driven Design** or DDD. You will learn what it is and when it is worth the effort. You will also learn the ubiquitous language and the types of subdomain and the main building blocks. Finally you will see how to discover a domain with Event Storming and how DDD connects to microservices. The next topics cover bounded contexts and aggregates and domain events in depth.

---

## 1. What Is Domain-Driven Design?

The **domain** is the subject area your software serves such as insurance or lending or logistics. Domain-Driven Design is an approach that puts that subject at the centre of the software. The code is shaped around how the business works and not around tables or frameworks.

Eric Evans introduced the idea in his 2003 book which is known as the blue book. His core claim is that the hardest part of many systems is not the technology but the business itself. So the most valuable work is building a shared understanding of the domain and expressing it directly in code. That shared understanding is called the **domain model**.

> 💡 **Think of an Architect and a Family**
> 
> A good architect does not start with bricks and cement. The architect first sits with the family to learn how they live. Who wakes up early and who works from home and where do elders sleep. Only then does the drawing begin.
> 
> Both sides also agree on what words mean. If the family says study and the architect hears storeroom the house will be wrong even if every wall is perfectly built.
> 
> **DDD asks developers to work like that architect. Understand how the business lives and agree on the words before pouring concrete.**

---

## 2. When DDD Is Worth It

DDD takes time and needs access to business experts. It pays off only when the business rules are truly complex.

| Good Fit | Poor Fit |
|---|---|
| Insurance claims and underwriting rules | A simple CRUD admin panel |
| Lending and credit decisions | A landing page or blog |
| Logistics and route planning | A thin data pipeline |
| Large systems with many teams | A short lived prototype |
| Rules that change often | A small tool with one user |

A simple test helps. If most of your code just moves data from a form to a table then DDD will add ceremony for little gain. If the hard part is deciding what should happen under many conditions then DDD will likely repay the effort.

---

## 3. Strategic and Tactical Design

DDD has two halves. Teams often jump straight to the second half and miss most of the value.

| Side | Question It Answers | Tools | Scale |
|---|---|---|---|
| Strategic design | What are the parts and where do the boundaries go? | Language and subdomains and contexts | Whole system and teams |
| Tactical design | How do we shape the code inside one part? | Entities and aggregates and events | One service or module |

Strategic design matters more. A well drawn boundary with average code inside is far better than beautiful code in the wrong boundary. Start there.

---

## 4. Ubiquitous Language

The **ubiquitous language** is a shared vocabulary used by developers and business experts in every conversation and in the code. If officers say lapse then the code says lapse. If a word is unclear the team settles on a meaning and writes it down.

| Before | After |
|---|---|
| Record with status 3 and flag B | Lapsed Policy |
| Update the txn row | Approve Claim |
| Amount minus field 7 | Co payment |
| Check date difference above 30 | Waiting Period Over |

### 4.1 Why It Matters

- **Fewer translation mistakes:** nothing gets lost between a meeting and the code.
- **Readable code:** a method named revive on a Lapsed Policy explains itself.
- **Better conversations:** experts can correct a model when they understand its words.
- **Hidden concepts appear:** when a long phrase keeps coming up it is often a missing idea.

The language keeps changing as the team learns. When a better word appears change the code too. A small glossary kept next to the code helps new members and keeps everyone honest.

---

## 5. Subdomains

A large domain contains smaller areas called **subdomains**. They do not all deserve equal effort. DDD sorts them into three types so that you spend your best people where it counts.

![Core subdomains such as claim assessment and fraud rules are what make you win and get your best people while supporting subdomains such as hospital network and document handling are built simply and generic subdomains such as payments and email and identity are bought or reused](../images/what-is-domain-driven-design/subdomains.png)

*Spend the most effort where the business competes*

| Type | Meaning | Approach |
|---|---|---|
| Core | The reason customers pick you | Build it in house with strong modelling |
| Supporting | Needed for the core but not special | Build simply or hire it out |
| Generic | Every company has this problem | Buy a product or use open source |

Writing your own payment gateway or login system is usually a waste. Nobody chooses an insurer because of its login page. Keep rich DDD modelling for the core and allow plain CRUD elsewhere. That is sound DDD and not a shortcut.

---

## 6. Bounded Contexts in Brief

One model cannot serve a whole company. The word policy means a sales offer to the sales team and a contract to the claims team and a tax item to finance. Forcing one giant Policy object to fit everyone creates a mess.

A **bounded context** is a boundary inside which a model and its language stay consistent. Sales can have its own Policy and Claims can have a different one. A **context map** shows how those contexts relate and who depends on whom. The **Bounded Contexts** topic explains this in detail. These boundaries are also the best starting point for service boundaries as the **Service Decomposition** topic shows.

---

## 7. Tactical Building Blocks

Inside a bounded context DDD offers a set of patterns for shaping code.

| Building Block | What It Is | Insurance Example |
|---|---|---|
| Entity | An object with an identity that continues over time | A Claim with its own claim number |
| Value object | Defined only by its values and cannot change | Money or Date Range |
| Aggregate | A cluster of objects treated as one unit for changes | A Claim with its line items |
| Repository | Loads and saves aggregates and hides the database | Claim Repository |
| Domain service | Logic that does not belong to one entity | Premium Calculator |
| Factory | Builds complex objects correctly | Creates a Policy from a Quote |
| Domain event | A record of something that happened | Claim Approved |

### 7.1 Entities and Value Objects

Two members named Ravi Kumar are different people because each has a unique id. So a member is an entity. Two ₹500 notes are interchangeable because only the amount and currency matter. So Money is a value object. Value objects cannot change and that makes them simple and safe to share. A Money object can also refuse to add rupees to dollars by itself.

### 7.2 Rich and Anemic Models

Many codebases have objects that hold only getters and setters while all logic lives in large service classes. Martin Fowler calls this an **anemic domain model**. Rules get scattered and anyone can put an object into an invalid state. In a rich model the object protects its own rules. A Claim offers an approve action and refuses it if the policy has lapsed. Nobody can bypass the check by setting a status field directly.

The **Aggregates** and **Domain Events** topics cover those two blocks in depth.

---

## 8. Discovering the Domain With Event Storming

A model cannot be designed alone at a desk. **Event Storming** is a workshop created by Alberto Brandolini that brings developers and experts together in one room.

1. Everyone writes business events on sticky notes in past tense such as Claim Submitted.
2. Place them along a wall in time order and argue about the order.
3. Mark hot spots where people disagree or nobody knows the answer.
4. Add commands and rules and the people who trigger each step.
5. Look for natural groups which often reveal bounded contexts.

![Business events in time order from Claim Submitted to Documents Verified to Policy Checked to Claim Assessed then a rule that claims above 5 lakh go to a senior doctor and then Claim Approved and Payment Sent and Member Notified](../images/what-is-domain-driven-design/storming.png)

*Events placed in time order reveal how the business really flows*

The workshop is cheap and fast. A two day session often uncovers rules that nobody had written down. In Puducherry one claims officer mentioned a rule about senior doctor review that the code had applied wrongly for two years.

---

## 9. Where the Domain Model Lives

The domain model must stay free of databases and web frameworks. If business rules depend on an ORM or a controller then technology changes will break them.

| Layer | Job | May Depend On |
|---|---|---|
| Interface | API controllers and message listeners | Application |
| Application | Runs use cases and manages transactions | Domain |
| Domain | Business rules and the model | Nothing outside |
| Infrastructure | Databases and brokers and vendors | Implements domain interfaces |

The domain sits in the middle and everything points inward. This idea matches the **Hexagonal Architecture** topic. You can test every business rule in milliseconds with no database running.

---

## 10. DDD and Microservices

DDD became popular again with microservices because it answers their hardest question which is where to draw the lines.

- **Bounded contexts guide service boundaries:** one context often becomes one service.
- **Aggregates guide data consistency:** transactions stay inside one aggregate.
- **Domain events guide communication:** services react to facts rather than call each other.

DDD does not require microservices however. A **Modular Monolith** built around bounded contexts is often the better first step. The boundaries matter more than the deployment.

---

## 11. A Worked Example

Here is the Puducherry insurer before and after.

> 💡 **Dry Run**
> 
> - **Volume:** 1,500 claims a day with an average payout of about ₹32,000.
> - **Wrong payouts before:** about 0.5 percent of claims or 7 to 8 a day. That is about ₹2.4 lakh a day.
> - **Workshop:** two days of Event Storming with 6 officers and 2 doctors and 8 developers found 94 events and 11 hot spots.
> - **Language:** 14 numeric status codes became 9 named states and a glossary of 60 terms.
> - **Boundaries:** Sales and Policy Admin and Claims and Billing became four bounded contexts.
> - **Investment:** Claims is the core so it gets a rich model. Billing uses a bought product and Sales stays simple.
> - **Tests:** about 300 rule tests run in under 10 seconds and read like sentences an officer can check.
> - **Wrong payouts after:** about 0.05 percent or roughly ₹24,000 a day.
> - **Change speed:** a new rule takes about 3 days instead of 3 weeks.
> - **Cost:** about four months for the team to remodel the Claims part alone.

| Measure | Before | After DDD |
|---|---|---|
| Status model | 14 numeric codes | 9 named states |
| Wrong payouts per day | About ₹2.4 lakh | About ₹24,000 |
| Time for a new rule | About 3 weeks | About 3 days |
| Who can review rules | Senior developers only | Claims officers too |

---

## 12. Real World Examples

These well known cases show the ideas in practice.

| Example | How DDD Ideas Appear |
|---|---|
| Uber | Domain oriented architecture grouped thousands of services into domains |
| Shopify | Components in a modular monolith follow business domains |
| Microsoft eShop | A public reference app that shows DDD patterns in microservices |
| Banks and insurers | Often use DDD for core systems with heavy rules |

---

## 13. Common Mistakes

DDD often fails for reasons that have nothing to do with code.

- **Tactical patterns only:** entities and repositories everywhere with no talk to the business.
- **No access to experts:** developers guess the model on their own.
- **DDD for simple CRUD:** heavy layers for a small form add cost with no benefit.
- **One giant model:** a single Customer object tries to serve every department.
- **Anemic objects:** classes named after the domain but all logic sits elsewhere.
- **Language only in documents:** the code still says txn_master.
- **Treating everything as core:** effort spreads thin and the real core gets no extra care.
- **A model frozen on day one:** the model must change as the team learns.

---

## 14. Questions Interviewers Ask

DDD comes up in senior design rounds and in microservices discussions. These answers cover the usual follow ups.

- **What is Domain-Driven Design?** An approach that shapes software around a shared model of the business.
- **What is the ubiquitous language?** One vocabulary used by experts and developers in talk and in code.
- **What is the difference between strategic and tactical design?** Strategic sets boundaries while tactical shapes the code inside them.
- **What are the subdomain types?** Core and supporting and generic.
- **What is the difference between an entity and a value object?** An entity has identity while a value object is defined by its values alone.
- **What is an anemic domain model?** Objects with data only while the rules live elsewhere.
- **How does DDD help microservices?** Bounded contexts show where to place service boundaries.
- **When would you avoid DDD?** For simple CRUD systems or when no domain experts are available.

> **Golden Rule**
> 
> Talk to the people who know the business and write their words into the code. Spend your best effort on the core and let the rest stay simple.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Software shaped around the business domain |
| Author | Eric Evans in 2003 |
| Best for | Complex rules that change often |
| Ubiquitous language | One vocabulary in talk and code |
| Strategic design | Subdomains and bounded contexts |
| Tactical design | Entities and aggregates and events |
| Core subdomain | Where the business competes |
| Generic subdomain | Buy or reuse |
| Entity | Has identity |
| Value object | Defined by values and cannot change |
| Anemic model | Data objects with logic elsewhere |
| Discovery | Event Storming with experts |
