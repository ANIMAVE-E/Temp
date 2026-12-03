# Bulk APIs

*API Design › Advanced API Concepts*

Source: https://algorithmxlr8.io/api-design/bulk-apis

Most APIs start with endpoints that handle one record per call. Then a seller wants to upload 9,000 products from a spreadsheet. Calling a single item endpoint 9,000 times is slow and fragile for both sides. A **bulk API** accepts many items in one request and answers with a separate outcome for each one.

![A phone app with 1,200 new stones sends 3 requests of up to 500 items. The API checks every item on its own and writes the good ones with one INSERT per request. Each answer is matched by its ref](../images/bulk-apis/overview.png)

*Few requests in and one answer per item out.*

This lesson covers why bulk endpoints exist and their two shapes. It compares all or nothing with partial success and designs the 207 reply. Then come limits and idempotency and ordering and fast writes. A story from Palanpur shows a repricing that stopped halfway.

---

## 1. Understanding the Words

These terms come up whenever one request carries many records.

- **Bulk API:** An endpoint that takes many items in one request.
- **Index:** The position of an item in the request array.
- **Client reference:** An id the client gives each item such as its stock number.
- **Partial success:** Good items are saved and bad ones are reported.
- **207 Multi-Status:** A WebDAV status saying the body holds a status for each part.
- **Chunk:** A slice of a big batch written in its own transaction.

> 💡 **Think of It Like This**
> 
> A school registering 240 students for the board exam does not send each child to the district office. The clerk carries one bundle with a covering sheet that numbers every form beside the admission number.
> 
> The office checks each form alone. Most get a registration number and a few come back marked photo missing. The good forms are kept anyway. The counter takes 100 forms a bundle and the school's letter number stops a photocopy being entered twice. A college with 6,000 students leaves boxes at the back office for later.
> 
> **The bundle is a bulk request and the form and admission numbers are the index and client reference. Keeping the good forms is partial success. The 100 form cap is the batch limit and the letter number is the idempotency key. The back office is an import job.**

---

## 2. Why Bulk Endpoints Exist

Every request pays a fixed price before any real work starts. A bulk endpoint pays it once for hundreds of items.

Take a seller repricing 9,000 products from a phone on 4G. Each call costs a round trip of about 400 ms plus a token check and a log line and a commit.

| Cost | One Call per Product | Batches of 500 |
|---|---|---|
| Requests | 9,000 | 18 |
| Phone round trips at 400 ms | About 60 minutes | About 7 seconds |
| At 10 requests a second | 15 minutes at best | Under 2 seconds |
| Database commits | 9,000 | 18 |
| Network drops at item 5,000 | Half changed with no trace | One batch to resend |

Firing 50 calls at once over HTTP/2 hides some waiting but still pays auth and a commit per item. Build a bulk endpoint when clients really move many records such as imports and syncs.

---

## 3. Two Shapes of a Bulk Endpoint

Most bulk APIs work on one resource or wrap any calls.

**A resource batch** sends an array of one type to a route made for it.

```plaintext
POST /products/batch HTTP/1.1
Authorization: Bearer key-u09
Idempotency-Key: reprice-u09-0417-a
Content-Type: application/json

{
  "items": [
    { "ref": "ST-2001", "carat": 0.50, "colour": "F", "clarity": "VS1", "price": 96000 },
    { "ref": "ST-2002", "carat": 0.42, "colour": "G", "clarity": "VS2", "price": 81000 }
  ]
}
```

| Action | Route | Each Item Holds |
|---|---|---|
| Create | POST /products/batch | The full product and the client's ref |
| Update | PATCH /products/batch | An id and only the changed fields |
| Delete | POST /products/batch-delete | An id. Some proxies drop a DELETE body |
| Google style | POST /products:batchCreate | A custom method named after the action |

**A generic batch endpoint** wraps ordinary calls in one envelope. Microsoft Graph takes up to 20 JSON calls at `POST /v1.0/$batch`. Google APIs take `multipart/mixed` where each part is a whole HTTP request.

```json
{
  "requests": [
    { "id": "1", "method": "POST", "url": "/me/todo/lists/tl_9/tasks",
      "headers": { "Content-Type": "application/json" },
      "body": { "title": "Send stones to the lab" } },
    { "id": "2", "method": "GET", "url": "/me/todo/lists/tl_9/tasks", "dependsOn": ["1"] }
  ]
}
```

