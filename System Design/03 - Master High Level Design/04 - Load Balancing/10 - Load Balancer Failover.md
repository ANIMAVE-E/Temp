# Load Balancer Failover

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/load-balancer-failover

A hospital chain in Kochi runs its appointment booking system on four app servers behind one NGINX load balancer. The app servers are spread across two racks so the team feels safe.

One morning at 9 am the cloud provider reboots the NGINX machine to apply a kernel patch. For six minutes nobody can book or cancel an appointment. All four app servers are healthy and idle the whole time.

The team protected the app servers and forgot the box in front of them. A load balancer meant to remove weak spots had become the weakest spot of all.

![Users reach a floating IP held by an active load balancer while a standby load balancer watches its heartbeat](../images/load-balancer-failover/overview.png)

*An active and standby pair sharing one floating IP*

This topic explains **load balancer failover**. It covers the common patterns and how fast they switch and the traps that make failover fail.

---

## 1. Why the Load Balancer Needs a Backup

Every request passes through the load balancer. If it stops the whole service stops even when every server behind it is fine. The **Single Point of Failure (SPOF)** topic explains why one such component limits the availability of the whole system.

Load balancers fail for ordinary reasons. The machine is rebooted for patches. A bad config change is pushed. The rack loses power. A cloud zone has an outage. Each of these needs a plan.

> 💡 **Think of a Toll Plaza With One Gate**
> 
> A highway has eight lanes but they all pass through a single toll gate. When that gate jams every lane stops no matter how wide the road is.
> 
> A smart plaza keeps a second gate ready beside the first. If the first gate jams a guard opens the second one within seconds.
> 
> **Load balancer failover is that second gate. The road behind it only matters if traffic can get through the front.**

---

## 2. Active and Standby With a Floating IP

The classic setup uses two load balancers and one shared address called a **floating IP** or virtual IP. Clients always connect to that address.

- **One active node:** it owns the floating IP and handles all traffic.
- **One standby node:** it runs the same config and waits.
- **Heartbeats:** the active node sends a small message every second to say it is alive.
- **Takeover:** if the standby misses several heartbeats it claims the floating IP and tells the network about it.

On Linux this is usually done with **keepalived** which uses the VRRP protocol. When the standby takes over it sends a gratuitous ARP message so switches and routers send traffic for the floating IP to its network card.

### 2.1 How VRRP Decides Who Is Active

VRRP keeps the pair coordinated with a few simple rules.

- **Priorities:** each node has a priority number. The node with the highest priority that is alive becomes active.
- **Advertisements:** the active node sends a small advertisement every second to a special multicast address. The standby listens for them.
- **Takeover:** after about three missed advertisements the standby promotes itself.
- **Preemption:** when the original node comes back it can take the floating IP back because it has the higher priority. Some teams turn this off to avoid a second short interruption.
- **Health scripts:** keepalived can run a script that checks NGINX itself. If NGINX has crashed the node lowers its own priority so the standby takes over even though the machine is still up.

The health script matters a lot. Without it a node whose NGINX process died would keep the floating IP because the machine still sends advertisements. Traffic would then go to a box that cannot serve it.

---

## 3. Active and Active

In an active and active setup every load balancer handles traffic at the same time. Something in front spreads clients across them.

| Method in Front | How It Spreads Traffic | How Fast a Dead Node Is Skipped |
|---|---|---|
| DNS with several addresses | Clients pick one of several IPs | Slow because clients cache DNS |
| Anycast and BGP routing | Routers send each client to a nearby node | Seconds once the route is withdrawn |
| Cloud network load balancer | A managed layer spreads connections | Seconds based on its health checks |

![Users reach two load balancers in two zones through anycast or DNS and each one runs below half its capacity](../images/load-balancer-failover/active-active.png)

*Active and active load balancers in two zones*

Active and active uses all hardware all the time. It has one rule that teams often forget. If two nodes share the load and one fails the other must carry everything. So each node should run below 50% of its capacity in normal times. With three nodes each can run up to about 66% because the two survivors share the load of the third.

---

## 4. Failover With DNS

DNS can also switch traffic between sites. A DNS service checks the health of the main site and returns the address of a backup site when the main one fails. AWS Route 53 calls this failover routing.

The weak point is caching. Each answer carries a TTL that tells resolvers how long to keep it. Some resolvers and apps keep answers longer than the TTL. A low TTL such as 60 seconds helps but DNS failover usually takes minutes and not seconds.

Here is a rough timeline for DNS failover. A health checker that probes every 10 seconds and needs 3 failures notices a dead site in about 30 seconds. Resolvers holding the old answer keep sending users there until the 60 second TTL runs out. Some clients and resolvers hold answers even longer. So most users move within about 90 seconds and a few take several minutes.

DNS failover is still the standard tool for moving traffic between regions. The **Global vs Regional Load Balancers** topic explains how large systems combine it with anycast for faster switching.

---

## 5. Managed Cloud Load Balancers

Cloud load balancers such as the AWS Application Load Balancer are built from many nodes run by the provider. Failover inside them is the provider's job.

You still have one job. You must place the load balancer and the app servers in at least two availability zones. A load balancer in one zone fails with that zone no matter who manages it. The AWS Application Load Balancer requires subnets in at least two zones for this reason.

---

## 6. Choosing a Failover Design

Each pattern trades speed against cost and complexity. This table helps pick one.

