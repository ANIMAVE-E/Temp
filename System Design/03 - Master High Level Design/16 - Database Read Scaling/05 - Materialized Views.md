# Materialized Views

*Master High Level Design › Database Read Scaling*

Source: https://algorithmxlr8.io/hld/materialized-views

Some queries are just expensive no matter how well the tables are indexed, joining several large tables together and aggregating millions of rows into a summary. Running that query fresh on every single request is wasteful when the answer barely changes minute to minute. A materialized view runs the expensive query once, stores the result as if it were its own table, and lets every subsequent read hit that stored result instead of recomputing it.

![An expensive join and aggregation is computed once and stored as a materialized view, so ordinary reads become a fast flat scan](../images/materialized-views/1785284531363-13753932.png)

---

## 1. What a Materialized View Actually Is

A materialized view is defined by a query, exactly like a regular view, but unlike a regular view it actually executes that query and physically stores the resulting rows on disk. Reading from it afterward means reading stored data directly, with no recomputation at all, right up until something explicitly tells the database to refresh it.

This makes a materialized view behave, from the read side, exactly like an ordinary table. It can be indexed, it can be joined against, and it can be queried with a normal SELECT, which is a large part of its appeal: none of the application code reading it needs to know or care that it is looking at a precomputed result rather than a live table.

It helps to think of a materialized view as a snapshot with a name, one that the database knows how to retake on command, rather than as a mysterious separate kind of database object with its own unfamiliar rules.

---

### 1.1 What Gets Stored, Exactly

The stored result is ordinary rows and columns on disk, exactly the same physical shape as a regular table, which is why it can be indexed like one. Adding an index to a materialized view speeds up reads against it in precisely the same way indexing any other table would, and is almost always worth doing for a view read frequently, since the view existing at all implies its read pattern matters.

This also means a materialized view takes up its own disk space, separate from the base tables it was computed from. For a small aggregated summary table that space is negligible, but a materialized view that stores something closer to a full denormalized copy of a large dataset can meaningfully add to total storage, the same consideration raised for denormalization more broadly.

It is worth checking storage growth for any materialized view the same way you would for a denormalized column, particularly for views built over time-series data that keeps growing, since a view defined over an unbounded date range keeps getting larger every single refresh unless it is deliberately scoped to a rolling window.

---

## 2. Materialized View Versus Regular View

A regular view is nothing more than a saved query. Every time it is read, the database runs the underlying query fresh against current data, which means a regular view is always perfectly up to date but pays the full cost of the underlying query on every single read, exactly as if that query had been written out by hand.

A materialized view inverts that trade. It pays the cost once, at refresh time, and every read afterward is cheap, at the price of the data potentially being out of date by however long it has been since the last refresh. Choosing between the two is really a question of how expensive the underlying query is and how fresh the answer genuinely needs to be, not a question of which one is generally better.

**sql**

```sql
CREATE MATERIALIZED VIEW daily_sales_summary AS
SELECT date_trunc('day', o.created_at) AS day,
       COUNT(*) AS order_count,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY 1;

CREATE UNIQUE INDEX ON daily_sales_summary (day);

-- Rebuilds the view without blocking reads against it
REFRESH MATERIALIZED VIEW CONCURRENTLY daily_sales_summary;
```

A regular view still earns its place even where a materialized view could technically be used, whenever the underlying query is already cheap or the data changes too often for any refresh interval to feel meaningfully fresh, since there is no point paying refresh overhead for a view that would need to refresh every few seconds to stay useful.

---

### 2.1 A Worked Cost Comparison

Say the underlying aggregation query takes eight hundred milliseconds to run against the full order history, and the dashboard using it is viewed four hundred times an hour. A regular view pays that eight hundred milliseconds on every single one of those four hundred views, roughly five minutes of total database time every hour spent recomputing an answer that barely changed between requests.

A materialized view refreshed once every five minutes pays that same eight hundred milliseconds twelve times an hour, under ten seconds of total database time, while every one of the four hundred dashboard views reads the stored result in a few milliseconds instead. The total work done by the database drops by roughly two orders of magnitude, and the price paid for that drop is a data freshness window of up to five minutes.

This kind of estimate is worth writing down before building the view, not after, since it is the number that actually justifies the operational cost of maintaining a refresh job. A gain that looks obvious in hindsight is much easier to defend upfront when it is backed by real numbers instead of intuition.

---

## 3. Refresh Strategies

Because a materialized view can go stale, something has to decide when and how it gets refreshed, and databases generally offer a few different approaches.

![A materialized view can be refreshed by recomputing everything, by applying only what changed, or on a fixed schedule regardless of changes](../images/materialized-views/1785284533741-272186880.png)

