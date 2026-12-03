# Long Polling

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/long-polling

A token number changes at the clinic desk and the patient's phone should buzz at once. But HTTP lets only the client speak first. Asking again and again works but most answers say nothing changed. **Long polling** asks once and the server keeps the question open until there is news or a timeout. Then the client asks again straight away.

![The phone asks with since 118. Newer events come back at once. Otherwise the server waits for news or 25 seconds and the phone then asks again](../images/long-polling/overview.png)

*Ask once and let the server answer when it has something to say.*

This lesson covers the waste in short polling and how long polling works. You will add a cursor and pick a safe hold time. Then come server cost and many servers and reconnect storms. A story from Kottakkal shows a token app that skipped patients' turns.

---

## 1. Understanding the Words

These terms come up whenever the server learns something first.

- **Short polling:** Asking on a fixed timer such as every 3 seconds.
- **Long polling:** Asking once and letting the server park it until news or a limit.
- **Hold time:** The longest the server keeps one request parked.
- **Cursor:** The id of the last event the client saw. It travels as a since parameter.
- **Idle timeout:** How long a proxy lets a quiet connection live.
- **Pub/sub:** One server publishes and every subscribed server hears it.
- **Thundering herd:** Thousands of clients arriving in the same second.
- **Jitter:** A small random delay that spreads them out.

> 💡 **Think of It Like This**
> 
> Think about a small town street in the 1990s with one TV. India is batting in a World Cup match and a boy without a TV wants the score.
> 
> At first he runs to the neighbour's window every five minutes and mostly hears that nothing has changed. Then he just stands at the window and uncle shouts the moment a wicket falls. Nobody may stand there longer than an over. After a quiet over the boy asks again at once.
> 
> Back from a drink of water he says the last score he heard was 112 for 3 and uncle tells him everything since. After a power cut every child on the street rushes to the window together.
> 
> **Running over every five minutes is short polling. Standing at the window is long polling and one over is the hold time. The last score he heard is the cursor. The rush after the power cut is a thundering herd.**

---

## 2. The Trouble With Short Polling

The easiest way to show fresh data is a timer that calls the API again and again.

```js
setInterval(async () => {
  const res = await fetch("/v1/clinics/c7/queue");
  render(await res.json());
}, 3000);
```

It is easy to build but costly at scale. Say 9,000 phones wait and each clinic calls a token every 4 minutes.

| Poll Every | Requests a Second | Polls That See a Change | Worst Delay |
|---|---|---|---|
| 3 s | 3,000 | 1 in 80 | 3 s |
| 10 s | 900 | 1 in 24 | 10 s |
| 30 s | 300 | 1 in 8 | 30 s |

A short interval wastes almost every request and drains batteries. A long one shows news late. Short polling cannot be fast and cheap together.

---

## 3. How Long Polling Works

Long polling keeps the normal request and response. Only the timing changes.

1. The client sends a GET with its cursor and how long it will wait.
2. Newer events already stored go back at once.
3. Otherwise the server parks the request and sends nothing yet.
4. An event or the end of the hold time sends the reply.
5. The client sends its next request straight away.

```plaintext
GET /v1/clinics/c7/queue/updates?since=118&wait=25 HTTP/1.1
Host: api.tokendesk.in

(nothing comes back for 7 seconds)

HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: no-store

{ "events": [ { "id": 119, "type": "token_called", "token": 57, "room": 2 } ],
  "next_cursor": 119 }
```

![Short polling every 3 seconds hears nothing at 0 and 3 and 6 seconds and sees the 7 second call at 9. Long polling sends the held reply at 7 seconds](../images/long-polling/short-vs-long.png)

*Half the requests and no delay.*

The client loop is only a few lines.

```js
let cursor = 0;
for (;;) {
  const res = await fetch(`/v1/clinics/c7/queue/updates?since=${cursor}&wait=25`);
  const { events, next_cursor } = await res.json();
  events.forEach(showCall);
  cursor = next_cursor;
}
```

---

## 4. A Cursor So Nothing Is Missed

Between two requests there is always a gap. A phone may also lose signal for a minute.

If the API means wait for the next event then anything in that gap is lost. Keep an event log with rising ids and let the client say which one it saw last.

![Without a cursor tokens 41 and 42 are called while a lift cuts the request and only token 43 ever arrives. With since 1 they come back as events 2 and 3 on reconnect](../images/long-polling/cursor.png)

*The cursor turns a gap into a short delay.*

