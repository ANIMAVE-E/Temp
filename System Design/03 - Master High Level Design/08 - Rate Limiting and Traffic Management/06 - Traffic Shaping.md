# Traffic Shaping

*Master High Level Design › Rate Limiting and Traffic Management*

Source: https://algorithmxlr8.io/hld/traffic-shaping

An online grocery app in Purnia sends SMS for login OTPs and order updates and weekend offers. Its SMS provider allows 200 messages a second and blocks the account for a minute if that limit is crossed.

Every Saturday at 10 AM the marketing team sent an offer to about 60,000 customers. The job pushed messages as fast as it could. Within seconds the provider limit was crossed and the account was blocked. During that minute nobody could log in because OTPs were not delivered. This happened again and again in short cycles for almost half an hour. Customers in the middle of checkout gave up.

A rate limiter on the provider side was rejecting the burst. What the app needed was to **shape** its own traffic before sending it. The team put a shaping queue in front of the SMS gateway. It releases at most 200 messages a second. OTPs get a guaranteed share and promotions only use what is left. The Saturday offer now takes about seven minutes to go out and logins never fail.

![A chart shows the old pattern where 1,000 SMS are sent in second 1 and second 6 with nothing in between while a flat line shows shaped traffic at a steady 200 per second](../images/traffic-shaping/smooth.png)

*Shaping turns sharp bursts into a smooth steady stream*

This topic explains **traffic shaping**. You will learn how shaping differs from policing and rate limiting. You will also learn the token bucket and leaky bucket shapers and how to share capacity between traffic classes. Finally you will see how shaping is used in networks and APIs and message pipelines and what it costs.

---

## 1. Shaping and Policing

Both shaping and policing enforce a rate. They differ in what happens to extra traffic.

| Aspect | Shaping | Policing |
|---|---|---|
| Extra traffic | Delayed in a queue | Dropped or rejected |
| Output | Smooth and even | Same bursts minus the extra |
| Cost | Added delay and memory | Lost requests |
| Who usually does it | The sender | The receiver |
| Example | Our SMS queue at 200 a second | The provider blocking at 200 a second |

A rate limiter on an API is a form of policing. It rejects what is over the limit. A shaper is polite. It holds traffic and sends it later so the receiver never sees a breach. The **Rate Limiting** and **Throttling vs Rate Limiting** topics cover the policing side.

> 💡 **Think of Traffic Signals on a Highway Ramp**
> 
> On some busy city highways a small signal on the entry ramp lets one car in every few seconds. Without it a crowd of cars would rush in together and cause a jam on the main road.
> 
> Cars wait a little on the ramp but the highway keeps flowing. A traffic police officer who simply stopped cars from entering at all would be policing. The ramp signal is shaping.
> 
> **Traffic shaping holds traffic briefly so it joins the next system at a pace that system can handle.**

---

## 2. How a Shaper Works

A shaper is a queue plus a timer.

![The order service sends bursts of OTP and alert messages into a shaping queue that holds the burst and releases 200 per second to the SMS gateway while a full queue rejects or drops low priority messages](../images/traffic-shaping/shaper.png)

*A shaping queue absorbs bursts and releases them at a steady rate*

1. Producers put messages into the shaping queue as fast as they like.
2. A sender takes messages out at a fixed rate such as 200 a second.
3. If the queue grows past its limit new low priority messages are dropped or rejected.
4. The receiver sees a steady stream that never crosses its limit.

### 2.1 Sizing the Queue

Size the queue from the biggest burst you expect and how long a message may wait. A campaign of 60,000 messages at 140 a second needs about seven minutes to drain. If promotions may wait up to two hours the queue can safely hold a few lakh messages. An OTP may wait only seconds so it should never sit behind a large backlog. That is why urgent classes need their own share and often their own queue.

The queue size decides how big a burst can be absorbed. The release rate decides how fast it drains. A queue of 60,000 at 200 a second drains in five minutes.

---

## 3. Leaky Bucket and Token Bucket Shapers

The same two buckets used for rate limiting can shape traffic.

