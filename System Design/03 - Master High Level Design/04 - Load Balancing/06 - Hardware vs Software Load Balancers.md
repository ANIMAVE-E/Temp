# Hardware vs Software Load Balancers

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/hardware-vs-software-load-balancers

The electricity board in Bhopal lets people pay their bills online. Its portal sits behind two large load balancer appliances that were bought seven years ago. They have never failed and the network team trusts them completely.

This year the board plans to move the portal to the cloud. The vendor support contract for the old boxes is ending and the last due date rush pushed them close to their limit. The team now has to choose between buying newer appliances and running load balancers as software.

Both choices spread traffic across servers. They differ in cost and in how they grow and in who keeps them running.

![Hardware means a dedicated appliance with fixed capacity while software runs on ordinary servers and grows by adding instances](../images/hardware-vs-software-load-balancers/overview.png)

*Two ways to build a load balancer*

This topic compares **hardware load balancers** and **software load balancers**. It shows where each one still fits and how to size a software tier.

---

## 1. A Quick Recap

A load balancer sits in front of a group of servers and spreads incoming requests across them. It also stops sending traffic to servers that are unhealthy. The **What are Load Balancers?** topic covers the basics.

The job is the same in both kinds. The difference is what the load balancer is made of and how you buy and run it.

> 💡 **Think of a Ticket Counter**
> 
> A big railway station can build a permanent ticket hall with fixed counters and heavy machines. It handles huge crowds but adding a counter means construction work.
> 
> A fair ground instead sets up tables and laptops for ticket sales. On a busy day it adds more tables in an hour and packs them away when the crowd leaves.
> 
> **Hardware is the permanent hall. Software is the tables and laptops that you can add or remove at will.**

---

## 2. What Happens Inside a Load Balancer

Before comparing the two kinds it helps to know what any load balancer does with each connection. Both kinds do the same work. They differ in what does the work.

1. **Accept the connection:** the client connects to the load balancer's address and not to a server.
2. **Terminate TLS if needed:** the load balancer decrypts HTTPS so it can read the request.
3. **Pick a server:** it applies an algorithm such as round robin or least connections over the healthy servers.
4. **Forward the request:** it sends the request to the chosen server often over a pooled connection.
5. **Relay the response:** it passes the answer back to the client and records metrics and logs.
6. **Keep checking health:** in the background it probes servers and removes the ones that fail.

### 2.1 Layer 4 and Layer 7

Load balancers work at one of two levels. A **layer 4** balancer looks only at IP addresses and ports. It forwards whole TCP connections without reading what is inside them. It is very fast and works for any protocol.

A **layer 7** balancer reads the HTTP request. It can route by URL path or header or cookie and it can retry a failed request on another server. That extra intelligence costs more CPU per request.

![A layer 4 balancer sends traffic to any healthy server using only IP and port while a layer 7 balancer routes /api and /images to different server groups](../images/hardware-vs-software-load-balancers/layers.png)

*Layer 4 forwards connections and layer 7 routes requests*

Both hardware and software products exist at both layers. Cloud providers also split them. AWS offers a Network Load Balancer at layer 4 and an Application Load Balancer at layer 7.

### 2.2 TLS Termination

Decrypting HTTPS is the most expensive thing a load balancer does. When the load balancer terminates TLS the app servers receive plain HTTP and do not spend CPU on encryption. Certificates are managed in one place.

Some industries require encryption all the way to the server. Then the load balancer decrypts to read the request and encrypts again before forwarding it. This is called re-encryption and it doubles the TLS work at the load balancer.

---

## 3. Hardware Load Balancers

A hardware load balancer is a physical appliance built only for this job. Vendors such as F5 and Citrix sell them. Inside they often have special chips that speed up encryption and packet handling.

### 3.1 Strengths

- **High raw performance:** dedicated chips handle huge numbers of connections and TLS handshakes per second.
- **Predictable behaviour:** the box does one job so its performance does not change with other workloads.
- **Rich built in features:** many models include a web application firewall and advanced traffic rules.
- **Vendor support:** a support contract gives one number to call when something breaks.

### 3.2 Weaknesses

