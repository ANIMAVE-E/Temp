# IndexedDB Design and Transactions

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/indexeddb-design-and-transactions

A field app needs thousands of records it can search with no signal and saves that never stop halfway. **IndexedDB** is the database inside every browser with indexes and real transactions. It also has one rule that catches nearly everyone. A transaction closes by itself the moment your code stops talking to it.

![One database holds three object stores. Each has its own key and one transaction writes across them](../images/indexeddb-design-and-transactions/overview.png)

*Stores and keys and indexes inside one versioned database.*

This lesson treats IndexedDB as a database you design and not as a bigger localStorage. It builds a schema from the screens and explains commit and abort and the auto commit trap. Then it covers queries and upgrades and daily practice. A tea estate in Jorhat shows what one stray await costs and a small Node model proves the rules.

---

## 1. Understanding IndexedDB

These terms come up in every section below.

- **Database:** A named container inside one origin with a version number.
- **Object store:** A collection of records, like a table with no fixed columns.
- **Key:** The value that identifies a record. Records stay sorted by key.
- **Index:** A second sorted view of a store built from a field in each record.
- **Transaction:** A group of reads and writes that succeed or fail as one unit.
- **Request:** One operation that finishes later with a success or error event.
- **Structured clone:** The browser's deep copy that carries values into storage.

> 💡 **Think of It Like This**
> 
> Think about the godown of a wholesale grain trader. Each room holds one kind of grain and every sack has a lot number. A side register lists lots by trader.
> 
> To touch anything you take a gate pass that names the rooms and says if you are checking or moving stock. Many people can check at once. Movers of the same room stand in line. If one sack is missing the pass is cancelled and everything goes back.
> 
> The pass also closes itself when you stop asking. Step outside for a phone call and you return to a closed pass. A new room layout needs everyone out first.
> 
> **The godown is the database and each room is an object store. The lot number is the key and the side register is an index. The gate pass is a transaction and the phone call is a fetch. The new layout is a version upgrade.**

---

## 2. Stores, Keys and Indexes

Stores and indexes are created during an upgrade and each choice decides which reads stay cheap. The running example is a leaf weighing app for a tea garden.

```js
const pluckers = db.createObjectStore("pluckers", { keyPath: "id" });
pluckers.createIndex("byBadge", "badgeNo", { unique: true });
pluckers.createIndex("byNameWord", "nameWords", { multiEntry: true });

const slips = db.createObjectStore("slips", { keyPath: "slipNo" });
slips.createIndex("bySectionDay", ["section", "day"]);
slips.createIndex("byPluckerDay", ["pluckerId", "day"]);
slips.createIndex("byDaySlip", ["day", "slipNo"]);

const totals = db.createObjectStore("dayTotals", { keyPath: ["pluckerId", "day"] });
totals.createIndex("byDay", "day");

db.createObjectStore("outbox", { keyPath: "seq", autoIncrement: true });
db.createObjectStore("syncMeta");
```

A store gets its key in one of three ways.

| Key Style | How It Works | Use It For |
|---|---|---|
| Inline | `keyPath` reads it from the record | Records with their own id |
| Out of line | You pass it to `put` | Named settings |
| autoIncrement | The store counts up | Queues that keep arrival order |

Indexes come in three useful shapes.

| Shape | What It Does | Example |
|---|---|---|
| unique | A repeat value fails with ConstraintError | Badge number |
| multiEntry | An array field gets one entry for each item | Words in a name |
| Compound | An array key path sorts field by field | Section and then day |

Keys follow a strict type rule. Numbers and strings and dates and binary data and arrays of those are valid. Booleans and null are not. A record with a boolean in an indexed field silently stays out of that index. So save a flag you want to query as 0 or 1.

---

## 3. What a Record Can Hold

Values enter through structured clone and not JSON. So dates and files survive the trip.

| Value | What Comes Back |
|---|---|
| Date | A real Date |
| Blob or File | The same data with no base64 |
| Map or Set | A real Map or Set |
| Class instance | A plain object with no methods |
| Function or DOM node | The call throws DataCloneError |

