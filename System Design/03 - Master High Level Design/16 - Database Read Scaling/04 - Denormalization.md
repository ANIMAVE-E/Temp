# Denormalization

*Master High Level Design › Database Read Scaling*

Source: https://algorithmxlr8.io/hld/denormalization

A join is not free. Every time a read query has to pull matching rows from a second table, the database does extra work, and at high read volume that extra work adds up into real, measurable latency. Denormalization is the deliberate decision to duplicate some data across tables so a read can get everything it needs from one place, trading write complexity and storage for read speed.

![A normalized schema stores the customer name once and joins to it; a denormalized schema copies the name onto every order row](../images/denormalization/1785284226726-468024958.png)

---

## 1. What Normalization Buys You, And What It Costs

Normalization is the standard relational design discipline of storing each fact exactly once and referencing it everywhere else it is needed. A customer name lives in the customers table, and every order simply stores a customer id pointing back to it. This is a genuinely good default: update the customer name once and every order that references it is automatically up to date, with no risk of two copies ever disagreeing.

The cost shows up at read time. Displaying a single order with the customer name attached now requires a join, and displaying a list of a thousand orders means joining a thousand times, or once with all matching customers, either way it is more work than reading a single flat row would have been. At low query volume this cost is invisible. At high volume, across millions of reads a day, it becomes the thing actually limiting how fast the system responds.

---

### 1.1 Normal Forms, Briefly

The formal rules behind normalization are usually taught as a series of numbered forms, but the practical intuition behind almost all of them boils down to one idea: every fact should be stored in exactly one place, and every column in a table should describe the thing that table is actually about, not some other related thing riding along with it.

A table of orders that also stores the customer address violates that idea, because the address describes the customer, not the order. Splitting it into a separate customers table that the order merely references is what normalization means in practice, and denormalization is the conscious decision to reverse exactly that split for a specific, identified performance reason.

None of this means normalization is a rule to blindly follow either. It is the sensible starting point precisely because it prevents the drift and fan-out problems denormalization later has to manage deliberately, so the right mental sequence is always design normalized first, then denormalize specific, identified hot paths on purpose.

---

## 2. The Core Trade: Read Speed For Write Complexity And Storage

Denormalization does not remove the underlying fact that data has relationships, it just chooses to pay for those relationships at write time instead of at read time. Copying the customer name onto every order row means a read never has to join anywhere, but it also means a customer changing their name now requires updating every single order row that copied it, instead of updating one row in one table.

This is worth stating plainly because it is easy to describe denormalization as if it were free extra speed. It never is. The question worth asking before denormalizing anything is whether the specific data changes rarely and is read constantly, because that is exactly the shape of workload where paying more at write time to save at read time is a clear win rather than a wash.

---

### 2.1 The Storage Cost People Forget To Count

Beyond write complexity, denormalization has a second, quieter cost: every duplicated copy takes up real disk space, and at large scale that adds up. Copying a small customer name onto every order row is trivial, but copying a larger object, or copying anything onto a table with billions of rows, can meaningfully increase storage and backup size.

This is rarely the deciding factor on its own, storage is comparatively cheap, but it is worth including in the estimate rather than assuming denormalization is a pure win with no resource cost at all. A design document that names the storage increase alongside the read-latency improvement reads as more thorough than one that only mentions the upside.

Backup and restore time scales with total data size too, so a large denormalized fan-out can quietly lengthen a disaster recovery window even though nobody explicitly decided to trade recovery speed away when the field was first added.

---

## 3. Common Denormalization Techniques

A handful of patterns cover most real denormalization work, and recognizing them by name makes it much easier to reach for the right one instead of reinventing an ad hoc version each time.

- Duplicating a column, like copying a customer name onto every order row, so a read never needs to join back to the source table.
- Precomputing an aggregate, like storing a running like_count on a post instead of counting likes at read time.
- Embedding a full related object, common in document databases, where an order document contains a nested copy of the shipping address instead of a foreign key to it.
- Storing a redundant summary table shaped exactly like a common query, so that query becomes a single indexed lookup instead of a multi-table join and aggregation.

---

### 3.1 What This Actually Looks Like In A Schema

It helps to see the change in plain schema terms rather than only in the abstract, since the actual modification is usually smaller than the conceptual weight of the decision suggests.

**sql**

```sql
-- Normalized: one join needed to show a customer name on an order
CREATE TABLE customers (id INT PRIMARY KEY, name TEXT);
CREATE TABLE orders (id INT PRIMARY KEY, customer_id INT REFERENCES customers(id));

-- Denormalized: the name travels with the order, no join required
ALTER TABLE orders ADD COLUMN customer_name TEXT;
```

