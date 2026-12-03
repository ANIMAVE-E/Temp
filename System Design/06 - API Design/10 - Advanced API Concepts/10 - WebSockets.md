# WebSockets

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/websockets

A bike taxi driver's phone sends its location every few seconds and must hear about a new ride the moment someone books. Server-Sent Events talk only one way. **WebSockets** start as one HTTP request that asks to upgrade. After that one connection carries small frames both ways until either side closes it.

![The driver app sends a GET with Upgrade websocket and gets 101. The open connection then carries ride offers down and location updates up](../images/websockets/overview.png)

*One upgrade and then messages flow both ways.*

This lesson covers the handshake and frames and your own message protocol. Then come login and Origin checks and heartbeats and reconnects and scaling. A story from Aizawl shows a bike taxi app that kept offering rides to drivers who were not there.

---

## 1. Understanding the Words

These terms come up in every WebSocket design.

- **WebSocket:** A protocol from RFC 6455 where both sides of one open connection send at any time.
- **Upgrade handshake:** The HTTP request that asks to switch and the 101 reply.
- **Frame:** One unit on the wire with a small header and a payload.
- **Masking:** Clients scramble each payload with four random bytes. It is not encryption.
- **Subprotocol:** A name like ride.v1 agreed in the handshake for the message format.
- **Heartbeat:** A ping and a pong that prove the other side is alive.

> 💡 **Think of It Like This**
> 
> Think about a hostel with one landline in the warden's office. A student asks to call home. The warden checks his ID card and his room number and then hands over the receiver.
> 
> Now either side talks whenever they like. When the line goes quiet his mother asks if he can hear her and he says yes. Both say bye before hanging up. If the line cuts he redials after a growing pause and she asks where he had stopped.
> 
> **Asking the warden is the HTTP request and the handed receiver is 101. The ID card is login and the room number is the Origin check. Talking freely both ways is full duplex. Can you hear me and yes are ping and pong. Bye is the close frame. The growing pause is backoff and where he stopped is resume.**

---

## 2. The Handshake: HTTP Asks to Switch

Every WebSocket begins as a plain HTTP/1.1 GET on port 443 through the same load balancers as your API.

```plaintext
GET /v1/driver/socket?ticket=<one time ticket> HTTP/1.1
Host: api.hillride.in
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Version: 13
Sec-WebSocket-Key: <16 random bytes in base64>
Sec-WebSocket-Protocol: ride.v2, ride.v1
Origin: https://app.hillride.in

HTTP/1.1 101 Switching Protocols
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Accept: <base64 SHA1 of the key and the GUID>
Sec-WebSocket-Protocol: ride.v1
```

![The client sends Upgrade and Connection with a random key and its subprotocols and an Origin. The 101 reply repeats both headers with an accept made from the key and one subprotocol](../images/websockets/handshake.png)

*Each request header has a partner in the 101 reply.*

- **Upgrade and Connection** are hop by hop headers so every proxy on the path must pass them on.
- **The accept** is SHA1 of the key plus a fixed GUID from the RFC. It proves WebSocket support and adds no security.
- **Any status but 101** fails and browser code sees only close code 1006. So some APIs accept and then close at once with a code like 4001.

```js
import { createHash } from "node:crypto";

const GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";
const accept = (key) => createHash("sha1").update(key + GUID).digest("base64");
```

HTTP/2 can carry WebSockets too through an extended CONNECT from RFC 8441 but the HTTP/1.1 upgrade is still the common path.

---

## 3. Frames on the Wire

After the upgrade every byte travels inside a frame. Libraries build them but their types shape your API.

| Opcode | Frame | Used For |
|---|---|---|
| 0x1 | Text | JSON and other UTF-8 text |
| 0x2 | Binary | Images or Protobuf |
| 0x8 | Close | A code and a short reason |
| 0x9 | Ping | Are you still there |
| 0xA | Pong | Yes with the same payload |
| 0x0 | Continuation | The next piece of a split message |

A header is 2 to 14 bytes with a final bit and the opcode and a mask bit and a length. Client frames must carry a 4 byte mask and servers close on an unmasked one. Server frames are never masked.

