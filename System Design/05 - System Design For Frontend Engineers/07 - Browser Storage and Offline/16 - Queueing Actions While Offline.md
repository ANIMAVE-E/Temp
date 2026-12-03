# Queueing Actions While Offline

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/queueing-actions-while-offline

A track inspector walks into a tunnel and logs a cracked sleeper with no signal. The save must not vanish and he must not stare at a spinner. The answer is an **outbox** on the client. Every write becomes an action record in IndexedDB first. The screen updates at once and a sender drains the queue in order when the connection returns.

![Each save goes to the outbox with a badge on screen. The sender drains when the signal returns and the badge clears](../images/queueing-actions-while-offline/overview.png)

*Save first and show at once. Send later and in order.*

This lesson covers the action record and ordering and collapsing. Then come temporary ids and sending rules and the screens and limits that matter later. A track company in Karwar and a Node demo show each rule at work.

---

## 1. Understanding the Outbox Pattern

These words carry the whole lesson.

- **Outbox:** A store on the device for writes the server has not confirmed.
- **Action record:** One saved write with everything needed to send it later.
- **Entity:** The record an action changes. Actions for one entity form a lane.
- **Sender:** The code that drains the outbox.
- **Collapsing:** Merging or removing queued actions before they are sent.
- **Temporary id:** An id the client makes until the server gives the real one.
- **Idempotency key:** A value that lets the server apply an action once however often it arrives.

> 💡 **Think of It Like This**
> 
> Think about a salesman for a soap distributor who visits village shops with no phone signal. He writes each order on a numbered slip in a carbon copy book and the shopkeeper keeps the copy.
> 
> In the evening he hands the slips to the depot in the order he wrote them. Two changes of mind become one fresh slip and an order cancelled on the spot never reaches the depot. A new shop is New 1 in pencil until the depot gives it a code and he corrects every later slip for it. A slip with a wrong rate comes back for fixing while other shops' slips go through. Its number stops the depot from booking one order twice.
> 
> **The carbon book is the outbox and the shopkeeper's copy is the instant screen. Fresh slips are collapsing and pencil marks are temporary ids. A returned slip is a 422 and the slip number is the idempotency key.**

---

## 2. The Action Record

Each tap that changes data becomes one record. It must carry everything the sender needs hours later.

| Field | Example | Why It Exists |
|---|---|---|
| id | `a1` | Names the action on the outbox screen |
| type | `defect.create` | Picks the request to build |
| entity | `tmp_1` | Picks the lane |
| payload | km 562.4 and cracked sleeper | What the user typed. Never dropped without asking |
| idempotency key | A UUID made at the tap | Lets the server apply it once |
| created time | 06:10 | Keeps order and allows an age cap |
| attempts | 0 | Drives backoff and shows if it ever left |
| status | pending or sending or failed or login | Sets the badge and what the sender does |
| depends on | `a4` | An action that must succeed first |
| user id | `u_17` | Keeps it away from another login |

One stored record looks like this and section 9 explains its `version` field.

```json
{
  "id": "a1",
  "type": "defect.create",
  "entity": "tmp_1",
  "payload": { "km": 562.4, "kind": "cracked sleeper", "severity": "high" },
  "key": "7f3c9a52-61d8-4b0e-9f1a-2c5e8d4b7a10",
  "createdAt": 1762568400000,
  "attempts": 0,
  "status": "pending",
  "dependsOn": null,
  "userId": "u_17",
  "version": 2
}
```

---

## 3. Save First and Show at Once

The order of work on a tap decides whether input can be lost. Write first and paint second and send last.

```js
export async function recordAction(type, entity, payload, applyLocal) {
  const action = {
    id: crypto.randomUUID(),
    type,
    entity,
    payload,
    key: crypto.randomUUID(),
    createdAt: Date.now(),
    attempts: 0,
    status: "pending",
    dependsOn: null,
    userId: session.userId,
    version: 2,
  };
  const tx = db.transaction(["defects", "outbox"], "readwrite");
  applyLocal(tx.objectStore("defects"));
  await queueInto(tx.objectStore("outbox"), action);
  await done(tx);
  store.refresh(entity);
  wakeSender();
}
```

