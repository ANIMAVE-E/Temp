# Origin Private File System

*System Design For Frontend Engineers › Browser Storage and Offline*

Source: https://algorithmxlr8.io/frontend-system-design/origin-private-file-system

IndexedDB is great for records you look up by key. Some data is one big file instead. A 48 MB SQLite database or a cached lecture video or a photo edit changes a few bytes at a time. The **Origin Private File System** (OPFS) gives every site its own folder tree on the device. Your code reads or writes those files at any byte position. Users never see them in a file manager and the site needs no permission prompt.

![One private root for each origin. The page reads with getFile and writes through a hidden copy. A worker locks a file and writes at byte offsets](../images/origin-private-file-system/overview.png)

*One private tree with two ways in. The page path is safe and the worker path is fast.*

This lesson opens the private root and compares OPFS with the file picker API. It covers the safe page path and the fast worker path and then real uses and limits. A crop survey app in Kalaburagi shows what an unclosed file costs and a small Node model proves the rules.

---

## 1. Understanding OPFS

These terms come up in every section below.

- **OPFS:** A private file system for each origin inside the browser's own storage.
- **Origin:** The scheme and host and port of a site. Origins never see each other's files.
- **Directory handle:** Stands for one folder and opens what sits inside it.
- **File handle:** Stands for one file. You ask it for a File to read or a stream to write.
- **Writable stream:** What `createWritable()` returns. Writes land in a hidden copy until you close it.
- **Sync access handle:** Reads and writes bytes at exact offsets with no promises. It works only in a dedicated worker and locks the file.
- **File System Access API:** A separate API for real files the user picks after a prompt.

> 💡 **Think of It Like This**
> 
> Think about a two wheeler service centre in a small town. Behind the front counter is a workshop with shelves of parts and boxes of job cards. It belongs to the centre alone. Customers never walk in and the staff ask nobody before using it.
> 
> If the mechanic needs a part the customer kept at home then the customer must bring it and agree each time.
> 
> A new job card is filled on a loose sheet. It joins the job file only when the supervisor signs it. An unsigned sheet goes in the bin at closing time.
> 
> One clerk holds the parts register and corrects any line on any page directly. A second clerk waits until the first puts it down.
> 
> **The workshop is OPFS with directory and file handles for shelves and boxes. A part from home is the picker API. The loose sheet is a writable stream and the signature is close. The parts register is a sync access handle and the waiting clerk is a second tab.**

---

## 2. Opening the Private Root

Everything starts from one call that returns the root folder for the current origin.

```js
const root = await navigator.storage.getDirectory();

const db = await root.getDirectoryHandle("db", { create: true });
const photos = await root.getDirectoryHandle("photos", { create: true });
const plot = await photos.getFileHandle("plot-0118.jpg", { create: true });

for await (const [name, handle] of root.entries()) {
  console.log(name, handle.kind);
}

await photos.removeEntry("plot-0118.jpg");
await root.removeEntry("db", { recursive: true });
```

| Call | What It Does | Fails With |
|---|---|---|
| getDirectoryHandle(name, { create }) | Opens a folder or makes it | NotFoundError when missing and create is off |
| getFileHandle(name, { create }) | Opens a file or makes it | TypeMismatchError when the name is a folder |
| entries() and values() | Walks one folder with for await | Nothing |
| removeEntry(name, { recursive }) | Deletes a file or a folder | InvalidModificationError for a full folder |

There is no path string like `/photos/plot-0118.jpg`. You walk one folder at a time. Handles survive structured clone so the page can post them to a worker.

---

## 3. OPFS and the File Picker API

Both APIs hand you the same handle types. That is why people mix them up. They solve opposite problems.

| Question | OPFS | File System Access |
|---|---|---|
| Whose files | The site's own private files | Real files and folders the user picks |
| How you get in | `navigator.storage.getDirectory()` | `showOpenFilePicker()` and its siblings |
| Prompt | None | A picker and then a permission prompt |
| User sees the files | No | Yes in their own file manager |
| Sync handle in a worker | Yes | No |
| Browser support | All major browsers | Mostly Chromium on desktop |

Use the picker when the user owns the file, like a project folder in a code editor. Use OPFS when the app owns the data.

---

## 4. The Async Path on the Page

On the main thread a file handle gives you two calls. One reads a snapshot and one writes through a stream.