| Close Code | Meaning |
|---|---|
| 1000 | Normal because the work is done |
| 1001 | Going away such as a server shutdown |
| 1006 | Never sent. The line died with no close frame |
| 1008 | Policy violation such as a revoked login |
| 1009 | Message too big |
| 1012 | Service restart during a deploy |
| 1013 | Try again later because the server is full |
| 4000 to 4999 | Your own codes such as 4001 ticket expired |

Browser code may close only with 1000 or a code from 3000 to 4999.

---

## 4. Designing Your Own Message Protocol

A WebSocket is a pipe with no paths or methods or status codes. You design them yourself.

```json
{"type":"ride.offer","seq":42,"data":{"offer":"of_42","pickup":"Zarkawt","fare":50}}
{"type":"ride.accept","id":"m1","data":{"offer":"of_42"}}
{"type":"ride.assigned","replyTo":"m1","data":{"ride":"r_881","rider":"r_5"}}
{"type":"error","replyTo":"m2","code":"invalid_data","detail":"data.lat must be a number"}
```

| Field | Sent By | Job |
|---|---|---|
| type | Both | Picks the handler like a method and path |
| id | Client | Request id for matching the reply |
| replyTo | Server | The id this message answers |
| seq | Server | Rising number on pushes for resume |

- **Version in the handshake.** The client offers `ride.v2, ride.v1` and the server echoes its pick. Breaking changes get a new name.
- **Add without breaking.** Clients ignore unknown fields and push types.
- **One JSON Schema per type.** Reject bad input with an error that quotes replyTo. AsyncAPI can document the whole protocol.

```json
{
  "$id": "location.update",
  "type": "object",
  "required": ["type", "id", "data"],
  "properties": {
    "type": { "const": "location.update" },
    "id": { "type": "string", "maxLength": 32 },
    "data": {
      "type": "object",
      "required": ["lat", "lng"],
      "properties": { "lat": { "type": "number" }, "lng": { "type": "number" } },
      "additionalProperties": false
    }
  }
}
```

On the client a map of pending ids turns replies back into request and response.

```js
const pending = new Map();
let next = 1;

const request = (type, data) => new Promise((resolve, reject) => {
  const id = `m${next++}`;
  const timer = setTimeout(() => pending.delete(id) && reject(new Error("no reply")), 10000);
  pending.set(id, { resolve, timer });
  ws.send(JSON.stringify({ type, id, data }));
});

ws.onmessage = (e) => {
  const msg = JSON.parse(e.data);
  const waiter = pending.get(msg.replyTo);
  if (!waiter) return handlePush(msg);
  clearTimeout(waiter.timer);
  pending.delete(msg.replyTo);
  waiter.resolve(msg);
};
```

> **Golden Rule**
> 
> Every message carries a type and every client request carries an id. Every reply quotes that id and every error has a stable code.

---

## 5. Login at Connect Time and the Origin Check

The browser WebSocket constructor takes only a URL and subprotocols. It cannot send an Authorization header.

- **A session cookie** rides along when the page and API share a site.
- **A short lived ticket** comes from a normal POST with the bearer token. It works once within 30 seconds in the query. Logs keep URLs so never put the real token there.

CORS does not cover WebSockets. A page on any site can open a socket to your API with the user's cookies and act as that user. This is **cross site WebSocket hijacking**. SameSite cookies miss your other subdomains so check Origin against an allow list before you switch protocols. Native apps send no Origin so accept only a ticket from them.

```js
server.on("upgrade", (req, socket) => {
  const origin = req.headers.origin;
  if (origin && !ALLOWED_ORIGINS.has(origin)) return refuse(socket, 403);
  const ticket = new URL(req.url, "http://localhost").searchParams.get("ticket");
  const user = takeTicket(ticket) ?? (origin ? sessionFromCookie(req) : null);
  if (!user) return refuse(socket, 401);
  finishHandshake(req, socket, user);
});
```

A socket lives for hours but a login does not. Recheck permission on sensitive messages like accepting a ride. Close with 4001 when the token expires and with 4003 when support suspends a driver.

---

## 6. Heartbeats and Dead Connections

TCP does not notice when a phone loses signal. The server sees an open socket and keeps writing into it for minutes.

So the server pings every 20 to 30 seconds and destroys any socket with no pong by the next ping. Browsers answer pings by themselves but page code cannot send them. The app sends its own small JSON ping to spot a dead server.

![Every 20 seconds the server pings. A driver who answered the last ping stays online and any other socket is destroyed and marked offline](../images/websockets/heartbeat.png)