That single added column is the entire schema change. Everything discussed in this topic, the sync strategy, the drift risk, the fan-out concern, is about the consequences of that one extra column, not about the column itself being complicated to add.

Backfilling that new column for existing rows is its own small project, usually a batched update running against historical data during a low-traffic window, since updating millions of existing rows at once can itself put unwanted load on the primary while the migration is in flight.

---

## 4. Keeping Denormalized Data In Sync

The moment data is duplicated, something has to keep the copies from drifting apart, and this is where most of the real engineering effort in denormalization actually goes. There are three broad strategies, and most production systems end up combining more than one.

![Denormalized copies can be kept in sync by a dual write in the same transaction, by an event a consumer reacts to, or by a periodic reconciliation job](../images/denormalization/1785284228731-247520660.png)

A dual write updates the source of truth and the denormalized copy together, ideally in the same transaction so both succeed or both fail as one unit. This is the simplest to reason about but only works cleanly when both pieces of data live in the same database and the same transaction boundary.

An event-driven update publishes a change event when the source data changes, and a separate consumer applies the corresponding update to every denormalized copy asynchronously. This scales better across service boundaries and different databases, at the cost of a short window where the copies are out of sync, similar in spirit to the replication lag covered in read replicas.

**java**

```java
@KafkaListener(topics = "customer-name-changed")
public void onCustomerNameChanged(CustomerNameChangedEvent event) {
    // Denormalized copy lives on every order row for that customer.
    // Update it here instead of joining at read time.
    orderRepository.updateDenormalizedCustomerName(
        event.getCustomerId(),
        event.getNewName()
    );
}
```

A background reconciliation job periodically scans for drift and corrects it, acting as a safety net underneath either of the other two approaches rather than as a primary sync mechanism on its own, since relying on a periodic sweep alone means the data is wrong for however long the interval between runs is.

Whichever mechanism is chosen, it is worth writing down explicitly, in the same place the schema itself is documented, exactly which field is denormalized, exactly what keeps it in sync, and exactly how a future engineer would notice if that sync mechanism ever broke.

---

### 4.1 Handling Partial Failure In A Dual Write

A dual write across two tables in the same database can be wrapped in a single transaction, so either both updates succeed or both roll back together, leaving no possibility of drift from that write path specifically. The dangerous version is a dual write across two different databases or services with no shared transaction, where the first update can succeed and the second can fail, leaving the copies permanently disagreeing until something notices.

![Without a shared transaction, the first update can succeed while the second fails, leaving the source of truth and its copy out of sync](../images/denormalization/1785284230314-256802086.png)

> **The practical fix**
> 
> If a dual write cannot share a transaction, treat the second update as something that must be retried until it succeeds, typically through a durable queue, rather than a best-effort call that is allowed to simply fail silently.

A durable queue between the two writes also has a useful side effect: it naturally absorbs a burst of updates, like a bulk profile import, without hammering the second table with a spike of synchronous writes all at once.

---

## 5. NoSQL And Denormalization By Default

Document databases push denormalization further than relational systems typically do, because they are built around retrieving one document in a single lookup rather than joining across collections. A common decision point is embedding a related object directly inside a document versus storing a reference to it in another collection.

![A document can embed the data it needs directly, or reference another document by id and pay for a second lookup](../images/denormalization/1785284232051-919306467.png)

Embedding is the right choice when the nested data is small, read together with the parent almost every time, and does not change independently very often, like a shipping address on an order. Referencing is the right choice when the related data is large, shared across many parents, or changes independently on its own schedule, like a product catalog entry referenced from thousands of orders.

This decision is usually made once, early, when the document schema is first designed, since changing from embedded to referenced later means migrating every existing document, which is meaningfully more disruptive than adding one column to a relational table.

---

### 5.1 The Same Idea In Wide Column Stores

Wide column databases push this even further by design, encouraging a single table shaped exactly around one specific query pattern, with data duplicated across as many tables as there are important query patterns. A user profile might be duplicated across a table keyed by user id and a completely separate table keyed by email, purely so each specific lookup stays a single, fast, indexed read.

This is the same trade discussed throughout this topic taken to its logical extreme: storage is treated as cheap and abundant, joins are avoided almost entirely, and the design is organized around known access patterns rather than around the abstract shape of the entities themselves.

The practical downside of this style is felt entirely at write time: a single logical update can mean writing to several tables at once, which is exactly the dual write coordination problem covered earlier in this topic, just multiplied across more copies than a typical relational denormalization would create.

---

## 6. A Worked Example

Consider a social feed showing posts with the author name, the author avatar, and a like count next to each one. A fully normalized version joins the posts table to the users table for the author details and runs a count query against a likes table for every single post shown, for every single feed load, for every user browsing the app.

