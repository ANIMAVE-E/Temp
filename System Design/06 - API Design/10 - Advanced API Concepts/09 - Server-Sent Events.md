# Server-Sent Events

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/server-sent-events

A customer taps Track Order and wants to see the moment the kitchen marks it ready. Long polling gets close but every update still ends one response and starts another. **Server-Sent Events** or SSE keeps a single HTTP response open and the server writes small text events into it whenever something happens. The browser reads them as they arrive and reconnects on its own if the line drops.

![The screen opens one GET and the server answers 200. Ids 41 to 43 then bring A101 placed and cooking and ready down the open response](../images/server-sent-events/overview.png)

*One request and many events down the same response.*

This lesson covers the event stream format line by line and the browser EventSource API. You will resume dropped streams and keep them alive. Then come limits and login and many servers. A story from Kundapura shows kitchen screens that went quiet in the lunch rush.

---

## 1. Understanding the Words

These terms come up whenever a server streams events to a browser.

- **Server-Sent Events (SSE):** A web standard for pushing text events down one open HTTP response.
- **Event stream:** That response body with the media type `text/event-stream`.
- **Event:** A few lines such as id and event and data closed by a blank line.
- **EventSource:** The browser API that opens the stream and parses it and reconnects.
- **Last-Event-ID:** A request header the browser adds on reconnect with the last id it got.
- **Heartbeat:** A comment sent every few seconds so the connection never looks idle.
- **Proxy buffering:** A proxy holding bytes until it has a big chunk.
- **Backpressure:** The server writing faster than a slow client can read.

> 💡 **Think of It Like This**
> 
> Think about a coaching teacher who dictates notes for an hour. Students only write. A doubt goes to the staff room later.
> 
> She numbers every point and pauses after each one. A student back from the water cooler says he wrote up to point 14 and she reads 15 and 16 again.
> 
> A silent room gets locked by the watchman so in long pauses she says keep writing. She cannot wait forever for the slowest writer.
> 
> **The hour of dictation is one long response. Each numbered point is an event and the pause ends it. Point 14 is the Last-Event-ID. Keep writing is the heartbeat and the watchman is a proxy idle timeout. The staff room is a normal POST and the slowest writer is backpressure.**

---

## 2. One Response That Never Ends

SSE is plain HTTP. The only trick is that the server never finishes the response.

1. The client sends a GET with `Accept: text/event-stream`.
2. The server answers 200 with the event stream type and no length.
3. It writes and flushes each event the moment it happens.
4. HTTP/1.1 carries the endless body with chunked encoding and HTTP/2 as data frames.
5. If the connection drops the client opens a new one and says where it stopped.

```plaintext
GET /v1/outlets/o12/orders/stream HTTP/1.1
Host: api.kitchenline.in
Accept: text/event-stream

HTTP/1.1 200 OK
Content-Type: text/event-stream
Cache-Control: no-cache
X-Accel-Buffering: no

retry: 3000

id: 41
event: order_placed
data: {"order":"A101","dish":"neer dosa","qty":2}

id: 42
event: order_status
data: {"order":"A101","status":"cooking"}

(the response stays open and waits for the next event)
```

Unlike long polling nothing reconnects after each event. The stream only flows from server to client. To mark an order served the screen sends a normal POST.

---

## 3. The Event Stream Format

The body is UTF-8 text read line by line. Each line is a field name and a colon and a value.

![id 42 is kept for resume and event order_status picks the listener. data carries the payload and retry 3000 sets the reconnect wait. A line starting with a colon is a comment and an empty line fires the event](../images/server-sent-events/format.png)

*Four fields plus comments and empty lines make the whole format.*

- Without the closing blank line the browser keeps waiting and shows nothing.
- Several data lines in one event join with a newline. Most APIs send one line of JSON.
- An event with no event line fires as `message`.
- Unknown fields are ignored so new ones can be added later.
- Only text travels so binary data needs base64.

---

## 4. EventSource in the Browser

Browsers ship a small API that parses and reconnects for you.

