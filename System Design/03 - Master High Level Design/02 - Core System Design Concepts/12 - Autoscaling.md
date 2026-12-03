# Autoscaling

*Master High Level Design › Core System Design Concepts*

Source: https://algorithmxlr8.io/hld/autoscaling

It is a Sunday evening in Hyderabad and a cricket streaming app has 50,000 people watching a pre match show. Twenty minutes later the final starts and two million people open the app at once.

The team had planned for a big night and kept 40 servers running. It was not enough. Video started buffering and the login page timed out for thousands of fans. At 4 am the next morning the same 40 servers sat almost idle and the cloud bill kept running.

Both problems have the same root cause. The number of servers was fixed while the traffic was not.

![Metrics flow into an autoscaler that adds or removes servers and the pool sends new readings back](../images/autoscaling/overview.png)

*The autoscaling loop*

**Autoscaling** fixes this by letting the system add servers when demand rises and remove them when it falls. This topic explains how the loop works and the details that decide whether it helps or hurts.

---

## 1. What Is Autoscaling?

Autoscaling is the automatic change of compute capacity based on demand. The system watches a few metrics and adds or removes servers or containers so that each one stays at a healthy level of load.

It has two goals that pull in opposite directions. During a peak it protects **performance** by adding capacity before users feel the slowdown. During quiet hours it protects **cost** by switching off capacity nobody is using.

> 💡 **Think of a Toll Plaza**
> 
> A toll plaza on a highway has twelve booths. On a holiday morning the queues grow so the staff open all twelve booths.
> 
> Late at night only two booths stay open because a few cars pass every minute. Nobody needs twelve people waiting in empty booths.
> 
> **Autoscaling is the plaza manager who watches the queue and opens or closes booths so cars never wait long and staff are never idle for hours.**

### 1.1 The Four Directions of Scaling

Autoscaling usually means adding more machines. It helps to know all four words because interviewers use them freely.

| Term | What Changes | Typical Use |
|---|---|---|
| Scale out | Add more servers to the pool | Web and API servers during a peak |
| Scale in | Remove servers from the pool | Quiet hours at night |
| Scale up | Give one server more CPU or memory | A database that cannot be split easily |
| Scale down | Give one server less CPU or memory | An oversized machine after a cleanup |

Most autoscaling in practice is horizontal. Adding and removing identical servers is fast and safe. Resizing a single machine usually needs a restart which makes it a poor fit for sudden spikes.

---

## 2. What the Autoscaler Watches

An autoscaler is only as good as the metric it follows. A good metric rises when users are about to suffer and falls when capacity is wasted.

| Metric | Good For | Watch Out For |
|---|---|---|
| CPU utilisation | Compute heavy services | Services that mostly wait on databases stay at low CPU even when slow |
| Requests per server | Web and API servers | Requests that differ a lot in cost |
| Response latency | User facing services | Latency can rise because of a slow database and more servers will not help |
| Queue length | Background workers | Needs a clear idea of how fast one worker drains the queue |
| Business metrics | Rides or orders per minute | Needs custom instrumentation |

Pick the metric that best matches the real bottleneck. A video encoding worker should scale on queue length. A checkout API might scale on requests per server.

---

## 3. How the Autoscaling Loop Works

Every autoscaler is a control loop that runs again and again. Knowing its steps explains most of its behaviour including why it sometimes reacts slower than you expect.

1. **Collect:** read the chosen metric from every server. In Kubernetes the Horizontal Pod Autoscaler checks every 15 seconds unless configured otherwise.
2. **Average:** combine the readings into one number such as average CPU across the pool.
3. **Compare:** compare that number with the target and work out the desired number of servers.
4. **Ignore small differences:** Kubernetes skips changes when the ratio is within 10% of the target so the pool does not twitch on noise.
5. **Apply limits:** clamp the result between the minimum and the maximum.
6. **Act:** start new servers or drain old ones.
7. **Wait:** scale down decisions use a stabilisation window. Kubernetes looks at the last 5 minutes and uses the highest recommendation so a brief dip does not remove servers too early.

![The autoscaler collects metrics and works out the desired count and clamps it and then starts or drains servers before repeating](../images/autoscaling/loop.png)

*The autoscaling control loop*

Add the time to start a server and the full reaction time is often one to five minutes. That gap is why autoscaling alone cannot absorb a spike that arrives in seconds.

---

## 4. Scaling Policies

A policy turns a metric reading into a decision. Cloud providers and Kubernetes support a few common kinds and teams often combine them.

### 4.1 Target Tracking

You pick a target such as 60% CPU and the autoscaler keeps the average close to it. Kubernetes uses a simple formula to do it.

**desired servers = current servers × current metric ÷ target metric** and the result is rounded up.