A denormalized version stores the author name and avatar directly on the post row, updated only on the rare occasion a user changes their profile, and stores a running like_count updated incrementally each time a like is added or removed. The feed query becomes a single flat read with no joins and no aggregation, which is the entire reason high-traffic social feeds are built this way rather than computing everything fresh on every load.

---

### 6.1 The Numbers Behind The Feed Example

Say the feed is loaded two thousand times per second at peak, each load showing twenty posts. The normalized version needs a join to users for every post shown, roughly forty thousand row lookups per second just for author details, plus a live count query against a likes table for each of those twenty posts, another forty thousand aggregation queries per second.

The denormalized version turns that same peak load into forty thousand flat row reads per second with no join and no aggregation at all, because the author name and the like count are already sitting on the post row. The write side absorbs the cost instead: a like or unlike action does one small increment to a counter, and a profile update does one update fanned out to that user posts, both far rarer events than a feed load, which is exactly the asymmetry that makes this trade worth making here.

It is worth sanity checking these numbers against actual production metrics rather than trusting a rough estimate forever, since real traffic patterns, like a small number of extremely popular posts, can concentrate load in ways an average-case calculation does not capture on its own.

---

## 7. When Denormalization Goes Wrong

The most common failure is silent drift: a sync path gets missed in one code path, an event consumer falls behind or crashes without anyone noticing, and the denormalized copy slowly diverges from the source of truth without any error being thrown anywhere. The system keeps running, it just starts quietly returning wrong answers.

The second common failure is underestimating the update fan-out. Denormalizing a piece of data that is duplicated across a small, bounded number of rows is manageable. Denormalizing something duplicated across an unbounded, ever-growing number of rows, like copying a category name onto every product in a catalog with millions of items, turns a routine rename into a massive, slow update touching every one of those rows.

> **A useful guardrail**
> 
> Before denormalizing a field, ask how many rows would need to change if the source value changes, and how often that source value actually changes. A field that changes often and fans out to millions of rows is a poor candidate no matter how much it would speed up reads.

---

### 7.1 Detecting Drift Before Customers Do

Because drift is silent by nature, finding it requires actively looking rather than waiting for a symptom to surface. The simplest detector is a periodic query that compares the denormalized copy against the current source of truth and reports any mismatch.

**sql**

```sql
-- Reconciliation sweep: find orders whose copy disagrees with the source
SELECT o.id, o.customer_name AS copy, c.name AS source
FROM orders o
JOIN customers c ON c.id = o.customer_id
WHERE o.customer_name <> c.name
LIMIT 100;
```

> **Turn this into an alert, not a manual chore**
> 
> Running a drift check by hand once is a debugging session. Running it on a schedule with an alert on any nonzero result is what actually catches a sync bug within minutes instead of within a customer complaint.

A drift check like this also doubles as a regression test after any change to the sync path itself. Running it right after deploying a change to the event consumer or the dual write logic catches a broken sync mechanism immediately, rather than days later once enough drift has accumulated to be noticeable.

---

## 8. Denormalization Versus Caching Versus Materialized Views

These three are easy to blur together because they all trade write cost or storage for read speed, but they solve the problem at different layers. Denormalization changes the schema itself, duplicating data permanently inside the primary tables that the application reads and writes directly.

A cache sits entirely outside the database, holding a temporary copy that can be evicted or expired and rebuilt from the source of truth at any time without any schema change at all. A materialized view is a database-managed, precomputed result of a query, refreshed on a schedule or on demand, that lives alongside the normalized tables rather than duplicating fields inside them. Denormalization is a permanent structural decision, a cache is a temporary and disposable one, and a materialized view is a precomputed, database-owned middle ground between the two.

| Dimension | Denormalization | Cache | Materialized view |
|---|---|---|---|
| Where it lives | Inside the primary schema | Outside the database entirely | Inside the database, alongside normalized tables |
| Who keeps it fresh | Application code, on every write | Application code, on write or expiry | The database, on a refresh schedule or trigger |
| What happens if it is lost | Data loss; it was the only copy | Rebuilt from the source on the next read | Rebuilt by rerunning the defining query |

> **Why the middle row matters most**
> 
> The question of who is responsible for freshness is the single biggest practical difference between these three. Denormalization puts that burden squarely on application code, which is exactly why the sync strategies covered earlier in this topic matter so much.

A useful rule of thumb when a team is unsure which of the three to reach for is to start with a cache, since it is the easiest to add and the easiest to remove, and only move to a materialized view or true denormalization once the access pattern has proven stable and the cache alone is not enough.

