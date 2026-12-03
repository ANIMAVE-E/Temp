# Offline Queue for Real Time Messages

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/offline-queue-for-real-time-messages

A student types a doubt in a live class chat just as the train enters a tunnel. The socket is closed. Calling `send` now throws or drops the frame silently. The doubt vanishes.

![A message gets a clientMsgId and shows at once with a clock icon then waits in a queue until the socket returns and is flushed in order](../images/offline-queue-for-real-time-messages/overview.png)

*Every outgoing message is shown first and sent when the socket allows.*

This lesson builds an outgoing queue for socket messages such as chat lines and reactions and live edits. It covers client ids and acks and resends. It also covers persistence and expiry and merging. A Node script runs the flow.

---

## 1. Understanding the Terms

Learn these words first.

- **Outgoing queue:** A first in first out list of frames waiting for an open socket.
- **clientMsgId:** A unique id the browser creates before the first send attempt.
- **Ack:** A reply from the server that carries the clientMsgId with the server id and seq.
- **Durable message:** Something the user would miss if it were lost.
- **Ephemeral event:** Something only useful right now such as typing dots.
- **Coalescing:** Replacing a queued update with a newer one.

> 💡 **Think of It Like This**
> 
> Picture a yatra group leader on the walking route to Kedarnath with no signal for most of the climb. Pilgrims hand him notes for their families and he numbers each one.
> 
> At a rest point with signal he sends the notes in number order. Each family replies with the note number. If a reply never comes he resends that note with the same number so the family knows it is a repeat.
> 
> A note saying we stop for tea in five minutes is useless an hour later so he skips it. For the group location he sends only the latest spot.
> 
> **The diary is the queue and the note number is the clientMsgId. The family reply is the ack. Tea notes are ephemeral and the location is coalesced.**

---

## 2. Where This Fits in the Offline Story

Module 7 already gave us the base pieces.

**Detecting Online and Offline State** showed how the page learns the network is gone. **Queueing Actions While Offline** built an IndexedDB outbox for HTTP actions. **Offline First and Sync Conflicts** handled clashing edits. A socket adds new problems. It can drop while the browser still reports online and each send needs an ack on that socket.

---

## 3. The Queue and the Client Id

The id is created before anything touches the network.

On tap the client calls `crypto.randomUUID()` and stores the message under that clientMsgId. The bubble appears at once with a clock icon and the frame joins the queue. An open socket flushes it right away. Otherwise it waits.

Tag each frame with its chat id so every chat keeps its own order on flush.

> **Golden Rule**
> 
> Golden Rule: The clientMsgId is born once and never changes. Every resend of that message carries the same id.

---

## 4. Acks and Message States

A frame leaving the browser is not a message saved on the server.

![A pending message becomes sent on ack or is resent with the same id and becomes failed after the retry limit](../images/offline-queue-for-real-time-messages/states.png)

*Only an ack moves a message from pending to sent.*

The server saves the message and replies with an ack holding the clientMsgId plus its own id and seq. On arrival the client finds the pending bubble and swaps in the server id so the clock becomes a tick. Each message also gets an ack timer. If it fires the client resends. With the same id the server returns the earlier ack instead of saving a second row. This is the idempotency from **Message Ordering and Deduplication on the Client** in the other direction.

Cap retries at about three. Then mark the bubble failed with a tap to retry option that puts it back in the queue. Delivery ticks and edit conflicts come in later lessons.

---

## 5. What Belongs in the Queue

Not every frame deserves to wait.

![Two columns show durable frames that queue and ephemeral frames that are dropped or merged](../images/offline-queue-for-real-time-messages/kinds.png)

*Queue what the user would miss and drop the rest.*

Typing dots from ten minutes ago would confuse the other person so drop them while offline. Cursor moves and field values only need the newest state so replace a queued one in place. Give each item an expiry and cap the queue size so a long outage cannot fill memory.

| Frame kind | While the socket is down |
|---|---|
| Chat message | Queue with an ack timer and retries. |
| Reaction or edit | Queue and expire after a set time. |
| Cursor or field value | Keep only the newest one. |
| Typing or presence ping | Drop it at once. |

---

## 6. Flushing After Reconnect

Order of steps matters when the socket returns.

![After reconnect the client resubscribes then puts unacked messages at the front and flushes each chat queue in order with ack timers](../images/offline-queue-for-real-time-messages/reconnect.png)

*Resubscribe first and then flush.*

After **WebSocket Client, Reconnect and Heartbeat** opens a new socket the client resubscribes first. Messages sent before the drop but never acked go back to the front. Then the queue flushes in order.

A memory queue dies with the tab. Write each durable item to IndexedDB as in **Queueing Actions While Offline** and delete it on ack. On load restore fresh rows in creation order so a crash loses no drafts.

---

## 7. A Real Story: The Doubts That Never Reached the Teacher

A coaching institute in Sikar in Rajasthan runs live evening classes with a doubt chat for students in nearby hostels.

Frontend lead Mamta Sihag owned the class app. Ramniwas Bijarnia wrote the socket layer and faculty coordinator Manju Bajiya collected complaints from teachers.

