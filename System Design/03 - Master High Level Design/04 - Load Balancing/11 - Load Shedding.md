# Load Shedding

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/load-shedding

Board exam results come out at 12 noon in Patna. The results website normally gets 100 requests per second. At 12:00 it gets 3,000 every second as lakhs of students and parents type in roll numbers.

The servers can handle about 1,000 requests per second. They accept everything anyway. Requests pile up in queues and every page takes longer and longer. Within a minute every request takes more than 30 seconds and the site shows nothing to anyone.

The servers were busy the whole time. They were just busy serving people who had already given up. A system under overload needs a way to say no to some requests so it can say yes properly to the rest.

![An admission check accepts what the workers can serve and rejects the rest at once with 503 and Retry-After](../images/load-shedding/overview.png)

*Load shedding accepts what it can serve and rejects the rest fast*

That way is called **load shedding**. This topic explains why overloaded systems collapse and how shedding keeps them useful.

---

## 1. What Is Load Shedding?

Load shedding means deliberately rejecting some requests when a system has more work than it can handle. The rejected requests fail fast and cheap. The accepted requests are served at normal speed.

This name comes from electricity grids. When demand is higher than supply the grid cuts power to some areas for a while instead of letting the whole grid fail.

> 💡 **Think of a Busy Restaurant**
> 
> A restaurant with 40 tables gets 120 families on a festival night. If it seats everyone by squeezing in chairs the kitchen falls behind and every family waits two hours for cold food.
> 
> A smart manager tells some families at the door that the wait is too long and suggests coming back later. The 40 tables that are seated get good food on time.
> 
> **Load shedding is the manager at the door. Turning some people away early is kinder than failing everyone slowly.**

---

## 2. Why Overload Causes Collapse

It feels like a server at 100% should still produce its maximum output. In practice output often falls toward zero. Three effects feed each other.

- **Queues grow:** when more requests arrive than the server finishes the extra ones wait in a queue that keeps getting longer.
- **Clients give up:** once the wait is longer than the client timeout the user has left. The server still does the work but nobody receives the answer.
- **Retries add load:** users press refresh and apps retry automatically. Every abandoned request comes back as a new one.

This is why engineers track **goodput**. Throughput counts every finished request. Goodput counts only the requests finished while the client was still waiting. During collapse throughput can stay high while goodput drops to zero.

![Without shedding the queue grows past the timeout and useful replies vanish while with shedding the queue stays short and useful replies continue](../images/load-shedding/collapse.png)

*Goodput collapses without shedding and holds steady with it*

The worst part is that collapse can outlast the spike. Even after real traffic falls back the queue is still full of dead requests and clients are still retrying. The system stays broken while the load that caused it is gone. Engineers call this a **metastable failure**. Often the only way out is to cut traffic hard for a while so the queues drain. Load shedding stops the system from entering that state at all.

---

## 3. Spotting Overload

A system must know it is overloaded before it can shed. Some signals react faster than others.

| Signal | Strength | Weakness |
|---|---|---|
| CPU usage | Easy to read | Many services overload on threads or connections first |
| Requests in flight | Reacts at once | The limit must be tuned per service |
| Time spent in the queue | Directly measures waiting | Needs a timestamp on each request |
| Response latency | Matches what users feel | Rises late once queues are already long |

Queue time and requests in flight are the most useful. They show overload the moment work starts to wait.

Pick thresholds from load tests rather than guesses. Push one server until its latency starts to bend upward and note the requests in flight and queue time at that point. Set the shedding limit a little below it. Recheck after big code changes because a slower code path lowers the safe limit.

---

## 4. Shedding Strategies

Most systems combine a few of these methods.

### 4.1 Concurrency Limits

The server allows a fixed number of requests in progress such as 50. Request 51 is rejected at once with a 503. The limit can be fixed or adjusted automatically by watching latency.

Little's law gives a starting value. The number of requests in progress equals throughput multiplied by the time each request takes. A server that should finish 1,000 requests each second at 50 ms each needs about 1,000 × 0.05 = 50 requests in flight. A limit a little above that keeps the server busy without letting queues grow.

**Adaptive limits** go further. Netflix's concurrency limits library and Envoy's adaptive concurrency filter raise the limit slowly while latency stays low and cut it sharply when latency rises. This is the same idea TCP uses to find the right sending speed on a network.

### 4.2 Drop Requests That Waited Too Long

Each request records when it arrived. A worker that picks up a request first checks how long it waited. If the wait is already close to the client timeout the worker drops it without doing the work. Effort goes only to requests that can still succeed.

Some systems also switch the queue to last in first out during overload. Fresh requests are served first because their clients are still waiting. Facebook described this approach in its Fail at Scale paper.