```js
const handle = await photos.getFileHandle("plot-0118.jpg", { create: true });

const writable = await handle.createWritable();
await writable.write(jpegBlob);
await writable.close();
markSaved("plot-0118");

const file = await handle.getFile();
preview.src = URL.createObjectURL(file);
```

| Writable Call | What It Does |
|---|---|
| write(data) | Writes a string or Blob or bytes at the current position |
| seek(position) | Moves the position |
| truncate(size) | Cuts or grows the file |
| close() | Swaps the hidden copy into place |
| abort() | Throws the copy away on an error |

The copy is what makes this path safe. A half written photo never replaces a good one.

![Writes change only a hidden swap copy. A resolved close puts the copy in place and a tab that dies first drops it](../images/origin-private-file-system/writable.png)

*Nothing you write counts until close resolves.*

The copy has a cost too. With `{ keepExistingData: true }` the browser first copies the whole file so you can seek and patch it. One appended line on a 48 MB file then copies 48 MB.

`getFile()` returns a disk backed File so everything from **Working with Blobs and Streams** applies. It is a snapshot and reading it after the file changes throws NotReadableError.

---

## 5. The Sync Access Handle in a Worker

For many small writes the async path is slow. Every call is a promise and every change goes through a copy. A sync handle drops both.

It exists only in a dedicated Web Worker so a blocking call never freezes the page. **Web Workers and OffscreenCanvas** covered how to start one.

```js
const root = await navigator.storage.getDirectory();
const fileHandle = await root.getFileHandle("plots.log", { create: true });
const log = await fileHandle.createSyncAccessHandle();

const enc = new TextEncoder();
log.write(enc.encode("P00118 loss 40%\n"), { at: log.getSize() });

const row = new Uint8Array(16);
const read = log.read(row, { at: 8 });

log.truncate(8 + 16 * 3);
log.flush();
log.close();
```

| Method | What It Does |
|---|---|
| read(buffer, { at }) | Fills the buffer from that offset and returns the bytes read |
| write(buffer, { at }) | Writes bytes at that offset and grows the file if needed |
| truncate(size) | Sets the file length |
| getSize() | Returns the length in bytes |
| flush() | Pushes written bytes to the disk |
| close() | Releases the file for everyone else |

Only `createSyncAccessHandle()` returns a promise. Every later call returns at once and writes land in place with no swap copy. Databases compiled to WebAssembly need this because their C code expects blocking reads and writes.

The demo at the end appends 1000 records of 64 bytes three ways and counts the work.

![Rewriting took 5,000 awaited calls and moved 64,000,000 bytes. keepExistingData took 4,000 calls and 32,032,000 bytes. The sync handle took 1 call and 64,000 bytes](../images/origin-private-file-system/append-cost.png)

*Same final file. The offset write moves a thousand times fewer bytes.*

> **Golden Rule**
> 
> Use the async path for whole files the page reads or replaces. Use a sync handle in a worker for a file you change a few bytes at a time.

---

## 6. Where OPFS Earns Its Place

OPFS fits when the data is one big file or many files and the app owns all of them.

| Use | What Lives in OPFS | Why It Fits |
|---|---|---|
| SQLite in WebAssembly | One database file and its journal | Pages are read and written at offsets |
| Offline lectures and podcasts | Video and audio files | Downloads stream to disk and play through a blob URL |
| Photo and document editors | The working file and autosaves | Saves need no prompt and survive a reload |
| Large uploads | Chunks staged before sending | A crash resumes from the last chunk |
| Game and map caches | Thousands of asset or tile files | Folders by zoom level keep lookups simple |

The official SQLite WASM build can keep its database in OPFS. Its `opfs-sahpool` option holds sync handles in a worker and serves one tab at a time with no special headers. The plain `opfs` option can share between tabs but needs the COOP and COEP headers.

Caching media takes a few lines. `pipeTo` closes the writable when the download ends so the file commits by itself.

```js
const videos = await root.getDirectoryHandle("videos", { create: true });
const target = await videos.getFileHandle("week-3.mp4", { create: true });

const res = await fetch("/lectures/week-3.mp4");
await res.body.pipeTo(await target.createWritable());

player.src = URL.createObjectURL(await target.getFile());
```

---

## 7. Choosing OPFS, IndexedDB or the Cache API

**Cookies vs localStorage vs IndexedDB vs Cache API** compared the main stores. Here is where OPFS sits beside the two big ones.