> 💡 **Step by Step**
> 
> - Manju reported that students swore they had asked doubts the teacher never saw.
> - Ramniwas found send was called on a closed socket when hostel wifi blinked.
> - Mamta added a per class queue with a clientMsgId and a clock icon on each bubble.
> - The first resend logic made a fresh id each time so one doubt showed up thrice.
> - Reusing the id let the server dedup and typing events were kept out of the queue.

![Three doubt chat bugs at the Sikar coaching institute with the root cause and the fix for each](../images/offline-queue-for-real-time-messages/story.png)

*A queue with stable ids fixed all three bugs.*

---

## 8. Simulating the Client in Node

This Node.js 18 script uses no packages and a fake clock.

```js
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
  run() {
    while (this.tasks.length) {
      this.tasks.sort((a, b) => a.at - b.at || a.id - b.id);
      const next = this.tasks.shift();
      this.now = next.at;
      next.fn();
    }
  }
}

const clock = new FakeClock();
const wire = [];
const log = (msg) => console.log(`${String(clock.now).padStart(5)}ms  ${msg}`);
const toWire = (dir, frame) => wire.push(`${String(clock.now).padStart(5)}ms  ${dir}${frame}`);

const server = {
  byClientId: new Map(),
  seq: 0,
  loseAckFor: new Set(["c4"]),
  receive(frame) {
    toWire("server got  ", `${frame.type} ${frame.clientMsgId ?? frame.field ?? ""}`.trim());
    if (frame.type !== "message") return;
    let saved = this.byClientId.get(frame.clientMsgId);
    if (saved) {
      log(`server  ${frame.clientMsgId} seen before so no new row`);
    } else {
      this.seq += 1;
      saved = { serverId: `s${this.seq}`, seq: this.seq };
      this.byClientId.set(frame.clientMsgId, saved);
    }
    if (this.loseAckFor.has(frame.clientMsgId)) {
      this.loseAckFor.delete(frame.clientMsgId);
      log(`network ack for ${frame.clientMsgId} lost`);
      return;
    }
    clock.setTimeout(() => client.onAck({ clientMsgId: frame.clientMsgId, ...saved }), 40);
  },
};

const socket = {
  open: true,
  send(frame) {
    if (!this.open) throw new Error("socket closed");
    toWire("client sent ", `${frame.type} ${frame.clientMsgId ?? frame.field ?? ""}`.trim());
    clock.setTimeout(() => server.receive(frame), 20);
  },
};

const client = {
  queue: [],
  messages: new Map(),
  ackTimeoutMs: 3000,
  maxAttempts: 3,
  nextId: 1,
  setState(msg, state) {
    msg.history.push(state);
    log(`${msg.clientMsgId} ${state}${msg.serverId ? " as " + msg.serverId : ""}`);
  },
  sendMessage(text) {
    const msg = { clientMsgId: `c${this.nextId++}`, text, attempts: 0, history: [], timer: null };
    this.messages.set(msg.clientMsgId, msg);
    this.setState(msg, "pending");
    this.queue.push({ type: "message", clientMsgId: msg.clientMsgId, text });
    this.flush();
  },
  sendTyping() {
    if (!socket.open) {
      log("typing dropped while offline");
      return;
    }
    socket.send({ type: "typing" });
  },
  sendCursor(line) {
    const old = this.queue.find((f) => f.type === "cursor");
    if (old && !socket.open) {
      log(`cursor line ${old.line} replaced by line ${line}`);
      old.line = line;
      return;
    }
    this.queue.push({ type: "cursor", field: `line${line}`, line });
    this.flush();
  },
  flush() {
    if (!socket.open) return;
    while (this.queue.length) {
      const frame = this.queue.shift();
      if (frame.type === "cursor") frame.field = `line${frame.line}`;
      socket.send(frame);
      if (frame.type === "message") this.watchAck(frame);
    }
  },
  watchAck(frame) {
    const msg = this.messages.get(frame.clientMsgId);
    msg.attempts += 1;
    msg.timer = clock.setTimeout(() => this.onAckTimeout(msg, frame), this.ackTimeoutMs);
  },
  onAckTimeout(msg, frame) {
    if (msg.attempts >= this.maxAttempts) {
      this.setState(msg, "failed");
      return;
    }
    log(`${msg.clientMsgId} no ack after ${this.ackTimeoutMs}ms so resend attempt ${msg.attempts + 1}`);
    this.queue.unshift(frame);
    this.flush();
  },
  onAck(ack) {
    toWire("client got  ", `ack ${ack.clientMsgId} ${ack.serverId} seq ${ack.seq}`);
    const msg = this.messages.get(ack.clientMsgId);
    if (msg.history.at(-1) === "sent") return;
    clock.clearTimeout(msg.timer);
    msg.serverId = ack.serverId;
    this.setState(msg, "sent");
  },
  onDisconnect() {
    socket.open = false;
    for (const msg of this.messages.values()) {
      if (msg.history.at(-1) === "pending" && msg.timer) clock.clearTimeout(msg.timer);
    }
    log("socket closed");
  },
  onReconnect() {
    socket.open = true;
    log("socket open again");
    socket.send({ type: "subscribe", field: "doubts" });
    const unacked = [...this.messages.values()].filter(
      (m) => m.history.at(-1) === "pending" && m.attempts > 0 && !this.queue.some((f) => f.clientMsgId === m.clientMsgId),
    );
    for (const m of unacked.reverse()) this.queue.unshift({ type: "message", clientMsgId: m.clientMsgId, text: m.text });
    log(`flush ${this.queue.length} queued frames in order`);
    this.flush();
  },
};

clock.setTimeout(() => client.sendMessage("Good evening Sir"), 0);
clock.setTimeout(() => client.sendMessage("Is the test on Sunday"), 10);
clock.setTimeout(() => client.onDisconnect(), 200);
clock.setTimeout(() => client.sendMessage("Doubt in question 14"), 300);
clock.setTimeout(() => client.sendTyping(), 310);
clock.setTimeout(() => client.sendMessage("Photo of my working"), 320);
clock.setTimeout(() => client.sendCursor(3), 330);
clock.setTimeout(() => client.sendTyping(), 340);
clock.setTimeout(() => client.sendCursor(7), 350);
clock.setTimeout(() => client.sendMessage("Thank you Sir"), 360);
clock.setTimeout(() => client.onReconnect(), 2000);
clock.run();

console.log("\nstate history");
for (const m of client.messages.values()) {
  console.log(`  ${m.clientMsgId} ${m.history.join(" > ").padEnd(16)} ${m.serverId}  attempts ${m.attempts}`);
}
console.log("\nwire log");
for (const line of wire) console.log(line);
console.log(`\nserver rows ${server.byClientId.size}`);
```