With 10 servers at 90% CPU and a 60% target the autoscaler asks for 10 × 90 ÷ 60 = 15 servers. Target tracking is the easiest policy to reason about and a sensible first choice.

### 4.2 Step Scaling

Step scaling reacts in fixed jumps. For example add 2 servers when CPU crosses 70% and add 5 servers when it crosses 85%. It gives more control when the load pattern is well known.

### 4.3 Scheduled Scaling

Some peaks are on the calendar. A cricket final or a 12 noon sale or a results announcement starts at a known time. Scheduled scaling adds servers half an hour before the event so they are warm when users arrive.

### 4.4 Predictive Scaling

Predictive scaling learns from past weeks of traffic and adds capacity before the usual daily rise. It works well for steady daily patterns and poorly for surprises so it is always paired with a reactive policy.

---

## 5. Scaling Workers With Queues

Background workers such as email senders or video encoders should not scale on CPU. They should scale on the amount of waiting work in their queue.

**Workers needed = jobs waiting ÷ (jobs one worker finishes per second × seconds allowed to clear the backlog)**

Suppose 12,000 jobs are waiting and one worker finishes 20 jobs per second. If the team wants the queue cleared within 60 seconds the autoscaler needs 12,000 ÷ (20 × 60) = 10 workers. When the queue is empty it can scale down to the minimum. Tools such as KEDA bring this queue based scaling to Kubernetes.

---

## 6. The Hard Parts

Adding servers sounds simple. Most autoscaling trouble comes from the details below.

- **Warm up time:** a new server needs time to boot and load code and fill its caches. If that takes 4 minutes the autoscaler must act before the peak and not during it.
- **Cooldown:** after a scaling action the autoscaler waits a few minutes before deciding again. Without it the pool keeps growing and shrinking every minute which is called flapping.
- **Minimum and maximum:** a minimum keeps enough servers for a sudden burst. A maximum protects the cloud bill and the database from runaway growth.
- **Graceful scale in:** a server being removed should stop taking new requests and finish the current ones first. This is called connection draining.
- **Downstream limits:** twenty new app servers can open thousands of new database connections and knock the database over.

### 6.1 Servers Must Be Stateless

Autoscaling only works if any server can handle any request. If a user's session lives in the memory of Server 2 then removing Server 2 logs that user out.

The fix is to keep state outside the servers. Sessions go to a shared store such as Redis and data goes to the database. Then a server added a minute ago can serve any user right away.

![A load balancer sends traffic to four identical servers that keep sessions in Redis and data in the database](../images/autoscaling/stateless.png)

*Stateless servers let the pool grow and shrink freely*

The **Stateful vs Stateless Architecture** topic covers this design choice in more depth.

### 6.2 Choosing the Minimum and the Maximum

These two numbers protect the system at both ends and deserve real thought.

- **Minimum:** enough servers to carry normal traffic plus a burst that might arrive before new servers warm up. Never less than two so one crash does not take the service down.
- **Maximum:** set by the budget and by what the layers behind the servers can take. If each app server opens 20 database connections and the database allows 600 then 30 servers is a hard ceiling.
- **Review both:** traffic patterns change so revisit these numbers every few months.

---

## 7. A Worked Example

Let us follow the streaming app through the final with target tracking switched on. The target is 60% CPU. The minimum is 10 servers and the maximum is 30. New servers take 3 minutes to warm up and scale in waits for a 10 minute cooldown.

> 💡 **Dry Run**
> 
> - **7:00 pm:** 10 servers run at 54% CPU. The formula gives 10 × 54 ÷ 60 = 9 servers but the minimum is 10 so nothing changes.
> - **7:20 pm:** the match starts and CPU jumps to 90%. The formula gives 10 × 90 ÷ 60 = 15 so the autoscaler adds 5 servers.
> - **7:23 pm:** the 5 new servers finish warming up. The same load now spreads over 15 servers so CPU settles near 60%.
> - **7:40 pm:** more fans join and CPU climbs to 84%. The formula gives 15 × 84 ÷ 60 = 21 so 6 more servers are added.
> - **10:30 pm:** the match ends and CPU falls to 20%. The formula gives 21 × 20 ÷ 60 = 7 which is below the minimum. After the cooldown the pool drains back to 10 servers.

| Time | CPU | Servers | Action |
|---|---|---|---|
| 7:00 pm | 54% | 10 | Stay at the minimum |
| 7:20 pm | 90% | 10 to 15 | Scale out by 5 |
| 7:40 pm | 84% | 15 to 21 | Scale out by 6 |
| 10:30 pm | 20% | 21 to 10 | Scale in after the cooldown |

Now compare the cost. Running 21 servers all day uses 21 × 24 = 504 server hours. With autoscaling the pool sits at 10 servers most of the day and grows for about three hours. That comes to roughly 275 server hours which is about 45% cheaper with better performance at the peak.