*No pong by the next ping means nobody is there.*

```js
setInterval(() => {
  for (const conn of conns) {
    if (!conn.alive) {
      conn.socket.destroy();
      markOffline(conn.user);
      continue;
    }
    conn.alive = false;
    conn.ping();
  }
}, 20000);
```

> **Golden Rule**
> 
> Never trust an open socket. Ping it on a timer and drop it when the pong does not come back.

---

## 7. Reconnecting and Catching Up

Unlike EventSource the WebSocket API never reconnects by itself.

- **Backoff with jitter.** Wait about 1 then 2 then 4 seconds up to 30 with a random part.
- **A fresh ticket** each time because the old one was used.
- **Resume** by sending the last seq. The server replays newer events from a log or sends a snapshot.
- **Stop on purpose** after 1008 or 4003 and tell the user why.

```js
let attempt = 0;
let lastSeq = 0;

const connect = async () => {
  const ticket = await getTicket();
  const ws = new WebSocket(`wss://api.hillride.in/v1/driver/socket?ticket=${ticket}`, ["ride.v1"]);
  ws.onopen = () => {
    attempt = 0;
    ws.send(JSON.stringify({ type: "resume", id: "r1", data: { afterSeq: lastSeq } }));
  };
  ws.onmessage = (e) => {
    const msg = JSON.parse(e.data);
    if (msg.seq) lastSeq = msg.seq;
    handle(msg);
  };
  ws.onclose = (e) => {
    if (e.code === 1008 || e.code === 4003) return showSignedOut();
    const wait = Math.min(30000, 1000 * 2 ** attempt++);
    setTimeout(connect, wait / 2 + Math.random() * (wait / 2));
  };
};
```

---

## 8. Scaling Across Many Servers

A WebSocket stays on one server for its whole life.

- **Sticky load balancing** matters mainly when Socket.IO falls back to long polling.
- **Pub/sub.** A message can start on any server. Publish it on Redis or NATS and the server holding the socket writes it out.
- **Keep the event log** because Redis pub/sub drops messages a server misses.

![Server A takes the rider's booking and picks driver d_12. It publishes on the Redis channel driver:d_12 and server B which holds that socket delivers the offer](../images/websockets/scaling.png)

*Any server can reach any driver through the channel.*

| Limit | Default | What to Change |
|---|---|---|
| Open file descriptors | 1,024 on many Linux servers | Raise LimitNOFILE to 65,536 |
| Idle timeout | 60 seconds on Nginx and AWS ALB | Ping inside it |
| Sockets per server | No cap | Cap it and refuse extras with 1013 |
| Deploys | All sockets drop at once | Drain and close with 1012 |

```plaintext
location /v1/driver/socket {
  proxy_pass http://socket_servers;
  proxy_http_version 1.1;
  proxy_set_header Upgrade $http_upgrade;
  proxy_set_header Connection "upgrade";
  proxy_read_timeout 75s;
}
```

Nginx drops Upgrade and Connection unless you set both headers as shown.

---

## 9. Slow Clients and Rooms and Presence

Real apps send to groups and some readers fall behind.

A phone on weak 2G reads slower than the server writes and `writableLength` shows the bytes waiting in memory. Handling this is **backpressure**. Above a cap skip stale positions or close with 1013.

A room is a named set of sockets such as one ride or one chat. Check permission on join and map each room to a pub/sub channel.

```js
const rooms = new Map();

const join = (room, conn) => {
  if (!rooms.has(room)) rooms.set(room, new Set());
  rooms.get(room).add(conn);
};

