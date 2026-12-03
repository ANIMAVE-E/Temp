# Resilience

*Master High Level Design › Core System Design Concepts*

Source: https://algorithmxlr8.io/hld/resilience

It is 9 pm on a Friday in Pune. A food delivery app is taking around 3,000 orders every minute. Then the payment gateway it depends on stops answering.

In one version of this night the whole app freezes. Order screens spin forever. Even people who only want to track an old order see an error page. The team gets paged and spends an hour restarting servers while angry customers post screenshots online.

In the other version the app notices the gateway trouble within seconds. It stops waiting on the gateway and offers **cash on delivery** and **pay later** for some time. Order tracking keeps working. When the gateway comes back the app quietly switches to online payments again. Most users never find out that anything went wrong.

![A payment gateway failure is handled by four moves so users keep ordering](../images/resilience/overview.png)

*The four moves that keep one failure small*

Same app. Same outage. The only difference is **resilience**. This topic explains what resilience means in system design and why failure is normal at scale. It then walks through every technique that lets a system bend instead of falling over and shows how to measure and test it.

---

## 1. What Is Resilience?

Resilience is the ability of a system to keep doing its most important work when some of its parts fail and to return to normal on its own once the trouble is gone.

Two ideas sit inside that sentence. The first is **absorbing** a failure so that it does not spread from one part to the rest of the system. The second is **recovering** from it without an engineer fixing things by hand at 3 am.

Notice what the definition does not say. It does not promise that nothing breaks. Servers will crash and networks will drop packets and partners will have outages. A resilient system accepts that and is designed so each failure stays small and short.

> 💡 **Think of a Highway**
> 
> A four lane highway gets a broken down truck in one lane. Traffic slows near the truck but cars keep moving through the other three lanes.
> 
> The traffic police put cones around the truck so nobody crashes into it. A tow truck arrives and the lane opens again within the hour. Nobody closes the whole highway because of one truck.
> 
> **Resilience is the cones and the tow truck. The failure still happens but it stays small and it gets cleared.**

### 1.1 Resilience and Its Close Cousins

These words get mixed up in interviews. Each one answers a different question.

| Term | The Question It Answers | Example |
|---|---|---|
| Availability | Is the system up right now? | 99.9% uptime allows about 43 minutes of downtime in a 30 day month |
| Reliability | Does it give correct results over time? | An order is never charged twice |
| Fault Tolerance | Does it keep working with zero impact when a part fails? | A disk array keeps serving data after one disk dies |
| Resilience | Does it bend and then recover when things go wrong? | The app switches to pay later and comes back by itself |

Fault tolerance aims for no visible impact at all and usually needs a lot of spare hardware. Resilience accepts a small impact such as a slower page or a missing feature and keeps the core working. Most real products aim for resilience because full fault tolerance everywhere costs too much.

### 1.2 Resilience Lives in Layers

Resilience is not one feature you switch on. It is built at every layer of a system and a weak layer can undo the others.

| Layer | What Resilience Looks Like | Example |
|---|---|---|
| Infrastructure | No single machine or zone can take the system down | Servers spread over two availability zones |
| Application | Code expects calls to fail and handles it | Timeouts and retries and fallbacks |
| Data | Data survives the loss of a disk or a node | Replicas and backups |
| People and process | The team can spot and fix problems fast | Alerts and runbooks and practice drills |

---

## 2. Why Failures Are Normal

On one laptop failures feel rare. In a large system they happen every single day because there are so many moving parts.

Suppose one server fails once a year on average. Run 1,000 such servers and you should expect almost three server failures every day. Add network switches and databases and outside services and failure becomes the normal state of a big system rather than a rare event.

- **Servers crash:** hardware dies and processes run out of memory or hit a bug.
- **Networks misbehave:** packets get lost and a call that took 20 ms suddenly takes 2 seconds.
- **Dependencies fail:** a payment gateway or an SMS provider goes down and your system is stuck waiting on it.
- **Bad deploys:** a new release has a bug that only shows up under real traffic.
- **Traffic spikes:** a festival sale or a cricket final brings ten times the usual load.
- **Whole zones go dark:** a data center loses power or cooling.
- **Slow failures:** the worst kind where nothing crashes but everything gets slower and slower.

So the real question in system design is never how to stop every failure. It is how to make sure one failure does not turn into a full outage.

---

## 3. The Four Moves of a Resilient System

Almost every resilience technique does one of four jobs. It helps the system detect a failure or contain it or recover from it or degrade gracefully while the problem lasts. Learn these four moves and every pattern you meet later fits into one of them.

### 3.1 Detect Failures Fast

A system cannot handle a failure it has not noticed. The most dangerous failures are not clean crashes. A crashed server refuses connections and the caller knows at once. A server that hangs keeps the caller waiting and that waiting is what spreads the damage.

- **Timeouts:** every network call gets a deadline. If the payment gateway does not answer in 2 seconds the call is treated as failed and the caller moves on.
- **Health checks:** load balancers ping each server every few seconds and stop sending traffic to a server that does not answer.
- **Heartbeats:** nodes in a cluster send small regular signals so the other nodes know they are alive.
- **Error rate tracking:** the client counts recent failures for each dependency so it can spot trouble early.