```js
const source = new EventSource("https://api.kitchenline.in/v1/outlets/o12/orders/stream", {
  withCredentials: true,
});

source.addEventListener("order_placed", (e) => addTicket(JSON.parse(e.data)));
source.addEventListener("order_status", (e) => moveTicket(JSON.parse(e.data)));
source.onmessage = (e) => console.log("unnamed event", e.lastEventId, e.data);

source.onerror = () => {
  if (source.readyState === EventSource.CLOSED) showBanner("Live updates stopped");
};
```

- **Automatic reconnect.** After a network drop it waits the retry time and tries again with the saved id in a header.
- **Giving up.** Any answer that is not 200 with the right type closes it for good. Reply 204 to tell a client to stop.
- **Named events** need addEventListener. Only unnamed ones reach onmessage.
- **GET only.** No request body and no custom headers.

---

## 5. Resuming From the Last Event

Connections drop all the time on mobile data. The id field turns a drop into a short delay.

![A lift drops the connection after event 43 while orders 44 and 45 go into the log. Three seconds later a new GET carries id 43 and both come back](../images/server-sent-events/resume.png)

*The browser remembers the id and the server remembers the events.*

The browser does its half with no code. The server needs an event log with rising ids.

- **Rising ids.** A sequence per outlet or a Redis Stream entry id works. Timestamps fail because two events can share one.
- **No gap.** Replay the missed events and join the live list in one step.
- **A window** such as two hours. An older id gets an event named reset and the client reloads its snapshot.
- **First connect.** EventSource cannot set the header so pass the snapshot id once as `?since=118`.

> **Golden Rule**
> 
> Give every event an id and keep a log to replay from. A stream without both quietly loses whatever happened during a reconnect.

---

## 6. Heartbeats and the Headers That Matter

A stream can sit quiet for minutes. Every box on the path may cut an idle connection or hold back its bytes.

A heartbeat stops the cutting. The server writes a comment such as `: ping` every 15 to 30 seconds when nothing else went out. The browser ignores it but proxies see bytes move. Nginx and the AWS Application Load Balancer both drop a connection after 60 idle seconds unless told otherwise. These headers stop the holding back.

| Header or Setting | Why It Matters |
|---|---|
| Content-Type: text/event-stream | EventSource refuses any other type |
| Cache-Control: no-cache | Stops browsers and CDNs caching the stream |
| X-Accel-Buffering: no | Tells Nginx to pass this response through unbuffered |
| No gzip on the route | Compression often waits for a full block |
| Flush after each event | Buffered frameworks must push every event out at once |

```plaintext
location /v1/outlets/ {
  proxy_pass http://app_servers;
  proxy_http_version 1.1;
  proxy_set_header Connection "";
  proxy_buffering off;
  proxy_read_timeout 1h;
}
```

> **Golden Rule**
> 
> Every hop must pass each event the moment it is written. Turn off buffering and send heartbeats well inside the shortest idle timeout.

---

## 7. Connection Limits in HTTP/1.1 and HTTP/2

Each EventSource holds one connection while the page lives. That runs into a browser limit.

![Six connections per site and each stream holds one so a seventh tab hangs. With HTTP 2 tabs and API calls share one connection](../images/server-sent-events/limits.png)

*Six slots fill fast when every tab keeps a stream open.*

Chrome and Firefox allow six HTTP/1.1 connections per host and will not raise it. Six dashboard tabs use them all and the seventh waits with its fetch calls. HTTP/2 runs 100 or more streams on one connection so serve SSE over it at the load balancer or CDN.

---

## 8. Logging In Without Custom Headers

EventSource cannot send an Authorization header. That rules out the usual bearer token.

| Option | How It Works | Watch Out For |
|---|---|---|
| Session cookie | The browser sends it with the GET | Cross origin needs withCredentials and CORS that allows credentials |
| Short lived ticket in the query | A POST with the bearer token returns a ticket that lives 60 seconds and works once | Logs keep query strings so never put the real token there |
| fetch with a readable stream | Any header and even a POST body | You write parsing and resume and backoff yourself |

