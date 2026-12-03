# Realtime Updates

Difficulty: **Easy** · Plan: free · By Himanshu Singour

> Push live data to clients instantly using WebSockets, SSE, or long-polling.

Source: https://algorithmxlr8.io/system-design/interview-pattern/realtime-updates

## 1. What are Realtime Updates?

**Realtime updates means the server pushes new data to clients the moment it happens**, instead of waiting for clients to ask. Chat messages, live scores, notifications, stock prices, collaborative cursors: all the same problem.

![Diagram: a server-side data change needs to reach the client -- pulling repeatedly versus the server pushing instantly](images/realtime-updates/1785234559982-176107505.png)

Plain HTTP was built for request and response: the client asks, the server answers, the connection closes. Everything in this topic is a technique for working around that, from cheap tricks to full duplex connections.

> **One line definition:** deliver server side events to connected clients instantly, using polling, long polling, SSE, or WebSockets, and scale it with a pub/sub backbone.

Each technique was invented to fix a specific limitation of the one before it. Polling wasted requests, long polling wasted a connection per client, and SSE and WebSockets finally gave the server a real way to push data down an already-open connection.

> **The core tradeoff to remember:** every technique here trades some combination of latency, server resource cost, and implementation complexity. There is no free option, only the right cost for your specific update frequency and interactivity needs.

---

## 2. Option 1: Short Polling

The simplest possible approach: the client asks "anything new?" on a timer, every few seconds.

![Sequence diagram: short polling -- client repeatedly asks the server for updates on a fixed timer, most responses come back empty](images/realtime-updates/1785234562396-97529909.png)

- **Pros:** trivially simple, plain HTTP, works everywhere, stateless servers.
- **Cons:** updates arrive late (up to one full interval), and most requests return nothing, pure waste at scale.
- **Use when:** updates matter every few minutes, not seconds: a dashboard refreshing, an email unread count.

#### 2.1 The real cost, in numbers

Say 100,000 users poll every 5 seconds for new notifications, and on average only 1 in 50 polls actually finds something new.

```text
100,000 users x (1 request / 5 sec) = 20,000 requests/sec
Of those, 98% return "nothing new": 19,600 wasted requests/sec
Only 400 requests/sec carry an actual update
```

That is **nearly twenty thousand pointless requests every second**, each still costing a connection, a database or cache lookup, and a response. This is exactly why polling intervals are a tuning knob: shorter feels more real-time but multiplies the waste linearly.

#### 2.2 Adaptive polling

A middle-ground refinement: adapt the polling interval based on recent activity. If a user has been getting updates frequently, poll more often for the next minute; if nothing has arrived in a while, back off to a slower interval. This captures some of long polling responsiveness without holding a connection open.

---

## 3. Option 2: Long Polling

A clever upgrade: the client asks, and the server **holds the request open** until it actually has something to say, then responds. The client immediately asks again.

![Sequence diagram: long polling -- the server holds the request open until an update is ready, then the client immediately reconnects](images/realtime-updates/1785234564114-81540958.png)

- **Pros:** near instant delivery over plain HTTP, works through old proxies and firewalls.
- **Cons:** one held connection per client eats server resources; reconnect after every message adds overhead.
- **Use when:** you need push but cannot use WebSockets or SSE, or as a fallback.

#### 3.1 Server-side implementation sketch

```javascript
// simplified long-poll handler
app.get('/updates', async (req, res) => {
  const timeout = 30000; // give up after 30s, client reconnects
  const update = await waitForUpdate(req.user.id, timeout);
  if (update) {
    res.json(update);
  } else {
    res.status(204).end(); // nothing new, client reconnects immediately
  }
});
```

The server does not just sit doing nothing, it typically subscribes to an internal event (a pub/sub channel keyed by user id) and resolves the held request the moment something relevant arrives, or times out and responds empty after a bounded wait.

---

## 4. Option 3: Server-Sent Events (SSE)

**One HTTP request, and the server keeps the response open forever, streaming events down it.** One direction only: server to client.

![Sequence diagram: Server-Sent Events -- one open connection streams events one-way from server to client](images/realtime-updates/1785234565699-558838905.png)

```javascript
// browser side: three lines
const es = new EventSource('/api/notifications/stream');
es.onmessage = (e) => showNotification(JSON.parse(e.data));
// auto-reconnects on drop, sends Last-Event-ID to resume
```

- **Pros:** plain HTTP, automatic reconnection with resume built into the browser, very simple server side.
- **Cons:** one way only; client to server messages need normal HTTP requests on the side.
- **Use when:** the flow is server to client: notifications, live scores, dashboards, AI token streaming (this is what ChatGPT style streaming uses).

#### 4.1 The wire format

SSE has an extremely simple text-based wire format, which is part of why browsers can implement automatic reconnection and resumption without any custom client library.

```text
id: 42
event: notification
data: {"message": "New comment on your post"}

id: 43
data: {"message": "Someone liked your photo"}

```