- **Resource Batch**: One type and one action. Easy to validate and write with one statement.
- **Generic Batch**: Any mix of calls. Fewer round trips but each inner call still runs alone.

---

## 4. All or Nothing or Partial Success

The biggest choice is what happens when one item out of 500 is bad.

| Point | All or Nothing | Partial Success |
|---|---|---|
| One bad item | Nothing saved and every bad item listed | Good items saved and bad ones reported |
| Top status | 422 or 409 | 207 or 200 |
| Client retry | Fix and resend everything | Resend only the failures |
| Fits | Lines of one order or a stock transfer | Listings and contact imports and price changes |

Ask whether one item means anything alone. Half an order is wrong but one stone's new price is fine. An all or nothing reply points at every bad field.

```plaintext
HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "title": "No items were saved",
  "errors": [
    { "pointer": "/items/1/price", "code": "PRICE_INVALID" },
    { "pointer": "/items/2/clarity", "code": "CLARITY_UNKNOWN" }
  ]
}
```

Salesforce lets the client pick with an `allOrNone` flag. If you offer one say which mode applies when it is missing.

> **Golden Rule**
> 
> Decide the mode per endpoint and write it in the docs. A client should never guess whether item 3 failing undid items 1 and 2.

---

## 5. Designing the Partial Success Reply

The reply must say what happened to each item and let the client match it to what it sent.

```json
{
  "summary": { "total": 4, "succeeded": 2, "failed": 2 },
  "results": [
    { "index": 0, "ref": "ST-2001", "status": 201, "id": 3601 },
    { "index": 1, "ref": "ST-2002", "status": 422, "error": { "code": "PRICE_INVALID", "field": "price" } },
    { "index": 2, "ref": "ST-0005", "status": 409, "error": { "code": "ALREADY_LISTED", "id": 2405 } },
    { "index": 3, "ref": "ST-2004", "status": 201, "id": 3602 }
  ]
}
```

- **Top status.** 200 when all passed and 207 when any failed. Always 200 also works if documented.
- **Index and ref.** Answers keep item order plus the client's ref. Microsoft Graph may reorder answers so clients match on id.
- **Own status.** Each answer has the status it would get alone plus an id or an error.
- **Summary first.** Elasticsearch tops its bulk reply with `"errors": true` for this reason.

Keep request failures and item failures apart.

![Request checks on the token and limits and key and item budget refuse the batch. Item checks on fields and repeated refs and ownership mark one item](../images/bulk-apis/levels.png)

*Two levels of checks with two kinds of answer.*

Validate every item before writing any. A 207 is still 2xx and many HTTP libraries treat it as plain success so clients must read the failed count.

---

## 6. Limits on Batch Size

Without a cap one request can hold a million items and tie up the database for minutes.

- **Items.** Such as 500. Microsoft Graph allows 20 calls.
- **Bytes.** Such as 1 MB.
- **Time.** Finish well inside the gateway timeout of 30 or 60 seconds.
- **Parameters.** PostgreSQL allows 65,535 per statement.

```plaintext
HTTP/1.1 413 Content Too Large
Content-Type: application/json

{"code":"BATCH_TOO_LARGE","maxItems":500,"received":501}
```

Name the limits in the docs and in the error so clients can split work on their own.

---

## 7. Idempotency for a Batch

A phone that loses the reply will send the batch again. Two safety nets stop duplicates.

- **One key for the batch.** A repeat with the same `Idempotency-Key` gets the saved reply plus `Idempotent-Replayed: true` as Stripe does.
- **An id per item.** A UNIQUE rule on owner and ref blocks a second copy. A saved ref gets 409 with its id.

```sql
CREATE UNIQUE INDEX products_unit_ref ON products (unit_id, ref);

INSERT INTO products (unit_id, ref, carat, colour, clarity, price)
VALUES ($1, $2, $3, $4, $5, $6), ($1, $7, $8, $9, $10, $11)
ON CONFLICT (unit_id, ref) DO NOTHING
RETURNING id, ref;
```

Clients often resend only the failures under a new key or resend everything after an app restart. The batch key misses those and the ref catches them.

---

## 8. Order and Dependencies Between Items

Clients assume items run in the order sent. Say whether they really run that way.