One transaction writes the local defect and the action together so the screen never shows a change with no action behind it. **IndexedDB Design and Transactions** covered why. The row then reads from the local store and shows a small Pending badge. It is an optimistic update that survives a reload.

> **Golden Rule**
> 
> Write the action to IndexedDB before the screen changes. Anything held only in memory dies with the tab.

---

## 4. Keeping Actions in Order

Send an edit before its create and the server answers 404. Send a delete before a create and the record comes back to life. Order matters within one entity and rarely across entities.

- **One Global Queue**: Simple to build. One stuck action stops every record behind it.
- **One Lane per Entity**: Each record keeps its own order. A stuck lane waits while the rest move on.

Lanes are the usual choice. One IndexedDB store with an index on `entity` is enough. The sender reads the head of every lane and skips a lane whose head failed or is waiting.

![Three lanes. Defect 480 and defect tmp_1 drain. The create for tmp_3 got a 422 so its photo waits](../images/queueing-actions-while-offline/lanes.png)

*A failure holds its own lane and no other.*

Later actions for a failed entity wait because they were built on top of it. Use `dependsOn` when one record needs another to exist first such as a repair order for a new defect.

---

## 5. Making the Queue Smaller and Safer

An inspector who fixes a typo three times does not need three requests.

![Two edits become one and a create with its delete sends nothing. An edit folds into an unsent create and a delete drops queued edits. An edit after the create went out stays separate](../images/queueing-actions-while-offline/collapse.png)

*Merge what never left. Keep what might have arrived.*

Every rule shares one condition. No merged action may have been sent. Once a create has gone out the server may already hold it. Folding a later edit into it would lose the edit because the server answers the resend from its saved copy.

```js
const neverSent = (a) => a.attempts === 0 && a.status === "pending";

export function plan(lane, next) {
  const head = lane[0];
  const tail = lane.at(-1);
  if (next.type.endsWith(".delete") && head?.type.endsWith(".create") && lane.every(neverSent)) {
    return { drop: lane.map((a) => a.id) };
  }
  if (next.type.endsWith(".update") && tail && neverSent(tail) && /\.(create|update)$/.test(tail.type)) {
    return { merge: tail.id, payload: { ...tail.payload, ...next.payload } };
  }
  const dependsOn = head?.type.endsWith(".create") ? head.id : null;
  if (next.type.endsWith(".delete")) {
    const stale = lane.filter((a) => neverSent(a) && a.type.endsWith(".update"));
    return { drop: stale.map((a) => a.id), add: { ...next, dependsOn } };
  }
  return { add: { ...next, dependsOn } };
}
```

`plan` is a pure function so it is easy to test. `queueInto` applies its answer inside the transaction from section 3.

> **Golden Rule**
> 
> Collapse only actions that no request has carried yet. After the first send an action stays as it is.

---

## 6. Temporary Ids and Server Ids

A defect created offline needs an id at once so later actions can point at it.

Use `tmp_` plus a UUID so it is easy to spot and never clashes with a real id. The create reply carries the real id and the sender swaps it in one transaction.

![The server answers the create for tmp_1 with 501. One transaction rewrites the row and the queued actions and the screen](../images/queueing-actions-while-offline/swap.png)

*One reply and three places to rewrite.*

```js
async function swapId(tempId, serverId) {
  const tx = db.transaction(["defects", "outbox"], "readwrite");
  const defects = tx.objectStore("defects");
  const row = await read(defects.get(tempId));
  defects.delete(tempId);
  defects.put({ ...row, id: serverId });

  const outbox = tx.objectStore("outbox");
  for (const action of await read(outbox.getAll())) {
    const entity = action.entity === tempId ? serverId : action.entity;
    const defectId = action.payload.defectId === tempId ? serverId : action.payload.defectId;
    outbox.put({ ...action, entity, payload: { ...action.payload, defectId } });
  }
  await done(tx);

  store.renameEntity(tempId, serverId);
  if (location.pathname.includes(tempId)) {
    history.replaceState(null, "", location.pathname.replace(tempId, serverId));
  }
}
```