- The optional id field is what enables resume: on reconnect, the browser automatically sends Last-Event-ID: 42 so the server can replay anything missed.
- **This is exactly the mechanism behind AI chat streaming** (ChatGPT and similar): each token generated by the model is sent as one SSE data line, appended to the response in real time as it streams.

One limitation worth naming: browsers historically capped the number of simultaneous SSE connections to the same domain (around 6 in older HTTP/1.1 setups). HTTP/2 removes this limit by multiplexing many streams over one connection, which is part of why SSE became far more practical after HTTP/2 became widespread.

---

## 5. Option 4: WebSockets

**The full answer: one persistent connection where both sides can send at any time.** The client starts with a normal HTTP request that upgrades into a two way socket.

![Sequence diagram: WebSocket handshake upgrades to a full-duplex connection where either side can send messages at any time](images/realtime-updates/1785234567292-912930303.png)

- **Pros:** lowest latency, true two way, tiny per message overhead.
- **Cons:** stateful connections make scaling and load balancing harder; you own reconnection and resume logic; some corporate proxies interfere.
- **Use when:** chat, multiplayer games, collaborative editing, trading: anything with frequent client to server AND server to client traffic.

#### 5.1 Authentication over a persistent connection

Unlike normal HTTP requests, a WebSocket connection is opened once and reused for potentially hours, so **authentication cannot rely on a header sent with every request**, there is no "every request" anymore.

- Common approach: pass a short-lived token as a query parameter or the first message right after the connection upgrades, then validate and bind that connection to a user.
- If the token expires while the connection is still open, the server can force a reconnect with a fresh token rather than trying to re-authenticate mid-stream.

#### 5.2 Keeping connections alive: ping and pong

A network can silently drop a connection (a phone switching from WiFi to cellular, a laptop sleeping) without either side immediately noticing, TCP alone can take minutes to detect this. **Application-level ping and pong messages** every 20 to 30 seconds catch this far faster, so dead connections get cleaned up and clients reconnect quickly instead of silently missing updates.

#### 5.3 Message format: JSON vs binary

For low-frequency updates (a chat message every few seconds), JSON is simple and perfectly fine. **For high-frequency updates** (multiplayer game state at 60 updates per second, real-time trading prices), the parsing and bandwidth overhead of JSON adds up, and binary formats like Protocol Buffers or MessagePack become worth the added complexity.

#### 5.4 A concrete use case: real-time multiplayer games

Multiplayer games are the most latency-sensitive realtime use case that exists. The pattern: the server holds the single authoritative game state, clients send input (not their own position, to prevent cheating), and the server broadcasts the resulting state to all relevant players many times per second over a WebSocket, or often a raw UDP-based protocol when even WebSocket overhead is too much.

WebSockets also face a similar historical constraint: some corporate proxies and older infrastructure block the protocol upgrade entirely, which is precisely why production systems implement a fallback chain (WebSocket, then SSE, then long polling) rather than assuming WebSockets will always be available.

---

## 6. The Real Challenge: Scaling Connections

One server can hold tens of thousands of open connections. A million connected users means **many servers, and a message must reach the exact server holding its recipient.**

![Diagram: scaling realtime connections with dumb connection servers behind a pub/sub backbone that routes each message to the server holding the recipient socket](images/realtime-updates/1785234569105-105004011.png)

1. Connection servers do one job: hold sockets. They keep no business logic.
2. A pub/sub backbone (Redis pub/sub, Kafka) connects them: each server subscribes to the channels of its connected users.
3. When a message for user X arrives anywhere, it is published once; the server holding X delivers it down the socket.
4. Sticky routing or a connection registry maps user to server for direct sends.

> **Heartbeats and reconnection**
> 
> Dead connections do not announce themselves. Servers ping every few seconds and drop silent sockets. Clients auto reconnect with exponential backoff and jitter, then resume from a last seen event id so nothing is missed. Every production realtime system has these four: heartbeat, backoff, jitter, resume.

#### 6.1 Presence: knowing who is online

A very common feature riding on top of this infrastructure: showing which users are currently online. This needs its own small piece of design.

- On connect, mark the user online in a shared presence store (Redis is typical, with a short TTL).
- On disconnect, do not mark offline instantly, wait a short grace period (a few seconds) to absorb quick reconnects from flaky networks, avoiding an online/offline flicker.
- Friends or team members subscribe to presence changes the same way they subscribe to messages: through the pub/sub backbone.

#### 6.2 A real architecture: Slack-scale realtime

At real scale, the connection-holding layer (gateways) is kept deliberately dumb and separate from business logic (presence, routing, message history), so each can be scaled and deployed independently. This separation is the same pattern from the fanout topic applied specifically to persistent connections.

#### 6.3 Handling reconnection gracefully

A mobile app moving from WiFi to cellular, a laptop waking from sleep, a brief network blip: **disconnection is not the exception, it is a routine event** that must be handled gracefully, not treated as an error state.

