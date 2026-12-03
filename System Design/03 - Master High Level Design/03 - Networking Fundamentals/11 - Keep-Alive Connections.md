# Keep-Alive Connections

*Master High Level Design › Networking Fundamentals*

Source: https://algorithmxlr8.io/hld/keep-alive-connections

Arjun runs the payment service of a ticket booking app in Kolkata. Every ticket sale calls the bank API to confirm the payment. On a normal day it handles a few hundred calls a minute without trouble.

During a Durga Puja ticket rush the traffic climbs to 2,000 bank calls every second. Response times triple and then the service starts throwing errors that say it cannot assign a port. The bank is healthy. The code has not changed.

The cause is one small setting. The service opens a brand new connection to the bank for every single call and throws it away afterwards.

![Without keep-alive every request repeats the handshake while with keep-alive later requests reuse the first connection](../images/keep-alive-connections/overview.png)

*Paying for a handshake once instead of every time*

This topic explains **keep-alive connections**. Reusing a connection is one of the cheapest performance wins in system design and a misconfigured one causes some of the most confusing production errors.

---

## 1. What Is a Keep-Alive Connection?

Keep-alive means a network connection stays open after a request finishes so that the next request to the same server can reuse it.

Without keep-alive the client opens a connection and sends one request and closes it. With keep-alive the client opens it once and sends many requests over it until it has been idle for some time.

> 💡 **Think of a Phone Call**
> 
> Imagine you need to ask a friend ten small questions. You could call and ask one question and hang up and then dial again for the next one.
> 
> Each call wastes time on dialing and ringing and saying hello. It is far quicker to stay on the line and ask all ten questions in one call.
> 
> **Keep-alive is staying on the line. The setup cost is paid once and every later question is quick.**

---

## 2. What a New Connection Costs

Opening a secure connection is not free. Several steps happen before the first byte of your request is even sent.

| Step | Round Trips | Extra Cost |
|---|---|---|
| TCP three way handshake | 1 | Kernel work on both machines |
| TLS 1.3 handshake | 1 | Key exchange uses noticeable CPU |
| TLS 1.2 handshake | 2 | Older servers still use it |
| TCP slow start | Several | A new connection starts with a small sending window |

With TLS 1.3 a new connection costs at least two round trips before the request. On a 30 ms link that adds 60 ms to a call that would otherwise take 30 ms. A reused connection skips all of it and has already grown its sending window.

### 2.1 Slow Start Makes New Connections Slower

Handshakes are not the only cost. TCP does not know how fast the network is when a connection starts so it begins carefully. Linux sends about 10 packets of data at first which is roughly 14.6 KB. Each round trip that goes well doubles the amount it may send next.

So a 100 KB response on a brand new connection needs about three round trips of data. The first carries about 14.6 KB and the second about 29 KB and the third about 58 KB. A connection that has been in use for a while has already grown its window and can send the same response in one round trip. This is another reason reused connections feel faster.

### 2.2 The Hidden Cost of Closing

Closing a TCP connection also leaves something behind. The side that closes first keeps the socket in a **TIME_WAIT** state for a while so that late packets do not confuse a future connection. On Linux this lasts 60 seconds.

Each outgoing connection also needs a local port. Out of the box Linux gives about 28,000 ports for outgoing connections. Open and close connections fast enough and every port ends up stuck in TIME_WAIT. New calls then fail with the error Arjun saw.

---

## 3. How Keep-Alive Works in HTTP

In HTTP/1.0 keep-alive was optional and the client had to request it. Since HTTP/1.1 connections are persistent unless one side sends **Connection: close**. HTTP/2 and HTTP/3 go further and send many requests over one connection at the same time.

A connection does not stay open forever. Both sides close it when it has been idle too long or has served enough requests. Servers often announce this with a header such as **Keep-Alive: timeout=5, max=1000**.

### 3.1 Client Side Connection Pools

Services rarely manage connections by hand. HTTP clients keep a **connection pool** for each host. A request borrows an idle connection from the pool and returns it when the response is read.

- **Pool size:** the maximum number of open connections to one host.
- **Idle timeout:** how long an unused connection stays in the pool.
- **Max lifetime:** the age after which a connection is replaced even if it is busy.
- **Wait timeout:** how long a request waits for a free connection before failing.