Rewrite the lane key and any payload field that points at the temporary id such as `defectId` on a repair order. If the API accepts ids made by the client then a UUID from the tap can be the final id and nothing needs swapping.

---

## 7. Sending the Queue

Each round sends lane heads and the reply picks the next step.

- **Small batches.** Up to three lane heads per round. A batch endpoint works too if it answers per action.
- **Same key every time.** The key comes from the tap and never from the send. **Request Deduplication, Cancellation and Retry** covered why.
- **Mark before sending.** Save the sending status and attempt count first so a crash shows the action may have arrived.

![Network errors and 5xx retry later. Success removes the action and 400 or 422 holds the lane. 401 pauses everything and 409 goes to conflict handling](../images/queueing-actions-while-offline/replies.png)

*Retry what can pass. Stop for what needs a person.*

Rate limits with 429 back off too and obey Retry-After. Treat 403 and 404 like 422 because no retry can help. Network errors stop the whole drain since every lane shares one connection. Expired logins stop everything and the queue waits behind a Sign in to send banner. Conflicts with 409 are handed to the next lesson.

```js
export async function drain() {
  if (paused) return;
  for (let batch = await readHeads(3); batch.length; batch = await readHeads(3)) {
    for (const action of batch) {
      await patch(action.id, { status: "sending", attempts: action.attempts + 1 });
      let res;
      try {
        res = await fetch(requestFor(action), { signal: AbortSignal.timeout(15000) });
      } catch {
        return backoff(action);
      }
      if (res.ok) await finish(action, await res.json());
      else if (res.status === 401) return pauseForLogin();
      else if (res.status === 409) await handOver(action, res);
      else if (res.status >= 500 || res.status === 429) return backoff(action, res);
      else await fail(action, await res.json());
    }
  }
}
```

The page wakes the sender on app start and on the `online` event and on tab focus. **Detecting Online and Offline State** showed how far to trust those signals. Where supported a sync tag lets the worker finish after the tab closes as **Background Sync** showed.

---

## 8. What the User Sees

A queue the user cannot see feels like lost work.

- **Pending badge.** A small clock beside each queued row that clears on confirm.
- **Outbox screen.** Plain lines such as Edit severity on defect 480 behind a count in the header.
- **Retry and Discard.** Show the server's message. Retry opens the form filled with the user's input. Discard asks first and removes dependent actions too.
- **Never lose input.** A failed action keeps its payload until the user decides.
- **Honest logout.** Say how many actions are waiting before signing out.

```js
async function logout() {
  const waiting = await outbox.countFor(session.userId);
  if (waiting > 0) {
    const choice = await confirmDialog({
      title: `${waiting} changes have not reached the server`,
      actions: ["Stay and send", "Keep them for my next login", "Discard them"],
    });
    if (choice === "Stay and send") return drain();
    if (choice === "Discard them") await outbox.clearFor(session.userId);
  }
  await signOut();
}
```

Keeping actions for the next login works because each record carries `userId`. The sender skips actions from another user so a shared tablet never sends one inspector's work under another's name.

---

## 9. Limits That Bite Later

An outbox that works for a day can still fail after a month.

| Limit | What Goes Wrong | What to Do |
|---|---|---|
| Size | A week offline means thousands of actions | Cap the count and warn early |
| Age | Last month's action may no longer make sense | Move old actions to Needs review |
| Quota | Queued photos fill the origin's disk share | Check space before saving. **Storage Quotas and Eviction** covered `estimate()` |
| Tabs | Two tabs send every action twice | Only the Web Lock holder sends |
| Updates | New code meets actions saved by old code | Store a version and upgrade before sending |

The tab problem hides well because the key stops double writes. Every action still goes out twice so a Web Lock makes one tab the only sender.

```js
export function wakeSender() {
  return navigator.locks.request("outbox-sender", { ifAvailable: true }, async (lock) => {
    if (!lock) return;
    await drain();
  });
}
```

