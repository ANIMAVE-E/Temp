# Admission Control

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/admission-control

An online test platform in Sikar runs Sunday mock exams for about 40,000 students preparing for engineering and medical entrance tests. At 9 AM sharp everyone logs in and opens the paper. The servers comfortably handle about 12,000 calls each second.

One Sunday a popular teacher shared the link with students from other cities too. Load hit about 25,000 requests a second at 9:00. The servers tried to serve every request. Queues grew and each request took twenty seconds. Phones gave up after ten seconds and retried. The servers kept working on requests whose students had already left. Successful answers dropped to almost nothing even though CPU was at 100 percent. The test was cancelled and rescheduled.

The servers were busy but doing useless work. The team added **admission control**. Each server now checks its own queue wait and CPU before accepting a request. When it is full it refuses extra requests in two milliseconds with a polite please retry. Saving answers and submitting the test always get in first. The next big Sunday load reached 28,000 requests a second and every admitted student wrote the test smoothly.

![A chart compares successful requests as offered load grows from 5 to 30 thousand a second where with admission control shown as bars success rises to 12 thousand and stays there while without it shown as a line success peaks at 11 thousand and then collapses to 1 thousand](../images/admission-control/goodput.png)

*Admission control keeps useful work steady when load goes past capacity*

This topic explains **admission control**. You will learn why overloaded systems collapse and how deciding at the door prevents it. You will also learn which signals to watch and how to admit by priority. Finally you will see how clients and queues can cooperate with admission control and how large companies do it.

---

## 1. What Overload Does

A system past its capacity does not just slow down a little. It often collapses.

| Term | Meaning |
|---|---|
| Throughput | Requests the system works on each second |
| Goodput | Requests that finish in time to be useful |
| Congestive collapse | Throughput stays high while goodput falls toward zero |

1. More requests arrive than the server can finish.
2. Queues grow and every request waits longer.
3. Clients time out and leave but the server still finishes their work.
4. Clients retry which adds even more load.
5. Almost all work now serves requests whose clients already left.

The fix is counter intuitive. Serving fewer requests on purpose lets more requests succeed.

### 1.1 Why Retries Make It Worse

Retries multiply quickly across layers. If the app retries three times and the gateway retries three times and the service retries its database three times then one failed tap can become twenty seven database calls. During overload these extra calls arrive exactly when the system can least afford them. Retry only at one layer and only with backoff.

> 💡 **Think of a Railway Reservation Counter**
> 
> A reservation counter can serve about sixty people an hour. On a festival morning three hundred arrive. If the clerk tries to serve everyone a little at a time nobody gets a ticket before the train leaves.
> 
> A sensible station master stops the line at a point and tells late arrivals to come back in an hour or use the website. The people already in line get their tickets in time.
> 
> **Stopping the line early is admission control. Turning some people away quickly is kinder than failing everyone slowly.**

---

## 2. What Admission Control Is

Admission control decides at the entrance whether to accept a request at all.

![An incoming request goes through an admission check of CPU and queue wait and priority and if admitted goes to the mock test service which gives a fast answer while a rejected request gets a 503 with Retry-After 20 seconds within 2 ms](../images/admission-control/gate.png)

*Accept only what can be served well and refuse the rest quickly*

- **Decide early:** before parsing the body or touching the database.
- **Reject cheaply:** a refusal should cost a tiny fraction of real work.
- **Answer clearly:** return 503 or 429 with a Retry-After header.
- **Protect admitted work:** requests that get in should finish quickly.

Admission control is the general idea. **Load shedding** is the action of dropping requests. Rate limits and concurrency limits are specific tools that admission control can use. The **Concurrency Limits** topic covers the in flight side.

### 2.1 Admission Control and Autoscaling

Autoscaling adds capacity but it needs minutes. Admission control acts in milliseconds but cannot create capacity. They work best together. Admission control keeps the system healthy during the first few minutes of a spike while autoscaling brings new servers online. As capacity grows the admission check automatically lets more requests in.