const broadcast = (room, msg) => {
  const text = JSON.stringify(msg);
  for (const conn of rooms.get(room) ?? []) {
    if (conn.socket.writableLength > 256 * 1024) conn.close(1013, "too slow");
    else conn.send(text);
  }
};
```

Presence shows who is online. Keep it in Redis with a short expiry that each pong refreshes so a crashed server leaves no ghosts.

---

## 10. When to Choose WebSockets

Pick the simplest channel for the direction and rate of your messages.

| Feature | Pick |
|---|---|
| Driver location and ride offers | WebSockets |
| Chat with typing dots | WebSockets |
| Order status or AI text streaming | Server-Sent Events |
| A report ready in five minutes | Polling or a webhook |

- **What You Gain**: Instant messages both ways on one connection with tiny frame headers. Text or binary data on a single socket.
- **What You Take On**: Your own protocol and versions. Login rechecks and heartbeats and reconnects and pub/sub. No HTTP caching or status codes.

---

## 11. A Real Story: The Drivers Who Were Never There

Aizawl the capital of Mizoram spreads along steep ridges. Two wheeler taxis carry its people up and down the hills.

A startup there runs a bike taxi app with about 1,400 drivers. Founder Lalrinpuii Ralte grew up near her uncle's taxi stand in Chanmari. Developer Malsawma Khiangte built the socket server. Phones send location every 4 seconds and get offers with 15 seconds to accept.

Phones lost signal in valleys and nothing pinged them. Offers went to these ghosts and waited out their 15 seconds. At 6 PM about 280 of 1,100 online drivers were ghosts. Riders waited 70 seconds on average and 21 percent cancelled.

Past 1,000 drivers new phones hit the limit of 1,024 open files. Drivers on a second server never heard offers picked on the first. Each deploy brought 1,400 phones back at once. A tester opened the rider socket from a random web page with a rider's cookie.

> 💡 **Step by Step**
> 
> - He pinged every 20 seconds and dropped sockets that missed a pong.
> - He raised LimitNOFILE to 65,536 and capped each server at 20,000 sockets.
> - Each driver got a Redis channel so any server could deliver any offer.
> - Deploys closed with 1012 and apps returned with jitter and their last seq.
> - The server checked Origin and the driver app moved to a 30 second single use ticket.

![Wait time fell from 70 to 11 seconds and ghosts at 6 PM from about 280 to under 10. Cancellations fell from 21 to 5 percent and one server now has room for 20,000 sockets](../images/websockets/story.png)

*Offers now go only to drivers who are really there.*

By the Chapchar Kut festival in March almost every offer reached a real driver at once.

---

## 12. Build a WebSocket Server in Node.js

This demo writes the server handshake and a small frame parser with node:http and node:net and node:crypto. Raw sockets and the built in WebSocket client talk to it. A fake clock keeps every run the same. Node.js 22 is the first release where that client works without a flag.

The code needs Node.js 22 or newer and uses no packages.

```js
import http from "node:http";
import net from "node:net";
import { createHash, randomBytes } from "node:crypto";

const GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";
const ORIGINS = new Set(["https://app.hillride.in"]);
const PROTOCOLS = ["ride.v1"];
const MAX_MESSAGE = 4096;
const TOKENS = new Map([
  ["Bearer tok_d31", "d_31"],
  ["Bearer tok_d12", "d_12"],
  ["Bearer tok_d77", "d_77"],
]);
const SESSIONS = new Map([["sid=s_rider_5", "r_5"]]);
const SCHEMAS = {
  "location.update": { lat: "number", lng: "number" },
  "ride.accept": { offer: "string" },
};

let now = 0;
let seq = 0;
let beats = 0;
const tickets = new Map();
const conns = new Map();
const events = [];

const log = (who, text) => console.log(`${who.padEnd(8)}${text}`);
const until = async (check) => {
  while (!check()) await new Promise((resolve) => setTimeout(resolve, 2));
};
const accept = (key) => createHash("sha1").update(key + GUID).digest("base64");

const frame = (opcode, payload = Buffer.alloc(0)) => {
  const len = payload.length;
  const head = len < 126 ? [0x80 | opcode, len] : [0x80 | opcode, 126, len >> 8, len & 255];
  return Buffer.concat([Buffer.from(head), payload]);
};

const send = (conn, opcode, payload) => conn.socket.write(frame(opcode, payload));
const sendJson = (conn, msg) => send(conn, 1, Buffer.from(JSON.stringify(msg)));

const shut = (conn, code, reason) => {
  const body = Buffer.alloc(2 + Buffer.byteLength(reason));
  body.writeUInt16BE(code, 0);
  body.write(reason, 2);
  log("server", `closes ${conn.user} with ${code} "${reason}"`);
  send(conn, 8, body);
  conn.closing = true;
  conn.socket.end();
};

const check = (msg) => {
  if (typeof msg.type !== "string" || typeof msg.id !== "string") return "type and id must be strings";
  const schema = SCHEMAS[msg.type];
  if (!schema) return null;
  for (const [field, kind] of Object.entries(schema)) {
    if (typeof msg.data?.[field] !== kind) return `data.${field} must be a ${kind}`;
  }
  return "";
};

