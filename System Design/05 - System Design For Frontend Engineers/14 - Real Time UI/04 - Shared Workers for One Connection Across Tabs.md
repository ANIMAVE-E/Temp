# Shared Workers for One Connection Across Tabs

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/shared-workers-for-one-connection-across-tabs

The socket from **WebSocket Client, Reconnect and Heartbeat** now behaves well inside one tab. Real users rarely keep one tab though. An ops person may keep six tabs of the same dashboard open all day.

![Every tab connects to one SharedWorker through a port and the worker keeps the socket and counts topics and sends each frame only to tabs that asked](../images/shared-workers-for-one-connection-across-tabs/overview.png)

*Many tabs share one socket through one worker.*

This lesson shows why a socket in every tab hurts and how a SharedWorker fixes it. It covers closed tabs and browser support and the Web Lock fallback. A Node script then runs both designs.

---

## 1. Understanding the Terms

Learn these words first.

- **SharedWorker:** One worker that every same origin tab with the same script URL and name can reach.
- **Port:** A two way message pipe between one tab and the shared worker.
- **Fan out:** One incoming frame copied to each port that wants it.
- **Refcount:** How many tabs want a topic right now.
- **Leader tab:** The one tab that holds a lock and does the shared work.

> 💡 **Think of It Like This**
> 
> Picture six parents in one colony who each ride a scooter to drop a child at the same school. So they hire one school van.
> 
> The driver keeps a list of which child gets off at which stop. A parent texts the night before when a child will be absent. If nobody comes out after two honks the driver moves on.
> 
> One lane is too narrow for the van. Parents there keep a rota card and whoever holds it drives the rest. If that parent leaves town the card passes on.
> 
> **The van is the SharedWorker and the stop list is the subscription table. An absence text is the goodbye message and the honks are a heartbeat. The rota card is a Web Lock.**

---

## 2. The Cost of One Socket per Tab

Each tab built from the earlier lessons opens its own connection.

![Two columns compare six tabs with six sockets and six chimes and six heartbeats against six tabs sharing one socket and one chime and one heartbeat](../images/shared-workers-for-one-connection-across-tabs/problem.png)

*Six tabs should cost about as much as one.*

The server pays for every idle socket and users hear each alert six times. **Cross Tab State Sync** showed how tabs talk. Here we give the live link one owner.

---

## 3. How a SharedWorker Works

A tab creates the worker and talks to it through a port.

```js
const worker = new SharedWorker("/live-worker.js", { name: "live-v42" });
const port = worker.port;

port.onmessage = (event) => render(event.data);
port.start();

port.postMessage({ type: "auth", ticket: await fetchTicket() });
port.postMessage({ type: "subscribe", topic: "orders" });

setInterval(() => port.postMessage({ type: "alive" }), 10000);

window.addEventListener("pagehide", () => {
  port.postMessage({ type: "goodbye" });
});
```

Every tab that runs `new SharedWorker(url)` with the same URL and name reaches the same instance. The worker hears an `onconnect` event for each tab and keeps the port from it. Messages flow both ways through `port.postMessage`. A dedicated worker from **Web Workers and OffscreenCanvas** serves one tab. The shared one lives until its last tab closes.

---

## 4. The Worker Owns the Socket

The worker holds the WebSocket along with all of its reconnect logic.

```js
const ports = new Map();
const refs = new Map();
let ws = null;

onconnect = (event) => {
  const port = event.ports[0];
  ports.set(port, { topics: new Set(), lastSeen: Date.now() });
  port.onmessage = (msg) => handle(port, msg.data);
};

function fanOut(frame) {
  for (const [port, info] of ports) {
    if (info.topics.has(frame.topic)) port.postMessage(frame);
  }
}

setInterval(() => {
  for (const [port, info] of ports) {
    if (Date.now() - info.lastSeen > 30000) dropPort(port);
  }
}, 10000);
```

![A server frame for orders reaches the worker which checks the refcount and sends copies to tabs A and B while tab C that wants stock gets nothing](../images/shared-workers-for-one-connection-across-tabs/fanout.png)

*Only interested ports receive a frame.*