| Tool | Speed | Effect |
|---|---|---|
| Admission control | Milliseconds | Protects what you have |
| Autoscaling | Minutes | Adds more of it |
| Pre scaling | Planned ahead | Ready before the spike |

---

## 3. Signals for the Decision

A server needs a quick measure of how full it is.

| Signal | Strength | Weakness |
|---|---|---|
| CPU use | Easy to read | Lags and ignores waiting on databases |
| Requests in flight | Direct and cheap | Needs a good limit value |
| Queue length | Shows backlog | Long queues of tiny jobs may be fine |
| Queue wait time | Shows what users feel | Needs timestamps on each request |
| Recent latency | Reflects real experience | Noisy and needs smoothing |
| Dependency health | Catches slow databases | Needs extra checks |

### 3.1 Combining Signals

Many systems watch two or three signals and reject when any one crosses its line. Add **hysteresis** so the server does not flip between admitting and rejecting every second. For example start rejecting when queue wait passes 150 ms and start admitting freely again only when it falls under 80 ms.

Queue wait time is often the best single signal. If a request has already waited longer than its client will tolerate then there is no point starting it.

---

## 4. Where to Admit

Admission can happen at several layers.

| Layer | Example |
|---|---|
| Edge or CDN | Show a static busy page when the origin is overloaded |
| Load balancer | Stop sending to servers that report overload |
| API gateway | Reject low priority routes first |
| Service entry | Each server checks its own queue wait |
| Before a dependency | Skip a slow recommendation call |

Servers can also tell the load balancer they are overloaded through their health check. A health endpoint that reports busy lets the balancer send fewer new requests to that server while it catches up. This spreads load more evenly before any request has to be refused.

Each server deciding for itself works well because it knows its own state exactly. A central gate is useful when many servers share one fragile dependency such as a database.

---

## 5. Admitting by Priority

Not every request matters equally. When full a system should keep the important ones.

![Under 70 percent load everything is admitted and between 70 and 90 percent leaderboards and analytics are shed and above 90 percent only answer saves and submissions are admitted](../images/admission-control/tiers.png)

*Shed the least important work first as load rises*

| Criticality | Mock Test Example |
|---|---|
| Critical | Save answer and submit test |
| High | Login and open the paper |
| Sheddable | Leaderboard and past results |
| Background | Analytics events |

The server should decide criticality from the route and not trust a value sent by the client. When one service calls another it passes the criticality along in a header so the whole chain sheds consistently. Unknown routes default to sheddable so a new feature never crowds out answer saves by accident.

Google's SRE book describes a similar scheme where each request carries a criticality value and servers shed the lower values first. Netflix publishes how it sheds low priority traffic such as prefetch requests to keep video playback working. The **Fair Queuing and Priority Queues** topic explains how priorities are scheduled.

---

## 6. Clients That Cooperate

Admission control works best when clients back off.

- **Respect Retry-After:** wait as long as the server asks.
- **Exponential backoff with jitter:** spread retries out over time.
- **Retry budgets:** allow retries only up to a small share of normal traffic.
- **Client side throttling:** clients track how many requests the server recently accepted and drop some locally when rejections rise.

### 6.1 What the Student Sees

A rejection should feel like a short wait and not an error. The app keeps the student's place and shows a friendly message with a countdown. It retries in the background and opens the paper as soon as the server admits it. Answers already typed stay saved on the phone so nothing is lost while waiting.

The Google SRE book describes this client side throttling. When a backend rejects many requests the client starts rejecting new ones itself without sending them. This protects the backend from a flood of doomed retries.

---

## 7. Smarter Queues

A queue in front of a server can make overload better or worse.

- **Bounded queues:** never let the queue grow without limit.
- **Drop by wait time:** CoDel style queues drop requests that have waited longer than a target such as 100 ms.
- **Adaptive LIFO:** under overload serve the newest requests first because old ones have probably timed out already.
- **Deadlines:** pass the client's deadline along and skip work that cannot finish in time.

Facebook described using controlled delay and adaptive LIFO in its Fail at Scale paper. Both ideas focus effort on requests that can still succeed.