With `ifAvailable` a second tab gets `null` and returns at once. The service worker can ask for the same lock too. **Cross Tab State Sync** used this API to pick a leader tab.

```js
const UPGRADES = {
  1: (a) => ({ ...a, payload: { ...a.payload, severity: a.payload.priority ?? "medium" }, version: 2 }),
};

export const upgrade = (action) => {
  let current = action;
  while (UPGRADES[current.version]) current = UPGRADES[current.version](current);
  return current;
};
```

Upgrade every stored action before sending and keep each step until no device holds that version. Anything the new code cannot read goes to Needs review.

---

## 10. A Real Story: The Defects That Came Back Twice

Karwar sits on the coast of Uttara Kannada in Karnataka where the railway line runs through hills and long tunnels. A company there maintains a stretch of that track. Its inspectors walk the line at dawn and log defects on Android tablets such as a cracked sleeper or a loose fish plate.

Inside the tunnels there is no signal for up to an hour. Operations head Shilpa Gaonkar asked frontend developer Tejas Shetye for an app that works there. His first version kept unsent defects in page memory and retried each one in a loop.

Android killed the tab in tunnels and about 1 defect in 25 never arrived. Back in signal every request went out at once and edits that beat their creates got a 404. Lost replies made the retry create a second defect so two gangs went to one crack. A defect typed at km 652 instead of 562 got a 422 and stopped the loop for everything. Expired logins were retried until the battery died and a logout at shift change wiped a morning of work.

> 💡 **Step by Step**
> 
> - Every tap wrote the defect and an action to IndexedDB in one transaction first.
> - Lanes per defect kept each create ahead of its edits and photos.
> - Unsent edits were merged and a defect created and deleted in a tunnel never left the tablet.
> - New defects got `tmp_` ids that the sender swapped for server ids.
> - Keys made at the tap made every resend safe.
> - A 422 marked one defect with Fix and Discard while other lanes kept going and a 401 paused the queue.
> - Logout showed the unsent count first and a Web Lock let one tab send when the app was open in two.

![Six measures before and after. Lost work and duplicates fell to none and requests per shift fell from about 300 to 180](../images/queueing-actions-while-offline/story.png)

*Same tunnels and same tablets with no lost work.*

Inspector Mahadev Harikantra liked the outbox screen most because it showed what was waiting before each tunnel.

---

## 11. Replay a Shift in JavaScript

This demo models the outbox with an in memory store and a fake clock and a server that drops out and returns. It needs Node.js 18 or newer.