- **Ids rise and never repeat.** A sequence per clinic works. Timestamps fail because two events can share one.
- **Save next_cursor only after handling the events.**
- **Keep a window of history** such as one hour. An older cursor gets 410 Gone and the client reloads the queue.
- **Start from a snapshot** that includes the latest event id.

> **Golden Rule**
> 
> Never ask the server for the next event. Ask for every event after the last one you saw.

---

## 5. Choosing the Hold Time

A parked request looks idle to every box on the path and each box has its own limit.

| Hop | Default Limit |
|---|---|
| Nginx reverse proxy | proxy_read_timeout of 60 seconds |
| AWS Application Load Balancer | Idle timeout of 60 seconds |
| AWS API Gateway REST API | 29 seconds for the integration |
| Cloudflare proxy | 100 seconds and then error 524 |

Office proxies and mobile networks are often stricter. A hold of around 25 seconds stays under all of them. The client timeout must be longer such as 35 seconds.

A quiet hold can end in two ways.

- **200 With an Empty List**: An empty events array and the same next_cursor. One code path on the client and room for hints.
- **204 No Content**: No body at all. Slightly smaller but the client needs a second branch to keep its cursor.

> **Golden Rule**
> 
> A quiet timeout is a normal answer. Never send 408 or 504 for it.

---

## 6. The Cost of Waiting Requests

Every waiting client holds one open connection. Ten thousand waiting phones mean ten thousand open requests.

- **Thread per Request**: Classic Tomcat runs each request on a thread from a pool of 200. A parked request keeps its thread and about 1 MB of stack. Request 201 waits even if it is a desk call.
- **Event Driven**: Node.js and Netty park a request as a small object with a socket and a timer. One process holds tens of thousands at a few KB each.

Java teams can free the thread with Spring's DeferredResult or WebFlux or use Java 21 virtual threads. Raise the open file limit and never hold a database connection while a request waits.

---

## 7. Waking Waiters on Many Servers

With one server parked requests sit in a list in memory. With three servers the desk call lands on one while phones wait on all three.

![The desk calls token 41 on server 1 which saves event 2 and publishes on Redis. All three servers wake their waiters and phones read after their cursors](../images/long-polling/fanout.png)

*Save the event first and then tell every server.*

```js
import { createClient } from "redis";

const pub = createClient();
const sub = pub.duplicate();
await Promise.all([pub.connect(), sub.connect()]);

export const callToken = async (clinic, token, room) => {
  const event = await db.insertEvent(clinic, { type: "token_called", token, room });
  await pub.publish(`queue:${clinic}`, String(event.id));
};

await sub.pSubscribe("queue:*", (message, channel) => {
  const clinic = channel.slice("queue:".length);
  for (const waiter of waiters.get(clinic) ?? []) waiter.wake();
});
```

Redis pub/sub is fire and forget so a server that blinks misses messages. That is fine because the log and the cursor hold the truth. Kafka or NATS or Postgres NOTIFY can carry the same signal.

---

## 8. Reconnect Storms and Duplicates

Long polling clients move in step. A deploy drops every connection and every client asks again in the same second.

- **Client jitter.** After an error wait a random time that grows with each failure.
- **Server jitter.** Pick each hold between 20 and 30 seconds so timeouts never line up.
- **Retry-After on 503** tells clients how long to stay away.
- **Rolling deploys** drain one server at a time.

```js
let failures = 0;
for (;;) {
  try {
    const res = await fetch(url(cursor), { signal: AbortSignal.timeout(35000) });
    if (!res.ok) throw new Error(`status ${res.status}`);
    const { events, next_cursor } = await res.json();
    for (const e of events) if (!seen.has(e.id)) { seen.add(e.id); showCall(e); }
    cursor = next_cursor;
    failures = 0;
  } catch {
    failures += 1;
    await sleep(Math.random() * Math.min(30000, 1000 * 2 ** failures));
  }
}
```

Dropped connections need care too. The server removes the waiter and its timer on close. The client keeps its cursor until it handles a reply. Delivery is at least once so the client skips ids it has seen and the buzzer rings once.

---

## 9. Who Uses Long Polling Today

Long polling is old but alive because any proxy that speaks HTTP lets it through. Many notification bells still use it.

| Where | How It Looks |
|---|---|
| Telegram Bot API | getUpdates with timeout and offset. The offset is the last update_id plus one so it acts as a cursor |
| Dropbox API | list_folder/longpoll takes a cursor and a timeout and adds random jitter |
| HashiCorp Consul | Blocking queries with index and wait plus up to wait/16 of jitter |
| Amazon SQS | WaitTimeSeconds up to 20 cuts empty receives |
| Socket.IO | Starts on long polling and upgrades to WebSocket |
| Facebook Chat in 2008 | The browser held a request open until a message came |

