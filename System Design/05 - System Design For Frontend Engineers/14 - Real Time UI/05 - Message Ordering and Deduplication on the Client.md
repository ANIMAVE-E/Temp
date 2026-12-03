# Message Ordering and Deduplication on the Client

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/message-ordering-and-deduplication-on-the-client

The envelope from **Designing a Real Time Client Layer** gave every message an id and a seq number. They only help if the client reads them. A chat that shows a reply twice or an answer above its question looks broken.

![A frame from any channel is dropped if its id was seen and otherwise its seq is checked so it is applied in order or held back](../images/message-ordering-and-deduplication-on-the-client/overview.png)

*Every frame passes an id check and then a seq check.*

This lesson explains why copies and reordering happen and what delivery guarantees mean. It covers the seen set and the seq buffer and gap filling and entity versions. A Node script then runs it all.

---

## 1. Understanding the Terms

Learn these words first.

- **Duplicate:** The same message delivered more than once.
- **Seq number:** A counter the server stamps on each message in one stream.
- **Gap:** A missing seq between the last applied message and a newer one.
- **Seen set:** A capped list of recent message ids the client has handled.
- **Entity version:** A number that grows each time the server changes a record.
- **Idempotent handler:** Code where applying one message twice changes nothing.

> 💡 **Think of It Like This**
> 
> Picture a cloth shop owner who orders twenty bales of cotton from a distant mill. Each bale carries a number.
> 
> The transporter sometimes resends a bale he thinks went missing. So the clerk ticks each number in a register and returns any second copy. Bale nine may arrive while bale eight is still on a train. He keeps nine aside and stacks bales in number order.
> 
> If bale eight is still missing by evening he phones the transporter and asks for everything after bale seven.
> 
> **The register is the seen set and the bale number is the seq. Keeping nine aside is the buffer and the phone call is the gap fetch.**

---

## 2. Why Messages Arrive Twice or Out of Order

The network rarely hands the client a clean line of messages.

![Two columns list why copies arrive and why order breaks on the client](../images/message-ordering-and-deduplication-on-the-client/causes.png)

*Copies and disorder come from normal behaviour.*

After a reconnect from **WebSocket Client, Reconnect and Heartbeat** the server often replays recent frames to be safe. The client may also refetch the same data over HTTP. Two server nodes can push frames for one chat at the same moment. The client must expect all of it.

---

## 3. Delivery Guarantees in Plain Words

Every real time system picks one of these promises.

| Guarantee | What it means for the client |
|---|---|
| At most once | A message comes once or never. Losses are silent. |
| At least once | A message always comes but may come again. |
| Exactly once | In practice this is at least once plus client dedup. |

Chat cannot lose messages so servers choose at least once and resend when unsure. The client then skips what it has already handled.

> **Golden Rule**
> 
> Golden Rule: Assume every message can arrive twice and late. Design handlers so neither breaks the screen.

---

## 4. Deduplication With a Bounded Seen Set

Every message carries a unique id from the server.

The client keeps recent ids in a `Map` and drops any message whose id is already there. A set that grows forever leaks memory in a tab open all week. So cap it with an LRU limit such as 500 ids or a time window such as five minutes. Old ids can fall out because the seq check still catches very old messages. This is the same idea as **Request Deduplication, Cancellation and Retry** applied to pushed messages instead of outgoing requests.

Handlers should also be idempotent. Store a message by its id in a keyed map instead of pushing it onto an array. Then a copy that slips past the seen set only rewrites the same entry.

---

## 5. Ordering With a Per Stream Seq

Order matters inside one conversation and not across the whole app.

![A seq is compared with the expected one and dropped or applied or buffered](../images/message-ordering-and-deduplication-on-the-client/ordering.png)

*Lower is dropped and equal is applied and higher is buffered.*

Keep a counter for each chat or order and not one global counter so chats never wait on each other. A message with the next seq is applied and then the buffer drains any waiting ones. A higher seq means a gap so the message waits in the buffer.

Give the gap a timer of one or two seconds because the missing frame often turns up on its own. Otherwise ask for everything after the last applied seq. Server Sent Events do this through the `Last-Event-ID` header. On a socket send a resume request with the seq. If the fetch fails or the server says the history is gone then refetch the whole stream.

```js
ws.onopen = () => {
  for (const [stream, state] of streams) {
    ws.send(JSON.stringify({ type: "resume", stream, afterSeq: state.lastSeq }));
  }
};

function onGapTimeout(stream) {
  const state = streams.get(stream);
  fetch("/api/messages?stream=" + stream + "&after=" + state.lastSeq)
    .then((res) => res.json())
    .then((list) => list.forEach((msg) => receive(msg, "fetch")))
    .catch(() => refetchWholeStream(stream));
}
```

