# Burst Traffic Handling

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/burst-traffic-handling

A regional shopping app in Gaya sells festival goods across Bihar and Jharkhand. Before Chhath it announced a noon sale on brass items and sarees at half price. The app normally handled about 300 requests a second.

At exactly 12:00 traffic jumped to about 15,000 requests a second. Autoscaling noticed after a minute and new servers took another three minutes to start. By then the database had run out of connections and every page returned errors. Shoppers kept pressing refresh which made it worse. The sale page stayed down for about twenty minutes and the app lost most of the day's orders along with a lot of goodwill.

The team learnt that **burst traffic** needs its own plan. For the next sale they scaled up in advance and served the sale page from a CDN. They put a **waiting room** in front of checkout and used a **token bucket** to admit shoppers at a pace the database could handle. Orders went into a queue and were processed in the background. Traffic peaked even higher at 18,000 a second and the site stayed up for everyone.

![A chart shows traffic in thousands of requests per second jumping from 0.3 at 11:59 to 15 at 12:00 and slowly falling to 3 by 12:05 while capacity stays at 2 until 12:01 and only reaches 12 by 12:04 because autoscaling lags behind](../images/burst-traffic-handling/lag.png)

*Traffic jumps in seconds while autoscaling takes minutes*

This topic explains how to handle **burst traffic**. You will learn why autoscaling alone cannot save you and how to absorb spikes at the edge. You will also learn the token bucket and waiting rooms and queues and how to prepare for known events. Finally you will see how to protect the database and how client retries can make a burst worse.

---

## 1. What a Burst Is

A burst is a sudden rise in traffic far above normal for a short time.

| Type | Example | Warning |
|---|---|---|
| Planned | A noon sale or exam results at 10 AM | Known in advance |
| Daily | Tatkal booking or office login at 9 AM | Same time every day |
| Viral | A celebrity shares your link | None |
| Retry storm | Clients retry together after an outage | Caused by your own failure |
| Attack | A flood of fake requests | None |

Planned bursts are the easiest because you can prepare. Viral bursts and retry storms need defences that are always on.

> 💡 **Think of a Temple on a Festival Morning**
> 
> On a normal day a temple lets visitors walk straight in. On Chhath morning thousands arrive at sunrise together. If everyone pushes through the gate at once people get hurt and nobody reaches the ghat.
> 
> So volunteers build a queue with barricades. They let people in batches at a steady pace. Water and seating are set up the night before. Prasad is packed in advance so the counter only hands it over.
> 
> **The barricades are a waiting room and the steady batches are a token bucket. Packing prasad the night before is pre scaling.**

---

## 2. Why Autoscaling Alone Is Not Enough

Autoscaling reacts to load after it arrives. A burst arrives faster than it can react.

| Step | Typical Time |
|---|---|
| Metrics show high CPU | About 1 minute |
| Scaling decision made | Under 1 minute |
| New server or container starts | 1 to 3 minutes |
| App warms caches and connections | 30 seconds to 2 minutes |

Three to five minutes is forever when traffic jumps fifty times in ten seconds. Databases usually do not autoscale at all. Even with more app servers the database can still fall over. Predictive scaling helps a little by learning daily patterns from history and adding servers before the usual rush. It still cannot guess a one time sale. The **Autoscaling** topic explains the scaling loop in detail.

---

## 3. Absorb Load at the Edge

The cheapest request is the one that never reaches your servers.

- **CDN for the sale page:** product lists and images served from edge caches.
- **Short cache times with stale content allowed:** serve slightly old pages while fresh ones load.
- **Edge rate limits:** block obvious floods before they reach the origin.
- **Static waiting room:** a simple page that costs almost nothing to serve.

In the Gaya sale about 90 percent of requests were page views and images. Serving them from the CDN left the servers to handle only cart and checkout. The **Content Delivery Network (CDN)** topic covers edge caching.

---

## 4. The Token Bucket for Bursts

The token bucket lets short bursts through while keeping the average rate under control.