Save it as queue.mjs and run `node queue.mjs` to see this output.

```plaintext
    0ms  c1 pending
   10ms  c2 pending
   60ms  c1 sent as s1
   70ms  c2 sent as s2
  200ms  socket closed
  300ms  c3 pending
  310ms  typing dropped while offline
  320ms  c4 pending
  340ms  typing dropped while offline
  350ms  cursor line 3 replaced by line 7
  360ms  c5 pending
 2000ms  socket open again
 2000ms  flush 4 queued frames in order
 2020ms  network ack for c4 lost
 2060ms  c3 sent as s3
 2060ms  c5 sent as s5
 5000ms  c4 no ack after 3000ms so resend attempt 2
 5020ms  server  c4 seen before so no new row
 5060ms  c4 sent as s4

state history
  c1 pending > sent   s1  attempts 1
  c2 pending > sent   s2  attempts 1
  c3 pending > sent   s3  attempts 1
  c4 pending > sent   s4  attempts 2
  c5 pending > sent   s5  attempts 1

wire log
    0ms  client sent message c1
   10ms  client sent message c2
   20ms  server got  message c1
   30ms  server got  message c2
   60ms  client got  ack c1 s1 seq 1
   70ms  client got  ack c2 s2 seq 2
 2000ms  client sent subscribe doubts
 2000ms  client sent message c3
 2000ms  client sent message c4
 2000ms  client sent cursor line7
 2000ms  client sent message c5
 2020ms  server got  subscribe doubts
 2020ms  server got  message c3
 2020ms  server got  message c4
 2020ms  server got  cursor line7
 2020ms  server got  message c5
 2060ms  client got  ack c3 s3 seq 3
 2060ms  client got  ack c5 s5 seq 5
 5000ms  client sent message c4
 5020ms  server got  message c4
 5060ms  client got  ack c4 s4 seq 4

server rows 5
```

During the outage both typing events were dropped and cursor line 3 gave way to line 7. After reconnect the queue flushed in order. The ack for c4 was lost so the client resent it after three seconds. The server found c4 already saved and kept five rows.

---

## 9. Common Mistakes

These turn up in many chat apps.

- **Sending on a closed socket.** Messages vanish with no error.
- **A new id on every resend.** The server saves copies.
- **Treating a send as delivered.** Wait for the ack before the tick.
- **Queueing typing and presence.** Stale signals appear after reconnect.
- **Retrying forever.** Show a failed state with tap to retry.

---

## 10. Interview Questions

Expect these in any chat or collaboration design.

| Question | Short Answer |
|---|---|
| Why make the id on the client? | The bubble needs an id at once and resends must reuse it. |
| How does a message become sent? | An ack with its clientMsgId and the server id arrives. |
| What happens if an ack is lost? | The timer fires and the same message is resent and deduped. |
| Which frames should not queue? | Typing and presence pings and stale cursor moves. |
| How do queued messages survive a reload? | Keep them in IndexedDB and delete each one on ack. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Never call send on a closed socket and queue durable frames instead.
- Give each message a clientMsgId and show it at once as pending.
- Move pending to sent only on an ack from the server.
- Resend unacked messages with the same id so the server dedups.
- Cap retries and show a failed state with tap to retry.

The next lesson is **Syncing Real Time Data with the Client Store**.