A full refresh reruns the entire defining query from scratch and replaces the whole view, which is simple and always correct but can be slow and resource-intensive for a large view, and some databases briefly lock the view or make it unavailable while a full refresh runs unless a concurrent refresh mode is used instead.

An incremental refresh tracks what changed in the base tables since the last refresh and updates only the affected rows in the view, which is far cheaper for a view where only a small fraction of the data changes between refreshes, but it requires the database or the application to correctly track exactly which changes affect which view rows, which is genuinely harder to build and not every database supports it for every kind of query.

A scheduled refresh simply runs on a timer, every few minutes or once a night, independent of how much the underlying data actually changed in that window. This is the simplest option operationally and is a very common choice for reporting and analytics views where a predictable, bounded staleness is perfectly acceptable.

None of these three strategies is universally correct, and production systems commonly mix them: a fast, cheap incremental refresh running frequently, backed by an occasional full refresh overnight to correct any small drift the incremental path might have missed.

---

### 3.1 Concurrent Refresh: Not Locking Readers Out

A naive full refresh commonly works by clearing the view and rebuilding it in place, which means a read arriving mid refresh can see a partially rebuilt or entirely empty result. A concurrent refresh mode instead builds the new result set alongside the existing one and swaps them atomically once the new version is complete, so every read sees either the fully old or the fully new version and never anything in between.

![A plain refresh can make the view briefly unreadable; a concurrent refresh keeps serving the old version until the new one is fully ready](../images/materialized-views/1785284535516-12763890.png)

> **There is a real cost to this safety**
> 
> A concurrent refresh needs enough extra disk space to hold both the old and new versions at once during the swap, and it generally requires a unique index on the view to work at all. That trade is almost always worth it for any view read frequently enough to matter.

---

### 3.2 What Incremental Refresh Looks Like In Practice

An incremental refresh needs some way of knowing exactly what changed since the last run, commonly a change log or a timestamp column on the base tables that the refresh job can filter on. Only the rows affected by that specific set of changes get recomputed, rather than the entire view being rebuilt from the full base tables every time.

![Tracking exactly what changed lets a refresh update only the affected rows instead of recomputing the whole view](../images/materialized-views/1785396523081-611766782.png)

The saving scales with how small the change is relative to the whole dataset. Refreshing incrementally after one new order among ten million existing rows is dramatically cheaper than a full recompute. Refreshing incrementally after a bulk import that touched half the table may not save much at all, and a full refresh can end up simpler and just as fast in that specific case.

Not every database supports incremental refresh for every kind of query either. Aggregations with certain kinds of functions, or views involving complex joins across many tables, sometimes only support a full refresh, which is worth checking early rather than assuming incremental refresh is always available as an option.

---

## 4. Staleness And How To Reason About It

![A read against a materialized view returns the totals as of the last refresh, not the current instant, until the next refresh runs](../images/materialized-views/1785284538792-162155507.png)

Staleness in a materialized view is not a bug to be embarrassed about, it is the entire mechanism the performance gain comes from, and the right response is naming the staleness window explicitly rather than pretending it does not exist. A dashboard refreshed every five minutes should say so, plainly, somewhere a viewer can see it, rather than presenting numbers with the implied confidence of a live query.

> **The question that actually matters**
> 
> Not "is this view stale" but "is this view stale by more than the consumer of this data can tolerate". A financial reconciliation report tolerates almost no staleness. A weekly trends dashboard tolerates a great deal. The refresh strategy should be chosen to match that tolerance, not set to the fastest option by default regardless of need.

---

### 4.1 Monitoring Refresh Age

Because staleness is the central risk of this pattern, it deserves the same treatment as replication lag covered elsewhere in this section: a number that is actually monitored, not just assumed to be fine. Most databases expose when a materialized view was last refreshed, and that value is worth checking directly rather than guessing.

**sql**

```sql
-- PostgreSQL: how long ago was this view last refreshed
SELECT schemaname, matviewname, last_refresh
FROM pg_stat_user_tables
JOIN pg_matviews USING (schemaname, matviewname)
WHERE matviewname = 'daily_sales_summary';
```

> **Alert on this the same way you would alert on replica lag**
> 
> A materialized view whose refresh job silently stopped running is functionally identical to a replica that fell permanently behind: it keeps answering queries, it just answers them with data that gets more wrong every day nobody notices.

This kind of check is cheap enough to run every minute, and pairing it with the same kind of alerting used for replica lag means one shared on-call playbook covers both kinds of staleness rather than treating them as unrelated problems that each need their own monitoring setup.

---

## 5. Where Materialized Views Shine