- Process items in array order. Parallel work may apply two changes to one record in any order.
- Reject a ref that appears twice in one batch.
- Avoid items that need an earlier result. Microsoft Graph uses `dependsOn` and answers 424 Failed Dependency when a needed call fails.
- Linked items usually belong in an all or nothing batch.

---

## 9. Writing the Batch to the Database

A bulk endpoint that loops over single inserts moves the waste into the database.

| Approach for 1,200 Rows | Statements | Commits |
|---|---|---|
| Loop where each INSERT commits alone | 1,200 | 1,200 |
| Loop inside one transaction | 1,200 | 1 |
| Multi row INSERT for every 500 rows | 3 | 3 |
| COPY from a file | 1 | 1 |

Each commit waits for the disk and each statement to a remote PostgreSQL is a network trip. Arrays passed through `unnest` stay below the parameter cap and `COPY FROM STDIN` is fastest for big files.

![12,000 new stones split into 24 chunks of 500. Chunk 7 hits a lock timeout and alone rolls back and retries while the others commit](../images/bulk-apis/chunks.png)

*Small transactions keep one failure small.*

Write huge batches in chunks of a few hundred to a few thousand rows so locks stay short. One statement fails as a whole so validate in code and find existing refs with one SELECT first. Let `ON CONFLICT` absorb clashes that race in.

---

## 10. Authorization and Rate Limits per Item

A batch of 500 is 500 permission checks and 500 units of work.

Scope every write to the caller. This update touches only rows the unit owns. Any id that does not come back gets 404 in its own answer whether it is missing or belongs to another unit.

```sql
UPDATE products AS p
SET price = v.price
FROM unnest($2::bigint[], $3::int[]) AS v(id, price)
WHERE p.id = v.id AND p.unit_id = $1
RETURNING p.id;
```

Never check only the first id and check the action per item since staff may reprice but not delete stones.

Charge the rate limiter by items. A limit of 100 requests a minute would let 100 batches of 500 write 50,000 rows. Count a batch of 500 as 500 and refuse one that does not fit with 429 rather than running half of it.

---

## 11. Very Large Imports Become Jobs

A catalogue of 2 lakh products should not hang on one open connection.

![A CSV of 2 lakh rows gets 202 Accepted and a Location for imp_42. A worker writes chunks of 1,000 while GET shows progress until failed rows are listed](../images/bulk-apis/import.png)

*The request ends at once and the work carries on.*

Return 202 with a status URL that shows counts and later lists each failed row with its reason. How clients wait for a job comes later in this module.

```json
{ "id": "imp_42", "status": "running", "rows": 200000, "done": 75000, "failed": 31 }
```

---

## 12. A Real Story: The Friday Repricing That Stopped Halfway

Palanpur in Banaskantha district of north Gujarat gave India many of its best known diamond trading families. Small polishing units still work in its lanes.

A startup there runs a marketplace where about 380 units list loose diamonds for 2,600 jewellers. Each stone is one product with a certificate and a price. Founder Nayana Jhaveri grew up sorting stones in her father's office and developer Vatsal Parikh built the API.

Units reprice their stock every Friday night when the trade price list changes. The app called `PATCH /products/:id` once per stone. A unit with 9,000 stones made 9,000 calls and a shared 4G hotspot needed an hour.

One Friday in April before Akshaya Tritiya the list rose 4 percent. Phones at 61 units lost signal partway and the app never said where it stopped. On Saturday jewellers bought 140 stones at the old price and the units lost about ₹6.7 lakh. Uploads retried after timeouts had also listed 318 stones twice.

> 💡 **Step by Step**
> 
> - Vatsal added create and update batch routes for up to 500 items that answered 207 with a status per stone.
> - Every stone carried the unit's stock number as its ref under a UNIQUE rule.
> - Batches sent an Idempotency-Key and the app resent only failed stones.
> - Each batch became one statement in a transaction scoped to the calling unit.
> - The limiter allowed 20,000 items a minute per unit.
> - Stock files above 5,000 stones went to an import job.

![Before a repricing took 9,000 calls and an hour and a lost signal left half the stock at old prices. After it took 18 batches in about 20 seconds and refs stopped duplicates](../images/bulk-apis/story.png)

*Same phones and same networks with far fewer trips.*

