# What Happens When You Type a URL

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/what-happens-when-you-type-a-url

Ananya had cleared two coding rounds at a Bengaluru startup. In the third round the interviewer smiled and asked the oldest question in the book. What happens when you type a URL into the browser and press Enter?

She answered in ten seconds. DNS turns the name into an IP address and the server sends back the page. The interviewer nodded and asked a follow up. Our home page took three seconds to load yesterday. Where could those three seconds have gone?

Ananya froze. She knew the names of the parts but not the order they run in or what each one costs. That gap is what this lesson fills.

![A request goes from the browser through DNS and a CDN edge to a load balancer and app server backed by a cache and a database](../images/what-happens-when-you-type-a-url/overview.png)

*One request from your device to the data centre*

**What happens when you type a URL** is the story of one request travelling from your browser to a database and back. Almost every building block in system design shows up somewhere on that trip. This lesson walks the trip in order with rough timings so you can see where each block fits and where the time goes.

---

## 1. Why This Question Matters

Interviewers love this question because it has no fixed end. A short answer covers DNS and HTTP. A strong answer walks every hop and adds timings and caches and failure points. It shows whether you see a system as a chain of parts that each add delay and can each break.

It is also the best map of this whole course. Each step below is a full topic of its own. Here we stay at the level of the journey and link out for depth. If you are new to the field read [What is System Design?](/hld/topic/what-is-system-design) first.

> 💡 **Think of Visiting a Friend in a Big Society**
> 
> You want to visit a friend who lives in a large housing society. First you check your phone for the saved address. If it is not there you call someone who knows it.
> 
> At the main gate the guard checks your ID and gives you a visitor pass. The reception desk sends you to the right tower. Your friend looks in the fridge for snacks and walks to the shop only if the fridge is empty.
> 
> **Finding the address is DNS. The guard is the secure handshake. Reception is the load balancer. The fridge is the cache and the shop is the database.**

---

## 2. The Journey at a Glance

Here is the full trip for a first visit to a hypothetical shopping site at shop.example.com. Each numbered arrow is one message.

![Numbered messages pass from the browser through DNS and the edge to the app server and its data stores](../images/what-happens-when-you-type-a-url/journey.png)

*The first visit step by step*

Read the steps from top to bottom. Each one maps to a building block and the rest of the course fills in each row.

| Step | Building Block | Main Job |
|---|---|---|
| 1. Browser cache | [Browser Caching](/hld/topic/browser-caching) | Reuse files saved on an earlier visit |
| 2. Name lookup | [DNS](/hld/topic/dns) | Turn a name into an IP address |
| 3. Connection | [TCP](/hld/topic/tcp-vs-udp) and [TLS](/hld/topic/tls-handshake) | Open a reliable and encrypted channel |
| 4. Edge | [CDN](/hld/topic/content-delivery-network) | Serve static files close to the user |
| 5. Entry point | [Load balancer](/hld/topic/what-are-load-balancers) | Spread requests over healthy servers |
| 6. Business logic | App server | Run the code that builds the page |
| 7. Fast data | [Cache](/hld/topic/what-is-caching) | Answer repeated reads from memory |
| 8. Source of truth | Database | Store and query durable data |
| 9. Display | Browser | Turn bytes into pixels |

---

## 3. Before the Network: The Browser Cache

Before anything leaves your laptop the browser checks its own cache. If the page or file was saved earlier and is still fresh the browser uses it at once. No DNS and no handshake and no server. It is the fastest response possible.

Freshness is decided by headers the server sent last time. HTML pages usually expire quickly while versioned CSS and JavaScript files can be kept for months. [Browser Caching](/hld/topic/browser-caching) and [HTTP Cache Control](/hld/topic/http-cache-control) explain the rules.

---

## 4. Finding the Server With DNS

Machines on the internet reach each other by IP address and not by name. So the browser must turn shop.example.com into an address such as 203.0.113.10. This lookup is the [Domain Name System (DNS)](/hld/topic/dns).

The answer is cached at many levels. The browser keeps recent answers and so does the operating system and so does the resolver run by your ISP or a public DNS service. A cached answer is almost instant. A full lookup that walks from the root servers down to the site's own name servers can take tens of milliseconds. Each answer carries a TTL that says how long it may be cached.

DNS can also steer traffic. Large sites return different addresses to users in different places so each user lands on a nearby region. [DNS Load Balancing](/hld/topic/dns-load-balancing) covers this.

---

## 5. Opening a Secure Connection

With an IP address in hand the browser opens a connection. Two handshakes happen before the first byte of the request is sent.