| Design | Typical Failover Time | Hardware Used Normally | Complexity |
|---|---|---|---|
| Active and standby with a floating IP | A few seconds | Half sits idle | Low |
| Active and active behind anycast | Seconds | All in use | Medium to high |
| Active and active behind DNS | Minutes because of caching | All in use | Low |
| Managed cloud load balancer | Handled by the provider | Not your concern | Lowest |

A floating IP only works inside one network segment so it suits a single data center or one zone. Spreading across zones or regions needs DNS or anycast or a managed service.

---

## 7. A Worked Example

The Kochi team adds a second NGINX node and runs keepalived on both. The active node has priority 200 and the standby has priority 100. Heartbeats go out every 1 second.

> 💡 **Dry Run**
> 
> - **0 s:** LB 1 sends a heartbeat as usual.
> - **0.5 s:** the cloud provider reboots LB 1 for a patch.
> - **1 s and 2 s and 3 s:** no heartbeats arrive at LB 2.
> - **Timer math:** VRRP waits 3 heartbeat intervals plus a skew of (256 − priority) ÷ 256 seconds. For priority 100 the skew is 156 ÷ 256 = about 0.6 s so the wait is about 3.6 s after the last heartbeat.
> - **About 3.6 s:** LB 2 takes the floating IP and sends a gratuitous ARP. New connections reach LB 2.
> - **In flight requests:** connections that were open on LB 1 are lost. Clients with sensible retries reconnect and succeed.

![LB 1 crashes and after missing three heartbeats LB 2 announces that it owns the floating IP](../images/load-balancer-failover/timeline.png)

*Failover timeline with keepalived*

| Setup | Downtime During the Reboot | What Users Saw |
|---|---|---|
| Single NGINX | About 6 minutes | Booking page down |
| Active and standby with keepalived | About 4 seconds | A few retried requests |
| Active and active across two zones | Seconds for a few users | Almost nothing |

---

## 8. What Happens to Open Connections

Failover moves new connections quickly. Connections that were open on the failed node are a separate question.

- **Layer 7 balancers:** open HTTP connections on the dead node are simply lost. Clients see an error and reconnect to the new node. Retries with idempotency keys make this harmless.
- **Layer 4 balancers:** a tool such as conntrackd can copy the table of open TCP connections to the standby. After failover existing connections keep working.
- **TLS sessions:** clients must complete a new handshake with the new node unless both share session ticket keys.
- **Long lived connections:** WebSockets and gRPC streams always break on failover so clients need reconnect logic with jitter.

---

## 9. Traps That Break Failover

Failover is only tested when something breaks. These problems often hide until that moment.

### 9.1 Split Brain

If the link between the two load balancers breaks while both are alive each one thinks the other is dead. Both claim the floating IP. Traffic bounces between them and connections drop.

Teams reduce the risk with a dedicated heartbeat network and unicast heartbeats and scripts that check real upstream health. The **Split-Brain Problem** topic covers this in detail.

### 9.2 Other Common Traps

- **Both nodes in the same place:** two load balancers in one rack or one zone fail together.
- **Config drift:** the standby has an old config so it fails the moment it takes over. Deploy config to both nodes from one source.
- **An undersized standby:** a smaller backup machine collapses under full traffic.
- **Never tested:** a failover that has not been practised often fails on the real day.
- **Long DNS TTLs:** a TTL of one day makes DNS failover nearly useless.

---

## 10. Testing and Monitoring the Pair

A backup that has never taken over is a guess. Test it and watch it.

1. **Practise in staging:** stop the active node and measure how long the standby takes to answer on the floating IP.
2. **Practise in production:** during a quiet hour run a planned failover and confirm users only see a few retried requests.
3. **Alert on state changes:** every time a node becomes active or standby the team should know.
4. **Compare configs:** check that both nodes run the same config version every day.
5. **Watch capacity:** confirm the standby could carry today's peak on its own.

---

## 11. Questions Interviewers Ask

When you draw a load balancer the interviewer may ask what happens if it fails. These answers cover the follow ups.

- **Is the load balancer a single point of failure?** Only if there is one. Run at least two in different zones or use a managed service that does this for you.
- **How does active and standby failover work?** Two nodes share a floating IP. The standby watches heartbeats and claims the IP within seconds when they stop.
- **What load should each active node carry?** With two nodes under 50% so one can take everything during a failure.
- **Why is DNS failover slow?** Resolvers and clients cache answers for the TTL and sometimes longer.
- **What happens to requests in flight?** They are usually lost and clients retry. Layer 4 setups can sync connection state to keep them.

> **Golden Rule**
> 
> A redundant system is only as available as its least redundant part. Give the load balancer the same protection you give the servers behind it and practise the failover on purpose.

---

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | With only one load balancer its failure stops everything |
| Active and standby | Floating IP with keepalived and VRRP heartbeats |
| Takeover time | About 3 heartbeat intervals plus a small skew |
| Announcement | Gratuitous ARP tells the network about the new owner |
| Active and active | Anycast or DNS or a cloud layer in front and each node under 50% |
| DNS failover | Minutes because of caching |
| Cloud | Managed load balancer across at least two zones |
| Open connections | Usually lost and retried unless state is synced |
| Split brain | Both nodes claim the IP and dedicated links help |
| Must do | Same config on both nodes and regular failover drills |