- Analytics dashboards that aggregate large volumes of historical data into charts and summary numbers.
- Leaderboards and rankings computed by sorting and aggregating across a large table.
- Reports that join many tables together in ways that would be a heavy, multi-table query if run live on every page load.
- Any read pattern that is queried far more often than the underlying data actually changes.

Notice the common thread across every example: the query is read far more often than the source data meaningfully changes. That ratio, reads per meaningful change, is really the single number worth checking before deciding a materialized view is the right tool at all.

---

### 5.1 When Not To Use One

A materialized view is a poor fit for data that genuinely needs to be correct to the second, like an account balance immediately after a transaction, since a viewer would be reading a number that could be plainly, visibly wrong. It is also a poor fit for a query that is already cheap, since the operational overhead of managing a refresh schedule is not worth paying for a query that was never a bottleneck in the first place.

A useful test before adding one is asking whether the underlying query has actually been measured as slow and actually runs often enough for that cost to matter in aggregate. Reaching for a materialized view on a query that runs twice a day, however slow, solves a problem that was never really a problem.

The same test applies in reverse when deciding whether to remove one. A materialized view that was added for a report nobody looks at anymore is pure maintenance overhead, still consuming refresh compute and storage for a query result nothing reads, and is worth periodically auditing away.

---

## 6. A Worked Example

Consider a seller dashboard showing daily revenue and order counts going back a year. Computed live, this means joining orders to order_items and aggregating potentially millions of historical rows every time any seller opens their dashboard, an enormous amount of repeated work for numbers that only change once, when today handful of new orders come in.

A materialized view refreshed every few minutes turns that same dashboard load into a single indexed read against a small, pre-aggregated table with one row per day. The heavy aggregation work happens once per refresh interval, shared across every seller who happens to view their dashboard in that window, instead of being repeated fresh for each individual page load.

---

### 6.1 Chaining Materialized Views

A materialized view can itself be the base for another materialized view, which is a natural way to build up from fine-grained to coarse-grained summaries without recomputing everything from raw data at every level. A daily sales summary can feed a monthly rollup, which is far cheaper to compute from three hundred and sixty five pre-aggregated daily rows than from the original millions of individual order line items.

![A coarser materialized view can be built on top of a finer one instead of recomputing from raw base tables every time](../images/materialized-views/1785396523082-107751152.png)

The trade-off is that staleness compounds down the chain. The monthly rollup is only as fresh as the daily summary it depends on, plus whatever additional delay its own refresh adds on top, so a chain of materialized views needs its staleness budget thought through end to end rather than one layer at a time.

A practical guardrail for a chain like this is capping it at two or three levels. Beyond that, tracing why a top-level number looks wrong means walking back through several layers of dependent refreshes, and the debugging cost starts to outweigh the compute saved by chaining further.

---

## 7. Materialized Views, Denormalization, And Caching

This topic sits right next to denormalization and caching, and the short version of the distinction, covered in full in the denormalization topic, is that a materialized view is a database-managed, precomputed query result living alongside the normal tables, refreshed by the database itself rather than by application code reaching in to keep two copies of data in sync by hand.

That makes a materialized view the natural choice whenever the thing being precomputed is genuinely the result of a query, an aggregation or a join, rather than a simple duplicated field. Denormalization tends to fit better for a single copied value living on a row that is read constantly; a materialized view tends to fit better for an entire precomputed report or summary table.

---

### 7.1 A Quick Decision Guide

- The value is a single field that rides along with a row read constantly and changes rarely: denormalization.
- The value is the result of an expensive query, join, or aggregation, and can be computed by the database on a schedule: materialized view.
- The value can be reconstructed from the source at any time and does not need to survive being thrown away: a cache.

These are starting heuristics, not rigid boundaries, and real systems frequently combine more than one of the three for different parts of the same feature.

These three techniques are also not mutually exclusive within a single feature. A dashboard might read from a materialized view for its heavy historical aggregation, while a small cache sits in front of that view to absorb repeated identical requests within the same few seconds, and a denormalized counter elsewhere shows a live-feeling number for the current day that has not made it into the view yet.

---

## 8. Real-World Tools

| System | Support |
|---|---|
| PostgreSQL | Native CREATE MATERIALIZED VIEW with manual or scheduled REFRESH, including a concurrent mode that avoids blocking reads |
| Cloud data warehouses | Materialized views that the query engine can automatically substitute in place of the base tables when a matching query is detected |
| Analytics engineering tools | Scheduled batch jobs that build denormalized, materialized-view-like tables as part of a larger transformation pipeline |
| Distributed databases | Purpose-built materialized view features that automatically keep a separate table in sync with a defining query |