A bounded queue helps too. Instead of an unlimited queue the server keeps room for only a short amount of work such as 200 ms. Anything beyond that is rejected on arrival. The CoDel idea from networking goes one step further. If the queue has not been empty at any point in the last 100 ms the server treats itself as overloaded and lets requests wait only about 5 ms before dropping them. When the queue keeps emptying normally it allows longer waits. Facebook combined this with the switch to last in first out order.

### 4.3 Shed by Priority

Not all requests matter equally. Give each one a priority and shed the low ones first.

| Request | Priority | Shed When |
|---|---|---|
| Show my result | Critical | Last of all |
| Log in | High | Only in severe overload |
| Download marksheet PDF | Medium | Early since it is heavy and can wait |
| Analytics and tracking events | Low | First |

![As overload grows the server first drops analytics then PDF downloads then slows logins while always serving result lookups](../images/load-shedding/priority.png)

*Shedding by priority as overload grows*

Priorities usually travel with the request. The edge can tag each route with a priority or a header can carry it from the client. Every server then applies the same order when it sheds.

### 4.4 Tell Clients What to Do

A shed request should return **503 Service Unavailable** with a **Retry-After** header. Well behaved clients wait and retry with jitter so they do not all return at the same second. A 429 status is better when one specific client is over its own limit.

### 4.5 Shed as Early as Possible

Rejecting at the load balancer or API gateway costs almost nothing. Rejecting deep inside a service after a database call wastes the very resources that are scarce. Shed at the edge first and use deeper checks as a backup.

| Layer | How It Sheds | Cost of One Rejection |
|---|---|---|
| CDN or edge | Waiting room or a static busy page | Almost zero for your servers |
| Load balancer | Maximum connections per backend | Very low |
| API gateway | Concurrency and priority rules per route | Low |
| Service | In flight limit and queue time check | Some CPU and memory |
| Database pool | Fails fast when no connection is free | Highest since work has already started |

---

## 5. A Worked Example

Each Patna results server runs 50 workers and each request takes 50 ms. So one server finishes 50 ÷ 0.05 = 1,000 requests per second. Clients time out after 10 seconds. At noon one server receives 3,000 every second.

> 💡 **Dry Run**
> 
> - **Without shedding the queue grows** by 3,000 − 1,000 = 2,000 requests every second.
> - **Wait time:** after t seconds the queue holds 2,000 × t requests. Draining them at the server's speed takes 2 × t seconds.
> - **The cliff:** after 5 seconds the wait reaches 10 seconds. Every request served after that has already timed out so goodput falls to almost zero.
> - **With shedding:** the server allows 50 requests in flight and a queue that holds at most 200 ms of work. It accepts roughly what it can finish and rejects the other two thirds in under a millisecond each.
> - **Result:** 1,000 students per second see their result in about a quarter of a second. The others get a friendly please retry page and most succeed a few seconds later.

| Measure | No Shedding | With Shedding |
|---|---|---|
| Requests accepted | All of them | About one third |
| Wait after 10 seconds | 20 seconds | Under 0.2 seconds |
| Useful replies after the first 5 seconds | Close to 0 | Steady at full capacity |
| What rejected users see | A page that never loads | Retry in a few seconds |

Shedding did not create capacity. It made sure the existing capacity was spent on users who could still receive the answer.

---

## 6. Degrade Before You Reject

Rejecting is not the only choice. Often the server can give every user a cheaper answer instead. This is called graceful degradation or a **brownout**.

- **Serve a lighter page:** show the marks as plain text and skip the photo and the PDF link.
- **Turn off extras:** hide recommendations and live counters and other features that call more services.
- **Serve from cache:** return a result that is a few seconds old instead of computing a fresh one.
- **Pause background work:** stop report generation and reindexing jobs that share the same machines.

A good plan uses both. Degrade first so more users get something useful. Shed only when even the light version is beyond capacity.

Feature flags make this practical. Each heavy feature has a switch that operators or an automatic rule can flip when load crosses a threshold. The Patna team keeps one flag for the photo and one for the PDF link so the page can shrink in two quick steps.

---

## 7. Waiting Rooms for Planned Spikes

Results day is not a surprise. When the team knows a spike is coming it can put a **virtual waiting room** at the edge.

1. Each new visitor gets a ticket with a position in the line.
2. The edge lets visitors through at a fixed rate that the servers can handle such as 900 per second.
3. Waiting visitors see their position and an estimated time instead of an error.
4. Admitted visitors get a signed cookie that lets them use the site for the next few minutes.

Ticket booking sites and big online sales use this pattern. Products such as Cloudflare Waiting Room provide it without changes to the application. It is load shedding with good manners. Nobody is refused outright and the servers never see more than they can handle.