Calls are async so the page keeps painting while the disk works. It runs in Web Workers and service workers. Its limit is a share of the disk and not a few megabytes, as **Storage Quotas and Eviction** explains.

---

## 4. Designing a Schema From the Screens

A SQL habit starts from entities. Here you start from screens because every read must go through a key or an index and no query planner rescues a poor layout.

![List the screens and their queries. Pick keys and indexes. Keep records flat and add outbox and syncMeta](../images/indexeddb-design-and-transactions/schema-steps.png)

*Six steps from screens to stores.*

Each row below exists because a screen asked for it.

| Store | Key | Indexes | Screen It Serves |
|---|---|---|---|
| pluckers | id | byBadge and byNameWord | Find a plucker by badge or name |
| slips | slipNo | bySectionDay and byPluckerDay and byDaySlip | Section sheet and a plucker's week and history |
| dayTotals | pluckerId and day | byDay | Pay sheet for one day |
| outbox | seq by autoIncrement | None | Pending uploads in order |
| syncMeta | Out of line name | None | Last sync time and leaf rate |

Each index adds work to every write so add only what a screen uses. The biggest choice is record size.

- **One Giant Record**: Each edit rewrites everything and nothing inside can be indexed.
- **Flat Records**: Each edit touches one small record. Indexes work and a sync can replace a single row.

`syncMeta` gives sync code one place for its cursor and timestamps. **Queueing Actions While Offline** shows how an outbox drains.

---

## 5. How Transactions Behave

Every read and write runs inside a transaction. You name the stores and the mode when you open it.

```js
const tx = db.transaction(["slips", "dayTotals", "outbox"], "readwrite");
```

| Rule | What It Means |
|---|---|
| Mode | `readonly` transactions share a store. `readwrite` can change data and holds its stores alone |
| Scope | Only the named stores can be touched |
| All or nothing | Every write commits or none does |
| Abort | A failed request or `tx.abort()` undoes every write |
| Auto commit | With no requests pending the browser commits by itself |
| Queue | Writers on overlapping stores run one at a time in creation order |

![A transaction waits behind earlier writers and runs its requests. A failure aborts it and with nothing pending it commits](../images/indexeddb-design-and-transactions/tx-life.png)

*A transaction ends by itself. There is no save call.*

Two habits follow. Request success only means the transaction accepted the write. The data is safe at the `complete` event so show Saved only then. A writer also holds its stores until it ends so keep scope narrow and transactions short.

> **Golden Rule**
> 
> A transaction is one short burst of database work. Prepare everything first and write it all and let it close.

---

## 6. The Auto Commit Trap

The browser keeps a transaction alive while requests are pending or while your code runs inside a request callback. Awaiting anything else hands control to the event loop and the transaction commits what it has. The snippets from here use promise style requests and `tx.done` waits for the commit.

```js
async function saveWeighing(slip) {
  const tx = db.transaction(["slips", "dayTotals"], "readwrite");
  await tx.objectStore("slips").add(slip);

  const rate = await fetch("/api/leaf-rate").then((res) => res.json());

  const totals = tx.objectStore("dayTotals");
  const row = await totals.get([slip.pluckerId, slip.day]);
  await totals.put({ ...row, kg: row.kg + slip.kg, rate: rate.perKg });
}
```

The fetch leaves the task so the transaction commits right there. When the fetch returns the next request throws `TransactionInactiveError`. The slip is saved and the total is not. A fast network does not help because a fetch always finishes in a later task.

![With the fetch inside the transaction commits early and the next write fails. With the fetch before both writes land together](../images/indexeddb-design-and-transactions/trap.png)

*The fetch does not fail. The transaction just ends without you.*

Network calls go before the transaction or after it and never during it.