---

## 8. Where Autoscaling Lives

You rarely build an autoscaler yourself. Every major platform offers one and the idea is the same everywhere.

| Platform | What Scales | Name |
|---|---|---|
| AWS | Virtual machines | Auto Scaling Groups |
| Kubernetes | Pods of a service | Horizontal Pod Autoscaler |
| Kubernetes | Nodes in the cluster | Cluster Autoscaler |
| Serverless | Function instances | Built in per request scaling |

In Kubernetes the two work together. The Horizontal Pod Autoscaler adds pods and when the nodes run out of room the Cluster Autoscaler adds nodes.

### 8.1 Vertical Autoscaling

Kubernetes also offers a Vertical Pod Autoscaler. Instead of adding pods it changes how much CPU and memory each pod asks for based on what it really uses. It is useful for services that are hard to split and for setting sensible resource requests on new services.

Vertical changes usually restart the pod to apply the new size so they are slower and more disruptive than adding pods. Teams avoid letting the vertical and horizontal autoscalers react to the same CPU metric because they would fight each other.

---

## 9. Autoscaling and Cost

Autoscaling saves money only when it is paired with the right way of buying servers. Cloud providers sell the same machine in different ways.

| Buying Option | Price | Best Used For |
|---|---|---|
| Reserved or committed use | Cheapest for steady use | The minimum pool that runs all day |
| On demand | Full price with no commitment | Extra servers added during peaks |
| Spot or preemptible | Very cheap but can be taken back | Workers that can stop and resume |

Spot servers can be reclaimed at short notice. AWS gives a two minute warning before taking one back. They suit queue workers that can pick up the job again on another machine. They do not suit the only copy of a user facing service.

Serverless platforms such as AWS Lambda take this idea to the extreme. They scale per request and charge only for the time code runs. The trade off is a cold start delay when a new instance is created. That delay can range from a fraction of a second to a few seconds depending on the language and package size.

---

## 10. Monitoring and Testing Autoscaling

An autoscaler that has never faced a spike is an untested promise. Watch it and test it before the big day.

| What to Watch | Why It Matters |
|---|---|
| Desired and actual server count | A gap means servers fail to start or hit a quota |
| Time from scale decision to ready server | Shows the real warm up delay |
| Metric value against the target | Shows whether the policy keeps up with demand |
| Scaling events per hour | Many events in a row point to flapping |
| Cloud quota usage | Running out of quota silently caps scaling |

Before a known peak run a load test that ramps traffic the way real users would. Check that new servers start in time and that the database and caches behind them survive the extra connections.

---

## 11. Common Mistakes

These mistakes turn autoscaling from a safety net into a new source of outages.

- **Scaling on the wrong metric:** a service that waits on a slow database shows low CPU so it never scales even while users suffer.
- **No maximum:** a bug or a bot attack can scale the pool to hundreds of servers and send a huge bill.
- **A minimum that is too low:** a sudden spike arrives faster than new servers can warm up.
- **Ignoring the database:** app servers scale but the single database behind them does not.
- **Aggressive scale in:** removing servers too quickly causes flapping and dropped requests.

> **Golden Rule**
> 
> Autoscaling is reactive and new servers are never instant. Keep enough headroom for the first few minutes of any spike and scale before known events.

---

## 12. Questions Interviewers Ask

When a design has uneven traffic the interviewer expects autoscaling to come up. These answers cover the usual questions.

- **What metric would you scale on?** The one that matches the bottleneck. CPU for compute heavy APIs and queue length for workers and requests per server for simple web tiers.
- **Why not just add more servers all the time?** Idle servers cost money for most of the day. Autoscaling keeps performance at peaks and cuts cost in quiet hours.
- **Can autoscaling handle a sudden spike?** Not alone because new servers take minutes. Keep headroom and use scheduled scaling before known events and load shedding for surprises.
- **What must be true about the servers?** They must be stateless so any server can be added or removed without losing user data.
- **What else breaks when servers scale out?** Databases and caches behind them can run out of connections so set a maximum and use pooling.

---

## 13. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Add or remove servers automatically based on demand |
| Goals | Performance at peaks and lower cost in quiet hours |
| Loop | Collect then compare then clamp then act then wait |
| Target tracking formula | Desired = current servers × current metric ÷ target and round up |
| Other policies | Step and scheduled and predictive |
| Workers | Scale on queue length and the time allowed to clear it |
| Must have | Stateless servers with shared session storage |
| Limits | Minimum for bursts and maximum for budget and the database |
| Watch out | Warm up time and flapping and downstream limits |
| Tools | Auto Scaling Groups and the Kubernetes HPA and KEDA |
