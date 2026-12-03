# N+1 Query Problem

*Master High Level Design › Database Read Scaling*

Source: https://algorithmxlr8.io/hld/n-plus-one-query-problem

A job portal in Udaipur shows the latest 50 openings on its home page. Each card shows the job title and the company name and logo and three skill tags. In development the page loads instantly with ten sample jobs.

After launch the page takes over a second and the database CPU sits near 90% at lunchtime. The slow query log shows nothing slow. Every single query finishes in under a millisecond. Yet each page view runs 101 queries. One fetches the jobs. Fifty more fetch one company each. Another fifty fetch the tags for one job each.

No query was slow. There were simply far too many of them.

![The app server fetches 50 jobs then asks the database for the company of job 1 and job 2 and so on up to job 50 making 51 round trips for one page](../images/n-plus-one-query-problem/overview.png)

*One query for the list and one more for every item*

This topic explains the **N+1 query problem**. You will learn why it happens and how to spot it and the main ways to fix it with joins and batch loading and DataLoader. You will also see the same problem across microservices and how to stop it coming back.

---

## 1. What Is the N+1 Query Problem?

It happens when code runs one query to fetch a list of N items and then runs one more query for each item to fetch related data. The total is N + 1 queries where a couple would have done.

With 50 jobs that is 51 queries. Add a second relation such as tags and it becomes 101. Add a third and it becomes 151. The count grows with the size of the list and with every relation the page touches.

> 💡 **Think of a Grocery Delivery Boy**
> 
> A shop owner sends a delivery boy to the wholesale market with a list of 50 items. The sensible way is one trip with the whole list.
> 
> Instead the owner sends him for the first item and waits. When he returns the owner looks at the list and sends him for the second item. Fifty trips later the shop finally has its stock. Each trip was quick but the whole morning is gone.
> 
> **The N+1 problem is those fifty trips. The fix is to hand over the whole list at once.**

---

## 2. Why It Happens

Nobody writes N+1 queries on purpose. It hides behind convenient code.

- **ORM lazy loading:** job.company looks like a simple field but the ORM quietly runs a query the first time you touch it.
- **Loops over repositories:** code loops over jobs and calls findCompanyById inside the loop.
- **Templates:** a view template prints job.company.name for each card and triggers a query per card.
- **Serializers:** an API serializer includes nested objects and loads each one separately.
- **GraphQL resolvers:** each field resolver fetches its own data so a list of 50 jobs runs 50 company resolvers.
- **Small test data:** with ten rows locally nobody notices. Production has thousands.

---

## 3. Why It Hurts

Each query has a fixed cost no matter how small it is. The app sends it over the network and the database parses and plans and runs it and sends the answer back.

| Cost Per Query | Typical Value in One Data Centre |
|---|---|
| Network round trip | About 0.5 to 1 ms |
| Parse and plan and execute a primary key lookup | About 0.1 to 0.5 ms |
| Driver and ORM overhead in the app | About 0.1 to 0.3 ms |

Call it about 1.5 ms per query. 101 queries add about 150 ms to every page view even though each one is fast. Three batched queries cost about 5 ms.

The damage spreads beyond latency. Each request holds a database connection for the whole time so the connection pool runs dry under load. Database CPU is spent on parsing and planning thousands of tiny queries. If the database is in another region with 20 ms round trips the same page takes over 2 seconds.

---

## 4. Spotting It

N+1 problems are easy to find once you look at query counts instead of query times.

- **Count queries per request:** log the number of queries each request ran. A list page with 100 queries stands out at once.
- **Look for repeated shapes:** the same query with only the ID changing appearing dozens of times in one request is the signature.
- **APM traces:** tools such as Datadog and New Relic show every query inside a request trace as a long ladder of identical spans.
- **Framework helpers:** the Bullet gem for Rails and Django Debug Toolbar and the nplusone package for Python warn about lazy loads in loops.
- **Tests:** assert the number of queries a page runs. Django ships assertNumQueries for exactly that purpose.

---

## 5. Fix One: Join

A single SQL query with a JOIN can return each job together with its company. One round trip replaces fifty one.

Joins work best for to one relations such as job to company. Each job row gains a few company columns and the row count stays the same.

Joins get awkward for to many relations. Joining jobs to tags returns one row per job and tag pair so 50 jobs with 3 tags each produce 150 rows with job data repeated. Joining two collections at once such as tags and benefits multiplies them. 50 jobs with 3 tags and 5 benefits become 750 rows. This is sometimes called a cartesian explosion.

