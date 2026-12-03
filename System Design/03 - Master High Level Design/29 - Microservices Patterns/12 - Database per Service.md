# Database per Service

*Master High Level Design › Microservices Patterns*

Source: https://algorithmxlr8.io/hld/database-per-service

A parcel company in Salem delivers about 300,000 parcels a day across South India. It had split its system into services for orders and tracking and billing and dispatch. Five teams owned those services. All of them still used one large PostgreSQL database.

The trouble came from that one database. The billing team ran a month end report that joined six tables for 40 minutes and booking requests timed out across the country. The tracking team renamed a status column and the driver app broke because dispatch was reading that same column. Each driver phone sent a location every 5 seconds and those 2,400 writes per second took most of the database. Any schema change needed sign off from all five teams so simple changes waited for weeks.

The company had separate services on paper. In reality the database tied them into one system. The team gave each service its own private database. Teams began to ship on their own and a heavy report could no longer hurt bookings. They also met new problems. A simple join was gone and a single transaction could no longer cover an order and its payment.

![On the left orders and tracking and billing all use one shared database that every team depends on while on the right every service keeps a separate store with PostgreSQL for orders and billing and Cassandra for tracking](../images/database-per-service/overview.png)

*A shared database compared with one database for each service*

This topic explains the **database per service** pattern. You will learn why a shared database quietly couples services and what levels of isolation you can choose. You will also learn how to run queries and transactions across services once joins are gone. Finally you will see how to publish events safely and how to split a shared database without downtime.

---

## 1. What Is Database per Service?

Database per service means each service owns its data and is the only one allowed to read or write it directly. Any other service that needs that data must ask through an API or listen to events. No service may reach into another service's tables.

The word that matters is **owns**. It does not always mean a separate database server. It means a clear rule that one service controls the data and its schema. The internal layout can then change at any time because nobody outside depends on it.

> 💡 **Think of Departments in a Hospital**
> 
> A hospital has a pharmacy and a lab and a billing desk. Each keeps its own registers. A doctor who needs a blood report does not walk into the lab and open the cupboard. The doctor sends a request and the lab sends back a report.
> 
> So the lab can reorganise its shelves or move to a new register and nobody else is affected. If everyone had keys to every cupboard then a change anywhere would confuse everyone.
> 
> **A service database is that private cupboard. Others send a request and get an answer but they never open the door.**

---

## 2. Why a Shared Database Hurts

A shared database feels convenient because any query can join anything. That same convenience creates hidden links between teams.

| Problem | What Happens | Salem Example |
|---|---|---|
| Schema coupling | Changing a column can break other services | A renamed column broke dispatch |
| Load coupling | A heavy query in one service slows all services | The billing report stopped bookings |
| Deploy coupling | Schema changes need many teams to agree | Weeks of waiting for sign off |
| Failure coupling | If the database fails every service fails | A single outage stops everything |
| Technology lock | All data must fit one kind of database | Location data did not suit PostgreSQL |
| Unclear ownership | Nobody knows who may change a table | Two teams wrote the same table |

A table in a shared database is really a public API that nobody designed and nobody versions. Every query from another service is an invisible dependency. The **Service Decomposition** topic calls the result a distributed monolith.

---

## 3. Levels of Isolation

You can apply the pattern at several levels. Each step gives stronger isolation and costs more to run.

| Level | How It Works | Isolation | Cost |
|---|---|---|---|
| Private tables | One database with separate tables and access rules per service | Schema only | Lowest |
| Schema per service | One server with a separate schema and login for each service | Schema and access | Low |
| Database per service | A separate database on a shared or separate server | Schema and most load | Medium |
| Server per service | Each service has its own database machines | Full including failures | Highest |

A sensible path is to begin with a schema per service using different logins. The database itself then blocks one service from reading another service's tables. Move a service to its own server when its load or its risk grows. In Salem tracking moved first because its write volume was hurting everyone.

### 3.1 Enforcing the Rule

- **Separate credentials:** each service gets a login that can reach only its own schema.
- **No shared migrations:** each service keeps its schema changes in its own repository.
- **Network rules:** only the owning service can reach its database server.
- **Reviews:** a pull request that adds another service's table to a query is rejected.

A rule that lives only in a wiki does not survive a busy month. Someone under pressure will add one quick join. Use access controls so the shortcut simply does not work.

---

## 4. The Right Store for Each Service

Once data is private each team can choose a store that fits its access pattern. This is called **polyglot persistence**.