```js
const BATCH = 3;
const SECTION = [540, 600];

const clock = { now: 0 };
const setTime = (h, m, s = 0) => {
  clock.now = h * 3600 + m * 60 + s;
};
const stamp = () =>
  [Math.floor(clock.now / 3600), Math.floor(clock.now / 60) % 60, clock.now % 60]
    .map((n) => String(n).padStart(2, "0"))
    .join(":");
const log = (text) => console.log(`${stamp()}  ${text}`);
const part = (title) => console.log(`\n${title}`);

const server = {
  up: false,
  loseNextReply: false,
  nextId: 501,
  defects: new Map([[480, { km: 571.2, kind: "loose fish plate", severity: "low" }]]),
  replies: new Map(),
  requests: 0,
  applied: 0,
  replayed: 0,
};

const apply = ({ type, entity, payload }) => {
  if (type === "defect.create") {
    if (payload.km < SECTION[0] || payload.km > SECTION[1]) {
      return { status: 422, error: `km ${payload.km} is outside section ${SECTION[0]} to ${SECTION[1]}` };
    }
    const id = server.nextId++;
    server.defects.set(id, { ...payload, photos: 0 });
    return { status: 201, id };
  }
  const defect = server.defects.get(entity);
  if (!defect) return { status: 404, error: `no defect ${entity}` };
  if (type === "defect.update") Object.assign(defect, payload);
  if (type === "photo.add") defect.photos += 1;
  return { status: 200 };
};

const receive = (request) => {
  server.requests++;
  if (!server.up) throw new Error("no signal");
  if (server.replies.has(request.key)) {
    server.replayed++;
    return { ...server.replies.get(request.key), replayed: true };
  }
  const reply = apply(request);
  if (reply.status < 300) {
    server.applied++;
    server.replies.set(request.key, reply);
  }
  if (server.loseNextReply) {
    server.loseNextReply = false;
    throw new Error("reply lost on the way back");
  }
  return reply;
};

const db = {
  defects: new Map([[480, { km: 571.2, kind: "loose fish plate", severity: "low" }]]),
  outbox: [],
};
const seq = { action: 0, key: 0, temp: 0 };
const newKey = () => `k${++seq.key}`;
const neverSent = (a) => a && a.attempts === 0 && a.status === "pending";

const enqueue = (type, entity, payload = {}) => {
  const queue = db.outbox.filter((a) => a.entity === entity);
  const tail = queue.at(-1);
  if (type === "defect.delete" && queue[0]?.type === "defect.create" && queue.every(neverSent)) {
    db.outbox = db.outbox.filter((a) => a.entity !== entity);
    return `create and delete cancel out, ${queue.length} action removed`;
  }
  if (type === "defect.update" && neverSent(tail) && tail.type !== "photo.add") {
    Object.assign(tail.payload, payload);
    return `merged into ${tail.id} ${tail.type}`;
  }
  const action = {
    id: `a${++seq.action}`,
    type,
    entity,
    payload: { ...payload },
    key: newKey(),
    createdAt: stamp(),
    attempts: 0,
    status: "pending",
    dependsOn: queue.find((a) => a.type === "defect.create")?.id ?? null,
    userId: "u_17",
    nextTryAt: 0,
  };
  db.outbox.push(action);
  const left = tail && !neverSent(tail) ? ` since ${tail.id} already left the tablet` : "";
  const note = action.dependsOn ? ` after ${action.dependsOn}${left}` : "";
  return `queued ${action.id} key ${action.key}${note}`;
};

const tap = {
  create(fields) {
    const id = `tmp_${++seq.temp}`;
    db.defects.set(id, { ...fields });
    log(`create ${id} km ${fields.km} ${fields.kind}: ${enqueue("defect.create", id, fields)}`);
    return id;
  },
  edit(id, fields) {
    Object.assign(db.defects.get(id), fields);
    log(`edit ${id} severity ${fields.severity}: ${enqueue("defect.update", id, fields)}`);
  },
  remove(id) {
    db.defects.delete(id);
    log(`delete ${id}: ${enqueue("defect.delete", id)}`);
  },
  photo(id) {
    log(`photo for ${id}: ${enqueue("photo.add", id, { file: "rail.jpg" })}`);
  },
  fix(actionId, fields) {
    const action = db.outbox.find((a) => a.id === actionId);
    Object.assign(action.payload, fields);
    Object.assign(db.defects.get(action.entity), fields);
    Object.assign(action, { key: newKey(), status: "pending", error: null, attempts: 0 });
    log(`fix ${actionId} km ${fields.km}: new key ${action.key} and back to pending`);
  },
};

const badge = (id) => {
  const queued = db.outbox.filter((a) => a.entity === id);
  if (queued.some((a) => a.status === "failed")) return "[failed, tap to fix]";
  return queued.length ? "[pending]" : "[saved]";
};
const screen = () => {
  console.log("          screen:");
  for (const [id, d] of db.defects) {
    console.log(`            ${String(id).padEnd(6)} km ${String(d.km).padEnd(5)} ${d.kind.padEnd(16)} ${d.severity.padEnd(8)} ${badge(id)}`);
  }
};
const outboxScreen = () => {
  console.log(`          outbox: ${db.outbox.length} waiting`);
  for (const a of db.outbox) {
    const after = a.dependsOn ? ` after ${a.dependsOn}` : "";
    const why = a.error ? ` (${a.error})` : "";
    console.log(`            ${a.id} ${a.type.padEnd(13)} ${String(a.entity).padEnd(6)} ${a.status}${after}${why}`);
  }
};

const readReady = () => {
  const seen = new Set();
  const ready = [];
  for (const a of db.outbox) {
    if (seen.has(a.entity)) continue;
    seen.add(a.entity);
    const waiting = a.dependsOn && db.outbox.some((b) => b.id === a.dependsOn);
    if (a.status === "pending" && a.nextTryAt <= clock.now && !waiting) ready.push(a);
  }
  return ready.slice(0, BATCH).map((a) => structuredClone(a));
};

const swapId = (tempId, serverId) => {
  db.defects = new Map([...db.defects].map(([id, row]) => [id === tempId ? serverId : id, row]));
  const moved = db.outbox.filter((a) => a.entity === tempId);
  for (const a of moved) a.entity = serverId;
  return moved.length;
};

const send = (tab, batch) => {
  for (const copy of batch) {
    const label = `${tab} sends ${copy.id} ${copy.type} ${copy.entity} key ${copy.key}`;
    const record = db.outbox.find((a) => a.id === copy.id);
    let reply;
    try {
      reply = receive(copy);
    } catch (error) {
      record.attempts++;
      const wait = 2 ** record.attempts;
      record.nextTryAt = clock.now + wait;
      log(`${label}: ${error.message}, retry in ${wait} s`);
      return false;
    }
    if (reply.status >= 400) {
      Object.assign(record, { status: "failed", error: reply.error, attempts: record.attempts + 1 });
      log(`${label}: ${reply.status} ${reply.error}`);
      continue;
    }
    const replay = reply.replayed ? ` replayed from key ${copy.key}, no second copy` : "";
    log(`${label}: ${reply.status}${reply.id ? ` id ${reply.id}` : ""}${replay}`);
    if (!record) {
      log(`${tab} finds ${copy.id} already gone from the outbox`);
      continue;
    }
    db.outbox = db.outbox.filter((a) => a.id !== copy.id);
    if (copy.type === "defect.create" && db.defects.has(copy.entity)) {
      const moved = swapId(copy.entity, reply.id);
      log(`${copy.entity} is now ${reply.id} on screen and in ${moved} queued action`);
    }
  }
  return true;
};

const drain = (tab) => {
  for (let batch = readReady(); batch.length; batch = readReady()) {
    if (!send(tab, batch)) return;
  }
};

const locks = { holder: null };
const tryLock = (tab) => {
  if (locks.holder) return false;
  locks.holder = tab;
  return true;
};
const unlock = () => {
  locks.holder = null;
};

part("Part 1: Seven taps inside the tunnel with no signal");
setTime(6, 10);
const crack = tap.create({ km: 562.4, kind: "cracked sleeper", severity: "high" });
setTime(6, 14);
tap.edit(480, { severity: "medium" });
setTime(6, 15);
tap.edit(480, { severity: "high" });
setTime(6, 20);
const ballast = tap.create({ km: 575.0, kind: "missing ballast", severity: "low" });
setTime(6, 21);
tap.remove(ballast);
setTime(6, 30);
const worn = tap.create({ km: 652.0, kind: "worn rail", severity: "medium" });
setTime(6, 31);
tap.photo(worn);
screen();
outboxScreen();
log(`server requests so far: ${server.requests}`);

part("Part 2: Signal returns at the station and one reply is lost");
setTime(8, 5);
server.up = true;
server.loseNextReply = true;
log("online event wakes the sender");
drain("tab A");
setTime(8, 5, 1);
tap.edit(crack, { severity: "critical" });
setTime(8, 5, 2);
log("the 2 s wait is over and the sender runs again");
drain("tab A");
screen();
outboxScreen();
log(`server holds ${server.defects.size} defects after ${server.requests} requests and defect 501 is ${server.defects.get(501).severity}`);

part("Part 3: The inspector fixes the failed defect");
setTime(8, 20);
tap.fix("a4", { km: 562.0 });
drain("tab A");
outboxScreen();
log(`server holds ${server.defects.size} defects and defect 502 has ${server.defects.get(502).photos} photo`);

part("Part 4: Two tabs wake on the same online event with no lock");
server.up = false;
setTime(17, 0);
tap.edit(480, { severity: "low" });
tap.edit(501, { severity: "high" });
tap.edit(502, { severity: "low" });
setTime(17, 30);
server.up = true;
const before = { requests: server.requests, applied: server.applied, replayed: server.replayed };
const batchA = readReady();
const batchB = readReady();
log(`tab A reads ${batchA.length} actions and tab B reads ${batchB.length} before any reply lands`);
send("tab A", batchA);
send("tab B", batchB);
log(`requests ${server.requests - before.requests}, applied ${server.applied - before.applied}, replayed ${server.replayed - before.replayed}`);

part("Part 5: The same two tabs with a Web Lock");
server.up = false;
setTime(18, 0);
tap.edit(480, { severity: "medium" });
tap.edit(501, { severity: "medium" });
tap.edit(502, { severity: "medium" });
setTime(18, 30);
server.up = true;
const start = server.requests;
for (const tab of ["tab A", "tab B"]) {
  if (!tryLock(tab)) {
    log(`${tab} finds the outbox lock held by ${locks.holder} and stays quiet`);
    continue;
  }
  log(`${tab} takes the outbox lock`);
}
drain(locks.holder);
unlock();
log(`requests ${server.requests - start} and outbox ${db.outbox.length}`);
```