---

## 6. Fix Two: Batch Loading

Batch loading runs one extra query per relation instead of one per item. After fetching the jobs the code collects all company IDs and fetches them together with WHERE id IN the list. Then it matches companies to jobs in memory.

![Lazy loading runs 1 query for 50 jobs then 50 for companies and 50 for tags making 101 round trips while batch loading runs 1 query each for jobs and companies and tags making 3](../images/n-plus-one-query-problem/before-after.png)

*Batch loading turns 101 queries into 3*

Batch loading handles to many relations cleanly because each relation gets its own query with no duplicated rows. The query count depends on how many relations you load and not on how many items are in the list.

### 6.1 In Popular ORMs

| ORM | Join Style | Batch Style |
|---|---|---|
| Rails Active Record | eager_load | preload and includes |
| Django | select_related | prefetch_related |
| Hibernate and JPA | JOIN FETCH or an entity graph | @BatchSize or a default batch fetch size |
| SQLAlchemy | joinedload | selectinload |
| Prisma | include with the join strategy | include with the query strategy |
| Sequelize | include | include with separate set to true |

The habit to build is simple. Whenever code fetches a list decide up front which relations the page will use and load them in the same call.

For the Udaipur page in Django the list query asks for jobs with select_related on company and prefetch_related on tags. The ORM then runs one joined query for jobs and companies and one more for all tags. The template code does not change at all.

Lazy loading is not always wrong. On a job detail page that shows the list of past applicants only when a recruiter clicks a tab loading applicants up front would waste work. Lazy loading one object at a time is fine. The problem starts only when a lazy load runs inside a loop.

### 6.2 Very Long Lists

An IN list with thousands of IDs gets slow to parse and some databases cap it. Oracle allows at most 1,000 items in one IN list. Split very long lists into chunks of a few hundred or pass them as an array parameter where the database supports it such as ANY with an array in PostgreSQL.

---

## 7. Fix Three: DataLoader for GraphQL

GraphQL makes N+1 especially easy because each field resolver runs on its own. Facebook released DataLoader in 2015 to solve the problem.

![Fifty job resolvers each ask DataLoader for their company and DataLoader collects the 50 IDs in one tick then runs one query with IN and hands each resolver its own company](../images/n-plus-one-query-problem/dataloader.png)

*DataLoader batches lookups from many resolvers*

1. Each resolver calls load with a company ID instead of querying directly.
2. DataLoader does not query yet. It collects every ID requested during the current tick of the event loop.
3. At the end of the tick it calls one batch function with all collected IDs.
4. The batch function runs one query with IN and returns companies in the same order as the IDs.
5. DataLoader hands each resolver its own company and caches it for the rest of the request.

Create a fresh DataLoader for each request. A shared one would cache data across users and leak information or serve stale results.

---

## 8. Fix Four: Denormalize or Precompute

Sometimes the cleanest fix is to avoid fetching related data at all.

- **Copy a field:** store company_name and logo_url on each job row so the list page needs only the jobs table.
- **Store counts:** keep an applications_count column instead of counting applications for each job.
- **Materialized views:** precompute the exact rows the home page needs and refresh them periodically.
- **Cache the whole list:** the home page list can be cached for a minute so the queries run once per minute instead of per view.

These trade write complexity for read speed. The **Denormalization** and **Materialized Views** topics cover how to keep copies in sync.

---

## 9. N+1 Writes and N+1 Inside the Database

The same pattern shows up on the write side. Code that saves 1,000 imported jobs by calling save inside a loop makes 1,000 round trips.

- **Multi row inserts:** one INSERT statement with many rows of values.
- **Bulk load commands:** COPY in PostgreSQL and LOAD DATA in MySQL are far faster for very large imports.
- **ORM batching:** Django has bulk_create and bulk_update. Hibernate can group inserts with a JDBC batch size setting.
- **Set based updates:** one UPDATE with a WHERE clause instead of updating rows one by one in a loop.

It can even happen inside the database. A correlated subquery that runs once per row or a stored procedure that loops over rows one at a time does the same repeated work without any network. Rewriting it as a join or a single set based statement lets the planner do the work in one pass.

---

## 10. N+1 Across Services

The same pattern appears between microservices and it hurts far more. A jobs service that calls the companies service once per job makes 50 HTTP calls of several milliseconds each.

