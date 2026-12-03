# WebSocket Client, Reconnect and Heartbeat

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/websocket-client-reconnect-and-heartbeat

In **Designing a Real Time Client Layer** the connection manager had a state called reconnecting. We never said what happens inside it. That state is where most live apps quietly fail.

![A socket opens with an auth ticket and a heartbeat watches it while the close code decides between retry and stop and backoff with jitter spreads the retries](../images/websocket-client-reconnect-and-heartbeat/overview.png)

*Four jobs keep one socket honest.*

This lesson covers the browser WebSocket API and close codes. Then come backoff with jitter and heartbeats and safe auth. A script then walks a client through drops and an expired ticket.

---

## 1. Understanding the Terms

Learn these words first.

- **Close code:** A number the close event carries that says why the socket ended.
- **Exponential backoff:** Each failed attempt doubles the longest wait before the next one.
- **Full jitter:** The real wait is a random number between zero and that ceiling.
- **Heartbeat:** A small ping and pong pair that proves the link still carries data.
- **Ticket:** A short lived token made only for opening one socket.

> 💡 **Think of It Like This**
> 
> Picture fishing boats off the Konkan shore with a radio link to the harbour office. Every half hour the office asks each boat to check in. A quiet boat is treated as lost even if its radio light still glows.
> 
> After a storm cuts the link every boat wants to call back. If all of them call at the same minute the channel jams and nobody gets through. So each skipper waits a random few minutes and waits longer after every failed call.
> 
> **The check in is the heartbeat. A glowing light with no voice is a half open link. The random wait is full jitter.**

---

## 2. The Browser WebSocket API

The API is small but its error story is thin.

```js
const ws = new WebSocket("wss://live.example.com/feed");
ws.binaryType = "arraybuffer";

ws.onopen = () => ws.send(JSON.stringify({ type: "auth", ticket }));

ws.onmessage = (event) => {
  if (typeof event.data === "string") route(JSON.parse(event.data));
  else routeBinary(new Uint8Array(event.data));
};

ws.onerror = () => {};

ws.onclose = (event) => {
  console.log(event.code, event.reason, event.wasClean);
  decideNextStep(event.code);
};
```

| readyState | Name | Meaning |
|---|---|---|
| 0 | CONNECTING | Handshake still running |
| 1 | OPEN | Frames can flow both ways |
| 2 | CLOSING | Close was started |
| 3 | CLOSED | Done and cannot reopen |

A closed socket is never reused. Reconnecting always means a fresh `new WebSocket(url)` call. The error event carries no detail on purpose. Every decision comes from the close event with its `code` and `reason`. Binary frames arrive as a Blob or an ArrayBuffer based on `binaryType`.

---

## 3. Close Codes Decide the Next Step

Never retry blindly. Read the code first.

![Grid of close codes 1000 and 1001 and 1006 and 1008 and 4001 with the action the client takes for each](../images/websocket-client-reconnect-and-heartbeat/codes.png)

*Each close code maps to one action.*

Code 1006 is the most common. The browser sets it when the link died with no close frame. Codes from 4000 to 4999 belong to your app.

```js
const BASE = 500;
const CAP = 30000;

function nextDelay(attempt) {
  const ceiling = Math.min(CAP, BASE * 2 ** attempt);
  return Math.floor(Math.random() * ceiling);
}

function decideNextStep(code) {
  if (code === 1000 || code === 1008) return stopForGood();
  if (code === 4001) return fetchTicketThenConnect();
  scheduleReconnect(nextDelay(attempt++));
}

window.addEventListener("online", () => connectNow());

document.addEventListener("visibilitychange", () => {
  if (document.hidden) pauseAfter(5 * 60 * 1000);
  else if (state === "paused") connectNow();
});
```

---

## 4. Backoff With Full Jitter

The retry rules from **Request Deduplication, Cancellation and Retry** apply here with a few socket twists.

- **Cap the ceiling.** Waits grow 500 ms then 1 s then 2 s and stop at 30 s.
- **Reset only after a stable link.** Wait for about 60 s of healthy time first.
- **Stop on auth failure.** On 4001 fetch a new ticket and connect once.
- **Skip the wait when the network returns.** The `online` event is a strong hint so connect right away.
- **Pause in hidden tabs.** Close after a few minutes in the background and reopen when the user comes back.