| Question | OPFS | IndexedDB | Cache API |
|---|---|---|---|
| Shape of data | Files and folders of bytes | Structured records | HTTP responses |
| Find data by | Name inside a folder | Key and index and range | Request URL |
| Change part of it | Any byte offset | Whole record | Whole response |
| Many small writes | Fast with a sync handle | Batched in transactions | Not meant for it |
| Service worker | Async path only | Full access | Built for it |
| Pick it for | SQLite and media and editor files | App data and outboxes | App shell and offline pages |

Most offline apps use all three side by side.

---

## 8. Limits and Gotchas

OPFS stays simple until a second tab or a killed tab gets involved.

- **One sync handle per file.** A second open throws NoModificationAllowedError until the first closes. Wrap the open in `navigator.locks.request` as **Cross Tab State Sync** showed so other tabs wait.
- **Close or lose it.** A writable that never reaches `close()` is dropped when the tab dies.
- **Release the handle.** An open sync handle blocks other tabs and `createWritable()` as well. Close it in a finally block.
- **Shared quota.** OPFS bytes count toward the origin quota and get cleared with the rest of the site's data.
- **Hidden from the user.** Nobody can open these files directly. Offer an Export button that downloads a copy.
- **Uneven support.** Some older Safari versions had the sync handle but no `createWritable()`. Private windows may give a tiny quota or refuse access.
- **Chromium extras.** Only Chromium accepts a `mode` option for shared read only handles. Design for one writer.

![Opening the file directly gives tab B NoModificationAllowedError. With a Web Lock tab B waits until tab A closes its handle](../images/origin-private-file-system/lock.png)

*A named lock turns an error into a short wait.*

Feature detect each piece and hold the lock for the whole life of the handle.

```js
const hasOpfs = typeof navigator.storage?.getDirectory === "function";
const hasSyncHandle = "createSyncAccessHandle" in FileSystemFileHandle.prototype;

navigator.locks.request("survey-db", async () => {
  const handle = await dbFile.createSyncAccessHandle();
  try {
    await serveQueriesUntilIdle(handle);
  } finally {
    handle.close();
  }
});
```

Run the second check inside the worker since the page lacks that method.

---

## 9. A Real Story: The Photos That Never Closed

Kalaburagi in north Karnataka grows much of the state's toor dal. When rain fails insurers want every damaged plot checked before paying a claim.

A crop survey startup there sends surveyors out with ₹8,000 Android phones and an offline web app. Founder Shivakumar Hosamani's first version kept a register of 140,000 survey numbers in SQLite compiled to WebAssembly. After each form it exported the whole 48 MB database into IndexedDB as one Blob. Every save froze the phone for about 4 seconds.

Frontend developer Sunanda Malipatil moved the database and photos into OPFS. Saves dropped to about 20 ms and two bugs arrived.

Her photo helper waited for a GPS fix before calling `close()`. In the fields that took minutes. Surveyors locked their phones and moved on and the browser killed the tab. Surveyor Mallamma Biradar lost 37 photos in one afternoon.

Others reopened the app from a WhatsApp link. That second tab sat on its opening screen because the first tab's worker still held the database file.

> 💡 **Step by Step**
> 
> - The database ran in a dedicated worker through `opfs-sahpool` so a save wrote only the changed pages.
> - Photos were closed right after the last write and the GPS stamp went into a database row later.
> - A Saved tick appeared only after `close()` resolved.
> - The worker took a lock named survey db before opening the file. A second tab showed a message and waited.
> - Phones without sync handles fell back to IndexedDB with a smaller register for one taluk.
> - An Export button read the day's file with `getFile()` and downloaded it for the supervisor.

![Saves fell from 4 seconds to 20 ms. Photos stopped going missing. A second tab waits and an Export button gives a copy](../images/origin-private-file-system/story.png)

*Same phones and same fields with the file rules followed.*

No photo went missing for the rest of the season.

---

## 10. Model the Rules in JavaScript

Node has no OPFS and these demos use no packages. So this one builds a tiny in memory model of folders and files and a sync handle. It models the rules and is not the real browser API. You need Node.js 18 or newer.

