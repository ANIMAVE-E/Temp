# HTTP/1.1 vs HTTP/2 vs HTTP/3

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/http1-vs-http2-vs-http3

Priya opens a shopping site on a crowded local train in Chennai. The home page needs about 60 small files such as product images and scripts and style sheets. Her 4G signal is patchy and every trip to the server takes around 100 ms.

On one site the page crawls in piece by piece. On another site with the same images the page appears almost at once. The servers are equally fast. The difference is the version of HTTP each site speaks to her phone.

![HTTP/1.1 and HTTP/2 run on TCP while HTTP/3 runs on QUIC over UDP](../images/http1-vs-http2-vs-http3/overview.png)

*Three versions of HTTP and what each one runs on*

This topic walks through **HTTP/1.1** and **HTTP/2** and **HTTP/3**. Each version fixed the biggest problem of the one before it. Knowing why they changed helps you pick the right setup for an API or a website.

---

## 1. Why the HTTP Version Matters

A modern page is not one request. It is dozens of requests for small files. For small files the size of the pipe matters less than the number of round trips.

A round trip is the time for a message to reach the server and for the reply to come back. On mobile networks it is often 50 to 150 ms. If a page needs ten round trips one after another the user waits over a second even on a fast connection.

> 💡 **Think of a Restaurant Counter**
> 
> At one counter the cashier takes one order and waits until the food is handed over before taking the next order. The queue moves slowly even though the kitchen is fast.
> 
> At a better counter the cashier takes many orders on one slip and each dish is sent out as soon as it is ready. The kitchen is the same but people get their food much sooner.
> 
> **HTTP versions are different counter rules. Newer versions let many requests share the same connection without waiting in a single line.**

---

## 2. What an HTTP Message Looks Like

Every version of HTTP carries the same kind of message. A request has a method and a path and headers and an optional body. A response has a status code and headers and a body. What changes between versions is how these messages travel over the network.

| Part | Example in a Request | Example in a Response |
|---|---|---|
| First line | GET /products/42 | 200 OK |
| Headers | Host and Accept and Cookie | Content-Type and Cache-Control |
| Body | Empty for a GET or JSON for a POST | The HTML or JSON or image |

In HTTP/1.1 these parts travel as plain readable text with a blank line between headers and body. In the two newer versions the same parts are packed into binary frames. Your application code sees the same request in all three versions because the meaning never changed. Only the packaging did.

---

## 3. HTTP/1.1

HTTP/1.1 was published in 1997 and ran most of the web for almost twenty years. It is a simple text protocol that is easy to read and debug.

### 3.1 What It Improved

Before it HTTP/1.0 usually opened a new TCP connection for every file. HTTP/1.1 made **persistent connections** the norm. One connection can carry many requests one after another which saves the cost of a new handshake for each file.

### 3.2 Its Big Weakness

On a single connection HTTP/1.1 handles one request at a time. The next request waits until the previous response has fully arrived. A slow response blocks everything behind it. This problem is called **head of line blocking** or HOL blocking.

HTTP/1.1 did define pipelining to send several requests without waiting. Responses still had to come back in order and many servers and proxies handled it badly. Browsers turned it off.

Browsers worked around the limit by opening up to **6 connections per host**. Developers added their own tricks on top.

- **Domain sharding:** spread files across several host names so the browser opens more connections.
- **Bundling:** merge many scripts into one large file.
- **Image sprites:** pack many small icons into one image and show parts of it.

Every request also repeats its full text headers. Cookies and user agent strings can add hundreds of bytes to each tiny request.

---

## 4. HTTP/2

HTTP/2 was published in 2015. It keeps the same methods and status codes and headers so applications did not need to change. What changed is how messages travel on the wire.

- **Binary framing:** messages are split into small binary frames that machines parse quickly.
- **Multiplexing:** many requests travel as separate streams over one TCP connection at the same time. A slow response no longer blocks the others at the HTTP level.
- **Header compression:** HPACK remembers headers already sent so repeated cookies cost only a few bytes.
- **Prioritisation:** the browser can hint which files matter most such as the main CSS before a footer image.

Server push was also part of HTTP/2. It let a server send files before the browser asked for them. In practice it often wasted bandwidth and major browsers have since dropped support for it.

With multiplexing the old tricks become unnecessary. Domain sharding even hurts because it splits traffic across extra connections.

### 4.1 Frames and Streams Inside HTTP/2

Inside one HTTP/2 connection every request and response is a **stream** with its own number. Streams started by the client use odd numbers. Each stream is cut into **frames** and frames from different streams are mixed on the wire.

| Frame Type | What It Carries |
|---|---|
| HEADERS | The compressed headers of a request or response |
| DATA | A piece of the body |
| SETTINGS | Connection options such as how many streams may run at once |
| WINDOW_UPDATE | Permission to send more data which is how flow control works |
| RST_STREAM | Cancels one stream without closing the connection |
| PING | Checks that the connection is still alive |

