# Forward Proxy

*Computer Networks › Networking for System Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/forward-proxy

*The reverse-proxy topic covered a proxy that sits in front of servers, protecting and representing them to the outside world. A forward proxy does the genuinely opposite job, sitting in front of clients instead, representing them when they reach out to the wider internet.*

This distinction, which side of the connection a proxy actually sits on and represents, is exactly what separates these two genuinely different, commonly confused concepts.

![forward-proxy](../images/forward-proxy/1785437997527-796638402.png)

---

## 1. The Genuinely Opposite Role From a Reverse Proxy

A reverse proxy, covered in the previous topic, sits in front of servers, protecting and representing them. A forward proxy sits in front of clients instead, representing them when they reach out to destinations on the wider internet. Same basic idea, an intermediary standing in front of something, but on the genuinely opposite side of the connection.

![The Genuinely Opposite Role From a Reverse Proxy](../images/forward-proxy/1785437997527-869779305.png)

---

## 2. Hiding the Real Client

When a client connects to a destination through a forward proxy, the destination server only ever sees the forward proxy itself, its address, its identity, not the real client actual address or identity behind it. The forward proxy genuinely stands in for the client from the destination point of view.

![Hiding the Real Client](../images/forward-proxy/1785437998465-244985601.png)

---

## 3. Enforcing Access Control and Policy

Organizations commonly route all outgoing traffic from their internal network through a forward proxy specifically to enforce content policies, blocking access to certain sites or categories of content for every single user on that network, all controlled and enforced centrally at one single point.

![Enforcing Access Control and Policy](../images/forward-proxy/1785437998466-925116068.png)

| Property | What a forward proxy provides |
|---|---|
| Destination visibility | Only the proxy itself, never the real client |
| Common organizational use | Centrally enforcing access and content policy for every user |

---

## 4. Caching at the Forward Proxy Too

Exactly like a reverse proxy can cache content, a forward proxy can cache commonly requested external content too. If many different users within an organization request the exact same external resource, the forward proxy can serve it directly from its own cache, meaning genuinely less repeated external traffic actually leaving the organization network.

![Caching at the Forward Proxy Too](../images/forward-proxy/1785437998467-425244420.png)

---

## 5. A Genuine Anonymity and Privacy Use

Connecting directly to a destination naturally reveals the real client own address to that destination. Connecting through a forward proxy instead means the destination only ever sees the proxy own address, not the real client behind it, a real, practical privacy benefit some tools and services deliberately rely on.

![A Genuine Anonymity and Privacy Use](../images/forward-proxy/1785437998467-779662046.png)

> **A genuinely real, practical use, not just a theoretical one**
> 
> Some tools and services people actually use daily rely specifically on this exact mechanism, deliberately routing traffic through a forward proxy to keep a user own real address from being directly visible to whatever they are connecting to.

---

## 6. A Real World Analogy

A person using a mail forwarding service captures this well. Mail gets sent to the forwarding service own address first, which then privately redirects it on to the person real, private address behind the scenes. The original sender only ever sees the forwarding service address, never the real, private destination.

![A Real World Analogy](../images/forward-proxy/1785437998467-328467011.png)

> **A simple memory trick worth keeping**
> 
> A reverse proxy works in reverse of the normal flow, from the server side, protecting what is behind it. A forward proxy forwards traffic on behalf of the client in front of it. The names genuinely describe which side each one sits on.

---

## 7. The Two Proxy Types, Side by Side, One Final Time

A reverse proxy represents and protects servers, sitting between the outside world and the real backend infrastructure. A forward proxy represents and protects clients, sitting between an internal user and the wider outside internet. Genuinely opposite roles, both built on the exact same underlying idea of an intermediary standing in front of something.

![The Two Proxy Types, Side by Side, One Final Time](../images/forward-proxy/1785437998467-893054898.png)

| Property | Reverse proxy | Forward proxy |
|---|---|---|
| Sits in front of | Servers | Clients |
| Represents | The backend infrastructure | The client making the request |
| Hides | The real backend servers | The real client address |

---

## 8. Common Mistakes and Key Takeaways

- Confusing a forward proxy with a reverse proxy, remembering which side of the connection each one actually represents is the entire key to keeping them straight.
- Assuming a forward proxy is only ever used for blocking content, when caching and genuine privacy or anonymity are just as real, common uses.
- A forward proxy sits in front of clients, representing them to the wider internet, the destination never sees the real client directly.
- It is commonly used for centrally enforced access control, caching, and genuine privacy or anonymity.
- A reverse proxy protects servers; a forward proxy protects clients, remembering this distinction is the single most useful takeaway from both topics.