```js
async function saveWeighing(slip) {
  const { perKg } = await getLeafRate();

  const tx = db.transaction(["slips", "dayTotals", "outbox"], "readwrite");
  const totals = tx.objectStore("dayTotals");
  const key = [slip.pluckerId, slip.day];

  tx.objectStore("slips").add(slip);
  const row = (await totals.get(key)) ?? { pluckerId: slip.pluckerId, day: slip.day, kg: 0 };
  totals.put({ ...row, kg: row.kg + slip.kg, rate: perKg });
  tx.objectStore("outbox").add({ type: "slip", slipNo: slip.slipNo });
  await tx.done;

  uploadSoon();
}
```

Awaiting the store's own requests is safe because your code resumes inside their callbacks. A `setTimeout` is the same trap.

---

## 7. Reading Data Back

Pick the smallest tool that fits the screen.

| Tool | Use It For |
|---|---|
| `get(key)` | One record by exact key |
| `getAll(range, count)` | A short list that fits in memory |
| `count(range)` | A badge number with no records loaded |
| `openCursor(range, direction)` | Walking a large set or stopping early |

```js
const index = db.transaction("slips").store.index("bySectionDay");
const week = IDBKeyRange.bound(["S4", "2026-11-01"], ["S4", "2026-11-07"]);

const sheet = await index.getAll(week);

let cursor = await index.openCursor(week, "prev");
while (cursor && !paySheetFull()) {
  addToPaySheet(cursor.value);
  cursor = await cursor.continue();
}
```

The compound index sorts by section and then day so one range covers a week. A cursor holds one record at a time so memory stays flat.

Paging goes by position and never by offset. Remember the last key shown and start just after it. The slip number in `byDaySlip` keeps every position unique.

```js
const from = last ? IDBKeyRange.lowerBound([last.day, last.slipNo], true) : null;
const page = await db.getAllFromIndex("slips", "byDaySlip", from, 50);
```

There is no join and no full text search. For a join read both stores in one transaction or copy the field into the record. For search keep your own lookup index. Each plucker holds `nameWords` with the lower case words of the name and a prefix range does the rest.

```js
const prefix = IDBKeyRange.bound("ra", "ra\uffff");
const found = await db.getAllFromIndex("pluckers", "byNameWord", prefix, 20);
```

---

## 8. Versions and Migrations

The schema changes only inside an upgrade. Open with a higher version and `upgradeneeded` fires with a special transaction. It is the one place to create or delete stores and indexes.

```js
const open = indexedDB.open("gardenbook", 3);

open.onupgradeneeded = (event) => {
  const db = open.result;
  const tx = open.transaction;

  if (event.oldVersion < 1) {
    db.createObjectStore("slips", { keyPath: "slipNo" });
  }
  if (event.oldVersion < 2) {
    tx.objectStore("slips").createIndex("byPluckerDay", ["pluckerId", "day"]);
  }
  if (event.oldVersion < 3) {
    tx.objectStore("slips").openCursor().onsuccess = (e) => {
      const cursor = e.target.result;
      if (!cursor) return;
      cursor.update({ ...cursor.value, kg: cursor.value.grams / 1000 });
      cursor.continue();
    };
  }
};
```

Each step tests `oldVersion` so a phone that skipped releases runs every step in order.

| Version | Change | How It Runs |
|---|---|---|
| 1 | First stores | `createObjectStore` |
| 2 | A plucker's week | `createIndex` fills itself from old records |
| 3 | Grams become kg | A cursor rewrites each old record |
| 4 | Drop an unused store | `deleteObjectStore` |

An upgrade is a transaction so the trap applies here too. If it aborts the database stays at the old version. It also cannot start while another tab holds an older connection.

![A new tab asks for version 3. An open old connection gets versionchange. If it closes the upgrade runs and if not blocked fires](../images/indexeddb-design-and-transactions/upgrade.png)

*One forgotten tab can hold up every upgrade.*

```js
db.onversionchange = () => {
  db.close();
  showBanner("A new version is ready. Please reload.");
};

open.onblocked = () => showBanner("Close other tabs of this app to finish updating.");
```

