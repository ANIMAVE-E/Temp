# Aggregates

*Master High Level Design › Domain-Driven Design*

Source: https://algorithmxlr8.io/hld/aggregates

A wholesale platform in Aligarh sells locks and hardware to about 8,000 retailers. Salespeople build purchase orders for their shops. One business rule says a single order must never go above ₹5 lakh without manager approval.

The system kept breaking that rule. Two salespeople sometimes edited one order at the same time. Each read a total of ₹4.6 lakh and added an item worth ₹30,000. Each check passed and both saves went through. The order ended at ₹5.2 lakh and nobody had approved it. Other code wrote straight into the order_lines table and skipped the check completely.

Performance was bad too. The team had built one Customer object that held all orders and all payments. Changing a phone number loaded 40,000 rows and took almost 2 seconds. Saving locked so many rows that deadlocks hit about 60 times a day.

The team redrew the design around **aggregates**. An Order became one protected unit with its lines inside. Nobody could touch a line except through the Order and every save checked a version number. Customer shrank to a small profile. The cap has not been broken since and most operations now take a few milliseconds.

![Other code reaches a Purchase Order only through the aggregate root which owns its line items and a delivery address value object while it refers to the Customer and Product aggregates by id only](../images/aggregates/overview.png)

*All changes pass through the root and other aggregates are held by id*

This topic explains **aggregates** from Domain-Driven Design. You will learn what an aggregate is and why it has a root. You will also learn the design rules that keep aggregates small and how version numbers protect them under concurrent edits. Finally you will see how to handle rules that cross aggregates and how aggregates fit databases and microservices.

---

## 1. What Is an Aggregate?

An aggregate is a cluster of related objects that is treated as one unit for data changes. It has a boundary and one entity at the top called the **aggregate root**. Outside code may hold a reference only to the root and every change must pass through it.

An aggregate exists to protect **invariants**. An invariant is a business rule that must be true at every moment such as an order total never going above its cap. Because all changes pass through the root it can check the rule each time. Any change is saved as one transaction so the unit is never left half updated.

> 💡 **Think of a PNR on Indian Railways**
> 
> A PNR can hold up to six passengers. You cannot walk to the counter and change passenger 3 as if that passenger existed alone. You give the PNR and every change goes through it.
> 
> If you cancel one passenger the PNR recalculates the refund and updates the chart for the whole group. The PNR keeps the booking consistent. The train itself is separate and the PNR only refers to it by number.
> 
> **The PNR is the aggregate root and the passengers sit inside it. The train is another aggregate that is held only by its number.**

---

## 2. The Parts of an Aggregate

An aggregate uses a few simple building blocks.

| Part | Role | Order Example |
|---|---|---|
| Aggregate root | The only entry point and the guardian of rules | Purchase Order |
| Inner entities | Have identity inside the aggregate only | Line items |
| Value objects | Descriptive values that cannot change | Money and Delivery Address |
| Invariants | Rules that must always hold | Total at or below ₹5 lakh |
| Boundary | Defines what is saved together | The order and its lines |

Outside code calls actions such as add item or submit on the root. It never edits a line directly. In a rich model the root refuses bad actions. The **What is Domain-Driven Design?** topic explains how this differs from an anemic model where anyone can set any field.

---

## 3. Four Rules for Design

Vaughn Vernon gave four rules that have become the standard advice.

1. **Protect true invariants inside the boundary:** put together only what must be consistent at the same instant.
2. **Design small aggregates:** smaller units load faster and conflict less.
3. **Refer to other aggregates by id:** never hold a direct object reference to another aggregate.
4. **Use eventual consistency outside the boundary:** one transaction changes one aggregate and other aggregates follow later.

---

## 4. Finding the Right Boundary

Do not draw boundaries from how data looks. Start with the rules. For each rule ask whether it must be true right now or whether it can become true shortly after.

| Rule | Must It Be Immediate? | Where It Lives |
|---|---|---|
| Order total at or below ₹5 lakh | Yes | Inside Order |
| Each line has a quantity above zero | Yes | Inside Order |
| Payments add up to the invoice | Yes | Inside Invoice |
| Customer total stays under credit limit | Yes but per reservation | Inside Credit Account |
| Stock count falls after an order | Can follow shortly | Separate Inventory aggregate |
| Loyalty points after payment | Can follow shortly | Separate Loyalty aggregate |

Ask the business how much delay is acceptable. People often say immediately out of habit. When you ask what really goes wrong if stock falls one second later the answer is usually nothing serious.