const onText = (conn, text) => {
  let msg;
  try {
    msg = JSON.parse(text);
  } catch {
    return sendJson(conn, { type: "error", replyTo: null, code: "bad_json" });
  }
  const problem = check(msg);
  if (problem === null) return sendJson(conn, { type: "error", replyTo: msg.id, code: "unknown_type", detail: msg.type });
  if (problem) return sendJson(conn, { type: "error", replyTo: msg.id, code: "invalid_data", detail: problem });
  if (msg.type === "location.update") return sendJson(conn, { type: "ack", replyTo: msg.id });
  if (msg.type === "ride.accept") {
    sendJson(conn, { type: "ride.assigned", replyTo: msg.id, data: { ride: "r_881", rider: "r_5", pickup: "Bara Bazar" } });
  }
};

const onFrame = (conn, opcode, data) => {
  const kind = { 1: "text", 2: "binary", 8: "close", 9: "ping", 10: "pong" }[opcode] ?? `opcode ${opcode}`;
  if (opcode === 10) {
    conn.alive = true;
    return log("server", `t=${now}s pong from ${conn.user} carrying "${data}"`);
  }
  if (opcode === 9) return send(conn, 10, data);
  if (opcode === 8) {
    const code = data.length >= 2 ? data.readUInt16BE(0) : 1005;
    log("server", `close frame ${code} "${data.subarray(2)}" from ${conn.user} so it sends the close back`);
    send(conn, 8, data);
    conn.closing = true;
    return conn.socket.end();
  }
  log("server", `${kind} frame of ${data.length} bytes from ${conn.user} was masked and is now unmasked`);
  if (opcode === 2) return sendJson(conn, { type: "error", replyTo: null, code: "binary_not_supported", detail: "ride.v1 takes JSON text only" });
  if (opcode === 1) onText(conn, data.toString("utf8"));
};

const parse = (conn) => {
  while (conn.buf.length >= 2 && !conn.closing) {
    const b = conn.buf;
    const opcode = b[0] & 15;
    const masked = (b[1] & 128) !== 0;
    let len = b[1] & 127;
    let at = 2;
    if (len === 126) {
      if (b.length < 4) return;
      len = b.readUInt16BE(2);
      at = 4;
    } else if (len === 127) {
      if (b.length < 10) return;
      len = Number(b.readBigUInt64BE(2));
      at = 10;
    }
    if (!masked) return shut(conn, 1002, "client frames must be masked");
    if (len > MAX_MESSAGE) return shut(conn, 1009, "message too big");
    if (b.length < at + 4 + len) return;
    const mask = b.subarray(at, at + 4);
    const data = Buffer.from(b.subarray(at + 4, at + 4 + len)).map((x, i) => x ^ mask[i % 4]);
    conn.buf = b.subarray(at + 4 + len);
    onFrame(conn, opcode, Buffer.from(data));
  }
};

const takeTicket = (value) => {
  const t = tickets.get(value);
  tickets.delete(value);
  return t && t.expires > now ? t.user : undefined;
};

const server = http.createServer((req, res) => {
  const user = TOKENS.get(req.headers.authorization);
  if (req.method !== "POST" || req.url !== "/v1/socket-tickets" || !user) return res.writeHead(401).end();
  const ticket = randomBytes(16).toString("hex");
  tickets.set(ticket, { user, expires: now + 30 });
  res.writeHead(201, { "content-type": "application/json" }).end(JSON.stringify({ ticket, expiresIn: 30 }));
});

