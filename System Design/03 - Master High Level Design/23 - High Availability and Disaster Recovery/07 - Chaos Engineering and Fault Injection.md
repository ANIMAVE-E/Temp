# Chaos Engineering and Fault Injection

*Master High Level Design › High Availability and Disaster Recovery*

Source: https://algorithmxlr8.io/hld/chaos-engineering

A fantasy cricket app in Gurugram sees its biggest traffic minutes before each IPL match starts. Millions of users rush to join contests before the deadline. The app runs dozens of services and the team tests each one carefully before every release.

One evening the recommendation service that suggests teams becomes slow. It does not crash. It just takes two seconds to answer instead of fifty milliseconds. The join contest flow calls it on every join and waits. Joins start timing out. Users miss the deadline and flood social media. The recommendation feature was a nice extra. Nobody had ever asked what happens to joins when it is slow.

Every service had passed its tests. The failure lived in the way they depended on each other under real conditions.

![A loop that defines steady state metrics then forms a hypothesis then injects a real world fault then observes the metrics and asks whether steady state held and grows the blast radius if yes or fixes the weakness if no](../images/chaos-engineering/loop.png)

*The chaos engineering experiment loop*

This topic explains **chaos engineering** and **fault injection**. You will learn how to run safe experiments that reveal weaknesses before real incidents expose them. You will also learn which faults to inject and the tools to inject them and how to keep the blast radius small and what teams typically discover.

---

## 1. What Is Chaos Engineering?

Chaos engineering is the practice of running careful experiments on a system to learn how it behaves when things go wrong. The team injects realistic faults such as a slow dependency or a dead server and checks whether users are affected.

The name sounds reckless but the practice is disciplined. Netflix popularised it around 2011 with Chaos Monkey which randomly shut down production servers during working hours. Engineers had to build services that survived losing servers because it happened every day. The Principles of Chaos Engineering later described the method as experimentation that builds confidence in a system's ability to withstand turbulent conditions.

> 💡 **Think of a Fire Drill at an Office**
> 
> An office does not wait for a real fire to learn whether the exits work. It runs a drill on a normal afternoon. People find that one stairway door is locked and the alarm cannot be heard in the pantry.
> 
> Nobody is hurt because the fire is pretend and everyone knows a drill is happening. The problems get fixed before a real emergency.
> 
> **Chaos engineering is a fire drill for software. You create a controlled failure on purpose so you find the locked doors before a real failure does.**

---

## 2. Why Do It

Traditional testing checks that code does what it should. Chaos engineering checks what the whole system does when parts misbehave.

- **Failures are certain:** servers die and networks drop packets and dependencies slow down. The only question is whether you learn about weaknesses on your terms or during an outage.
- **Complex systems surprise people:** interactions between dozens of services cannot be predicted by reading code.
- **Staging is not production:** traffic patterns and data sizes and configurations differ.
- **Recovery paths rot:** failover and retries and fallbacks are rarely used so they break unnoticed.

---

## 3. The Experiment

A chaos experiment follows a scientific method.

1. **Define steady state:** pick metrics that show the system is healthy for users such as contest joins per minute and p99 join latency.
2. **Form a hypothesis:** state what should happen such as if recommendations are slow joins will still succeed at normal speed.
3. **Choose a fault:** pick a realistic event such as adding two seconds of delay to the recommendation service.
4. **Limit the blast radius:** apply the fault to a small slice such as 1% of traffic or one server.
5. **Run and observe:** watch the steady state metrics compared with a control group.
6. **Conclude:** if steady state held confidence grows. If it broke a weakness was found and must be fixed.

Set stop conditions before starting. If joins drop by more than 2% the experiment ends automatically. Chaos engineering is about learning safely and not about causing outages.

### 3.1 Choosing Steady State Metrics

Pick metrics that describe what users experience rather than machine health. CPU at 80% says little. Contest joins per minute dropping by a fifth says a lot. Netflix famously watches stream starts per second because it captures whether people can press play. Good steady state metrics move quickly when something breaks and have a predictable daily pattern so a dip stands out.

---

## 4. Faults to Inject

Inject faults that really happen in production.