- **High cost:** a large upfront price plus yearly support and licence fees.
- **Fixed capacity:** growing means buying and installing another appliance which takes weeks.
- **Physical presence:** the box must sit in a data center so it does not fit a pure cloud setup.
- **Vendor lock in:** configuration and skills are tied to one vendor.

Most hardware vendors now also sell virtual editions of their products that run as software. The line between the two worlds has become blurry.

---

## 4. Software Load Balancers

A software load balancer is a program running on ordinary servers or virtual machines or containers. Popular open source choices are NGINX and HAProxy and Envoy. Cloud providers run managed software load balancers for you.

| Software | Known For | Common Use |
|---|---|---|
| NGINX | Web server and reverse proxy in one | Websites and APIs |
| HAProxy | Very fast and stable TCP and HTTP balancing | High traffic web tiers |
| Envoy | Built for service meshes and modern protocols | Microservices and gRPC |
| Cloud managed load balancers | No servers to manage | Apps running in one cloud |

### 4.1 Strengths

- **Low cost:** open source software on servers you already pay to run.
- **Elastic:** add or remove instances in minutes and automate it.
- **Programmable:** configuration lives in code and changes go through normal reviews and pipelines.
- **Runs anywhere:** on premises and in any cloud and on a laptop for testing.

### 4.2 Weaknesses

- **You run it:** patching and tuning and monitoring are your team's job unless you use a managed service.
- **Shared hardware:** on busy virtual machines performance can vary.
- **Needs its own redundancy:** you must run several instances and spread traffic across them.

### 4.3 How Software Load Balancers Stay Fast

NGINX and HAProxy and Envoy all use an event driven design. A small number of worker processes each run an event loop that juggles thousands of connections without blocking. Nothing waits idle while a slow client sends its request. This design is why a modest server can hold tens of thousands of open connections.

Performance is rarely the deciding factor any more. A single well tuned server running HAProxy or NGINX can serve well over 100,000 requests each second. Few products need more than a handful of such instances.

---

## 5. Side by Side

This summary helps in interviews and in real buying decisions.

| Factor | Hardware | Software |
|---|---|---|
| Cost model | Large upfront price and support fees | Pay for servers or per use |
| Scaling | Buy another appliance | Add instances in minutes |
| Cloud friendly | Poor | Excellent |
| Performance per unit | Very high | High and grows by adding units |
| Configuration | Vendor console | Code and automation |
| Who maintains it | Vendor support and network team | Your team or the cloud provider |

### 5.1 Features Beyond Spreading Traffic

Modern load balancers do much more than pick a server. The table shows where each feature usually comes from.

| Feature | Hardware Appliances | Software and Cloud |
|---|---|---|
| Web application firewall | Often built in as a paid module | ModSecurity or Coraza plugins or a managed WAF |
| Rate limiting | Built in | Built in to NGINX and HAProxy and Envoy |
| Response compression | Built in | Built in |
| Caching | Some models | NGINX can cache responses |
| Connection draining | Built in | Built in |
| Detailed request logs | Vendor format | Any format and shipped to any log system |
| Routing by path or header | Built in | Built in at layer 7 |

Algorithm choice is the same idea in both worlds. The **Load Balancing Algorithms** topic explains round robin and least connections and the rest.

---

## 6. A Worked Example

The Bhopal portal expects 20,000 requests per second on a normal due date and up to 80,000 when a deadline falls before a festival. The team tests one HAProxy instance and decides to plan for 10,000 per instance to keep healthy headroom.

> 💡 **Dry Run**
> 
> - **Normal due date:** 20,000 ÷ 10,000 = 2 instances carry the load. One spare covers a failure so the plan is 3. The team runs 4 to also cover maintenance.
> - **Check the failure case:** with one of the 4 instances down the other 3 give 30,000 per second which is above 20,000.
> - **Festival deadline:** 80,000 ÷ 10,000 = 8 instances carry the load. One spare makes 9.
> - **Scaling time:** new HAProxy instances start from a saved image in a few minutes so the tier grows the day before the deadline.
> - **Hardware option:** the same festival peak would need appliances big enough for 80,000 all year round even though that load lasts a few days.

![Users reach four HAProxy instances through DNS or a cloud network load balancer and the instances forward to app servers](../images/hardware-vs-software-load-balancers/software-tier.png)

*Four active HAProxy instances where one is spare capacity*

