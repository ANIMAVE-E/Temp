# Neotech Study Lab — Load Balancers (Complete Webpage Prompt & Content Pack)

> **How to use this file:** Paste or upload this entire `.md` file into your AI coding assistant (Cursor, Claude Code, Copilot, Gemini, or ChatGPT). It contains (1) the exact UI/UX & engineering prompt in **02 Neo-Brutalist** style, (2) all **10 Load Balancers** lessons with zero skipped content, and (3) **all 81 diagram specifications placed in their exact in-lesson positions**.

## Part 1: AI Webpage Builder Prompt

Build a complete, responsive, self-contained **Neotech Study Lab — Load Balancers** web application containing **all 10 lessons** provided in Part 2 below. Do **not** summarize, truncate, or skip any section, paragraph, analogy, algorithm walkthrough, list, table, formula, or diagram placement.

### 1. Visual Design System — "02 Neo-Brutalist"
- **Light Mode (Warm Paper):** Background `#F6F2E9`, Card Surface `#FFFFFF`, Subtle Tint `#ECE5D8`, Ink `#141312`, Muted Ink `#524C46`, Border `#141312` (`2px solid`), Shadow `#141312`, Primary Accent Terracotta `#D65A31`, Highlight Yellow `#F4C430`, Success Green `#2F8F63`, Info Blue `#2F6EA6`, Warning Rose `#C84B4B`.
- **Dark Mode (Warm Charcoal):** Background `#161514`, Card Surface `#201E1C`, Subtle Tint `#2B2825`, Ink `#F5F1E8`, Muted Ink `#ACA498`, Border `#E8E2D5` (primary) / `#5C564E` (dividers), Shadow `#000000`, Terracotta `#E27852`, Yellow `#E5B93C`, Green `#52B788`, Blue `#6AA5D9`. Ensure borders and shadows stay crisp in dark mode.
- **Tactile Neo-Brutalist Styling:** `2px solid var(--border)` on cards, buttons, modals, tables, and diagram frames; offset hard shadows (`4px 4px 0 var(--shadow)` on cards/modals, `3px 3px 0 var(--shadow)` on buttons, shifting `translate(2px, 2px)` with `1px 1px 0` on active click); `6px` border-radius on buttons/inputs and `10px` on cards.
- **Typography:** Bold geometric sans-serif (`Space Grotesk` or `Inter`) for headings; clean proportional sans-serif (`Inter`, `16px`, `1.72` line-height) for all body prose and lists (never monospace for paragraphs); `JetBrains Mono` strictly for badges, lesson numbers, protocol/layer tags (`L4`, `L7`, `VIP`, `BGP`, `TTL`), shortcuts (`Ctrl K`), code/configs, and diagram labels.
- **Standardized Button Scale:**
  - `sm` Utility (`34px` height, `px-3`, `13px` font, `14px` SVG icon): Header controls (**Overview**, **Search `Ctrl K`**, **Flashcards**, **Theme**), reading mode toggle, and confidence pills.
  - `md` Action (`42px` height, `px-4`, `14px` font, `16px` SVG icon): **Start / Continue**, **← Previous**, **Complete & Continue →**, and primary modal CTAs. Never stretch a single footer button to 100% width.
- **Logo & Icons:** Use an inline SVG **Geometric "N" + Terracotta 4-Point Spark** (`28×28`) paired with **`Study Lab`** (`NEOTECH · LOAD BALANCERS`) in the header, and crisp inline **Lucide SVGs** for every UI icon (zero Unicode/emoji fallback boxes).

### 2. Navigation & Fast-Learning Features
- **Home Overview Dashboard (`#/`):** Show a **Continue Where You Left Off** card, a `0 / 10` Neo-Brutalist progress bar, a **Review Shaky Topics** quick filter, and a 2-column grid of all 10 Load Balancers lessons with diagram counts and reading times.
- **Left Curriculum Sidebar:** Include a live progress box (`X / 10`), 2-line wrapping for lesson titles (no mid-word ellipses), and per-lesson confidence indicators (`Shaky`, `Okay`, `Solid`). Collapse cleanly into a mobile drawer on narrow screens.
- **Sticky Right "On This Page" TOC (`>= 1280px`):** Auto-generate section links from each lesson's `##` headings.
- **`Ctrl K` Search Modal:** Filter across all 10 lesson titles, headings, algorithms, and key terms with `↑↓` / `Enter` / `Esc` keyboard support and a visible `×` close button.
- **`Full Lesson` vs. `60-Sec Cheat Sheet` Toggle:** At the top of every lesson, allow learners to collapse narrative paragraphs and view only **Diagrams, Algorithm/Trade-off Tables, Failover Flows, and Quick Revision summaries**.
- **3-State Confidence Rating + Balanced Footer Bar:** At the bottom of each lesson, provide **`← Previous`**, 3 confidence pills (**Shaky**, **Okay**, **Solid**), and **`Complete & Continue →`** (persisted in `localStorage`).
- **Quick-Revision Flashcards Modal:** Auto-generate flip cards (`Space` to flip) from each lesson's comparison and quick-revision tables.

### 3. Strict Diagram Implementation Rules (81 Diagrams)
- Every `> **[DIAGRAM X.Y — ...]**` block in Part 2 marks the **exact placement** of a diagram inside that lesson.
- At each diagram placement, render a **clean, responsive, inline SVG diagram** inside a Neo-Brutalist `<figure>` card (`2px solid var(--border)`, `4px 4px 0` shadow, warm-light `#FCFBF8` inner canvas so diagrams stay legible in both Light and Dark Mode, caption bar below, and a **Click to Zoom** full-screen lightbox).
- Follow each diagram block's **Visual Concept** and **Recommended Neo-Brutalist SVG Layout** faithfully so the diagram visually teaches the exact load balancing mechanism from the surrounding section.

---

## Part 2: Complete Course Content & Exact Diagram Placements (All 10 Load Balancers Topics)

# Lesson 01: What are Load Balancers?

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 17

Imagine an API server as a single cashier at a supermarket. On a normal day it handles the queue just fine. Then a huge sporting event ends and everyone orders food delivery at the exact same moment, the queue explodes, the cashier crashes, and everyone gets an error.