```js
class ModelError extends Error {
  constructor(name, message) {
    super(message);
    this.name = name;
  }
}

const enc = new TextEncoder();
const dec = new TextDecoder();
const stats = { awaits: 0, syncCalls: 0, moved: 0 };
const resetStats = () => Object.assign(stats, { awaits: 0, syncCalls: 0, moved: 0 });
const tick = async () => {
  stats.awaits += 1;
  await null;
};
const fmt = (n) => n.toLocaleString("en-US");
const toBytes = (data) => (typeof data === "string" ? enc.encode(data) : data);

function grow(bytes, size) {
  if (bytes.length >= size) return bytes;
  const next = new Uint8Array(size);
  next.set(bytes);
  return next;
}

class ModelFile {
  bytes = new Uint8Array(0);
  syncHandle = null;
  writers = 0;
}

const origins = new Map();
const openWritables = new Set();

class ModelWritable {
  constructor(file, keepExistingData) {
    this.file = file;
    this.swap = keepExistingData ? file.bytes.slice() : new Uint8Array(0);
    if (keepExistingData) stats.moved += file.bytes.length;
    this.position = 0;
    file.writers += 1;
    openWritables.add(this);
  }

  async write(data) {
    await tick();
    const chunk = toBytes(data);
    this.swap = grow(this.swap, this.position + chunk.length);
    this.swap.set(chunk, this.position);
    this.position += chunk.length;
    stats.moved += chunk.length;
  }

  async seek(position) {
    await tick();
    this.position = position;
  }

  async close() {
    await tick();
    this.file.bytes = this.swap;
    this.file.writers -= 1;
    openWritables.delete(this);
  }
}

class ModelSyncHandle {
  cursor = 0;
  open = true;

  constructor(file) {
    this.file = file;
    file.syncHandle = this;
  }

  check() {
    if (!this.open) throw new ModelError("InvalidStateError", "the handle is closed");
    stats.syncCalls += 1;
  }

  read(buffer, { at = this.cursor } = {}) {
    this.check();
    const part = this.file.bytes.subarray(at, at + buffer.length);
    buffer.set(part);
    this.cursor = at + part.length;
    return part.length;
  }

  write(buffer, { at = this.cursor } = {}) {
    this.check();
    if (!(buffer instanceof Uint8Array)) throw new TypeError("write takes bytes and not a string");
    this.file.bytes = grow(this.file.bytes, at + buffer.length);
    this.file.bytes.set(buffer, at);
    this.cursor = at + buffer.length;
    stats.moved += buffer.length;
    return buffer.length;
  }

  truncate(size) {
    this.check();
    this.file.bytes = size <= this.file.bytes.length ? this.file.bytes.slice(0, size) : grow(this.file.bytes, size);
    this.cursor = Math.min(this.cursor, size);
  }

  getSize() {
    this.check();
    return this.file.bytes.length;
  }

  flush() {
    this.check();
    this.file.flushedSize = this.file.bytes.length;
  }

  close() {
    this.open = false;
    this.file.syncHandle = null;
  }
}

class PageFileHandle {
  kind = "file";

  constructor(name, file) {
    this.name = name;
    this.file = file;
  }

  async getFile() {
    await tick();
    const bytes = this.file.bytes.slice();
    const read = async () => {
      await tick();
      stats.moved += bytes.length;
      return bytes;
    };
    return { name: this.name, size: bytes.length, arrayBuffer: read, text: async () => dec.decode(await read()) };
  }

  async createWritable({ keepExistingData = false } = {}) {
    await tick();
    if (this.file.syncHandle) throw new ModelError("NoModificationAllowedError", "a sync handle holds this file");
    return new ModelWritable(this.file, keepExistingData);
  }
}

class WorkerFileHandle extends PageFileHandle {
  async createSyncAccessHandle() {
    await tick();
    if (this.file.syncHandle || this.file.writers > 0) {
      throw new ModelError("NoModificationAllowedError", "another handle holds this file");
    }
    return new ModelSyncHandle(this.file);
  }
}

class ModelDirectoryHandle {
  kind = "directory";

  constructor(name, node, context) {
    Object.assign(this, { name, node, context });
  }

  lookup(name, kind, create) {
    let node = this.node.children.get(name);
    if (!node) {
      if (!create) throw new ModelError("NotFoundError", `${name} does not exist`);
      node = kind === "directory" ? { kind, children: new Map() } : { kind, file: new ModelFile() };
      this.node.children.set(name, node);
    }
    if (node.kind !== kind) throw new ModelError("TypeMismatchError", `${name} is a ${node.kind}`);
    return node;
  }

  async getDirectoryHandle(name, { create = false } = {}) {
    await tick();
    return new ModelDirectoryHandle(name, this.lookup(name, "directory", create), this.context);
  }

  async getFileHandle(name, { create = false } = {}) {
    await tick();
    const Handle = this.context === "worker" ? WorkerFileHandle : PageFileHandle;
    return new Handle(name, this.lookup(name, "file", create).file);
  }

  async *entries() {
    for (const [name, node] of this.node.children) {
      yield [name, node.kind === "directory" ? new ModelDirectoryHandle(name, node, this.context) : new PageFileHandle(name, node.file)];
    }
  }
}

const storageFor = (origin, context) => ({
  async getDirectory() {
    await tick();
    if (!origins.has(origin)) origins.set(origin, { kind: "directory", children: new Map() });
    return new ModelDirectoryHandle("", origins.get(origin), context);
  },
});

function closeTab() {
  let dropped = 0;
  for (const writable of openWritables) {
    dropped += writable.swap.length;
    writable.file.writers -= 1;
  }
  const count = openWritables.size;
  openWritables.clear();
  return { count, dropped };
}

const lockQueues = new Map();
function requestLock(name, task) {
  const previous = lockQueues.get(name) ?? Promise.resolve();
  const run = previous.then(task);
  lockQueues.set(name, run.catch(() => {}));
  return run;
}

async function printTree(dir, indent = "  ") {
  for await (const [name, handle] of dir.entries()) {
    if (handle.kind === "directory") {
      console.log(`${indent}${name}/`);
      await printTree(handle, `${indent}  `);
    } else {
      console.log(`${indent}${name} ${(await handle.getFile()).size} bytes`);
    }
  }
}

const SITE = "https://survey.example";
const OTHER = "https://maps.example";
const tryIt = async (label, job) => {
  try {
    await job();
    console.log(`  ${label}: ok`);
  } catch (err) {
    console.log(`  ${label}: ${err.name}`);
  }
};

console.log("Part 1: one private tree for each origin");
const pageRoot = await storageFor(SITE, "page").getDirectory();
const db = await pageRoot.getDirectoryHandle("db", { create: true });
const photos = await pageRoot.getDirectoryHandle("photos", { create: true });
await db.getFileHandle("survey.sqlite3", { create: true });
const photoHandle = await photos.getFileHandle("plot-0118.jpg", { create: true });
await printTree(pageRoot);
const otherRoot = await storageFor(OTHER, "page").getDirectory();
let otherCount = 0;
for await (const entry of otherRoot.entries()) otherCount += 1;
console.log(`  ${OTHER} sees ${otherCount} entries`);
await tryIt("getFileHandle for a missing file", () => photos.getFileHandle("plot-0119.jpg"));
await tryIt("getFileHandle on the db folder", () => pageRoot.getFileHandle("db"));

console.log("\nPart 2: a writable only counts after close");
const first = await photoHandle.createWritable();
await first.write("JPEG bytes for plot 118 taken at 10:42");
console.log(`  before close the file holds ${(await photoHandle.getFile()).size} bytes`);
await first.close();
console.log(`  after close the file holds ${(await photoHandle.getFile()).size} bytes`);
const second = await photoHandle.createWritable();
await second.write("JPEG bytes for plot 118 retaken at 10:44 in better light");
const lost = closeTab();
console.log(`  tab closed with ${lost.count} open writable and ${lost.dropped} bytes dropped`);
console.log(`  the file still reads: ${await (await photoHandle.getFile()).text()}`);

console.log("\nPart 3: a sync handle reads and writes at byte offsets");
const workerRoot = await storageFor(SITE, "worker").getDirectory();
console.log(`  page handle has createSyncAccessHandle: ${"createSyncAccessHandle" in photoHandle}`);
const logHandle = await workerRoot.getFileHandle("plots.log", { create: true });
console.log(`  worker handle has createSyncAccessHandle: ${"createSyncAccessHandle" in logHandle}`);
const HEADER = 8;
const ROW = 16;
const row = (plot, loss) => enc.encode(`P${String(plot).padStart(5, "0")} loss ${String(loss).padStart(2, "0")}%\n`);
const header = (count) => enc.encode(`SURV${String(count).padStart(4, "0")}`);
const log = await logHandle.createSyncAccessHandle();
log.write(header(0), { at: 0 });
const plots = [
  [118, 40],
  [119, 35],
  [120, 60],
  [121, 15],
];
plots.forEach(([plot, loss], i) => {
  log.write(row(plot, loss), { at: HEADER + i * ROW });
  log.write(header(i + 1), { at: 0 });
});
console.log(`  wrote ${plots.length} rows and the size is ${log.getSize()} bytes`);
const buffer = new Uint8Array(ROW);
log.read(buffer, { at: HEADER + 2 * ROW });
console.log(`  read row 3 at offset ${HEADER + 2 * ROW}: ${dec.decode(buffer).trim()}`);
log.write(row(120, 55), { at: HEADER + 2 * ROW });
log.read(buffer, { at: HEADER + 2 * ROW });
console.log(`  fixed row 3 in place: ${dec.decode(buffer).trim()}`);
log.truncate(HEADER + 3 * ROW);
log.write(header(3), { at: 0 });
log.flush();
const head = new Uint8Array(HEADER);
log.read(head, { at: 0 });
console.log(`  truncated the last row: size ${log.getSize()} bytes and header ${dec.decode(head)}`);

console.log("\nPart 4: one sync handle per file");
const tabB = await workerRoot.getFileHandle("plots.log");
await tryIt("tab B createSyncAccessHandle while tab A holds it", () => tabB.createSyncAccessHandle());
const pageLog = await pageRoot.getFileHandle("plots.log");
await tryIt("page createWritable while tab A holds it", () => pageLog.createWritable());
log.close();
console.log("  tab A closed its handle");
await tryIt("tab B createSyncAccessHandle again", async () => (await tabB.createSyncAccessHandle()).close());
const order = [];
const tabJob = (tab, plot) => async () => {
  order.push(`${tab} got the lock`);
  const handle = await (await workerRoot.getFileHandle("plots.log")).createSyncAccessHandle();
  const size = handle.getSize();
  handle.write(row(plot, 20), { at: size });
  handle.flush();
  order.push(`${tab} appended at offset ${size}`);
  handle.close();
};
order.push("tab A asks for survey-db");
const jobA = requestLock("survey-db", tabJob("tab A", 122));
order.push("tab B asks for survey-db");
const jobB = requestLock("survey-db", tabJob("tab B", 123));
await Promise.all([jobA, jobB]);
order.forEach((line) => console.log(`  ${line}`));

console.log("\nPart 5: append 1000 records of 64 bytes three ways");
const RECORDS = 1000;
const record = (i) => `entry ${i}`.padEnd(63, ".") + "\n";
const results = [];

const fileA = await workerRoot.getFileHandle("rewrite.log", { create: true });
resetStats();
for (let i = 0; i < RECORDS; i++) {
  const old = await (await fileA.getFile()).arrayBuffer();
  const writable = await fileA.createWritable();
  await writable.write(new Uint8Array([...old, ...enc.encode(record(i))]));
  await writable.close();
}
results.push(["rewrite the whole file", { ...stats }, fileA.file.bytes]);

const fileB = await workerRoot.getFileHandle("keep.log", { create: true });
resetStats();
let sizeB = 0;
for (let i = 0; i < RECORDS; i++) {
  const writable = await fileB.createWritable({ keepExistingData: true });
  await writable.seek(sizeB);
  await writable.write(record(i));
  await writable.close();
  sizeB += 64;
}
results.push(["keepExistingData and seek", { ...stats }, fileB.file.bytes]);

const offsetHandle = await workerRoot.getFileHandle("offset.log", { create: true });
resetStats();
const fileC = await offsetHandle.createSyncAccessHandle();
for (let i = 0; i < RECORDS; i++) {
  fileC.write(enc.encode(record(i)), { at: fileC.getSize() });
  if ((i + 1) % 100 === 0) fileC.flush();
}
results.push(["sync handle at an offset", { ...stats }, fileC.file.bytes]);
fileC.close();

for (const [label, s] of results) {
  console.log(`  ${label.padEnd(26)} awaits ${fmt(s.awaits).padStart(5)}  sync calls ${fmt(s.syncCalls).padStart(5)}  bytes moved ${fmt(s.moved).padStart(10)}`);
}
const same = results.every(([, , bytes]) => dec.decode(bytes) === dec.decode(results[0][2]));
console.log(`  all three files hold ${fmt(results[0][2].length)} bytes and match: ${same}`);
```