Spreading traffic across the HAProxy instances is itself a balancing job. Teams use DNS records or a cloud network load balancer or anycast for that first hop.

| Day | Expected Load | Instances Needed | Instances Running |
|---|---|---|---|
| Normal due date | 20,000 per second | 2 plus 1 spare | 4 |
| Festival deadline | 80,000 per second | 8 plus 1 spare | 9 |
| Quiet day | 3,000 per second | 1 plus 1 spare | 2 |

---

## 7. Where Each One Fits Today

Software load balancers are the default for new systems. Hardware still has a place in some settings.

- **Pick software or a managed cloud load balancer:** for cloud native apps and microservices and any traffic that rises and falls a lot.
- **Hardware can still make sense:** in large on premises data centers of banks and telecom companies with steady huge traffic and strict rules about where equipment lives.
- **Hybrid setups are common:** a hardware or cloud load balancer at the edge and software proxies such as Envoy inside the system.

---

## 8. Running a Software Tier Well

Software load balancers are cheap to start and easy to get wrong. A few habits keep them boring in the best way.

- **Config as code:** keep every rule in a repository and deploy it through the same review and pipeline as application code.
- **Automatic certificates:** renew TLS certificates automatically with a service such as AWS Certificate Manager or Let's Encrypt. Expired certificates cause some of the most embarrassing outages.
- **Reload without dropping connections:** NGINX and HAProxy can load a new config while finishing requests on the old one. Test this before you rely on it.
- **Watch the right numbers:** requests per second and error rate and backend latency and open connections and TLS handshakes per second and CPU.
- **Spread across zones:** place instances in at least two availability zones so one zone outage leaves half the tier running.

---

## 9. Moving From Hardware to Software

Many companies with older data centers are making the move the Bhopal team faces. A careful migration avoids moving everything in one night.

1. **Copy the behaviour:** list every rule on the appliance such as routing and redirects and TLS settings and health checks.
2. **Build the software tier in parallel:** run HAProxy or a cloud load balancer next to the appliances with the same rules in code.
3. **Shift a little traffic:** send 5% of users to the new tier through DNS weights and compare errors and latency.
4. **Increase step by step:** move to 25% and then 50% and then all traffic while watching dashboards.
5. **Keep a way back:** leave the appliances running until the new tier survives a real peak.

---

## 10. Common Mistakes

These mistakes cause outages no matter which kind you choose.

- **One load balancer only:** a single instance or a single appliance becomes a single point of failure. The **Load Balancer Failover** topic covers the fix.
- **Sizing for the average:** plan for the peak and for one instance failing during the peak.
- **Hand edited config:** unreviewed manual changes to a production load balancer are a common cause of outages.
- **Ignoring TLS cost:** encryption uses the most CPU on software proxies so measure with real TLS traffic.

---

## 11. Questions Interviewers Ask

This topic usually comes up as a short follow up question. These answers keep it simple.

- **Hardware or software for a new cloud system?** Software or the cloud provider's managed load balancer because it scales with traffic and costs less.
- **What is the difference between layer 4 and layer 7?** The first only sees addresses and ports and moves whole connections. The second understands HTTP so it can route by path or header and retry requests.
- **Where should TLS end?** Usually at the load balancer to save app server CPU. Re-encrypt to the servers when rules require encryption everywhere.
- **How many load balancer instances do you need?** Enough for the peak plus at least one spare and never just one.
- **When would you still pick hardware?** Steady huge traffic in your own data center or strict rules about where equipment lives.

> **Golden Rule**
> 
> Choose the load balancer that matches how your traffic grows. Steady and huge traffic in your own data center can justify hardware. Everything else is better served by software that scales with a click.

---

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Job | Spread requests over healthy servers |
| Hardware | Dedicated appliance with special chips and fixed capacity |
| Software | NGINX or HAProxy or Envoy or a managed cloud service |
| Layer 4 | Forwards connections by IP and port |
| Layer 7 | Reads HTTP and routes by path or header |
| TLS | Usually ends at the load balancer |
| Speed secret | Event driven workers handle many connections each |
| Sizing | Peak load ÷ capacity per instance plus one spare |
| Cloud | Use the managed load balancer across zones |
| Migration | Run both tiers and shift traffic in small steps |