| Service | Data Shape | Good Fit |
|---|---|---|
| Orders | Transactions and strict rules | PostgreSQL or MySQL |
| Tracking | Huge write volume by parcel and time | Cassandra or a time series store |
| Search | Text queries with filters | Elasticsearch |
| Sessions | Fast lookups by key | Redis |
| Product catalog | Flexible attributes | MongoDB |
| Recommendations | Connections between things | A graph database |

Do not overdo it. Every new database type means new backups and new monitoring and new skills on the team. Most services run well on one familiar relational database. Choose something different only when the data truly needs it.

---

## 5. Querying Across Services

The first thing you lose is the join. An order history page may need order details and customer names and delivery status from three services. There are three common answers.

### 5.1 API Composition

A service or gateway calls each owner and combines the results in memory. It is simple and always shows current data. It gets slow when a page needs many services or large lists because filtering and sorting across services must happen in application code.

### 5.2 Local Copies Through Events

A service keeps its own small copy of the data it needs from others. Billing keeps customer names and listens for customer updated events. It no longer needs to call the customer service at all so it keeps working if that service is down. The copy is slightly stale but for a name that is usually fine.

### 5.3 A Read Model

For heavy screens build a separate store shaped for that query. It listens to events from many services and keeps one ready made view. Reads become very fast and any filter is possible. This is the idea behind the **CQRS** topic. Reports work the same way by streaming data into a warehouse so that no heavy query ever touches a live database.

| Approach | Freshness | Speed | Good For |
|---|---|---|---|
| API composition | Current | Medium | Detail pages with few owners |
| Local copies | Slightly stale | Fast | Small and slowly changing data |
| Read model | Slightly stale | Very fast | Dashboards and search screens |
| Data warehouse | Minutes to hours old | Built for analytics | Reports and trends |

---

## 6. Transactions Across Services

The second thing you lose is the single transaction. Placing an order may change orders and payments and dispatch. These now live in different databases so one commit cannot cover them.

Two phase commit can coordinate several databases but it holds locks across the network and many modern stores do not support it. Most teams use a **saga** instead. A saga is a sequence of local transactions. Each step commits on its own and triggers the next one. If a later step fails then earlier steps are undone by **compensating actions**.

![Orders asks Payments for 420 rupees and the payment is captured then Orders asks Dispatch for a driver and no driver is found in 10 minutes so Orders marks order 77 as failed and asks Payments for a refund which completes](../images/database-per-service/saga.png)

*A saga undoes finished steps with compensating actions*

### 6.1 Two Styles of Saga

| Style | How It Works | Strength | Weakness |
|---|---|---|---|
| Choreography | Each service reacts to events from others | No central piece | The flow is hard to see |
| Orchestration | One coordinator tells each service what to do | The flow is clear in one place | The coordinator holds a lot of logic |

### 6.2 What to Watch in a Saga

- **No isolation:** others can see the order before the saga finishes. Use a pending state until it completes.
- **Compensation is not rollback:** a refund is a new business action. A sent email cannot be unsent so send it last.
- **Retries:** steps may run twice so each one must be safe to repeat. The **Idempotency** topic explains how.
- **Timeouts:** a saga must not hang forever. Give each step a deadline.

---

## 7. Saving Data and Publishing Events Safely

Sagas and local copies depend on events. That creates a subtle trap called the **dual write problem**. A service must save to its database and also publish to a broker such as Kafka. These are two separate systems. If the service crashes between the two steps then the order exists but nobody hears about it.

### 7.1 The Transactional Outbox

The fix is to write only to the database. In one local transaction the service saves the order and also inserts the event into an **outbox** table. Either both rows commit or neither does. A separate relay then reads the outbox and publishes to the broker.

![The orders service writes the orders table and outbox table in one local transaction then a relay or CDC reads the outbox and publishes to a Kafka topic which tracking and billing consume to refresh their own data](../images/database-per-service/outbox.png)

*The outbox turns two writes into one local transaction*

The relay may publish an event twice after a crash so consumers must ignore repeats. A tool such as Debezium can read the outbox from the database log instead of polling. The **Change Data Capture** topic covers that approach.

---

## 8. Splitting a Shared Database

You cannot split a live database in one night. Move one service at a time and keep the system running at every step.

1. **Map ownership:** list every table and every service that reads or writes it. Pick one owner for each table.
2. **Remove direct access:** replace other services' queries with calls to the owner's API while the data stays where it is.
3. **Create the new store:** copy existing rows and keep them in sync using CDC.
4. **Dual run:** keep writing to the old place and compare reads from both stores.
5. **Switch reads and then writes:** move traffic with a feature flag so you can go back quickly.
6. **Remove the old tables:** first rename them and wait and then drop them.