Save it as outbox_model.mjs and run `node outbox_model.mjs` in a terminal.

```plaintext

Part 1: Seven taps inside the tunnel with no signal
06:10:00  create tmp_1 km 562.4 cracked sleeper: queued a1 key k1
06:14:00  edit 480 severity medium: queued a2 key k2
06:15:00  edit 480 severity high: merged into a2 defect.update
06:20:00  create tmp_2 km 575 missing ballast: queued a3 key k3
06:21:00  delete tmp_2: create and delete cancel out, 1 action removed
06:30:00  create tmp_3 km 652 worn rail: queued a4 key k4
06:31:00  photo for tmp_3: queued a5 key k5 after a4
          screen:
            480    km 571.2 loose fish plate high     [pending]
            tmp_1  km 562.4 cracked sleeper  high     [pending]
            tmp_3  km 652   worn rail        medium   [pending]
          outbox: 4 waiting
            a1 defect.create tmp_1  pending
            a2 defect.update 480    pending
            a4 defect.create tmp_3  pending
            a5 photo.add     tmp_3  pending after a4
06:31:00  server requests so far: 0

Part 2: Signal returns at the station and one reply is lost
08:05:00  online event wakes the sender
08:05:00  tab A sends a1 defect.create tmp_1 key k1: reply lost on the way back, retry in 2 s
08:05:01  edit tmp_1 severity critical: queued a6 key k6 after a1 since a1 already left the tablet
08:05:02  the 2 s wait is over and the sender runs again
08:05:02  tab A sends a1 defect.create tmp_1 key k1: 201 id 501 replayed from key k1, no second copy
08:05:02  tmp_1 is now 501 on screen and in 1 queued action
08:05:02  tab A sends a2 defect.update 480 key k2: 200
08:05:02  tab A sends a4 defect.create tmp_3 key k4: 422 km 652 is outside section 540 to 600
08:05:02  tab A sends a6 defect.update 501 key k6: 200
          screen:
            480    km 571.2 loose fish plate high     [saved]
            501    km 562.4 cracked sleeper  critical [saved]
            tmp_3  km 652   worn rail        medium   [failed, tap to fix]
          outbox: 2 waiting
            a4 defect.create tmp_3  failed (km 652 is outside section 540 to 600)
            a5 photo.add     tmp_3  pending after a4
08:05:02  server holds 2 defects after 5 requests and defect 501 is critical

Part 3: The inspector fixes the failed defect
08:20:00  fix a4 km 562: new key k7 and back to pending
08:20:00  tab A sends a4 defect.create tmp_3 key k7: 201 id 502
08:20:00  tmp_3 is now 502 on screen and in 1 queued action
08:20:00  tab A sends a5 photo.add 502 key k5: 200
          outbox: 0 waiting
08:20:00  server holds 3 defects and defect 502 has 1 photo

Part 4: Two tabs wake on the same online event with no lock
17:00:00  edit 480 severity low: queued a7 key k8
17:00:00  edit 501 severity high: queued a8 key k9
17:00:00  edit 502 severity low: queued a9 key k10
17:30:00  tab A reads 3 actions and tab B reads 3 before any reply lands
17:30:00  tab A sends a7 defect.update 480 key k8: 200
17:30:00  tab A sends a8 defect.update 501 key k9: 200
17:30:00  tab A sends a9 defect.update 502 key k10: 200
17:30:00  tab B sends a7 defect.update 480 key k8: 200 replayed from key k8, no second copy
17:30:00  tab B finds a7 already gone from the outbox
17:30:00  tab B sends a8 defect.update 501 key k9: 200 replayed from key k9, no second copy
17:30:00  tab B finds a8 already gone from the outbox
17:30:00  tab B sends a9 defect.update 502 key k10: 200 replayed from key k10, no second copy
17:30:00  tab B finds a9 already gone from the outbox
17:30:00  requests 6, applied 3, replayed 3

Part 5: The same two tabs with a Web Lock
18:00:00  edit 480 severity medium: queued a10 key k11
18:00:00  edit 501 severity medium: queued a11 key k12
18:00:00  edit 502 severity medium: queued a12 key k13
18:30:00  tab A takes the outbox lock
18:30:00  tab B finds the outbox lock held by tab A and stays quiet
18:30:00  tab A sends a10 defect.update 480 key k11: 200
18:30:00  tab A sends a11 defect.update 501 key k12: 200
18:30:00  tab A sends a12 defect.update 502 key k13: 200
18:30:00  requests 3 and outbox 0
```