---

## 10. How It Compares

Long polling is one of five ways to move news. The next two lessons cover the streaming ones.

| Way | Direction | Delay | Server Cost | Complexity |
|---|---|---|---|---|
| Short polling | Client asks on a timer | Up to one interval | Many empty requests | Lowest |
| Long polling | Client asks and the server replies when ready | Under a second | One parked request per client | Low |
| Server-Sent Events | Server streams down one open response | Instant | One open stream per client | Medium |
| WebSockets | Both ways on one connection | Instant | One socket per client plus its own protocol | High |
| Webhooks | Server calls another server's URL | Seconds with retries | One call per event | Medium with signatures |

Pick long polling for sparse updates behind strict proxies. Move to a stream when updates are frequent or the client also sends a steady flow.

---

## 11. A Real Story: The Token That Never Buzzed

Kottakkal in Malappuram district is known across India for Ayurveda. Patients from all over Kerala and the Gulf wait at its clinics.

A startup there sells a token app to about 60 clinics. Patients wait in nearby lodges and tea shops until the app buzzes. Founder Dr Nafeesa Haneefa ran a clinic for twelve years and developer Muhsin Ashraf wrote the Spring Boot backend.

The app polled every 3 seconds. In July many Keralites take Ayurveda treatment and about 9,000 phones waited each morning. That meant 3,000 requests a second for a number that rarely moved and a July bill of ₹1,12,000.

Muhsin's first long polling build waited 90 seconds for the next call. The load balancer cut quiet waits at 60. Tomcat's threads filled by 9:10 AM and desk calls sat in line. A call on one server never reached phones parked on the others. Calls between requests vanished and 23 patients missed their turn in a week. Then a deploy brought 9,000 phones back in one second.

> 💡 **Step by Step**
> 
> - Every call became an event with a rising id per clinic and the endpoint took since.
> - The hold became a random 20 to 30 seconds with an empty list on timeout and a 35 second app timeout.
> - Waiting moved to two small Node.js servers while desk calls stayed on Spring Boot.
> - Each event went out on a Redis channel per clinic to wake every server's waiters.
> - The app backed off with jitter after errors and skipped ids it had shown.

![Requests at 9 AM fell from about 3,000 to 400 a second and buzz delay from 3 seconds to under 1. The bill fell to ₹34,000 with two servers instead of four](../images/long-polling/story.png)

*Fewer requests and faster buzzes on half the servers.*

No patient missed a turn in August. The next deploy spread its reconnects over five seconds.

---

## 12. Build a Long Polling Server in Node.js

This demo runs a token queue API on node:http with an in memory event log. One fake second lasts 10 milliseconds so every run is quick and prints the same lines.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const MS_PER_FAKE_SECOND = 10;
const MAX_WAIT = 25;

let now = 0;
let seq = 0;
const events = [];
const waiters = new Set();

const send = (res, body) => {
  res.writeHead(200, { "content-type": "application/json", "cache-control": "no-store" });
  res.end(JSON.stringify(body));
};

const publish = (token, room) => {
  const event = { id: ++seq, type: "token_called", token, room };
  events.push(event);
  for (const waiter of [...waiters]) waiter.wake(event);
  return event;
};

const hold = (req, res, asked, reply) => {
  const arrived = now;
  const wait = Math.min(MAX_WAIT, asked);
  const waiter = { who: req.headers["x-client"], asked, wait };
  const cleanup = () => {
    clearTimeout(timer);
    waiters.delete(waiter);
  };
  const finish = (event) => {
    cleanup();
    send(res, reply(event));
  };
  const timer = setTimeout(() => {
    now = Math.max(now, arrived + wait);
    finish(null);
  }, wait * MS_PER_FAKE_SECOND);
  waiter.wake = finish;
  waiters.add(waiter);
  res.on("close", cleanup);
};