- **TCP handshake:** the browser and server exchange SYN and SYN ACK and ACK. It costs one round trip. See [TCP vs UDP](/hld/topic/tcp-vs-udp).
- **TLS handshake:** both sides agree on keys and the server proves who it is with a certificate. TLS 1.3 needs one round trip and the older TLS 1.2 needs two. See [TLS Handshake Overview](/hld/topic/tls-handshake) and [HTTP vs HTTPS](/hld/topic/http-vs-https).
- **HTTP/3:** runs over QUIC which merges the transport and TLS setup into a single round trip. See [HTTP/1.1 vs HTTP/2 vs HTTP/3](/hld/topic/http1-vs-http2-vs-http3).

A round trip is the time for a message to reach the server and come back. On a mobile network it can easily be 50 ms or more. So a fresh HTTPS connection over TCP and TLS 1.3 costs about two round trips before any real work starts.

Two habits keep this cost low. The connection usually ends at the nearest CDN edge or load balancer and not at a far away app server so each round trip is short. And browsers keep connections open and reuse them for later requests. [Keep Alive Connections](/hld/topic/keep-alive-connections) explains how one connection serves many requests.

---

## 6. Through the Edge

### 6.1 The CDN Edge

Many sites put a [Content Delivery Network (CDN)](/hld/topic/content-delivery-network) in front. Its edge servers sit in many cities. For static files like images and scripts the edge answers from its own cache so the request never reaches your data centre. For a personal page such as a cart the edge forwards the request to the origin over a connection it keeps warm.

### 6.2 The Load Balancer

At the origin the first stop is a [load balancer](/hld/topic/what-are-load-balancers). It picks one app server from a pool so no single server is overloaded. It runs [Health Checks](/hld/topic/health-checks) so it never sends traffic to a dead machine. It is a kind of [reverse proxy](/hld/topic/proxy-vs-reverse-proxy) because clients see only its address and never the servers behind it.

In a microservices setup an [API Gateway](/hld/topic/api-gateways) often sits here too. It checks login tokens and applies rate limits before the request reaches any service.

---

## 7. Inside the Data Centre

The app server runs the business code. Each piece of data it needs costs a different amount of time depending on where it lives.

- **Cache:** a store like Redis in the same data centre usually answers in about a millisecond so the app checks it first. See [What is Caching?](/hld/topic/what-is-caching).
- **Database:** on a cache miss the app asks the database. A simple indexed query may take a few milliseconds and a heavy one can take seconds. The result is often written back into the cache for the next user.

App servers are usually stateless so any server can handle any request. That is what lets the load balancer pick freely. [Stateful vs Stateless Architecture](/hld/topic/stateful-vs-stateless-architecture) explains why.

---

## 8. The Response and the Render

The HTML travels back along the same path. The browser starts parsing it at once and soon finds links to CSS and JavaScript files and images. Each of those is another request.

![The parsed HTML triggers asset requests to the CDN and API calls to the app servers](../images/what-happens-when-you-type-a-url/assets.png)

*One page becomes many requests*

These extra requests reuse the open connection and with HTTP/2 many files share it at once. Most come from the CDN edge. Data that changes per user such as prices is often fetched by JavaScript through separate API calls.

Only when the CSS is loaded and the page is laid out does the user see pixels. On many sites this render phase takes longer than the whole server side trip.

---

## 9. A Latency Budget for One Page Load

Let us put rough numbers on the trip. These numbers are hypothetical and only show the shape. Assume a user in Pune on a 4G phone with a 50 ms round trip to the nearest CDN edge. The origin data centre is 20 ms further away as a round trip.

| Step | First Visit | Repeat Visit Soon After | Building Block |
|---|---|---|---|
| Browser cache check | under 1 ms and a miss | under 1 ms | Browser cache |
| DNS lookup | 60 ms | 0 ms from cache | DNS |
| TCP handshake | 50 ms | 0 ms on a reused connection | TCP |
| TLS 1.3 handshake | 50 ms | 0 ms on a reused connection | TLS |
| Request to the origin | 35 ms | 35 ms | CDN edge |
| Pick a server | 1 ms | 1 ms | Load balancer |
| App code | 30 ms | 30 ms | App server |
| Cache lookup | 1 ms and a miss | 1 ms and a hit | Cache |
| Database query | 20 ms | 0 ms because the cache hit | Database |
| Response to the browser | 35 ms | 35 ms | Network |
| CSS and JavaScript and images | 300 ms | 50 ms mostly from browser cache | CDN and browser cache |
| Parse and paint | 200 ms | 150 ms | Browser |
| Total | about 780 ms | about 300 ms | Whole system |

> 💡 **Dry Run**
> 
> - **0 ms:** Enter is pressed. The browser cache has no copy of the HTML.
> - **60 ms:** DNS returns the IP address after a full lookup.
> - **110 ms:** the TCP handshake with the CDN edge finishes after one round trip.
> - **160 ms:** the TLS 1.3 handshake finishes. Nothing useful has happened for the user yet.
> - **195 ms:** the GET request passes the edge and reaches the load balancer.
> - **247 ms:** the app server is done. That is 1 ms in the load balancer and 30 ms of code and a 1 ms cache miss and a 20 ms query.
> - **282 ms:** the first byte of HTML reaches the phone. This moment is called the time to first byte.
> - **582 ms:** CSS and JavaScript and images arrive from the CDN.
> - **782 ms:** the page is parsed and painted.