The worker keeps a topic set per port and a refcount per topic. It subscribes on the server when a count reaches one and unsubscribes at zero. Two tabs watching orders cost one subscription.

Ports fire no close event when a tab dies. So each tab sends a goodbye on `pagehide`. A crashed tab never sends one. The worker drops any port that has stayed silent past 30 seconds as a backup.

> **Golden Rule**
> 
> Golden Rule: Never trust a goodbye alone. Pair it with a heartbeat for each port.

---

## 5. Browser Support and the Fallback

SharedWorker runs in Chromium and Firefox and came back to Safari in version 16.

Chrome for Android still lacks it and many Indian users live there. So feature detect and fall back to a leader tab.

![If SharedWorker exists one worker holds the socket and if not every tab asks for one Web Lock and the holder opens the socket and broadcasts until it closes and the next tab takes over](../images/shared-workers-for-one-connection-across-tabs/choice.png)

*Detect support first and fall back to a leader.*

```js
const live = new BroadcastChannel("live");

if ("SharedWorker" in window) startSharedWorker();
else navigator.locks.request("live-socket", () => {
  const ws = openSocket();
  ws.onmessage = (e) => {
    render(JSON.parse(e.data));
    live.postMessage(e.data);
  };
  return new Promise(() => {});
});

live.onmessage = (e) => render(JSON.parse(e.data));
```

The lock request never settles so the leader keeps it until its tab closes. The browser then grants the lock to the next tab in line. That tab opens a fresh socket. Followers send their subscriptions to the leader over the same channel.

---

## 6. What to Keep per Tab

Share the connection and the data. Keep the view local.

| Shared in the worker | Kept in each tab |
|---|---|
| The socket and reconnect timers | Scroll position and open drawers |
| Topic refcounts and the server feed | Draft text and form focus |
| A cache of recent frames | Which panel or filter is showing |

A worker cannot play audio or touch the DOM. Let tabs report focus and ask only the focused tab to play the chime. Workers also cannot read localStorage or cookies through script. So a tab fetches the ticket and sends it over its port. A same site cookie also works because the browser attaches it to the worker handshake.

To debug open `chrome://inspect/#workers` in Chrome or `about:debugging` in Firefox. The worker gets its own console there.

---

## 7. A Real Story: The Toy Store That Rang Eight Times

An online store for wooden toys in Koppal in Karnataka runs a live order desk for its packing staff.

Frontend lead Sangamesh Hugar owned the desk. Developer Vishalakshi Totad wrote the worker. Kashinath Khuba ran the packing floor and heard every chime.

> 💡 **Step by Step**
> 
> - During a festival sale the socket server hit its connection limit before noon.
> - Vishalakshi found each packer kept eight tabs open with a socket each.
> - Kashinath said one order made the room ring eight times.
> - Sangamesh moved the socket into a SharedWorker and let only the focused tab chime.
> - The Android tablets still opened many sockets so the team added the Web Lock leader.

![Three problems on the Koppal toy store desk with the cause and the fix for each](../images/shared-workers-for-one-connection-across-tabs/story.png)

*One worker and one leader fixed three problems.*

---

## 8. Simulating Both Designs in Node

This Node.js 18 script uses no packages. Fake ports and a fake lock queue keep the output the same on every run.

```js
const stats = { sockets: 0, deliveries: 0 };

class FakeSocket {
  constructor(owner) {
    stats.sockets += 1;
    this.owner = owner;
    this.open = true;
    console.log(`  socket #${stats.sockets} opened by ${owner}`);
  }
  send(frame) {
    console.log(`  socket -> server ${JSON.stringify(frame)}`);
  }
  close() {
    this.open = false;
    console.log(`  socket closed (${this.owner})`);
  }
}

class FakePort {
  constructor(tab, hub) {
    this.tab = tab;
    this.hub = hub;
    this.onmessage = null;
  }
  postMessage(msg) {
    this.hub.receive(this, msg);
  }
  deliver(msg) {
    stats.deliveries += 1;
    console.log(`  ${this.tab} got ${msg.topic}: ${msg.text}`);
  }
}