| Fault | Example | What It Reveals |
|---|---|---|
| Instance failure | Terminate a server or container | Whether load balancers and autoscaling recover |
| Latency | Add 2 seconds to a dependency | Missing timeouts and blocked threads |
| Errors | Make a dependency return 500 for 10% of calls | Retry and fallback behaviour |
| Dependency outage | Block all traffic to the cache | Whether the database survives without the cache |
| Network trouble | Drop packets or partition two services | Timeout and split brain handling |
| Resource pressure | Fill the disk or use all CPU | Alerts and graceful degradation |
| Clock skew | Shift a server's clock by minutes | Token expiry and ordering bugs |
| Zone or region loss | Move all traffic away from a zone | Failover readiness and capacity |

Latency faults are often the most revealing. A dead dependency fails fast and is easy to handle. A slow one ties up threads and connections while callers wait which is exactly what hurt the Gurugram app.

---

## 5. How Faults Are Injected

Faults can be injected at several layers.

| Layer | Method | Tools |
|---|---|---|
| Infrastructure | Stop servers or containers or whole zones | Chaos Monkey and AWS Fault Injection Service and Chaos Mesh and LitmusChaos |
| Network | Add delay or loss or block ports between services | Linux traffic control and Toxiproxy |
| Service mesh | Inject delays or errors into chosen routes | Istio fault injection |
| Application | Feature flags that make code paths fail on purpose | Custom flags in the app |
| Managed platforms | Commercial fault injection with safety controls | Gremlin |

Service mesh and application level injection are the most precise. They can target one route for one percent of users and stop instantly.

---

## 6. Keeping the Blast Radius Small

The blast radius is how much of the system and how many users an experiment can affect. Start tiny and grow only when each step passes.

![Experiment scope grows from staging with no real users to one server in production to 1% of traffic with stop conditions to one zone during business hours to a whole region on a planned game day](../images/chaos-engineering/blast.png)

*Grow the blast radius only after each step passes*

- **Start in staging** to catch obvious problems.
- **Move to production in tiny slices** because only production shows real behaviour.
- **Automate stop conditions** on user facing metrics.
- **Run during working hours** with the owning team watching.
- **Tell support and on call** so an experiment is never mistaken for a real incident.

---

## 7. Game Days

A game day is a scheduled session where a team practises a realistic failure together.

1. Pick a scenario such as losing the primary database during peak traffic.
2. Prepare the injection and the rollback and the metrics to watch.
3. Run it with the on call engineers responding as they would in a real incident.
4. Note every surprise such as missing dashboards or wrong runbook steps or slow alerts.
5. Review afterwards and turn findings into tasks.

Game days test people and processes as well as software. The **Disaster Recovery** topic describes larger drills that use the same idea.

---

## 8. Making It Routine

One experiment finds today's weaknesses. New code adds new ones every week.

- **Automate proven experiments:** once an experiment passes run it on a schedule such as every week.
- **Run some in the delivery pipeline:** a staging stage can kill instances and add latency before a release reaches production.
- **Track results over time:** an experiment that passed for months and suddenly fails points at a recent change.

### 8.1 The People Side

Chaos engineering needs trust. Leaders must agree that small planned failures are better than large surprise ones. Teams must feel safe reporting what broke without blame. Schedule experiments away from critical business events. No experiment should run on the day of a big sale or an exam result or a major match. Share findings widely so other teams learn from each discovery.

Measure the programme by what it changes. Count weaknesses found and fixed. Watch whether real incidents become smaller and shorter. Note how quickly on call engineers resolve incidents they have practised.

---

## 9. Getting Started

Chaos engineering needs a few foundations first.

- **Observability:** you cannot judge an experiment without clear metrics and traces. The **Three Pillars of Observability** topic covers these.
- **Basic resilience:** timeouts and retries with backoff and circuit breakers should exist before testing them.
- **Fix known problems first:** if you already know a fault will cause an outage fix it rather than proving it.
- **Start with one hypothesis:** pick the dependency you worry about most.

---

## 10. What Teams Typically Find

The first experiments almost always reveal something.

| Finding | Typical Fix |
|---|---|
| No timeout on a call | Add a short timeout such as 200 ms |
| Retries that multiply load | Limit retries and add backoff with jitter |
| A hidden single point of failure | Add redundancy or a fallback |
| Alerts that never fire | Alert on user facing symptoms |
| Runbooks that are wrong | Update and rehearse them |
| Optional features blocking core flows | Call them asynchronously or with a fallback |

