# Syncing Real Time Data with the Client Store

*System Design For Frontend Engineers › Real Time UI*

Source: https://algorithmxlr8.io/frontend-system-design/syncing-real-time-data-with-the-client-store

Your orders page loads a list over REST and then the socket pushes changes. Now there are two sources of truth. The query cache says order 42 is paid while the socket says packing.

![A REST snapshot and live socket events both pass a version check per entity id before landing in one normalised cache that every view reads](../images/syncing-real-time-data-with-the-client-store/overview.png)

*Both sources write into one cache through a version check.*

This lesson covers patching versus refetching and normalised entities. It also covers early events and list changes and refetch storms. A Node script runs the whole flow.

---

## 1. Understanding the Terms

Learn these words first.

- **Server state cache:** Data the client fetched with REST or GraphQL and keeps by query key.
- **Full event:** A socket message carrying the whole new entity or an exact patch.
- **Hint event:** A message that only says something changed such as order 42 changed.
- **Invalidation:** Marking a query stale so the client fetches it again.
- **Snapshot seq:** The event number the server had reached when it built a response.
- **Refetch storm:** Many refetches fired by a burst of events in a short time.

> 💡 **Think of It Like This**
> 
> Picture a school principal who gets a printed attendance register every morning. During the day class monitors bring notes.
> 
> Some notes are complete. Riya from 7B left at period three. The principal corrects the register at once. Other notes are vague. Something changed in 7B. For those a peon fetches a fresh list from the class teacher.
> 
> A note about period two is ignored if the register already shows period four. Notes that come before the register is printed wait in a tray.
> 
> **The register is the cache and complete notes are full events. Vague notes are hints and the tray is the event buffer.**

---

## 2. Patch or Refetch

The shape of the event decides what the client does.

![Two columns compare patching the cache from a full event with invalidating and refetching on a hint event](../images/syncing-real-time-data-with-the-client-store/strategies.png)

*Full events patch and hints refetch.*

When the event carries the full entity write it straight into the cache. In TanStack Query that is `setQueryData` on the matching key. In Redux or Zustand a reducer replaces the entity. When the event is only a hint mark the affected queries stale with `invalidateQueries` and let the server answer.

Most apps use a hybrid. Small field changes come as full patches. Big changes such as a recalculated total come as hints because the server owns that logic. The keys from **Query Keys and Cache Invalidation** tell you exactly which queries a hint should touch. Local guesses that the server may reject belong to **Optimistic UI with Conflicts** later in the course.

```js
socket.on("order", (event) => {
  if (event.entity) {
    queryClient.setQueryData(["order", event.id], (old) =>
      !old || event.entity.version > old.version ? event.entity : old
    );
    return;
  }
  pendingKeys.add(JSON.stringify(["orders", "open"]));
  scheduleFlush();
});

function flushInvalidations() {
  for (const key of pendingKeys) {
    queryClient.invalidateQueries({ queryKey: JSON.parse(key) });
  }
  pendingKeys.clear();
}
```

---

## 3. One Entity in Every View

A patch is only useful if every screen sees it.

![An event for order 42 at version 2 lands in the entity map and both the open orders list and the detail page read id 42 from it](../images/syncing-real-time-data-with-the-client-store/normalised.png)

*Lists hold ids and the entity lives in one place.*

If the list query and the detail query each keep a copy of order 42 then one patch fixes only one. **Normalized Client Store** already solved that. Entities live in a map keyed by id and lists store only ids. Redux Toolkit does this with entity adapters as shown in **Redux Store Design**. With TanStack Query patch each key that holds the entity.

Every write goes through the version rule from **Message Ordering and Deduplication on the Client**. Apply an event only if its version is higher than the cached one. A late event with an older version is dropped so the screen never moves backwards.

> **Golden Rule**
> 
> Golden Rule: The cache has one copy of each entity and one gate in front of it. Fetches and socket events both pass the same version check.

---

## 4. Events That Beat the First Fetch

The socket often delivers news before the REST response lands.

![Three columns show buffering events until the fetch lands and fetching with a snapshot seq and subscribing first with a since token](../images/syncing-real-time-data-with-the-client-store/startup.png)

*Three safe ways to start without losing events.*

Dropping events while the fetch is open loses changes. Applying them to an empty cache lets the fetch overwrite them with older data. Pick one of three safe orders above. In all three the version check settles any overlap.

---

## 5. Lists, Bursts and Reconnects

Field changes are the easy part.

| Situation | What the client does |
|---|---|
| New item matches a filter | Refetch that list or insert the id if the client knows the sort. |
| Item moves between lists | Remove the id from one list and refetch the other. |
| Burst of hint events | Collect stale keys and invalidate once per frame or tick. |
| Socket reconnects | Refetch every active query once. |
| Event for an unseen entity | Drop it because no view needs it. |

