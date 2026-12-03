# Designing a Real Time Client Layer

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/designing-a-real-time-client-layer

In **Polling vs Long Polling vs SSE vs WebSocket on the Client** you picked a transport. Picking it is the easy part. The hard part is how fifty components share that one pipe without stepping on each other.

![Components call hooks that go through a subscription registry and a connection manager down to a transport adapter](../images/designing-a-real-time-client-layer/overview.png)

*Four layers sit between your components and the network.*

This lesson builds a real time client layer from small parts. You will see why components must never open their own sockets and how a registry and a router keep one connection tidy. You will also run a small client against a fake transport.

---

## 1. Understanding the Terms

Learn these words first.

- **Transport adapter:** A thin wrapper that puts WebSocket or SSE or polling behind one shape the rest of the code calls.
- **Connection manager:** The one object that owns the live connection and tracks its state.
- **Topic:** A named channel such as `order:123` that a component listens to.
- **Reference count:** The number of listeners on a topic right now.
- **Envelope:** The fixed outer shape every message shares so the client can route it.

> 💡 **Think of It Like This**
> 
> Picture an apartment building with one dish antenna on the rooftop. Each flat does not put up its own dish. The cable operator in the basement keeps a register of which flats want which channel.
> 
> When the first flat asks for a cricket channel he switches it on. When a second flat asks he just adds a tick. He switches the channel off only when the last flat stops watching.
> 
> After a power cut he walks down his register and switches every ticked channel back on.
> 
> **The dish is the single connection. The register is the subscription registry. The operator restoring channels is the resubscribe step after a reconnect.**

---

## 2. Why Components Must Not Open Sockets

The quick version puts a socket inside each component. It breaks in three ways.

- **Too many connections.** A page with a header badge and a chat widget and an order panel opens three sockets. Each one pays its own handshake and heartbeat.
- **Duplicate subscriptions.** Two widgets showing the same order both ask the server for it. The server sends every update twice.
- **Leaks on unmount.** A component that forgets to close its socket keeps receiving data after the user leaves the page.

The fix is one shared layer that every component talks to.

---

## 3. The Layers and Their Jobs

Each layer does one job and knows little about the others.

![Grid listing the transport adapter and connection manager and subscription registry and message router and UI hooks with the job of each](../images/designing-a-real-time-client-layer/layers.png)

*Five layers and one job each.*

The transport adapter hides the protocol. The rest of the layer never says WebSocket. You can drop down to SSE or polling on a hostile network and nothing above it changes.

Every message uses one typed envelope. The `seq` and `id` fields are there for ordering and dedup work later. The `version` field lets an old tab spot a message shape it does not understand.

```typescript
type Envelope<T> = {
  type: string;
  topic: string;
  id: string;
  seq: number;
  timestamp: number;
  payload: T;
  version: number;
};

interface Transport {
  connect(): void;
  send(frame: object): void;
  close(): void;
  onOpen: () => void;
  onClose: () => void;
  onMessage: (env: Envelope<unknown>) => void;
}
```

The message router reads `topic` or `type` and calls only the handlers registered for it. A message for a topic nobody holds is dropped and logged.

---

## 4. The Connection State Machine

The connection manager moves through a few named states.

![State machine moving from idle to connecting to open with a loop through reconnecting and a final closed state](../images/designing-a-real-time-client-layer/states.png)

*Five states and clear moves between them.*

Only the connection manager changes state. That rule guarantees one connection per app. Closed means the app chose to stop and it will not retry. Reconnecting means the link died and the manager will try again.

How it retries is the job of the next lesson. Here we only need the state names.

---

## 5. The Subscription Registry

This is the heart of the layer.

![Two components subscribe to the same order topic and the registry counts two but sends only one subscribe frame](../images/designing-a-real-time-client-layer/refcount.png)

*Many listeners and one message on the wire.*

| Event | Count change | Sent on the wire |
|---|---|---|
| First listener joins a topic | 0 to 1 | One subscribe frame |
| Another listener joins | 1 to 2 | Nothing |
| One listener leaves | 2 to 1 | Nothing |
| Last listener leaves | 1 to 0 | One unsubscribe frame |
| Connection reopens | No change | One subscribe per active topic |

> **Golden Rule**
> 
> Golden Rule: The registry is the source of truth for what the app wants. After every reconnect it resubscribes each active topic exactly once.