Save it as opfs_model.mjs and run `node opfs_model.mjs` in a terminal.

```plaintext
Part 1: one private tree for each origin
  db/
    survey.sqlite3 0 bytes
  photos/
    plot-0118.jpg 0 bytes
  https://maps.example sees 0 entries
  getFileHandle for a missing file: NotFoundError
  getFileHandle on the db folder: TypeMismatchError

Part 2: a writable only counts after close
  before close the file holds 0 bytes
  after close the file holds 38 bytes
  tab closed with 1 open writable and 56 bytes dropped
  the file still reads: JPEG bytes for plot 118 taken at 10:42

Part 3: a sync handle reads and writes at byte offsets
  page handle has createSyncAccessHandle: false
  worker handle has createSyncAccessHandle: true
  wrote 4 rows and the size is 72 bytes
  read row 3 at offset 40: P00120 loss 60%
  fixed row 3 in place: P00120 loss 55%
  truncated the last row: size 56 bytes and header SURV0003

Part 4: one sync handle per file
  tab B createSyncAccessHandle while tab A holds it: NoModificationAllowedError
  page createWritable while tab A holds it: NoModificationAllowedError
  tab A closed its handle
  tab B createSyncAccessHandle again: ok
  tab A asks for survey-db
  tab B asks for survey-db
  tab A got the lock
  tab A appended at offset 56
  tab B got the lock
  tab B appended at offset 72

Part 5: append 1000 records of 64 bytes three ways
  rewrite the whole file     awaits 5,000  sync calls     0  bytes moved 64,000,000
  keepExistingData and seek  awaits 4,000  sync calls     0  bytes moved 32,032,000
  sync handle at an offset   awaits     1  sync calls 2,010  bytes moved     64,000
  all three files hold 64,000 bytes and match: true
```