| Shaper | Behaviour | Good For |
|---|---|---|
| Leaky bucket | Releases at a constant rate with no bursts at all | Receivers that need perfectly even traffic |
| Token bucket | Allows short bursts up to the bucket size then a steady rate | Receivers that tolerate small bursts |

For the SMS provider a leaky bucket at 200 a second is safest because the provider counts every second strictly. A video upload service with some spare buffer could use a token bucket to let small bursts through quickly.

### 3.1 Pacing Inside a Second

Releasing 200 messages at the start of each second and then waiting is still a burst at a smaller scale. A good shaper spaces them out evenly with one message every 5 milliseconds. Some providers measure over very short windows so even pacing avoids surprises. It also keeps network connections and partner servers evenly loaded.

### 3.2 Burst Allowance

Many providers publish two numbers. A sustained rate such as 200 a second and a burst such as 400 in any single second. A token bucket shaper with a refill of 200 and a size of 400 matches this exactly. Read the provider's terms carefully because some count per second and others per minute.

---

## 4. Sharing Capacity Between Classes

Different kinds of traffic deserve different treatment.

![OTP messages get a guaranteed 60 per second and order updates get a guaranteed 100 per second while promotions get leftover capacity only and the shaper sends a total of 200 per second to the SMS gateway](../images/traffic-shaping/classes.png)

*Each class gets a guaranteed share and spare capacity goes to the rest*

| Class | Guaranteed Rate | Can Borrow Spare |
|---|---|---|
| OTP | 60 a second | Yes |
| Order updates | 100 a second | Yes |
| Promotions | None | Yes from what is left |

When OTP traffic is low the promotions use the spare capacity. When OTPs spike they reclaim their share immediately. Network engineers call this **hierarchical token bucket** shaping. Linux supports it in the tc tool with the HTB queue discipline. The **Fair Queuing and Priority Queues** topic explains the scheduling ideas behind it.

---

## 5. Where Shaping Is Used

Shaping appears at many layers.

| Layer | Example |
|---|---|
| Networks | Internet providers shape customer traffic to plan speeds |
| Linux hosts | tc with HTB or token bucket filters on network interfaces |
| Outbound API calls | Pace calls to a partner that allows 50 a second |
| Message consumers | Read from Kafka at a fixed rate to protect a database |
| Email and SMS sending | Warm up new sending domains slowly |
| Video streaming | Pace segment downloads to avoid filling buffers too early |

Outbound shaping is the most common use in application design. You cannot control a partner's limits but you can make sure you never break them. The **API Quotas and Usage-Based Limits** topic shows the same limits from the provider side.

---

## 6. Shaping in a Distributed System

With many servers sending to the same partner each server cannot shape on its own.

- **Split the rate:** with 4 servers give each 50 a second. Simple but wastes capacity when one server is idle.
- **Central sender:** all servers write to one queue and one sender pool shapes the total.
- **Shared token bucket in Redis:** every sender takes tokens from one shared bucket.
- **Leases:** each server borrows a block of tokens every second from a coordinator.

Whichever design you choose keep a small safety margin. Shape to 190 a second when the limit is 200. Clock differences between servers and retries from failed sends can push the real rate slightly above the target.

A central queue with a single sender pool is usually the easiest to reason about. The **Distributed Counters** topic covers shared bucket designs.

---

## 7. Costs of Shaping

Shaping is not free.

| Cost | Detail | Mitigation |
|---|---|---|
| Delay | Messages wait in the queue | Give urgent classes guaranteed shares |
| Memory | Large bursts need large queues | Store the queue in a durable broker |
| Stale messages | An OTP that waits five minutes is useless | Expire messages after a time to live |
| Complexity | Another component to run | Use broker features where possible |

Measure the queue wait for each class and alert when it grows. A promotion queue that waits an hour is fine. An OTP queue that waits ten seconds is an incident.

The stale message problem is easy to miss. Every queued message should carry an expiry. An OTP older than two minutes should be dropped rather than sent because the user has already requested a new one.

---

## 8. Shaping Combined with Other Controls

Shaping works best alongside other tools.

