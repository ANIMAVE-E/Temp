# DDoS Protection and WAF

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/ddos-protection-and-waf

A cricket ticket booking site in Rajkot sells seats for matches at the Saurashtra stadium. Sales for an India match opened at 10 AM. Within two minutes the site went down. The team first thought the fans had simply overwhelmed it. Then they looked at the numbers. Normal peak traffic was about 6,000 requests a second. That morning the servers saw about 4 lakh requests a second.

Most of it came from a botnet of hacked routers and cameras across many countries. Each device sent search requests that looked normal. Some came from a ticket reseller trying to grab seats in bulk. Some came from someone who wanted the sale to fail. The load balancer passed everything through. The database fell over and real fans saw error pages for 45 minutes. Seats sold out on resale sites at five times the price.

For the next match the team put the site behind an edge network with DDoS protection. A web application firewall blocked known bad patterns and bots. Rate limits capped each IP and each account. A waiting room let fans in at a pace the servers could handle. Another attack came and the edge absorbed it. The origin servers saw about 7,000 requests a second and real fans booked normally.

![Real fans and a botnet reach an edge network that absorbs floods then a WAF with bot rules that blocks bad requests then rate limits per IP and user so the origin servers see clean traffic](../images/ddos-protection-and-waf/overview.png)

*Layers of defence filter traffic before it reaches your servers*

This topic explains **DDoS protection** and the **web application firewall** or WAF. You will learn the main kinds of attack and why they are hard to stop alone. You will also learn how edge networks and WAFs and bot checks and rate limits work together. Finally you will see how to prepare before an attack and what to do during one.

---

## 1. What Is a DDoS Attack?

A denial of service attack tries to make a service unusable by overwhelming it. A **distributed** denial of service attack or DDoS uses thousands or millions of devices at once. Traffic comes from everywhere so blocking one address does nothing.

Attackers rarely own those devices. They rent **botnets** of hacked home routers and cameras and servers. The Mirai botnet in 2016 used such devices to send over 1 Tbps at the DNS company Dyn and took down parts of the internet for hours. Renting an attack today can cost less than a few thousand rupees.

> 💡 **Think of a Temple Queue on a Festival Day**
> 
> On a festival day a temple expects thousands of devotees. Suppose a group sends hundreds of people who join the queue only to stand still and block the path. Real devotees cannot reach the shrine.
> 
> The temple handles this in layers. Barricades on the road keep crowds outside the gate. Volunteers at the gate check passes. Inside only a set number enter at a time. Each layer removes some of the crowd before it reaches the shrine.
> 
> **DDoS protection works the same way. Each layer filters traffic so that only real users reach your servers.**

---

## 2. Kinds of Attack

Attacks target different layers of the network stack. Each needs a different defence.

![Network floods at layers 3 and 4 such as UDP and SYN floods fill the pipe and are fixed by an anycast edge and scrubbing while application floods at layer 7 send many valid looking HTTP requests and are fixed by WAF and bot checks and rate limits](../images/ddos-protection-and-waf/layers.png)

*Network floods and application floods need different defences*

| Type | Layer | How It Works | Measured In |
|---|---|---|---|
| Volumetric | 3 and 4 | Floods the network link with UDP or amplified traffic | Gbps or Tbps |
| Protocol | 3 and 4 | Uses up connection tables with SYN floods or broken packets | Packets per second |
| Application | 7 | Sends many real looking HTTP requests to costly pages | Requests per second |

### 2.1 Amplification

Some attacks use public servers as amplifiers. The attacker sends a small request with a fake source address to an open DNS or Memcached server. The server sends a much larger reply to the victim. Memcached amplification can multiply traffic by tens of thousands of times. In 2018 GitHub faced a 1.35 Tbps Memcached attack.

### 2.2 Why Application Attacks Are Harder

Network floods look unusual so filters can spot them. Application floods use real HTTP requests that look just like users. A search request or a login attempt costs your server CPU and database time. A few thousand such requests per second can bring down a site that handles millions of static page views. That is why layer 7 needs smarter defences.

---

## 3. Why You Cannot Defend Alone

A single data centre has a limited link. If the attack is 400 Gbps and your link is 10 Gbps the pipe is full before your servers see anything. Firewalls on your own servers cannot help because the traffic never reaches them in usable form.

The answer is to stop traffic close to its sources using a network much larger than any attack. Providers such as Cloudflare and AWS Shield and Akamai run edges in hundreds of cities with total capacity of hundreds of terabits. An attack is spread across all of them so no single place is overwhelmed.