Each fix makes the next real incident smaller. The **Circuit Breaker Pattern** and **Graceful Degradation** topics describe the most common fixes.

---

## 11. Chaos for Data Systems

Databases and queues deserve their own experiments.

- **Failover drills:** kill the database primary and measure how long writes fail.
- **Replica lag:** slow replication and check whether reads show stale data in ways users notice.
- **Partition tests:** split a cluster and verify no acknowledged writes are lost.

Kyle Kingsbury's Jepsen project became famous for testing distributed databases under partitions and finding cases where they lost acknowledged data. Teams building on distributed stores can use similar tests to confirm the guarantees they rely on.

---

## 12. A Worked Example

After the incident the Gurugram team runs a chaos experiment on the join flow. Normal join p99 latency is 300 ms and about 50,000 joins happen per minute at peak.

![The app asks the join service to join contest 4410 and the join service asks the recommendation service for suggestions which has a 2 second delay injected so the join completes after 2.4 seconds because it waited for something it did not need](../images/chaos-engineering/cascade.png)

*A slow optional dependency slows a critical flow*

> 💡 **Dry Run**
> 
> - **Hypothesis:** if recommendations slow down to 2 seconds joins still complete under 500 ms.
> - **Scope:** the delay is injected for 1% of join requests through the service mesh with a stop condition if join errors exceed 1%.
> - **Result:** affected joins take about 2.4 seconds at p99. The hypothesis fails.
> - **Cause:** the join service calls recommendations synchronously with no timeout. Each slow call holds one of its 200 worker threads.
> - **Projected impact at full scale:** 50,000 joins a minute is about 833 per second. At 2.4 seconds each that needs about 2,000 threads in flight against 200 available so joins queue and fail.
> - **Fix:** recommendations are fetched in parallel with a 150 ms timeout and skipped if late. The join no longer depends on them.
> - **Rerun:** with the same fault join p99 stays at about 310 ms. The team adds this experiment to a weekly automated suite.

| Measure | Before the Fix | After the Fix |
|---|---|---|
| Join p99 with slow recommendations | About 2.4 s | About 310 ms |
| Threads needed at peak | About 2,000 | About 260 |
| Joins blocked by an optional feature | Yes | No |

---

## 13. Common Mistakes

Chaos engineering goes wrong when it loses its discipline.

- **Breaking things without a hypothesis:** you cause pain and learn little.
- **No stop conditions:** a small experiment grows into a real outage.
- **Starting with a whole region:** the blast radius is far too large for a first test.
- **Running at night without the owning team:** nobody is ready to respond or learn.
- **Not fixing what you find:** experiments become theatre.
- **Skipping observability:** you cannot tell whether steady state held.

---

## 14. Questions Interviewers Ask

Chaos engineering comes up in reliability and operations discussions. These answers cover the usual follow ups.

- **What is chaos engineering?** Running controlled experiments that inject real world faults to find weaknesses before they cause outages.
- **How do you run an experiment safely?** Define steady state and a hypothesis then start with a tiny blast radius and automatic stop conditions.
- **What faults would you inject first?** Latency and errors in dependencies and loss of servers because they are common and revealing.
- **Should you run it in production?** Yes in small slices once staging passes because only production shows real behaviour.
- **What is a game day?** A scheduled team exercise that simulates a realistic incident end to end.
- **What do teams usually find?** Missing timeouts and retry storms and hidden single points of failure and broken runbooks.

> **Golden Rule**
> 
> Break things on purpose in small and careful ways so you learn before your users notice anything. Always start with a hypothesis and a stop button.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Chaos engineering | Controlled experiments with real world faults |
| Origin | Netflix Chaos Monkey around 2011 |
| Steady state | User facing metrics that show health |
| Hypothesis | What should happen under the fault |
| Faults | Latency and errors and dead servers and partitions |
| Tools | Chaos Mesh and Litmus and Toxiproxy and Istio and AWS FIS |
| Blast radius | Start tiny and grow step by step |
| Stop conditions | Automatic abort on user impact |
| Game day | Team practice of a realistic incident |
| Common finds | Missing timeouts and retry storms and hidden dependencies |
