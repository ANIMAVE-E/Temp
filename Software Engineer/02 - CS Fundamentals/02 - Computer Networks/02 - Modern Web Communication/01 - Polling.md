# Polling

*Computer Networks › Modern Web Communication*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/polling

*This new module turns to a genuinely important, practical question: HTTP, exactly as covered throughout the entire previous module, is built around the client always asking first, with the server only ever responding. But what happens when a client genuinely needs to know about something the moment it happens on the server, a new chat message, a live score update, without the server ever being able to reach out on its own?*

Polling is the simplest possible answer to this problem, and understanding its real strengths and honest weaknesses sets up every other topic in this module, each one a genuine improvement addressing a specific limitation polling has.

![polling](../images/polling/1785437777782-701252411.png)

---

## 1. The Core Constraint: The Server Can Never Just Push

Recall from the http-basics topic that HTTP strictly follows a request and response model, the client always initiates, the server only ever responds. This means a server genuinely cannot spontaneously send a client new information the moment it becomes available, no matter how badly the application might want that.

![The Core Constraint: The Server Can Never Just Push](../images/polling/1785437777782-516943388.png)

---

## 2. Polling: The Simplest Possible Workaround

Polling works around this constraint in the most direct way imaginable: the client simply asks repeatedly, on a fixed timer, is there anything new yet, using perfectly ordinary HTTP requests. If nothing has changed, the server responds saying so, and the client just tries again a little later.

![Polling: The Simplest Possible Workaround](../images/polling/1785437778005-393696704.png)

---

## 3. The Real, Honest Cost: Wasted Requests

The overwhelming majority of polling requests, in most real applications, find absolutely nothing new to report at all. Every single one of those empty checks is still a real HTTP request, a real TCP round trip, real server processing, genuinely wasted effort for zero actual benefit.

![The Real, Honest Cost: Wasted Requests](../images/polling/1785437778006-785697360.png)

> **This is not a hypothetical inefficiency**
> 
> At real scale, with many clients all polling simultaneously, this wasted load adds up to a genuinely significant, measurable cost on server infrastructure, not just a minor theoretical concern.

---

## 4. The Interval Tradeoff

Choosing how often to poll is a genuine, honest tradeoff with no universally correct answer. A short polling interval delivers fresher, more up to date data, at the cost of far more wasted requests. A long polling interval wastes fewer requests, but data can be noticeably stale for a real stretch of time between checks.

![The Interval Tradeoff](../images/polling/1785437778006-897736941.png)

| Interval | Data freshness | Wasted requests |
|---|---|---|
| Short, like every second | Very fresh | Very high |
| Long, like every minute | Can be noticeably stale | Much lower |

---

## 5. A Real World Analogy

Walking to check your physical mailbox every single hour, whether or not anything has actually arrived, captures polling exactly. It is simple, and it works, but most trips find the mailbox completely empty, real effort spent for no actual result, purely because you had no way of knowing in advance whether it was actually worth checking.

![A Real World Analogy](../images/polling/1785437778007-175388455.png)

---

## 6. When Polling Is Actually a Perfectly Fine Choice

For data that genuinely changes rarely, or where some real delay before seeing an update is genuinely acceptable, polling is a perfectly reasonable, simple, easy to implement choice, its simplicity is a real, honest advantage in exactly these cases. For data that changes constantly, needing genuinely near instant updates, polling starts to feel wasteful and laggy at the same time.

![When Polling Is Actually a Perfectly Fine Choice](../images/polling/1785437778007-836871400.png)

| Scenario | Is polling a reasonable choice |
|---|---|
| Checking for a rarely updated setting | Yes, simple and perfectly adequate |
| A live chat needing instant delivery | No, better options exist, covered next in this module |

---

## 7. Where This Module Goes Next

The rest of this module covers three genuinely different improvements on plain polling, each one addressing its real limitations in a different way: long polling, server sent events, and websockets. Each of them is worth understanding specifically in contrast to the wasted request and staleness tradeoffs covered in this topic.

![Where This Module Goes Next](../images/polling/1785437778008-571052839.png)

> **Keep this topic in mind as a baseline**
> 
> Every technique covered in the rest of this module is genuinely best understood as a direct answer to a specific weakness of plain polling covered here, wasted requests, or staleness, or both.

---

## 8. Common Mistakes and Key Takeaways

- Assuming polling is simply an outdated, bad technique that should never be used, when it remains a genuinely reasonable, simple choice for data that changes infrequently.
- Picking an arbitrarily short polling interval without weighing the real, honest tradeoff between freshness and wasted server load.
- Polling works around HTTP request response constraint by having the client repeatedly ask on a fixed timer.
- Most polling requests find nothing new, representing real, measurable wasted effort at scale.
- The polling interval is a genuine tradeoff between data freshness and wasted requests, with no universally correct answer.