![Tokens are refilled at 500 a second into a bucket that holds up to 5,000 tokens and each incoming request checks whether a token is available and if yes takes one and goes to the checkout service and if not goes to the waiting room or gets a 429](../images/burst-traffic-handling/bucket.png)

*Bucket size sets the burst and refill rate sets the steady pace*

- **Refill rate:** the steady rate the system can handle such as 500 a second.
- **Bucket size:** how big a burst is allowed such as 5,000 requests at once.
- **Each request takes a token:** if none are left it waits or is rejected.
- **Quiet periods refill the bucket:** the next burst can again use the full size.

### 4.1 Sizing the Bucket

Start from what the slowest part can take. Suppose the database handles about 600 checkouts a second. Set the refill rate to 500 to leave a safety margin. A bucket of 5,000 lets about ten seconds of extra rush through before shoppers start waiting. Bigger buckets feel kinder but can still flood the database if the refill rate is wrong.

A **leaky bucket** is the strict cousin. It sends requests out at a fixed pace and never allows a burst. Use a token bucket when short spikes are fine and a leaky bucket when the downstream system must see a smooth flow. The **Rate Limiting** topic compares these algorithms with others.

---

## 5. Waiting Rooms and Queues

When demand truly exceeds capacity someone must wait. It is better to make them wait politely than to fail them all.

![15,000 shoppers arrive at 12:00 and see a waiting room page served by the CDN which admits 2,000 a second with a pass to the sale and checkout while everyone else sees their place in line and the time left and checkout puts orders on an order queue processed by order workers](../images/burst-traffic-handling/room.png)

*A waiting room admits people at a safe pace and a queue smooths order processing*

### 5.1 Virtual Waiting Room

A waiting room sits in front of the busy part of the site. Each visitor gets a place in line. The room admits a fixed number per second and gives each admitted visitor a signed pass that the sale pages check. Everyone else sees their position and an estimated wait. People stay calm because they can see progress.

Decide how the line is ordered. First come first served rewards people with fast connections. Some waiting rooms shuffle everyone who arrived before the start time so early arrivals have equal chances. Bind each pass to the visitor's session so bots cannot copy one pass across many browsers.

### 5.2 Queue Based Load Levelling

Checkout can accept an order quickly by writing it to a queue and replying with order received. Workers then process orders at the rate the database and payment gateway can handle. The burst becomes a backlog that drains over a few minutes instead of a crash. The **Message Queues** and **Backpressure Handling** topics cover this in depth.

---

## 6. Preparing for Known Events

A planned burst is a gift. You know when it will come.

1. **Estimate the peak:** use past sales and marketing reach. Plan for twice the estimate.
2. **Load test:** replay that peak against a production like setup a week before.
3. **Scale ahead:** schedule extra servers thirty minutes before the event.
4. **Warm caches:** load sale products into the cache before traffic arrives.
5. **Add read replicas:** move product reads off the primary database.
6. **Freeze changes:** no deploys in the hours around the event.
7. **Prepare switches:** feature flags to turn off heavy extras quickly.

Big Indian sales such as Flipkart Big Billion Days follow this pattern with months of load testing and planned capacity.

---

## 7. Shedding and Degrading

If load still goes beyond plan it is better to drop the least important work than to lose everything.

| Shed First | Keep Running |
|---|---|
| Recommendations and similar items | Product page and price |
| Reviews and ratings | Add to cart |
| Personalised banners | Checkout and payment |
| Analytics events | Order confirmation |

Shedding means rejecting low priority requests early with a quick response. Degrading means serving a simpler version such as a cached product list without personal touches. The **Graceful Degradation** and **Admission Control** topics explain how to decide what to drop.

---

## 8. Protecting the Database

The database is usually the first thing to break in a burst.

- **Connection pools with limits:** fail fast in the app rather than open thousands of connections.
- **Read replicas and caches:** keep product reads away from the primary.
- **Inventory in Redis:** decrement stock counters in memory and write to the database in the background.
- **Batch writes:** group order inserts where possible.
- **Concurrency limits:** cap how many checkout requests run at once.

The **Concurrency Limits** topic explains how to cap in flight work so a slow database does not drag the whole site down.

---

## 9. Client Behaviour