---

## 6. Versions Beat Arrival Time

Some messages carry the full new state of a record rather than a chat line.

![Two columns compare last arrival wins with highest version wins for a late edit](../images/message-ordering-and-deduplication-on-the-client/version.png)

*Compare versions and never trust arrival order.*

Store the version with each entity and ignore anything that is not higher. Timestamps from phones and servers come from clocks that drift by seconds so never sort by them. While a gap is open show a small syncing note near the list so users know newer messages are on the way.

---

## 7. A Real Story: The Furniture Chat That Spoke Backwards

A marketplace for wood inlay furniture in Hoshiarpur in Punjab lets buyers chat live with the craftsmen.

Frontend lead Harjot Bhullar owned the chat. Rupinder Cheema wrote the message layer and support head Simranpreet Kahlon read every complaint.

> 💡 **Step by Step**
> 
> - Simranpreet forwarded screenshots where every craftsman reply showed up twice.
> - Rupinder found the socket replayed frames after reconnect while a refetch added the same ones.
> - Harjot asked why a price quote sat above the question that asked for it.
> - The team added a capped seen set and a per chat seq buffer with a gap fetch.
> - A late edit had also restored an old table price so every listing got a version check.

![Three chat bugs at the Hoshiarpur furniture marketplace with the root cause and the fix for each](../images/message-ordering-and-deduplication-on-the-client/story.png)

*Ids and seq numbers and versions fixed three bugs.*

---

## 8. Simulating the Client in Node

This Node.js 18 script uses no packages. A fake clock keeps the output identical on every run.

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

class SeenSet {
  constructor(limit) {
    this.limit = limit;
    this.ids = new Map();
  }
  has(id) {
    return this.ids.has(id);
  }
  add(id) {
    this.ids.set(id, true);
    if (this.ids.size <= this.limit) return null;
    const oldest = this.ids.keys().next().value;
    this.ids.delete(oldest);
    return oldest;
  }
}

const clock = new FakeClock();
const log = (msg) => console.log(`${String(clock.now).padStart(5)}ms  ${msg}`);

const serverLog = [1, 2, 3, 4, 5, 6, 7, 8].map((seq) => ({ id: `m${seq}`, seq, text: `line ${seq}` }));
const server = {
  fetchAfter(seq) {
    return serverLog.filter((m) => m.seq > seq && m.seq <= 7);
  },
};

const client = {
  lastSeq: 0,
  buffer: new Map(),
  applied: [],
  seen: new SeenSet(5),
  gapTimer: null,
  gapOpen: false,
  entities: new Map(),
};

function apply(msg) {
  client.lastSeq = msg.seq;
  client.applied.push(msg.seq);
  log(`apply ${msg.id} seq ${msg.seq}`);
}

function drain() {
  while (client.buffer.has(client.lastSeq + 1)) {
    const msg = client.buffer.get(client.lastSeq + 1);
    client.buffer.delete(msg.seq);
    apply(msg);
  }
  if (client.buffer.size === 0 && client.gapOpen) {
    clock.clearTimeout(client.gapTimer);
    client.gapTimer = null;
    client.gapOpen = false;
    log("gap closed so the UI hides the syncing note");
  }
}

function startGapTimer() {
  if (client.gapOpen) return;
  client.gapOpen = true;
  log(`gap after seq ${client.lastSeq} so the UI shows a syncing note`);
  client.gapTimer = clock.setTimeout(() => {
    client.gapTimer = null;
    log(`gap still open after 2000ms so fetch messages after seq ${client.lastSeq}`);
    for (const msg of server.fetchAfter(client.lastSeq)) receive(msg, "fetch");
  }, 2000);
}

function receive(msg, via) {
  if (client.seen.has(msg.id)) {
    log(`drop ${msg.id} from ${via} because the id was seen`);
    return;
  }
  const evicted = client.seen.add(msg.id);
  if (evicted) log(`seen set is full so ${evicted} is evicted`);
  if (msg.seq <= client.lastSeq || client.buffer.has(msg.seq)) {
    log(`drop ${msg.id} from ${via} because seq ${msg.seq} is handled`);
    return;
  }
  if (msg.seq > client.lastSeq + 1) {
    client.buffer.set(msg.seq, msg);
    log(`buffer ${msg.id} from ${via} while waiting for seq ${client.lastSeq + 1}`);
    startGapTimer();
    return;
  }
  apply(msg);
  drain();
}