Here is what happens inside the client for every pooled request.

1. The code asks the pool for a connection to the bank API host.
2. If an idle connection exists the pool checks that it has not been idle too long and hands it over.
3. If none is idle and the pool is below its size limit it opens a new connection.
4. If the pool is full the request waits until a connection comes back or the wait timeout passes.
5. The request is sent and the full response is read.
6. The connection goes back to the pool for the next request.

![Requests borrow idle connections from a pool of 100 to call the bank API and return them after reading the response while extra requests wait](../images/keep-alive-connections/pool.png)

*A connection pool lends connections and takes them back*

A pool also smooths out bursts. If 120 calls arrive at the same instant and the pool has 100 connections the extra 20 wait a few milliseconds for a connection to come back. They do not open 20 new connections that would each pay the handshake cost.

### 3.2 Server Side Settings

Servers decide how long they keep an idle client connection open. Defaults differ a lot between tools. Node.js waits 5 seconds and NGINX waits 75 seconds and the AWS Application Load Balancer waits 60 seconds. These differences matter a great deal as section 5 shows.

---

## 4. A Worked Example

Let us fix Arjun's service. The bank API is 30 ms away and the service makes 2,000 calls per second during the rush.

> 💡 **Dry Run**
> 
> - **Without keep-alive each call** spends 30 ms on the TCP handshake and 30 ms on TLS 1.3 and 30 ms on the request. That is 90 ms per call.
> - **Ports run out:** 2,000 closed connections per second each sit in TIME_WAIT for 60 seconds. That needs 2,000 × 60 = 120,000 ports but only about 28,000 exist. They run out in about 14 seconds.
> - **With keep-alive each call** reuses an open connection and takes only the 30 ms request time.
> - **Size the pool:** 2,000 calls per second × 0.03 seconds each means about 60 calls are in flight at any moment. A pool of 100 connections covers that with headroom.
> - **Check the load:** each of the 100 connections carries 20 calls per second. At 30 ms each it is busy 600 ms of every second.

| Measure | New Connection Per Call | Keep-Alive Pool of 100 |
|---|---|---|
| Time per call | 90 ms | 30 ms |
| Handshakes per second | 2,000 | Close to 0 |
| Sockets in TIME_WAIT | Up to 120,000 needed | Very few |
| Result during the rush | Port errors in about 14 s | Stable |

The bank API and the code stayed the same. One client setting cut each call by two thirds and removed the port errors.

---

## 5. The Timeout Trap

Keep-alive needs both ends to agree on when a connection is dead. When they disagree users see random errors that are very hard to trace.

Picture a load balancer that keeps idle connections to app servers for 60 seconds. The app server closes idle connections after 5 seconds. For a short moment the load balancer still believes a closed connection is open and sends a request on it.

![The app server closes an idle connection that the load balancer still reuses and the client gets a 502 error](../images/keep-alive-connections/timeout-trap.png)

*When the server times out first the load balancer returns 502*

The fix is simple. The server behind a proxy must keep idle connections open **longer** than the proxy does. If the load balancer waits 60 seconds set the app server to something like 65 seconds.

---

## 6. The Costs of Keeping Connections Open

Keep-alive is not free either. Long lived connections bring their own problems.

- **Idle resources:** every open connection uses memory and a file handle. Thousands of idle mobile clients can exhaust a server.
- **Uneven load after scaling:** clients keep using old connections so a server added by the autoscaler may get almost no traffic. A max lifetime or max requests per connection spreads the load again.
- **Stale connections:** a firewall or NAT box may silently drop a connection that sat idle. The next request on it hangs until a timeout.

### 6.1 HTTP Keep-Alive and TCP Keepalive Are Different

The names are similar but the jobs are not.

|  | HTTP Keep-Alive | TCP Keepalive |
|---|---|---|
| Purpose | Reuse a connection for many requests | Detect a dead peer on an idle connection |
| Works at | Application layer | Transport layer |
| How | Do not close after the response | Send small probe packets when idle |
| Linux default timing | Set by the server | First probe after 2 hours idle |

---

## 7. Keep-Alive Along the Whole Path

A single user request often crosses several hops. Each hop has its own connections and its own keep-alive settings.