Step 2 is the hardest and the most valuable. Once all access goes through an API the physical move becomes a safe internal detail. The **Database Migrations** topic explains the expand and contract method used here.

---

## 9. A Worked Example

Here is the Salem system in numbers.

> 💡 **Dry Run**
> 
> - **Tracking load:** 12,000 active drivers send a location every 5 seconds. That is 2,400 writes per second.
> - **Order load:** 300,000 orders a day is about 3.5 per second on average and about 40 per second at peak.
> - **Before:** location writes made up about 95 percent of writes on the shared database and CPU stayed near 85 percent.
> - **After:** tracking moves to a three node Cassandra cluster. The orders database falls to about 20 percent CPU.
> - **History page:** the old join took about 15 ms. Three parallel API calls of about 12 ms each now take about 25 ms including the gateway.
> - **Saga failures:** about 0.2 percent of orders find no driver in 10 minutes. That is 600 orders a day refunded automatically.
> - **Event delay:** the outbox relay publishes within about 500 ms so billing is less than a second behind orders.
> - **Reports:** the month end report now runs on a warehouse and takes 4 minutes with no effect on bookings.
> - **Cost:** four stores instead of one large server raise the database bill by about 30 percent.

| Measure | Shared Database | Database per Service |
|---|---|---|
| Schema change | Weeks of sign off | One team in one day |
| Month end report | Bookings time out | No effect on bookings |
| Orders database CPU | About 85 percent | About 20 percent |
| Order history query | About 15 ms join | About 25 ms composition |
| Consistency | Immediate | Within about a second |
| Database cost | Base | About 30 percent more |

---

## 10. Real World Examples

Large service based systems commonly work this way.

| Company | How It Applies |
|---|---|
| Amazon | Teams expose data only through service interfaces and direct database access between teams is banned |
| Netflix | Services use Cassandra and other stores chosen for each need |
| Uber | Domains own their storage and share data through events |
| Shopify | Keeps a modular monolith but still assigns table ownership to components |

---

## 11. Strengths and Limits

The pattern gives strong independence and takes away some simple tools.

| Strengths | Limits |
|---|---|
| Teams change schemas alone | No joins across services |
| Heavy load stays in one service | No single transaction across services |
| Failures stay smaller | Eventual consistency must be handled |
| Each service picks a fitting store | More databases to back up and monitor |
| Clear data ownership | Copies of data can drift apart |

Use this pattern when teams truly need to move on their own. A small team with a few services may do better with one database and clean module boundaries.

---

## 12. Common Mistakes

These mistakes quietly bring back the old coupling.

- **Reading another service's replica:** the schema is still coupled even though the load is not.
- **Sharing a reporting database that services query:** it quietly becomes a new shared database.
- **Publishing events without an outbox:** a crash loses events and data drifts silently.
- **Consumers that cannot handle repeats:** a retried event charges a customer twice.
- **Events that expose table columns:** consumers couple to the internal schema again.
- **Chatty lookups:** a list of 100 items makes 100 calls to another service. Fetch in batches.
- **No reconciliation:** copies drift over time. Run a regular job that compares and repairs them.

---

## 13. Questions Interviewers Ask

This pattern comes up in nearly every microservices design. These answers cover the usual follow ups.

- **Why should each service have its own database?** So teams can change schemas and scale and fail independently.
- **Must it be a separate server?** No. Ownership is the rule and a private schema with its own login can be enough at first.
- **How do you join data across services?** API composition or local copies from events or a CQRS read model.
- **How do you run a transaction across services?** A saga of local transactions with compensating actions.
- **What is the dual write problem?** Saving to a database and publishing to a broker are two steps and a crash can leave them out of step.
- **How does the outbox solve it?** The event is saved in the same local transaction and a relay publishes it later.
- **How do you split a shared database?** Remove direct access first and then copy and sync and switch one service at a time.

> **Golden Rule**
> 
> Let one service own each piece of data and let everyone else ask politely. Keep the outbox and the saga close because you will need both as soon as the shared transaction is gone.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Idea | Each service alone reads and writes its data |
| Why | Schema and load and deploy independence |
| Levels | Tables then schema then database then server |
| Polyglot persistence | Pick a store that fits each service |
| Joins | API composition or local copies or read models |
| Transactions | Saga with compensating actions |
| Saga styles | Choreography or orchestration |
| Dual write problem | Database and broker can disagree |
| Fix | Transactional outbox with a relay or CDC |
| Consumers | Must safely ignore repeated events |
| Migration | API first and then move the data |