### 3.1 How Edge Networks Absorb Attacks

- **Anycast:** the same IP address is announced from many cities so traffic goes to the nearest one.
- **Spread:** a botnet spread across the world hits many edge sites at once.
- **Scrubbing:** each site drops attack packets and passes clean traffic on.
- **Hidden origin:** attackers never learn your real server address.

Hiding the origin matters. If attackers find your real IP from old DNS records or email headers they can bypass the edge. Allow traffic to the origin only from the provider's addresses. The **Content Delivery Network** topic explains how edges work.

---

## 4. The Web Application Firewall

A WAF inspects HTTP requests and blocks those that match attack patterns. It sits at the edge or in front of your servers.

| Rule Type | What It Catches | Example |
|---|---|---|
| Managed rule sets | Common attacks such as SQL injection and XSS | OWASP Core Rule Set |
| Rate rules | Too many requests from one source | More than 100 searches a minute from one IP |
| Geo rules | Traffic from places you do not serve | Challenge requests from unexpected countries |
| IP reputation | Known bad addresses | Lists of botnet and proxy IPs |
| Custom rules | Patterns specific to your app | Block requests to an old admin path |
| Virtual patching | A newly found hole before code is fixed | Block the Log4Shell pattern within hours |

### 4.1 Running a WAF Well

- **Start in count mode:** log matches for a week before blocking anything.
- **Tune false positives:** a rule that blocks a real checkout costs money.
- **Use managed rules:** providers update them as new attacks appear.
- **Review logs:** blocked requests show the methods attackers use.
- **Never rely on it alone:** fix the code too. The **Common Web Attacks** topic explains why.

---

## 5. Bot Management

Not every bot attacks. Search engines and uptime checks are welcome. Scalpers and scrapers and credential stuffers are not. Bot management tries to tell them apart.

| Signal | What It Shows |
|---|---|
| Verified bot lists | Googlebot and similar are allowed |
| Browser checks | Whether the client runs JavaScript like a real browser |
| Fingerprints | TLS and HTTP details that reveal automation tools |
| Behaviour | Speed and mouse movement and request patterns |
| Reputation | Whether the IP or device has attacked before |

Suspicious clients get a **challenge** such as a quick invisible check or a CAPTCHA. Real users pass in a moment. Simple bots fail. For ticket sales the Rajkot team also limited each account to 4 tickets and required a verified phone number.

### 5.1 Waiting Rooms

A **virtual waiting room** holds visitors in a queue page and lets them in at a pace the servers can handle. It protects against both real crowds and attacks. Fans see their place in line instead of an error. Cloudflare and Queue-it offer this as a service. The **Graceful Degradation** topic explains why controlled slowness beats a crash.

---

## 6. Rate Limiting at Every Layer

Rate limits stop any single source from using too much. They work best in layers.

- **At the edge:** per IP limits on costly paths such as search and login.
- **At the gateway:** per API key and per user limits.
- **In the service:** per account limits on expensive actions such as booking.
- **At the database:** connection pool limits and query timeouts.

IP limits alone are weak against a large botnet because each device sends only a little. Combine them with account limits and bot checks. The **Rate Limiting** topics explain the algorithms.

---

## 7. Making the App Harder to Overload

Some design choices make application attacks far less effective.

| Choice | Effect |
|---|---|
| Cache popular pages at the edge | Most requests never reach the origin |
| Make costly pages cheaper | Precompute search results for popular matches |
| Autoscaling | Absorbs growth but can be expensive during an attack |
| Separate pools for critical paths | Login and payment keep working while search suffers |
| Short timeouts | Slow requests do not hold threads for long |
| Queue heavy work | Bookings wait in a queue instead of overwhelming the database |

Be careful with autoscaling alone. An attacker can force you to scale to hundreds of servers and send a huge bill. Set upper limits and rely on filtering first. The **Autoscaling** topic covers safe limits.

---

## 8. Before and During an Attack

Most of the work happens before the attack. A team that prepares spends minutes on an attack while an unprepared team spends hours.

### 8.1 Prepare

1. Put public endpoints behind an edge network with DDoS protection.
2. Lock origin servers so they accept traffic only from the edge.
3. Turn on managed WAF rules and tune them in count mode.
4. Set rate limits on login and search and booking.
5. Write a runbook with contacts at your provider.
6. Run a test with your provider's permission before a big event.

### 8.2 During an Attack