class SharedHub {
  constructor() {
    this.socket = null;
    this.ports = new Map();
    this.refs = new Map();
  }
  onconnect(tab) {
    const port = new FakePort(tab, this);
    this.ports.set(port, new Set());
    if (!this.socket) this.socket = new FakeSocket("shared worker");
    console.log(`  ${tab} connected (ports: ${this.ports.size})`);
    return port;
  }
  receive(port, msg) {
    const topics = this.ports.get(port);
    if (msg.type === "subscribe" && !topics.has(msg.topic)) {
      topics.add(msg.topic);
      const count = (this.refs.get(msg.topic) || 0) + 1;
      this.refs.set(msg.topic, count);
      if (count === 1) this.socket.send({ type: "sub", topic: msg.topic });
    }
    if (msg.type === "goodbye") {
      for (const topic of topics) {
        const count = this.refs.get(topic) - 1;
        if (count === 0) {
          this.refs.delete(topic);
          this.socket.send({ type: "unsub", topic });
        } else this.refs.set(topic, count);
      }
      this.ports.delete(port);
      console.log(`  ${port.tab} said goodbye (ports: ${this.ports.size})`);
      if (this.ports.size === 0) {
        this.socket.close();
        this.socket = null;
      }
    }
  }
  fromServer(msg) {
    console.log(`server pushes ${msg.topic}`);
    for (const [port, topics] of this.ports) if (topics.has(msg.topic)) port.deliver(msg);
  }
  refTable() {
    return [...this.refs].map(([t, n]) => `${t}=${n}`).join(" ");
  }
}

console.log("Part A: one SharedWorker for three tabs");
const hub = new SharedHub();
const a = hub.onconnect("tab A");
const b = hub.onconnect("tab B");
const c = hub.onconnect("tab C");
a.postMessage({ type: "subscribe", topic: "orders" });
b.postMessage({ type: "subscribe", topic: "orders" });
b.postMessage({ type: "subscribe", topic: "chat" });
c.postMessage({ type: "subscribe", topic: "stock" });
console.log(`refcounts: ${hub.refTable()}`);
hub.fromServer({ topic: "orders", text: "order 101 placed" });
hub.fromServer({ topic: "chat", text: "hello from support" });
hub.fromServer({ topic: "stock", text: "elephant toy low" });
b.postMessage({ type: "goodbye" });
console.log(`refcounts: ${hub.refTable()}`);
hub.fromServer({ topic: "orders", text: "order 102 placed" });
console.log(`Part A total: sockets=${stats.sockets} deliveries=${stats.deliveries}`);
console.log("");

stats.sockets = 0;
stats.deliveries = 0;

class FakeLocks {
  constructor() {
    this.holder = null;
    this.queue = [];
  }
  request(name, tab, onGranted) {
    if (!this.holder) {
      this.holder = tab;
      onGranted(tab);
    } else {
      this.queue.push({ tab, onGranted });
      console.log(`  ${tab} waits for lock "${name}" (queue: ${this.queue.map((q) => q.tab).join(", ")})`);
    }
  }
  release(tab) {
    if (this.holder !== tab) {
      this.queue = this.queue.filter((q) => q.tab !== tab);
      return;
    }
    this.holder = null;
    const next = this.queue.shift();
    if (next) {
      this.holder = next.tab;
      next.onGranted(next.tab);
    }
  }
}

class FakeChannel {
  constructor() {
    this.members = new Map();
  }
  join(tab, onMessage) {
    this.members.set(tab, onMessage);
  }
  leave(tab) {
    this.members.delete(tab);
  }
  postMessage(from, msg) {
    for (const [tab, fn] of this.members) if (tab !== from) fn(msg);
  }
}

console.log("Part B: leader election with a lock and a channel");
const locks = new FakeLocks();
const channel = new FakeChannel();
const leader = { tab: null, socket: null };

function becomeLeader(tab) {
  leader.tab = tab;
  console.log(`  ${tab} holds the lock and is leader`);
  leader.socket = new FakeSocket(tab);
}

