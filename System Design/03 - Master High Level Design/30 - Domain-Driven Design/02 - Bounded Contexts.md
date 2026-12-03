# Bounded Contexts

*Master High Level Design › Domain-Driven Design*

Source: https://algorithmxlr8.io/hld/bounded-contexts

An online pharmacy in Bikaner delivers medicines across Rajasthan. Everything about a medicine lived in one table called medicines with 94 columns. The website team used it for names and images. The warehouse team used it for batches and expiry. The compliance team used it for prescription rules. The pricing team used it for MRP and discounts.

Every team kept adding columns and nobody dared remove any. The word medicine meant something different to each of them. For the website it was a product page. For the warehouse it was a physical strip on a shelf with a batch number. For compliance it was a regulated drug. One month the warehouse team changed expiry_date to hold the latest batch instead of the earliest. The website began showing wrong dates and a compliance check passed for a batch that was about to expire. A pharmacist caught it just before dispatch.

The team stopped trying to build one perfect Medicine. They accepted that each department has its own honest view of a medicine. Catalog and Inventory and Compliance and Pricing each got their own model and their own data. They share only the medicine id. A change in one no longer surprises the others.

![One medicine with id 7741 appears in four contexts where catalog keeps name and image and description and inventory keeps batch and expiry and shelf and compliance keeps schedule and prescription rule and pricing keeps MRP and discount](../images/bounded-contexts/overview.png)

*One real thing has a different model in each context*

This topic explains **bounded contexts**. You will learn why a single model for a whole company fails and how to find the right boundaries. You will also learn how contexts relate to subdomains and microservices and how they share identity. Finally you will learn the context map patterns that describe how teams and models connect.

---

## 1. What Is a Bounded Context?

A bounded context is an explicit boundary inside which one domain model applies and every word has one clear meaning. Outside that boundary the same word may mean something else and that is perfectly fine.

Eric Evans called this the central pattern of strategic design. The goal is not one model for everything. The goal is several small models that are each consistent and clear about where they apply.

> 💡 **Think of the Word Bank**
> 
> If you say bank in a finance office everyone thinks of money. If you say bank at a river everyone thinks of the shore. Nobody is confused because the setting makes the meaning clear.
> 
> Trouble starts only if you write one dictionary entry that tries to cover both. It would mention deposits and mud in the same line and help nobody.
> 
> **A bounded context is that setting. Inside it each word has one meaning and you never need a single definition for the whole world.**

---

## 2. Why One Big Model Fails

Teams often try to build a single enterprise model of Customer or Product. It feels clean and reusable but it fails in predictable ways.

| Problem | What Happens |
|---|---|
| Bloat | The object gains fields for every team and most code ignores most of them |
| Coupling | A change for one team can break another |
| Vague meaning | Fields such as status mean different things to different people |
| Slow decisions | Every change needs agreement from all teams |
| Invalid states | Rules for one team do not apply to another so nothing is enforced |

Different groups truly see the world differently and that is not a design flaw. Trying to force them into one model removes useful detail. Two simple models with a clear border are far easier to live with than one complicated model that nobody fully understands.

---

## 3. Finding the Boundaries

There is no formula but several signals point to a boundary.

- **The language changes:** a word shifts meaning or one thing has two names.
- **Different experts:** a pharmacist and a warehouse manager care about different facts.
- **Different reasons to change:** pricing rules change weekly while compliance rules follow the law.
- **Different lifecycles:** a catalog entry can exist long before any stock arrives.
- **A handover in the process:** work passes from one group to another at a clear moment.
- **Separate teams:** team structure often reveals natural boundaries.

### 3.1 Using Event Storming

In an Event Storming workshop mark the **turning point events** where the story changes direction. In the pharmacy those were Order Placed and Stock Reserved and Prescription Verified and Parcel Dispatched. The groups of events between those points suggest contexts. The **What is Domain-Driven Design?** topic explains how the workshop runs.

### 3.2 Sizing a Context

A context should be big enough to hold a complete business capability and small enough for one team to understand. If people need a glossary to talk inside one context then it is too large. If two contexts must change together for most features then they are probably one context.

### 3.3 Boundaries Move Over Time

Your first map will be partly wrong and that is normal. Businesses change and teams learn. Two signs tell you a boundary should move. If two contexts keep changing together then think about merging them. If one context holds two groups who keep arguing over the meaning of a word then think about splitting it. Moving a boundary is far cheaper while it is only a module boundary. So keep new contexts inside one deployment until their shape has settled.