server.on("upgrade", (req, socket, head) => {
  const fail = (status, text, why) => {
    log("server", `${status} ${text} because ${why}`);
    socket.end(`HTTP/1.1 ${status} ${text}\r\nConnection: close\r\nContent-Length: 0\r\n\r\n`);
  };
  const url = new URL(req.url, "http://localhost");
  if (req.headers.upgrade?.toLowerCase() !== "websocket" || req.headers["sec-websocket-version"] !== "13") {
    return fail(400, "Bad Request", "this is not a WebSocket handshake");
  }
  const origin = req.headers.origin;
  if (origin && !ORIGINS.has(origin)) return fail(403, "Forbidden", `origin ${origin} is not on the allow list`);
  const user = takeTicket(url.searchParams.get("ticket")) ?? SESSIONS.get(req.headers.cookie);
  if (!user) return fail(401, "Unauthorized", "the ticket is missing or used or expired");
  const offered = (req.headers["sec-websocket-protocol"] ?? "").split(",").map((s) => s.trim());
  const protocol = offered.find((p) => PROTOCOLS.includes(p));
  if (!protocol) return fail(400, "Bad Request", "no shared subprotocol");
  socket.write([
    "HTTP/1.1 101 Switching Protocols",
    "Upgrade: websocket",
    "Connection: Upgrade",
    `Sec-WebSocket-Accept: ${accept(req.headers["sec-websocket-key"])}`,
    `Sec-WebSocket-Protocol: ${protocol}`,
    "",
    "",
  ].join("\r\n"));
  const conn = { user, socket, buf: head, alive: true, closing: false };
  conns.set(user, conn);
  log("server", `101 for ${user} on ${protocol} from the offer "${offered.join(", ")}"`);
  socket.on("data", (d) => {
    conn.buf = Buffer.concat([conn.buf, d]);
    parse(conn);
  });
  socket.on("error", () => {});
  socket.on("end", () => socket.end());
  socket.on("close", () => {
    conns.delete(user);
    if (!conn.closing && !conn.dropped) log("server", `${user} vanished with no close frame so its close code is 1006`);
  });
  parse(conn);
});

const heartbeat = () => {
  beats += 1;
  for (const conn of conns.values()) {
    if (!conn.alive) {
      log("server", `t=${now}s ${conn.user} sent no pong since the last ping so it is dropped and marked offline`);
      conn.dropped = true;
      conn.socket.destroy();
      conns.delete(conn.user);
      continue;
    }
    conn.alive = false;
    send(conn, 9, Buffer.from(`hb-${beats}`));
  }
  log("server", `t=${now}s ping "hb-${beats}" to ${[...conns.keys()].join(" and ")}`);
};

const push = (user, type, data) => {
  const event = { type, seq: ++seq, data };
  events.push(event);
  log("server", `pushes ${type} seq ${event.seq} to ${user}`);
  sendJson(conns.get(user), event);
};

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const port = server.address().port;

const getTicket = async (token) => {
  const res = await fetch(`http://127.0.0.1:${port}/v1/socket-tickets`, { method: "POST", headers: { authorization: token } });
  const body = await res.json();
  log("client", `POST /v1/socket-tickets as ${TOKENS.get(token)} <- ${res.status} ticket for ${body.expiresIn}s and one use`);
  return body.ticket;
};

const raw = (path, headers) => new Promise((resolve) => {
  const s = net.connect(port, "127.0.0.1");
  const lines = [`GET ${path} HTTP/1.1`, "Host: api.hillride.in", ...Object.entries(headers).map(([k, v]) => `${k}: ${v}`)];
  s.write(lines.join("\r\n") + "\r\n\r\n");
  let text = "";
  s.on("error", () => {});
  s.on("data", (d) => {
    text += d.toString("latin1");
    const end = text.indexOf("\r\n\r\n");
    if (end >= 0) resolve({ s, head: text.slice(0, end).split("\r\n") });
  });
});

const KEY = "dGhlIHNhbXBsZSBub25jZQ==";
const upgradeHeaders = { Upgrade: "websocket", Connection: "Upgrade", "Sec-WebSocket-Version": "13", "Sec-WebSocket-Key": KEY, "Sec-WebSocket-Protocol": "ride.v2, ride.v1" };

console.log("Part 1: the handshake by hand");
const evil = await raw("/v1/driver/socket", { ...upgradeHeaders, Origin: "https://free-scooty-offer.example", Cookie: "sid=s_rider_5" });
log("client", `<- ${evil.head[0]}`);
const t31 = await getTicket("Bearer tok_d31");
const good = await raw(`/v1/driver/socket?ticket=${t31}`, { ...upgradeHeaders, Origin: "https://app.hillride.in" });
for (const line of good.head) log("client", `<- ${line}`);
const got = good.head.find((l) => l.startsWith("Sec-WebSocket-Accept")).split(": ")[1];
log("client", `SHA1 of the key plus the GUID in base64 is ${accept(KEY)} so the accept ${got === accept(KEY) ? "matches" : "is wrong"}`);
good.s.destroy();
await until(() => !conns.has("d_31"));
const again = await raw(`/v1/driver/socket?ticket=${t31}`, { ...upgradeHeaders, Origin: "https://app.hillride.in" });
log("client", `same ticket again <- ${again.head[0]}`);