Here is what each part does.

1. **receive and apply.** The fake server that remembers each success by key.
2. **enqueue.** Saves an action and runs the collapse rules.
3. **readReady.** Copies the ready head of each lane.
4. **send and swapId.** Handle replies and rewrite temporary ids.
5. **tryLock.** A tiny stand in for Web Locks.

Part 1 turns seven taps into four actions. In Part 2 the server replays key k1 so one crack exists. The edit made during the wait could not merge into a create that had left so it queued alone and moved from `tmp_1` to 501. The 422 holds the photo while 501 keeps going. Part 3 gives the fixed defect a fresh key because its payload changed. Part 4 sends six requests for three edits and Part 5 sends three.

Try these changes yourself.

1. Replace `neverSent(tail)` in the merge rule with `tail` and watch the server keep defect 501 at high.
2. Remove the key check in `receive` and count the defects after Part 2.

---

## 12. Common Mistakes

Each of these passes a demo on office WiFi.

- Updating the screen before the action is saved.
- Keeping the queue in memory or localStorage.
- Sending everything in parallel when the signal returns.
- Merging into an action that was already sent.
- Making the key at send time instead of at the tap.
- Forgetting to rewrite queued actions after an id swap.
- Retrying a 422 or a 401 on a timer.
- Letting every open tab drain the outbox.

---

## 13. Interview Questions

These check that you can defend the design.

| Question | Short Answer |
|---|---|
| What is a client outbox? | Every write is saved as an action in IndexedDB first and sent later in order. |
| Why lanes per entity? | Order matters within one record. One stuck record should not block the rest. |
| When can two actions merge? | Only when neither has been sent. |
| How do offline records get ids? | A temporary id that is swapped everywhere once the create succeeds. |
| A reply is lost after the server saved. What stops a duplicate? | The idempotency key from the tap sent again with the resend. |
| What do a 422 and a 401 do? | 422 holds one lane. 401 pauses the whole queue until sign in. |
| Two tabs are open. Who sends? | Only the Web Lock holder. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Save the action and the local change in one transaction before the screen changes.
- Keep order per entity so a failure holds only that lane.
- Collapse only what was never sent.
- Swap temporary ids in the store and the queue and the screen.
- Back off on network errors and 5xx. Mark 4xx for the user and pause on 401.
- Show badges and an outbox screen and never drop input.
- Cap size and age and let one tab send.

The next lesson **Offline First and Sync Conflicts** shows what to do when the server data changed while the user was offline.
