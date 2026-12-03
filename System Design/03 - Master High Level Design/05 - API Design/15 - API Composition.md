# API Composition

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/api-composition

An online pharmacy in Muzaffarpur delivers medicines across north Bihar. The order details screen in its app shows the medicines and the customer address and the pharmacy that packed the order. It also shows the delivery rider and the payment status. Each of these lives in a different microservice with its own database.

The first version of the app called all five services itself. On a slow mobile network in a village near Sitamarhi each call took 300 to 700 ms and the calls ran one after another. The screen often took more than three seconds to load. Every internal service also had to be open to the internet and the app team had to change code whenever a service changed its API.

The team added an **API composer**. The app now makes one call for order 7781. The composer calls the five services in parallel inside the data centre where each call takes about 100 ms. It merges the answers into one response shaped for the screen. The screen now loads in about 600 ms even on slow networks and the internal services are no longer exposed to the internet.

![The mobile app sends GET order 7781 to the order details composer which fans out to the order service and customer service and pharmacy service and delivery service and payment service and returns one merged response to the app](../images/api-composition/overview.png)

*One call from the client and many calls on the private network*

This topic explains **API composition**. You will learn why microservices need it and where the composer should live. You will also learn how to call services in parallel and how to handle failures and partial data. Finally you will see where composition stops working and when a separate read model is the better tool.

---

## 1. Data Spread Across Services

With the **database per service** pattern each service owns its data. The order service cannot join with the customer table because that table lives in another database owned by another team.

| Data | Owner | Store |
|---|---|---|
| Order lines and totals | Order service | PostgreSQL |
| Name and address | Customer service | PostgreSQL |
| Pharmacy name and licence | Pharmacy service | MySQL |
| Rider and live status | Delivery service | Redis and DynamoDB |
| Payment status | Payment service | PostgreSQL |

A single screen still needs data from all of them. Something has to collect and join it. The **Database per Service** topic explains why each service keeps its own store.

> 💡 **Think of a Wedding Card Order**
> 
> You visit one printing shop to order wedding cards. The shop owner takes your order but does not do everything alone. Paper comes from one supplier and printing from another and envelopes from a third.
> 
> You do not phone each supplier yourself. The shop owner calls them all at once and puts the cards and envelopes together in one box for you.
> 
> **The shop owner is the API composer. You make one request and the composer gathers parts from many suppliers and hands back one finished result.**

---

## 2. What API Composition Is

API composition is a query pattern with two roles.

| Role | Job |
|---|---|
| API composer | Receives the client request and calls the providers and merges the results |
| Provider services | Each returns the part of the data it owns |

1. The client asks the composer for order 7781.
2. The composer calls the order service first because the order holds the customer id and pharmacy id and payment id.
3. With those ids it calls the other four services in parallel.
4. It joins the results in memory into one object.
5. It returns a response shaped for the screen.

The join happens in the composer's memory rather than in a database. That is why the pattern works well for small results such as one order and struggles with large lists.

---

## 3. Where the Composer Lives

The composer can sit in several places.

| Location | Strengths | Weaknesses |
|---|---|---|
| Client app | No extra server | Many slow calls over mobile networks and internal APIs exposed |
| API gateway | One central place and close to services | Gateway grows business logic |
| Backend for frontend | Each app gets a response shaped for it | One more service per client type |
| Dedicated composer service | Clear ownership for complex queries | Another service to run |

Most teams start with a **Backend for Frontend** for each client type. The mobile BFF composes small responses for small screens and the web BFF composes richer ones. Keep heavy business rules out of a shared gateway. The **API Gateway Pattern** and **Backend for Frontend (BFF)** topics cover these choices.

### 3.1 Shaping the Response

The composer should return what the screen needs and nothing more. It renames provider fields into names the app understands and drops internal ids. It also hides which service owns which field. When the delivery team later splits its service in two the app does not notice because only the composer changes.

---

## 4. Sequential and Parallel Calls

The order of calls decides the response time.

![A timeline shows that calling order then customer then pharmacy then delivery then payment one by one takes 540 ms while calling order first and then the other four in parallel takes 270 ms with delivery as the slowest call](../images/api-composition/timing.png)

*Calls that do not depend on each other should run together*

- **Find dependencies:** the order call must come first because it returns the other ids.
- **Run the rest together:** customer and pharmacy and delivery and payment do not depend on each other.
- **Total time:** the first call plus the slowest of the parallel calls.
- **Set a deadline:** stop waiting after a fixed time such as 400 ms.

This is the same idea as scatter gather. The **Scatter-Gather and Aggregator** topic explains deadlines and tail latency in more depth.

---

## 5. Failures and Partial Responses

With five providers the chance that one is slow or down at any moment is real. The composer must decide what the client sees.

| Provider Down | Response |
|---|---|
| Order service | Fail the whole request because nothing makes sense without it |
| Delivery service | Show the order with rider status unavailable |
| Payment service | Show the last known status from a cache with a note |
| Pharmacy service | Show the pharmacy id and hide the name |

- **Mark required and optional parts:** decide per provider whether the request can continue without it.
- **Add timeouts to every call:** one hanging service must not hold the response.
- **Use circuit breakers:** stop calling a provider that keeps failing.
- **Tell the client what is missing:** a field such as partial true with a list of missing parts.

### 5.1 Last Known Good Values

Some data changes rarely. The composer can keep the last good answer from a provider in a short cache. If the pharmacy service is down the composer shows the cached pharmacy name from ten minutes ago. Users rarely notice and the screen stays useful.

The **Graceful Degradation** and **Circuit Breaker Pattern** topics explain these techniques.

---

## 6. Consistency

Each provider is read at a slightly different moment. The composed response is not a snapshot from one instant.