1. Confirm it is an attack by checking traffic sources and patterns.
2. Enable stricter modes such as challenging all visitors on key paths.
3. Turn on the waiting room for high demand pages.
4. Add temporary rules for the attack pattern such as a user agent or path.
5. Keep users informed on a status page.
6. After the attack review logs and keep useful rules.

Some attacks come with a ransom note asking for payment to stop. Security experts advise not paying because it marks you as a target. The **Dashboards and Runbooks** topic explains how to prepare response guides.

---

## 9. A Worked Example

Here is the Rajkot site in numbers.

![A horizontal bar chart where normal peak traffic is 6 thousand requests per second and the attack reaches 400 thousand at the edge then 20 thousand remain after WAF and bot rules and 7 thousand reach the origin after rate limits](../images/ddos-protection-and-waf/attack.png)

*Each layer removes most of the attack before it reaches the origin*

> 💡 **Dry Run**
> 
> - **Capacity:** the origin handles about 10,000 calls a second at most.
> - **Attack:** about 4 lakh requests a second from about 1.2 lakh devices.
> - **Per device:** about 3 requests a second each so a broad limit of 1,000 requests a minute per IP would catch few of them.
> - **Bot rules:** browser checks and fingerprints block about 95 percent. About 20,000 per second remain.
> - **Rate limits:** 10 searches a minute per IP and 4 bookings per account. About 7,000 per second reach the origin.
> - **Waiting room:** admits 3,000 fans a minute to the booking page.
> - **Cache:** match and stadium pages served from the edge at a 98 percent hit rate.
> - **Cost:** about ₹40,000 a month for a business plan with WAF and bot management.
> - **Result:** all 28,000 seats sold to real accounts in about 40 minutes.

| Measure | No Protection | Layered Protection |
|---|---|---|
| Traffic at the origin | About 4 lakh per second | About 7,000 per second |
| Downtime | 45 minutes | None |
| Seats grabbed by bots | Many | Few |
| Origin IP exposed | Yes | Hidden behind the edge |
| Monthly cost | None | About ₹40,000 |

---

## 10. Real World Examples

Large attacks keep growing.

| Event | Detail |
|---|---|
| Dyn in 2016 | Mirai botnet of IoT devices took down major sites through DNS |
| GitHub in 2018 | 1.35 Tbps Memcached amplification attack absorbed by Akamai |
| AWS in 2020 | Reported mitigating a 2.3 Tbps attack |
| HTTP/2 Rapid Reset in 2023 | Google and Cloudflare and AWS saw record layer 7 attacks |
| Ticket sales worldwide | Waiting rooms and bot checks are now standard |

---

## 11. Common Mistakes

These mistakes leave sites exposed.

- **Relying on your own firewall:** the link fills before it can help.
- **Exposed origin IP:** attackers bypass the edge entirely.
- **WAF in block mode on day one:** real users get blocked.
- **Only IP rate limits:** large botnets slip under them.
- **Unlimited autoscaling:** an attack becomes a huge bill.
- **No caching:** every request hits the database.
- **No runbook:** the team improvises during a crisis.
- **Treating the WAF as the fix:** code holes remain.

---

## 12. Questions Interviewers Ask

These questions come up when designing public facing systems.

- **What is a DDoS attack?** Many devices flood a service to make it unusable.
- **What are the main types?** Volumetric and protocol floods at layers 3 and 4 and application floods at layer 7.
- **Why can you not stop it on your own servers?** The network link fills before traffic reaches them.
- **How does anycast help?** It spreads attack traffic across many edge sites.
- **What does a WAF do?** Inspects HTTP requests and blocks attack patterns.
- **How do you handle bots?** Browser checks and fingerprints and challenges and account limits.
- **What is a waiting room?** A queue that admits users at a safe pace.
- **Why hide the origin IP?** So attackers cannot bypass the edge.

> **Golden Rule**
> 
> Stop attacks at the edge where capacity is huge and let only clean traffic reach your servers. Layer the defences because no single filter catches everything.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| DDoS | Flood from many devices |
| Volumetric | Fills the network link |
| Protocol | Exhausts connection tables |
| Application | Real looking HTTP requests |
| Amplification | Small request becomes a large reply |
| Edge network | Anycast and scrubbing |
| Origin | Hidden and locked to the edge |
| WAF | Blocks attack patterns at HTTP level |
| Bots | Checks and challenges and account limits |
| Waiting room | Admit users at a safe pace |
| Rate limits | Edge and gateway and service |
| Prepare | Runbook and tested rules |
