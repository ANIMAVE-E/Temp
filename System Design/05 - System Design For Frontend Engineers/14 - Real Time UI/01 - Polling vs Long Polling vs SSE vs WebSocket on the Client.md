# Polling vs Long Polling vs SSE vs WebSocket on the Client

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client

This lesson opens the Real Time UI module. **Dependency Audits and Lockfiles** closed the security work by pinning what we ship. Now the question changes. How does fresh data reach a page that is already open?

![Four transports from short polling on a timer to long polling and then SSE streaming and WebSocket for two way talk](../images/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client/overview.png)

*Four ways to get fresh data into an open page.*

You will compare short polling and long polling and Server Sent Events and WebSocket from the client side. Then you will learn a simple way to choose and a fallback ladder for networks that fight you.

---

## 1. Understanding the Terms

Learn these words first.

- **Short polling:** The client asks the server for news on a fixed timer.
- **Long polling:** The client asks and the server holds the request open until it has news or a timeout hits.
- **Server Sent Events:** A one way stream from server to client over plain HTTP. The browser API is called `EventSource`.
- **WebSocket:** A full duplex connection where both sides send messages whenever they like.
- **Heartbeat:** A tiny message sent on a schedule to prove a quiet connection is still alive.

> 💡 **Think of It Like This**
> 
> A bride's family in a small town waits for the groom's procession on the wedding evening. One uncle phones the groom's cousin every fifteen minutes to ask where they are.
> 
> A younger cousin tries a different plan. He stands at the end of the lane and runs back only when he sees the band or when it gets dark. Then he goes straight back.
> 
> Soon the drums can be heard from three streets away. Nobody has to ask any more. Finally the two families open a video call and talk both ways while the procession moves.
> 
> **The phone calls are short polling. The cousin at the corner is long polling. The drums are SSE because news flows one way. The video call is a WebSocket.**

---

## 2. Short Polling and Long Polling

Both use normal HTTP requests. They differ in who waits.

![Short polling asks on a timer and gets many empty replies while long polling holds the request open until data or a timeout](../images/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client/polling.png)

*Short polling waits on the client and long polling waits on the server.*

Short polling is the easiest thing to build. It works through every proxy. The cost is waste. With a 15 second timer a message can sit for almost 15 seconds before the page sees it. On a phone each request also wakes the radio and that drains battery and prepaid data.

Always pause polling when the tab is hidden. The Page Visibility API tells you when the user switches away.

```js
let timer = null;

async function refresh() {
  const res = await fetch("/api/queue", { credentials: "include" });
  renderQueue(await res.json());
}

function startPolling() {
  stopPolling();
  refresh();
  timer = setInterval(refresh, 15000);
}

function stopPolling() {
  clearInterval(timer);
  timer = null;
}

document.addEventListener("visibilitychange", () => {
  if (document.hidden) stopPolling();
  else startPolling();
});

startPolling();
```

Long polling feels close to instant because the server answers the moment news arrives. It also passes through old proxies that break newer protocols. Each message still pays for a full request and response with headers. The client must ask again immediately or it misses the next event.

---

## 3. Server Sent Events and WebSocket

These two keep one connection open so the server can push.

![SSE is one way over plain HTTP with built in reconnect while WebSocket is two way with its own framing and needs your own reconnect code](../images/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client/push.png)

*SSE is simpler and WebSocket is more flexible.*

An SSE response uses the `text/event-stream` content type. Each message can carry an event name and an id. If the connection drops the browser reconnects by itself and sends the last id in a `Last-Event-ID` header so the server can resume.

```js
const source = new EventSource("/api/queue/stream", { withCredentials: true });

source.addEventListener("position", (e) => {
  renderPosition(JSON.parse(e.data));
});

source.addEventListener("error", () => {
  showBanner(source.readyState === EventSource.CONNECTING ? "Reconnecting" : "Offline");
});
```

The native `EventSource` cannot set custom headers. So auth usually rides on a cookie. Old advice warns about six connections per host. That limit only bites on HTTP/1.1 because HTTP/2 multiplexes many streams over one connection.