![Two columns compare a fixed one second retry where every tab returns together with full jitter where load arrives slowly](../images/websocket-client-reconnect-and-heartbeat/herd.png)

*Jitter turns a spike into a slope.*

This is the thundering herd problem. A deploy drops every socket at the same instant. Plain doubling keeps every client in step. Random waits break that lockstep.

---

## 5. Heartbeats Catch Dead Links

TCP can stay half open for minutes after a phone changes towers.

The browser answers protocol pings but gives your code no ping API. So you send an app level ping message and expect a pong.

![Every 25 seconds the client sends a ping and either gets a pong within 10 seconds or closes the dead socket and reconnects](../images/websocket-client-reconnect-and-heartbeat/heartbeat.png)

*No pong in time means the socket is gone.*

The server should ping too so it can free sockets of vanished clients. Many proxies also cut a quiet link after about 60 s.

> **Golden Rule**
> 
> Golden Rule: An open readyState does not prove a live link. Only a fresh pong does.

---

## 6. Auth and Sending Safely

The browser cannot set custom headers on the handshake.

So people put the token in the URL query. Query strings land in proxy and access logs. Fetch a short lived ticket over HTTPS instead and send it as the first message. On a same site setup a secure cookie also works because the browser attaches it to the handshake.

Frames sent while reconnecting must wait in a small queue. **Queueing Actions While Offline** covers that in depth. Also watch `bufferedAmount` for bytes still waiting to leave the tab.

```js
function sendFrame(frame) {
  if (ws.readyState !== WebSocket.OPEN) return pending.push(frame);
  if (ws.bufferedAmount > 1000000) return pending.push(frame);
  ws.send(JSON.stringify(frame));
}
```

Reconnecting wrappers and Socket.IO give you most of this for free. Socket.IO needs its own server protocol though. A small client of your own lets you control every rule.

---

## 7. A Real Story: The Chilli Board That Kept Falling Over

A trading firm in Nandurbar in Maharashtra runs a live bid board for the red chilli market.

Frontend lead Yogesh Gavit owned the board. Developer Dnyaneshwari Valvi wrote the socket client. Bhagyashri Padvi ran support and heard every complaint.

> 💡 **Step by Step**
> 
> - Each afternoon deploy brought the server down a second time within a minute.
> - Dnyaneshwari found every tab retried after exactly one second with no randomness.
> - Bhagyashri reported traders on bikes seeing frozen bids with no reconnecting banner.
> - Yogesh found live tokens in proxy logs and the team added jitter and pings and tickets.
> - The next deploy passed quietly and frozen bids now show a banner within 35 s.

![Three problems on the Nandurbar chilli bid board with the cause and the fix for each](../images/websocket-client-reconnect-and-heartbeat/story.png)

*Three small rules fixed three big outages.*

---

## 8. Simulating the Client in Node

This Node.js 18 script uses no packages. A fake clock and a seeded random number keep the output identical on every run.