const server = http.createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const asked = Number(url.searchParams.get("wait") ?? MAX_WAIT);
  if (url.pathname === "/v1/queue/updates") {
    const since = Number(url.searchParams.get("since") ?? 0);
    const newer = () => events.filter((e) => e.id > since);
    const ready = newer();
    if (ready.length) return send(res, { events: ready, next_cursor: ready.at(-1).id });
    return hold(req, res, asked, () => {
      const list = newer();
      return { events: list, next_cursor: list.length ? list.at(-1).id : since };
    });
  }
  if (url.pathname === "/v1/queue/next") return hold(req, res, asked, (event) => ({ event }));
  res.writeHead(404).end();
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const log = (line) => console.log(`t=${now}s`.padEnd(7) + line);
const until = async (check) => {
  while (!check()) await new Promise((resolve) => setTimeout(resolve, 5));
};
const holding = () => {
  const list = [...waiters].sort((a, b) => a.who.localeCompare(b.who));
  const parts = list.map((w) => `${w.who} for ${w.wait}s${w.asked === w.wait ? "" : ` (asked ${w.asked}s)`}`);
  log(`server holding ${list.length} ${list.length === 1 ? "request" : "requests"}${parts.length ? `: ${parts.join(" and ")}` : ""}`);
};
const desk = (token, room) => {
  const event = publish(token, room);
  log(`desk calls token ${token} to room ${room} as event #${event.id}`);
};

const phone = (name, token) => ({ name: `phone ${name}`, token, cursor: 0, seen: new Set() });

const ask = (p, wait = 25, signal) => {
  log(`${p.name} GET /v1/queue/updates?since=${p.cursor}&wait=${wait}`);
  return fetch(`${base}/v1/queue/updates?since=${p.cursor}&wait=${wait}`, { headers: { "x-client": p.name }, signal })
    .then(async (r) => ({ status: r.status, body: await r.json() }));
};

const show = (p, r) => {
  const items = r.body.events.map((e) => {
    if (p.seen.has(e.id)) return `#${e.id} skipped as a duplicate`;
    p.seen.add(e.id);
    return `#${e.id} token ${e.token} room ${e.room}${e.token === p.token ? " YOUR TURN" : ""}`;
  });
  p.cursor = r.body.next_cursor;
  log(`${p.name} <- ${r.status} ${items.length ? items.join(", ") : "no events"} | next_cursor ${p.cursor}`);
};

const askNext = (signal) => {
  log("old app GET /v1/queue/next?wait=25");
  return fetch(`${base}/v1/queue/next?wait=25`, { headers: { "x-client": "old app" }, signal }).then((r) => r.json());
};

const a = phone("A", 41);
const b = phone("B", 44);

console.log("Part 1: two phones wait for news");
let ra = ask(a);
let rb = ask(b);
await until(() => waiters.size === 2);
holding();
now = 7;
desk(40, 1);
show(a, await ra);
show(b, await rb);

console.log("\nPart 2: nothing happens so the hold times out");
ra = ask(a);
rb = ask(b, 90);
await until(() => waiters.size === 2);
holding();
show(a, await ra);
show(b, await rb);

console.log("\nPart 3: phone A and an old app without a cursor lose signal in a lift");
const lift = new AbortController();
ra = ask(a, 25, lift.signal).catch(() => null);
let ro = askNext(lift.signal).catch(() => null);
await until(() => waiters.size === 2);
holding();
now = 33;
lift.abort();
log("both connections drop");
await Promise.all([ra, ro]);
await until(() => waiters.size === 0);
holding();
now = 35;
desk(41, 2);
now = 38;
desk(42, 1);
now = 40;
show(a, await ask(a));
ro = askNext();
await until(() => waiters.size === 1);
holding();
now = 44;
desk(43, 2);
const late = await ro;
log(`old app <- 200 #${late.event.id} token ${late.event.token} room ${late.event.room}`);
log("old app never saw token 41 or token 42 so patient 42 missed the turn");

console.log("\nPart 4: phone B catches up and then retries too early");
show(b, await ask(b));
const first = ask(b);
await until(() => waiters.size === 1);
now = 64;
log("phone B gives up after its 20s client timeout and asks again without closing the first request");
const second = ask(b);
await until(() => waiters.size === 2);
holding();
now = 66;
desk(44, 3);
show(b, await first);
show(b, await second);

console.log("\nEnd");
log(`${events.length} events in the log and ${waiters.size} requests held`);
server.close();
server.closeAllConnections?.();
```

Save the file as long_polling.mjs and run `node long_polling.mjs` in a terminal.

```plaintext
Part 1: two phones wait for news
t=0s   phone A GET /v1/queue/updates?since=0&wait=25
t=0s   phone B GET /v1/queue/updates?since=0&wait=25
t=0s   server holding 2 requests: phone A for 25s and phone B for 25s
t=7s   desk calls token 40 to room 1 as event #1
t=7s   phone A <- 200 #1 token 40 room 1 | next_cursor 1
t=7s   phone B <- 200 #1 token 40 room 1 | next_cursor 1