A WebSocket gives full duplex messages with frames of a few bytes. It supports binary data. You must build reconnect with backoff and a heartbeat and auth on connect yourself. Some corporate proxies block the upgrade. Messages also skip HTTP caching completely.

WebTransport is the newer option on HTTP/3. Browser support is still uneven so treat it as a future choice.

> **Golden Rule**
> 
> Golden Rule: Pick the simplest transport that meets your latency need. Every step up the ladder adds code you must own.

---

## 4. Choosing the Right Transport

Ask a few questions in order.

![Decision tree that picks WebSocket when the client sends often and polling when seconds do not matter and SSE otherwise](../images/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client/choose.png)

*Direction first and then speed.*

| Feature | Good fit | Why |
|---|---|---|
| Dashboard refresh | Short polling every 30 seconds | A small delay is fine and caching still works |
| Notifications and live scores | SSE | News flows one way and reconnect is free |
| Chat and multiplayer games | WebSocket | Both sides send often with low delay |
| Collaborative editing | WebSocket | Every keystroke goes both ways |

Also weigh your infrastructure and mobile battery. A fallback ladder keeps users connected when the network blocks something. Try WebSocket first if you need it. Fall back to SSE or long polling. Use short polling as the last resort.

---

## 5. A Real Story: The Truck Queue That Drained Every Phone

A cooperative sugar factory in Phaltan in Maharashtra runs a web app for farmers who bring cane by tractor and truck.

Frontend lead Pradnya Kharwade owned the queue page. Developer Sarang Dhamale built the token screen. Atharva Phadtare handled support calls from the weighbridge office.

> 💡 **Step by Step**
> 
> - Farmers waited all night and the page polled for their queue position every five seconds.
> - Atharva got calls about hot phones and data packs that ran out before sunrise.
> - Sarang found tabs in pockets still polling because nothing checked page visibility.
> - Pradnya moved queue updates to SSE with event ids and kept slow polling as a paused fallback.
> - After a weak signal drop the stream resumed from the last id and no token call was missed.

![Three problems at the Phaltan sugar factory app with the cause and the fix for each](../images/polling-vs-long-polling-vs-sse-vs-websocket-on-the-client/story.png)

*One stream replaced thousands of empty requests.*

---

## 6. Comparing the Four in Node

This Node.js 18 script uses no packages. It models 12 server events across 10 minutes with fixed header sizes as assumptions.