### 3.2 Contain the Damage

A failure in one place should not eat up resources in other parts of the system. When it does the result is called a **cascading failure**.

Here is how it happens. Every request to the payment gateway holds a server thread while it waits for an answer. When the gateway hangs those threads pile up. Soon there are no free threads left and even the menu page stops loading although the menu has nothing to do with payments.

![Every charge call waits on the silent gateway until the order service has no free threads](../images/resilience/cascade.png)

*How one slow dependency takes down the whole app*

Three patterns stop this spread.

- **Circuit breaker:** after a fixed number of failures the client stops calling the broken dependency for a cooldown period. Calls fail at once instead of waiting. The **Circuit Breaker Pattern** topic explains its three states in detail.
- **Bulkhead:** each dependency gets its own small pool of threads or connections. A slow payment gateway can only use up its own pool and the menu keeps its threads. The **Bulkhead Pattern** topic covers sizing these pools.
- **Load shedding:** when the system is overloaded it rejects low priority requests early to protect the important ones. The **Load Shedding** topic shows how.

### 3.3 Recover Without a Human

Many failures are short. A network blip lasts a second. A crashed process restarts in thirty seconds. A database fails over to its replica in under a minute. Good recovery handles these cases on its own.

- **Retries with backoff:** call again after 100 ms and then 200 ms and then 400 ms so a struggling service gets room to breathe.
- **Jitter:** add a small random delay to each retry so thousands of clients do not all retry at the same instant.
- **Failover:** move traffic to a healthy replica or another zone when the main one is gone.
- **Self healing:** orchestrators such as Kubernetes restart crashed processes and replace dead machines automatically.

Retries come with one serious warning. Only retry an operation that is **idempotent** or protected by an idempotency key. A payment that went through but timed out on the way back can charge the user twice if you blindly send it again. The **Idempotency** topic shows how to make writes safe to repeat.

### 3.4 Degrade Gracefully

When a part is down the system should drop the extras and keep the core. Users forgive a missing feature far more easily than a blank screen. Decide for every feature whether it is core or extra.

| Feature That Failed | Graceful Fallback |
|---|---|
| Recommendations service | Show the most popular dishes in the city |
| Payment gateway | Offer cash on delivery or pay later |
| Review counts | Hide the count and keep the page loading |
| Live delivery map | Show the last known location with an estimated time |
| Search service | Show the restaurant list sorted by distance |

> **Golden Rule**
> 
> Decide every fallback during design and not in the middle of an outage. Each dependency in your diagram needs a clear answer to what happens when it is down.

---

## 4. Choosing Timeouts

Timeouts are the foundation of every other pattern. A breaker cannot trip and a fallback cannot run until a timeout decides that a call has failed. Picking the value is a real design decision.

- **Start from measured latency:** look at the 99th percentile response time of the dependency. If it is 300 ms a timeout around 1 second leaves room for normal slowness without waiting forever.
- **Respect the user's budget:** if the whole page must load in 2 seconds the calls inside it must fit within that budget together.
- **Watch chains of calls:** service A calls B which calls C. If each has a 2 second timeout the user can wait 6 seconds or more. Give inner calls shorter timeouts than outer ones.
- **Pass deadlines along:** gRPC and similar tools let the caller send the time left with the request. Each service then knows how long it really has.
- **Separate connect and read timeouts:** connecting should take milliseconds. Waiting for a response may take longer.

A missing timeout is the most common resilience bug in real systems. Many HTTP clients and database drivers wait for a very long time or forever unless you set a limit yourself.

---

## 5. A Worked Example

Let us put the four moves together for the payment call from the opening story and follow a few real requests through the outage.

The setup has four rules. The gateway is down from 0 to 20 seconds. Each call has a 2 second timeout. A failed call is retried twice after 100 ms and then 200 ms. The circuit breaker opens after 3 failures in a row and waits 20 seconds before it lets one trial call through.

![Order service sends payment calls through a circuit breaker with a fallback and keeps menu and tracking on their own pool](../images/resilience/contained.png)

*Same outage with timeouts and a breaker and a fallback in place*

> 💡 **Dry Run**
> 
> - **Request at 0 s:** the first call times out at 2 s. A retry starts at 2.1 s and times out at 4.1 s. One more retry starts at 4.3 s and also times out. That makes 3 failures in a row so the breaker opens at 6.3 s and the order is saved as pay later.
> - **Requests at 10 s and 15 s:** the breaker is open until 26.3 s. These calls do not wait at all. The user sees the pay later option in a few milliseconds.
> - **Menu and tracking all along:** they run on their own thread pool so they stay fast through the whole outage.
> - **Request at 30 s:** the cooldown is over so one trial call goes through. The gateway has been healthy since 20 s so the payment succeeds and the breaker closes.
> - **Request at 31 s:** the breaker is closed and the payment goes online as usual.