Part 2: nothing happens so the hold times out
t=7s   phone A GET /v1/queue/updates?since=1&wait=25
t=7s   phone B GET /v1/queue/updates?since=1&wait=90
t=7s   server holding 2 requests: phone A for 25s and phone B for 25s (asked 90s)
t=32s  phone A <- 200 no events | next_cursor 1
t=32s  phone B <- 200 no events | next_cursor 1

Part 3: phone A and an old app without a cursor lose signal in a lift
t=32s  phone A GET /v1/queue/updates?since=1&wait=25
t=32s  old app GET /v1/queue/next?wait=25
t=32s  server holding 2 requests: old app for 25s and phone A for 25s
t=33s  both connections drop
t=33s  server holding 0 requests
t=35s  desk calls token 41 to room 2 as event #2
t=38s  desk calls token 42 to room 1 as event #3
t=40s  phone A GET /v1/queue/updates?since=1&wait=25
t=40s  phone A <- 200 #2 token 41 room 2 YOUR TURN, #3 token 42 room 1 | next_cursor 3
t=40s  old app GET /v1/queue/next?wait=25
t=40s  server holding 1 request: old app for 25s
t=44s  desk calls token 43 to room 2 as event #4
t=44s  old app <- 200 #4 token 43 room 2
t=44s  old app never saw token 41 or token 42 so patient 42 missed the turn

Part 4: phone B catches up and then retries too early
t=44s  phone B GET /v1/queue/updates?since=1&wait=25
t=44s  phone B <- 200 #2 token 41 room 2, #3 token 42 room 1, #4 token 43 room 2 | next_cursor 4
t=44s  phone B GET /v1/queue/updates?since=4&wait=25
t=64s  phone B gives up after its 20s client timeout and asks again without closing the first request
t=64s  phone B GET /v1/queue/updates?since=4&wait=25
t=64s  server holding 2 requests: phone B for 25s and phone B for 25s
t=66s  desk calls token 44 to room 3 as event #5
t=66s  phone B <- 200 #5 token 44 room 3 YOUR TURN | next_cursor 5
t=66s  phone B <- 200 #5 skipped as a duplicate | next_cursor 5

End
t=66s  5 events in the log and 0 requests held
```

Here is what each part of the code does.

1. **publish.** Adds an event with the next id and wakes every parked request.
2. **hold.** Parks a request with a capped wait and a timer and cleans up when the connection closes.
3. **/v1/queue/updates.** Answers at once when events after since exist and parks otherwise.
4. **/v1/queue/next.** The old design with no cursor that hears only events published while it waits.
5. **show.** The phone side. It skips seen ids and saves next_cursor.

In Part 3 phone A was offline for two calls and got both the moment it asked with since=1 while the old app missed both. In Part 4 one event came back twice and the phone showed it once.

Try these changes yourself.

1. Return 204 on a quiet timeout and make show keep the old cursor.
2. Keep only the last three events and answer 410 when since is older than that window.
3. Run two servers on two ports and use an EventEmitter in place of Redis pub/sub.

---

## 13. Common Mistakes

These show up in most first long polling builds.

- Waiting for the next event with no cursor.
- Holding longer than a proxy or load balancer idle timeout.
- A client timeout shorter than the server hold.
- Parking requests on a small thread pool.
- Keeping waiters in one server's memory with nothing to wake the others.
- Reconnecting instantly after errors with no jitter.

---

## 14. Interview Questions

These come up in chat and notification design rounds.

| Question | Short Answer |
|---|---|
| How does long polling differ from short polling? | The server answers only when news comes or the hold ends. Fewer empty replies and almost no delay. |
| Why send a cursor? | Events can happen between requests or during a drop. The client asks for everything after the last id it saw. |
| How long should the server hold? | Under every idle timeout on the path. Usually 25 to 30 seconds with a longer client timeout. |
| What should a quiet timeout return? | 200 with an empty list and the same cursor or 204. Never an error code. |
| Why does a thread per request server struggle? | Each waiting client parks a thread until the pool is full. |
| How do you wake waiters on many servers? | Save the event and publish on Redis pub/sub or a bus. Each server wakes its own waiters. |
| How do you avoid a thundering herd? | Jitter and backoff on reconnect plus random hold times and rolling deploys. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Short polling wastes most requests and shows news up to one interval late.
- Long polling parks each request until news arrives or the hold ends.
- A since cursor over an event log means nothing is lost between requests.
- Hold for about 25 seconds and answer a quiet hold with an empty list or 204.
- Event driven servers park requests cheaply and pub/sub wakes them on every server.
- Jitter stops reconnect storms and seen ids stop duplicates.

The next lesson **Server-Sent Events** keeps one response open and streams every event down it as it happens.