In May every unit repriced in under a minute and no stone has been listed twice since.

---

## 13. Build a Bulk Product API in Node.js

This demo counts requests and INSERT statements and commits for a bulk stone endpoint and turns them into time with fixed fake costs.

The code needs Node.js 22.13 or newer because it uses the built in `node:sqlite` module. It uses no packages. Some versions print an experimental warning that is safe to ignore.

```js
import http from "node:http";
import { createHash } from "node:crypto";
import { DatabaseSync } from "node:sqlite";

const MAX_ITEMS = 500;
const MAX_BYTES = 1024 * 1024;
const COLOURS = ["D", "E", "F", "G", "H", "I", "J", "K"];
const CLARITIES = ["IF", "VVS1", "VVS2", "VS1", "VS2", "SI1", "SI2"];
const KEYS = {
  "key-u07": { unit: "U07", itemsPerMinute: 5000 },
  "key-u08": { unit: "U08", itemsPerMinute: 5000 },
  "key-u09": { unit: "U09", itemsPerMinute: 5000 },
  "key-u12": { unit: "U12", itemsPerMinute: 1000 },
};

const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE products (
  id INTEGER PRIMARY KEY,
  unit TEXT NOT NULL,
  ref TEXT NOT NULL,
  carat REAL NOT NULL,
  colour TEXT NOT NULL,
  clarity TEXT NOT NULL,
  price INTEGER NOT NULL,
  UNIQUE (unit, ref)
)`);

const stats = { requests: 0, inserts: 0, commits: 0 };
let inTransaction = false;
let insertMode = "each";

const write = (sql, params) => {
  stats.inserts++;
  if (!inTransaction) stats.commits++;
  return db.prepare(sql).all(...params);
};

const transaction = (work) => {
  db.exec("BEGIN");
  inTransaction = true;
  try {
    const out = work();
    db.exec("COMMIT");
    stats.commits++;
    return out;
  } catch (err) {
    db.exec("ROLLBACK");
    throw err;
  } finally {
    inTransaction = false;
  }
};

const INSERT = "INSERT INTO products (unit, ref, carat, colour, clarity, price) VALUES";
const CONFLICT = "ON CONFLICT (unit, ref) DO NOTHING RETURNING id, ref";
const values = (unit, it) => [unit, it.ref, it.carat, it.colour, it.clarity, it.price];

const insertEach = (unit, items) => items.flatMap((it) => write(`${INSERT} (?, ?, ?, ?, ?, ?) ${CONFLICT}`, values(unit, it)));

const insertMany = (unit, items) => {
  const rows = items.map(() => "(?, ?, ?, ?, ?, ?)").join(", ");
  return transaction(() => write(`${INSERT} ${rows} ${CONFLICT}`, items.flatMap((it) => values(unit, it))));
};

const validate = (item) => {
  if (typeof item?.ref !== "string" || !/^ST-\d{4}$/.test(item.ref)) return { code: "REF_INVALID", field: "ref" };
  if (typeof item.carat !== "number" || item.carat < 0.1 || item.carat > 10) return { code: "CARAT_OUT_OF_RANGE", field: "carat" };
  if (!COLOURS.includes(item.colour)) return { code: "COLOUR_UNKNOWN", field: "colour" };
  if (!CLARITIES.includes(item.clarity)) return { code: "CLARITY_UNKNOWN", field: "clarity" };
  if (!Number.isInteger(item.price) || item.price <= 0) return { code: "PRICE_INVALID", field: "price" };
  return null;
};