Components plug in through hooks. The `useSubscription` hook subscribes on mount and returns the cleanup function so unmount releases it. The `useConnectionStatus` hook reads the manager state.

```js
import { useEffect, useSyncExternalStore } from "react";
import { realtime } from "./realtime";

export function useSubscription(topic, handler) {
  useEffect(() => realtime.subscribe(topic, handler), [topic, handler]);
}

export function useConnectionStatus() {
  return useSyncExternalStore(realtime.onStatus, realtime.getStatus);
}
```

Use that status in the UI. Show a small banner when the state is reconnecting. Mark old prices as stale until fresh data arrives. Never let a frozen number look live.

---

## 6. Keeping It Testable and Framework Agnostic

Write the core in plain JavaScript with no React imports.

Then React hooks and Vue composables become thin wrappers over it. The same core can also run inside a worker later. Tests swap in a fake transport that connects and drops on command. You can then check reconnect and resubscribe logic with no network and no timers.

When updates arrive faster than the UI can paint you need backpressure and batching. Later lessons cover that along with offline queues and syncing with your client store.

---

## 7. A Real Story: The Dealer Page With Nine Sockets

A seed company in Ranebennur in Karnataka runs a web portal where dealers track bulk orders during the sowing season.

Frontend lead Mythili Kesavan owned the dealer dashboard. Developer Dhruthi Kolluru built the order widgets. Chandrika Hulimani watched the server metrics.

> 💡 **Step by Step**
> 
> - Chandrika saw one dealer page holding nine open sockets during peak hours.
> - Dhruthi found that each widget opened its own connection and never closed it on unmount.
> - Dealers on a highway saw order status freeze after their phone switched towers.
> - Mythili built one client layer with a registry and moved every widget to `useSubscription`.
> - Each page now holds one socket and status resumes after a tower change.

![Three problems in the Ranebennur seed portal with the cause and the fix for each](../images/designing-a-real-time-client-layer/story.png)

*One shared layer replaced nine private sockets.*

---

## 8. Building the Layer in Node

This Node.js 18 script uses no packages. It runs a tiny client against a fake transport.

```js
class FakeTransport {
  constructor(log) {
    this.log = log;
    this.onOpen = () => {};
    this.onClose = () => {};
    this.onMessage = () => {};
  }
  connect() {
    this.log("wire     connect");
    this.onOpen();
  }
  send(frame) {
    this.log(`wire     send ${JSON.stringify(frame)}`);
  }
  push(envelope) {
    this.onMessage(envelope);
  }
  drop() {
    this.log("wire     connection dropped");
    this.onClose();
  }
}

class RealtimeClient {
  constructor(transport, log) {
    this.transport = transport;
    this.log = log;
    this.state = "idle";
    this.topics = new Map();
    transport.onOpen = () => this.handleOpen();
    transport.onClose = () => this.setState("reconnecting");
    transport.onMessage = (env) => this.route(env);
  }
  setState(next) {
    this.log(`state    ${this.state} -> ${next}`);
    this.state = next;
  }
  start() {
    this.setState("connecting");
    this.transport.connect();
  }
  reconnect() {
    this.transport.connect();
  }
  handleOpen() {
    const wasReconnecting = this.state === "reconnecting";
    this.setState("open");
    if (wasReconnecting) {
      for (const topic of this.topics.keys()) {
        this.transport.send({ type: "subscribe", topic });
      }
    }
  }
  subscribe(topic, handler) {
    let entry = this.topics.get(topic);
    if (!entry) {
      entry = { handlers: new Set() };
      this.topics.set(topic, entry);
      if (this.state === "open") this.transport.send({ type: "subscribe", topic });
    }
    entry.handlers.add(handler);
    this.log(`registry ${topic} refs=${entry.handlers.size}`);
    return () => {
      entry.handlers.delete(handler);
      this.log(`registry ${topic} refs=${entry.handlers.size}`);
      if (entry.handlers.size === 0) {
        this.topics.delete(topic);
        if (this.state === "open") this.transport.send({ type: "unsubscribe", topic });
      }
    };
  }
  route(env) {
    const entry = this.topics.get(env.topic);
    if (!entry) {
      this.log(`router   no handler for ${env.topic} seq=${env.seq}`);
      return;
    }
    for (const handler of entry.handlers) handler(env);
  }
}

const lines = [];
const log = (line) => lines.push(line);
const transport = new FakeTransport(log);
const client = new RealtimeClient(transport, log);

const component = (name, topic) => {
  log(`mount    ${name} on ${topic}`);
  return client.subscribe(topic, (env) => {
    log(`handler  ${name} got ${env.type} seq=${env.seq} ${JSON.stringify(env.payload)}`);
  });
};

let seq = 0;
const send = (topic, type, payload) => {
  seq += 1;
  transport.push({ type, topic, id: `m${seq}`, seq, timestamp: 1000 + seq, payload, version: 1 });
};

client.start();
const headerUnmount = component("OrderHeader", "order:123");
const timelineUnmount = component("OrderTimeline", "order:123");
const chatUnmount = component("SupportChat", "chat:77");

log("");
send("order:123", "order.status", { status: "packed" });
send("chat:77", "chat.message", { text: "Truck leaves at 4" });

log("");
log("unmount  OrderHeader");
headerUnmount();
send("order:123", "order.status", { status: "dispatched" });

log("");
transport.drop();
client.reconnect();
send("order:123", "order.status", { status: "delivered" });

log("");
log("unmount  OrderTimeline");
timelineUnmount();
send("order:123", "order.status", { status: "closed" });
chatUnmount();

log("");
const sends = lines.filter((l) => l.startsWith("wire     send")).length;
const calls = lines.filter((l) => l.startsWith("handler")).length;
log(`summary  sockets=1 wire sends=${sends} handler calls=${calls} final state=${client.state}`);

console.log(lines.join("\n"));
```