```js
const res = await fetch("/v1/outlets/o12/orders/stream", {
  headers: { Authorization: `Bearer ${token}`, Accept: "text/event-stream", "Last-Event-ID": lastId },
});
const reader = res.body.pipeThrough(new TextDecoderStream()).getReader();
let buffer = "";
for (;;) {
  const { value, done } = await reader.read();
  if (done) break;
  buffer += value;
  const blocks = buffer.split("\n\n");
  buffer = blocks.pop();
  blocks.forEach(handleEvent);
}
```

Tokens also expire mid stream. A reconnect that gets 401 closes EventSource for good. Watch for CLOSED in onerror and open a fresh stream after refreshing the login.

---

## 9. Many Servers and Slow Clients

With four servers an order lands on one while screens listen on all four.

Save the event and publish it on a Redis channel or a broker such as Kafka or NATS. Each server writes it to its own open streams. Redis Streams can be the log and the channel at once because XREAD starts after any entry id.

Slow clients need a limit too. An old tablet on weak Wi Fi reads slower than a busy outlet writes and Node.js keeps the unsent bytes in memory.

```js
const send = (client, event) => {
  if (client.res.writableLength > 64 * 1024) {
    client.res.destroy();
    return;
  }
  client.res.write(frame(event));
};
```

Dropping a slow client is safe because it resumes from its last id. A status feed can also send only the newest status per order.

---

## 10. Where SSE Fits

SSE suits any feature where the server talks and the client mostly listens.

| Where | What Streams |
|---|---|
| OpenAI API | Chat replies as data lines of JSON ending with data: [DONE] |
| Anthropic API | Named events such as message_start and content_block_delta and message_stop |
| Order tracking | Cooking and picked up and delivered for one order |
| Dashboards and alerts | Sales counters and metrics and a notification bell |
| Wikimedia EventStreams | Every Wikipedia edit as a public feed |

The AI APIs take a POST so their SDKs read the stream with fetch.

- **Pick SSE When**: Updates flow one way from server to client. You want plain HTTP that passes proxies and works with cookies and HTTP/2. Built in resume matters more than fast client messages.
- **Pick WebSockets When**: Both sides send often such as chat typing or a multiplayer game. You need binary frames or very low delay from the client too.

---

## 11. A Real Story: The Kitchen Screens That Went Quiet

Kundapura is a coastal town in Udupi district of Karnataka. Families from around it run hundreds of restaurants in Mumbai and Bengaluru.

A startup there sells a kitchen screen and order tracking app to about 220 of those restaurants. Founder Vinaya Kini grew up in her uncle's hotel in Dadar. Developer Sudeep Aithal built the stream on four Node.js servers behind Nginx and an AWS load balancer. At lunch about 2,600 screens and 7,000 tracking pages stay connected.

The first month went badly. Nginx buffered the stream so tickets landed in bursts up to 40 seconds late. The load balancer cut quiet screens after lunch every 60 seconds. Browsers reconnected but events had no ids so orders placed in the gap never showed. Orders saved on one server never reached screens on the other three. Kitchens missed 31 orders in one week. Owners kept a tab per outlet open and the seventh tab froze because the browser allowed only six connections.

> 💡 **Step by Step**
> 
> - He sent `X-Accel-Buffering: no` on the stream and turned off gzip for that route.
> - The server wrote a ping comment every 20 seconds on any quiet stream.
> - Every event got a rising id per outlet and the server replayed misses from a two hour log in Redis.
> - A Redis channel per outlet carried each event to all four servers.
> - The load balancer moved to HTTP/2 so every tab shared one connection.

![Tickets went from 40 seconds late to under one. Quiet streams went from 60 seconds to hours. Weekly misses fell from 31 to zero and the seventh tab works](../images/server-sent-events/story.png)

*Five small changes and the screens kept up with the rush.*

The next lunch rush ran with no missed tickets.

---

## 12. Build an SSE Server in Node.js

This demo runs an order stream on node:http behind a tiny TCP proxy that cuts any connection quiet for 40 seconds. The screen parses it with fetch like EventSource. One fake second lasts 20 milliseconds so every run prints the same lines.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import net from "node:net";

const MS_PER_FAKE_SECOND = 20;
const HEARTBEAT = 15;
const PROXY_IDLE = 40;