An old cached bundle asking for a lower version gets `VersionError`.

---

## 9. Working With It Every Day

The raw API fires events on every request. Most teams add a thin layer that changes the syntax and keeps every rule above.

| Option | Good For | Cost |
|---|---|---|
| Own promise wrapper | One or two stores | You own every edge case |
| idb | Promises over the same API at about 1 KB | You still design keys and migrations |
| Dexie | Schema strings and bulk helpers and live queries | A bigger bundle and its own style |

```js
import { openDB } from "idb";

const db = await openDB("gardenbook", 3, { upgrade: runMigrations, blocking: closeAndWarn });

async function savePluckers(rows) {
  const tx = db.transaction("pluckers", "readwrite");
  await Promise.all([...rows.map((row) => tx.store.put(row)), tx.done]);
}
```

- **Bulk writes.** Each transaction pays for its own commit to disk. Put a few hundred records in each one and let readers in between batches.
- **Quota and abort.** `QuotaExceededError` can arrive at commit after every request looked fine. So handle the abort event and read `tx.error`.
- **Web Worker.** Calls are async but the clone runs on the thread that called `put`. So a big import still drops frames. Download and parse and write inside a worker.

```js
tx.onabort = () => {
  if (tx.error?.name === "QuotaExceededError") freeSpaceThenRetry();
  else reportStorageError(tx.error);
};

self.onmessage = async ({ data }) => {
  const rows = await fetch(data.url).then((res) => res.json());
  for (let i = 0; i < rows.length; i += 500) {
    await savePluckers(rows.slice(i, i + 500));
    self.postMessage({ saved: Math.min(i + 500, rows.length) });
  }
};
```

---

## 10. A Real Story: The Leaf That Never Reached the Pay Sheet

The signal fades a few kilometres outside Jorhat in upper Assam. A tea estate group there has nine gardens. Section clerks weigh each plucker's leaf three times a day on cheap Android phones through a web app that works offline.

The first version kept a whole garden in one IndexedDB record of about 6 MB. Every weighing rewrote all of it and froze the phone for nearly 2 seconds while pluckers waited with full bags.

Then a release added a leaf rate check with an `await fetch` between the slip and the day total. A `catch` block logged the error and the screen still said Saved. Slips landed and totals did not.

Clerk Dipankar Hazarika caught it on a Saturday. One plucker's slips added up to 31 kg and her pay sheet said 19 kg. Estate manager Pranjal Borah stopped the pay run and called frontend developer Nilakshi Saikia. Her first fix left phones on a spinner because yesterday's tab still held version 2.

> 💡 **Step by Step**
> 
> - The giant record became five stores of flat records.
> - The rate moved into syncMeta so a save needed no network.
> - One readwrite transaction wrote the slip and the total and the outbox entry.
> - The screen said Saved only after the transaction completed.
> - Every connection closed itself on versionchange and showed a reload banner.
> - One more upgrade rebuilt each day total from its slips.
> - The morning download moved into a Web Worker with 500 records per transaction.

![Five problems and their fixes from record size to the blocked upgrade](../images/indexeddb-design-and-transactions/story.png)

*Same phones and same gardens with a schema built on the rules.*

Saves fell to about 40 ms and slips and totals have matched ever since.

---

## 11. Model the Rules in JavaScript

Node has no IndexedDB and these demos use no packages. So this one builds a tiny in memory model with stores and an index and key ranges and a transaction that commits when no request is pending. It is a small model of the rules and not the real browser API. You need Node.js 18 or newer.