---

### 8.1 Automatic Query Rewrite

Some database engines, especially cloud data warehouses, take this a step further with automatic query rewrite. A query written against the original base tables, with no mention of the materialized view at all, gets silently redirected by the optimizer to read from a matching materialized view instead, if the optimizer determines the view already contains the answer.

![A query written against the base tables can be transparently served from a matching materialized view without the query itself changing](../images/materialized-views/1785396523083-99401071.png)

> **Why this is a big deal operationally**
> 
> It means adding a materialized view can speed up existing, unmodified application queries with no code change at all, purely by giving the optimizer an option it can choose to use. This is a meaningfully different experience than PostgreSQL, where the application must explicitly query the view by name.

Relying on this transparently only works when the optimizer actually keeps the view up to date with strict enough guarantees for the consumer, so it is still worth knowing whether a given warehouse rewrite feature honors a strict freshness requirement or an approximate one before trusting it for anything sensitive.

---

## 9. Common Anti-Patterns

- Refreshing a large materialized view far more often than any consumer actually needs, burning compute for freshness nobody asked for.
- Using a blocking refresh mode on a view that is read constantly, causing visible slowdowns or unavailability during every refresh.
- Building a materialized view for a query that is already fast, adding refresh complexity for no real benefit.
- Never telling users or downstream consumers how stale the view can be, leaving them to assume it is always live.

Each of these is really the same underlying mistake in a different costume: treating the refresh mechanism as an afterthought instead of a first-class part of the design, sized and monitored with the same care given to the query it is replacing.

---

### 9.1 Choosing A Refresh Interval

Picking a refresh interval is a negotiation between two costs: refreshing too often wastes compute recomputing a result that has barely changed, and refreshing too rarely leaves data stale beyond what the consumer can tolerate. A reasonable starting point is picking the loosest staleness window the consumer will actually accept, then refreshing somewhat more often than that as a safety margin, rather than defaulting to the shortest interval the database allows.

> **Let real usage adjust the interval, not intuition**
> 
> Start with a conservative interval, measure how much load the refresh itself adds, and only tighten it if there is a genuine, named need for fresher data. Loosening an interval later, once trust in the numbers is established, is far easier than walking back a promise of near-real-time freshness that was never really needed.

It also helps to separate the refresh interval from the query interval. A dashboard can poll for new data every few seconds while the underlying view itself only refreshes every five minutes, which is a perfectly reasonable combination as long as the dashboard is honest that it is showing the same five-minute-old numbers on each of those polls rather than implying new data arrived.

---

## 10. HLD Interview: How to Talk About This

Materialized views come up whenever an interview includes any kind of dashboard, analytics, or reporting feature, and the strongest answers connect the technique directly to a specific expensive query rather than mentioning it as a generic buzzword. Naming the refresh strategy and the staleness window that comes with it shows the same judgment that indexing and caching answers reward.

It is also a good moment to show awareness of the boundary between operational and analytical workloads. Materialized views are frequently the bridge between the two, letting an operational database serve fast reporting without either overloading the live tables with heavy aggregation queries or standing up an entirely separate data warehouse before the scale genuinely calls for one.

> A materialized view is a query that already ran. The only question is how long ago.

Interviewers also sometimes probe whether you would build this yourself or reach for the database native feature. The right instinct is almost always to prefer the native materialized view support of whichever database is already in use over a hand rolled version, since the database has already solved the concurrent refresh and consistency problems that a custom implementation would have to solve again from scratch.

---

### 10.1 A Common Follow-Up Question

A frequent follow-up asks what happens if the refresh job fails or falls behind. The strong answer describes monitoring the refresh age directly, the same way replication lag gets monitored, and having an alert fire well before staleness reaches a level that would actually mislead whoever is looking at the dashboard, rather than discovering the failure when someone notices the numbers look wrong.

A second common follow-up asks how this compares to just adding more read replicas for the same reporting load. The distinction worth naming is that a replica still has to run the expensive aggregation query itself, just on a different server, while a materialized view avoids rerunning that expensive query at read time entirely, which is a fundamentally cheaper approach for a query that is heavy rather than merely frequent.

---

## Key Takeaways

- A materialized view stores the result of a query physically, unlike a regular view which recomputes on every read.
- The trade is the same one throughout this section: pay less at read time by paying more, and accepting some staleness, elsewhere.
- Refresh can be full, incremental, or scheduled, chosen based on how much data changes and how fresh the view needs to be.
- Staleness should be named explicitly and matched to what the consumer of the data can actually tolerate.
- Materialized views fit best for precomputed query results like aggregations and reports; denormalization fits best for a single duplicated field on a frequently read row.