Here is what each part of the code does.

1. **ModelWritable.** Keeps a swap copy and moves it into the file only on close.
2. **ModelSyncHandle.** Reads and writes a byte array at offsets and holds the file until close.
3. **PageFileHandle and WorkerFileHandle.** Only the worker kind has `createSyncAccessHandle`.
4. **closeTab.** Drops every open writable as a killed tab would.
5. **requestLock.** A promise chain that runs one job per lock name in order.
6. **stats.** Counts calls and bytes moved and not time.

Part 2 is the Kalaburagi photo bug in miniature. In Part 4 tab B fails until tab A lets go and with the lock it simply waits.

Try changing RECORDS to 2000. The first two rows grow four times while the last row only doubles.

---

## 11. Common Mistakes

Each of these passes a quick test on a laptop.

- Awaiting other work between the last write and `close()`.
- Showing Saved before close resolves.
- Appending with `keepExistingData` on a big file again and again.
- Opening a sync handle with no lock and freezing the second tab.
- Leaving a sync handle open after an error.
- Calling `createSyncAccessHandle()` on the main thread.

---

## 12. Interview Questions

These questions check whether you can place OPFS in a design.

| Question | Short Answer |
|---|---|
| What is OPFS? | Private files for each origin inside browser storage. No prompt and the user cannot see them. |
| How is it different from showOpenFilePicker? | The picker opens real user files after a prompt. OPFS holds the site's own files. |
| Why must you close a writable? | Writes go to a hidden copy that replaces the file only on close. |
| Why is a sync handle faster? | No promise per call and writes land in place at an offset. |
| Where can you create one? | Only in a dedicated worker. |
| Two tabs open the same SQLite file. What happens? | The second open throws NoModificationAllowedError. A Web Lock makes it wait. |
| OPFS or IndexedDB for an outbox of orders? | IndexedDB because keyed records and transactions fit it better. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- OPFS gives each origin private files with no prompt.
- `getDirectory()` opens the root and handles open folders and files.
- The page reads with `getFile()` and writes with `createWritable()`.
- Nothing counts until close resolves.
- A sync handle in a worker reads and writes at byte offsets.
- Only one sync handle can hold a file so use a lock across tabs.
- Pick OPFS for big files and IndexedDB for records and the Cache API for responses.
- Feature detect each method and offer an export.

The next lesson **Storage Quotas and Eviction** explains how much space all of this gets and when the browser takes it back.