### 4.1 Size Has a Cost

Large aggregates feel safe because everything is consistent. They bring three problems.

- **Slow loads:** every change must read the whole unit.
- **More conflicts:** two unrelated edits collide because they touch one unit.
- **Big locks:** long transactions and deadlocks appear.

![A Customer aggregate with 40,000 order rows and every payment is split into smaller aggregates for Customer profile and Credit Account with limit and balance and Order with lines and total and Payment with amount and status](../images/aggregates/split.png)

*One large aggregate splits into small ones that rarely collide*

### 4.2 How Small Is Too Small?

Splitting has a limit. If a rule must hold across two aggregates at every moment then they should not be separate. The test is simple. If you find yourself wanting one transaction across two aggregates very often then your boundary is probably wrong.

---

## 5. Handling Concurrent Changes

Two people can load one aggregate at the same time. Without protection the second save silently overwrites the first and the invariant breaks.

![Two salespeople load the same order at version 7 with total 4.6 lakh and the first adds a 30,000 item which saves as version 8 then the second tries with version 7 and gets a conflict and reloads and sees 5.2 lakh is above the cap so the change is refused](../images/aggregates/version.png)

*A version number stops a lost update*

The usual answer is **optimistic locking**. Each aggregate has a version number. A save succeeds only if the version in the database still matches what was loaded. A failed save means someone else got there first so the code reloads and runs the rule again. The whole aggregate carries one version so a change to any line counts as a change to the Order. The **Optimistic vs Pessimistic Locking** topic covers this in more depth.

Keep the rule check inside the transaction that saves. If the check runs in one place and the save in another then a gap remains. In a small aggregate conflicts are rare and a simple retry usually solves them.

### 5.1 The Life of One Change

1. The application loads the aggregate by id through its repository.
2. It calls an action on the root such as add item.
3. The root checks every rule and refuses a bad change.
4. The repository saves the whole unit with a version check.
5. Any events are saved in the same transaction for later publishing.

### 5.2 Hot Aggregates

Sometimes one aggregate gets far more writes than others. A flash sale on one product or a very popular show can make retries pile up. Three ideas help. Split the aggregate into smaller parts such as one per seat block. Send all commands for one aggregate through a single queue partition so that they run one at a time. Or reserve items in small batches ahead of time so that most requests avoid the shared counter. The **Hot Partitions** topic covers the same problem at the storage level.

---

## 6. References Between Aggregates

An Order holds a customer id and a product id and not a Customer object. This small choice has large effects.

- **Loading stays small:** an Order never pulls in a whole product catalog.
- **Transactions stay small:** nobody can edit a Customer through an Order by accident.
- **Services can split later:** an id works across a network while an object reference does not.
- **Shards can spread:** different aggregates can live on different machines.

Copy values into the aggregate when history matters. A line item stores the unit price at purchase. If the catalog price rises tomorrow the old order must not change.

---

## 7. Rules That Cross Aggregates

One transaction should change one aggregate. Real processes touch several so you need other tools.

### 7.1 Domain Events

When an Order is placed it raises an Order Placed event. Inventory reacts and reserves stock in its own transaction a moment later. If the event is lost the systems drift so save it reliably using the transactional outbox from the **Database per Service** topic. The **Domain Events** topic covers this in full.

### 7.2 Sagas

Longer flows need coordination and undo steps. Placing an order may reserve credit and then stock and then take payment. A saga runs each step as its own transaction and compensates if a later step fails.

### 7.3 Modelling a Shared Limit

A tricky case is a rule across many aggregates. A retailer's total unpaid orders must stay under a credit limit. Loading all orders to check that would rebuild the giant Customer.

The better answer is to model the limit as a small aggregate of its own. A **Credit Account** holds the limit and the amount reserved. To place an order the system asks the Credit Account to reserve the amount. That one small aggregate protects the rule with its own version number. The same idea applies to a seat count or a coupon that has limited uses. If a rule is truly important give it an aggregate of its own.

---

## 8. Aggregates and Storage

An aggregate is a natural unit for saving and for scaling.

| Topic | How Aggregates Help |
|---|---|
| Repositories | One repository per aggregate root and it loads and saves the whole unit |
| Document databases | One aggregate maps well to one MongoDB document |
| Relational databases | Several tables saved in one transaction |
| Sharding | The aggregate id is a natural shard key |
| Event sourcing | Each aggregate has its own stream of events |
| Microservices | Each service owns a set of aggregates |