> **[DIAGRAM 01.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** The same total demand, handled by one overwhelmed cashier versus several cashiers with someone directing the queue
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A load balancer solves this by sitting in front of multiple servers and distributing incoming requests across them. No single server gets overwhelmed, and if one goes down entirely, the others simply keep serving, users never notice at all. This topic covers what a load balancer actually does, the difference between working at the transport layer versus the application layer, health checks, the sticky session problem, the real categories of load balancers in use today, and where they actually fit into a real architecture.

## 1. What a Load Balancer Actually Does

> **[DIAGRAM 01.2 — Exact Placement: Inside "1. What a Load Balancer Actually Does"]**
> - **Visual Concept / Caption:** Three responsibilities, working together continuously, not just a one-time routing decision
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A load balancer distributes incoming traffic across every currently healthy server based on a chosen algorithm, continuously health checks each one, and automatically stops sending traffic to anything that fails a check, resuming once it recovers.

> A load balancer acts like a traffic cop for servers, it distributes incoming requests across multiple servers, checks their health, and redirects traffic away from failed or overloaded servers automatically.

### The Difference in Concrete Numbers

A single server that can handle 200 requests per second receiving 1000 requests per second fails 800 of them outright. The exact same 1000 requests per second, spread across five identical servers by a load balancer, becomes 200 each, a load every one of them can handle comfortably. If one of those five servers fails, the load balancer simply stops sending it traffic, users never notice a thing.

## 2. A Quick Word on Algorithms

The algorithm decides exactly which server gets the next request, round robin, weighted round robin, least connections, IP hash, least response time, and random are all real, commonly used approaches, each fitting a different situation. This topic focuses on what a load balancer is and does more broadly, the dedicated Load Balancing Algorithms topic covers each of these in real depth, with worked examples for when each one is genuinely the right choice.

## 3. Layer 4 vs Layer 7 Load Balancing

> **[DIAGRAM 01.3 — Exact Placement: Inside "3. Layer 4 vs Layer 7 Load Balancing"]**
> - **Visual Concept / Caption:** How much of the request a load balancer is willing to inspect before routing it determines both its speed and its intelligence
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Layer 4 load balancing works on raw TCP or UDP, routing purely by IP address and port, never looking inside the request itself, making it extremely fast since there is nothing to parse. AWS Network Load Balancer and HAProxy in its simplest mode are real examples.

Layer 7 load balancing works on HTTP or HTTPS directly, reading the full request, URL, headers, cookies, even the body, letting it route based on actual content rather than just address and port. It is slower than Layer 4 but considerably more flexible and intelligent. AWS Application Load Balancer, Nginx, and Envoy are all real Layer 7 implementations.

Neither layer is universally better, Layer 4's speed makes it the right choice when raw throughput matters most and routing decisions genuinely do not need to look at request content, while Layer 7's visibility into the request is exactly what makes path-based and host-based routing possible in the first place.

## 4. Layer 7 Routing: Path-Based and Host-Based

> **[DIAGRAM 01.4 — Exact Placement: Inside "4. Layer 7 Routing: Path-Based and Host-Based"]**
> - **Visual Concept / Caption:** Because a Layer 7 load balancer can read the full request, it can split one domain across many independent backend services
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Because it sees the full request, a Layer 7 load balancer can route different URL paths to entirely different backend services, exactly how API gateways work in a microservices architecture. Requests to /api/users go to the user service, /api/orders to the order service, /api/payments to the payment service, all under one single public domain.

This is a direct application of the same reverse proxy routing idea covered in the earlier Proxy vs Reverse Proxy topic, a load balancer performing path-based routing is, functionally, doing exactly what a reverse proxy does, since both roles frequently live in the very same piece of software.

> **[DIAGRAM 01.5 — Exact Placement: Inside "4. Layer 7 Routing: Path-Based and Host-Based"]**
> - **Visual Concept / Caption:** Routing by the request's own host header lets several services live behind entirely separate domains instead
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Host-based routing works similarly but decides based on the domain itself, the host header, rather than the URL path, useful when separate services are meant to be exposed through their own distinct domains rather than one shared one.

Choosing between the two is largely a product and branding decision as much as a technical one, path-based routing keeps everything under one domain, simpler for clients, while host-based routing lets each service carry its own independent, memorable subdomain.

## 5. Health Checks

> **[DIAGRAM 01.6 — Exact Placement: Inside "5. Health Checks"]**
> - **Visual Concept / Caption:** Health checks range from a simple connection attempt to genuinely confirming every dependency the application itself relies on
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A load balancer constantly checks whether each backend server is genuinely alive. A TCP health check simply attempts a connection to the server's port, fastest of the three, but only confirms the port is open, not that the actual application behind it is working correctly. An HTTP health check sends a real request, commonly to a dedicated /health endpoint, and expects a 200 response, confirming the application itself is genuinely responding. A deep health check goes further still, verifying the server's own critical dependencies, its database connection, its cache, even disk space, catching a degraded state before it becomes a full outage.

> **[DIAGRAM 01.7 — Exact Placement: Inside "5. Health Checks"]**
> - **Visual Concept / Caption:** A failed check removes a server from rotation immediately, and a later passing check brings it right back in, entirely automatically
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

If a server fails a health check, the load balancer stops sending it traffic immediately. When it recovers and starts passing checks again, it is added back into rotation automatically, with no manual intervention needed at all.

Choosing how aggressively to check matters too, checking too infrequently means a genuinely failed server keeps receiving real user traffic for longer than necessary, while checking too aggressively adds its own constant background load to every single server, purely to answer health probes rather than genuine user requests.

## 6. Sticky Sessions

> **[DIAGRAM 01.8 — Exact Placement: Inside "6. Sticky Sessions"]**
> - **Visual Concept / Caption:** A user's session data stored only in one server's own memory becomes invisible the moment a different server handles their next request
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

By default, any request can go to any server. But if a user's session is stored in one specific server's own memory, rather than somewhere shared, that user needs to keep hitting that exact same server, otherwise their session appears to simply vanish, and they get logged out or unauthorized unexpectedly.

> Sticky sessions are really a symptom of a stateful backend, session data tied to one specific server instance. This is exactly what breaks clean load balancing, since requests for that one user must keep returning to the same instance.

> **[DIAGRAM 01.9 — Exact Placement: Inside "6. Sticky Sessions"]**
> - **Visual Concept / Caption:** Moving session data into a shared store removes the constraint entirely, letting any server legitimately handle any request
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The real fix is moving session data out of individual servers entirely, into a shared store like Redis that every server can read from. Once that is done, genuinely any server can handle any request, restoring full, unconstrained load balancing and clean failover, sticky session configuration becomes unnecessary.

An increasingly common alternative avoids a shared store entirely, encoding session data directly into a signed token, a JWT, that the client itself carries on every request. Any server can then verify and read that token without needing to look anything up anywhere at all, genuinely stateless in the fullest sense.

The example below simulates exactly the health-check-driven behavior described earlier: a pool of servers where one is deliberately marked unhealthy partway through, correctly skipped by every subsequent round robin assignment, and then correctly included again the moment it is marked healthy once more.

```
import
java
.
util
.
*
;
public
class
Main
{
public
static
void
main
(
String
[
]
args
)
{
ServerPool
pool
=
new
ServerPool
(
Arrays
.
asList
(
"A"
,
"B"
,
"C"
)
)
;
for
(
int
i
=
1
;
i
<=
3
;
i
++
)
{
System
.
out
.
println
(
"Request "
+
i
+
" -> "
+
pool
.
nextServer
(
)
)
;
}
pool
.
markUnhealthy
(
"B"
)
;
System
.
out
.
println
(
"Server B failed its health check, marked unhealthy"
)
;
for
(
int
i
=
4
;
i
<=
6
;
i
++
)
{
System
.
out
.
println
(
"Request "
+
i
+
" -> "
+
pool
.
nextServer
(
)
)
;
}
pool
.
markHealthy
(
"B"
)
;
System
.
out
.
println
(
"Server B recovered, marked healthy again"
)
;
for
(
int
i
=
7
;
i
<=
9
;
i
++
)
{
System
.
out
.
println
(
"Request "
+
i
+
" -> "
+
pool
.
nextServer
(
)
)
;
}
}
}
// A server pool that only ever routes to healthy servers, skipping any server
// currently failing its health check and resuming it automatically once it recovers.
class
ServerPool
{
private
final
List
<
String
>
servers
;
private
final
Map
<
String
,
Boolean
>
healthy
=
new
HashMap
<
>
(
)
;
private
int
currentIndex
=
0
;
ServerPool
(
List
<
String
>
servers
)
{
this
.
servers
=
servers
;
for
(
String
server
:
servers
)
healthy
.
put
(
server
,
true
)
;
}
void
markUnhealthy
(
String
server
)
{
healthy
.
put
(
server
,
false
)
;
}
void
markHealthy
(
String
server
)
{
healthy
.
put
(
server
,
true
)
;
}
String
nextServer
(
)
{
for
(
int
attempts
=
0
;
attempts
<
servers
.
size
(
)
;
attempts
++
)
{
String
candidate
=
servers
.
get
(
currentIndex
)
;
currentIndex
=
(
currentIndex
+
1
)
%
servers
.
size
(
)
;
if
(
healthy
.
get
(
candidate
)
)
{
return
candidate
;
}
}
return
"NO HEALTHY SERVERS"
;
}
}
```

## 7. Types of Load Balancers

> **[DIAGRAM 01.10 — Exact Placement: Inside "7. Types of Load Balancers"]**
> - **Visual Concept / Caption:** Four broad categories, differing mainly in where they run and how much you manage yourself
> - **Recommended Neo-Brutalist SVG Layout:** Highest-Random-Weight (HRW) scoring diagram showing a key hashed with every candidate node (`hash(key, node)`) into score bars, with the highest-scoring node highlighted as winner and minimal movement on node removal.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

| Type | Examples | Notes |
| --- | --- | --- |
| Hardware | F5 BIG-IP, Citrix ADC | Dedicated physical appliances, high performance, high cost |
| Software | Nginx, HAProxy, Envoy | Runs on ordinary servers, flexible and widely used |
| Cloud managed | AWS Application Load Balancer, AWS Network Load Balancer, Google Cloud Load Balancing | Fully managed by the cloud provider, scales automatically |
| DNS based | Amazon Route 53, Cloudflare | Distributes traffic by returning different IPs to different clients |

Hardware load balancers were once the default choice for large enterprises, offering strong, predictable performance but requiring real physical installation and meaningful upfront cost. Software load balancers shifted that same capability onto ordinary commodity servers, trading a little raw performance for enormous flexibility and far lower cost, which is exactly why they became the dominant choice for most modern systems.

Cloud managed load balancers remove infrastructure management entirely, the provider handles scaling, patching, and redundancy on your behalf, at the cost of being tied to that specific cloud provider's own ecosystem. DNS based load balancing, covered in depth in its own dedicated topic later in this module, works differently still, distributing load by literally answering the same domain name lookup with different IP addresses to different clients.

## 8. Load Balancers in a Real Architecture

> **[DIAGRAM 01.11 — Exact Placement: Inside "8. Load Balancers in a Real Architecture"]**
> - **Visual Concept / Caption:** Large systems commonly layer load balancers, one global entry point routing to independently scaled subsystems below it
> - **Recommended Neo-Brutalist SVG Layout:** Two-tier hierarchy diagram: Global Load Balancer (GSLB/DNS/Anycast) at top routing across Region A & Region B dashed boundaries, each containing its own Regional LB and server pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

In a system design interview, the moment a design has more than one server, a load balancer belongs in front of them. Larger systems commonly use several layers of load balancing at once. A global Layer 7 load balancer serves as the system's entry point, inspecting the request path and splitting traffic, requests starting with /api/ go to an API load balancer, which itself distributes traffic across multiple API servers, while requests starting with /static/ go to a separate static load balancer routing to CDN nodes serving images, CSS, and JavaScript.

> One Layer 7 load balancer at the top intelligently routes traffic to different subsystems, API versus static content, and each subsystem then has its own load balancer scaling independently underneath it. This separation improves performance, scalability, and overall system organization all at once.

## 9. TLS Termination at the Load Balancer

> **[DIAGRAM 01.12 — Exact Placement: Inside "9. TLS Termination at the Load Balancer"]**
> - **Visual Concept / Caption:** The load balancer holds the certificate and decrypts traffic, letting backend servers run plain HTTP internally
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Just like a reverse proxy, a load balancer commonly holds the TLS certificate itself, decrypting incoming HTTPS traffic and forwarding plain HTTP to backend servers internally. This means exactly one certificate to manage and renew, and the CPU cost of encryption handled once, centrally, rather than repeated on every individual backend server.

This exact mechanism is covered in full depth in the TLS Handshake topic, the load balancer here simply plays the same server role that any TLS-terminating endpoint plays.

## 10. Connection Draining

> **[DIAGRAM 01.13 — Exact Placement: Inside "10. Connection Draining"]**
> - **Visual Concept / Caption:** A server being taken down finishes its existing in-flight work first, rather than abruptly cutting active users off mid-request
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

When a server needs to be taken out of rotation, for a deployment, a scale-down, or planned maintenance, abruptly cutting it off mid-request would break whatever that server was actively handling. Connection draining instead stops sending it any new requests immediately, while letting its existing in-flight requests finish naturally, only removing it from the pool entirely once those are done.

Without this, a rolling deployment across a fleet of servers would visibly interrupt some fraction of real user requests every single time, exactly the kind of avoidable disruption connection draining exists to prevent.

## 11. Rate Limiting at the Load Balancer

> **[DIAGRAM 01.14 — Exact Placement: Inside "11. Rate Limiting at the Load Balancer"]**
> - **Visual Concept / Caption:** Excess requests from one client are rejected right at the edge, before ever reaching a backend server at all
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Many load balancers can enforce per-client rate limits directly, rejecting requests beyond an allowed threshold before they ever reach a backend server at all. This protects backend capacity from a single misbehaving or abusive client without that client's excess traffic ever costing the application layer anything.

Enforcing this right at the load balancer, rather than deeper inside application code, means a single misbehaving client is stopped before it ever spends a single CPU cycle of actual backend capacity at all.

## 12. A Brief Note on Global Load Balancing

> **[DIAGRAM 01.15 — Exact Placement: Inside "12. A Brief Note on Global Load Balancing"]**
> - **Visual Concept / Caption:** Directing each request to its nearest regional deployment cuts latency and spreads load geographically
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Everything covered so far load balances within a single location. Real global systems also load balance across entire regions, routing a request from anywhere in the world to whichever regional deployment is actually closest to it. This involves DNS-based routing and anycast, both covered in their own dedicated topics later in this module, alongside a direct comparison between global and regional load balancers specifically.

Everything this topic has covered so far still applies fully within each individual region, global load balancing simply adds one more layer deciding which region a request reaches in the first place.

## 13. A Common Mistake: Forgetting the Load Balancer Itself Needs Redundancy

> **[DIAGRAM 01.16 — Exact Placement: Inside "13. A Common Mistake: Forgetting the Load Balancer Itself Needs Redundancy"]**
> - **Visual Concept / Caption:** A single load balancer instance is itself a single point of failure for every server sitting behind it
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A load balancer solves the problem of any one backend server becoming a single point of failure, but a design that stops there quietly introduces a new one, the load balancer itself. If it runs as one single instance, its own failure takes down access to every healthy backend server behind it at once, regardless of how well distributed the actual traffic was.

This is a genuinely easy detail to overlook precisely because the load balancer is usually the component that FIXES availability problems elsewhere in a design, it is easy to forget it needs the exact same treatment applied to itself.

> **[DIAGRAM 01.17 — Exact Placement: Inside "13. A Common Mistake: Forgetting the Load Balancer Itself Needs Redundancy"]**
> - **Visual Concept / Caption:** Running multiple load balancer instances removes the load balancer's own single point of failure the same way it removed the backend server's
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Most managed cloud load balancing services already handle this transparently, one genuine reason many teams choose a cloud managed option specifically over running and redundantly maintaining their own software load balancer instances entirely by hand.

## Worked Example

A food delivery app's backend starts as a single server. As traffic grows, the team adds a Layer 7 load balancer in front of three identical API servers, using round robin since all three have equal capacity. They configure an HTTP health check against a dedicated /health endpoint, one that also confirms the database connection is genuinely alive, not just that the process itself is running.

They also enable connection draining for deployments, so pushing a new release no longer interrupts users mid-checkout, and run two load balancer instances behind a cloud provider's own managed service, specifically so the load balancer itself is never the single point of failure for the entire system.

Session data, previously stored in each server's own memory, is moved into a shared Redis instance specifically so any of the three servers can handle any request. When traffic later grows enough to need path-based routing for a newly split-out payments service, the same load balancer is extended to route /api/payments to its own separate, independently scaled pool, without touching how the existing user and order traffic is handled at all.

## Common Mistakes

- Running a single load balancer instance with no redundancy of its own, quietly reintroducing the exact single point of failure the load balancer was meant to remove
- Relying only on a TCP health check when an HTTP or deep health check would have caught a genuinely broken application dependency far earlier
- Storing session data in individual server memory and reaching for sticky sessions instead of the more robust fix of a shared session store
- Choosing Layer 4 for a scenario that genuinely needs path-based or host-based routing, when only Layer 7 can actually see enough of the request to make that decision

## Practice

Design a two-layer load balancing setup for a system with a public API and a separately hosted admin dashboard, both under the same parent domain, deciding whether path-based or host-based routing fits better, and justify the choice.

Then explain, in your own words, exactly what happens to an in-flight request if the specific server handling it fails a health check mid-request, versus what happens to a brand new request arriving right after that same failure.

Finally, list every place in a real production deployment where a single instance of something could quietly become a new single point of failure, the load balancer itself, the health check mechanism, and anything else you can identify.

## Key Takeaway

A load balancer distributes incoming traffic across multiple servers, continuously health checks them, and automatically routes around anything unhealthy, turning a single fragile server into a resilient pool. Layer 4 load balancing is fast but blind to request content, Layer 7 is slower but can route by path or host, exactly what makes API gateways and microservices architectures possible. Sticky sessions are a sign of a stateful backend, best solved by moving session data into a shared store rather than pinning users to one server, and the load balancer itself needs the same redundancy it provides to everything behind it, since a single load balancer instance is just as much a single point of failure as a single backend server ever was.

Everything covered here, algorithms, health checks, TLS termination, connection draining, rate limiting, is a piece of the same underlying goal: making a pool of individually fallible servers behave, from the outside, like one reliable, always-available system.

# Lesson 02: Hardware vs Software Load Balancers

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 3

The electricity board in Bhopal lets people pay their bills online. Its portal sits behind two large load balancer appliances that were bought seven years ago. They have never failed and the network team trusts them completely.

This year the board plans to move the portal to the cloud. The vendor support contract for the old boxes is ending and the last due date rush pushed them close to their limit. The team now has to choose between buying newer appliances and running load balancers as software.

Both choices spread traffic across servers. They differ in cost and in how they grow and in who keeps them running.

> **[DIAGRAM 02.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** Hardware means a dedicated appliance with fixed capacity while software runs on ordinary servers and grows by adding instances
> - **Recommended Neo-Brutalist SVG Layout:** Side-by-side 2-panel Neo-Brutalist comparison diagram contrasting dedicated hardware appliances vs. commodity software LBs (or L4 transport vs. L7 HTTP path/header inspection).
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This topic compares hardware load balancers and software load balancers . It shows where each one still fits and how to size a software tier.

## 1. A Quick Recap

A load balancer sits in front of a group of servers and spreads incoming requests across them. It also stops sending traffic to servers that are unhealthy. The What are Load Balancers? topic covers the basics.

The job is the same in both kinds. The difference is what the load balancer is made of and how you buy and run it.

A big railway station can build a permanent ticket hall with fixed counters and heavy machines. It handles huge crowds but adding a counter means construction work.

A fair ground instead sets up tables and laptops for ticket sales. On a busy day it adds more tables in an hour and packs them away when the crowd leaves.

Hardware is the permanent hall. Software is the tables and laptops that you can add or remove at will.

## 2. What Happens Inside a Load Balancer

Before comparing the two kinds it helps to know what any load balancer does with each connection. Both kinds do the same work. They differ in what does the work.

1. Accept the connection: the client connects to the load balancer's address and not to a server.
2. Terminate TLS if needed: the load balancer decrypts HTTPS so it can read the request.
3. Pick a server: it applies an algorithm such as round robin or least connections over the healthy servers.
4. Forward the request: it sends the request to the chosen server often over a pooled connection.
5. Relay the response: it passes the answer back to the client and records metrics and logs.
6. Keep checking health: in the background it probes servers and removes the ones that fail.

### 2.1 Layer 4 and Layer 7

Load balancers work at one of two levels. A layer 4 balancer looks only at IP addresses and ports. It forwards whole TCP connections without reading what is inside them. It is very fast and works for any protocol.

A layer 7 balancer reads the HTTP request. It can route by URL path or header or cookie and it can retry a failed request on another server. That extra intelligence costs more CPU per request.

> **[DIAGRAM 02.2 — Exact Placement: Inside "2. What Happens Inside a Load Balancer"]**
> - **Visual Concept / Caption:** A layer 4 balancer sends traffic to any healthy server using only IP and port while a layer 7 balancer routes /api and /images to different server groups
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Both hardware and software products exist at both layers. Cloud providers also split them. AWS offers a Network Load Balancer at layer 4 and an Application Load Balancer at layer 7.

### 2.2 TLS Termination

Decrypting HTTPS is the most expensive thing a load balancer does. When the load balancer terminates TLS the app servers receive plain HTTP and do not spend CPU on encryption. Certificates are managed in one place.

Some industries require encryption all the way to the server. Then the load balancer decrypts to read the request and encrypts again before forwarding it. This is called re-encryption and it doubles the TLS work at the load balancer.

## 3. Hardware Load Balancers

A hardware load balancer is a physical appliance built only for this job. Vendors such as F5 and Citrix sell them. Inside they often have special chips that speed up encryption and packet handling.

### 3.1 Strengths

- High raw performance: dedicated chips handle huge numbers of connections and TLS handshakes per second.
- Predictable behaviour: the box does one job so its performance does not change with other workloads.
- Rich built in features: many models include a web application firewall and advanced traffic rules.
- Vendor support: a support contract gives one number to call when something breaks.

### 3.2 Weaknesses

- High cost: a large upfront price plus yearly support and licence fees.
- Fixed capacity: growing means buying and installing another appliance which takes weeks.
- Physical presence: the box must sit in a data center so it does not fit a pure cloud setup.
- Vendor lock in: configuration and skills are tied to one vendor.

Most hardware vendors now also sell virtual editions of their products that run as software. The line between the two worlds has become blurry.

## 4. Software Load Balancers

A software load balancer is a program running on ordinary servers or virtual machines or containers. Popular open source choices are NGINX and HAProxy and Envoy. Cloud providers run managed software load balancers for you.

| Software | Known For | Common Use |
| --- | --- | --- |
| NGINX | Web server and reverse proxy in one | Websites and APIs |
| HAProxy | Very fast and stable TCP and HTTP balancing | High traffic web tiers |
| Envoy | Built for service meshes and modern protocols | Microservices and gRPC |
| Cloud managed load balancers | No servers to manage | Apps running in one cloud |

### 4.1 Strengths

- Low cost: open source software on servers you already pay to run.
- Elastic: add or remove instances in minutes and automate it.
- Programmable: configuration lives in code and changes go through normal reviews and pipelines.
- Runs anywhere: on premises and in any cloud and on a laptop for testing.

### 4.2 Weaknesses

- You run it: patching and tuning and monitoring are your team's job unless you use a managed service.
- Shared hardware: on busy virtual machines performance can vary.
- Needs its own redundancy: you must run several instances and spread traffic across them.

### 4.3 How Software Load Balancers Stay Fast

NGINX and HAProxy and Envoy all use an event driven design. A small number of worker processes each run an event loop that juggles thousands of connections without blocking. Nothing waits idle while a slow client sends its request. This design is why a modest server can hold tens of thousands of open connections.

Performance is rarely the deciding factor any more. A single well tuned server running HAProxy or NGINX can serve well over 100,000 requests each second. Few products need more than a handful of such instances.

## 5. Side by Side

This summary helps in interviews and in real buying decisions.

| Factor | Hardware | Software |
| --- | --- | --- |
| Cost model | Large upfront price and support fees | Pay for servers or per use |
| Scaling | Buy another appliance | Add instances in minutes |
| Cloud friendly | Poor | Excellent |
| Performance per unit | Very high | High and grows by adding units |
| Configuration | Vendor console | Code and automation |
| Who maintains it | Vendor support and network team | Your team or the cloud provider |

### 5.1 Features Beyond Spreading Traffic

Modern load balancers do much more than pick a server. The table shows where each feature usually comes from.

| Feature | Hardware Appliances | Software and Cloud |
| --- | --- | --- |
| Web application firewall | Often built in as a paid module | ModSecurity or Coraza plugins or a managed WAF |
| Rate limiting | Built in | Built in to NGINX and HAProxy and Envoy |
| Response compression | Built in | Built in |
| Caching | Some models | NGINX can cache responses |
| Connection draining | Built in | Built in |
| Detailed request logs | Vendor format | Any format and shipped to any log system |
| Routing by path or header | Built in | Built in at layer 7 |

Algorithm choice is the same idea in both worlds. The Load Balancing Algorithms topic explains round robin and least connections and the rest.

## 6. A Worked Example

The Bhopal portal expects 20,000 requests per second on a normal due date and up to 80,000 when a deadline falls before a festival. The team tests one HAProxy instance and decides to plan for 10,000 per instance to keep healthy headroom.

1. Normal due date: 20,000 ÷ 10,000 = 2 instances carry the load. One spare covers a failure so the plan is 3. The team runs 4 to also cover maintenance.
2. Check the failure case: with one of the 4 instances down the other 3 give 30,000 per second which is above 20,000.
3. Festival deadline: 80,000 ÷ 10,000 = 8 instances carry the load. One spare makes 9.
4. Scaling time: new HAProxy instances start from a saved image in a few minutes so the tier grows the day before the deadline.
5. Hardware option: the same festival peak would need appliances big enough for 80,000 all year round even though that load lasts a few days.

> **[DIAGRAM 02.3 — Exact Placement: Inside "6. A Worked Example"]**
> - **Visual Concept / Caption:** Users reach four HAProxy instances through DNS or a cloud network load balancer and the instances forward to app servers
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Spreading traffic across the HAProxy instances is itself a balancing job. Teams use DNS records or a cloud network load balancer or anycast for that first hop.

| Day | Expected Load | Instances Needed | Instances Running |
| --- | --- | --- | --- |
| Normal due date | 20,000 per second | 2 plus 1 spare | 4 |
| Festival deadline | 80,000 per second | 8 plus 1 spare | 9 |
| Quiet day | 3,000 per second | 1 plus 1 spare | 2 |

## 7. Where Each One Fits Today

Software load balancers are the default for new systems. Hardware still has a place in some settings.

- Pick software or a managed cloud load balancer: for cloud native apps and microservices and any traffic that rises and falls a lot.
- Hardware can still make sense: in large on premises data centers of banks and telecom companies with steady huge traffic and strict rules about where equipment lives.
- Hybrid setups are common: a hardware or cloud load balancer at the edge and software proxies such as Envoy inside the system.

## 8. Running a Software Tier Well

Software load balancers are cheap to start and easy to get wrong. A few habits keep them boring in the best way.

- Config as code: keep every rule in a repository and deploy it through the same review and pipeline as application code.
- Automatic certificates: renew TLS certificates automatically with a service such as AWS Certificate Manager or Let's Encrypt. Expired certificates cause some of the most embarrassing outages.
- Reload without dropping connections: NGINX and HAProxy can load a new config while finishing requests on the old one. Test this before you rely on it.
- Watch the right numbers: requests per second and error rate and backend latency and open connections and TLS handshakes per second and CPU.
- Spread across zones: place instances in at least two availability zones so one zone outage leaves half the tier running.

## 9. Moving From Hardware to Software

Many companies with older data centers are making the move the Bhopal team faces. A careful migration avoids moving everything in one night.

1. Copy the behaviour: list every rule on the appliance such as routing and redirects and TLS settings and health checks.
2. Build the software tier in parallel: run HAProxy or a cloud load balancer next to the appliances with the same rules in code.
3. Shift a little traffic: send 5% of users to the new tier through DNS weights and compare errors and latency.
4. Increase step by step: move to 25% and then 50% and then all traffic while watching dashboards.
5. Keep a way back: leave the appliances running until the new tier survives a real peak.

## 10. Common Mistakes

These mistakes cause outages no matter which kind you choose.

- One load balancer only: a single instance or a single appliance becomes a single point of failure. The Load Balancer Failover topic covers the fix.
- Sizing for the average: plan for the peak and for one instance failing during the peak.
- Hand edited config: unreviewed manual changes to a production load balancer are a common cause of outages.
- Ignoring TLS cost: encryption uses the most CPU on software proxies so measure with real TLS traffic.

## 11. Questions Interviewers Ask

This topic usually comes up as a short follow up question. These answers keep it simple.

- Hardware or software for a new cloud system? Software or the cloud provider's managed load balancer because it scales with traffic and costs less.
- What is the difference between layer 4 and layer 7? The first only sees addresses and ports and moves whole connections. The second understands HTTP so it can route by path or header and retry requests.
- Where should TLS end? Usually at the load balancer to save app server CPU. Re-encrypt to the servers when rules require encryption everywhere.
- How many load balancer instances do you need? Enough for the peak plus at least one spare and never just one.
- When would you still pick hardware? Steady huge traffic in your own data center or strict rules about where equipment lives.

Choose the load balancer that matches how your traffic grows. Steady and huge traffic in your own data center can justify hardware. Everything else is better served by software that scales with a click.

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
| --- | --- |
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

# Lesson 03: Load Balancing Algorithms

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 13

Every load balancer needs to answer one question for each incoming request, which server gets this . The algorithm is the answer, and different algorithms make genuinely different trade-offs.

> **[DIAGRAM 03.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** One question, answered differently by every algorithm covered in this topic
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

> No single algorithm is best for every situation. The right choice depends on whether your servers are equal, how long requests actually take, whether session state matters, and how much overhead you can tolerate.

This topic builds directly on the earlier What are Load Balancers topic, which introduced these algorithms only briefly, here each one gets a genuine, worked-through explanation, including exactly when it is the right choice and when it quietly becomes the wrong one.

## 1. Round Robin

> **[DIAGRAM 03.2 — Exact Placement: Inside "1. Round Robin"]**
> - **Visual Concept / Caption:** Requests distributed to servers in a fixed circular order, needing no memory beyond a simple pointer
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The simplest algorithm. Requests are distributed to servers in a fixed circular order, server A, then B, then C, then back to A, needing no state beyond a pointer to the last server used. Each server gets an equal share of total requests.

Implementing it is genuinely as simple as it sounds, advancing an index by one and wrapping around with a modulo operation once it reaches the end of the server list.

> Problem: server A is handling a ten second video transcode. Server B just finished in five milliseconds. Round robin still sends the next request to server A anyway, entirely blind to the fact that it is currently buried.

Best when all servers have equal specs and requests are roughly uniform in duration, the default, sensible choice for most simple, stateless HTTP reads.

Its simplicity is also exactly its limitation, round robin has no way of knowing that server A happens to be in the middle of an unusually slow request right now, it simply continues the fixed rotation regardless.

## 2. Weighted Round Robin

> **[DIAGRAM 03.3 — Exact Placement: Inside "2. Weighted Round Robin"]**
> - **Visual Concept / Caption:** Traffic is split proportionally to each server's own configured capacity, not split evenly
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Round robin, but each server carries a weight proportional to its own capacity. A server with weight 5 handles roughly five times more requests than one with weight 1, weights set manually based on the servers' actual hardware. Nginx implements this directly, its own weight setting controls how much traffic a given server receives proportionally.

Best when servers genuinely have different hardware specs, a newer, faster server added to an older pool, common during a phased hardware upgrade where old and new machines coexist temporarily.

Weights are typically set once, based on a known, measured difference in capacity, and rarely need to change unless the underlying hardware pool itself changes, unlike least connections, which naturally adapts as live traffic patterns shift.

## 3. Least Connections

> **[DIAGRAM 03.4 — Exact Placement: Inside "3. Least Connections"]**
> - **Visual Concept / Caption:** Rather than counting past requests, this algorithm looks at how many connections are genuinely active right now
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Instead of counting total requests handled, this tracks active connections happening right now. Each new request goes to whichever server currently has the fewest open connections, adapting live to actual current load rather than a fixed rotation. Nginx's least_conn directive implements exactly this .

Best when request duration varies wildly, file uploads, video processing, complex database queries, any workload where some requests genuinely take ten times longer than others.

The trade-off is a small amount of extra bookkeeping, the load balancer has to track a live connection count per server and update it on every single request start and finish, a cost round robin never has to pay at all.

## 4. Weighted Least Connections

> **[DIAGRAM 03.5 — Exact Placement: Inside "4. Weighted Least Connections"]**
> - **Visual Concept / Caption:** Combining capacity and current load into one score picks the server that is both powerful and currently under-loaded
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Combines weighted round robin with least connections. Rather than picking the server with the fewest raw connections, it picks the one with the best connections-to-weight ratio, dividing each server's current connection count by its own configured weight and choosing the smallest result. This balances current load and raw capacity together, HAProxy uses this as one of its core algorithms.

Best when servers have different capacities and requests have variable duration at the same time, the most capable, least busy server wins overall.

A tie in this ratio, two servers scoring equally well, is resolved by whichever tie-breaking rule the implementation chooses, commonly the first matching server found, exactly the same convention used throughout the examples in this topic.

This algorithm genuinely represents the more sophisticated end of the simple, connection-count-based family, correctly accounting for the two most common reasons a naive round robin fails: unequal hardware and unequal request duration, at the same time.

## 5. IP Hash

> **[DIAGRAM 03.6 — Exact Placement: Inside "5. IP Hash"]**
> - **Visual Concept / Caption:** The exact same client IP always maps to the exact same server, with no session storage needed anywhere
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The client's IP address is hashed and reduced to a server index, deterministically. The same IP always maps to the same server, guaranteed, without any session cookie or sticky session configuration at all, useful specifically when server-side session state genuinely needs stickiness without moving sessions to a shared store.

> **[DIAGRAM 03.7 — Exact Placement: Inside "5. IP Hash"]**
> - **Visual Concept / Caption:** Adding or removing even one server reshuffles nearly every client's assignment at once, a genuinely disruptive side effect
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

> If a server goes down, every user hashed to it gets errors, and the overall distribution shifts unevenly. Adding or removing a server rehashes essentially everything, users bounce to entirely new servers all at once, exactly the problem consistent hashing exists to solve.

Best when server-side sessions genuinely exist and stickiness is needed without Redis, though the better long-term fix, covered in the previous topic, is usually moving sessions to a shared store and using least connections instead.

IP hash also has a subtler downside worth knowing, many users behind the same corporate network address translation, covered in the NAT and Firewalls topic, all share one public IP, and IP hash sends every one of them to the exact same server, potentially overloading it while others sit comparatively idle.

## 6. Consistent Hashing

> **[DIAGRAM 03.8 — Exact Placement: Inside "6. Consistent Hashing"]**
> - **Visual Concept / Caption:** Both servers and requests are placed on the same conceptual ring, with each request served by the first server found going clockwise
> - **Recommended Neo-Brutalist SVG Layout:** Highest-Random-Weight (HRW) scoring diagram showing a key hashed with every candidate node (`hash(key, node)`) into score bars, with the highest-scoring node highlighted as winner and minimal movement on node removal.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The smarter version of IP hash. Servers and requests are both placed on a virtual ring, and each request goes to the first server found clockwise from its own position on that ring.

> **[DIAGRAM 03.9 — Exact Placement: Inside "6. Consistent Hashing"]**
> - **Visual Concept / Caption:** Adding a new server moves only the small slice of requests that now fall closer to it, everything else stays exactly where it already was
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

> With plain hashing, adding or removing one server out of three reassigns essentially all requests. With consistent hashing, roughly only one over N of them move, the rest stay on their original server completely undisturbed. This matters enormously for cache-based systems specifically, since every request that stays put is one less cache miss during a scaling event.

Best when distributing across cache servers like Memcached or a Redis cluster, or any distributed database, where minimizing cache invalidation during node additions or removals is genuinely critical.

Real implementations rarely place just one point per server on the ring, they place many virtual points per server instead, spreading each server's own share of the ring more evenly and avoiding one unlucky server ending up responsible for a disproportionately large arc purely by chance.

This same underlying ring concept reappears throughout distributed systems well beyond load balancing itself, distributed caches and distributed databases alike lean on it specifically because minimizing disruption during scaling matters just as much for them as it does here.

## 7. Least Response Time

> **[DIAGRAM 03.10 — Exact Placement: Inside "7. Least Response Time"]**
> - **Visual Concept / Caption:** Combining current load with actual measured speed picks the server that is genuinely fastest right now, not just least busy
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Combines active connection count with a server's own average response time. The server with the lowest product of response time multiplied by active connections wins, genuinely the fastest, least loaded option, not just the one with fewer open connections.

This distinction matters concretely, a server with very few connections but a genuinely slow average response time, perhaps struggling with a resource issue of its own, is correctly avoided here, exactly the case plain least connections alone would miss entirely.

Best when latency is a hard requirement, financial trading systems, real-time bidding, live gaming, HAProxy calls this leastconn with latency tracking, and it is generally the most sophisticated of the algorithms covered here.

Tracking a live, continuously updated average response time per server adds real bookkeeping overhead, worth paying specifically when the cost of a slow response genuinely outweighs the cost of the extra tracking itself, not for every ordinary workload by default .

## 8. Power of Two Choices

> **[DIAGRAM 03.11 — Exact Placement: Inside "8. Power of Two Choices"]**
> - **Visual Concept / Caption:** Comparing just two randomly picked servers, rather than every server or none at all, gives nearly optimal balancing for almost no cost
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A genuinely clever insight from distributed systems research. Rather than checking every single server, expensive at scale, or picking one purely at random, dumb, this randomly picks exactly two servers and sends the request to whichever of those two currently has fewer connections.

This algorithm is a genuine highlight of the whole field precisely because it trades almost nothing, two quick comparisons instead of one, for an enormous, mathematically provable improvement in worst-case balance across the entire pool.

> Pure random choice can leave load meaningfully uneven, with maximum load growing roughly as log n over log log n. Comparing just two random choices dramatically improves this, to roughly log log n, near-optimal balancing for the cost of comparing only two servers instead of scanning the entire pool.

Used by Nginx's least_conn on large pools, Envoy's own default, and AWS load balancers, all rely on variants of this exact idea, valuable specifically once a pool grows into the hundreds of servers, where scanning every one for the true minimum becomes genuinely expensive.

The elegance here is genuinely surprising, doubling the number of random candidates checked, from one to two, produces a dramatically better mathematical guarantee, while checking three, four, or more candidates keeps improving the guarantee only marginally from that point on, which is exactly why two, not three or five, became the standard choice in real, production implementations.

The example below implements exactly the consistent hashing concept described earlier: placing servers on a ring, assigning a set of keys to whichever server sits next clockwise, then adding a new server and confirming only a small fraction of keys actually move, contrasted directly against plain modulo hashing, where changing the server count reshuffles nearly everything.

```
import
java
.
util
.
*
;
public
class
Main
{
static
final
long
MOD
=
1_000_000_007L
;
public
static
void
main
(
String
[
]
args
)
{
List
<
String
>
keys
=
new
ArrayList
<
>
(
)
;
for
(
int
i
=
1
;
i
<=
30
;
i
++
)
keys
.
add
(
"key"
+
i
)
;
ConsistentHashRing
ring
=
new
ConsistentHashRing
(
)
;
ring
.
addServer
(
"A"
)
;
ring
.
addServer
(
"B"
)
;
ring
.
addServer
(
"C"
)
;
Map
<
String
,
String
>
before
=
new
LinkedHashMap
<
>
(
)
;
for
(
String
key
:
keys
)
before
.
put
(
key
,
ring
.
getServer
(
key
)
)
;
ring
.
addServer
(
"D"
)
;
int
moved
=
0
;
for
(
String
key
:
keys
)
{
String
newServer
=
ring
.
getServer
(
key
)
;
if
(
!
newServer
.
equals
(
before
.
get
(
key
)
)
)
moved
++
;
}
System
.
out
.
println
(
"Consistent hashing: after adding server D, "
+
moved
+
" out of "
+
keys
.
size
(
)
+
" keys moved"
)
;
int
plainMoved
=
0
;
for
(
String
key
:
keys
)
{
long
h
=
djb2Hash
(
key
)
;
int
oldIndex
=
(
int
)
(
h
%
3
)
;
int
newIndex
=
(
int
)
(
h
%
4
)
;
if
(
oldIndex
!=
newIndex
)
plainMoved
++
;
}
System
.
out
.
println
(
"Plain modulo hashing: going from 3 to 4 servers, "
+
plainMoved
+
" out of "
+
keys
.
size
(
)
+
" keys moved"
)
;
}
static
long
djb2Hash
(
String
s
)
{
long
hash
=
5381
;
for
(
int
i
=
0
;
i
<
s
.
length
(
)
;
i
++
)
{
hash
=
(
(
hash
*
33
)
+
s
.
charAt
(
i
)
)
%
MOD
;
}
// Plain djb2 barely spreads strings that share a prefix and differ only in
// a trailing digit, like key1, key2, key3, so a finishing mix step (the
// same style murmur3 uses) is needed before the hash is fit onto the ring.
hash
^=
(
hash
>>>
15
)
;
hash
=
(
hash
*
2246822519L
)
&
0
xFFFFFFFFL
;
hash
^=
(
hash
>>>
13
)
;
hash
=
(
hash
*
3266489917L
)
&
0
xFFFFFFFFL
;
hash
^=
(
hash
>>>
16
)
;
return
hash
;
}
// A simplified consistent hashing ring: servers and keys share the same hash
// space, and each key is served by the first server found clockwise from it.
static
class
ConsistentHashRing
{
private
final
TreeMap
<
Long
,
String
>
ring
=
new
TreeMap
<
>
(
)
;
void
addServer
(
String
name
)
{
ring
.
put
(
djb2Hash
(
name
)
%
3600
,
name
)
;
}
String
getServer
(
String
key
)
{
long
position
=
djb2Hash
(
key
)
%
3600
;
Map
.
Entry
<
Long
,
String
>
entry
=
ring
.
ceilingEntry
(
position
)
;
if
(
entry
==
null
)
{
entry
=
ring
.
firstEntry
(
)
;
}
return
entry
.
getValue
(
)
;
}
}
}
```

## 9. Comparing All Algorithms at a Glance

| Algorithm | Adapts to Real-Time Load | Needs Extra State | Best Fit |
| --- | --- | --- | --- |
| Round robin | No | Just a pointer | Equal servers, uniform request duration |
| Weighted round robin | No | Configured weights | Servers with different capacities |
| Least connections | Yes | Live connection counts | Highly variable request duration |
| Weighted least connections | Yes | Weights plus connection counts | Different capacities and variable duration together |
| IP hash | No | None beyond the hash itself | Server-side sessions without a shared store |
| Consistent hashing | No | The ring itself | Cache and database clusters, minimal rebalancing |
| Least response time | Yes | Live response time tracking | Hard latency requirements |
| Power of two choices | Yes | Live connection counts | Very large server pools |

## 10. A Decision Framework

> **[DIAGRAM 03.12 — Exact Placement: Inside "10. A Decision Framework"]**
> - **Visual Concept / Caption:** Two honest questions about your own servers and requests narrow the choice down considerably before anything else needs to be considered
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Two questions cut through most of the decision immediately: do your servers actually have different capacities, and does request duration genuinely vary. If both are true, weighted least connections. If only capacity differs, weighted round robin. If only duration varies, least connections. If neither is true, plain round robin is entirely sufficient, and reaching for anything more sophisticated adds complexity without adding real benefit.

IP hash, consistent hashing, least response time, and power of two choices sit outside this basic framework entirely, each answering a more specific need, session stickiness, cache-cluster stability, hard latency requirements, or very large pools, layered on top of whichever base algorithm the two questions above already pointed toward.

## 11. A Common Mistake: Round Robin With Variable Request Duration

> **[DIAGRAM 03.13 — Exact Placement: Inside "11. A Common Mistake: Round Robin With Variable Request Duration"]**
> - **Visual Concept / Caption:** Round robin has no awareness at all of how busy a server currently is, only whose turn it is next
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A frequent mistake is defaulting to round robin for a workload where request duration genuinely varies a lot, some quick reads, some heavy report generation. Round robin has no concept of how busy a server actually is right now, it simply continues its fixed rotation, cheerfully sending the next request to a server already buried in a slow task while a genuinely free server sits idle.

The fix here costs almost nothing, switching to least connections requires no new infrastructure, just a different, already-available algorithm setting, making this one of the cheapest, highest-leverage changes a struggling system can make.

## 12. A Common Mistake: Plain IP Hash for a Cache Cluster

Using plain IP hash, or an equivalent simple modulo scheme, to distribute keys across a cache cluster is a common but costly mistake. Every time the cluster scales up or down, nearly every key's assignment changes at once, causing a massive, avoidable wave of cache misses right when the system is already under the pressure of a scaling event. Consistent hashing exists specifically to prevent this .

This mistake is especially easy to make precisely because plain modulo hashing works perfectly well right up until the very first scaling event, giving no warning signal at all that a much more disruptive failure mode is waiting for the first time the cluster actually needs to grow or shrink.

## Worked Example

A team runs a Redis cache cluster behind a load balancer using plain modulo hashing across three nodes. Adding a fourth node during a traffic spike accidentally causes a massive wave of cache misses, since nearly every key's node assignment just changed, hitting the origin database hard at the exact moment it could least afford it.

The same team, separately, runs a fleet of API servers with genuinely identical hardware and roughly uniform request duration, and deliberately keeps plain round robin there, resisting the temptation to add unnecessary sophistication where the two decision questions from earlier both clearly point toward the simplest option.

Switching to consistent hashing fixes this permanently, the next time a node is added, only the small slice of keys genuinely closest to that new node on the ring actually move, every other key continues being served from cache exactly as before, with no disruptive wave of misses at all.

This exact scenario, and its fix, is precisely what the code demonstration earlier in this topic verified concretely: a genuinely small number of keys moving under consistent hashing, contrasted directly against nearly all of them moving under plain modulo hashing given the exact same change in server count.

## Common Mistakes

- Defaulting to round robin for a workload where request duration genuinely varies a great deal, rather than reaching for least connections
- Using plain IP hash or simple modulo hashing across a cache cluster, causing a massive rebalancing wave every time the cluster scales
- Assuming weighted algorithms are only useful during a temporary hardware migration, when they remain the right permanent choice for any pool with genuinely mixed server capacities
- Reaching for the most sophisticated algorithm, like least response time, everywhere by default, when a much simpler algorithm would have been entirely sufficient and easier to reason about
- Placing only a single point per server on a consistent hashing ring, letting one unlucky server end up responsible for a disproportionately large, unbalanced share of the ring purely by chance

## Practice

For each of the following, choose the single best fitting algorithm and justify it in one sentence: a stateless API where every request takes roughly the same time, a video transcoding service where jobs vary from seconds to minutes, a Redis cluster expected to scale up and down regularly, and a real-time bidding system where every millisecond of latency matters.

Then trace through a small consistent hashing ring with four servers and eight keys by hand, add a fifth server, and count exactly how many keys actually moved.

Finally, work through the decision framework from earlier in this topic on your own current system, or a hypothetical one, and check whether the algorithm it actually uses today matches what those two questions would have recommended.

## Key Takeaway

Every load balancing algorithm answers the same question, which server gets this request, but each one optimizes for something different. Round robin and weighted round robin are simple and fast but blind to real-time load. Least connections and weighted least connections adapt to genuinely variable request duration. IP hash gives cheap stickiness but rebalances badly, exactly the problem consistent hashing solves for cache and database clusters. Least response time and power of two choices are the most sophisticated options, worth their added complexity specifically when latency is critical or the server pool is genuinely large. Choosing correctly starts with being honest about whether your servers are equal, whether requests take similar time, and whether minimizing rebalancing disruption actually matters for your workload.

None of these algorithms is a permanent, unchangeable choice either, as a system's own traffic patterns and server pool genuinely evolve, revisiting this same decision framework periodically is worth doing, rather than assuming whatever was chosen at launch remains the right choice forever.

# Lesson 04: Health Checks (Active vs Passive)

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 3

A clothing marketplace in Surat runs a big sale every Diwali. Six app servers sit behind a load balancer. Two hours into the sale one server fills its disk with logs and starts answering every request with an error in 5 milliseconds.

The load balancer keeps sending traffic to it. Its health check only tests whether port 8080 accepts a connection and the port is still open. Worse still the load balancer sends new requests to the server with the fewest open connections. The broken server finishes requests fastest so it gets even more traffic.

For twenty minutes about one in four shoppers sees an error page until an engineer removes the server by hand. Better health checks would have caught it in seconds.

> **[DIAGRAM 04.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** A load balancer uses active probes and passive checks of real replies to decide whether to keep a server in rotation
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This topic explains active and passive health checks. It covers how to tune them and what a good health endpoint should check.

## 1. What Is a Health Check?

A health check is how a load balancer decides whether a server should receive traffic. Healthy servers stay in rotation. Unhealthy servers are taken out until they recover.

Without health checks a load balancer keeps sending a share of users to a dead or broken server. With good health checks a single bad server becomes almost invisible to users.

A class teacher calls out names every morning. A student who does not answer three days in a row is marked absent and gets no new homework until they come back to school.

The teacher also notices during lessons. A student who gets every answer wrong today may be unwell even though they said present in the morning.

The roll call is an active check. Watching performance during the lesson is a passive check. Good teachers use both.

## 2. Active Health Checks

In an active check the load balancer sends its own test request to every server at a fixed interval. The server's answer decides its state.

### 2.1 Kinds of Probes

| Probe | What It Tests | Misses |
| --- | --- | --- |
| TCP connect | The port accepts a connection | Apps that are up but broken |
| HTTP GET /health | The app answers with 200 OK | Problems the endpoint does not check |
| gRPC health service | The service reports SERVING | Same as HTTP |
| Custom script | Anything you code | Can be slow or flaky |

A TCP check is what failed in Surat. The process was alive and the port was open but every real request failed. An HTTP check against a real endpoint is the minimum for web services.

### 2.2 The Settings That Matter

- Interval: how often a probe is sent such as every 10 seconds.
- Timeout: how long to wait for an answer such as 2 seconds.
- Unhealthy threshold: how many failures in a row mark a server down such as 3.
- Healthy threshold: how many successes in a row bring it back such as 2.

Thresholds stop one dropped probe from removing a good server. They also stop a flapping server from bouncing in and out of rotation.

### 2.3 Tuning the Numbers

The settings decide how fast a broken server is removed and how often a healthy one is removed by mistake. A simple formula ties them together.

Worst case detection time ≈ interval × unhealthy threshold + timeout

| Interval | Unhealthy Threshold | Timeout | Worst Case Detection |
| --- | --- | --- | --- |
| 30 s | 3 | 5 s | About 95 s |
| 10 s | 3 | 2 s | About 32 s |
| 5 s | 2 | 2 s | About 12 s |
| 2 s | 2 | 1 s | About 5 s |

Faster settings catch problems sooner but send more probe traffic and are more likely to remove a server during a short hiccup. Most teams pick something in the middle and rely on passive checks for the fastest reaction.

## 3. Passive Health Checks

A passive check sends no extra traffic. The load balancer watches the real requests it is already forwarding. If a server returns too many errors or timeouts it is ejected for a short time.

Envoy calls this outlier detection . By default it ejects a server after 5 server errors in a row and keeps it out for 30 seconds at first. The time grows if the server keeps failing. NGINX has a simpler form through its max_fails and fail_timeout settings.

### 3.1 Active and Passive Compared

| Factor | Active | Passive |
| --- | --- | --- |
| Extra traffic | Yes from probes | None |
| Speed of detection | Interval × threshold | Within a few failed requests |
| Works with no traffic | Yes | No |
| Sees real user errors | Only what /health covers | Yes |
| Brings servers back | Yes when probes pass | Needs a timer or an active probe |

Each one covers the gaps of the other. Passive checks react fast to real errors. Active checks find dead servers even when traffic is low and confirm when a server has recovered. Most production setups use both.

## 4. A Worked Example

Let us replay the Surat incident with better settings. Total traffic is 3,600 requests per second across 6 servers so each server gets about 600 per second. The active check probes /health every 10 seconds with a 2 second timeout and an unhealthy threshold of 3.

1. The disk fills right after a passing probe. The next probes go out 10 and 20 and 30 seconds later and each one fails.
2. Active only: the third failure marks the server down about 30 seconds after the problem began. At 600 requests per second about 18,000 requests fail in that window.
3. Passive added: 5 errors in a row arrive within about 10 milliseconds at that traffic rate. The server is ejected almost at once and only a handful of requests fail.
4. Disk cleared: passive ejection ends after 30 seconds. The active probe also passes twice in a row so the server returns to rotation.

> **[DIAGRAM 04.2 — Exact Placement: Inside "4. A Worked Example"]**
> - **Visual Concept / Caption:** With only active checks the server is removed after about 30 seconds while a passive check removes it in under 1 second
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

| Setup | Time to Remove the Server | Failed Requests |
| --- | --- | --- |
| TCP check only | Never until a human acts | Hundreds of thousands |
| HTTP active check | About 30 seconds | About 18,000 |
| HTTP active and passive | Under 1 second | A handful |

## 5. What a Health Endpoint Should Check

Writing /health looks trivial. Choosing what it checks is the hard part.

### 5.1 Shallow and Deep Checks

A shallow check answers 200 if the process can serve requests. A deep check also tests the database and cache and other dependencies.

Deep checks sound safer but carry a big risk. If the shared database slows down every server fails its deep check at the same moment. The load balancer removes all of them and a partial slowdown becomes a full outage.

- Check what the server itself owns: its disk space and thread pools and ability to answer.
- Report dependencies separately: expose them on a detailed status page for dashboards instead of failing the health check.
- Keep it fast and cheap: health endpoints are called constantly so they must not run heavy queries.

### 5.2 When Everything Looks Unhealthy

Good load balancers protect against removing every server. The AWS Application Load Balancer sends traffic to all targets if all of them fail their checks. Envoy has a panic threshold that ignores health status when too few hosts look healthy. Serving some requests beats serving none.

### 5.3 Liveness and Readiness

Kubernetes splits health into separate probes because they lead to different actions.

| Probe | Question | Action When It Fails |
| --- | --- | --- |
| Liveness | Is the process stuck? | Restart the container |
| Readiness | Can it take traffic right now? | Stop sending traffic but do not restart |
| Startup | Has a slow app finished starting? | Hold other probes until it has |

> **[DIAGRAM 04.3 — Exact Placement: Inside "5. What a Health Endpoint Should Check"]**
> - **Visual Concept / Caption:** After the startup probe passes the readiness probe controls traffic and the liveness probe controls restarts
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A server that is warming its cache should fail readiness but pass liveness. Restarting it would only make the warm up start again.

### 5.4 Designing the Endpoint

A few conventions make health endpoints safe and useful.

- Separate paths: use /health/live for liveness and /health/ready for readiness so each probe asks the right question.
- Clear status codes: return 200 when healthy and 503 when not. Load balancers read the code and ignore the body.
- A small body: include the app version and the check results for humans but never secrets or internal addresses.
- No login needed: load balancers cannot log in so keep the endpoint open but limit it to the internal network if possible.
- Cheap answers: cache the result of slow internal checks for a few seconds so probes never pile up work.

## 6. Health Checks at Every Layer

Health is checked in many places in a real system. Each layer protects a different part.

| Layer | Who Checks | What It Protects |
| --- | --- | --- |
| DNS | A DNS service such as Route 53 | Sends users away from a whole failed region |
| Load balancer | The load balancer | Removes failed servers from a pool |
| Service mesh | Envoy sidecars | Ejects bad instances between services |
| Container platform | Kubernetes probes | Restarts stuck containers and holds back unready ones |
| Outside the system | Synthetic monitoring from other cities | Catches problems users would see |

The layers work together. A server failure is handled by the load balancer in seconds. A whole region failing is handled by DNS in minutes. A check from outside tells the team when users are affected even if every internal check looks green.

## 7. Health Checks During Deploys and Scaling

Health checks matter most when servers come and go on purpose. A careless deploy can cause errors even when every server is healthy.

1. Stop being ready first: when a server is about to shut down it starts failing its readiness check.
2. Wait for the load balancer to notice: after a few check intervals the load balancer stops sending new requests.
3. Drain the work in flight: the server finishes the requests it already has.
4. Then stop the process: only now does the old version exit.
5. Start new servers carefully: a new server joins the pool only after its readiness check passes.

Skipping the first two steps is a classic cause of 502 errors during every release. Kubernetes supports this flow with a pre stop hook that waits a few seconds before the container receives its stop signal. The Graceful Shutdown topic covers the details.

Autoscaling groups use health checks too. A server that fails them is terminated and replaced. New servers get a grace period so that slow startup is not mistaken for failure. A grace period that is too short creates a loop where servers are replaced before they ever finish starting.

## 8. Common Mistakes

Health checks fail in quiet ways that only show up during incidents.

- Checking only the port: a running process with a broken app passes and keeps receiving traffic.
- Deep checks on shared dependencies: one slow database removes every server at once.
- A threshold of 1: a single dropped probe removes a healthy server and causes flapping.
- Heavy health endpoints: probes from many load balancers add real load on the database.
- Using liveness for dependency checks: Kubernetes restarts healthy pods in a loop when the database is slow.

## 9. Questions Interviewers Ask

Health checks are a quick way to show that you think about failure in a design. These answers cover the usual questions.

- How does a load balancer know a server is down? Active probes to a health endpoint at a fixed interval plus passive checks of real responses.
- Why not check the database in the health endpoint? If the shared database slows down every server fails together and all of them get pulled out at once.
- How fast is a dead server detected? Roughly interval × threshold. With 10 seconds and 3 failures it is about 30 seconds and passive checks make it much faster.
- What is the difference between liveness and readiness? Liveness failure restarts the container. Readiness failure only stops traffic until it passes again.
- What if all servers fail their checks? Good load balancers fail open and keep sending traffic because serving some requests beats serving none.

A health check should answer one question honestly. Can this server handle a request right now? Anything shared by all servers belongs on a dashboard and not in the health check.

## 10. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
| --- | --- |
| Purpose | Keep traffic away from servers that cannot serve it |
| Active check | Probe /health at an interval with a timeout and thresholds |
| Passive check | Watch real responses and eject after errors in a row |
| Detection time | About interval × threshold plus timeout |
| Best practice | Use active and passive together |
| Shallow check | Only what the server itself owns |
| Deep check risk | One shared dependency can remove every server |
| Fail open | Keep serving when every check fails |
| Kubernetes | Startup and readiness and liveness probes |
| Endpoint | Separate live and ready paths and return 200 or 503 |

# Lesson 05: Sticky Sessions

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 3

A coaching institute in Jaipur runs online mock tests for 10,000 students every Sunday. The test portal keeps each student's answers in the memory of the server that handled their login. Five servers sit behind a load balancer.

On the first Sunday students kept seeing a session expired message. Each click could land on a different server and that server had never seen their answers. The team switched on sticky sessions so every student stayed on one server and the errors disappeared.

Three weeks later one server crashed in the middle of a test. Every student on that server lost all their answers at once. Sticky sessions had fixed the first problem and quietly created a bigger one.

> **[DIAGRAM 05.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** The load balancer reads a sticky cookie and always sends Asha to server 2 and Ravi to server 4
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This topic explains sticky sessions . It covers how they work and what they cost and why most modern systems avoid them.

## 1. What Are Sticky Sessions?

Sticky sessions mean the load balancer sends every request from the same user to the same backend server for a period of time. The feature is also called session affinity .

Normally a load balancer picks any healthy server for each request. With stickiness it remembers which server a user started on and keeps them there.

At some bank branches a customer is always sent to the same relationship manager. That manager remembers the customer's file and does not need to ask questions again.

It works well until the manager goes on leave. Then the customer waits or starts over with someone who knows nothing about the account.

Sticky sessions are the personal manager. Service feels smooth while that one person is available and falls apart when they are not.

## 2. Why Teams Use Them

Stickiness is almost always a workaround for state stored inside a server.

- Sessions in memory: login state or a shopping cart or test answers kept in a server's RAM.
- Older stateful apps: frameworks built in the days of a single server often assume the user returns to the same machine.
- Local caches: a user's data cached on one server is faster to serve from that same server.
- Multi step uploads: large files sent in parts that one server stitches together.

## 3. How Load Balancers Make Sessions Sticky

There are a few common methods. Each one identifies the user and maps them to a server.

| Method | How It Works | Main Risk |
| --- | --- | --- |
| Load balancer cookie | The balancer sets its own cookie that names the server | Cookie lasts longer than the server |
| Application cookie | The balancer follows the app's own session cookie | Needs the app and balancer to agree on the name |
| Source IP hash | The client IP decides the server | Many users behind one IP land on one server |
| Header or user ID hash | A hash of a header picks the server | Uneven spread if a few IDs are very busy |

Cookie based stickiness is the most common. The AWS Application Load Balancer and HAProxy and NGINX all support it. IP based stickiness is simple but breaks badly when users share one public IP or change networks on a phone.

### 3.1 Cookie Stickiness Step by Step

Here is what happens for one user with a load balancer cookie.

> **[DIAGRAM 05.2 — Exact Placement: Inside "3. How Load Balancers Make Sessions Sticky"]**
> - **Visual Concept / Caption:** Server 2 is chosen for the first request and a cookie keeps later requests from the same browser on server 2
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

1. The first request arrives with no sticky cookie so the load balancer picks a server the normal way.
2. On the way back it adds a cookie that names the chosen server in an encoded form.
3. Every later request carries the cookie so it reaches the same server.
4. The cookie expires after its duration such as one hour and the next request may land anywhere.
5. If the named server is unhealthy a new one is chosen and the cookie is rewritten. Any state on the old server is lost.

AWS offers two flavours. Duration based stickiness uses a cookie the load balancer generates. Application based stickiness follows a cookie your app sets so stickiness ends when your session ends.

## 4. The Problems

Stickiness solves the session problem by making servers special. Special servers cause trouble in every part of operations.

### 4.1 A Failed Server Takes Its Users With It

All session state on a crashed server is gone. Every user pinned to it is logged out or loses work. This is exactly what happened to the test portal.

### 4.2 Uneven Load

The load balancer can no longer move a busy user to a quiet server. A few heavy users or a large office behind one IP can overload a single server while others sit idle.

### 4.3 Scaling and Deploys Get Slow

A new server added by the autoscaler only gets new users. Existing users stay on the old servers so the new capacity helps slowly. Removing a server is worse because the team must wait for its sessions to end or log those users out. Rolling deploys face the same problem.

## 5. A Worked Example

Let us compare sticky sessions with a shared session store for the Jaipur test portal. There are 10,000 students spread across 5 servers so each server holds about 2,000 sessions.

1. Server 3 crashes with sticky sessions: the 2,000 students on it lose their answers. That is 20% of everyone taking the test.
2. The same crash with Redis: sessions live in Redis and not on server 3. The next click from each of those students goes to another server which reads their session. Nobody loses anything.
3. The cost of Redis: each request reads the session over the network. Inside one data center that adds roughly a millisecond.
4. IP hash trouble: a hostel of 800 students shares one public IP. With IP based stickiness all 800 land on one server. The other 9,200 students spread over all 5 servers at about 1,840 each so the hostel server carries about 2,640.
5. Scaling down after the test: with sticky cookies that last 30 minutes the team must wait or log people out. With Redis any server can be removed right away.

| Event | Sticky Sessions | Shared Session Store |
| --- | --- | --- |
| One server crashes | 2,000 students lose answers | No one loses answers |
| 800 students behind one IP | One server overloaded | Spread evenly |
| Remove a server | Wait or log users out | Remove at once |
| Extra latency | None | About 1 ms per request |

> **[DIAGRAM 05.3 — Exact Placement: Inside "5. A Worked Example"]**
> - **Visual Concept / Caption:** A load balancer without stickiness sends requests to four servers that all read sessions from Redis
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Moving the state out of the servers removes the reason for stickiness. The Stateful vs Stateless Architecture topic explains this pattern in depth.

## 6. The Alternatives in Detail

Removing stickiness means moving state out of the servers. There are three common places to put it.

| Approach | How It Works | Strengths | Weaknesses |
| --- | --- | --- | --- |
| Shared session store | Sessions live in Redis and every server reads them | Easy logout and small cookies | One more system to run and about 1 ms per read |
| Signed tokens such as JWT | The session data travels inside a signed token with each request | No server side storage at all | Hard to revoke and tokens grow large |
| Database sessions | Sessions stored in the main database | Simple when traffic is low | Adds load to the database on every request |

Many systems mix them. A short lived JWT proves who the user is while a Redis entry holds the cart and other changing data. The Session vs Token Based Authentication topic compares the login side in depth.

### 6.1 Designing a Shared Session Store

A Redis session store is simple but a few choices decide whether it is fast and safe.

| Choice | Good Default | Why |
| --- | --- | --- |
| Key | session: followed by a long random ID | Random IDs cannot be guessed |
| Expiry | 30 minutes refreshed on every request | Active users stay logged in and idle sessions clean themselves up |
| Size | A few kilobytes at most | Large sessions slow every request |
| High availability | Redis with a replica and automatic failover | A single Redis would log everyone out when it dies |
| Cookie | Holds only the session ID with Secure and HttpOnly | The data itself never travels to the browser |

Plan for the store failing too. If Redis is down users may be logged out but the site should still serve public pages. That keeps a session store outage from becoming a full outage.

### 6.2 Moving Away From Stickiness

1. Find every piece of state kept in server memory such as sessions and carts and upload progress.
2. Move each one to Redis or a token or the database.
3. Shorten the sticky cookie duration so users spread out faster.
4. Watch for errors as users land on servers that never saw them before.
5. Turn stickiness off once nothing breaks.

### 6.3 Measuring Imbalance

If you must keep stickiness for a while measure how uneven it makes the load. A simple number is the busiest server divided by the average.

In the Jaipur example the hostel server carried about 2,640 students while the average was 2,000. That is 2,640 ÷ 2,000 = 1.32 so the busiest server works about a third harder than average. Capacity must be planned for that busiest server and not for the average.

## 7. Stickiness in Kubernetes

Kubernetes offers stickiness in two places and both are worth knowing.

- Service session affinity: setting sessionAffinity to ClientIP sends traffic from one client IP to the same pod. The default timeout is 10,800 seconds which is three hours.
- Ingress cookie affinity: the NGINX ingress controller can add a cookie much like a cloud load balancer does.

Both carry the same risks as before. Pods are replaced often during deploys and scaling so stickiness in Kubernetes breaks even more often than with long lived servers.

## 8. When Stickiness Is Still Fine

Sticky sessions are not always wrong. They are a poor place to keep the only copy of important data.

- As a speed boost only: stickiness keeps a user's cache warm while the real session also lives in a shared store. Losing the server costs only a cache miss.
- Long lived connections: a WebSocket stays on one server by nature for its whole life. Reconnection logic still needs shared state.
- Legacy apps during a migration: stickiness can buy time while the team moves state out.
- Short affinity windows: a few minutes of stickiness for a multi step upload is reasonable.

## 9. Common Mistakes

These mistakes turn a small convenience into an outage.

- Keeping the only copy of state on the server: one crash loses user data.
- Using source IP stickiness for mobile apps: phones change IPs and many users share carrier IPs.
- Very long sticky cookies: users stay pinned to old servers for days after scaling or deploys.
- Forgetting stickiness during capacity planning: averages hide the overloaded server that holds the busiest users.

## 10. Questions Interviewers Ask

Interviewers often ask how a user stays logged in across many servers. A strong answer moves away from stickiness.

- What are sticky sessions? The load balancer sends every request from one user to the same server using a cookie or an IP hash.
- What goes wrong with them? A crash loses the sessions on that server and load becomes uneven and scaling and deploys slow down.
- How do you avoid them? Make servers stateless with sessions in Redis or in signed tokens.
- Is IP hashing a good way to stick users? Rarely. Offices and mobile carriers share one public address across many people and phones change addresses often.
- Are WebSockets sticky? Each connection stays on one server for its life. Reconnects can land anywhere so shared state is still needed.

Treat stickiness as a performance hint and never as the place where state lives. If losing a server loses user data the design is not finished.

## 11. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
| --- | --- |
| Definition | The load balancer pins a user to one server |
| Other name | Session affinity |
| Methods | Load balancer cookie or app cookie or IP hash or header hash |
| Main risk | A crash loses every session on that server |
| Other risks | Uneven load and slow scaling and slow deploys |
| IP hash trap | An office or carrier IP can pin hundreds of people to one machine |
| Better design | Stateless servers with sessions in Redis or tokens |
| Token trade off | No storage but hard to revoke |
| Fine uses | Cache warmth and short multi step uploads |
| WebSockets | Sticky per connection but reconnects need shared state |

# Lesson 06: Load Balancer Failover

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 3

A hospital chain in Kochi runs its appointment booking system on four app servers behind one NGINX load balancer. The app servers are spread across two racks so the team feels safe.

One morning at 9 am the cloud provider reboots the NGINX machine to apply a kernel patch. For six minutes nobody can book or cancel an appointment. All four app servers are healthy and idle the whole time.

The team protected the app servers and forgot the box in front of them. A load balancer meant to remove weak spots had become the weakest spot of all.

> **[DIAGRAM 06.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** Users reach a floating IP held by an active load balancer while a standby load balancer watches its heartbeat
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This topic explains load balancer failover . It covers the common patterns and how fast they switch and the traps that make failover fail.

## 1. Why the Load Balancer Needs a Backup

Every request passes through the load balancer. If it stops the whole service stops even when every server behind it is fine. The Single Point of Failure (SPOF) topic explains why one such component limits the availability of the whole system.

Load balancers fail for ordinary reasons. The machine is rebooted for patches. A bad config change is pushed. The rack loses power. A cloud zone has an outage. Each of these needs a plan.

A highway has eight lanes but they all pass through a single toll gate. When that gate jams every lane stops no matter how wide the road is.

A smart plaza keeps a second gate ready beside the first. If the first gate jams a guard opens the second one within seconds.

Load balancer failover is that second gate. The road behind it only matters if traffic can get through the front.

## 2. Active and Standby With a Floating IP

The classic setup uses two load balancers and one shared address called a floating IP or virtual IP. Clients always connect to that address.

- One active node: it owns the floating IP and handles all traffic.
- One standby node: it runs the same config and waits.
- Heartbeats: the active node sends a small message every second to say it is alive.
- Takeover: if the standby misses several heartbeats it claims the floating IP and tells the network about it.

On Linux this is usually done with keepalived which uses the VRRP protocol. When the standby takes over it sends a gratuitous ARP message so switches and routers send traffic for the floating IP to its network card.

### 2.1 How VRRP Decides Who Is Active

VRRP keeps the pair coordinated with a few simple rules.

- Priorities: each node has a priority number. The node with the highest priority that is alive becomes active.
- Advertisements: the active node sends a small advertisement every second to a special multicast address. The standby listens for them.
- Takeover: after about three missed advertisements the standby promotes itself.
- Preemption: when the original node comes back it can take the floating IP back because it has the higher priority. Some teams turn this off to avoid a second short interruption.
- Health scripts: keepalived can run a script that checks NGINX itself. If NGINX has crashed the node lowers its own priority so the standby takes over even though the machine is still up.

The health script matters a lot. Without it a node whose NGINX process died would keep the floating IP because the machine still sends advertisements. Traffic would then go to a box that cannot serve it.

## 3. Active and Active

In an active and active setup every load balancer handles traffic at the same time. Something in front spreads clients across them.

| Method in Front | How It Spreads Traffic | How Fast a Dead Node Is Skipped |
| --- | --- | --- |
| DNS with several addresses | Clients pick one of several IPs | Slow because clients cache DNS |
| Anycast and BGP routing | Routers send each client to a nearby node | Seconds once the route is withdrawn |
| Cloud network load balancer | A managed layer spreads connections | Seconds based on its health checks |

> **[DIAGRAM 06.2 — Exact Placement: Inside "3. Active and Active"]**
> - **Visual Concept / Caption:** Users reach two load balancers in two zones through anycast or DNS and each one runs below half its capacity
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Active and active uses all hardware all the time. It has one rule that teams often forget. If two nodes share the load and one fails the other must carry everything. So each node should run below 50% of its capacity in normal times. With three nodes each can run up to about 66% because the two survivors share the load of the third.

## 4. Failover With DNS

DNS can also switch traffic between sites. A DNS service checks the health of the main site and returns the address of a backup site when the main one fails. AWS Route 53 calls this failover routing.

The weak point is caching. Each answer carries a TTL that tells resolvers how long to keep it. Some resolvers and apps keep answers longer than the TTL. A low TTL such as 60 seconds helps but DNS failover usually takes minutes and not seconds.

Here is a rough timeline for DNS failover. A health checker that probes every 10 seconds and needs 3 failures notices a dead site in about 30 seconds. Resolvers holding the old answer keep sending users there until the 60 second TTL runs out. Some clients and resolvers hold answers even longer. So most users move within about 90 seconds and a few take several minutes.

DNS failover is still the standard tool for moving traffic between regions. The Global vs Regional Load Balancers topic explains how large systems combine it with anycast for faster switching.

## 5. Managed Cloud Load Balancers

Cloud load balancers such as the AWS Application Load Balancer are built from many nodes run by the provider. Failover inside them is the provider's job.

You still have one job. You must place the load balancer and the app servers in at least two availability zones. A load balancer in one zone fails with that zone no matter who manages it. The AWS Application Load Balancer requires subnets in at least two zones for this reason.

## 6. Choosing a Failover Design

Each pattern trades speed against cost and complexity. This table helps pick one.

| Design | Typical Failover Time | Hardware Used Normally | Complexity |
| --- | --- | --- | --- |
| Active and standby with a floating IP | A few seconds | Half sits idle | Low |
| Active and active behind anycast | Seconds | All in use | Medium to high |
| Active and active behind DNS | Minutes because of caching | All in use | Low |
| Managed cloud load balancer | Handled by the provider | Not your concern | Lowest |

A floating IP only works inside one network segment so it suits a single data center or one zone. Spreading across zones or regions needs DNS or anycast or a managed service.

## 7. A Worked Example

The Kochi team adds a second NGINX node and runs keepalived on both. The active node has priority 200 and the standby has priority 100. Heartbeats go out every 1 second.

1. 0 s: LB 1 sends a heartbeat as usual.
2. 0.5 s: the cloud provider reboots LB 1 for a patch.
3. 1 s and 2 s and 3 s: no heartbeats arrive at LB 2.
4. Timer math: VRRP waits 3 heartbeat intervals plus a skew of (256 − priority) ÷ 256 seconds. For priority 100 the skew is 156 ÷ 256 = about 0.6 s so the wait is about 3.6 s after the last heartbeat.
5. About 3.6 s: LB 2 takes the floating IP and sends a gratuitous ARP. New connections reach LB 2.
6. In flight requests: connections that were open on LB 1 are lost. Clients with sensible retries reconnect and succeed.

> **[DIAGRAM 06.3 — Exact Placement: Inside "7. A Worked Example"]**
> - **Visual Concept / Caption:** LB 1 crashes and after missing three heartbeats LB 2 announces that it owns the floating IP
> - **Recommended Neo-Brutalist SVG Layout:** High-availability LB pair diagram (LB Primary + LB Standby) connected by a dashed Heartbeat link, with a floating Virtual IP (VIP) migrating cleanly on primary failure.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

| Setup | Downtime During the Reboot | What Users Saw |
| --- | --- | --- |
| Single NGINX | About 6 minutes | Booking page down |
| Active and standby with keepalived | About 4 seconds | A few retried requests |
| Active and active across two zones | Seconds for a few users | Almost nothing |

## 8. What Happens to Open Connections

Failover moves new connections quickly. Connections that were open on the failed node are a separate question.

- Layer 7 balancers: open HTTP connections on the dead node are simply lost. Clients see an error and reconnect to the new node. Retries with idempotency keys make this harmless.
- Layer 4 balancers: a tool such as conntrackd can copy the table of open TCP connections to the standby. After failover existing connections keep working.
- TLS sessions: clients must complete a new handshake with the new node unless both share session ticket keys.
- Long lived connections: WebSockets and gRPC streams always break on failover so clients need reconnect logic with jitter.

## 9. Traps That Break Failover

Failover is only tested when something breaks. These problems often hide until that moment.

### 9.1 Split Brain

If the link between the two load balancers breaks while both are alive each one thinks the other is dead. Both claim the floating IP. Traffic bounces between them and connections drop.

Teams reduce the risk with a dedicated heartbeat network and unicast heartbeats and scripts that check real upstream health. The Split-Brain Problem topic covers this in detail.

### 9.2 Other Common Traps

- Both nodes in the same place: two load balancers in one rack or one zone fail together.
- Config drift: the standby has an old config so it fails the moment it takes over. Deploy config to both nodes from one source.
- An undersized standby: a smaller backup machine collapses under full traffic.
- Never tested: a failover that has not been practised often fails on the real day.
- Long DNS TTLs: a TTL of one day makes DNS failover nearly useless.

## 10. Testing and Monitoring the Pair

A backup that has never taken over is a guess. Test it and watch it.

1. Practise in staging: stop the active node and measure how long the standby takes to answer on the floating IP.
2. Practise in production: during a quiet hour run a planned failover and confirm users only see a few retried requests.
3. Alert on state changes: every time a node becomes active or standby the team should know.
4. Compare configs: check that both nodes run the same config version every day.
5. Watch capacity: confirm the standby could carry today's peak on its own.

## 11. Questions Interviewers Ask

When you draw a load balancer the interviewer may ask what happens if it fails. These answers cover the follow ups.

- Is the load balancer a single point of failure? Only if there is one. Run at least two in different zones or use a managed service that does this for you.
- How does active and standby failover work? Two nodes share a floating IP. The standby watches heartbeats and claims the IP within seconds when they stop.
- What load should each active node carry? With two nodes under 50% so one can take everything during a failure.
- Why is DNS failover slow? Resolvers and clients cache answers for the TTL and sometimes longer.
- What happens to requests in flight? They are usually lost and clients retry. Layer 4 setups can sync connection state to keep them.

A redundant system is only as available as its least redundant part. Give the load balancer the same protection you give the servers behind it and practise the failover on purpose.

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
| --- | --- |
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

# Lesson 07: DNS Load Balancing

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 16

## 1. DNS Load Balancing: A Different Layer Entirely

Most load balancers sit in the infrastructure between the client and the servers, watching live traffic and routing each request. DNS load balancing works completely differently: it acts before the request ever even leaves the client's machine, at the domain name resolution step, returning multiple possible IP addresses for one domain and letting the client pick one.

> **[DIAGRAM 07.1 — Exact Placement: Inside "1. DNS Load Balancing: A Different Layer Entirely"]**
> - **Visual Concept / Caption:** DNS load balancing operates a full step earlier than any application load balancer ever sees a request
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

## 2. How DNS Resolution Works

Before a browser can connect to api.algorithmxlr8.io, it needs an actual IP address, and that lookup is DNS resolution. DNS load balancing plugs directly into this flow to return different IPs to different clients.

> **[DIAGRAM 07.2 — Exact Placement: Inside "2. How DNS Resolution Works"]**
> - **Visual Concept / Caption:** Every layer in this chain is a chance to serve a cached answer or route the client to a different server entirely
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

- Browser cache: if the domain was resolved recently and the TTL hasn't expired, the browser reuses the cached IP with no DNS query at all
- Resolver: usually the ISP's DNS server or a public resolver like 8.8.8.8, which also checks its own cache before doing any real lookup
- Authoritative server: this is your actual DNS server, Route 53, Cloudflare DNS, or similar, and this is exactly where the load balancing logic lives, deciding which IP or IPs to hand back
- Response: the client connects directly to whichever IP it received, the DNS server is completely out of the picture from this point on

## 3. TTL: The Most Important DNS Concept

Every DNS record carries a TTL, time to live, measured in seconds. Once a client resolves an IP and caches it, that client won't ask again until the TTL expires. This single number is DNS load balancing's biggest limitation, changes never propagate instantly, only as fast as the TTL allows.

> **[DIAGRAM 07.3 — Exact Placement: Inside "3. TTL: The Most Important DNS Concept"]**
> - **Visual Concept / Caption:** TTL is a direct dial between cost and how quickly a change or failure actually reaches users
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

| TTL Setting | Effect |
| --- | --- |
| High (e.g. 3600s) | Clients cache the IP for a long time. If a server goes down, users keep hitting the dead IP until the TTL finally expires, slow failover |
| Low (e.g. 30s) | Clients refresh DNS frequently. If a server fails, a new IP is picked up quickly, fast failover |

## 4. DNS Record Types Relevant to Load Balancing

> **[DIAGRAM 07.4 — Exact Placement: Inside "4. DNS Record Types Relevant to Load Balancing"]**
> - **Visual Concept / Caption:** Which record type a domain uses shapes what load-balancing tricks are even possible for it
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

- A record: maps a domain directly to an IPv4 address, the simplest and most common building block for every strategy in this topic
- AAAA record: the same idea for IPv6 addresses, used identically to an A record wherever IPv6 is supported
- CNAME: points a domain to another domain name instead of an IP directly, useful for pointing a subdomain at a third-party service without hardcoding its IP
- ALIAS (or ANAME, provider-specific naming): behaves like a CNAME but is usable at the bare root domain, where a real CNAME is not legally allowed

> **[DIAGRAM 07.5 — Exact Placement: Inside "4. DNS Record Types Relevant to Load Balancing"]**
> - **Visual Concept / Caption:** The DNS specification forbids a CNAME at the root domain, which is exactly the gap ALIAS records were invented to close
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This last point matters more than it looks: the DNS specification does not allow a CNAME record at a domain's bare root, for example algorithmxlr8.io itself rather than www.algorithmxlr8.io, because the root also needs to carry other record types like MX for mail, which CNAME's rules forbid coexisting with. ALIAS-style records, offered by Route 53 and several other providers under their own names, exist specifically to let a root domain still point at a load-balanced target, like a CDN or another load balancer, without hardcoding a specific IP that could change.

## 5. Simple Round Robin DNS

The DNS server returns multiple A records for the same domain. Clients typically pick the first one in the list, and different clients receive the list in a different rotation order, so traffic naturally spreads across the available IPs. There is no health checking here at all, no intelligence, just multiple IPs in rotation.

> **[DIAGRAM 07.6 — Exact Placement: Inside "5. Simple Round Robin DNS"]**
> - **Visual Concept / Caption:** Round robin DNS keeps handing out a dead IP for as long as the TTL says clients should trust it
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example: Client 1 connects to 54.12.10.1, Client 2 connects to 54.12.10.2, Client 3 connects to 54.12.10.3, the DNS server simply rotates the order of the same three IPs in each response. If 54.12.10.2 goes down, DNS keeps returning it anyway, clients that resolve to that dead IP get errors until their TTL expires and they re-resolve to a different one.

## 6. Health Checks: How DNS Even Knows a Server Is Down

> **[DIAGRAM 07.7 — Exact Placement: Inside "6. Health Checks: How DNS Even Knows a Server Is Down"]**
> - **Visual Concept / Caption:** A DNS health check works the same way any other health check does, poll it, and stop trusting it if it stops answering correctly
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Every routing strategy that reacts to failure, failover routing from section 11, and the multi-value answer routing covered next, depends on the DNS provider actually knowing which endpoints are healthy. A health checker, run by the DNS provider itself, periodically polls each configured endpoint, typically expecting an HTTP 200 response within a set time limit, and marks an endpoint unhealthy after enough consecutive failures, excluding it from future answers until it recovers.

This is exactly the mechanism failover routing relies on to detect that a primary should be abandoned, and it is precisely what plain round robin DNS from section 5 is missing entirely, which is why round robin alone keeps returning a dead IP indefinitely.

## 7. Multi-Value Answer Routing: Fixing Round Robin's Blind Spot

> **[DIAGRAM 07.8 — Exact Placement: Inside "7. Multi-Value Answer Routing: Fixing Round Robin's Blind Spot"]**
> - **Visual Concept / Caption:** Combining rotation with real health checks turns plain round robin into something that actually reacts to a failure
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Multi-value answer routing is a distinct DNS routing policy that directly patches round robin DNS's biggest weakness. Instead of blindly rotating through every configured IP regardless of health, the DNS provider runs health checks against each one and returns only the healthy IPs, rotated, typically up to 8 per response.

This means a dead server configured behind multi-value answer routing stops appearing in DNS responses once its health check fails, clients simply never receive that IP anymore, rather than receiving it and having to fail and retry as plain round robin DNS would force them to do . It is not full load-based balancing the way an application load balancer provides, but it closes the specific, glaring gap section 5 identifies in the most basic approach.

## 8. Latency-Based Routing

The DNS server measures network latency between different regions or data centers and the client's resolver, then returns the IP of whichever server currently has the lowest latency for that specific client.

> **[DIAGRAM 07.9 — Exact Placement: Inside "8. Latency-Based Routing"]**
> - **Visual Concept / Caption:** The DNS server picks the genuinely fastest region for this specific client, not a fixed geographic assignment
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example: a Mumbai user's latency to us-east-1 measures 280ms, while their latency to ap-south-1 measures only 12ms, so DNS returns ap-south-1's IP, since it has the lower latency for that user right now. This directly improves user experience by routing to whichever region is actually fastest, not necessarily the nearest one geographically.

## 9. Geolocation Routing

Routes requests based on the physical location of the client's DNS resolver, not measured latency, physical location specifically. All Indian users can be routed to a Mumbai server, all EU users to Frankfurt, all US users to Virginia, regardless of which of those happens to be technically fastest for any individual user.

> **[DIAGRAM 07.10 — Exact Placement: Inside "9. Geolocation Routing"]**
> - **Visual Concept / Caption:** Geolocation routing is a fixed, deliberate assignment by region rather than a measurement of speed
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example: a user in India always goes to ap-south-1, even if another region happens to be genuinely faster for them at that moment. Use cases include GDPR and data residency requirements, legal restrictions or geo-blocking, and serving language or otherwise localized content specific to a region.

> **[DIAGRAM 07.11 — Exact Placement: Inside "9. Geolocation Routing"]**
> - **Visual Concept / Caption:** The two routing strategies solve genuinely different problems and are chosen for different reasons
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

| Routing Type | Decided By | Used For |
| --- | --- | --- |
| Geolocation Routing | Fixed region assignment | Compliance and control, for example data residency law |
| Latency-Based Routing | Real-time measured speed | Performance, always finding the genuinely fastest region |

## 10. Weighted Routing

Each DNS record is assigned a weight, and the DNS provider distributes traffic proportionally across them. A record with weight 80 receives roughly 80% of traffic, one with weight 20 receives roughly 20%. This is exactly how canary deployments and blue-green deployments can be implemented at the DNS level itself.

> **[DIAGRAM 07.12 — Exact Placement: Inside "10. Weighted Routing"]**
> - **Visual Concept / Caption:** Weighted routing turns a deployment rollout into a simple, adjustable traffic-split ratio
> - **Recommended Neo-Brutalist SVG Layout:** Traffic distribution diagram showing incoming requests hitting a Load Balancer box and fanning out to 3–4 backend servers with live connection counts, weights, or numbered turn arrows.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example: 90% of users go to Server v1 while 10% go to Server v2, useful for gradual rollouts like canary releases or A/B testing, where the weight can simply be dialed up over time as confidence in the new version grows.

## 11. Failover Routing

One server is designated primary, another secondary. DNS always returns the primary's IP under normal conditions. If the primary starts failing health checks, DNS automatically switches to returning the secondary's IP instead. This is disaster recovery, not everyday load balancing, traffic goes to the backup only once the primary is actually down.

> **[DIAGRAM 07.13 — Exact Placement: Inside "11. Failover Routing"]**
> - **Visual Concept / Caption:** DNS keeps returning the primary until health checks confirm it has actually failed, then switches automatically
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Normal operation: DNS returns the primary, for example 54.12.10.1. After roughly 30 seconds of consecutive health check failures, DNS begins returning the secondary instead, for example 54.12.10.2, until the primary recovers.

## 12. DNS Load Balancing vs Application Load Balancing

DNS load balancing and application load balancers, Nginx, AWS ALB, and similar, are not competing alternatives, they operate at genuinely different layers and are almost always used together in a real production system.

> **[DIAGRAM 07.14 — Exact Placement: Inside "12. DNS Load Balancing vs Application Load Balancing"]**
> - **Visual Concept / Caption:** DNS answers which region, an application load balancer answers which specific server within that region
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A typical production system uses both: DNS routes users to the right region first, and once inside that region, an application load balancer distributes the request across the individual servers actually running there.

## 13. How They Work Together: A Concrete Walkthrough

> **[DIAGRAM 07.15 — Exact Placement: Inside "13. How They Work Together: A Concrete Walkthrough"]**
> - **Visual Concept / Caption:** Five steps, spanning two entirely different load-balancing layers, for a single request
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

- Step 1, user request starts: the user hits the domain, for example api.algorithmxlr8.io, which goes first to Route 53, DNS, not directly to any server
- Step 2, Route 53 decides the region: Route 53 checks latency from the user's location to the available regions, choosing ap-south-1 if the user is closer to India, or us-east-1 if closer to the US, this is latency-based routing from section 8
- Step 3, DNS returns the ALB endpoint: Route 53 responds with the IP or endpoint of the nearest Application Load Balancer, and the client sends its actual request there
- Step 4, the ALB handles regional traffic: the selected ALB receives the request and distributes it across the servers within that region, Server 1, Server 2, and so on, using algorithms like round robin or least connections from the Load Balancing Algorithms topic
- Step 5, health checks and failover at both layers: if an entire region becomes slow or unreachable, Route 53 can redirect traffic to a different, healthy region; if a single server inside one region fails, the ALB alone handles that, routing around it without Route 53 ever needing to be involved

> **[DIAGRAM 07.16 — Exact Placement: Inside "13. How They Work Together: A Concrete Walkthrough"]**
> - **Visual Concept / Caption:** Failover happens at exactly the layer where the failure actually occurred, a whole region or just one server
> - **Recommended Neo-Brutalist SVG Layout:** High-availability LB pair diagram (LB Primary + LB Standby) connected by a dashed Heartbeat link, with a floating Virtual IP (VIP) migrating cleanly on primary failure.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

> Route 53 answers which region. The ALB answers which server. Neither layer needs to know how the other one makes its decision, and that separation is exactly what makes the combination powerful.

The example below implements four of the routing strategies from sections 5, 8, 10, and 11 directly: round robin cycling through a fixed IP list, weighted routing selecting proportionally to assigned weights, latency-based routing picking the genuinely fastest region, and failover routing switching to the secondary only once the primary is marked unhealthy.

```
import
java
.
util
.
*
;
public
class
Main
{
static
class
Record
{
String
ip
;
int
weight
;
int
latencyMs
;
boolean
healthy
;
Record
(
String
ip
,
int
weight
,
int
latencyMs
,
boolean
healthy
)
{
this
.
ip
=
ip
;
this
.
weight
=
weight
;
this
.
latencyMs
=
latencyMs
;
this
.
healthy
=
healthy
;
}
}
static
String
roundRobin
(
List
<
Record
>
records
,
int
requestIndex
)
{
return
records
.
get
(
requestIndex
%
records
.
size
(
)
)
.
ip
;
}
static
String
weighted
(
List
<
Record
>
records
,
int
roll
)
{
int
cumulative
=
0
;
for
(
Record
r
:
records
)
{
cumulative
+=
r
.
weight
;
if
(
roll
<
cumulative
)
return
r
.
ip
;
}
return
records
.
get
(
records
.
size
(
)
-
1
)
.
ip
;
}
static
String
latencyBased
(
List
<
Record
>
records
)
{
Record
best
=
records
.
get
(
0
)
;
for
(
Record
r
:
records
)
{
if
(
r
.
latencyMs
<
best
.
latencyMs
)
best
=
r
;
}
return
best
.
ip
;
}
static
String
failover
(
Record
primary
,
Record
secondary
)
{
return
primary
.
healthy
?
primary
.
ip
:
secondary
.
ip
;
}
public
static
void
main
(
String
[
]
args
)
{
List
<
Record
>
pool
=
Arrays
.
asList
(
new
Record
(
"54.12.10.1"
,
0
,
0
,
true
)
,
new
Record
(
"54.12.10.2"
,
0
,
0
,
true
)
,
new
Record
(
"54.12.10.3"
,
0
,
0
,
true
)
)
;
StringBuilder
rr
=
new
StringBuilder
(
)
;
for
(
int
i
=
0
;
i
<
6
;
i
++
)
rr
.
append
(
roundRobin
(
pool
,
i
)
)
.
append
(
i
<
5
?
", "
:
""
)
;
System
.
out
.
println
(
"Round robin over 6 requests: "
+
rr
)
;
List
<
Record
>
weightedPool
=
Arrays
.
asList
(
new
Record
(
"v1"
,
80
,
0
,
true
)
,
new
Record
(
"v2"
,
20
,
0
,
true
)
)
;
Map
<
String
,
Integer
>
counts
=
new
LinkedHashMap
<
>
(
)
;
counts
.
put
(
"v1"
,
0
)
;
counts
.
put
(
"v2"
,
0
)
;
for
(
int
roll
=
0
;
roll
<
100
;
roll
+=
10
)
{
String
chosen
=
weighted
(
weightedPool
,
roll
)
;
counts
.
put
(
chosen
,
counts
.
get
(
chosen
)
+
1
)
;
}
System
.
out
.
println
(
"Weighted routing over 10 sampled rolls: "
+
counts
)
;
List
<
Record
>
regions
=
Arrays
.
asList
(
new
Record
(
"us-east-1"
,
0
,
280
,
true
)
,
new
Record
(
"ap-south-1"
,
0
,
12
,
true
)
)
;
System
.
out
.
println
(
"Latency-based routing picks: "
+
latencyBased
(
regions
)
)
;
Record
primary
=
new
Record
(
"54.12.10.1"
,
0
,
0
,
true
)
;
Record
secondary
=
new
Record
(
"54.12.10.2"
,
0
,
0
,
true
)
;
System
.
out
.
println
(
"Failover while primary healthy: "
+
failover
(
primary
,
secondary
)
)
;
primary
.
healthy
=
false
;
System
.
out
.
println
(
"Failover after primary fails health checks: "
+
failover
(
primary
,
secondary
)
)
;
}
}
```

## Worked Example 1: A Global SaaS Rollout

A SaaS product serving customers across India, Europe, and the US uses Route 53 with latency-based routing across three regional deployments. A European customer's request first hits Route 53, which measures latency and returns eu-central-1's ALB endpoint, since it consistently beats both other regions for that customer. The ALB in that region then load-balances the request across its own pool of application servers using least connections.

During a new version's rollout, the team adds weighted routing within eu-central-1 specifically: 95% of traffic continues to the stable v1 deployment, 5% goes to the new v2 canary. TTL for these records is deliberately kept low, 60 seconds, specifically during the rollout window, so that if v2 needs to be pulled entirely, that change propagates to nearly all clients within a minute rather than sitting cached for an hour.

## Worked Example 2: A Small Startup's First DR Setup

A startup running a single-region deployment wants basic disaster recovery without the cost of full multi-region latency-based routing. They configure failover routing from section 11: a primary record pointing at their main region, and a secondary pointing at a minimal, low-cost standby deployment in a different region, with a health check polling the primary every 30 seconds.

Under normal operation, every client resolves to the primary. If the primary region suffers an extended outage, DNS begins returning the secondary's IP once the health check confirms enough consecutive failures, and the standby, though smaller and not meant for full production load, keeps the product minimally reachable while the primary is repaired. This is deliberately not multi-value answer routing from section 7, that would spread load across both regions during normal operation, here the standby should never receive production traffic except during a genuine failure.

## Common Mistakes

- Relying on round robin DNS alone for a production system that genuinely needs health-aware failover, since round robin DNS has no health checking whatsoever
- Setting a high TTL on records that need to support fast failover, then being surprised recovery takes as long as the TTL itself
- Confusing geolocation routing with latency-based routing, and using a fixed regional assignment when the actual goal was finding the fastest region dynamically
- Treating DNS load balancing and an application load balancer as competing choices instead of complementary layers that solve different problems
- Reaching for a CNAME at a domain's bare root and discovering the DNS specification forbids it, instead of using an ALIAS-style record from the start
- Confusing multi-value answer routing with failover routing, one spreads load across several healthy endpoints at once, the other reserves a standby for use only during an actual outage

## Practice

A global video platform needs to route EU users to Frankfurt specifically for GDPR compliance, regardless of whether another region might be technically faster for some of those users. Using sections 8 and 9, explain which DNS routing strategy fits this requirement and why the alternative would be the wrong choice here.

A team is about to roll out a risky new backend version and wants the ability to instantly roll back to 0% traffic if something goes wrong. Using sections 3 and 10, explain what TTL setting you would choose during the rollout window and why, and how weighted routing would be adjusted at each stage of the rollout.

A small team wants a domain's bare root, not a subdomain, to point at a load-balanced target that could change IPs over time. Using section 4, explain why a plain CNAME record cannot be used here and what type of record actually solves it.

Using sections 5 and 7, explain concretely why a system using multi-value answer routing recovers from one server going down faster than a system using plain round robin DNS, even though both return multiple IPs.

## Key Takeaways

DNS load balancing operates a full layer earlier than any application load balancer, at name resolution itself, returning different IPs to different clients before a single request is even sent. TTL is the central lever controlling this entire layer, trading query cost and performance against how fast a change or failure actually reaches users.

Round robin, latency-based, geolocation, weighted, and failover routing each solve a genuinely different problem, and DNS load balancing is never a replacement for an application load balancer, the two work together, DNS deciding which region, an application load balancer deciding which server within that region. The next topics in this module, Anycast Routing and Global vs Regional Load Balancers, build directly on this same regional-routing foundation.

# Lesson 08: Anycast Routing

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 11

DNS load balancing and application LBs both work at layers you control your infrastructure, your servers, your config. Anycast routing works one level deeper, at the network routing layer itself . The internet's own routing protocol becomes the load balancer.

> Anycast
> : the same IP address is announced from multiple physical locations simultaneously. The internet routes each packet to whichever location is
> topologically closest
> automatically, with no DNS, no application logic, no proxy.

## 1. The four addressing types

To understand Anycast, you need to know where it sits among the four ways packets are addressed on a network.

> **[DIAGRAM 08.1 — Exact Placement: Inside "1. The four addressing types"]**
> - **Visual Concept / Caption:** Unicast, broadcast, multicast, and anycast are the four ways packets get addressed on a network
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Unicast

- 1 sender → 1 receiver
- Normal request-response (like opening a website)

Broadcast

- 1 sender → all devices in network
- Used for discovery (ARP, DHCP)

Multicast

- 1 sender → selected group
- Used in streaming (IPTV, live video)

Anycast (important one)

- 1 sender → nearest server among many
- Same IP exists on multiple machines → network routes to closest one

> Same IP, multiple locations → internet automatically picks nearest → low latency + high availability

### Where used

DNS (Route 53), CDN (Cloudflare), DDoS protection

## 2. Unicast vs Anycast

### Unicast

One IP maps to one specific server. All users hit the same machine, no matter their location.

> **[DIAGRAM 08.2 — Exact Placement: Inside "2. Unicast vs Anycast"]**
> - **Visual Concept / Caption:** Unicast sends every user, everywhere, to the exact same single server
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example :

- api.algorithmxlr8.io → 54.12.10.1 (single server in one region)

### Anycast

One IP is advertised from multiple locations. Users are routed to the nearest server via BGP.

> **[DIAGRAM 08.3 — Exact Placement: Inside "2. Unicast vs Anycast"]**
> - **Visual Concept / Caption:** Anycast advertises one IP from many locations and lets BGP pick the nearest one automatically
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Example:

- 1.1.1.1 (used by Cloudflare DNS)
- Mumbai user → Mumbai server
- London user → London server

Key difference

- Unicast → single destination
- Anycast → nearest destination automatically

Anycast improves latency, availability, and global scaling.

## 3. How it works

Anycast is built on BGP (Border Gateway Protocol) the protocol that routers across the internet use to share routing information.

Every major router on the internet knows how to reach every IP block because BGP tells it the path.

With Anycast, you take one IP block (say 1.1.1.0/24) and announce it from multiple physical locations simultaneously via BGP.

Every router in the world sees multiple paths to the same IP and picks the shortest one measured in BGP hops, which roughly correlates to physical distance.

> **[DIAGRAM 08.4 — Exact Placement: Inside "3. How it works"]**
> - **Visual Concept / Caption:** The same IP announced from three PoPs lets BGP route each user to whichever is fewest hops away
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

he same IP (1.1.1.1) is announced from multiple locations (Mumbai, London, Singapore).

Each location is called a PoP (Point of Presence).

When a user sends a request, the internet routing system (BGP) chooses the closest path (fewest hops) , not a specific server manually.

Example:

- Mumbai user → 2 hops to Mumbai PoP → gets routed there
- London user → 1 hop to London PoP → gets routed there

Even though the IP is the same, users reach different physical servers based on network proximity.

## 4. Automatic failover ( No config needed )

This is Anycast's most powerful property. If a PoP goes down, BGP stops announcing that IP from that location.

Every router on the internet automatically reroutes to the next closest PoP in seconds, with no DNS change, no LB config update, no human intervention.

## Normal (Mumbai PoP healthy)

> **[DIAGRAM 08.5 — Exact Placement: Inside "Normal (Mumbai PoP healthy)"]**
> - **Visual Concept / Caption:** Under normal operation, Mumbai users reach the healthy Mumbai PoP in about 2ms
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Mumbai PoP announces IP (1.1.1.1) via BGP. Routers choose the shortest path (2 hops), so Mumbai users hit Mumbai PoP (~2 ms).

## Failover (Mumbai PoP down)

> **[DIAGRAM 08.6 — Exact Placement: Inside "Failover (Mumbai PoP down)"]**
> - **Visual Concept / Caption:** Once Mumbai stops announcing the route, BGP reroutes globally to Singapore within seconds
> - **Recommended Neo-Brutalist SVG Layout:** High-availability LB pair diagram (LB Primary + LB Standby) connected by a dashed Heartbeat link, with a floating Virtual IP (VIP) migrating cleanly on primary failure.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Mumbai PoP stops announcing the IP. BGP removes (withdraws) that route globally. Routers automatically pick the next best path: Singapore (12 hops) instead of Mumbai.

> No TTL, no manual switching.
> Failover
> happens automatically via BGP within ~5–30 seconds.

## 5. Where Anycast is used in the real world

### 1. DNS resolvers

> **[DIAGRAM 08.7 — Exact Placement: Inside "5. Where Anycast is used in the real world"]**
> - **Visual Concept / Caption:** Anycast DNS answers every region locally, while a single-location resolver forces a long round trip
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

### With Anycast DNS

- Cloudflare 1.1.1.1 uses Anycast DNS
- Same IP (1.1.1.1) is available across 300+ PoPs worldwide
- Query from Mumbai → answered in Mumbai (~1 ms)
- Query from London → answered in London (~1 ms)
- Query from Sydney → answered in Sydney (~1 ms)
- All queries use the single IP 1.1.1.1

### Without Anycast

- Without Anycast (Unicast DNS), DNS is at one location
- Mumbai → New York → ~180 ms round trip for DNS
- Every page load starts with ~180 ms delay

### 2. CDN edge networks

> **[DIAGRAM 08.8 — Exact Placement: Inside "5. Where Anycast is used in the real world"]**
> - **Visual Concept / Caption:** Reaching the nearest CDN edge PoP is a routing decision, not a DNS decision
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

- Cloudflare uses Anycast IP range: 104.16.0.0/12
- Any IP in this range is announced from every PoP
- curl -v https://mysite.com
- Resolves to 104.16.100.52 (Cloudflare Anycast IP)
- Mumbai user’s TCP SYN goes to Mumbai PoP
- London user’s TCP SYN goes to London PoP
- Both connect to IP 104.16.100.52
- Different physical machines, same IP

When you request cloudflare.com or any site behind Cloudflare, your packet goes to the nearest Cloudflare PoP not because DNS said so , but because the internet routed it there via Anycast.

### 3. DDoS mitigation

> **[DIAGRAM 08.9 — Exact Placement: Inside "5. Where Anycast is used in the real world"]**
> - **Visual Concept / Caption:** Spreading a terabit-scale attack across hundreds of PoPs keeps any single one from being overwhelmed
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Anycast is why Cloudflare can absorb terabit-scale DDoS attacks.

An attack targeting 1.1.1.1 gets distributed across hundreds of PoPs simultaneously no single PoP gets the full volume. Each PoP absorbs its local share.

- DDoS attack: 1 Tbps aimed at 1.1.1.1

- Without Anycast (Unicast):
- All 1 Tbps traffic hits one data centre
- Data centre gets overwhelmed
- Service goes down

- With Anycast (Cloudflare):
- Attack traffic comes from all over the world
- Each region’s traffic routes to its nearest PoP
- 300 PoPs → ~3.3 Gbps per PoP on average
- Each PoP handles ~3.3 Gbps easily
- Attack gets absorbed across the network
- Cloudflare total network capacity: 200+ Tbps

## 6. Anycast vs DNS load balancing

Both route users to nearby servers but they work at completely different layers and have very different properties.

> **[DIAGRAM 08.10 — Exact Placement: Inside "6. Anycast vs DNS load balancing"]**
> - **Visual Concept / Caption:** DNS load balancing decides at name resolution and is bound by TTL, anycast decides at the network layer with no TTL at all
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

## 7. Limitations of Anycast

> **[DIAGRAM 08.11 — Exact Placement: Inside "7. Limitations of Anycast"]**
> - **Visual Concept / Caption:** A BGP reroute mid-connection breaks a stateful TCP session since the new PoP has no record of it
> - **Recommended Neo-Brutalist SVG Layout:** Affinity routing diagram showing User A pinned to Server 2 via session cookie/IP hash (and what breaks if Server 2 dies) vs. stateless servers sharing a centralized Redis session store.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

> The TCP session problem:
> if a user moves (or BGP reroutes mid-connection), their TCP packets start arriving at a different PoP. That PoP has no record of the TCP session connection breaks. This is why Anycast is perfect for stateless protocols (UDP-based DNS, short HTTP requests) but tricky for long-lived TCP sessions.

# Lesson 09: Global vs Regional Load Balancers

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 9

The story starts with a request that travels halfway around the world when it didn't have to.

> **[DIAGRAM 09.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** A request with no nearby region has to cross oceans and continents in both directions
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

A user in Mumbai opens your app. Your only server is in Virginia. The request crosses the Arabian Sea, the Middle East, Europe, the Atlantic, and lands in a data centre on the US East Coast. Then the response makes the same journey back. That round trip is roughly 200ms just for the network. Before your server does a single thing.

Now imagine you have servers in Mumbai, Singapore, Frankfurt, and Virginia. The right answer is obvious send the Mumbai user to Mumbai. But something has to make that decision.

Something has to look at an incoming request, understand where the user is, and route them to the right region. And then once they're in that region, something else has to distribute their request across the actual servers.

That's the distinction.

- A Global Load Balancer decides which region serves the user.
- A Regional Load Balancer decides which server inside that region serves the request.

They solve completely different problems, operate at completely different layers, and use completely different mechanisms.

## 1. Two Levels of Load Balancing

> **[DIAGRAM 09.2 — Exact Placement: Inside "1. Two Levels of Load Balancing"]**
> - **Visual Concept / Caption:** Load balancing happens in two separate stages, which region and then which server
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The diagram shows that load balancing is performed in two separate stages.

The first stage is the Global Load Balancer. When a user sends a request, the Global Load Balancer decides which region should handle that user. A user in India might be directed to the Mumbai region, a user in Europe to the Frankfurt region, and a user in the United States to the Virginia region. Its only responsibility is choosing the best region and directing the user there.

Once the user reaches the selected region, the Regional Load Balancer takes over. At this point, the region contains multiple servers capable of handling requests. The Regional Load Balancer decides which specific server inside that region should receive the traffic. It distributes requests across available servers so that no single server becomes overloaded.

The important idea is that these two load balancers perform different jobs . The Global Load Balancer decides which region should serve the user, while the Regional Load Balancer decides which server inside that region should handle the request.

> Think of it like traveling to an office. First, you choose the correct city to visit. After reaching that city, you choose the specific building you need to enter. The Global Load Balancer chooses the city, and the Regional Load Balancer chooses the building.

## 2. Global Load Balancer

The global load balancer's job is geography. It answers one question: given this user's location, which of my regions should serve them?

It works through two mechanisms DNS-based routing and anycast. Understanding both is essential.

## Mechanism 1: DNS-based global load balancing

When a user types yourapp.com , their browser makes a DNS query. Normally DNS just returns one IP address. With DNS-based global load balancing, the DNS server is smart it looks at where the DNS query came from and returns the IP address of the closest region.

> **[DIAGRAM 09.3 — Exact Placement: Inside "Mechanism 1: DNS-based global load balancing"]**
> - **Visual Concept / Caption:** DNS-based global load balancing returns a different IP depending on where the query came from
> - **Recommended Neo-Brutalist SVG Layout:** Multi-hop DNS load balancing flow showing users querying DNS Resolver → Authoritative DNS returning rotated or geo-nearest IPs, highlighting TTL caching behavior.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The DNS TTL problemDNS responses are cached by client resolvers for the TTL duration (30s–5min). Failover is slow clients keep using the old IP until TTL expires.

Real examples of DNS-based global LB: AWS Route 53 with latency-based routing or geolocation routing. Cloudflare's nameservers. Akamai's global traffic management.

The DNS approach has one significant weakness: TTL caching . DNS responses are cached by resolvers and client OS caches for the TTL duration.

If you set TTL to 5 minutes and a region goes down, users who already cached the old IP will keep hitting the dead region for up to 5 minutes.

You can lower the TTL some services go as low as 30 seconds but very short TTLs increase DNS query load and some resolvers ignore them anyway.

## Mechanism 2: Anycast routing

Anycast is a network-layer technique. You advertise the same IP address from multiple data centres simultaneously. The internet's routing infrastructure (BGP) naturally routes packets to the topographically nearest announcement of that IP.

> **[DIAGRAM 09.4 — Exact Placement: Inside "Mechanism 2: Anycast routing"]**
> - **Visual Concept / Caption:** Anycast advertises the same IP everywhere and lets BGP naturally route to the nearest copy
> - **Recommended Neo-Brutalist SVG Layout:** Global multi-PoP routing map/diagram showing one shared Anycast IP advertised via BGP from multiple cities, with each user automatically routed to the nearest healthy PoP.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

Anycast has no TTL problem. When a PoP goes down, BGP reconverges within seconds and traffic automatically flows to the next nearest PoP.

This is why Cloudflare can absorb massive DDoS attacks without going down the attack traffic gets distributed across 300+ PoPs simultaneously, each absorbing a fraction.

> The limitation:
> anycast works at Layer 3 (network). It routes packets to the nearest PoP but it doesn't understand HTTP, cookies, or user sessions. You can't do application-layer routing decisions with pure anycast. That's why Cloudflare pairs anycast with a reverse proxy at each PoP that handles the application layer.

## 3. What the global LB decides

The global LB doesn't just route by geography. In a mature system it considers:

- Latency: route to the region with lowest measured round-trip time to this user. Not always the geographically closest (internet routing isn't a straight line).
- Health: if a region is down or degraded, don't route there. This is the most critical function during incidents.
- Capacity: if a region is at 95% capacity, stop sending new users there even if it's geographically closest. Route overflow to the next nearest region.
- Geofencing / compliance: European users must be served by European servers to comply with GDPR. Routing rules can enforce data residency.
- Traffic splitting: send 5% of traffic to a new region for canary testing before full rollout.

## 4. Regional Load Balancer

Once a user arrives in a region, the regional load balancer takes over. This is a completely different problem. The user is already here now we need to pick which of the N servers inside this region handles their request.

Regional load balancers operate at two layers and which layer matters enormously.

## 1. Layer 4 (Transport) load balancing

> **[DIAGRAM 09.5 — Exact Placement: Inside "1. Layer 4 (Transport) load balancing"]**
> - **Visual Concept / Caption:** A Layer 4 load balancer routes purely on packet headers, never opening the HTTP request itself
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The LB looks at the TCP/UDP packet header source IP, destination IP, source port, destination port. It makes routing decisions based purely on this . It never reads the HTTP request inside.

This makes it extremely fast it can handle millions of connections per second because it's just shuffling IP packets.

## 2. Layer 7 (Application) load balancing

The LB reads the full HTTP request. This opens up a completely different class of routing decisions:

- /api/* → route to API server pool
- /images/* → route to static asset servers
- Cookie: user_tier=premium → route to premium server pool
- Content-Type: application/grpc → route to gRPC backends
- Authorization: Bearer → validate auth before forwarding

Layer 7 is what AWS ALB, nginx, Envoy, and Istio do . The cost is CPU reading and parsing HTTP adds overhead. But at regional scale, this overhead is entirely worth it for the routing intelligence you gain.

## 5. Load balancing algorithms

The regional LB has N healthy backend servers. Which one gets the next request?

- Round Robin: Round Robin distributes requests to servers in a fixed sequence. The first request goes to Server 1, the second to Server 2, the third to Server 3, and then the cycle repeats. It is simple, easy to implement, and works well when all servers have similar capacity and the application is stateless.
- Least Connections: Least Connections sends each new request to the server currently handling the fewest active connections. This helps balance load more effectively when some requests take much longer to complete than others. It is commonly used in applications with varying request durations.
- IP Hash: IP Hash uses the client's IP address to determine which server should handle the request. This means the same client is usually routed to the same server every time, providing session affinity or sticky sessions. However, it can lead to uneven traffic distribution if some clients generate significantly more traffic than others.
- Weighted Round Robin: Weighted Round Robin is similar to Round Robin, but each server is assigned a weight based on its capacity. Servers with higher weights receive more requests than servers with lower weights. This is useful when some servers are more powerful than others or when gradually sending a small percentage of traffic to a new version during a canary deployment.

In practice: Round robin for stateless APIs.

Least connections for anything with variable response times (file uploads, database-heavy queries).

Weighted round robin for canary deployments new version gets 5% weight, old gets 95%, you gradually shift.

IP hash is largely replaced by centralised session stores (Redis) sticky sessions via IP hash break when servers are added or removed.

## 6. Health checks

Every regional LB continuously health-checks its backend pool. If a server fails its health check, the LB stops routing to it instantly. No human intervention required.

Health checks range from simple to sophisticated:

1. TCP check: can I open a TCP connection to port 8080? Cheapest. Doesn't tell you if the app is working, just if the port is open.
2. HTTP check: does GET /health return 200? Much better. Your /health endpoint can verify database connectivity, cache connectivity, and any other dependency.
3. Deep health check: does the health endpoint actually query the database, verify cache, check third-party APIs? Most expensive but most accurate. Catches "the server is up but broken" scenarios that simpler checks miss.

> **[DIAGRAM 09.6 — Exact Placement: Inside "6. Health checks"]**
> - **Visual Concept / Caption:** A regional load balancer keeps healthy servers in the pool and removes the one that stops responding
> - **Recommended Neo-Brutalist SVG Layout:** Health-monitoring diagram contrasting periodic synthetic probes (GET /health → 200/500) vs. passive live-traffic error tracking, with a red-crossed unhealthy node removed from the active pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

The Regional Load Balancer continuously checks the health of all backend servers by sending requests to the /health endpoint every few seconds.

In this example , Server 1 and Server 3 respond with 200 OK , so they are considered healthy and remain in the load balancing pool. New user requests can be sent to them.

Server 2 does not respond and times out, so the load balancer marks it as unhealthy and removes it from the pool. No new traffic is sent to that server until it becomes healthy again.

This process is called a health check , and it helps ensure that users are only routed to working servers.

## 7. The complete picture

How a user request travels through both the global and regional load balancers.

> **[DIAGRAM 09.7 — Exact Placement: Inside "7. The complete picture"]**
> - **Visual Concept / Caption:** A single request passes through the global load balancer, then the regional load balancer, then one backend
> - **Recommended Neo-Brutalist SVG Layout:** Two-tier hierarchy diagram: Global Load Balancer (GSLB/DNS/Anycast) at top routing across Region A & Region B dashed boundaries, each containing its own Regional LB and server pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

When a user in Mumbai requests yourapp.com , the request first reaches the Global Load Balancer . Its job is to find the nearest healthy region. Since the Mumbai region is available, it routes the user there.

After the request reaches the Mumbai region, it is forwarded to the Regional Load Balancer . This load balancer manages all the backend servers inside that region. It distributes incoming traffic across healthy servers, handles TLS/HTTPS connections, and performs request routing.

In this example, Backend 1 , Backend 2 , and Backend 3 are all healthy. The Regional Load Balancer spreads traffic among them so that no single server becomes overloaded.

In simple terms:

- Global Load Balancer → Chooses the region
- Regional Load Balancer → Chooses the server inside that region

So the request flow is:

- User → Global Load Balancer → Mumbai Region → Regional Load Balancer → Backend Server .

## 8. Failover scenarios

Scenario 1: One Server Crashes: If one server in the Mumbai region crashes, the Regional Load Balancer quickly detects that the server is not responding. It removes that server from its list and sends traffic only to the remaining healthy servers. Users usually do not notice any problem because the Regional Load Balancer handles the failure automatically.

Scenario 2: Entire Mumbai Region Goes Down: If the whole Mumbai region becomes unavailable, the Global Load Balancer detects that the region is no longer responding. It stops sending new users to Mumbai and redirects them to another healthy region, such as Singapore. Existing users connected to Mumbai may need to reconnect, and their sessions could be lost unless session data is shared across regions.

DNS Cache Problem: Even after Mumbai is removed, some users may still have Mumbai's IP address stored in their DNS cache. They continue trying to connect to Mumbai until the cache expires. To reduce this delay, companies use very short DNS cache times or technologies like Anycast routing.

Scenario 3: Mumbai Is Healthy but Overloaded: Sometimes a region is working correctly but is handling too much traffic. In this case, the Global Load Balancer sends fewer new users to Mumbai and redirects more traffic to other regions such as Singapore or Frankfurt. This helps prevent overload and keeps response times fast.

## 9. Real-world tools

> **[DIAGRAM 09.8 — Exact Placement: Inside "9. Real-world tools"]**
> - **Visual Concept / Caption:** Global and regional load balancing are handled by genuinely different, purpose-built tools
> - **Recommended Neo-Brutalist SVG Layout:** Two-tier hierarchy diagram: Global Load Balancer (GSLB/DNS/Anycast) at top routing across Region A & Region B dashed boundaries, each containing its own Regional LB and server pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

## 10. Side-by-side comparison

> **[DIAGRAM 09.9 — Exact Placement: Inside "10. Side-by-side comparison"]**
> - **Visual Concept / Caption:** Global and regional load balancers differ in what they decide, how they decide it, and how fast they fail over
> - **Recommended Neo-Brutalist SVG Layout:** Two-tier hierarchy diagram: Global Load Balancer (GSLB/DNS/Anycast) at top routing across Region A & Region B dashed boundaries, each containing its own Regional LB and server pool.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

## 11. HLD interview ( how to talk about this )

When you're designing a globally distributed system, bring both layers up explicitly. Interviewers want to see that you understand they solve different problems.

### 1. Start with the global layer.

Since we need to serve users across multiple continents, I'll put a global load balancer in front something like Cloudflare or AWS Route 53 with latency-based routing.

This routes each user to the nearest healthy region. If a whole region goes down, the global LB detects it via health checks and stops routing there users automatically go to the next nearest region.

### 2. Add the regional layer inside each region.

Within each region, we have a fleet of backend servers behind a regional load balancer an AWS ALB.

It handles TLS termination, distributes traffic with least-connections algorithm, does Layer 7 routing so /api goes to the API pool and /static goes to cache servers, and health-checks every backend every 10 seconds.

A server crash is detected in under 30 seconds and traffic is redistributed without any manual intervention.

### 3. Name the DNS TTL problem when relevant.

The main weakness of DNS-based global LB is that failover is bounded by the TTL clients cache the DNS response.

With a 60-second TTL, there's a 60-second window during regional failover where some users are still hitting the dead region. Anycast solves this by doing failover at BGP level, which reconverges in seconds.

### 4. Connect to stateful session handling.

One important consideration: if users have sessions tied to a specific region and that region fails, those sessions are lost.

We handle this by storing sessions in a globally replicated store like DynamoDB Global Tables or Redis with cross-region replication so any region can serve any user's session after failover.

The engineers who give the strongest answers are the ones who talk about failure modes not just the happy path. What happens when a server dies. What happens when a region dies. How long does failover take. What do users experience. That's what separates a textbook answer from a production-engineering answer.

# Lesson 10: Rendezvous Hashing

- **Track:** Load Balancers
- **Total Diagrams in Lesson:** 3

A photo sharing app in Nagpur keeps one million popular images in memory across 4 cache servers. To decide which server holds an image it takes a hash of the image name and divides by 4. The remainder picks the server.

Traffic grows so the team adds a fifth cache server one evening. Within seconds the database behind the caches hits full CPU. Almost every image request now misses the cache because most images suddenly belong to a different server.

Adding one server should have moved about one fifth of the images. Instead it moved four fifths. A smarter way of picking servers fixes the problem.

> **[DIAGRAM 10.1 — Exact Placement: Inside "Introduction"]**
> - **Visual Concept / Caption:** Each server gets a score for the key img-42 and the key goes to server C which has the highest score
> - **Recommended Neo-Brutalist SVG Layout:** Highest-Random-Weight (HRW) scoring diagram showing a key hashed with every candidate node (`hash(key, node)`) into score bars, with the highest-scoring node highlighted as winner and minimal movement on node removal.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This topic explains rendezvous hashing . It is also called highest random weight hashing. It is one of the simplest ways to spread keys across servers so that adding or removing a server moves as few keys as possible.

## 1. The Problem With hash mod N

The simple method is server = hash(key) mod N where N is the number of servers. It spreads keys evenly and is fast to compute. Its weakness shows up when N changes.

When N goes from 4 to 5 a key stays on the same server only if hash mod 4 equals hash mod 5. That is true for just 4 out of every 20 numbers. So about 20% of keys stay and about 80% move.

| Servers Before | Servers After | Keys That Move With mod N | Keys That Should Move |
| --- | --- | --- | --- |
| 4 | 5 | About 80% | About 20% |
| 10 | 11 | About 91% | About 9% |
| 5 | 4 after one fails | About 80% | About 20% |

For a cache every moved key is a miss that hits the database. For a sharded store every moved key means data has to be copied. Moving four times more keys than needed can take a system down.

## 2. What Is Rendezvous Hashing?

Rendezvous hashing gives every key a score on every server. The score is a hash of the key and the server name together. The key belongs to the server with the highest score.

All clients use the same hash function so they all compute the same scores and agree on the winner without talking to each other.

At a charity auction each bidder writes a fixed bid for every item on a card. Each item goes to whoever wrote the highest bid for it.

A new bidder arrives late with their own card. They win only the items where their bid beats the current highest bid. Every other item stays with its old winner.

Servers are the bidders and keys are the items. A new server only takes the keys where it scores highest and nothing else moves.

## 3. How It Works

The algorithm fits in a few lines. To find the server for a key the client does three things.

1. Compute score = hash(key + server name) for every server.
2. Pick the server with the highest score.
3. Send the request to that server.

Because the hash spreads scores evenly every server wins roughly the same share of keys. No extra tricks are needed to keep the load balanced.

### 3.1 Adding and Removing Servers

When a server is added it joins every key's contest. It wins only the keys where its new score is the highest. With N servers already present that is about 1 ÷ (N + 1) of all keys. Every other key keeps its old winner.

When a server is removed only its own keys need a new home. Each of those keys goes to its second highest server. Those keys spread evenly over the remaining servers instead of piling onto one neighbour.

> **[DIAGRAM 10.2 — Exact Placement: Inside "3. How It Works"]**
> - **Visual Concept / Caption:** When server C fails its keys split roughly evenly across servers A and B and D while their own keys stay put
> - **Recommended Neo-Brutalist SVG Layout:** Clean left-to-right Neo-Brutalist load balancing architecture diagram with 2px-bordered Client, Load Balancer, and Backend Server boxes, numbered routing arrows, and concise labels matching the caption.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

This even spread is a real advantage. With a basic consistent hashing ring and no virtual nodes all keys of a failed server land on its single neighbour and can overload it. Rendezvous hashing avoids that without any extra setup.

> **[DIAGRAM 10.3 — Exact Placement: Inside "3. How It Works"]**
> - **Visual Concept / Caption:** Adding a fifth server moves about 80 percent of keys with mod N but only about 20 percent with rendezvous hashing
> - **Recommended Neo-Brutalist SVG Layout:** Highest-Random-Weight (HRW) scoring diagram showing a key hashed with every candidate node (`hash(key, node)`) into score bars, with the highest-scoring node highlighted as winner and minimal movement on node removal.
> - **Component Wrapper:** Render inline inside a 2px-bordered Neo-Brutalist `<figure>` card (`#FCFBF8` canvas, caption bar, click-to-zoom lightbox).

### 3.2 Why the Spread Is Even

A good hash gives every server an equal chance of producing the highest score for any key. So with N servers each one wins about 1 in N keys. Nothing has to be tuned to get this balance.

The balance is also tight in practice. With one million keys and 5 servers each server expects 200,000 keys. The normal variation is the square root of 1,000,000 × 0.2 × 0.8 which is 400 keys. That is a difference of only about 0.2% between servers.

### 3.3 Servers With Different Sizes

Sometimes one server has twice the memory of the others. Weighted rendezvous hashing scales each score by the weight of the server so bigger servers win more keys. The usual formula turns the hash into a number h between 0 and 1 and uses score = −weight ÷ ln(h).

With this formula each server wins a share of keys in proportion to its weight. If server A has weight 1 and server B has weight 2 then B wins about two thirds of the keys and A about one third. Changing one weight moves only the keys that need to move to reach the new balance.

### 3.4 Picking Replicas

Rendezvous hashing gives replicas for free. If each key needs 3 copies take the servers with the top 3 scores. If one of them fails the next server in the ranking takes its place.

### 3.5 Implementing It

A working version needs only a few careful choices.

1. Keep the same ordered list of server names on every client.
2. For a key compute a 64 bit hash of the server name joined with the key for every server.
3. Treat the hashes as unsigned numbers and pick the largest. Break ties by server name so every client agrees.
4. Cache the answer for hot keys if the server list is large.

Speed is rarely a problem. A fast hash such as xxHash takes only nanoseconds for a short key so scoring a hundred servers costs a few microseconds. For many thousands of servers a tree shaped version called skeleton based rendezvous hashing checks only a small number of servers per lookup.

## 4. A Worked Example

Let us follow two images through a change in the Nagpur cache. The scores below are small numbers to keep the example readable. A real system uses large hash values.

1. img-42 on 4 servers: the scores are A 71 and B 18 and C 93 and D 40. The highest is 93 so img-42 lives on server C.
2. img-77 on 4 servers: the scores are A 12 and B 64 and C 30 and D 47. The highest is 64 so img-77 lives on server B.
3. Server E joins: E scores 55 for img-42. That is lower than 93 so img-42 stays on C. E scores 88 for img-77. That beats 64 so img-77 moves to E.
4. Server C fails: img-42 needs a new home. Its next best score is A with 71 so it moves to A. img-77 was never on C so it does not move.

| Event | img-42 | img-77 | Share of All Keys That Move |
| --- | --- | --- | --- |
| 4 servers | C | B | Not applicable |
| Server E added | C | E | About 1 in 5 |
| Server C removed | A | E | Only the keys that were on C |

Across one million cached images adding E moves about 200,000 of them. With mod N the same change would have moved about 800,000 and flooded the database.

## 5. Rendezvous Hashing and Consistent Hashing

Both solve the same problem. The Consistent Hashing topic explains the ring based method. The main difference is how the owner of a key is found.

| Factor | Rendezvous Hashing | Consistent Hashing |
| --- | --- | --- |
| How the owner is found | Score every server and take the highest | Walk a ring to the next server |
| Lookup cost | Grows with the number of servers | Fast lookup in a sorted ring |
| Even spread | Natural with no extra setup | Needs virtual nodes |
| Memory | Just the server list | The ring with many virtual nodes |
| Replicas | Top k scores | Next k servers on the ring |
| Best for | Tens or hundreds of servers | Very large clusters |

For a few hundred servers computing a few hundred hashes per lookup is cheap. For many thousands of nodes a ring or a tree based variant of rendezvous hashing is faster.

## 6. Keeping the Server List in Sync

Rendezvous hashing only works when every client uses the same list of servers. In real systems that list changes while traffic is flowing.

- One source of truth: keep the list in a config service or service discovery such as Consul or ZooKeeper and let clients watch it.
- Short disagreement windows: during an update some clients see the new list a little earlier. For a cache this only causes a few extra misses.
- Coordinated moves for stores: when data must move such as in a sharded database copy the keys to the new owner before clients switch to the new list.
- Health versus membership: a server that is briefly slow should not be removed from the list or its keys will move back and forth.

## 7. Rendezvous Hashing in Load Balancers

Load balancers sometimes need the same client to reach the same backend without keeping a table of every client. Rendezvous hashing over the client address and the backend names gives exactly that.

If one backend fails only the clients that were mapped to it move and they are shared fairly by the others. Every other client keeps its backend and its warm connections. GitHub built this idea into its load balancer so that losing one machine does not reshuffle every connection.

## 8. Where It Is Used

Rendezvous hashing is older than it looks. It was published in the late 1990s and many real systems rely on it.

- Web proxy caches: the Cache Array Routing Protocol used it to pick which proxy holds a URL.
- Load balancers: GitHub's GLB load balancer uses a form of it to map connections to backend servers.
- Distributed data grids: Apache Ignite uses it to decide which nodes own each partition.
- Sharded caches in your own code: a client library can pick a Redis or Memcached node with a few lines of rendezvous logic.

## 9. Common Mistakes

The idea is simple but small details break it.

- Different hash functions on different clients: clients must agree on the exact function and server names or they will disagree on the owner.
- Using a weak hash: a poor hash gives some servers far more keys. Use a well mixed hash such as MurmurHash or xxHash.
- Renaming servers: the server name is part of the score so renaming a server reshuffles its keys.
- Ignoring warm up: even 20% of keys moving is a burst of cache misses. Add servers during quiet hours.

## 10. Questions Interviewers Ask

Rendezvous hashing is a strong answer when an interviewer asks how keys map to cache nodes or shards. These answers cover the follow ups.

- Why not use hash mod N? Changing N moves most keys. Going from 4 to 5 servers moves about 80% of them.
- How does rendezvous hashing pick a server? It scores every server with a hash of the key and the server name and picks the highest score.
- How many keys move when a server is added? Only the keys the new server wins which is one in N + 1 on average and the minimum possible.
- How do you handle bigger servers? Use weighted scores so a server with twice the weight wins about twice the keys.
- Rendezvous or consistent hashing? Rendezvous for up to a few hundred servers because it is simpler and spreads evenly. A ring for very large clusters where lookup speed matters.

When servers come and go only the keys that must move should move. Never use plain mod N for a cache or a sharded store that will ever change size.

## 11. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
| --- | --- |
| Problem | hash mod N moves most keys when N changes |
| Idea | Score every server with hash of key and server and pick the highest |
| Other name | Highest random weight hashing |
| Adding a server | Moves one key in N + 1 on average |
| Removing a server | Its keys spread evenly over the rest |
| Weights | score = −weight ÷ ln(h) with h between 0 and 1 |
| Replicas | Take the top k scores |
| Cost | One hash per server per lookup |
| Compared with rings | No virtual nodes needed but lookup grows with server count |
| Must have | The same server list on every client |