```js
function seededRandom(seed) {
  let s = seed >>> 0;
  return () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

class FakeClock {
  constructor() {
    this.now = 0;
    this.tasks = [];
    this.nextId = 1;
  }
  setTimeout(fn, ms) {
    const id = this.nextId++;
    this.tasks.push({ id, at: this.now + ms, fn });
    return id;
  }
  clearTimeout(id) {
    this.tasks = this.tasks.filter((t) => t.id !== id);
  }
  runUntil(end) {
    for (;;) {
      this.tasks.sort((a, b) => a.at - b.at || a.id - b.id);
      const next = this.tasks[0];
      if (!next || next.at > end) break;
      this.tasks.shift();
      this.now = next.at;
      next.fn();
    }
    this.now = end;
  }
}

const clock = new FakeClock();
const random = seededRandom(42);
const log = (msg) => console.log(`${(clock.now / 1000).toFixed(3).padStart(8)}s  ${msg}`);

const server = { downUntil: 0, silent: false, validTicket: "t1", socket: null };

class FakeSocket {
  constructor() {
    this.readyState = 0;
    this.onopen = () => {};
    this.onmessage = () => {};
    this.onclose = () => {};
    clock.setTimeout(() => {
      if (clock.now < server.downUntil) return this.finish(1006, "");
      this.readyState = 1;
      server.socket = this;
      this.onopen();
    }, 50);
  }
  send(data) {
    const msg = JSON.parse(data);
    if (msg.type === "auth" && msg.ticket !== server.validTicket) {
      clock.setTimeout(() => this.finish(4001, "auth expired"), 20);
    }
    if (msg.type === "ping" && !server.silent) {
      clock.setTimeout(() => this.onmessage({ data: JSON.stringify({ type: "pong" }) }), 40);
    }
  }
  close(code, reason) {
    this.finish(code, reason);
  }
  finish(code, reason) {
    if (this.readyState === 3) return;
    this.readyState = 3;
    if (server.socket === this) server.socket = null;
    this.onclose({ code, reason });
  }
}

const BASE = 500;
const CAP = 30000;
const STABLE_MS = 60000;
const PING_EVERY = 25000;
const PONG_WAIT = 10000;

class SocketClient {
  constructor() {
    this.attempt = 0;
    this.ticket = null;
    this.timers = [];
    this.stopped = false;
  }
  later(fn, ms) {
    const id = clock.setTimeout(fn, ms);
    this.timers.push(id);
    return id;
  }
  clearTimers() {
    this.timers.forEach((id) => clock.clearTimeout(id));
    this.timers = [];
  }
  start() {
    this.fetchTicket();
  }
  fetchTicket() {
    log("fetch ticket over HTTPS");
    clock.setTimeout(() => {
      this.ticket = server.validTicket;
      log(`got ticket ${this.ticket}`);
      this.connect();
    }, 200);
  }
  connect() {
    log(`connect attempt ${this.attempt}`);
    this.ws = new FakeSocket();
    this.ws.onopen = () => this.handleOpen();
    this.ws.onmessage = (e) => this.handleMessage(JSON.parse(e.data));
    this.ws.onclose = (e) => this.handleClose(e);
  }
  handleOpen() {
    log("open, send auth as first message");
    this.ws.send(JSON.stringify({ type: "auth", ticket: this.ticket }));
    this.later(() => {
      if (this.attempt > 0) log(`stable for 60 s, backoff reset from attempt ${this.attempt}`);
      this.attempt = 0;
    }, STABLE_MS);
    this.schedulePing();
  }
  schedulePing() {
    this.later(() => {
      this.pingSentAt = clock.now;
      this.ws.send(JSON.stringify({ type: "ping" }));
      this.pongTimer = this.later(() => {
        log("no pong in 10 s, connection is dead");
        this.ws.close(4000, "heartbeat timeout");
      }, PONG_WAIT);
    }, PING_EVERY);
  }
  handleMessage(msg) {
    if (msg.type === "pong") {
      clock.clearTimeout(this.pongTimer);
      log(`ping ok, pong after ${clock.now - this.pingSentAt} ms`);
      this.schedulePing();
    }
  }
  handleClose({ code, reason }) {
    this.clearTimers();
    log(`closed code ${code}${reason ? ` (${reason})` : ""}`);
    if (this.stopped || code === 1000 || code === 1008) return log("no reconnect");
    if (code === 4001) return this.fetchTicket();
    const ceiling = Math.min(CAP, BASE * 2 ** this.attempt);
    const delay = Math.floor(random() * ceiling);
    log(`retry in ${delay} ms (window 0 to ${ceiling})`);
    this.attempt += 1;
    this.later(() => this.connect(), delay);
  }
  stop() {
    this.stopped = true;
    log("user logs out");
    this.ws.close(1000, "logout");
  }
}

const client = new SocketClient();
client.start();

clock.setTimeout(() => {
  log("server restarts, no close frame");
  server.downUntil = 75000;
  server.socket.finish(1006, "");
}, 60000);

clock.setTimeout(() => {
  log("network path goes silent, socket looks open");
  server.silent = true;
}, 165000);

clock.setTimeout(() => {
  server.silent = false;
}, 200000);

clock.setTimeout(() => {
  log("server rotates tickets");
  server.validTicket = "t2";
  server.socket.finish(4001, "auth expired");
}, 230000);

clock.setTimeout(() => client.stop(), 250000);

clock.runUntil(260000);
```