```js
class ModelError extends Error {
  constructor(name, message) {
    super(message);
    this.name = name;
  }
}

const compareKeys = (a, b) => {
  if (Array.isArray(a) && Array.isArray(b)) {
    for (let i = 0; i < Math.min(a.length, b.length); i++) {
      const order = compareKeys(a[i], b[i]);
      if (order !== 0) return order;
    }
    return a.length - b.length;
  }
  return a < b ? -1 : a > b ? 1 : 0;
};

const isValidKey = (key) =>
  typeof key === "number" || typeof key === "string" || (Array.isArray(key) && key.every(isValidKey));
const readPath = (record, path) => (Array.isArray(path) ? path.map((part) => record[part]) : record[path]);
const between = (lower, upper) => ({
  includes: (key) => compareKeys(lower, key) <= 0 && compareKeys(key, upper) <= 0,
});

const tasks = [];
const postTask = (task) => tasks.push(task);

async function letPromisesFinish() {
  for (let i = 0; i < 50; i++) await null;
}

async function runInBrowser(db, job) {
  postTask(job);
  while (tasks.length > 0) {
    tasks.shift()();
    await letPromisesFinish();
    db.endOfTask();
  }
}

function readIndex(store, indexName, range) {
  const path = store.indexes[indexName];
  return [...store.records.values()]
    .map((record) => ({ key: readPath(record, path), record }))
    .filter(({ key }) => isValidKey(key) && (!range || range.includes(key)))
    .sort(
      (a, b) =>
        compareKeys(a.key, b.key) || compareKeys(readPath(a.record, store.keyPath), readPath(b.record, store.keyPath)),
    )
    .map(({ record }) => structuredClone(record));
}

class ModelTx {
  state = "active";
  pending = 0;
  undo = [];
  held = [];

  constructor(db, names, mode) {
    Object.assign(this, { db, names, mode });
    this.started = !db.live.some((earlier) => earlier.clashesWith(this));
    this.done = new Promise((resolve, reject) => Object.assign(this, { resolve, reject }));
    this.done.catch(() => {});
  }

  clashesWith(later) {
    const sameStore = this.names.some((name) => later.names.includes(name));
    return sameStore && (this.mode === "readwrite" || later.mode === "readwrite");
  }

  start() {
    this.started = true;
    this.held.splice(0).forEach((run) => run());
  }

  request(work) {
    if (this.state !== "active") {
      throw new ModelError("TransactionInactiveError", "this transaction is no longer active");
    }
    this.pending += 1;
    const result = new Promise((resolve, reject) => {
      const run = () =>
        postTask(() => {
          this.pending -= 1;
          if (this.state === "finished") return reject(new ModelError("AbortError", "the transaction was aborted"));
          this.state = "active";
          try {
            resolve(work());
          } catch (err) {
            reject(err);
            this.abort(err);
          }
        });
      if (this.started) run();
      else this.held.push(run);
    });
    result.catch(() => {});
    return result;
  }

  commit() {
    this.state = "finished";
    if (this.mode === "readwrite") this.db.trace?.(`auto commit, writes kept: ${this.undo.length}`);
    this.db.finish(this);
    postTask(() => this.resolve());
  }

  abort(err) {
    this.state = "finished";
    this.undo.reverse().forEach((restore) => restore());
    this.db.trace?.(`abort, writes undone: ${this.undo.length}`);
    this.db.finish(this);
    postTask(() => this.reject(err));
  }

  store(name) {
    const store = this.db.stores.get(name);
    const write = (value, mustBeNew) => {
      const copy = structuredClone(value);
      return this.request(() => {
        const nextBefore = store.next;
        if (store.autoIncrement) copy[store.keyPath] = store.next++;
        const id = JSON.stringify(readPath(copy, store.keyPath));
        if (mustBeNew && store.records.has(id)) throw new ModelError("ConstraintError", `key ${id} already exists`);
        const before = store.records.get(id);
        store.records.set(id, copy);
        this.undo.push(() => {
          store.next = nextBefore;
          if (before === undefined) store.records.delete(id);
          else store.records.set(id, before);
        });
      });
    };
    return {
      get: (key) => this.request(() => structuredClone(store.records.get(JSON.stringify(key)))),
      add: (value) => write(value, true),
      put: (value) => write(value, false),
      count: () => this.request(() => store.records.size),
      index: (indexName) => ({ getAll: (range) => this.request(() => readIndex(store, indexName, range)) }),
    };
  }
}

class ModelDb {
  stores = new Map();
  live = [];
  trace = null;

  createStore(name, { keyPath, autoIncrement = false, indexes = {} }) {
    this.stores.set(name, { keyPath, autoIncrement, indexes, records: new Map(), next: 1 });
  }

  transaction(names, mode) {
    const tx = new ModelTx(this, names, mode);
    this.live.push(tx);
    return tx;
  }

  endOfTask() {
    for (const tx of [...this.live]) {
      if (tx.state === "active") tx.state = "inactive";
      if (tx.started && tx.state === "inactive" && tx.pending === 0) tx.commit();
    }
  }

  finish(tx) {
    this.live = this.live.filter((other) => other !== tx);
    this.live.forEach((next, position) => {
      const blocked = this.live.slice(0, position).some((earlier) => earlier.clashesWith(next));
      if (!next.started && !blocked) next.start();
    });
  }
}

let parts = 0;
const say = (line) => console.log(`  ${line}`);
const title = (line) => console.log(`${parts++ ? "\n" : ""}${line}`);

function fakeFetch(value, hops = 3) {
  return new Promise((resolve) => {
    const step = (left) => postTask(() => (left === 0 ? resolve(value) : step(left - 1)));
    step(hops);
  });
}

const makeSlip = (slipNo, section, day, pluckerId, kg) => ({ slipNo, section, day, pluckerId, kg, synced: false, pending: 1 });
const emptyTotal = (slip) => ({ pluckerId: slip.pluckerId, day: slip.day, kg: 0 });
const totalKey = (slip) => [slip.pluckerId, slip.day];

async function snapshot(db, slip) {
  const tx = db.transaction(["slips", "dayTotals", "outbox"], "readonly");
  const slips = await tx.store("slips").count();
  const total = await tx.store("dayTotals").get(totalKey(slip));
  const outbox = await tx.store("outbox").count();
  await tx.done;
  return `slips ${slips}, ${slip.pluckerId} total ${total?.kg ?? 0} kg, outbox ${outbox}`;
}

async function saveTogether(db, list) {
  const tx = db.transaction(["slips", "dayTotals", "outbox"], "readwrite");
  for (const slip of list) {
    await tx.store("slips").add(slip);
    const total = (await tx.store("dayTotals").get(totalKey(slip))) ?? emptyTotal(slip);
    await tx.store("dayTotals").put({ ...total, kg: total.kg + slip.kg });
    await tx.store("outbox").add({ slipNo: slip.slipNo });
  }
  await tx.done;
}

async function saveWithFetchInside(db, slip) {
  const tx = db.transaction(["slips", "dayTotals"], "readwrite");
  await tx.store("slips").add(slip);
  say("slip written and fetch started");
  const rate = await fakeFetch({ perKg: 9 });
  say(`fetch returned a rate of ${rate.perKg}`);
  const total = (await tx.store("dayTotals").get(totalKey(slip))) ?? emptyTotal(slip);
  await tx.store("dayTotals").put({ ...total, kg: total.kg + slip.kg, rate: rate.perKg });
  await tx.done;
}

async function saveWithFetchFirst(db, slip) {
  const rate = await fakeFetch({ perKg: 9 });
  say(`fetch returned a rate of ${rate.perKg} before the transaction opened`);
  const tx = db.transaction(["slips", "dayTotals", "outbox"], "readwrite");
  tx.store("slips").add(slip);
  const total = (await tx.store("dayTotals").get(totalKey(slip))) ?? emptyTotal(slip);
  tx.store("dayTotals").put({ ...total, kg: total.kg + slip.kg, rate: rate.perKg });
  tx.store("outbox").add({ slipNo: slip.slipNo });
  await tx.done;
}

async function addToTotal(db, label, key, kg) {
  const tx = db.transaction(["dayTotals"], "readwrite");
  const row = await tx.store("dayTotals").get(key);
  say(`${label} reads ${row.kg} kg`);
  await tx.store("dayTotals").put({ ...row, kg: row.kg + kg });
  say(`${label} writes ${row.kg + kg} kg`);
  await tx.done;
}

const db = new ModelDb();
db.createStore("slips", {
  keyPath: "slipNo",
  indexes: { bySectionDay: ["section", "day"], bySynced: "synced", byPending: "pending" },
});
db.createStore("dayTotals", { keyPath: ["pluckerId", "day"] });
db.createStore("outbox", { keyPath: "seq", autoIncrement: true });
db.createStore("notes", { keyPath: "id" });
db.createStore("pluckers", { keyPath: "id" });

await runInBrowser(db, async () => {
  title("Part 1: compound index and key range");
  const seed = [
    makeSlip(101, "S4", "2026-11-05", "P1", 22),
    makeSlip(102, "S4", "2026-11-03", "P2", 18),
    makeSlip(103, "S7", "2026-11-04", "P3", 25),
    makeSlip(104, "S4", "2026-11-04", "P1", 19),
    makeSlip(105, "S4", "2026-11-07", "P2", 21),
  ];
  const load = db.transaction(["slips"], "readwrite");
  seed.forEach((slip) => load.store("slips").add(slip));
  await load.done;

  const read = db.transaction(["slips"], "readonly");
  const index = read.store("slips").index("bySectionDay");
  const week = await index.getAll(between(["S4", "2026-11-03"], ["S4", "2026-11-05"]));
  week.forEach((slip) => say(`slip ${slip.slipNo} ${slip.section} ${slip.day} ${slip.kg} kg`));
  const onBoolean = await read.store("slips").index("bySynced").getAll();
  const onNumber = await read.store("slips").index("byPending").getAll();
  say(`index on a boolean holds ${onBoolean.length} of 5 slips`);
  say(`index on a number holds ${onNumber.length} of 5 slips`);
  await read.done;

  title("Part 2: structured clone");
  class Plucker {
    constructor(id) {
      this.id = id;
    }
    greet() {
      return `hello ${this.id}`;
    }
  }
  const save = db.transaction(["notes", "pluckers"], "readwrite");
  save.store("notes").put({ id: 1, at: new Date(Date.UTC(2026, 10, 6)), bags: new Map([["S4", 3]]) });
  save.store("pluckers").put(new Plucker("P1"));
  try {
    save.store("notes").put({ id: 2, format: () => "kg" });
  } catch (err) {
    say(`a function throws ${err.name}`);
  }
  const note = await save.store("notes").get(1);
  const plucker = await save.store("pluckers").get("P1");
  await save.done;
  say(`Date is still a Date: ${note.at instanceof Date}`);
  say(`Map is still a Map with S4 = ${note.bags.get("S4")}`);
  say(`class instance keeps greet: ${typeof plucker.greet === "function"}`);

  title("Part 3: all or nothing");
  db.trace = say;
  await saveTogether(db, [makeSlip(201, "S4", "2026-11-06", "P1", 20)]);
  say(`after a good save: ${await snapshot(db, makeSlip(0, "", "2026-11-06", "P1", 0))}`);
  try {
    await saveTogether(db, [makeSlip(202, "S4", "2026-11-06", "P1", 15), makeSlip(201, "S4", "2026-11-06", "P1", 15)]);
  } catch (err) {
    say(`second slip failed with ${err.name}`);
  }
  say(`after the failed batch: ${await snapshot(db, makeSlip(0, "", "2026-11-06", "P1", 0))}`);

  title("Part 4: the bug is await fetch inside a transaction");
  const bugSlip = makeSlip(301, "S4", "2026-11-06", "P2", 31);
  try {
    await saveWithFetchInside(db, bugSlip);
  } catch (err) {
    say(`next line threw ${err.name}`);
  }
  say(`result: ${await snapshot(db, bugSlip)}`);

  title("Part 5: the fix is fetch first and then one short transaction");
  const fixedSlip = makeSlip(302, "S4", "2026-11-06", "P3", 31);
  await saveWithFetchFirst(db, fixedSlip);
  say(`result: ${await snapshot(db, fixedSlip)}`);
  db.trace = null;

  title("Part 6: two writers on one store queue up");
  const key = ["P1", "2026-11-06"];
  await Promise.all([addToTotal(db, "tab 1", key, 12), addToTotal(db, "tab 2", key, 7)]);
});
```

