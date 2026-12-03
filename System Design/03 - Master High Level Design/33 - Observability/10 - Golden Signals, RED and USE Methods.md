# Golden Signals, RED and USE Methods

*Master High Level Design › Observability*

Source: https://algorithmxlr8.io/hld/golden-signals-red-use

A tutoring platform in Kurnool runs live doubt classes for about 2 lakh students preparing for EAMCET. Its monitoring system collected 4,000 different metrics and showed them on 30 dashboards. The team was proud of how much it could see.

On exam result day traffic tripled. Students complained that payments for new courses were failing and pages were slow. The on call engineer opened the dashboards and saw a sea of graphs. CPU on the app servers was only 40 percent. Memory looked fine. Most charts were green and the few red ones turned out to be harmless. It took 50 minutes to find the cause. The database connection pool had been full the whole time and hundreds of requests were waiting in a queue for a connection.

After that day the team rebuilt its dashboards around a few simple questions. Every service now shows its request rate and its errors and how long requests take. Every resource shows how busy it is and how much work is waiting. The next time the pool filled up a single red panel pointed to it within three minutes.

![Three methods side by side where the golden signals are latency and traffic and errors and saturation while RED for services is rate and errors and duration and USE for resources is utilization and saturation and errors](../images/golden-signals-red-use/overview.png)

*Three short lists that cover most monitoring needs*

This topic explains Google's **golden signals** and the **RED** and **USE** methods. You will learn what each signal means and how to measure it correctly. You will also learn when to use each method and how to combine them into dashboards and alerts. Finally you will see why saturation is often the earliest warning of all.

---

## 1. Why a Short List Matters

Modern systems can produce thousands of metrics. More data does not mean more understanding. During an incident a person needs to answer two questions fast. Are users hurting and where is the problem?

A short and agreed list of signals gives every service the same first view. An engineer who has never seen a service can still read its dashboard in seconds. That is the idea behind all three methods in this topic.

> 💡 **Think of a Doctor's First Checks**
> 
> A doctor does not start with a hundred tests. The first checks are always the same few. Pulse and blood pressure and temperature and oxygen level. These four tell the doctor quickly whether the patient is in trouble and roughly where to look next.
> 
> Detailed tests come afterwards and only where the first checks point. A doctor who ordered every test first would waste hours while the patient waited.
> 
> **The golden signals are the vital signs of a service. Check them first and dig deeper only where they point.**

---

## 2. The Four Golden Signals

Google's Site Reliability Engineering book describes four signals that every user facing system should measure. If you can only measure four things these are the ones.

| Signal | Question | Example Measure |
|---|---|---|
| Latency | How long do requests take? | p50 and p99 response time |
| Traffic | How much demand is there? | Requests per second |
| Errors | How many requests fail? | Share of 5xx replies |
| Saturation | How full is the system? | Pool use and queue length |

### 2.1 Latency

Measure the time to serve a request. Two rules matter. First separate successful requests from failed ones. A failed request that returns in 2 ms makes the average look better while users suffer. Second never rely on the average alone. Use percentiles such as p50 and p95 and p99. The **Latency Percentiles and Tail Latency** topic explains why.

### 2.2 Traffic

Traffic is demand in units that make sense for the system. For a web service it is requests per second. For a video service it may be concurrent streams. For a database it may be queries or transactions per second. Traffic gives context to every other signal. A rise in latency means something different at twice the normal traffic.

### 2.3 Errors

Count requests that fail. Some failures are obvious such as HTTP 500. Others are hidden. A reply of 200 that contains the wrong data is still an error. So is a request that took longer than its promised limit. Decide what counts as failure for each service and write it down.

### 2.4 Saturation

Saturation measures how full the most limited resource is. It might be memory or CPU or a connection pool or a queue. Saturation often predicts trouble before users notice. A pool at 90 percent today will be full tomorrow when traffic rises.

---

## 3. The RED Method

Tom Wilkie proposed RED as a simple version of Google's list for request driven services such as microservices. It has three parts.

| Letter | Meaning | Measure |
|---|---|---|
| R | Rate | Requests per second |
| E | Errors | Failed requests per second or as a share |
| D | Duration | Distribution of request time as a histogram |

RED focuses on what the user feels. If every service shows the same three panels then on call engineers can move between services without learning a new dashboard each time. RED leaves out saturation because that belongs to resources. The USE method covers it.