Look at where the time went. On the first visit 160 ms passed before the request even left the phone and only 52 ms was spent inside the data centre. On the repeat visit a cached DNS answer and a reused connection and a cache hit cut the total to about 300 ms. That is the answer Ananya needed. Measure each step first because the slow part is often not the server. [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth) explains the terms.

---

## 10. Where Caches Short Circuit the Trip

Every cache on the path lets a request stop early. The earlier the hit the more work is skipped.

![Each miss moves the request one layer deeper until it reaches the database](../images/what-happens-when-you-type-a-url/shortcuts.png)

*Each hit ends the trip early*

A reused connection is not a cache by name but it works like one because it skips both handshakes.

The price of caching is freshness. Each layer may serve an older copy so data that changes fast gets short lifetimes. That trade off appears in every caching topic of this course.

---

## 11. What Goes Wrong at Each Step

Every hop is also a place where the request can fail. The symptom points to the broken step.

| Step | What Goes Wrong | What the User Sees |
|---|---|---|
| DNS | Wrong record or a provider outage | Site cannot be reached |
| DNS | Old record still cached after a server move | Some users reach the old server |
| TCP | Server overloaded or port blocked | Connection timeout |
| TLS | Expired certificate | Full page security warning |
| CDN | Stale or wrong file cached at the edge | Old page or broken layout |
| Load balancer | No healthy servers left in the pool | 502 or 503 error |
| App server | Bug or slow code | 500 error or a spinning page |
| Cache | Many keys expire together [(cache stampede)](/hld/topic/cache-stampede) | Sudden database overload and slow pages |
| Database | Slow query or no free connections [(connection pooling)](/hld/topic/connection-pooling) | Timeouts on many pages |
| Browser | Huge JavaScript bundle | Blank screen for seconds |

A strong interview answer names one failure per step and one fix. Renew certificates automatically. Keep at least two healthy servers behind the load balancer. Put a timeout on every database call.

---

## 12. Common Mistakes

- **Stopping at DNS:** the answer ends at the IP address and skips everything that happens inside the data centre.
- **Forgetting the handshakes:** TCP and TLS add round trips before the request is even sent.
- **Blaming the server first:** in many page loads the network and the browser take most of the time.
- **Ignoring caches:** each layer can end the trip early and a good answer says where.
- **Mixing up the order:** TLS comes after DNS and TCP and before the HTTP request.

> **Golden Rule**
> 
> A page load is a chain of hops. Each hop adds time and each hop can fail. Know the order and the rough cost of every hop and always ask which cache lets the request stop early.

---

## 13. Questions Interviewers Ask

- **What happens when you type a URL and press Enter?** A browser cache check then DNS then TCP and TLS. Then the HTTP request passes the CDN and load balancer to an app server that reads a cache or a database. The HTML comes back and the browser fetches assets and renders.
- **Why is the first visit slower than the second?** DNS answers and open connections and static files are kept after the first visit. The second visit skips lookups and handshakes and many downloads.
- **The page takes three seconds. Where do you look?** Split the time first. Measure DNS and connect time and time to first byte and the render in the browser developer tools before blaming the server.
- **Where does the TLS handshake usually end?** At the CDN edge or load balancer close to the user. That keeps each handshake round trip short.

---

## 14. Quick Revision

| Point | Remember This |
|---|---|
| Order | Browser cache then DNS then TCP then TLS then HTTP request |
| DNS | Turns a name into an IP address and is cached at many levels |
| Handshakes | TCP plus TLS 1.3 cost about two round trips |
| HTTP/3 | QUIC merges transport and TLS setup into one round trip |
| CDN | Serves static files at the edge and forwards dynamic requests |
| Load balancer | Picks a healthy app server and hides the pool |
| App server | Reads the cache first and the database on a miss |
| Render | One page becomes many requests for assets and APIs |
| Where time goes | Round trips and the browser often cost more than code |
| Shortcuts | Every cache hit ends the trip early |

---

## 15. Where to Go Next

- [Domain Name System (DNS)](/hld/topic/dns): how names become addresses and how TTLs work.
- [TLS Handshake Overview](/hld/topic/tls-handshake): what happens inside the secure handshake.
- [Content Delivery Network (CDN)](/hld/topic/content-delivery-network): how edge servers cut distance for users.
- [What are Load Balancers?](/hld/topic/what-are-load-balancers): how traffic is spread over a pool of servers.
- [What is Caching?](/hld/topic/what-is-caching): the idea behind every shortcut on this trip.
- [Latency vs Throughput vs Bandwidth](/hld/topic/latency-throughput-bandwidth): the words used to measure each hop.