console.log("\nPart 2: the built in WebSocket client and our own message protocol");
const t12 = await getTicket("Bearer tok_d12");
const inbox = [];
const ws = new WebSocket(`ws://127.0.0.1:${port}/v1/driver/socket?ticket=${t12}`, ["ride.v2", "ride.v1"]);
ws.onmessage = (e) => {
  inbox.push(e.data);
  log("driver", `<- ${e.data}`);
};
let closed = null;
ws.onclose = (e) => {
  closed = e;
  log("driver", `close event code ${e.code} reason "${e.reason}" clean ${e.wasClean}`);
};
await new Promise((resolve) => (ws.onopen = resolve));
log("driver", `open with protocol ${ws.protocol}`);
const ask = async (payload) => {
  const before = inbox.length;
  const shown = typeof payload === "string" ? payload : `${payload.length} binary bytes`;
  log("driver", `-> ${shown}`);
  ws.send(payload);
  await until(() => inbox.length > before);
};
push("d_12", "ride.offer", { offer: "of_41", pickup: "Bara Bazar", drop: "Chanmari", fare: 60, expiresIn: 15 });
await until(() => inbox.length === 1);
await ask(JSON.stringify({ type: "ride.accept", id: "m1", data: { offer: "of_41" } }));
await ask(JSON.stringify({ type: "location.update", id: "m2", data: { lat: "23.7271", lng: 92.7176 } }));
await ask(JSON.stringify({ type: "fare.dispute", id: "m3", data: { ride: "r_881" } }));
await ask(new Uint8Array([7, 7, 7]));

console.log("\nPart 3: heartbeats find a phone that went silent");
const t77 = await getTicket("Bearer tok_d77");
await raw(`/v1/driver/socket?ticket=${t77}`, { ...upgradeHeaders, "Sec-WebSocket-Protocol": "ride.v1" });
log("client", "d_77 rides into a valley with no signal and its socket never says a word again");
for (const step of [20, 40]) {
  now = step;
  heartbeat();
  await until(() => conns.get("d_12").alive);
}

console.log("\nPart 4: a clean close");
log("driver", `-> close 1000 "shift over"`);
ws.close(1000, "shift over");
await until(() => closed);
await until(() => conns.size === 0);
log("server", `${conns.size} open sockets and ${events.length} pushed event in the log`);
server.close();
```

Save the file as websocket_server.mjs and run `node websocket_server.mjs` in a terminal.

```plaintext
Part 1: the handshake by hand
server  403 Forbidden because origin https://free-scooty-offer.example is not on the allow list
client  <- HTTP/1.1 403 Forbidden
client  POST /v1/socket-tickets as d_31 <- 201 ticket for 30s and one use
server  101 for d_31 on ride.v1 from the offer "ride.v2, ride.v1"
client  <- HTTP/1.1 101 Switching Protocols
client  <- Upgrade: websocket
client  <- Connection: Upgrade
client  <- Sec-WebSocket-Accept: s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
client  <- Sec-WebSocket-Protocol: ride.v1
client  SHA1 of the key plus the GUID in base64 is s3pPLMBiTxaQ9kYGzzhZRbK+xOo= so the accept matches
server  d_31 vanished with no close frame so its close code is 1006
server  401 Unauthorized because the ticket is missing or used or expired
client  same ticket again <- HTTP/1.1 401 Unauthorized