---

## 4. Contexts Compared With Subdomains and Services

These three words are often mixed up. They belong to different worlds.

| Term | Lives In | Meaning |
|---|---|---|
| Subdomain | The problem space | A part of the business that exists with or without software |
| Bounded context | The solution space | A boundary around one model and its language |
| Microservice | Deployment | A separately deployed unit |

In a clean design one context maps to one subdomain and often to one service. Real life is messier. A context may be split into several services for scaling reasons. In a **Modular Monolith** many contexts run inside one deployment. The rule to remember is that a service should not span two contexts because its model would then lose its single meaning.

---

## 5. One Thing Across Many Contexts

A real medicine still exists once. Contexts must be able to refer to the same thing without sharing a model.

### 5.1 Share Identity and Not Objects

Each context stores its own data and holds only the shared id of the thing. Inventory does not copy the description and Catalog does not know about shelves. If Orders needs a name to print on an invoice it stores a copy taken at order time. That copy is correct on purpose because an invoice must show what was sold even if the name changes later.

### 5.2 Translate at the Border

When data crosses a boundary it is translated into the receiving model. An event should carry facts in a published form and never expose internal fields. The receiver then builds what it needs.

![Orders asks Inventory to reserve 2 of medicine 7741 and Inventory picks the batch with the earliest expiry and replies with batch B42 then sends a Stock Ran Out event to Catalog which marks the medicine as out of stock using its own model](../images/bounded-contexts/flow.png)

*Contexts cooperate using ids and events and not shared objects*

Notice that Orders never learns how shelves work and Catalog never sees a batch number. Each side keeps its own idea of the medicine. The **Domain Events** topic covers how such events are designed.

---

## 6. Context Maps

A **context map** shows all contexts and how they relate. It describes teams and power as much as technology. An **upstream** context influences a **downstream** one because changes flow down from it.

![A context map where Catalog offers an open host service to Orders and Inventory has a customer and supplier link to Orders and Compliance sends published events to Orders while Orders conforms to the payment gateway and Compliance uses an anti corruption layer in front of an old state licence system](../images/bounded-contexts/context-map.png)

*A context map shows who depends on whom and how*

| Pattern | Meaning | When to Use |
|---|---|---|
| Partnership | Two teams plan together and succeed or fail together | Closely linked goals |
| Shared kernel | Two contexts share a small part of a model | Rarely and only with strict care |
| Customer and supplier | Upstream plans around downstream needs | Same company with good relations |
| Conformist | Downstream accepts the upstream model as it is | A large vendor that will not change |
| Anti corruption layer | Downstream translates to protect its model | Old systems or poor models |
| Open host service | Upstream offers one clean API for everyone | Many consumers |
| Published language | A documented shared format | Industry standards and events |
| Separate ways | No integration at all | When linking costs more than it gives |

### 6.1 Reading a Map

Orders cannot change how the payment gateway works so it is a **conformist** and uses the gateway's terms. Compliance reads an old state licence system with confusing codes so it adds an **anti corruption layer**. Inventory is inside the company so Orders can raise needs as a **customer**. The **Anti-Corruption Layer** topic explains that pattern in depth.

A published language can be a whole industry standard. Banks in India integrate through the UPI specification from NPCI and healthcare systems often exchange data with FHIR.

### 6.2 Choosing a Relationship

Three questions usually settle the choice. First ask whether you can influence the other team. If you can then a customer and supplier link or a partnership works well. If you cannot then ask whether their model is good enough. A decent model can be followed as a conformist which saves effort. A poor model deserves a translation layer so that it cannot damage yours. Finally if many teams need your data then offer an open host service with a published language so you do not build a custom link for each one.

---

## 7. Boundaries and Teams

A context works best when one team owns it. Conway's Law says that software copies communication paths. So if two teams share one context their model will slowly split along team lines anyway.

- **One team per context:** one team may own a few small contexts but avoid many teams in one.
- **Language stays local:** teams need not agree on every word across the company.
- **Contracts at the border:** APIs and events are the only agreed surface.
- **Keep the map current:** review it when teams or products change.

---

## 8. Implementing Contexts

A boundary is a logical idea and you can enforce it in several ways.