let now = 0;
let seq = 0;
let heartbeats = false;
let pings = 0;
const events = [];
const streams = new Set();
const sockets = new Set();

const say = (line) => console.log(`t=${now}s`.padEnd(7) + line);
const wait = (fakeSeconds) => new Promise((resolve) => setTimeout(resolve, fakeSeconds * MS_PER_FAKE_SECOND));
const until = async (check) => {
  while (!check()) await new Promise((resolve) => setTimeout(resolve, 2));
};

const beat = (s) => {
  clearTimeout(s.timer);
  if (!heartbeats) return;
  s.timer = setTimeout(() => {
    now = Math.max(now, s.last + HEARTBEAT);
    pings += 1;
    write(s, ": ping\n\n");
  }, HEARTBEAT * MS_PER_FAKE_SECOND);
};

const write = (s, text) => {
  s.res.write(text);
  s.last = now;
  beat(s);
};

const frame = (e) => `id: ${e.id}\nevent: ${e.type}\ndata: ${JSON.stringify(e.data)}\n\n`;

const publish = (type, data) => {
  const event = { id: ++seq, type, data };
  events.push(event);
  for (const s of streams) write(s, frame(event));
  return event;
};

const server = http.createServer((req, res) => {
  if (req.url !== "/v1/outlets/o12/orders/stream") return res.writeHead(404).end();
  res.writeHead(200, {
    "content-type": "text/event-stream",
    "cache-control": "no-cache",
    "x-accel-buffering": "no",
  });
  const s = { res, last: now };
  write(s, "retry: 3000\n\n");
  const lastId = req.headers["last-event-id"];
  if (lastId) {
    const missed = events.filter((e) => e.id > Number(lastId));
    say(`server reads Last-Event-ID ${lastId} and replays ${missed.map((e) => `#${e.id}`).join(" and ")}`);
    for (const e of missed) write(s, frame(e));
  }
  streams.add(s);
  res.on("close", () => {
    clearTimeout(s.timer);
    streams.delete(s);
  });
});

const proxy = net.createServer((down) => {
  const up = net.connect(server.address().port, "127.0.0.1");
  let last = now;
  let timer;
  const cut = () => {
    clearTimeout(timer);
    down.destroy();
    up.destroy();
  };
  const touch = () => {
    last = now;
    clearTimeout(timer);
    timer = setTimeout(() => {
      now = Math.max(now, last + PROXY_IDLE);
      say(`proxy cuts the connection after ${PROXY_IDLE}s with no bytes`);
      cut();
    }, PROXY_IDLE * MS_PER_FAKE_SECOND);
  };
  touch();
  down.on("data", touch);
  up.on("data", touch);
  down.pipe(up);
  up.pipe(down);
  for (const sock of [down, up]) {
    sockets.add(sock);
    sock.on("error", cut);
    sock.on("close", () => {
      sockets.delete(sock);
      cut();
    });
  }
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
await new Promise((resolve) => proxy.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${proxy.address().port}`;

const stop = new AbortController();
const screen = { lastId: "", retry: 1000, raw: true, state: "closed", comments: 0 };

const show = (ev) => {
  const d = JSON.parse(ev.data.join("\n"));
  const what = d.status ?? `${d.qty} x ${d.dish}`;
  say(`screen <- #${ev.id} ${ev.type} ${d.order} ${what}`);
  screen.raw = false;
};

const listen = async () => {
  const headers = { accept: "text/event-stream" };
  if (screen.lastId) headers["last-event-id"] = screen.lastId;
  say(`screen GET /v1/outlets/o12/orders/stream${screen.lastId ? ` with Last-Event-ID: ${screen.lastId}` : ""}`);
  const res = await fetch(`${base}/v1/outlets/o12/orders/stream`, { headers, signal: stop.signal });
  const h = (name) => res.headers.get(name);
  say(`screen <- ${res.status} ${h("content-type")} | cache-control ${h("cache-control")} | x-accel-buffering ${h("x-accel-buffering")}`);
  screen.state = "open";
  const reader = res.body.pipeThrough(new TextDecoderStream()).getReader();
  let buffer = "";
  let ev = { type: "message", data: [] };
  for (;;) {
    const { value, done } = await reader.read();
    if (done) return;
    buffer += value;
    const lines = buffer.split("\n");
    buffer = lines.pop();
    for (const line of lines) {
      if (screen.raw) say(`  raw line  ${line === "" ? "(blank line)" : line}`);
      if (line === "") {
        if (ev.id !== undefined) screen.lastId = ev.id;
        if (ev.data.length) show(ev);
        ev = { type: "message", data: [] };
        continue;
      }
      if (line.startsWith(":")) {
        screen.comments += 1;
        say(`screen <- comment "${line}" so the bytes flow and nothing is shown`);
        continue;
      }
      const at = line.indexOf(":");
      const field = at < 0 ? line : line.slice(0, at);
      const val = at < 0 ? "" : line.slice(at + 1).replace(/^ /, "");
      if (field === "data") ev.data.push(val);
      if (field === "event") ev.type = val;
      if (field === "id") ev.id = val;
      if (field === "retry" && /^\d+$/.test(val)) screen.retry = Number(val);
    }
  }
};

const run = async () => {
  while (!stop.signal.aborted) {
    try {
      await listen();
    } catch {}
    if (stop.signal.aborted) return;
    const droppedAt = now;
    screen.state = "waiting";
    say(`screen stream dropped so it waits ${screen.retry / 1000}s and resumes after #${screen.lastId}`);
    await wait(screen.retry / 1000);
    now = Math.max(now, droppedAt + screen.retry / 1000);
  }
};

const till = async (type, data, text) => {
  const event = publish(type, data);
  say(`till: ${text} as event #${event.id}`);
  if (streams.size) await until(() => screen.lastId === String(event.id));
};

console.log("Part 1: one long response carries every event");
const running = run();
await until(() => screen.retry === 3000);
now = 4;
await till("order_placed", { order: "A101", dish: "neer dosa", qty: 2 }, "order A101 for 2 neer dosa");
now = 6;
await till("order_status", { order: "A101", status: "cooking" }, "kitchen starts A101");
now = 9;
await till("order_placed", { order: "A102", dish: "kori rotti", qty: 1 }, "order A102 for 1 kori rotti");

console.log("\nPart 2: a quiet spell with no heartbeat");
await until(() => screen.state === "waiting" && streams.size === 0);
now += 1;
await till("order_status", { order: "A101", status: "ready" }, "A101 is ready while the screen is offline");
now += 1;
await till("order_placed", { order: "A103", dish: "fish thali", qty: 3 }, "order A103 for 3 fish thali while the screen is offline");
await until(() => screen.lastId === "5");
const resumedAt = now;

console.log("\nPart 3: the same quiet spell with a heartbeat every 15s");
heartbeats = true;
for (const s of streams) beat(s);
say(`server writes a comment to any stream that is quiet for ${HEARTBEAT}s`);
await until(() => screen.comments === 3);
say(`${now - resumedAt}s with no orders and the proxy never cut the stream`);
now += 3;
await till("order_status", { order: "A102", status: "ready" }, "A102 is ready");

console.log("\nEnd");
say(`${events.length} events in the log and ${streams.size} open stream and ${pings} heartbeats sent`);
stop.abort();
await running;
heartbeats = false;
for (const s of streams) clearTimeout(s.timer);
for (const sock of sockets) sock.destroy();
server.close();
proxy.close();
```

Save the file as sse_orders.mjs and run `node sse_orders.mjs` in a terminal.

```plaintext
Part 1: one long response carries every event
t=0s   screen GET /v1/outlets/o12/orders/stream
t=0s   screen <- 200 text/event-stream | cache-control no-cache | x-accel-buffering no
t=0s     raw line  retry: 3000
t=0s     raw line  (blank line)
t=4s   till: order A101 for 2 neer dosa as event #1
t=4s     raw line  id: 1
t=4s     raw line  event: order_placed
t=4s     raw line  data: {"order":"A101","dish":"neer dosa","qty":2}
t=4s     raw line  (blank line)
t=4s   screen <- #1 order_placed A101 2 x neer dosa
t=6s   till: kitchen starts A101 as event #2
t=6s   screen <- #2 order_status A101 cooking
t=9s   till: order A102 for 1 kori rotti as event #3
t=9s   screen <- #3 order_placed A102 1 x kori rotti

Part 2: a quiet spell with no heartbeat
t=49s  proxy cuts the connection after 40s with no bytes
t=49s  screen stream dropped so it waits 3s and resumes after #3
t=50s  till: A101 is ready while the screen is offline as event #4
t=51s  till: order A103 for 3 fish thali while the screen is offline as event #5
t=52s  screen GET /v1/outlets/o12/orders/stream with Last-Event-ID: 3
t=52s  server reads Last-Event-ID 3 and replays #4 and #5
t=52s  screen <- 200 text/event-stream | cache-control no-cache | x-accel-buffering no
t=52s  screen <- #4 order_status A101 ready
t=52s  screen <- #5 order_placed A103 3 x fish thali

Part 3: the same quiet spell with a heartbeat every 15s
t=52s  server writes a comment to any stream that is quiet for 15s
t=67s  screen <- comment ": ping" so the bytes flow and nothing is shown
t=82s  screen <- comment ": ping" so the bytes flow and nothing is shown
t=97s  screen <- comment ": ping" so the bytes flow and nothing is shown
t=97s  45s with no orders and the proxy never cut the stream
t=100s till: A102 is ready as event #6
t=100s screen <- #6 order_status A102 ready

End
t=100s 6 events in the log and 1 open stream and 3 heartbeats sent
```

Here is what each part of the code does.

1. **publish.** Logs an event with the next id and writes it to every open stream.
2. **The server.** Sends the headers and a retry line and replays events after a saved id.
3. **beat.** Writes a ping comment to a stream quiet for 15 seconds once heartbeats are on.
4. **The proxy.** Pipes bytes both ways and cuts after 40 silent seconds like a load balancer.
5. **listen and run.** The screen fires an event on each empty line and keeps the id. After a drop it waits the retry time and asks again.

In Part 2 events 4 and 5 happened while the screen was offline and came back the moment it reconnected from id 3. In Part 3 pings kept the proxy happy through 45 quiet seconds.

Try these changes yourself.

1. Remove the id line from frame and watch events 4 and 5 vanish in Part 2.
2. Keep only the last two events and send an event named reset for older ids.
3. Split one payload across two data lines and check that the screen joins them.

---

## 13. Common Mistakes

These show up in most first SSE builds.

- Events with no id so a reconnect silently loses them.
- Proxy buffering or gzip left on so events arrive in late bursts.
- No heartbeat so idle timeouts cut quiet streams.
- Many SSE tabs on HTTP/1.1 hitting the six connection limit.
- A long lived token in the stream URL where logs keep it.
- No limit on a slow client until server memory runs out.

---

## 14. Interview Questions

These come up in notification and live dashboard design rounds.

| Question | Short Answer |
|---|---|
| What is SSE? | One long HTTP response where the server writes text events as they happen. |
| What does an event look like? | Lines such as id and event and data and retry closed by an empty line. Colon lines are comments. |
| How does SSE resume after a drop? | EventSource reconnects after the retry delay with Last-Event-ID. The server replays later events from its log. |
| Why send heartbeats? | Proxies and load balancers cut idle connections. A comment every 15 to 30 seconds keeps bytes moving. |
| Why does SSE struggle on HTTP/1.1? | Browsers allow six connections per host and each stream holds one. HTTP/2 multiplexes them. |
| How do you authenticate an EventSource? | It cannot send headers. Use a cookie or a short lived ticket in the query or fetch with a stream. |
| When would you pick WebSockets instead? | When the client also sends often or needs binary data. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- SSE streams text events from server to client down one open HTTP response.
- Each event is id and event and data lines ended by an empty line.
- EventSource parses events and reconnects by itself with the last id it saw.
- An event log lets the server replay what a client missed.
- Send heartbeats and turn off proxy buffering and serve over HTTP/2.
- Log in with cookies or short lived tickets and drop clients that fall too far behind.

The next lesson **WebSockets** opens a connection where both sides can send messages at any time.