```js
const WINDOW = 600;
const events = [22, 64, 71, 138, 205, 251, 266, 340, 402, 455, 530, 588];
const LATENCY = 0.05;
const REQ_HEADERS = 700;
const RES_HEADERS = 300;
const SSE_FRAME = 28;
const WS_FRAME = 2;
const HEARTBEAT = 30;

const shortPolling = (every) => {
  let requests = 0, idle = 0, bytes = 0, totalDelay = 0, next = 0;
  for (let t = every; t <= WINDOW; t += every) {
    requests++;
    bytes += REQ_HEADERS + RES_HEADERS;
    let got = 0;
    while (next < events.length && events[next] <= t) {
      totalDelay += t - events[next] + LATENCY;
      next++;
      got++;
    }
    if (got === 0) idle++;
  }
  return { requests, idle, bytes, delay: totalDelay / events.length };
};

const longPolling = (timeout) => {
  let requests = 0, idle = 0, bytes = 0, totalDelay = 0, next = 0, t = 0;
  while (t < WINDOW) {
    requests++;
    bytes += REQ_HEADERS + RES_HEADERS;
    const deadline = Math.min(t + timeout, WINDOW);
    if (next < events.length && events[next] <= deadline) {
      const at = Math.max(events[next], t);
      totalDelay += at - events[next] + LATENCY;
      next++;
      t = at + 2 * LATENCY;
    } else {
      idle++;
      t = deadline;
    }
  }
  return { requests, idle, bytes, delay: totalDelay / events.length };
};

const sse = () => {
  const pings = Math.floor(WINDOW / HEARTBEAT);
  const bytes = REQ_HEADERS + RES_HEADERS + events.length * SSE_FRAME + pings * 3;
  return { requests: 1, idle: 0, bytes, delay: LATENCY };
};

const webSocket = () => {
  const pings = Math.floor(WINDOW / HEARTBEAT);
  const bytes = REQ_HEADERS + 250 + events.length * WS_FRAME + pings * (6 + 2);
  return { requests: 1, idle: 0, bytes, delay: LATENCY };
};

const rows = [
  ["short polling 15s", shortPolling(15)],
  ["long polling 30s hold", longPolling(30)],
  ["SSE EventSource", sse()],
  ["WebSocket", webSocket()],
];

console.log(`Stream: ${events.length} server events in ${WINDOW / 60} minutes`);
console.log(`Assumed headers: request ${REQ_HEADERS} B, response ${RES_HEADERS} B, one way latency ${LATENCY * 1000} ms`);
console.log("");
console.log("transport               requests  idle  avg delay  overhead");
for (const [name, r] of rows) {
  console.log(
    `${name.padEnd(22)}  ${String(r.requests).padStart(8)}  ${String(r.idle).padStart(4)}  ${(r.delay.toFixed(2) + " s").padStart(9)}  ${(r.bytes.toLocaleString("en-US") + " B").padStart(8)}`
  );
}
console.log("");
const sp = rows[0][1];
console.log(`Short polling: ${sp.idle} of ${sp.requests} requests came back empty`);
console.log(`Long polling: ${rows[1][1].requests} requests for ${events.length} events`);
console.log(`WebSocket overhead is ${(sp.bytes / rows[3][1].bytes).toFixed(1)}x smaller than short polling`);
```

Save it as transports.mjs and run `node transports.mjs` to see this output.

```plaintext
Stream: 12 server events in 10 minutes
Assumed headers: request 700 B, response 300 B, one way latency 50 ms

transport               requests  idle  avg delay  overhead
short polling 15s             40    29     7.38 s  40,000 B
long polling 30s hold         27    15     0.05 s  27,000 B
SSE EventSource                1     0     0.05 s   1,396 B
WebSocket                      1     0     0.05 s   1,134 B

Short polling: 29 of 40 requests came back empty
Long polling: 27 requests for 12 events
WebSocket overhead is 35.3x smaller than short polling
```

Short polling made 40 requests and 29 came back empty. Its average delay was over seven seconds. Long polling cut the delay to network latency but still paid headers on 27 requests. SSE and WebSocket each used one connection with tiny frames.

---

## 7. Common Mistakes

These show up in many real time pages.

- **Polling in hidden tabs.** Battery and data burn while nobody looks.
- **Choosing WebSocket for one way news.** SSE gives reconnect and resume for free.
- **Putting tokens in the stream URL.** URLs end up in logs. Use cookies or a short lived ticket.
- **No heartbeat on a WebSocket.** A dead connection looks alive for minutes.
- **No fallback.** One blocked upgrade leaves users with a frozen page.

---

## 8. Interview Questions

Expect these when a design needs live data.

| Question | Short Answer |
|---|---|
| When is short polling fine? | When a delay of many seconds is acceptable and updates are rare. |
| How does long polling differ? | The server holds the request until news or a timeout arrives. |
| Why pick SSE over WebSocket? | One way data with built in reconnect over plain HTTP. |
| How does SSE resume after a drop? | The browser sends the last event id and the server replays from there. |
| What must you add to WebSocket? | Reconnect with backoff and heartbeats and auth. |
| Is the six connection limit real? | Only on HTTP/1.1 since HTTP/2 multiplexes streams. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

- Short polling is simple but wastes requests and adds delay.
- Pause polling when the page is hidden.
- Long polling is near real time but pays headers per message.
- SSE pushes one way over HTTP and reconnects with event ids.
- WebSocket is two way and needs your own reconnect and heartbeat.
- Choose by direction and frequency and latency and battery.
- Keep a fallback ladder down to short polling.

The next lesson is **Designing a Real Time Client Layer**.