Reads are different. A screen listing orders with customer names should not load full aggregates. Use a separate query or read model for that. Aggregates exist to protect writes. The **CQRS** topic explains why reads and writes can use different models.

---

## 9. A Worked Example

Here is the Aligarh platform before and after.

> 💡 **Dry Run**
> 
> - **Load:** 8,000 retailers and about 3,000 orders a day with about 25 lines each.
> - **Old Customer object:** up to 40,000 rows loaded in about 1.8 seconds to change a phone number.
> - **Old conflicts:** about 60 deadlocks a day and about 2 orders a week crossed the ₹5 lakh cap.
> - **New Order:** the root plus about 25 lines loads in about 8 ms.
> - **The cap:** ₹4.6 lakh plus ₹30,000 gives ₹4.9 lakh which saves as version 8. The second add sees version 8 and reloads. ₹4.9 lakh plus ₹30,000 is ₹5.2 lakh so it is refused.
> - **Conflicts now:** about 4 a day and each one is solved by a reload and retry.
> - **Credit limit:** a Credit Account with only the limit and the reserved amount loads in about 2 ms.
> - **Inventory:** stock falls about 1 second after the order through an event.
> - **Trade off:** a shop may see stock that was reserved a second ago so the warehouse step keeps a final check.

| Measure | Large Customer Object | Small Aggregates |
|---|---|---|
| Rows loaded for a change | Up to 40,000 | About 26 |
| Time to load | About 1.8 seconds | About 8 ms |
| Deadlocks per day | About 60 | Close to zero |
| Cap violations | About 2 a week | None |
| Stock update | Immediate | About 1 second later |

---

## 10. Where You See Aggregates

Many everyday systems follow this shape even if nobody uses the word.

| Domain | Aggregate Root | Inside | Rule It Protects |
|---|---|---|---|
| E-commerce | Order | Line items | Totals and status changes |
| Banking | Account | Pending holds | Balance cannot go below zero |
| Ride hailing | Trip | Stops and fare parts | One driver per trip |
| Ticketing | Show | Seats in a block | One seat cannot be sold twice |
| Insurance | Claim | Claim items | Payout within the sum insured |

---

## 11. Strengths and Limits

Aggregates give strong safety in exchange for some design care.

| Strengths | Limits |
|---|---|
| Business rules always hold | Rules across aggregates need events or sagas |
| Clear transaction boundaries | Some views are briefly out of date |
| Small and fast writes | Reads need separate models |
| Natural unit for shards and services | Drawing good boundaries takes experience |

---

## 12. Common Mistakes

These mistakes turn a useful pattern into a burden.

- **Aggregates that mirror tables:** a boundary should follow rules and not joins.
- **One giant aggregate:** the Customer that holds everything.
- **Editing inner objects directly:** a line is changed without passing through the root.
- **Object references between aggregates:** loading one pulls in many.
- **Two aggregates in one transaction:** locks grow and the design cannot split later.
- **Loading aggregates for list screens:** reads become slow for no reason.
- **No version check:** concurrent saves quietly lose changes.

---

## 13. Questions Interviewers Ask

Aggregates come up in DDD rounds and in discussions of consistency. These answers cover the usual follow ups.

- **What is an aggregate?** A cluster of objects treated as one unit for changes with a single root.
- **What is the aggregate root?** The one entity that outside code can reach and that protects the rules.
- **What is an invariant?** A business rule that must be true at all times.
- **Why keep aggregates small?** Faster loads and fewer conflicts and smaller transactions.
- **How do you handle concurrent edits?** Optimistic locking with a version number on the aggregate.
- **Why refer by id?** It keeps transactions small and lets aggregates live on different machines.
- **How do you change two aggregates?** One transaction each joined by domain events or a saga.
- **How would you enforce a credit limit across orders?** Model a small Credit Account aggregate that reserves the amount.

> **Golden Rule**
> 
> Draw the boundary around a rule that must always hold. Keep it as small as that rule allows and let everything else catch up through events.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | One unit of consistency for changes |
| Root | The only entry point |
| Invariant | A rule that must always be true |
| Rule one | Protect true invariants inside |
| Rule two | Keep aggregates small |
| Rule three | Refer to others by id |
| Rule four | Eventual consistency outside |
| Transaction | One per aggregate |
| Concurrency | Optimistic locking with a version |
| Shared limits | Give the rule its own aggregate |
| Reads | Use separate query models |
| Storage | Good shard key and document shape |