Save it as realtime.mjs and run `node realtime.mjs` to see this output.

```plaintext
state    idle -> connecting
wire     connect
state    connecting -> open
mount    OrderHeader on order:123
wire     send {"type":"subscribe","topic":"order:123"}
registry order:123 refs=1
mount    OrderTimeline on order:123
registry order:123 refs=2
mount    SupportChat on chat:77
wire     send {"type":"subscribe","topic":"chat:77"}
registry chat:77 refs=1

handler  OrderHeader got order.status seq=1 {"status":"packed"}
handler  OrderTimeline got order.status seq=1 {"status":"packed"}
handler  SupportChat got chat.message seq=2 {"text":"Truck leaves at 4"}

unmount  OrderHeader
registry order:123 refs=1
handler  OrderTimeline got order.status seq=3 {"status":"dispatched"}

wire     connection dropped
state    open -> reconnecting
wire     connect
state    reconnecting -> open
wire     send {"type":"subscribe","topic":"order:123"}
wire     send {"type":"subscribe","topic":"chat:77"}
handler  OrderTimeline got order.status seq=4 {"status":"delivered"}

unmount  OrderTimeline
registry order:123 refs=0
wire     send {"type":"unsubscribe","topic":"order:123"}
router   no handler for order:123 seq=5
registry chat:77 refs=0
wire     send {"type":"unsubscribe","topic":"chat:77"}

summary  sockets=1 wire sends=6 handler calls=5 final state=open
```

Two components shared `order:123` but only one subscribe frame went out. When the header unmounted the topic stayed alive for the timeline. After the drop each active topic was sent once. The last unmount sent the unsubscribe frame and the router then dropped the stray message.

---

## 9. Common Mistakes

These show up in many live dashboards.

- **A socket per component.** Connections multiply and updates arrive twice.
- **Unsubscribing on the first unmount.** Other listeners on that topic go silent.
- **Forgetting to resubscribe.** The socket reopens but no data flows.
- **Tying the core to React.** You cannot reuse it in a worker or test it alone.
- **Hiding the connection state.** Users trust numbers that stopped updating long ago.

---

## 10. Interview Questions

Expect these in any live feature design.

| Question | Short Answer |
|---|---|
| Why not one socket per component? | Extra connections and duplicate updates and leaks on unmount. |
| What does the registry track? | Each topic with the number of listeners on it. |
| When does an unsubscribe go out? | Only when the last listener on that topic leaves. |
| What happens after a reconnect? | Every active topic is resubscribed once. |
| Why a transport adapter? | You can swap socket for SSE or polling without touching the UI. |
| How do you test it? | Inject a fake transport that connects and drops on command. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Components never open their own sockets.
- A transport adapter hides the protocol.
- The connection manager owns one connection and its states.
- The registry counts listeners per topic.
- A typed envelope lets the router dispatch by topic or type.
- Hooks subscribe on mount and clean up on unmount.
- Show a banner while reconnecting and mark stale data.

The next lesson is **WebSocket Client, Reconnect and Heartbeat**.