Because each frame names its stream the receiver can put the pieces back together even when they arrive mixed. Flow control works per stream so one large download cannot starve the small requests next to it.

### 4.2 The Problem HTTP/2 Could Not Fix

HTTP/2 still runs on TCP. TCP delivers bytes strictly in order. If one packet is lost TCP holds back every packet after it until the lost one is sent again. All streams share that one TCP connection so a single lost packet stalls every file on the page.

On a clean office network this rarely matters. On a moving train with packet loss it can make HTTP/2 slower than HTTP/1.1 with six separate connections.

![On TCP a lost packet makes later packets wait while on QUIC only the stream that lost data waits](../images/http1-vs-http2-vs-http3/hol.png)

*HOL blocking on TCP compared with QUIC*

---

## 5. HTTP/3 and QUIC

HTTP/3 was published in 2022. It moves HTTP off TCP and onto a new transport called **QUIC** which runs over UDP. QUIC rebuilds the useful parts of TCP such as reliability and congestion control but with a better design for the modern web.

- **Independent streams:** QUIC knows about streams. A lost packet only delays the stream it belonged to and every other file keeps flowing.
- **Faster setup:** TLS 1.3 is built into QUIC. A new connection is ready after one round trip instead of two.
- **0-RTT resumption:** a returning client can send its first request together with the handshake.
- **Connection migration:** a QUIC connection is identified by an ID and not by IP and port. When a phone moves from Wi-Fi to mobile data the connection survives.
- **QPACK:** header compression redesigned so streams do not block each other.

The biggest everyday win is the shorter setup. The figure compares how many round trips each transport spends on setup.

![A TCP connection needs two round trips of setup while QUIC needs one and a resumed QUIC connection needs none](../images/http1-vs-http2-vs-http3/handshakes.png)

*Setup round trips for each transport*

### 5.1 Inside QUIC

QUIC rebuilds what TCP and TLS did together but inside one protocol that runs on UDP. A few design choices explain most of its benefits.

- **Connection IDs:** each connection is named by an ID chosen by the endpoints. A phone that changes its IP address keeps the same connection.
- **Loss recovery per stream:** QUIC tracks which stream each lost packet belonged to and resends only that data. Other streams keep delivering.
- **Encryption everywhere:** almost the whole packet is encrypted including most transport details. Middle boxes cannot inspect or tamper with it.
- **Runs in user space:** QUIC usually lives in the application or a library rather than the operating system kernel so browsers and servers can update it quickly.
- **Port 443 over UDP:** HTTP/3 normally uses the same port number as HTTPS but over UDP instead of TCP.

### 5.2 The Trade Offs

HTTP/3 is not free. Some company and public networks block or slow down UDP so browsers must fall back to HTTP/2. QUIC also runs in user space and encrypts more of each packet so it can use more CPU on busy servers.

The 0-RTT feature carries a security risk. An attacker can capture and replay that first request. Servers should only accept 0-RTT data for safe and idempotent requests such as a GET for a product page.

---

## 6. Side by Side

This table is the quickest way to remember the differences in an interview.

| Feature | HTTP/1.1 | HTTP/2 | HTTP/3 |
|---|---|---|---|
| Published | 1997 | 2015 | 2022 |
| Transport | TCP | TCP | QUIC on UDP |
| Message format | Text | Binary frames | Binary frames |
| Requests per connection at once | One | Many streams | Many streams |
| Header compression | None | HPACK | QPACK |
| HOL blocking | At HTTP and TCP level | At TCP level only | Removed |
| Round trips before the first request with TLS 1.3 | 2 | 2 | 1 or 0 on resume |
| Survives a network change | No | No | Yes |

---

## 7. A Worked Example

Let us estimate how long Priya waits for the 60 small files. We assume a round trip of 100 ms and files small enough that transfer time is tiny. Real pages also face bandwidth limits and TCP slow start so treat these as simple estimates.

> 💡 **Dry Run**
> 
> - **HTTP/1.1:** the browser opens 6 connections and each needs 2 round trips for TCP and TLS so setup takes 200 ms. Each connection then fetches files one at a time. 60 files over 6 connections means 10 rounds of 100 ms which adds 1,000 ms. The total is about 1.2 seconds.
> - **HTTP/2:** one connection needs the same 200 ms setup. All 60 requests go out together as streams and come back in about one round trip. The total is about 300 ms.
> - **HTTP/3:** QUIC needs only one round trip of 100 ms to set up. The 60 streams take about one more round trip. The total is about 200 ms.
> - **HTTP/3 on a repeat visit:** with 0-RTT the requests ride along with the handshake. The total can drop to about 100 ms.