function receiveEntity(update) {
  const current = client.entities.get(update.key);
  if (current && update.version === current.version) {
    log(`ignore ${update.key} v${update.version} because it is already stored`);
    return;
  }
  if (current && update.version < current.version) {
    log(`reject ${update.key} v${update.version} ${update.status} because v${current.version} is stored`);
    return;
  }
  client.entities.set(update.key, update);
  log(`store ${update.key} v${update.version} ${update.status}`);
}

const arrivals = [
  [0, () => receive(serverLog[0], "socket")],
  [100, () => receive(serverLog[1], "socket")],
  [200, () => receive(serverLog[1], "replay")],
  [300, () => receive(serverLog[3], "socket")],
  [400, () => receive(serverLog[2], "refetch")],
  [500, () => receive(serverLog[2], "socket")],
  [600, () => receive(serverLog[5], "socket")],
  [700, () => receive(serverLog[6], "socket")],
  [800, () => receiveEntity({ key: "order42", version: 3, status: "packed" })],
  [900, () => receiveEntity({ key: "order42", version: 2, status: "paid" })],
  [1000, () => receiveEntity({ key: "order42", version: 3, status: "packed" })],
  [3000, () => receive(serverLog[7], "socket")],
];
for (const [at, fn] of arrivals) clock.setTimeout(fn, at);
clock.run();

console.log("");
console.log(`applied seq list: ${client.applied.join(" ")}`);
console.log(`last applied seq: ${client.lastSeq}`);
console.log(`seen ids kept: ${[...client.seen.ids.keys()].join(" ")}`);
const order = client.entities.get("order42");
console.log(`order42 shows: ${order.status} at v${order.version}`);
```

Save it as ordering.mjs and run `node ordering.mjs` to see this output.

```plaintext
    0ms  apply m1 seq 1
  100ms  apply m2 seq 2
  200ms  drop m2 from replay because the id was seen
  300ms  buffer m4 from socket while waiting for seq 3
  300ms  gap after seq 2 so the UI shows a syncing note
  400ms  apply m3 seq 3
  400ms  apply m4 seq 4
  400ms  gap closed so the UI hides the syncing note
  500ms  drop m3 from socket because the id was seen
  600ms  buffer m6 from socket while waiting for seq 5
  600ms  gap after seq 4 so the UI shows a syncing note
  700ms  seen set is full so m1 is evicted
  700ms  buffer m7 from socket while waiting for seq 5
  800ms  store order42 v3 packed
  900ms  reject order42 v2 paid because v3 is stored
 1000ms  ignore order42 v3 because it is already stored
 2600ms  gap still open after 2000ms so fetch messages after seq 4
 2600ms  seen set is full so m2 is evicted
 2600ms  apply m5 seq 5
 2600ms  apply m6 seq 6
 2600ms  apply m7 seq 7
 2600ms  gap closed so the UI hides the syncing note
 2600ms  drop m6 from fetch because the id was seen
 2600ms  drop m7 from fetch because the id was seen
 3000ms  seen set is full so m4 is evicted
 3000ms  apply m8 seq 8

applied seq list: 1 2 3 4 5 6 7 8
last applied seq: 8
seen ids kept: m3 m6 m7 m5 m8
order42 shows: packed at v3
```

The replayed m2 and the second m3 were dropped by id. Message m4 waited until m3 came and then both applied. When the gap before m5 stayed open the timer fetched missed messages and drained m6 and m7. Only five ids stayed in the seen set and the late v2 lost to v3.

---

## 9. Common Mistakes

These show up in many live apps.

- **Rendering by arrival.** Replies jump above their questions.
- **No cap on seen ids.** Memory climbs in long sessions.
- **One global seq.** A slow chat blocks every other chat.
- **Sorting by client timestamps.** Clock drift scrambles the list.
- **Waiting forever on a gap.** Add a timer and a fetch fallback.

---

## 10. Interview Questions

Expect these in any chat or live feed design.

| Question | Short Answer |
|---|---|
| Why do duplicates reach the client? | Reconnect replays and retries and refetches all resend messages. |
| Is exactly once delivery real? | On screen it is at least once delivery plus dedup by id. |
| How do you stop the seen set growing? | Cap it with an LRU limit or a time window. |
| What happens when a seq is skipped? | Buffer later messages and fetch after the last applied seq. |
| How do you stop stale record changes? | Keep a version per entity and ignore lower versions. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Copies and disorder are normal with at least once delivery.
- Drop repeats with a seen set capped by size or time.
- Order per conversation with a seq and buffer early arrivals.
- Fill gaps with a resume fetch and fall back to a full refetch.
- Compare entity versions and never trust timestamps.
- Make handlers idempotent and show a syncing note during gaps.

The next lesson is **Offline Queue for Real Time Messages**.
