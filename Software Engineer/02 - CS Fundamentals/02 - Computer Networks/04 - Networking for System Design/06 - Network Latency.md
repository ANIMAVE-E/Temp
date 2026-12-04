# Network Latency

*Computer Networks › Networking for System Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/network-latency

*The what-is-a-computer-network topic, back at the very start of this course, briefly introduced latency as one of three measurements of network quality. This topic goes deep into latency specifically, exactly what actually causes it, and why it genuinely matters so much for real system design decisions.*

Every technique covered elsewhere in this final module, CDNs, load balancers, reverse proxies, exists at least partly to manage latency in some way, making this topic a genuinely useful, unifying lens for everything else in this course.

![network-latency](../images/network-latency/1785437998780-905555631.png)

---

## 1. What Latency Actually Is

Latency is the time a piece of data actually takes to travel from where it was sent to where it is finally received. It is a measurement of delay, not of how much data can move, that separate measurement is bandwidth, covered clearly in its own dedicated comparison later in this topic.

---

## 2. Where Latency Actually Comes From

Several genuinely real sources contribute to overall latency. Physical distance matters, since the speed of light itself is a real, hard physical limit nothing can travel faster than. Every network hop, each router a packet passes through, tying back to the routing-fundamentals topic, adds a small amount of delay. Processing time at the actual destination server contributes too. And genuine network congestion, data queuing up behind other traffic, adds further delay on top of all of this.

![Where Latency Actually Comes From](../images/network-latency/1785437998780-633792273.png)

| Source | Why it adds latency |
|---|---|
| Physical distance | The speed of light is a real, hard physical limit |
| Network hops | Each router along the path adds a small amount of delay |
| Server processing time | The destination needs real time to actually handle the request |
| Congestion | Data queuing up behind other traffic on a busy link |

---

## 3. Physical Distance Genuinely Matters

A nearby server naturally has low latency, data simply does not have far to travel. A server on the literal other side of the world naturally has higher latency, no matter how fast or well engineered that server itself actually is, the sheer physical distance data has to cover genuinely imposes a real, unavoidable cost.

![Physical Distance Genuinely Matters](../images/network-latency/1785437998780-711907143.png)

---

## 4. Round Trip Time, RTT

Latency is very often measured as a full round trip, RTT, the time from sending a request, to it arriving at the destination, to a reply being sent back, to that reply finally arriving back at the original sender. This full round trip figure comes up constantly across this entire course, from the TCP handshake cost calculations in the TCP Deep Dive module to the DNS lookup timing in the DNS module.

![Round Trip Time, RTT](../images/network-latency/1785437998781-981524936.png)

---

## 5. Latency Is Not the Same Thing as Bandwidth

This distinction genuinely matters and is easy to blur. Latency measures how long one piece of data takes to arrive, a delay. Bandwidth measures how much data can flow per second, a capacity. A connection can genuinely have high bandwidth but still high latency, or the reverse, they are truly independent measurements of network quality.

![Latency Is Not the Same Thing as Bandwidth](../images/network-latency/1785437998781-595442990.png)

> **The classic illustration of this distinction**
> 
> A truck physically driving a truckload of hard drives across the country has enormous bandwidth, an enormous amount of data eventually arrives, but genuinely terrible latency, since it takes a real, long time for any of it to actually arrive at all.

---

## 6. How the CDN Topic Directly Addresses This

Recall the cdn topic earlier in this module, spreading content across geographically distributed edge servers. This is precisely, directly, a latency reduction technique, shortening the actual physical distance data has to travel, and therefore reducing the real, unavoidable physical distance component of overall latency.

![How the CDN Topic Directly Addresses This](../images/network-latency/1785437998781-243090673.png)

> **Not every latency source is fixable this way**
> 
> A CDN specifically addresses the physical distance component. Server processing time and congestion are genuinely separate problems, requiring their own separate fixes, covered directly in the next topic on network bottlenecks.

---

## 7. Why Latency Genuinely Matters to Real Users

Low latency makes an application genuinely feel instant and responsive to actually use. High latency makes an application feel genuinely sluggish, even if the underlying bandwidth is perfectly fine, since the actual delay before anything visibly happens is what a real human being genuinely notices and feels.

![Why Latency Genuinely Matters to Real Users](../images/network-latency/1785437999091-156770176.png)

Competitive online gaming is a genuinely clear real world example where latency is often more critical than raw bandwidth, a delayed reaction can genuinely cost a match. Video calls are another, high latency causes real, noticeable, awkward conversational delay, people talking over each other because their words genuinely have not arrived yet.

![Why Latency Genuinely Matters to Real Users](../images/network-latency/1785437999092-93429805.png)

| Use case | What matters most |
|---|---|
| Downloading a large file | Bandwidth, more capacity means faster overall transfer |
| Competitive online gaming | Latency, delay directly affects real time reaction |

---

## 8. Common Mistakes and Key Takeaways

- Confusing latency with bandwidth, when they are genuinely separate, independent measurements, delay versus capacity.
- Assuming a faster internet connection, meaning higher bandwidth, automatically fixes a latency problem, when physical distance and network hops contribute to latency regardless of raw bandwidth.
- Latency is the real time delay data actually experiences traveling across a network.
- Physical distance, network hops, server processing, and congestion all genuinely contribute to overall latency.
- A CDN directly reduces latency by shortening the actual physical distance data has to travel.