Membership is hard because the client may not know every filter and sort rule. When in doubt refetch the list. For bursts flush a set of stale keys once so fifty hints cost one request. After a reconnect refetch active queries once since the client cannot know what it missed. Events about entities nobody is viewing should not fill memory.

---

## 6. A Real Story: The Mandi Board That Disagreed With Itself

A farm produce cooperative in Rayagada in Odisha runs a live board where traders watch millet lots sell.

Frontend lead Bijayalaxmi Panigrahi owned the board. Satyajit Hota wrote the socket layer and operations head Rashmita Padhan handled trader calls.

> 💡 **Step by Step**
> 
> - Traders told Rashmita a lot showed packing in the list but dispatched in its detail page.
> - Satyajit found each query kept its own copy and an event patched only one.
> - Bijayalaxmi moved lots into an entity map keyed by id with a version check on every write.
> - Lots went missing after the app reopened because early events were dropped.
> - A buffer fixed that and batching hints into one flush calmed the API during the morning rush.

![Three bugs on the Rayagada mandi board with the root cause and the fix for each](../images/syncing-real-time-data-with-the-client-store/story.png)

*One store and one gate fixed all three bugs.*

---

## 7. Simulating the Client Store in Node

This Node.js 18 script uses no packages and a fake fetch.

```js
const server = new Map([
  [41, { id: 41, status: "packing", version: 1 }],
  [42, { id: 42, status: "paid", version: 1 }],
  [43, { id: 43, status: "packing", version: 2 }],
  [44, { id: 44, status: "paid", version: 2 }],
]);

const entities = new Map();
const queries = new Map();
const loading = new Map();
const buffer = [];
const pendingInvalidations = new Set();
let refetches = 0;

function fakeFetch(key) {
  if (key === "list:open") {
    return [...server.values()].filter((o) => o.status !== "delivered").map((o) => ({ ...o }));
  }
  const id = Number(key.split(":")[1]);
  return [{ ...server.get(id) }];
}

function writeEntity(entity) {
  const cached = entities.get(entity.id);
  if (cached && cached.version >= entity.version) return false;
  entities.set(entity.id, entity);
  return true;
}

function beginLoad(key) {
  loading.set(key, fakeFetch(key));
}

function finishLoad(key) {
  const rows = loading.get(key);
  rows.forEach(writeEntity);
  queries.set(key, { ids: rows.map((r) => r.id), stale: false });
  loading.delete(key);
  while (buffer.length) applyEvent(buffer.shift(), true);
}

function load(key) {
  beginLoad(key);
  finishLoad(key);
}

function affectedQueries(event) {
  if (event.query) return queries.has(event.query) ? [event.query] : [];
  return [...queries.entries()].filter(([, q]) => q.ids.includes(event.id)).map(([k]) => k);
}

function applyEvent(event, fromBuffer = false) {
  if (loading.size > 0 && !fromBuffer) {
    buffer.push(event);
    return `buffered ${event.type} for ${event.id} while fetch is open`;
  }
  if (event.type === "full") {
    return writeEntity(event.entity) ? `patched ${event.id} to v${event.entity.version}` : `ignored stale v${event.entity.version} for ${event.id}`;
  }
  const keys = affectedQueries(event);
  keys.forEach((k) => {
    queries.get(k).stale = true;
    pendingInvalidations.add(k);
  });
  return `hint for ${event.id ?? event.query} marked ${keys.join(" ")} stale`;
}

function flushInvalidations() {
  const keys = [...pendingInvalidations];
  pendingInvalidations.clear();
  keys.forEach((k) => {
    refetches += 1;
    load(k);
  });
}

function show(title, notes = []) {
  console.log(`== ${title}`);
  notes.forEach((n) => console.log(`  ${n}`));
  for (const [key, q] of queries) {
    const rows = q.ids.map((id) => {
      const e = entities.get(id);
      return `${id}:${e.status}@v${e.version}`;
    });
    console.log(`  ${key.padEnd(9)} ${rows.join(" ")}${q.stale ? " (stale)" : ""}`);
  }
  console.log(`  refetches=${refetches}`);
}

load("list:open");
load("detail:42");
show("1 initial load");

server.set(42, { id: 42, status: "packing", version: 2 });
const n2 = applyEvent({ type: "full", id: 42, entity: { id: 42, status: "packing", version: 2 } });
show("2 full entity event", [n2]);

const n3 = applyEvent({ type: "full", id: 42, entity: { id: 42, status: "paid", version: 1 } });
show("3 late older version", [n3]);

server.set(43, { id: 43, status: "delivered", version: 3 });
const n4 = applyEvent({ type: "hint", id: 43 });
show("4a hint event", [n4]);
flushInvalidations();
show("4b after one refetch");

beginLoad("detail:44");
server.set(44, { id: 44, status: "shipped", version: 3 });
const n5 = applyEvent({ type: "full", id: 44, entity: { id: 44, status: "shipped", version: 3 } });
show("5a event during detail fetch", [n5]);
finishLoad("detail:44");
show("5b fetch landed with v2 then buffer applied v3", [`buffer size ${buffer.length}`]);

[45, 46, 47].forEach((id) => server.set(id, { id, status: "paid", version: 1 }));
server.set(41, { id: 41, status: "shipped", version: 3 });
const burst = [
  { type: "hint", query: "list:open" },
  { type: "hint", id: 41 },
  { type: "hint", query: "list:open" },
  { type: "hint", id: 41 },
  { type: "hint", query: "list:open" },
].map((e) => applyEvent(e));
show("6a burst of five hints", [`${burst.length} hints queued for ${pendingInvalidations.size} unique query`]);
const before = refetches;
flushInvalidations();
show("6b batched flush", [`refetches in this flush ${refetches - before}`]);
```