---

## 8. Clients Can Shed Too

Rejecting a request still costs the server a little work. Under heavy overload even fast rejections add up. Clients can help by holding back on their own.

Google's SRE book describes adaptive throttling. Each client tracks how many requests it sent and how many the server accepted over the last two minutes. When the server starts rejecting the client drops some new requests locally before sending them. The rejection probability is max(0 and (requests − 2 × accepts) ÷ (requests + 1)). A healthy backend accepts nearly everything so the client sends normally. An overloaded one gets far less traffic without spending any effort on it.

Retry budgets work the same way. A client allows retries only up to a small share of its normal traffic such as 10%. That stops retries from doubling the load on a server that is already struggling.

---

## 9. Deadlines Across a Chain of Services

Real requests pass through several services. The results page might call a student service which calls a marks service which calls a database. If each one sheds on its own the chain can still waste work.

**Deadline propagation** solves the problem. The first service sets a deadline such as 2 seconds from now and passes the remaining time with every call it makes. Each service checks the remaining time before it starts. If only 30 ms is left and the work needs 100 ms it fails at once instead of starting something it cannot finish. gRPC carries deadlines this way out of the box.

Retries need the same care. If each of three layers makes up to three attempts one user click can become 3 × 3 × 3 = 27 calls to the database. Retry at one layer only and keep the others to a single attempt.

---

## 10. Testing Load Shedding

Shedding only helps if it works on the worst day. Test it before that day.

1. Run a load test that goes to two or three times the expected capacity.
2. Check that accepted requests stay fast while extra requests get a quick 503.
3. Confirm that health checks still pass during the overload so the load balancer keeps the server.
4. Check that low priority traffic is dropped before critical traffic.
5. Watch that clients back off and do not form a retry storm.

---

## 11. Shedding and Its Cousins

Three ideas are easy to mix up. They work together in a good design.

| Idea | Protects | Typical Trigger |
|---|---|---|
| Rate limiting | Fairness between clients | One client sends more than its quota |
| Load shedding | The server itself | Total load is above capacity |
| Backpressure | Downstream services | A slower step tells faster steps to slow down |

The **Rate Limiting** and **Backpressure Handling** topics cover the other two.

---

## 12. Common Mistakes

Load shedding needs care or it causes the outage it was meant to prevent.

- **Shedding too late:** waiting until CPU is at 100% means queues are already very deep. Shed on queue time or requests in flight.
- **Expensive rejection:** doing work before rejecting a request wastes capacity.
- **Shedding health checks:** if health probes are rejected the load balancer marks the server dead and moves its load to others. Always exempt them.
- **Clients retrying at once:** without Retry-After and jitter rejected clients come back together and make the spike worse.
- **No priorities:** shedding a payment while serving analytics events gets the order backwards.

---

## 13. Questions Interviewers Ask

Mention load shedding whenever the design faces sudden spikes such as sales or results or ticket releases. These answers cover the follow ups.

- **Why not accept every request and queue it?** Queues grow past the client timeout and the server ends up doing work that no user is still waiting to see. Goodput falls toward zero.
- **How do you know when to shed?** Watch requests in flight or time spent in the queue. CPU often reacts too late.
- **What do rejected users see?** A fast 503 with Retry-After and a friendly retry page instead of a page that never loads.
- **How do you choose what to drop?** Tag requests with a priority and drop low priority work such as analytics before critical paths such as payments.
- **How is shedding different from rate limiting?** Rate limiting keeps clients fair. Shedding protects the server when total load is too high.
- **How would you handle a planned spike such as results day?** Put a virtual waiting room at the edge and admit users at the rate the servers can handle.
- **Should you degrade or shed first?** Degrade first so every user gets a lighter answer. Shed when even that is beyond capacity.

> **Golden Rule**
> 
> A system that tries to serve everyone during overload ends up serving no one. Decide in advance what to drop and drop it fast and early.

---

## 14. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Reject some work on purpose during overload |
| Collapse | Queues grow then clients time out then retries add load |
| Goodput | Requests finished while the client still waits |
| Signals | Requests in flight and queue time |
| Limit size | Throughput × latency from Little's law |
| Strategies | Concurrency limits and dropping stale requests and priorities |
| Response | 503 with Retry-After and clients add jitter |
| Where | At the edge first and inside services as a backup |
| Degrade | Lighter pages and features off before rejecting |
| Waiting room | Admit users at a fixed rate for planned spikes |
| Client help | Adaptive throttling and retry budgets |
| Deadlines | Pass the remaining time and skip work that cannot finish |
| Never shed | Health checks and critical paths |