---

## 9. Common Anti-Patterns

- Denormalizing a field before confirming the join it avoids is actually a measured bottleneck, adding sync complexity for a problem that did not exist yet.
- Building a dual write across two different databases with no shared transaction, silently accepting that they can partially fail and drift.
- Denormalizing data that changes frequently and fans out to a huge number of rows, turning cheap writes into expensive ones.
- Having no reconciliation or drift-detection process at all, so the first sign of a sync bug is a customer complaint.

---

### 9.1 Real-Time Versus Batch Denormalization

So far this topic has focused on keeping a denormalized copy fresh within seconds, but a large amount of real-world denormalization deliberately does not do that. Overnight batch jobs commonly rebuild wide, heavily denormalized reporting tables from scratch on a schedule, accepting that the data is up to a day old in exchange for a job that is simple, restartable, and never has to handle partial failure gracefully, since it just reruns from clean source data next time.

This is the right choice whenever the consumer of the data, typically a dashboard or a report, does not need up-to-the-second freshness in the first place. Reaching for real-time sync when a nightly batch rebuild would have been good enough adds meaningful operational complexity, drift risk, and on-call burden for a freshness guarantee nobody actually asked for.

A useful question when scoping any new denormalized field is simply asking how fresh the consumer of that field actually needs it to be, in plain language, before picking a sync mechanism. That answer usually makes the choice between real time and batch obvious rather than a difficult architectural debate.

---

## 10. Real-World Examples

| System | What is denormalized |
|---|---|
| E-commerce order history | Customer name and shipping address copied onto the order row so historical orders display correctly even after a customer edits their profile |
| Social feeds | Author details and like or comment counts copied onto the post so a feed loads with a single flat read |
| Document databases | Related objects embedded directly inside a parent document to avoid a second lookup on every read |
| Search indexes | A fully denormalized, flattened copy of many tables built specifically so search queries never need a join |

---

### 10.1 Denormalization Inside CQRS

Command Query Responsibility Segregation, usually shortened to CQRS, formalizes this entire topic into an architecture. Writes go through a write model that only cares about correctly recording what happened, often as a stream of events, while one or more separate read models are built specifically to answer particular queries fast, each one a purpose-built denormalized projection of the same underlying events.

![The same stream of write-side events can project into multiple independent, purpose-built denormalized read models](../images/denormalization/1785284233677-70321408.png)

> **Why this is worth knowing by name**
> 
> Recognizing that a feed table, a search index, and a reporting table can all be different denormalized projections of the same source events, rather than three unrelated ad hoc hacks, is a genuinely strong signal in a system design interview.

This also means a read model can be thrown away and rebuilt entirely from the event stream at any time, which is a much stronger safety property than an ad hoc denormalized column, since the events themselves remain the single, complete source of truth underneath every projection.

---

## 11. HLD Interview: How to Talk About This

Denormalization comes up whenever an interview pushes on read scaling past what indexing and replicas alone can fix, and a strong answer treats it as a deliberate, named trade rather than a vague performance trick. Naming exactly what gets duplicated, exactly what keeps it in sync, and exactly what happens when that sync briefly falls behind demonstrates the same judgment an interviewer is really testing for.

It is also worth being upfront about when you would not reach for it. Denormalizing everything by default is not a sign of expertise, it is a sign of not having thought about the write-side cost. The stronger signal is describing a specific, measured read pattern, the specific fields that rarely change, and only then proposing to duplicate exactly those fields.

> Normalize until it hurts, denormalize until it works, and know exactly which fields you are duplicating and why.

---

### 11.1 A Common Follow-Up Question

A frequent follow-up asks how you would migrate an existing normalized table to a denormalized shape without downtime. The honest sequence is adding the new column as nullable, backfilling it in batches from the source of truth, switching writes to populate it going forward, verifying the two agree with a drift check, and only then switching reads over, keeping the old join path as a fallback until confidence is high.

The key detail interviewers listen for in that answer is the drift check step. Skipping straight from backfill to switching reads over, with no verification in between, is the version of this migration that quietly ships a bug.

---

## Key Takeaways

- Denormalization duplicates data to avoid joins at read time, trading that speed for write complexity and storage.
- Good candidates are fields that change rarely and are read constantly; bad candidates change often and fan out to many rows.
- Sync strategies are dual writes, event-driven updates, and background reconciliation, often used together.
- Document databases lean on embedding versus referencing as their version of this same trade.
- Denormalization, caching, and materialized views all trade write cost for read speed but live at different layers: schema, temporary copy, and precomputed query result.
- The real risk is silent drift between copies, which needs active detection, not just a sync mechanism assumed to always work.