### 3.1 Measuring RED Correctly

- **Use a histogram for duration:** averages and precomputed percentiles cannot be combined across servers.
- **Label by route:** a slow report should not hide inside a fast homepage.
- **Keep labels small:** route and method and status class are enough. Never label by user id.
- **Measure at the edge and inside:** the load balancer sees what users see and the service sees its own share.

---

## 4. The USE Method

Brendan Gregg created USE to analyse the performance of resources such as CPUs and disks and network links. For every resource check three things.

| Letter | Meaning | CPU Example | Connection Pool Example |
|---|---|---|---|
| U | Utilization | Percent of time busy | Connections in use out of the total |
| S | Saturation | Run queue length | Requests waiting for a connection |
| E | Errors | Hardware faults | Timeouts while waiting |

Utilization alone can mislead. A resource can be 70 percent busy on average and still be completely full during short bursts. Saturation shows the queue that builds up when a resource cannot keep pace. That queue is where latency comes from.

### 4.1 Resources to Check

| Resource | Utilization | Saturation |
|---|---|---|
| CPU | Busy percent | Run queue and throttling |
| Memory | Used percent | Swapping and OOM kills |
| Disk | Busy percent | IO wait queue |
| Network | Bandwidth used | Dropped packets and retransmits |
| Thread pool | Busy threads | Tasks waiting |
| Connection pool | Connections in use | Requests waiting |
| Message queue | Consumer busy time | Queue depth and lag |

Software resources such as pools and queues fail just as often as hardware. Teams often forget them because the cloud provider does not chart them out of the box.

---

## 5. Using RED and USE Together

RED tells you which service hurts. USE tells you why. Start at the top and work down.

![A user request reaches the checkout service where RED shows rate and errors and duration then the database pool where USE shows 40 of 40 connections in use and 300 waiting then database CPU at only 35 percent busy](../images/golden-signals-red-use/layers.png)

*RED finds the hurting service and USE finds the full resource*

1. Check RED at the edge to see whether users are affected.
2. Find the service with high errors or long duration.
3. Check USE for that service's resources and its dependencies.
4. Look for the resource with high saturation.
5. Fix or scale that resource.

In Kurnool the RED panel for checkout showed duration jumping from 200 ms to 6 seconds. USE for the database pool showed 40 of 40 connections in use with 300 requests waiting. The database CPU was only 35 percent busy so the database itself was fine. The pool was simply too small for the new traffic.

---

## 6. Why Saturation Comes First

As a resource gets busier the wait grows slowly at first and then very fast. Queueing theory explains the shape. In a simple model the average wait grows with utilization divided by one minus utilization.

![A bar chart where the average wait is about 10 ms at 50 percent pool use and 23 ms at 70 percent and 40 ms at 80 percent and 90 ms at 90 percent and 190 ms at 95 percent and 990 ms at 99 percent](../images/golden-signals-red-use/saturation.png)

*Wait time explodes as a resource nears full use*

At 50 percent use the wait is small. At 90 percent it is many times larger. At 99 percent it is huge. This is why a system can look calm at 80 percent and fall over at 95 percent with only a small rise in traffic. Alert on saturation early and plan capacity well before the knee of the curve. The **Backpressure Handling** topic shows what to do once queues form.

---

## 7. Turning Signals Into Alerts

Not every signal deserves a page in the middle of the night.

| Signal | Page Someone? | Why |
|---|---|---|
| Error rate at the edge | Yes | Users are failing now |
| p99 latency at the edge | Yes when above the target | Users are waiting now |
| Saturation above 80 percent | Ticket or warning | Trouble is coming soon |
| Traffic drop to near zero | Yes | Something upstream is broken |
| CPU at 90 percent alone | No | Busy is not the same as broken |

Page on symptoms that users feel and not on causes. A high CPU with happy users is not an emergency. Use causes on dashboards to help diagnose. Service level objectives and error budgets make this precise as the **Alerting and Monitoring** topic explains.

### 7.1 Avoiding Noisy Alerts

- **Use a time window:** alert when errors stay high for 5 minutes and not on a single spike.
- **Use rates and not counts:** 50 errors means nothing without knowing the traffic.
- **Require minimum traffic:** 1 failure out of 2 requests at 3 AM is not 50 percent of anything useful.
- **Link each alert to a runbook:** the person paged should know the first steps.

---

## 8. Building the Dashboard