function serverPush(text) {
  console.log(`server pushes orders via ${leader.tab}`);
  stats.deliveries += 1;
  console.log(`  ${leader.tab} got orders: ${text}`);
  channel.postMessage(leader.tab, { topic: "orders", text });
}

for (const tab of ["tab A", "tab B", "tab C"]) {
  channel.join(tab, (msg) => {
    stats.deliveries += 1;
    console.log(`  ${tab} got ${msg.topic} on channel: ${msg.text}`);
  });
  locks.request("live-socket", tab, becomeLeader);
}
serverPush("order 103 placed");
console.log("tab A closes");
leader.socket.close();
channel.leave("tab A");
locks.release("tab A");
serverPush("order 104 placed");
console.log(`Part B total: sockets=${stats.sockets} deliveries=${stats.deliveries}`);
console.log("Three lone tabs would open sockets=3");
```

Save it as tabs.mjs and run `node tabs.mjs` to see this output.

```plaintext
Part A: one SharedWorker for three tabs
  socket #1 opened by shared worker
  tab A connected (ports: 1)
  tab B connected (ports: 2)
  tab C connected (ports: 3)
  socket -> server {"type":"sub","topic":"orders"}
  socket -> server {"type":"sub","topic":"chat"}
  socket -> server {"type":"sub","topic":"stock"}
refcounts: orders=2 chat=1 stock=1
server pushes orders
  tab A got orders: order 101 placed
  tab B got orders: order 101 placed
server pushes chat
  tab B got chat: hello from support
server pushes stock
  tab C got stock: elephant toy low
  socket -> server {"type":"unsub","topic":"chat"}
  tab B said goodbye (ports: 2)
refcounts: orders=1 stock=1
server pushes orders
  tab A got orders: order 102 placed
Part A total: sockets=1 deliveries=5

Part B: leader election with a lock and a channel
  tab A holds the lock and is leader
  socket #1 opened by tab A
  tab B waits for lock "live-socket" (queue: tab B)
  tab C waits for lock "live-socket" (queue: tab B, tab C)
server pushes orders via tab A
  tab A got orders: order 103 placed
  tab B got orders on channel: order 103 placed
  tab C got orders on channel: order 103 placed
tab A closes
  socket closed (tab A)
  tab B holds the lock and is leader
  socket #2 opened by tab B
server pushes orders via tab B
  tab B got orders: order 104 placed
  tab C got orders on channel: order 104 placed
Part B total: sockets=2 deliveries=5
Three lone tabs would open sockets=3
```

Part A used one socket for three tabs and each frame reached only interested tabs. The goodbye from tab B dropped chat to zero so the worker unsubscribed. In Part B tab A led until it closed. Then tab B took the lock and opened a new socket.

---

## 9. Common Mistakes

These show up in many multi tab apps.

- **No fallback.** The app breaks on Chrome for Android.
- **Waiting for a close event on ports.** It never fires so dead ports pile up.
- **Sharing view state.** One tab scrolls and every other tab jumps.
- **Reading localStorage in the worker.** It is missing there so auth silently fails.
- **Old worker and new tabs.** Put the build version in the worker name so a deploy starts a fresh worker.

---

## 10. Interview Questions

Expect these when a design has many open tabs.

| Question | Short Answer |
|---|---|
| Why share one socket across tabs? | It cuts server load and duplicate alerts and saves battery and data. |
| How does the worker know a tab closed? | The tab sends a goodbye on pagehide and silent ports time out. |
| How do you avoid extra subscriptions? | Keep a refcount per topic and subscribe only on the first tab. |
| What if SharedWorker is missing? | Elect a leader with a Web Lock and share frames over BroadcastChannel. |
| How does a worker get the auth ticket? | A tab sends it over the port or a same site cookie rides the handshake. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- One socket per tab wastes server capacity and battery and repeats alerts.
- A SharedWorker is one instance for all same origin tabs and talks through ports.
- The worker fans frames out by topic with refcounts.
- Use a goodbye on pagehide plus a heartbeat per port.
- Chrome for Android needs a Web Lock leader with BroadcastChannel.
- Keep view state in tabs and pass auth in from a tab.

The next lesson is **Message Ordering and Deduplication on the Client**.
