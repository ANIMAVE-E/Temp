# Anycast Routing

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/anycast-routing

DNS load balancing and application LBs both work at layers you control your infrastructure, your servers, your config. Anycast routing works one level deeper, at the **network routing layer itself**. The internet's own routing protocol becomes the load balancer.

> **Anycast**: the same IP address is announced from multiple physical locations simultaneously. The internet routes each packet to whichever location is **topologically closest **automatically, with no DNS, no application logic, no proxy.

---

## 1. The four addressing types

To understand Anycast, you need to know where it sits among the four ways packets are addressed on a network.

![Unicast, broadcast, multicast, and anycast are the four ways packets get addressed on a network](../images/anycast-routing/1785274604237-688543117.png)

**Unicast**

- 1 sender → 1 receiver
- Normal request-response (like opening a website)

**Broadcast**

- 1 sender → all devices in network
- Used for discovery (ARP, DHCP)

**Multicast**

- 1 sender → selected group
- Used in streaming (IPTV, live video)

**Anycast (important one)**

- 1 sender → nearest server among many
- Same IP exists on multiple machines → network routes to closest one

> Same IP, multiple locations → internet automatically picks nearest → low latency + high availability

##### Where used

DNS (Route 53), CDN (Cloudflare), DDoS protection

---

## 2. Unicast vs Anycast

#### Unicast

One IP maps to one specific server. All users hit the same machine, no matter their location.

![Unicast sends every user, everywhere, to the exact same single server](../images/anycast-routing/1785274606820-398958362.png)

**Example**:

- api.algorithmxlr8.io → 54.12.10.1 (single server in one region)

#### Anycast

One IP is advertised from multiple locations. Users are routed to the nearest server via BGP.

![Anycast advertises one IP from many locations and lets BGP pick the nearest one automatically](../images/anycast-routing/1785274608470-395127857.png)

Example:**

- 1.1.1.1 (used by Cloudflare DNS)
- Mumbai user → Mumbai server
- London user → London server

**Key difference**

- Unicast → single destination
- Anycast → nearest destination automatically

Anycast improves latency, availability, and global scaling.

---

## 3. How it works

Anycast is built on **BGP (Border Gateway Protocol)** the protocol that routers across the internet use to share routing information.

Every major router on the internet knows how to reach every IP block because BGP tells it the path.

With Anycast, you take one IP block (say 1.1.1.0/24) and announce it from multiple physical locations simultaneously via BGP.

Every router in the world sees multiple paths to the same IP and picks the shortest one measured in BGP hops, which roughly correlates to physical distance.

![The same IP announced from three PoPs lets BGP route each user to whichever is fewest hops away](../images/anycast-routing/1785274610167-713560070.png)

he same IP (1.1.1.1) is announced from multiple locations (Mumbai, London, Singapore).

Each location is called a PoP (Point of Presence).

When a user sends a request, the internet routing system (BGP) chooses the **closest path (fewest hops)**, not a specific server manually.

Example:

- Mumbai user → 2 hops to Mumbai PoP → gets routed there
- London user → 1 hop to London PoP → gets routed there

Even though the IP is the same, users reach different physical servers based on network proximity.

---

## 4. Automatic failover ( No config needed )

This is Anycast's most powerful property. If a PoP goes down, BGP stops announcing that IP from that location.

Every router on the internet automatically reroutes to the next closest PoP in seconds, with no DNS change, no LB config update, no human intervention.

### Normal (Mumbai PoP healthy)

![Under normal operation, Mumbai users reach the healthy Mumbai PoP in about 2ms](../images/anycast-routing/1785274611963-705986309.png)

Mumbai PoP announces IP (1.1.1.1) via BGP. Routers choose the shortest path (2 hops), so Mumbai users hit Mumbai PoP (~2 ms).

### Failover (Mumbai PoP down)

![Once Mumbai stops announcing the route, BGP reroutes globally to Singapore within seconds](../images/anycast-routing/1785274613438-99804176.png)

Mumbai PoP stops announcing the IP. BGP removes (withdraws) that route globally. Routers automatically pick the next best path: Singapore (12 hops) instead of Mumbai.

> No TTL, no manual switching. **Failover** happens automatically via BGP within ~5–30 seconds.

---

## 5. Where Anycast is used in the real world

#### 1. DNS resolvers

![Anycast DNS answers every region locally, while a single-location resolver forces a long round trip](../images/anycast-routing/1785274615088-516920228.png)

##### With Anycast DNS

- Cloudflare 1.1.1.1 uses **Anycast DNS**
- Same IP (1.1.1.1) is available across 300+ PoPs worldwide
- Query from Mumbai → answered in Mumbai (~1 ms)
- Query from London → answered in London (~1 ms)
- Query from Sydney → answered in Sydney (~1 ms)
- All queries use the single IP 1.1.1.1

---

##### Without Anycast

- Without Anycast** (Unicast DNS), DNS is at one location
- Mumbai → New York → ~180 ms round trip for DNS
- Every page load starts with ~180 ms delay

#### 2. CDN edge networks

![Reaching the nearest CDN edge PoP is a routing decision, not a DNS decision](../images/anycast-routing/1785274616800-718081732.png)

- Cloudflare uses Anycast IP range: 104.16.0.0/12
- Any IP in this range is announced from every PoP
- `curl -v https://mysite.com`
- Resolves to 104.16.100.52 (Cloudflare Anycast IP)
- Mumbai user’s TCP SYN goes to Mumbai PoP
- London user’s TCP SYN goes to London PoP
- Both connect to IP 104.16.100.52
- Different physical machines, same IP

When you request cloudflare.com or any site behind Cloudflare, your packet goes to the nearest Cloudflare **PoP not because DNS said so**, but because the internet routed it there via Anycast.

#### 3. DDoS mitigation

![Spreading a terabit-scale attack across hundreds of PoPs keeps any single one from being overwhelmed](../images/anycast-routing/1785274618546-560750691.png)

Anycast is why Cloudflare can absorb terabit-scale DDoS attacks.

An attack targeting 1.1.1.1 gets distributed across hundreds of PoPs simultaneously no single PoP gets the full volume. Each PoP absorbs its local share.

- DDoS attack: 1 Tbps aimed at 1.1.1.1

---

- **Without Anycast** (Unicast):
- All 1 Tbps traffic hits one data centre
- Data centre gets overwhelmed
- Service goes down

---

- **With Anycast **(Cloudflare):
- Attack traffic comes from all over the world
- Each region’s traffic routes to its nearest PoP
- 300 PoPs → ~3.3 Gbps per PoP on average
- Each PoP handles ~3.3 Gbps easily
- Attack gets absorbed across the network
- Cloudflare total network capacity: 200+ Tbps

---

## 6. Anycast vs DNS load balancing

Both route users to nearby servers but they work at completely different layers and have very different properties.

![DNS load balancing decides at name resolution and is bound by TTL, anycast decides at the network layer with no TTL at all](../images/anycast-routing/1785274620293-260106621.png)

---

## 7. Limitations of Anycast

![A BGP reroute mid-connection breaks a stateful TCP session since the new PoP has no record of it](../images/anycast-routing/1785274622280-478749599.png)

> **The TCP session problem:** if a user moves (or BGP reroutes mid-connection), their TCP packets start arriving at a different PoP. That PoP has no record of the TCP session connection breaks. This is why Anycast is perfect for stateless protocols (UDP-based DNS, short HTTP requests) but tricky for long-lived TCP sessions.