Part 2: the built in WebSocket client and our own message protocol
client  POST /v1/socket-tickets as d_12 <- 201 ticket for 30s and one use
server  101 for d_12 on ride.v1 from the offer "ride.v2, ride.v1"
driver  open with protocol ride.v1
server  pushes ride.offer seq 1 to d_12
driver  <- {"type":"ride.offer","seq":1,"data":{"offer":"of_41","pickup":"Bara Bazar","drop":"Chanmari","fare":60,"expiresIn":15}}
driver  -> {"type":"ride.accept","id":"m1","data":{"offer":"of_41"}}
server  text frame of 57 bytes from d_12 was masked and is now unmasked
driver  <- {"type":"ride.assigned","replyTo":"m1","data":{"ride":"r_881","rider":"r_5","pickup":"Bara Bazar"}}
driver  -> {"type":"location.update","id":"m2","data":{"lat":"23.7271","lng":92.7176}}
server  text frame of 75 bytes from d_12 was masked and is now unmasked
driver  <- {"type":"error","replyTo":"m2","code":"invalid_data","detail":"data.lat must be a number"}
driver  -> {"type":"fare.dispute","id":"m3","data":{"ride":"r_881"}}
server  text frame of 57 bytes from d_12 was masked and is now unmasked
driver  <- {"type":"error","replyTo":"m3","code":"unknown_type","detail":"fare.dispute"}
driver  -> 3 binary bytes
server  binary frame of 3 bytes from d_12 was masked and is now unmasked
driver  <- {"type":"error","replyTo":null,"code":"binary_not_supported","detail":"ride.v1 takes JSON text only"}

Part 3: heartbeats find a phone that went silent
client  POST /v1/socket-tickets as d_77 <- 201 ticket for 30s and one use
server  101 for d_77 on ride.v1 from the offer "ride.v1"
client  d_77 rides into a valley with no signal and its socket never says a word again
server  t=20s ping "hb-1" to d_12 and d_77
server  t=20s pong from d_12 carrying "hb-1"
server  t=40s d_77 sent no pong since the last ping so it is dropped and marked offline
server  t=40s ping "hb-2" to d_12
server  t=40s pong from d_12 carrying "hb-2"

Part 4: a clean close
driver  -> close 1000 "shift over"
server  close frame 1000 "shift over" from d_12 so it sends the close back
driver  close event code 1000 reason "shift over" clean true
server  0 open sockets and 1 pushed event in the log
```

Here is what each part of the code does.

1. **accept.** SHA1 of the key and the GUID in base64.
2. **The upgrade handler.** Checks Origin and the ticket and the subprotocol and writes the 101.
3. **parse and frame.** Read the header and unmask. A length of 126 or 127 means more length bytes.
4. **onFrame and onText.** A pong marks the socket alive and a close is echoed. Text passes a schema check.
5. **heartbeat.** Drops sockets that missed a pong and pings the rest.
6. **The four parts.** A raw handshake and the built in client and a silent phone and a close.

Notice that the accept matches what the client computed and the reused ticket got 401. The built in client answered both pings by itself while silent d_77 was dropped at the second.

Try these changes yourself.

1. Send a message over 4,096 bytes and watch the server close with 1009.
2. Close d_12 from the server with 4003 and print the close event.
3. Add a resume type that replays events after a given seq.

---

## 13. Common Mistakes

These show up in most first WebSocket builds.

- No Origin check so any site can hijack a cookie login.
- A long lived token in the socket URL where logs keep it.
- Checking permission only at connect time.
- No heartbeat so dead phones look online.
- Instant reconnects with no jitter and no resume.
- No pub/sub between servers and a file limit of 1,024.

---

## 14. Interview Questions

These come up in real time system design rounds.

| Question | Short Answer |
|---|---|
| How does a WebSocket start? | A GET with Upgrade and Connection and a key. The server replies 101 with an accept header. |
| How is the accept computed? | SHA1 of the key plus a fixed GUID in base64. It is not security. |
| Why do clients mask frames? | To stop cache poisoning in old proxies. It is not encryption so use wss. |
| How do you authenticate a browser socket? | A cookie with an Origin check or a one time ticket in the query. |
| What is cross site WebSocket hijacking? | Another site opens a socket with your cookies since CORS does not apply. |
| How do you scale WebSockets? | Pub/sub between servers plus raised file limits and a cap per server. |
| When is SSE the better choice? | When only the server sends and built in reconnect is enough. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A WebSocket starts as an HTTP GET with Upgrade and turns full duplex after 101.
- Text and binary frames carry data while control frames manage the line.
- Messages carry a type and id and replyTo and seq.
- Log in with a cookie or one time ticket and always check Origin.
- Heartbeats find dead sockets and clients resume after jittered reconnects.
- Pub/sub links servers and caps protect each one.

This completes Module 10. The next lesson **API Gateway** starts Module 11 with one front door that routes and guards every call to your services.