---

## 8. Testing Overload

Most load tests stop at expected peak. Admission control is only proven by pushing past it.

1. Load test at two or three times capacity.
2. Check that goodput stays flat instead of collapsing.
3. Check that rejections are fast and carry Retry-After.
4. Check that critical requests still succeed.
5. Check that the system recovers within seconds when load drops.

Run these tests as planned game days a week before big events. Teams practise reading the dashboards and switching shedding levels by hand in case the automatic rules misbehave.

Recovery matters as much as survival. A system that stays broken for ten minutes after load falls has a hidden backlog or retry storm problem.

---

## 9. A Worked Example

Here is the Sikar test platform after the change.

> 💡 **Dry Run**
> 
> - **Capacity:** about 12,000 calls each second across 30 servers.
> - **Before:** a load of 25,000 per second caused 20 second waits and successful answers fell close to zero.
> - **Signal:** each server tracks queue wait and rejects new work when wait passes 150 ms.
> - **Priorities:** answer saves and submissions are critical and always admitted. Leaderboards are shed first.
> - **Rejection:** 503 with Retry-After 20 seconds in about 2 ms.
> - **App:** shows a calm please wait screen and retries with jitter.
> - **Queue:** CoDel style dropping with a 100 ms target.
> - **Next big Sunday:** load reached 28,000 a second. Goodput held at about 12,000 a second. Students who got in saw answers save in under 300 ms.
> - **Waiting students:** most got in within one minute as early arrivals settled into the paper.

| Measure | No Admission Control | With Admission Control |
|---|---|---|
| Successful requests at peak | Close to zero | About 12,000 a second |
| Wait for admitted students | About 20 seconds | Under 300 ms |
| Rejection time | Timeout after 10 seconds | About 2 ms |
| Test outcome | Cancelled | Completed |

---

## 10. Real World Examples

Large systems all build some form of admission control.

| Example | Practice |
|---|---|
| Google | Request criticality and client side adaptive throttling |
| Facebook | Controlled delay and adaptive LIFO queues |
| Netflix | Prioritised load shedding that protects playback |
| AWS | Load shedding guidance in the Amazon Builders Library |
| Envoy proxy | An overload manager that sheds work as memory or load rises |

---

## 11. Common Mistakes

These mistakes turn overload into collapse.

- **Trying to serve everything:** goodput falls to zero.
- **Slow rejections:** refusing a request should not take seconds.
- **Unbounded queues:** old requests waste work.
- **No priorities:** leaderboards crowd out answer saves.
- **CPU as the only signal:** misses waits on databases.
- **Clients retrying instantly:** rejections turn into retry storms.
- **Never testing past capacity:** collapse is found on the busiest day.

---

## 12. Questions Interviewers Ask

Admission control comes up whenever overload is discussed.

- **What is admission control?** Deciding at the entrance whether to accept a request.
- **What is goodput?** Requests that finish in time to be useful.
- **Why does overload cause collapse?** Servers work on requests whose clients already gave up.
- **Which signal is best?** Often queue wait time because it reflects user experience.
- **How do you shed by priority?** Tag requests with criticality and drop the lowest first.
- **How should clients behave?** Respect Retry-After and back off with jitter and throttle locally.
- **What is adaptive LIFO?** Serving newest requests first under overload.
- **How do you test it?** Load test beyond capacity and check goodput and recovery.

> **Golden Rule**
> 
> Accept only the work you can finish in time and refuse the rest quickly. Keep critical requests at the front and let clients back off politely.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Keep goodput high under overload |
| Collapse | Busy servers doing useless work |
| Decide | At the door and early |
| Reject | Fast with 503 and Retry-After |
| Best signal | Queue wait time |
| Priority | Shed sheddable work first |
| Clients | Backoff and retry budgets |
| Client throttling | Drop locally when rejections rise |
| CoDel | Drop requests that waited too long |
| Adaptive LIFO | Newest first under overload |
| Testing | Push past capacity |
| Recovery | Back to normal within seconds |