const createBatch = (unit, items) => {
  const results = items.map((item, index) => ({ index, ref: item?.ref ?? null }));
  const firstSeen = new Map();
  const ready = [];
  items.forEach((item, index) => {
    const bad = validate(item);
    if (bad) return Object.assign(results[index], { status: 422, error: bad });
    if (firstSeen.has(item.ref)) return Object.assign(results[index], { status: 422, error: { code: "DUPLICATE_IN_BATCH", sameAs: firstSeen.get(item.ref) } });
    firstSeen.set(item.ref, index);
    ready.push({ item, index });
  });
  const refs = ready.map((r) => r.item.ref);
  const marks = refs.map(() => "?").join(", ");
  const existing = new Map(refs.length ? db.prepare(`SELECT id, ref FROM products WHERE unit = ? AND ref IN (${marks})`).all(unit, ...refs).map((r) => [r.ref, r.id]) : []);
  const fresh = ready.filter((r) => !existing.has(r.item.ref));
  for (const r of ready) if (existing.has(r.item.ref)) Object.assign(results[r.index], { status: 409, error: { code: "ALREADY_LISTED", id: existing.get(r.item.ref) } });
  const freshItems = fresh.map((r) => r.item);
  const rows = freshItems.length === 0 ? [] : insertMode === "each" ? insertEach(unit, freshItems) : insertMany(unit, freshItems);
  const made = new Map(rows.map((r) => [r.ref, r.id]));
  for (const r of fresh) Object.assign(results[r.index], made.has(r.item.ref) ? { status: 201, id: made.get(r.item.ref) } : { status: 409, error: { code: "ALREADY_LISTED" } });
  const succeeded = results.filter((r) => r.status < 300).length;
  const summary = { total: items.length, succeeded, failed: items.length - succeeded };
  return { status: summary.failed === 0 ? 200 : 207, body: { summary, results } };
};

const used = new Map();
const charge = (caller, n) => {
  const now = used.get(caller.unit) ?? 0;
  if (now + n > caller.itemsPerMinute) return false;
  used.set(caller.unit, now + n);
  return true;
};
const left = (caller) => caller.itemsPerMinute - (used.get(caller.unit) ?? 0);

const replies = new Map();