A good service dashboard fits on one screen and reads from top to bottom.

| Row | Panels |
|---|---|
| Top | Traffic and error rate and p50 and p99 latency at the edge |
| Service | RED for each main route |
| Dependencies | RED for calls to the database and cache and other services |
| Resources | USE for CPU and memory and pools and queues |
| Changes | Deploy markers and config changes |

Deploy markers are easy to forget and very useful. Most incidents follow a change so a line that shows when each deploy happened often points straight to the cause. The **Dashboards and Runbooks** topic covers dashboard design in depth.

---

## 9. A Worked Example

Here is the Kurnool platform in numbers.

> 💡 **Dry Run**
> 
> - **Normal traffic:** about 500 checkout requests per second and each holds a database connection for about 40 ms.
> - **Pool need:** 500 times 0.04 seconds means about 20 connections busy on average. The pool has 40 so use is about 50 percent.
> - **Result day:** traffic rises to 1,500 per second. That needs about 60 connections but only 40 exist.
> - **What users saw:** requests queued for a connection and p99 rose from 200 ms to 6 seconds. Errors rose to 12 percent as waits hit the timeout.
> - **What old dashboards showed:** app CPU at 40 percent and database CPU at 35 percent. Both looked healthy.
> - **What USE showed:** pool utilization 100 percent and 300 requests waiting.
> - **Fix:** the pool grows to 100 and a PgBouncer layer is added. Use falls to about 60 percent at peak.
> - **New alert:** a warning fires when pool use stays above 80 percent for 10 minutes.
> - **Next incident:** found in about 3 minutes instead of 50.

| Measure | 4,000 Metrics | Golden Signals With RED and USE |
|---|---|---|
| Time to find the cause | About 50 minutes | About 3 minutes |
| Panels to check first | Hundreds | About 12 |
| Pool saturation visible | No | Yes |
| Alerts on busy CPU | Many and noisy | None |
| Same layout for every service | No | Yes |

---

## 10. Real World Examples

These methods are widely used across the industry.

| Source | Contribution |
|---|---|
| Google SRE book | Defined the four golden signals |
| Tom Wilkie at Grafana Labs | Proposed the RED method |
| Brendan Gregg | Created the USE method for performance analysis |
| Prometheus and Grafana | Common tools for RED dashboards |
| Linux tools such as vmstat and iostat | Show USE metrics for hardware |

---

## 11. Common Mistakes

These mistakes hide problems in plain sight.

- **Watching only averages:** slow requests for a few users vanish in the mean.
- **Mixing failed and successful latency:** fast errors make latency look good.
- **Ignoring software resources:** pools and queues fill long before CPU does.
- **Paging on causes:** high CPU with happy users wakes people for nothing.
- **Too many dashboards:** nobody knows where to look first.
- **Utilization without saturation:** short bursts of full use go unseen.
- **No deploy markers:** the most likely cause of an incident is hidden.
- **Labelling metrics by user id:** the metrics system runs out of memory.

---

## 12. Questions Interviewers Ask

These questions come up whenever monitoring is part of a design.

- **Which signals did Google name as golden?** Latency and traffic and errors and saturation.
- **What is the RED method?** Rate and errors and duration for request driven services.
- **What is the USE method?** Utilization and saturation and errors for each resource.
- **When do you use RED and when USE?** RED for services that users call and USE for the resources behind them.
- **Why measure saturation?** Queues build up before users notice and wait time grows very fast near full use.
- **Why not alert on CPU?** Busy is not broken. Alert on what users feel.
- **Why separate failed and successful latency?** Fast failures make the numbers look better than reality.
- **What would you put on a service dashboard?** Edge golden signals then RED per route then USE for resources and deploy markers.

> **Golden Rule**
> 
> Ask what users feel before you ask what machines feel. Measure rate and errors and duration for every service and watch saturation for every resource behind it.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Golden signals | Latency and traffic and errors and saturation |
| RED | Rate and errors and duration |
| USE | Utilization and saturation and errors |
| RED is for | Services that handle requests |
| USE is for | CPUs and disks and pools and queues |
| Latency | Percentiles and success only |
| Errors | Include wrong data and slow replies |
| Saturation | The queue that forms when full |
| Wait growth | Explodes near full use |
| Alerts | Page on symptoms and not causes |
| Dashboard order | Edge then service then resources |
| Deploy markers | Most incidents follow a change |