| Version | Setup | Rounds of 100 ms for 60 Files | About |
|---|---|---|---|
| HTTP/1.1 | 200 ms | 10 rounds | 1,200 ms |
| HTTP/2 | 200 ms | 1 round | 300 ms |
| HTTP/3 | 100 ms | 1 round | 200 ms |
| HTTP/3 with 0-RTT | Shared | 1 round | 100 ms |

Now add some packet loss on the train. With HTTP/2 every lost packet freezes all 60 streams for at least one extra round trip. With HTTP/3 only the file that lost a packet waits. That is why HTTP/3 helps most on poor mobile networks.

---

## 8. How Clients and Servers Agree on a Version

The browser and server must agree on a version before any request is sent. This happens automatically.

- **ALPN:** during the TLS handshake the client lists the versions it supports and the server picks one. This is how HTTP/2 gets chosen.
- **Alt-Svc and DNS records:** a server tells the browser that HTTP/3 is available on a UDP port. The browser tries QUIC on the next connection.
- **Fallback:** if QUIC fails because UDP is blocked the browser quietly uses HTTP/2 over TCP.

### 8.1 Where Each Version Fits in a System

In most designs the CDN or load balancer at the edge speaks HTTP/2 and HTTP/3 to users. Behind the edge the choice depends on the traffic.

| Link | Common Choice | Why |
|---|---|---|
| Browser or app to CDN | HTTP/3 with HTTP/2 fallback | Mobile users gain the most from QUIC |
| Load balancer to app servers | HTTP/1.1 or HTTP/2 | Short and reliable links inside a data center |
| Service to service with gRPC | HTTP/2 | gRPC is built on HTTP/2 streams |

---

## 9. Checking and Rolling Out a Version

Most teams do not write HTTP code by hand. They switch versions on at the CDN or load balancer. A careful rollout still matters.

1. **See what is in use today:** open the browser developer tools and add the Protocol column to the network tab. It shows http/1.1 or h2 or h3 for every request.
2. **Turn on HTTP/2 first:** almost every CDN and load balancer supports it with one setting. It needs TLS.
3. **Remove old workarounds:** undo domain sharding and very large bundles that now hurt more than they help.
4. **Turn on HTTP/3 at the edge:** the CDN advertises it and browsers start using it on their next connection.
5. **Watch the numbers:** compare page load time and error rate for users on each version and watch how often browsers fall back from HTTP/3.

---

## 10. Common Mistakes

These mistakes come up both in real systems and in interviews.

- **Keeping old HTTP/1.1 tricks:** domain sharding and huge bundles can make HTTP/2 slower.
- **Thinking HTTP/2 removed HOL blocking fully:** it removed it at the HTTP level only and TCP still has it.
- **Turning on HTTP/3 without a fallback:** users on networks that block UDP would fail to connect.
- **Accepting 0-RTT for payments:** replayed early data could repeat a non idempotent request.
- **Expecting big wins for one large file:** the newer versions shine with many small requests and lossy links.

---

## 11. Questions Interviewers Ask

These questions come up when a design involves web performance or mobile users.

- **What is head of line blocking?** When one slow or lost item makes everything behind it wait. HTTP/1.1 has it at the HTTP level and HTTP/2 still has it at the TCP level.
- **Why did HTTP/3 move to UDP?** TCP cannot deliver streams independently. Building QUIC on UDP let designers add per stream delivery and faster handshakes without waiting for every operating system to change TCP.
- **Does HTTP/2 need TLS?** The standard allows plain text but browsers only use HTTP/2 over TLS so in practice yes.
- **What does a server need to change for HTTP/2?** Usually nothing in the application. The web server or CDN handles the framing.
- **When does HTTP/3 help most?** On mobile networks with packet loss and when users switch networks such as Wi-Fi to mobile data.

> **Golden Rule**
> 
> HTTP/2 fixed waiting inside HTTP. HTTP/3 fixed waiting inside TCP. Choose the version based on where your users wait.

---

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| HTTP/1.1 | Text based and one request at a time per connection and about 6 connections per host |
| Old workarounds | Domain sharding and bundling and sprites |
| HTTP/2 | Binary frames and many streams on one TCP connection and HPACK |
| HTTP/2 limit | A lost TCP packet stalls every stream |
| HTTP/3 | QUIC on UDP with independent streams |
| Handshakes | 2 round trips for TCP with TLS 1.3 and 1 for QUIC and 0 on resume |
| Mobile wins | Connection migration and no TCP level blocking |
| Negotiation | ALPN for HTTP/2 and Alt-Svc or DNS records for HTTP/3 |
| 0-RTT caution | Only for safe and idempotent requests |
| Typical setup | HTTP/3 at the edge with fallback and HTTP/2 for gRPC inside |