1. Client detects the connection dropped (missed pings, or the socket close event fires).
2. Client waits with exponential backoff and jitter (the same pattern used for retries anywhere else) before attempting to reconnect.
3. On reconnect, the client sends its last known event id or timestamp.
4. The server replays anything the client missed while disconnected, so no messages are silently lost.

> **Design for offline from the start**
> 
> Any realtime UI should assume the connection can drop at any moment and show a subtle "reconnecting..." indicator rather than freezing or showing stale data as if it were current. This single UX decision prevents most user complaints about realtime features feeling broken.

#### 6.4 Sticky sessions vs stateless gateways

1. Sticky sessions: the load balancer always routes a given client back to the same gateway server, simple, but that server holding many sessions becomes a scaling and failover concern.
2. Stateless gateways with a shared backbone: any gateway can serve any client because all real state lives in the pub/sub layer and a shared connection registry, more moving parts, but any gateway can be added, removed, or restarted freely.

This is why a load balancer in front of a WebSocket fleet needs sticky sessions or a shared connection registry (often backed by Redis pub/sub), a client reconnecting mid-session must be routed back to a server that knows about it, or informed which server now owns its connection state.

---

## 7. Choosing Between Them

![Decision flowchart: choosing between short polling, long polling, SSE, and WebSockets based on update frequency and directionality](images/realtime-updates/1785234570646-581944037.png)

- **Every few minutes is fine:** short polling. Do not over engineer.
- **Server to client stream:** SSE. Simplest push that scales.
- **True two way, low latency:** WebSockets.
- **Restrictive environments:** long polling as the fallback.

#### 7.1 Load testing realtime systems

Realtime systems fail differently under load than normal HTTP APIs: the bottleneck is usually **memory per open connection** and file descriptor limits, not CPU. Before shipping, load test with a tool that can simulate real concurrent persistent connections (Artillery, k6, or a custom script), not just request-per-second HTTP benchmarking tools that assume connections close quickly.

- Watch memory growth per 10,000 additional connections, this tells you your real per-server capacity.
- Watch message delivery latency under load, not just connection count, a server can hold connections but still lag on delivery.

#### 7.2 Cost comparison at scale

Cost is rarely discussed but matters in production: polling at high frequency can actually cost MORE in server compute than a WebSocket connection sitting mostly idle, since idle connections consume memory but almost no CPU, while polling constantly wakes up handlers even to return nothing new.

- Polling: cheap per request, expensive in aggregate at high frequency
- Long polling: one held connection per client, moderate memory cost
- SSE and WebSockets: low CPU per idle connection, memory scales with connection count, not request rate

---

## 8. How to Answer This in an Interview

1. Name the mismatch: HTTP is pull, realtime needs push.
2. Walk the ladder: polling, long polling, SSE, WebSockets, with one pro and con each.
3. Pick per use case: SSE for one way streams, WebSockets for chat and games.
4. Scale it: stateless connection servers plus a pub/sub bus to route messages.
5. Finish with reliability: heartbeats, reconnect with backoff and jitter, resume by event id.

#### Common follow-up: "How would you handle 10 million concurrent connections?"

- Each connection costs memory (tens of KB typically), so 10 million connections means careful capacity planning: roughly how many connections per server, times how many servers.
- Horizontally scale gateway servers behind a load balancer that supports sticky, long-lived connections (not round-robin per request).
- The pub/sub backbone (section 6) must itself scale to fan out messages across however many gateway servers exist, this is often the actual bottleneck, not the connection count itself.

The right choice always comes back to one question: does only the server need to talk, or do both sides need to talk, and how many milliseconds of delay can the user actually notice?

## 9. Key Takeaways

![Diagram: the four realtime techniques in order of increasing efficiency and complexity -- short polling, long polling, SSE, WebSockets](images/realtime-updates/1785234572206-933438823.png)

- Realtime = server pushes; HTTP alone only pulls.
- Polling is fine for slow changing data; do not over engineer.
- Long polling fakes push over plain HTTP; good fallback.
- SSE is a one way event stream: notifications, dashboards, AI streaming.
- WebSockets are two way and lowest latency: chat, games, collaboration.
- Scale with dumb connection servers plus a pub/sub routing backbone.
- Heartbeats, backoff, jitter, and resume ids make it production grade.

> **One sentence summary**
> 
> If you remember nothing else: use SSE when only the server needs to push, use WebSockets when both sides need to push, and always plan for reconnection as a normal event, not a failure.

- Polling: simplest, wasteful, fine for slow-changing data
- Long polling: near-instant over plain HTTP, one held connection per client
- SSE: simple one-way server push, automatic reconnection and resume built in
- WebSockets: full two-way, lowest latency, most operational complexity
- Scaling any of these needs stateless connection servers plus a pub/sub backbone
- Presence, authentication, and reconnection are the recurring hard parts across all four techniques