The delivery service may already say delivered while the payment service still says cash pending because the rider has not synced yet. For a details screen this is usually fine. For money decisions it is not. Never let a composer make a business decision such as issuing a refund from a composed view. Send that decision to the service that owns the data.

---

## 7. Where Composition Stops Working

Composition is great for one item. It gets painful for lists that filter or sort on fields owned by many services.

Imagine a pharmacy admin screen that lists all orders from the last week where the medicine is insulin and the rider is late and the payment failed. The composer would need to fetch thousands of orders and then call four services for each one before it could filter. Memory use and latency explode and pagination becomes almost impossible.

![A new query across several services asks whether the result is small from a few services and if yes use API composition to call and merge and if not ask whether it filters or sorts on fields from many services and if yes use a CQRS read model built from events otherwise use composition with batch endpoints](../images/api-composition/choose.png)

*Composition for small results and a read model for large cross service queries*

For such queries build a **CQRS read model**. Each service publishes events and a separate service keeps a denormalised table with all the fields the query needs. The admin screen then runs one fast database query. The **CQRS** topic explains how such read models are built and kept up to date.

---

## 8. Performance Tips

A few habits keep composers fast.

- **Batch endpoints:** ask for 20 customers in one call instead of 20 calls.
- **Avoid N plus 1 calls:** listing 20 orders should not trigger 80 separate provider calls.
- **Cache stable data:** pharmacy names change rarely and can be cached for minutes.
- **Ask only for needed fields:** smaller provider responses mean faster merges.
- **Reuse connections:** keep HTTP or gRPC connections open to providers.

### 8.1 Passing Identity

The composer must pass the user identity to every provider such as a signed token or a user id header from the gateway. Each provider still checks whether that user may see the data. Never let providers trust the composer blindly. A bug in the composer should not be able to show one customer another customer's prescription.

### 8.2 GraphQL as a Composer

GraphQL servers are natural composers. Each field has a resolver that can call a different service. Tools such as DataLoader batch and cache resolver calls so N plus 1 problems disappear. Apollo Federation lets each team own part of one shared graph while a router composes queries across them. The GraphQL lesson in the API Design section explains resolvers and federation.

---

## 9. A Worked Example

Here is the Muzaffarpur pharmacy after the change.

> 💡 **Dry Run**
> 
> - **Traffic:** about 40,000 order detail views a day with a peak of 15 a second in the evening.
> - **Before:** the app made 5 calls one after another over mobile data at 300 to 700 ms each. A typical screen took about 3.2 seconds.
> - **Composer:** the mobile BFF asks the order service first and gets an answer in about 120 ms.
> - **Parallel calls:** the other four services answer in 80 to 150 ms so the slowest sets about 150 ms.
> - **Server side time:** about 270 ms in total plus 20 ms to merge.
> - **Over the network:** one mobile round trip of about 300 ms so the screen loads in about 600 ms.
> - **Failures:** when the delivery service had a 10 minute outage the screen still loaded and showed rider status unavailable.
> - **Admin search:** the late insulin orders screen moved to an event fed read model. It went from 9 seconds to under 200 ms.
> - **Security:** only the BFF is public and the five services sit on a private network.

| Measure | Client Calls Each Service | API Composer |
|---|---|---|
| Calls from the phone | 5 | 1 |
| Typical load time | About 3.2 seconds | About 600 ms |
| Services exposed to the internet | 5 | 0 |
| Behaviour when delivery is down | Error screen | Partial screen |

---

## 10. Real World Examples

Composition appears in many large systems.

| Example | Use |
|---|---|
| Amazon product pages | One page gathers data from many backend services |
| Netflix | Uses GraphQL federation so many teams compose one API |
| SoundCloud | Popularised the backend for frontend idea for its mobile apps |
| Food and grocery apps | Order screens join order and rider and payment data |
| Banking dashboards | Combine accounts and cards and loans from separate systems |

---

## 11. Common Mistakes

These mistakes make composers slow or fragile.

- **Calling providers one after another:** latency adds up for no reason.
- **No timeouts:** one slow provider freezes every response.
- **Failing the whole response for optional data:** users lose the screen over a missing badge.
- **Composing large filtered lists:** use a read model instead.
- **Business logic in the gateway:** the gateway becomes a hidden monolith.
- **N plus 1 calls:** listing items triggers a storm of provider requests.
- **Decisions from composed data:** refunds and payouts must go to the owning service.

---

## 12. Questions Interviewers Ask

API composition comes up whenever microservices own separate data.

- **What is API composition?** A composer calls the services that own data and joins results in memory.
- **Why is it needed?** Database per service removes cross service joins.
- **Where should the composer live?** Usually a backend for frontend or a dedicated service rather than the client.
- **How do you keep it fast?** Parallel calls and batch endpoints and caching and deadlines.
- **What if a provider fails?** Return partial data for optional parts and fail only for required ones.
- **Is the result consistent?** No. Each part is read at a slightly different time.
- **When does it not work?** Large lists filtered or sorted on fields from many services.
- **What is the alternative?** A read model kept by a separate service from events.

> **Golden Rule**
> 
> Let one composer gather data for a screen and call providers in parallel. When a query needs to filter thousands of rows across services switch to a read model.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | No joins across service databases |
| Pattern | Composer calls providers and merges |
| Join | In memory inside the composer |
| Location | BFF or dedicated composer |
| Speed | Dependent call first then parallel |
| Deadline | Stop waiting after a fixed time |
| Failures | Required parts fail and optional parts degrade |
| Consistency | Parts read at different moments |
| Limits | Large filtered lists |
| Alternative | CQRS read model |
| Tips | Batch and cache and avoid N plus 1 |
| GraphQL | Resolvers and federation compose naturally |