Save it as sync.mjs and run `node sync.mjs` to see this output.

```plaintext
== 1 initial load
  list:open 41:packing@v1 42:paid@v1 43:packing@v2 44:paid@v2
  detail:42 42:paid@v1
  refetches=0
== 2 full entity event
  patched 42 to v2
  list:open 41:packing@v1 42:packing@v2 43:packing@v2 44:paid@v2
  detail:42 42:packing@v2
  refetches=0
== 3 late older version
  ignored stale v1 for 42
  list:open 41:packing@v1 42:packing@v2 43:packing@v2 44:paid@v2
  detail:42 42:packing@v2
  refetches=0
== 4a hint event
  hint for 43 marked list:open stale
  list:open 41:packing@v1 42:packing@v2 43:packing@v2 44:paid@v2 (stale)
  detail:42 42:packing@v2
  refetches=0
== 4b after one refetch
  list:open 41:packing@v1 42:packing@v2 44:paid@v2
  detail:42 42:packing@v2
  refetches=1
== 5a event during detail fetch
  buffered full for 44 while fetch is open
  list:open 41:packing@v1 42:packing@v2 44:paid@v2
  detail:42 42:packing@v2
  refetches=1
== 5b fetch landed with v2 then buffer applied v3
  buffer size 0
  list:open 41:packing@v1 42:packing@v2 44:shipped@v3
  detail:42 42:packing@v2
  detail:44 44:shipped@v3
  refetches=1
== 6a burst of five hints
  5 hints queued for 1 unique query
  list:open 41:packing@v1 42:packing@v2 44:shipped@v3 (stale)
  detail:42 42:packing@v2
  detail:44 44:shipped@v3
  refetches=1
== 6b batched flush
  refetches in this flush 1
  list:open 41:shipped@v3 42:packing@v2 44:shipped@v3 45:paid@v1 46:paid@v1 47:paid@v1
  detail:42 42:packing@v2
  detail:44 44:shipped@v3
  refetches=2
```

One full event moved order 42 to version 2 in both views and the late version 1 was ignored. A hint for order 43 cost one refetch and dropped the delivered order from the list. Order 44 waited in the buffer during its fetch and then beat the older snapshot. Five hints became a single refetch.

---

## 8. Common Mistakes

These turn up in many live dashboards.

- **Separate copies per query.** One patch leaves other views stale.
- **No version check.** A late event drags the screen backwards.
- **Dropping early events.** Changes made during the first fetch are lost.
- **One refetch per hint.** A burst floods the API.
- **Trusting the cache after reconnect.** Events missed during the drop never show.

---

## 9. Interview Questions

Expect these in any live dashboard or chat design.

| Question | Short Answer |
|---|---|
| When do you patch instead of refetch? | When the event carries the full entity or an exact patch. |
| Why normalise the cache? | So one event fixes every list and detail view at once. |
| How do you stop old events winning? | Apply an event only if its version is higher. |
| What about events before the first fetch? | Buffer them or use a snapshot seq or a since token. |
| How do you avoid refetch storms? | Collect stale keys and invalidate them in one batch. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- The query cache and the socket are two sources that must merge into one store.
- Full events patch the cache and hint events invalidate queries.
- Keep entities by id and gate every write with a version check.
- Buffer early events or start from a snapshot seq or since token.
- Batch invalidations and refetch active queries once after a reconnect.

The next lesson is **Throttling High Frequency Updates**.