| Time | Breaker | What Happens | What The User Sees |
|---|---|---|---|
| 0 s | Closed and then open | 3 calls time out with 0.1 s and 0.2 s gaps | Pay later after about 6 seconds |
| 10 s | Open | No call is made | Pay later at once |
| 15 s | Open | No call is made | Pay later at once |
| 30 s | Half open then closed | One trial call succeeds | Online payment works |
| 31 s | Closed | Normal call | Online payment works |

Only the first unlucky user waits about 6 seconds. Everyone after that gets an instant answer and the menu and tracking pages never slow down. Without the timeout and the breaker every request would hang until the gateway came back and the threads would run out long before that.

---

## 6. Measuring Resilience

Resilience is not a feeling. Teams track a few numbers to know how well their system handles failure and whether it is getting better.

| Metric | What It Tells You |
|---|---|
| MTTD (mean time to detect) | How quickly the team notices that something is wrong |
| MTTR (mean time to recover) | How long users feel the problem once it starts |
| MTBF (mean time between failures) | How often serious failures happen |
| Blast radius | How many users or features one failure can touch |
| Error budget | How much failure the SLO allows before releases slow down |

Resilient systems focus on MTTR and blast radius more than MTBF. You cannot stop every failure but you can make each one short and small. A team that recovers in two minutes from a weekly failure often gives users a better experience than a team that fails once a quarter and needs a day to recover.

---

## 7. Testing Resilience

A fallback that has never run is a guess. Resilient teams test failure on purpose so the first real outage is not the first test.

- **Unit and integration tests:** simulate timeouts and errors from each dependency and check that the fallback runs.
- **Load tests:** push the system past its limits in a test environment and watch how it degrades.
- **Fault injection:** add delay or errors to a real dependency for a small share of traffic.
- **Game days:** the team turns off a database replica or a zone in a planned exercise and practises the response.
- **Chaos engineering:** tools randomly kill instances in production so weaknesses show up during working hours. The **Chaos Engineering and Fault Injection** topic covers this practice.

---

## 8. Resilience and People

Software patterns handle short failures. Longer and stranger failures need people and good process.

- **Clear alerts:** alerts fire on user impact such as a rising error rate and not on every small blip.
- **Runbooks:** written steps for known problems help the person on call act quickly.
- **Blameless postmortems:** after an incident the team studies what happened and fixes the system rather than blaming a person.
- **Ownership:** every service has a team that knows it and answers for it.

---

## 9. Real Systems That Use It

The patterns in this topic were shaped by large companies that run at huge scale.

- **Netflix:** made the circuit breaker famous through its Hystrix library and popularised chaos engineering with Chaos Monkey which shuts down servers at random.
- **AWS:** publishes guidance on timeouts and retries with jitter after finding that synchronised retries made outages worse.
- **Kubernetes:** builds self healing into the platform by restarting failed containers and moving work off dead nodes.

---

## 10. Common Mistakes

Most resilience bugs come from a small set of repeated mistakes.

- **No timeouts:** many libraries wait forever unless you set a limit. One hung dependency can then freeze your whole service.
- **Retry storms:** retrying at every layer multiplies traffic. Three layers with three tries each turn one user request into 27 calls on the last service.
- **Retrying everything:** retrying a validation error or a non idempotent write causes harm instead of recovery.
- **Fallbacks that share the same weak spot:** a backup path that reads from the same database fails at the same moment as the main path.
- **Untested recovery:** a failover that nobody has run in months usually fails on the day it is needed.
- **Treating everything as critical:** if every feature must always work there is nothing to drop during an outage.

---

## 11. Questions Interviewers Ask

Interviewers rarely ask for resilience by name. They ask what happens when a component fails. These answers cover the common follow ups.

- **What happens if the payment service is down?** Calls time out quickly and a circuit breaker opens. Orders fall back to pay later or cash and the rest of the app keeps working on its own thread pool.
- **How do you stop one slow service from taking down others?** Timeouts on every call plus bulkheads so each dependency has its own limited pool of threads or connections.
- **Is it safe to retry?** Only for idempotent operations or with an idempotency key. Use exponential backoff with jitter and a small retry limit.
- **How is resilience different from availability?** Availability measures uptime. Resilience is the set of design choices that keeps uptime high when parts fail.
- **How would you know your design is resilient?** Measure detection and recovery time and run planned failure tests such as game days.

> **Golden Rule**
> 
> A resilient design does not promise that nothing fails. It promises that a failure stays small and goes away on its own.

---

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Keep the core working when parts fail and recover without a human |
| Why it matters | At scale failure happens every day so design for it |
| Four moves | Detect and contain and recover and degrade |
| Detect | Timeouts and health checks and heartbeats |
| Contain | Circuit breakers and bulkheads and load shedding |
| Recover | Retries with backoff and jitter and failover and self healing |
| Degrade | Fallbacks decided during design |
| Retry rule | Only idempotent operations or with an idempotency key |
| Measure | MTTD and MTTR and blast radius and error budget |
| Test | Fault injection and game days and chaos engineering |