Save it as socket.mjs and run `node socket.mjs` to see this output.

```plaintext
   0.000s  fetch ticket over HTTPS
   0.200s  got ticket t1
   0.200s  connect attempt 0
   0.250s  open, send auth as first message
  25.290s  ping ok, pong after 40 ms
  50.330s  ping ok, pong after 40 ms
  60.000s  server restarts, no close frame
  60.000s  closed code 1006
  60.000s  retry in 126 ms (window 0 to 500)
  60.126s  connect attempt 1
  60.176s  closed code 1006
  60.176s  retry in 88 ms (window 0 to 1000)
  60.264s  connect attempt 2
  60.314s  closed code 1006
  60.314s  retry in 1154 ms (window 0 to 2000)
  61.468s  connect attempt 3
  61.518s  closed code 1006
  61.518s  retry in 890 ms (window 0 to 4000)
  62.408s  connect attempt 4
  62.458s  closed code 1006
  62.458s  retry in 3005 ms (window 0 to 8000)
  65.463s  connect attempt 5
  65.513s  closed code 1006
  65.513s  retry in 410 ms (window 0 to 16000)
  65.923s  connect attempt 6
  65.973s  closed code 1006
  65.973s  retry in 13418 ms (window 0 to 30000)
  79.391s  connect attempt 7
  79.441s  open, send auth as first message
 104.481s  ping ok, pong after 40 ms
 129.521s  ping ok, pong after 40 ms
 139.441s  stable for 60 s, backoff reset from attempt 7
 154.561s  ping ok, pong after 40 ms
 165.000s  network path goes silent, socket looks open
 189.561s  no pong in 10 s, connection is dead
 189.561s  closed code 4000 (heartbeat timeout)
 189.561s  retry in 59 ms (window 0 to 500)
 189.620s  connect attempt 1
 189.670s  open, send auth as first message
 214.710s  ping ok, pong after 40 ms
 230.000s  server rotates tickets
 230.000s  closed code 4001 (auth expired)
 230.000s  fetch ticket over HTTPS
 230.200s  got ticket t2
 230.200s  connect attempt 1
 230.250s  open, send auth as first message
 250.000s  user logs out
 250.000s  closed code 1000 (logout)
 250.000s  no reconnect
```

After the 1006 drop the windows doubled up to the 30 s cap while each wait stayed random. Sixty healthy seconds reset the count. The silent link died 10 s after a missed pong. The 4001 close fetched a new ticket and the logout stopped everything.

---

## 9. Common Mistakes

These appear in many live apps.

- **Retrying every close.** A 1008 or a logout should never come back.
- **Backoff with no jitter.** All clients stay in step and hit the server together.
- **Resetting backoff on open.** A socket that dies at once loops fast forever.
- **Tokens in the URL.** They leak into logs that many people can read.
- **Ignoring bufferedAmount.** A slow link fills tab memory with unsent frames.

---

## 10. Interview Questions

Expect these whenever a design needs live data.

| Question | Short Answer |
|---|---|
| Why add jitter to backoff? | It spreads retries so a restart does not cause a thundering herd. |
| What does close code 1006 mean? | The link died with no close frame so retry with backoff. |
| How do you detect a half open socket? | Send an app ping and close when no pong arrives in time. |
| Why not put the token in the URL? | Query strings end up in logs. Send a short ticket as the first message. |
| When should backoff reset? | Only after the socket stays healthy for a while such as 60 s. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- A closed socket is never reused so always open a new one.
- The error event has no detail and the close code drives every decision.
- Use exponential backoff with full jitter and a cap.
- Reset after a stable link and fetch a new ticket on 4001.
- App level ping and pong catches half open sockets.
- Send a short ticket as the first message and watch bufferedAmount.

The next lesson is **Shared Workers for One Connection Across Tabs**.