- **Rate limiting at the entrance:** stops abusers from filling the shaping queue.
- **Backpressure:** when the queue is nearly full tell producers to slow down. The **Backpressure Handling** topic explains how.
- **Circuit breakers:** pause sending when the partner is failing.
- **Retries with backoff:** resend failed messages without bursting.

### 8.1 Adapting to the Partner

Some partners return a header that says how many requests remain in the current window. A smart shaper reads that value and slows down before the limit is hit. When the partner returns 429 the shaper pauses for the time in Retry-After and then resumes at a slightly lower rate. This keeps sending smooth even when the partner changes its limits without notice.

---

## 9. A Worked Example

Here is the Purnia grocery app after the change.

> 💡 **Dry Run**
> 
> - **Provider limit:** 200 SMS a second with a one minute block if crossed.
> - **Before:** the 60,000 message campaign triggered repeated blocks for about 30 minutes and OTP logins failed.
> - **Shaper:** one sender pool reading from a durable queue at 200 a second using a leaky bucket.
> - **Classes:** OTP guaranteed 60 a second and order updates 100 a second and promotions take the rest.
> - **Campaign time:** on a busy Saturday promotions got about 140 a second so 60,000 messages took about 7 minutes.
> - **Expiry:** OTPs expire after 2 minutes and promotions after 2 hours.
> - **Queue limit:** 2 lakh messages after which new promotions are rejected and marketing is alerted.
> - **Result:** zero provider blocks in the next three months and OTP delivery stayed under 3 seconds even during campaigns.

| Measure | Unshaped Sending | Shaped Sending |
|---|---|---|
| Provider blocks on campaign day | About 20 | None |
| OTP delivery during campaigns | Often failed | Under 3 seconds |
| Campaign send time | About 30 minutes with failures | About 7 minutes |
| Stale OTPs sent | Many | None |

---

## 10. Real World Examples

Shaping is everywhere once you look.

| Example | Use |
|---|---|
| Broadband providers | Shape each connection to the plan speed |
| Linux tc with HTB | Shape and share bandwidth between classes |
| AWS SES and SMS gateways | Publish sending rates that senders must shape to |
| Bulk email services | Warm up new IP addresses by sending slowly at first |
| Kafka consumers | Pause and resume to read at a controlled pace |

---

## 11. Common Mistakes

These mistakes make shaping fail or hurt.

- **Relying on the partner to reject:** blocks hurt urgent traffic too.
- **One queue for all classes:** promotions delay OTPs.
- **No expiry:** stale messages go out late and confuse users.
- **Each server shaping alone:** the total still breaks the limit.
- **Unbounded queues:** memory fills during huge campaigns.
- **Ignoring burst rules:** some providers count per second and some per minute.
- **No alert on queue growth:** a stuck sender goes unnoticed for hours.

---

## 12. Questions Interviewers Ask

Traffic shaping comes up with notification systems and partner integrations.

- **What is traffic shaping?** Delaying traffic in a queue so it leaves at a steady allowed rate.
- **How is shaping different from policing?** Shaping delays extra traffic while policing drops it.
- **Leaky bucket or token bucket?** Leaky for perfectly even output and token for allowed bursts.
- **How do you share capacity between classes?** Guaranteed shares with borrowing as in hierarchical token bucket.
- **How do you shape across many servers?** A central sender or a shared bucket.
- **What is the main cost?** Added delay and the risk of stale messages.
- **How do you handle stale messages?** Give each message an expiry.
- **Where is shaping used?** Networks and outbound API calls and SMS and email sending.

> **Golden Rule**
> 
> Shape your own traffic before a partner has to police it. Give urgent classes a guaranteed share and expire messages that wait past their useful life.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Shaping | Delay extra traffic |
| Policing | Drop extra traffic |
| Shaper | Queue plus a steady sender |
| Leaky bucket | Perfectly even output |
| Token bucket | Bursts up to bucket size |
| Classes | Guaranteed shares with borrowing |
| HTB | Hierarchical token bucket in Linux |
| Distributed | Central sender or shared bucket |
| Cost | Delay and memory |
| Expiry | Drop stale messages |
| Queue limit | Reject low priority when full |
| Use | Outbound calls and notifications |