Clients can turn a small problem into a big burst.

- **Retry storms:** thousands of apps retry at the same moment after a failure.
- **Exponential backoff:** wait 1 then 2 then 4 seconds between retries.
- **Jitter:** add randomness so retries spread out.
- **Disable double clicks:** grey out the pay button after the first tap.
- **Respect Retry-After:** clients should wait as long as the server asks.

Without jitter every client that failed at 12:00:01 retries at 12:00:03 together. That second wave is often larger than the first.

---

## 10. A Worked Example

Here is the Gaya sale after the changes.

> 💡 **Dry Run**
> 
> - **Normal load:** about 300 requests a second.
> - **Expected peak:** 15,000 a second so the plan targeted 30,000.
> - **CDN:** sale pages and images cached at the edge. About 90 percent of requests never reached the origin.
> - **Pre scaling:** app servers raised from 6 to 40 at 11:30 and two extra read replicas added.
> - **Waiting room:** admitted 2,000 shoppers a second to the sale area.
> - **Token bucket at checkout:** refill 500 a second with a bucket of 5,000.
> - **Order queue:** checkout replied in about 150 ms and workers cleared the backlog in about 6 minutes.
> - **Shedding:** recommendations switched off from 11:55 to 12:30.
> - **Result:** peak of 18,000 requests a second with no downtime and about 42,000 orders in the first hour.

| Measure | First Sale | Next Sale |
|---|---|---|
| Peak traffic | About 15,000 a second | About 18,000 a second |
| Downtime | About 20 minutes | None |
| Orders in the first hour | A few hundred | About 42,000 |
| Longest shopper wait | Endless errors | About 3 minutes in the waiting room |

---

## 11. Real World Examples

Bursts are familiar in Indian internet life.

| Example | How It Is Handled |
|---|---|
| IRCTC Tatkal at 10 AM | Capacity planned for the daily rush and queueing of requests |
| Disney+ Hotstar during cricket | Pre scaling before big matches with tens of millions watching |
| Flipkart Big Billion Days | Months of load tests and planned capacity |
| Concert ticket sales | Virtual waiting rooms such as Queue-it |
| Exam result websites | CDN caching and static result pages |

---

## 12. Common Mistakes

These mistakes turn a busy hour into an outage.

- **Relying only on autoscaling:** it reacts minutes too late.
- **Forgetting the database:** app servers scale and the database falls over.
- **No waiting room:** everyone fails instead of some waiting.
- **Synchronous order processing:** slow payment calls block every request.
- **Retries without jitter:** recovery causes a second burst.
- **No load test:** the first real test is the sale itself.
- **Deploying on sale day:** a small bug meets peak traffic.

---

## 13. Questions Interviewers Ask

Burst handling comes up in flash sale and ticket booking designs.

- **Why is autoscaling not enough for bursts?** It takes minutes while bursts arrive in seconds.
- **How does a token bucket handle bursts?** Bucket size allows a burst and refill rate sets the steady pace.
- **What is a virtual waiting room?** A queue page that admits users at a safe rate.
- **What is queue based load levelling?** Accept work into a queue and process it at a steady rate.
- **How do you prepare for a sale?** Estimate and load test and pre scale and warm caches.
- **What do you shed first?** Extras such as recommendations before checkout.
- **How do you protect the database?** Caches and replicas and connection limits and Redis counters.
- **Why add jitter to retries?** So clients do not retry together and cause a second burst.

> **Golden Rule**
> 
> Absorb what you can at the edge and admit the rest at a pace your database can handle. Prepare for known spikes in advance and make clients back off with jitter.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Burst | Short spike far above normal |
| Autoscaling | Too slow alone |
| Edge | CDN serves most page views |
| Token bucket | Size for burst and refill for pace |
| Leaky bucket | Smooth fixed outflow |
| Waiting room | Admit users at a safe rate |
| Queue | Accept now and process steadily |
| Pre scaling | Scale before planned events |
| Shedding | Drop extras before checkout |
| Database | Caches and replicas and limits |
| Clients | Backoff with jitter |
| Testing | Load test at twice the estimate |