| Option | How the Boundary Holds | Good For |
|---|---|---|
| Modules in one codebase | Build rules block imports across contexts | Small teams and early stages |
| Separate schemas | Each context reaches only its own tables | Moving toward independence |
| Separate services | A network API and a private database | Independent teams and scaling |

Start with the simplest option that protects the model. Moving a context out later is easy when the boundary is already clean. The **Database per Service** topic covers how data ownership works once contexts become services.

---

## 9. A Worked Example

Here is the Bikaner pharmacy before and after.

> 💡 **Dry Run**
> 
> - **Before:** one medicines table with 94 columns used by five teams.
> - **Change traffic:** about 12 schema changes a month and each waited about two weeks for sign off.
> - **Workshop:** two days of Event Storming with pharmacists and warehouse staff found 4 turning point events.
> - **New contexts:** Catalog with 18 fields and Inventory with 22 and Compliance with 14 and Pricing with 9.
> - **Dropped:** 94 minus 63 leaves 31 columns that were unused or were duplicates.
> - **Shared data:** only the medicine id crosses boundaries plus a few facts in events.
> - **Delivery:** a schema change now touches one team and takes about one day.
> - **Safety:** expiry logic lives only in Inventory so nobody else can change its meaning by accident.
> - **Cost:** Orders now stores a copy of the name and price at purchase and teams must handle event delays of about a second.

| Measure | One Medicine Table | Four Contexts |
|---|---|---|
| Fields per model | 94 | 9 to 22 |
| Wait for a schema change | About 2 weeks | About 1 day |
| Teams affected by a change | All five | Usually one |
| Meaning of expiry | Unclear | One owner |
| Join across everything | Easy | Needs events or composition |

---

## 10. Real World Examples

The idea appears wherever large organisations handle shared words.

| Example | How Contexts Appear |
|---|---|
| Amazon | A product means very different things in catalog and fulfilment and pricing teams |
| Uber | A trip looks different to riders and drivers and payments so domains stay separate |
| Banks | A customer in lending differs from a customer in fraud or marketing |
| Hospitals | A patient in billing differs from a patient in clinical records |

---

## 11. Strengths and Limits

Bounded contexts bring clarity and also ask for some discipline.

| Strengths | Limits |
|---|---|
| Each model stays small and clear | The same data may be stored in several places |
| Teams change their models alone | Reports across contexts need extra work |
| Words have one meaning in each context | Translation code must be written at each border |
| Boundaries guide service design | Finding good boundaries takes real business knowledge |

For a small product with one team a single model is often fine. The value grows with the number of teams and the number of meanings that each important word has picked up.

---

## 12. Common Mistakes

These mistakes blur boundaries and bring the old problems back.

- **One context per table:** contexts are about language and not about storage.
- **Shared entity libraries:** a common Medicine package couples everyone again.
- **Leaking internal fields in events:** consumers then depend on your private model.
- **Large shared kernels:** the shared part keeps growing until it becomes the old monolith.
- **Ignoring team structure:** a boundary that crosses teams will not hold.
- **Boundaries set by technology:** a UI context and a database context reflect layers and not language.
- **No written map:** nobody knows who depends on whom until something breaks.

---

## 13. Questions Interviewers Ask

Bounded contexts come up in most DDD and microservices discussions. These answers cover the usual follow ups.

- **What is a bounded context?** A boundary inside which one model and one language apply.
- **Why not one shared model?** It becomes bloated and coupled and it pleases nobody.
- **How do you find boundaries?** Look for language shifts and different experts and turning point events.
- **Is a bounded context a microservice?** No. It is a model boundary and it may be deployed as one service or live inside a monolith.
- **What is the difference between a subdomain and a context?** A subdomain is part of the business while a context is part of the solution.
- **What is a context map?** A diagram of contexts and the relationships between them.
- **What does conformist mean?** A downstream context accepts an upstream model unchanged.
- **How do contexts share data?** Through ids and APIs and events with translation at the border.

> **Golden Rule**
> 
> Stop looking for one true model. Give each context its own honest language and share only ids and clear contracts at the border.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | One model and language inside a clear boundary |
| Why | A single company wide model fails |
| Signals | Language shifts and different experts |
| Discovery | Turning point events in Event Storming |
| Subdomain | Problem space |
| Context | Solution space |
| Microservice | Deployment unit |
| Sharing | Ids and events and not objects |
| Context map | Shows relationships and power |
| Upstream | Influences downstream |
| Protection | Anti corruption layer |
| Ownership | One team for each context |