| Hop | Who Opens the Connection | What to Reuse |
|---|---|---|
| Phone to CDN | The browser or app | HTTP/2 or HTTP/3 connections to the edge |
| CDN to load balancer | The CDN | Long lived origin connections |
| Load balancer to app server | The load balancer | A pool per server with a long idle timeout |
| App server to other services | The app's HTTP or gRPC client | One shared client per destination |
| App server to database | The database driver | A database connection pool |

Database connections are even more expensive than HTTP ones because the database creates a process or thread and memory for each. The **Connection Pooling** topic covers database pools in depth.

### 7.1 The gRPC Load Balancing Trap

gRPC runs over HTTP/2 and keeps one connection open for a very long time. Every call from that client travels over the same connection. If a simple layer 4 load balancer sits in between it balances connections and not calls. One busy client then sends all its calls to one server while new servers get nothing.

The fix is to balance per call. Teams use a layer 7 proxy such as Envoy or client side load balancing that keeps connections to many servers. A max connection age on the server also forces clients to reconnect and spread out from time to time.

---

## 8. Settings That Work Well

Exact numbers depend on traffic but these starting points avoid the common traps.

| Setting | Starting Point | Reason |
|---|---|---|
| Server idle timeout behind a proxy | Longer than the proxy such as 65 s behind a 60 s load balancer | Avoids the 502 race |
| Client idle timeout | Shorter than the server | The client should give up first |
| Max connection lifetime | 5 to 15 minutes | Spreads load after scaling and DNS changes |
| Pool size | Calls per second × seconds per call plus 50% headroom | Covers normal load and short bursts |
| Pool wait timeout | A little above normal latency | Fails fast when the pool is exhausted |

---

## 9. Monitoring Connections

Connection problems hide well. A few numbers bring them into view.

- **New connections per second:** a high number means reuse is broken somewhere.
- **Sockets in TIME_WAIT:** the Linux command ss -s shows the count. A count near the port limit is a warning.
- **Pool wait time:** rising wait time means the pool is too small or calls got slower.
- **502 errors at the load balancer:** a steady trickle often points to the timeout trap.
- **Connections per backend server:** big differences point to the gRPC trap or missing max lifetime.

---

## 10. Common Mistakes

These show up again and again in production incidents.

- **Creating a new HTTP client per request:** each client gets its own empty pool so nothing is ever reused.
- **Not reading the response body:** many clients only return a connection to the pool after the body is fully read.
- **Server timeout shorter than the proxy timeout:** this causes the random 502 errors from section 5.
- **A pool that is too small:** requests queue for a connection and latency rises with no clear reason.
- **No max lifetime:** traffic stays stuck on old servers after scaling or a DNS change.

---

## 11. Questions Interviewers Ask

Keep-alive rarely gets its own question. It comes up as a follow up when you discuss latency or service to service calls.

- **Why reuse connections?** A new TLS connection costs at least two round trips and CPU for the key exchange. Reuse skips both and avoids running out of ports.
- **What is TIME_WAIT and why does it matter?** The side that closes a TCP connection keeps it for about 60 seconds on Linux. Opening and closing fast can use up every local port.
- **How do you size a connection pool?** Calls per second times the time per call gives the connections in use. Add headroom for bursts.
- **Why do random 502 errors appear behind a load balancer?** The server behind the load balancer drops idle connections first. Make the server timeout longer than the load balancer timeout.
- **How does gRPC change load balancing?** Long lived HTTP/2 connections need per call balancing through a layer 7 proxy or the client.

> **Golden Rule**
> 
> Along any chain of proxies each hop should keep idle connections open longer than the hop in front of it. The side that sends requests must always be the first to give up on an idle connection.

---

## 12. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Definition | Keep a connection open and reuse it for many requests |
| Cost of new | TCP plus TLS 1.3 is two round trips plus CPU |
| Closing cost | TIME_WAIT holds a port for about 60 seconds on Linux |
| Default | HTTP/1.1 connections stay open unless Connection: close is sent |
| Pools | Size and idle timeout and max lifetime and wait timeout |
| Pool sizing | Calls per second × time per call plus headroom |
| Timeout rule | The server waits longer than the proxy in front of it |
| gRPC | Balance per call because connections live long |
| Not the same | TCP keepalive probes dead peers and HTTP keep-alive reuses connections |
| Watch | New connections per second and TIME_WAIT and pool wait and 502s |