Save it as indexeddb_model.mjs and run `node indexeddb_model.mjs` in a terminal.

```plaintext
Part 1: compound index and key range
  slip 102 S4 2026-11-03 18 kg
  slip 104 S4 2026-11-04 19 kg
  slip 101 S4 2026-11-05 22 kg
  index on a boolean holds 0 of 5 slips
  index on a number holds 5 of 5 slips

Part 2: structured clone
  a function throws DataCloneError
  Date is still a Date: true
  Map is still a Map with S4 = 3
  class instance keeps greet: false

Part 3: all or nothing
  auto commit, writes kept: 3
  after a good save: slips 6, P1 total 20 kg, outbox 1
  abort, writes undone: 3
  second slip failed with ConstraintError
  after the failed batch: slips 6, P1 total 20 kg, outbox 1

Part 4: the bug is await fetch inside a transaction
  slip written and fetch started
  auto commit, writes kept: 1
  fetch returned a rate of 9
  next line threw TransactionInactiveError
  result: slips 7, P2 total 0 kg, outbox 1

Part 5: the fix is fetch first and then one short transaction
  fetch returned a rate of 9 before the transaction opened
  auto commit, writes kept: 3
  result: slips 8, P3 total 31 kg, outbox 2

Part 6: two writers on one store queue up
  tab 1 reads 20 kg
  tab 1 writes 32 kg
  tab 2 reads 32 kg
  tab 2 writes 39 kg
```