| Fix | How It Works |
|---|---|
| Batch endpoint | GET companies with an ids parameter returns many companies in one call |
| Parallel calls | Send the calls at the same time so total time is close to one call |
| Local cache | Keep recently fetched companies in memory for a short time |
| Data replication | The jobs service keeps its own read copy of company names updated by events |

Parallel calls reduce latency but not load. The companies service still handles 50 requests. A batch endpoint fixes both and should be the first choice when you own both services.

---

## 11. Choosing a Fix

Each fix suits a different shape of data.

| Situation | Best Fix |
|---|---|
| To one relation such as job to company | Join or batch load |
| To many relation such as job to tags | Batch load |
| Several to many relations on one page | Batch load each relation separately |
| GraphQL API | DataLoader per request |
| Data owned by another service | Batch endpoint plus caching |
| Hot read heavy page | Denormalize or cache the list |

---

## 12. A Worked Example

The Udaipur home page shows 50 jobs. Each job has one company and about 3 tags. The page gets 200 views per second at lunchtime. Each query costs about 1.5 ms of round trip and work.

> 💡 **Dry Run**
> 
> - **Lazy loading:** 1 + 50 + 50 = 101 queries per view. That is 20,200 queries every second at peak.
> - **Time per view:** 101 × 1.5 ms is about 150 ms spent only on database round trips.
> - **Connections:** each view holds a connection for about 150 ms. 200 views per second need about 30 connections busy all the time just for this page.
> - **Batch loading:** 3 queries per view. At peak that is 600 queries per second.
> - **Time per view after:** 3 × 1.5 ms plus a little for larger results is about 6 ms.
> - **Connections after:** about 200 × 0.006 = 1.2 connections busy on average.
> - **Adding a 30 second cache on top:** the three queries run about twice a minute instead of 200 times a second.

| Approach | Queries per Second | Database Time per View | Busy Connections |
|---|---|---|---|
| Lazy loading | 20,200 | About 150 ms | About 30 |
| Batch loading | 600 | About 6 ms | About 1 |
| Batch loading plus a 30 s cache | About 0.1 | Close to 0 | Close to 0 |

---

## 13. Stopping It From Coming Back

N+1 queries return whenever someone adds a new field to a page. Guard against that with automation.

- **Strict loading:** Rails has strict_loading and SQLAlchemy has a raise loading mode. Both turn an accidental lazy load into an error during development.
- **Query count tests:** fail the build when a page runs more queries than expected.
- **Alerts:** track queries per request in production and alert when a route jumps.
- **Realistic seed data:** develop with hundreds of rows so slow pages feel slow early.

---

## 14. Common Mistakes

Fixing N+1 can create new problems if done carelessly.

- **Judging by query time alone:** each query looks fast so the problem goes unnoticed.
- **Eager loading everything:** loading every relation on every page fetches data nobody uses.
- **Joining several collections at once:** rows multiply and memory use explodes.
- **Huge IN lists:** thousands of IDs in one query hit limits and slow parsing.
- **Sharing a DataLoader across requests:** data leaks between users.
- **Parallel service calls as the only fix:** latency improves but the other service still takes the full load.

---

## 15. Questions Interviewers Ask

The N+1 problem comes up in backend rounds and whenever a design involves ORMs or GraphQL. These answers cover the usual follow ups.

- **What is an N+1 query?** One query fetches a list and then one more query runs for each item to fetch related data.
- **How do you detect it?** Count queries per request and look for the same query repeated with different IDs.
- **How do you fix it?** Load relations up front with a join or a batch query using IN.
- **Join or batch?** Join for to one relations. Batch for to many relations to avoid duplicated rows.
- **How does DataLoader help in GraphQL?** It collects IDs from many resolvers within one tick and fetches them in a single query.
- **What about N+1 between services?** Add a batch endpoint and cache results instead of calling once per item.

> **Golden Rule**
> 
> Count queries and not just their speed. Whenever code fetches a list load everything the page needs about those items in a fixed number of queries.

---

## 16. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | One list query plus one query per item |
| Main cause | Lazy loading inside loops and templates |
| Why it hurts | Fixed cost per query multiplied by N |
| Detect | Queries per request and repeated query shapes |
| Join | Best for to one relations |
| Batch with IN | Best for to many relations |
| Rails | includes or preload |
| Django | select_related and prefetch_related |
| GraphQL | DataLoader created per request |
| Across services | Batch endpoints and caching |
| Writes | Multi row inserts and bulk loads |
| Prevention | Strict loading and query count tests |