const server = http.createServer(async (req, res) => {
  stats.requests++;
  const send = (status, body, headers = {}) => {
    res.writeHead(status, { "content-type": "application/json", ...headers });
    res.end(JSON.stringify(body));
  };
  const caller = KEYS[(req.headers.authorization ?? "").replace("Bearer ", "")];
  if (!caller) return send(401, { code: "UNAUTHENTICATED" });
  let size = 0;
  const chunks = [];
  for await (const chunk of req) {
    size += chunk.length;
    if (size <= MAX_BYTES) chunks.push(chunk);
  }
  if (size > MAX_BYTES) return send(413, { code: "BODY_TOO_LARGE", maxBytes: MAX_BYTES });
  const raw = Buffer.concat(chunks).toString();
  let body;
  try {
    body = JSON.parse(raw);
  } catch {
    return send(400, { code: "BAD_JSON" });
  }

  if (req.method === "POST" && req.url === "/products") {
    if (!charge(caller, 1)) return send(429, { code: "RATE_LIMITED" }, { "retry-after": "60" });
    const out = createBatch(caller.unit, [body]);
    const one = out.body.results[0];
    return send(one.status, one.error ?? { id: one.id });
  }

  if (req.method === "POST" && req.url === "/products/batch") {
    const items = body?.items;
    if (!Array.isArray(items) || items.length === 0) return send(400, { code: "ITEMS_REQUIRED" });
    if (items.length > MAX_ITEMS) return send(413, { code: "BATCH_TOO_LARGE", maxItems: MAX_ITEMS, received: items.length });
    const key = req.headers["idempotency-key"];
    const fingerprint = createHash("sha256").update(raw).digest("hex");
    const saved = key && replies.get(`${caller.unit}:${key}`);
    if (saved && saved.fingerprint !== fingerprint) return send(422, { code: "KEY_REUSED" });
    if (saved) return send(saved.status, saved.body, { "idempotent-replayed": "true" });
    if (!charge(caller, items.length)) return send(429, { code: "RATE_LIMITED", per: "item" }, { "retry-after": "60", "ratelimit-remaining": "0" });
    const out = createBatch(caller.unit, items);
    if (key) replies.set(`${caller.unit}:${key}`, { fingerprint, ...out });
    return send(out.status, out.body, { "ratelimit-remaining": String(left(caller)) });
  }

  send(404, { code: "NOT_FOUND" });
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const post = async (path, key, body, headers = {}) => {
  const res = await fetch(base + path, {
    method: "POST",
    headers: { authorization: `Bearer ${key}`, "content-type": "application/json", ...headers },
    body: JSON.stringify(body),
  });
  return { status: res.status, headers: res.headers, body: await res.json() };
};

const stone = (n) => ({
  ref: `ST-${String(n).padStart(4, "0")}`,
  carat: (30 + (n % 20) * 5) / 100,
  colour: COLOURS[n % 8],
  clarity: CLARITIES[n % 7],
  price: 40000 + (n % 50) * 1500,
});
const stones = (from, count) => Array.from({ length: count }, (_, i) => stone(from + i));
const rowsFor = (unit) => db.prepare("SELECT count(*) AS n FROM products WHERE unit = ?").get(unit).n;
const sendInChunks = async (key, items) => {
  for (let i = 0; i < items.length; i += MAX_ITEMS) await post("/products/batch", key, { items: items.slice(i, i + MAX_ITEMS) });
};

console.log("1. Listing 1200 stones three ways");
const measure = async (label, unit, work) => {
  Object.assign(stats, { requests: 0, inserts: 0, commits: 0 });
  await work();
  const ms = stats.requests * 400 + stats.inserts * 1 + stats.commits * 4;
  const n = (x) => String(x).padStart(4);
  console.log(`${label.padEnd(22)} requests ${n(stats.requests)}  inserts ${n(stats.inserts)}  commits ${n(stats.commits)}  rows ${rowsFor(unit)}  about ${(ms / 1000).toFixed(1)} s`);
};
const all = stones(1, 1200);
await measure("one call per stone", "U07", async () => {
  for (const s of all) await post("/products", "key-u07", s);
});
await measure("batch with a loop", "U08", () => sendInChunks("key-u08", all));
insertMode = "many";
await measure("batch with one INSERT", "U09", () => sendInChunks("key-u09", all));
console.log("costs used: 400 ms a phone round trip, 1 ms an INSERT, 4 ms a commit");

console.log("\n2. One batch with good and bad items");
const mixed = [
  { ref: "ST-2001", carat: 0.5, colour: "F", clarity: "VS1", price: 96000 },
  { ref: "ST-2002", carat: 0.42, colour: "G", clarity: "VS2" },
  { ref: "ST-2003", carat: 0.61, colour: "H", clarity: "SI3", price: 88000 },
  { ref: "ST-0005", carat: 0.55, colour: "F", clarity: "VVS1", price: 47500 },
  { ref: "ST-2001", carat: 0.5, colour: "F", clarity: "VS1", price: 96000 },
  { ref: "ST-2004", carat: 0.71, colour: "E", clarity: "VVS2", price: 142000 },
];
const first = await post("/products/batch", "key-u09", { items: mixed }, { "idempotency-key": "b-77" });
console.log(`HTTP ${first.status}  summary ${JSON.stringify(first.body.summary)}`);
for (const r of first.body.results) console.log(`  ${JSON.stringify(r)}`);

console.log("\n3. The phone lost the reply and sends the batch again");
const again = await post("/products/batch", "key-u09", { items: mixed }, { "idempotency-key": "b-77" });
console.log(`same key b-77   HTTP ${again.status}  replayed ${again.headers.get("idempotent-replayed")}  same body ${JSON.stringify(again.body) === JSON.stringify(first.body)}  rows for U09 ${rowsFor("U09")}`);
const retried = await post("/products/batch", "key-u09", { items: mixed }, { "idempotency-key": "b-78" });
console.log(`new key b-78    HTTP ${retried.status}  statuses ${retried.body.results.map((r) => r.status).join(" ")}  rows for U09 ${rowsFor("U09")}`);

console.log("\n4. Limits for unit U12 with 1000 items a minute");
const show = (label, r) => {
  const extra = r.status === 429 ? `retry after ${r.headers.get("retry-after")} s` : r.status < 300 ? `items left ${r.headers.get("ratelimit-remaining")}` : JSON.stringify(r.body);
  console.log(`${label.padEnd(26)} HTTP ${r.status}  ${extra}`);
};
show("501 items", await post("/products/batch", "key-u12", { items: stones(1, 501) }));
show("400 items with long notes", await post("/products/batch", "key-u12", { items: stones(1, 400).map((s) => ({ ...s, note: "x".repeat(3000) })) }));
show("500 items", await post("/products/batch", "key-u12", { items: stones(1, 500) }));
show("500 more items", await post("/products/batch", "key-u12", { items: stones(501, 500) }));
show("10 more items", await post("/products/batch", "key-u12", { items: stones(1001, 10) }));
console.log(`rows for U12 ${rowsFor("U12")}`);

server.closeAllConnections();
server.close();
```

Save the file as bulk.mjs and run `node bulk.mjs` in a terminal.

```plaintext
1. Listing 1200 stones three ways
one call per stone     requests 1200  inserts 1200  commits 1200  rows 1200  about 486.0 s
batch with a loop      requests    3  inserts 1200  commits 1200  rows 1200  about 7.2 s
batch with one INSERT  requests    3  inserts    3  commits    3  rows 1200  about 1.2 s
costs used: 400 ms a phone round trip, 1 ms an INSERT, 4 ms a commit

2. One batch with good and bad items
HTTP 207  summary {"total":6,"succeeded":2,"failed":4}
  {"index":0,"ref":"ST-2001","status":201,"id":3601}
  {"index":1,"ref":"ST-2002","status":422,"error":{"code":"PRICE_INVALID","field":"price"}}
  {"index":2,"ref":"ST-2003","status":422,"error":{"code":"CLARITY_UNKNOWN","field":"clarity"}}
  {"index":3,"ref":"ST-0005","status":409,"error":{"code":"ALREADY_LISTED","id":2405}}
  {"index":4,"ref":"ST-2001","status":422,"error":{"code":"DUPLICATE_IN_BATCH","sameAs":0}}
  {"index":5,"ref":"ST-2004","status":201,"id":3602}

3. The phone lost the reply and sends the batch again
same key b-77   HTTP 207  replayed true  same body true  rows for U09 1202
new key b-78    HTTP 207  statuses 409 422 422 409 422 409  rows for U09 1202

4. Limits for unit U12 with 1000 items a minute
501 items                  HTTP 413  {"code":"BATCH_TOO_LARGE","maxItems":500,"received":501}
400 items with long notes  HTTP 413  {"code":"BODY_TOO_LARGE","maxBytes":1048576}
500 items                  HTTP 200  items left 500
500 more items             HTTP 200  items left 0
10 more items              HTTP 429  retry after 60 s
rows for U12 1000
```

Here is what each part of the code does.

1. **write and transaction.** Count statements and commits. An INSERT outside a transaction commits alone.
2. **insertEach and insertMany.** One statement per stone against one for all.
3. **createBatch.** Validates items and finds listed refs with one SELECT. Then it writes and answers in item order.
4. **The batch route.** Checks bytes and item count and replays a known key and charges the limiter per item.

Notice that the batch with a loop still paid 1,200 commits. The mixed batch saved two stones and explained four failures by index and ref. A new key created nothing because those refs existed and U12 got 429 once the limiter counted 1,000 items.

Try these changes yourself.

1. Add a PATCH batch route that answers 404 for ids owned by another unit.
2. Add an atomic flag that rolls back everything when any item fails.
3. Raise MAX_ITEMS to 6,000 and write in chunks of 500.

---

## 14. Common Mistakes

These mistakes turn a bulk endpoint slow or unsafe.

- Looping over single INSERTs that each commit alone.
- A plain 200 with no item statuses when some failed.
- No cap on items or bytes.
- Checking ownership of the first id only.
- Counting a batch of 500 as one request.
- One giant transaction for a 50,000 row import.

---

## 15. Interview Questions

Bulk design shows up in rounds about imports and mobile sync.

| Question | Short Answer |
|---|---|
| Why not loop over the single endpoint? | Fewer round trips and one transaction per chunk. |
| What status when some items fail? | 207 or 200 with a status for each item. |
| How does a client match answers? | By the index and its own ref. |
| When is all or nothing right? | When items only make sense together. |
| How do you make a batch safe to retry? | One Idempotency-Key per batch and a unique ref per item. |
| How do you insert 10,000 rows fast? | Multi row INSERT or COPY in chunks. |
| How do you rate limit a batch? | Charge the limiter by item count. |
| What about a 2 lakh row import? | Return 202 with a status URL for a job. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Bulk endpoints pay request overhead once for many items.
- Pick all or nothing for linked items and partial success for independent ones.
- Return 200 or 207 with each item's index and ref and status.
- Cap items and bytes and answer 413 with the limits.
- Use one key per batch plus a unique ref per item.
- Write each chunk with one statement in its own transaction.
- Scope every item to the caller and charge the limiter per item.

The next lesson **Webhooks** shows how an API can call the client back when something happens instead of the client asking again and again.