Here is what each part of the code does.

1. **runInBrowser and postTask.** A fake event loop with no timers. After each task it checks every transaction.
2. **ModelTx.** Counts pending requests and keeps an undo list.
3. **readIndex.** Skips invalid keys and applies the range and sorts.
4. **fakeFetch.** Answers a few tasks later as a network would.

In Part 3 the duplicate slip undoes all three writes made before it. Part 4 is the Jorhat bug in miniature because the slip count rises and the total stays at 0 kg. In Part 6 the second tab reads 32 kg because it waited for the first to commit.

Try moving the `fakeFetch` line in saveWithFetchFirst below the transaction open and watch Part 5 stop with the same error.

---

## 12. Common Mistakes

Each of these passes a quick test on a laptop.

- Awaiting a fetch or a timer inside a transaction.
- Showing Saved on request success.
- Rewriting one giant record on every edit.
- Indexing a boolean flag and getting an empty list.
- Opening one transaction per record in a bulk load.
- Ignoring versionchange so old tabs block upgrades.
- Adding a unique index over duplicate data. The whole upgrade aborts.

---

## 13. Interview Questions

These questions check whether you can defend an IndexedDB design.

| Question | Short Answer |
|---|---|
| Why does await fetch break a transaction? | Nothing is pending when control returns to the event loop so it commits. The next request throws. |
| When is a write really saved? | At the complete event and not at request success. |
| How do you design a schema? | Start from screens and queries and keep records flat. |
| How do you search names? | Keep a multiEntry index of words and use a prefix range. |
| What if an old tab blocks an upgrade? | Close the connection on versionchange and ask for a reload. |
| Why use a worker if calls are async? | Cloning and parsing still run on the calling thread. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- IndexedDB is an async database of stores and keys and indexes.
- Records keep dates and blobs and maps but never functions.
- Design from screens and keep records flat.
- A transaction has a mode and a scope and commits all or nothing.
- It ends when nothing is pending so network calls go before or after.
- Trust the complete event and handle abort.
- Old tabs must close on versionchange.
- Wrap the events and run big imports in a Web Worker.

The next lesson **Origin Private File System** gives a site private files for data that does not fit into records.
