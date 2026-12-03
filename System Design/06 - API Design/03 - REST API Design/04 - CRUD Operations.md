# CRUD Operations

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/crud-operations

Almost every screen in an app creates or reads or changes or removes some data. Developers call these four actions **CRUD**. In a REST API each one maps onto a method and a URL. The mapping looks easy but its details decide whether clients can retry safely and whether two editors lose each other's work.

![The six CRUD endpoints for lots with the request and the success reply of each one](../images/crud-operations/overview.png)

*Six endpoints that any client can guess.*

This lesson designs every endpoint for one resource. You will choose between server and client ids and between two patch formats. You will compare soft and hard deletes and guard edits with version tags. A story from a cumin market in Unjha shows a lab report undoing a price rise before you run an API that does all of it.

---

## 1. Understanding the Words

These terms come up whenever a team designs endpoints for a resource.

- **CRUD:** Create and Read and Update and Delete as the four basic actions on stored data.
- **Client generated id:** An id such as a UUID that the client picks itself.
- **Soft delete:** The row stays with a deleted mark and the API hides it. A hard delete removes the row.
- **ETag and If-Match:** A tag that names the current version and a header that says write only if the tag still matches.
- **Lost update:** A save that quietly erases a change made after the saver read the data.

> 💡 **Think of It Like This**
> 
> Think about the front desk of a small town clinic. A new patient fills a form and gets a card with a file number. The doctor pulls one file by that number and the evening report lists every patient.
> 
> A fresh form replaces the front sheet while a changed phone number corrects one line. When a patient moves away the file goes to the archive room and not the shredder. Someone who shows an ABHA health number gets filed under that number. Each sheet carries a revision number and a change slip quoting an older one is handed back.
> 
> **The card is POST and 201 with Location. One file is GET on an item and the report is GET on the collection. A fresh form is PUT and a corrected line is PATCH. The shredder is a hard delete and the archive room is a soft one. An ABHA number is a client generated id. Each revision is an ETag and the returned slip is 412.**

---

## 2. The Full Set of Endpoints

The examples use lots from the story later on. A lot is a batch of cumin that a trader lists at a price per kg.

| Operation | Request | Body in the Reply | Status and Headers |
|---|---|---|---|
| Create | POST /lots | The new lot with its id | 201 with Location and ETag |
| Read one | GET /lots/{id} | The lot | 200 with ETag |
| Read many | GET /lots | An object with a list of lots | 200 |
| Replace | PUT /lots/{id} | The stored lot | 200 with the next ETag |
| Change part | PATCH /lots/{id} | The stored lot | 200 with the next ETag |
| Delete | DELETE /lots/{id} | No body | 204 |

Errors repeat too. Use 400 for broken JSON and 404 for an unknown id. Use 409 when a write clashes with stored data and 422 for an invalid field. The codes 412 and 415 and 428 come later.

> **Golden Rule**
> 
> Give every resource the same endpoints and codes and body shape. A developer who learns lots should guess traders and bookings.

Creating or changing hundreds of lots in one call needs a bulk endpoint with a result per item. The **Bulk APIs** lesson in Module 10 covers that.

---

## 3. Create With POST

POST goes to the collection because the new lot has no URL yet. The server picks the id and says where the lot lives.

```plaintext
POST /lots HTTP/1.1
Content-Type: application/json

{"grade":"A","quantityKg":2000,"pricePerKg":260,"note":"Machine cleaned"}

HTTP/1.1 201 Created
Location: /lots/lot_1001
ETag: "1"
Content-Type: application/json

{"id":"lot_1001","grade":"A","quantityKg":2000,"pricePerKg":260,"moisture":null,"note":"Machine cleaned"}
```

A good 201 carries a Location header and an ETag. Its body holds the full lot with every field the server filled in so the client needs no second GET. A POST that times out is risky to resend because each call makes another lot. Idempotency keys in Module 10 fix that and client ids offer another way.

---

## 4. Server Ids or Client Ids

Sometimes the client should choose the id. A field app that records lots offline and syncs later is the classic example.

![Server ids come from POST where a retry makes a second lot. Client ids come from PUT where a retry still leaves one lot](../images/crud-operations/ids.png)

*Who picks the id decides what a retry does.*

With a client id the create becomes a PUT to the item URL. The first call answers 201 and a repeat answers 200 with the same lot.

```plaintext
PUT /lots/0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30 HTTP/1.1
If-None-Match: *
Content-Type: application/json

{"grade":"B","quantityKg":1200,"pricePerKg":248}
```

- Accept only UUIDs and answer 400 for any other format.
- Send `If-None-Match: *` when a call must never overwrite. An existing id then gets 412.
- Check that the caller owns an existing id before replacing it.
- Prefer UUID version 7 for database keys because it sorts by time.

Server ids stay the usual choice for public APIs.

---

## 5. Read One and Read Many

Reads are the simplest calls and the most frequent.

```json
{
  "items": [
    { "id": "lot_1001", "grade": "A", "quantityKg": 2000, "pricePerKg": 260 },
    { "id": "lot_1002", "grade": "B", "quantityKg": 1200, "pricePerKg": 248 }
  ],
  "count": 2
}
```

- GET on an item returns the lot and its ETag. An unknown id gets 404.
- GET on the collection returns an object with an items list and never a bare array. The object can gain a cursor later.
- An empty list is 200 with no items and never 404.

Filters and sorting and pages belong to Module 6.

---

## 6. Replace With PUT

PUT sends the whole lot as the client wants it stored. The HTTP Methods lesson showed how a partial PUT wipes fields so here are the rules.

```plaintext
PUT /lots/lot_1001 HTTP/1.1
If-Match: "1"
Content-Type: application/json

{"grade":"A","quantityKg":1800,"pricePerKg":260,"moisture":null}

HTTP/1.1 200 OK
ETag: "2"

{"id":"lot_1001","grade":"A","quantityKg":1800,"pricePerKg":260,"moisture":null,"note":null}
```

- A missing required field gets 422 and never a silent blank.
- An optional field left out goes back to empty. The note above was cleared that way.
- Server owned fields such as id and version are ignored.
- The reply is 200 with the stored lot and its next ETag.

---

## 7. Partial Updates With PATCH

PATCH sends only the changes and two standard formats say how to apply them.

**JSON Merge Patch** from RFC 7396 looks like a small piece of the resource and uses `application/merge-patch+json`.

```json
{ "moisture": 7.5, "note": null }
```

- A field with a value replaces the stored one.
- Sending `null` clears a field.
- A field left out stays as it is.
- An array is replaced whole.

Merge Patch cannot store a real `null` or change one array item. **JSON Patch** from RFC 6902 can. Its body is a list of steps sent as `application/json-patch+json`.

```json
[
  { "op": "test", "path": "/pricePerKg", "value": 260 },
  { "op": "replace", "path": "/pricePerKg", "value": 288 }
]
```

The steps are add and remove and replace and move and copy and test. If one step fails the whole patch fails. Here the price changes only while it is still 260.

- **Merge Patch**: Looks like the resource so anyone can write it by hand. Fits edit forms. Cannot reach inside arrays.
- **JSON Patch**: A list of steps with paths. Can edit one array item and guard a change with a test step. Harder to read in logs.

Answer 415 with an `Accept-Patch` header for an unknown format. Many APIs treat plain `application/json` as a merge patch and that is fine when documented.

---

## 8. Delete and Soft Delete

DELETE on the item URL removes the lot from the API. What happens to the row is a separate choice.

Success is 204 with no body and a repeat gets 404. Some teams answer 204 again and either works if the docs pick one.

![A DELETE answers 404 for a missing lot. Otherwise it sets deleted_at and answers 204 and reads skip the row](../images/crud-operations/delete.png)

*The lot leaves the API at once while the row can stay.*

| Question | Soft Delete | Hard Delete |
|---|---|---|
| The row | Marked with deleted_at | Removed |
| Old bookings that point to it | Still find the lot | Break or need a copy |
| Undo | Clear deleted_at | Restore a backup |
| Personal data on request | Not enough alone | Required by law |

```sql
UPDATE lots SET deleted_at = now(), version = version + 1
WHERE id = 'lot_1002' AND deleted_at IS NULL;

SELECT * FROM lots WHERE trader_id = 17 AND deleted_at IS NULL;
```

Lots and orders and invoices usually suit a soft delete because other rows point to them. Personal data is different because India's Digital Personal Data Protection Act lets people ask for erasure. A soft deleted lot answers 404 or 410 Gone and its id is never reused.

---

## 9. Optimistic Concurrency With ETag and If-Match

Two people can open the same lot and both press save. Without a check the second save silently erases the first change.

Optimistic concurrency stops that without locks. Reads return the version as an ETag and writes send it back in If-Match. A stale tag gets 412. It expects clashes to be rare and checks only at save time.

![Both read ETag 4 and the trader saves first. The desk then gets 412 for its stale tag and reloads before saving with ETag 5](../images/crud-operations/concurrency.png)

*The slower editor is stopped instead of erasing the faster one.*

```plaintext
PUT /lots/lot_1001 HTTP/1.1
If-Match: "4"
Content-Type: application/json

{"grade":"A","quantityKg":1800,"pricePerKg":288,"moisture":7.2,"note":"Lab checked"}

HTTP/1.1 412 Precondition Failed
ETag: "5"

{"error":"Lot lot_1001 changed after you read it"}
```

- Use a version number or a hash of the stored lot as the tag.
- Send strong tags because If-Match never matches a tag with the W/ prefix.
- Answer 428 Precondition Required when a write has no If-Match.
- Check the version inside the SQL write so two saves at once cannot both pass.

```sql
UPDATE lots SET price_per_kg = 295, version = version + 1
WHERE id = 'lot_1001' AND version = 4;
```

Zero rows updated means someone saved first so the API answers 412. The client then reloads instead of resending blindly.

> **Golden Rule**
> 
> Any resource that two people or two systems can edit needs a version check on every write. Last write wins is a bug waiting for a busy morning.

---

## 10. A Real Story: The Lab Report That Undid a Price Rise

Unjha in north Gujarat runs one of the largest cumin markets in the world. In season thousands of bags reach its market yard every day.

A startup there let cumin traders list lots for spice companies across India. Traders set prices from a phone app while a quality desk typed lab results into a dashboard. Founder Nayna Raval wanted both teams on the same lot record. Developer Jayesh Dabhi built the dashboard to load the full lot and save it back with PUT.

One February morning rates jumped on news of frost in Rajasthan. A desk staff member opened lot 41 at 10:32 to type its lab report. At 10:41 its trader raised the price from ₹260 to ₹288 per kg. She saved at 10:47 with the lot as her screen had loaded it. The price went back to ₹260 without a single error.

![The desk opens lot 41 before the trader raises its price. The full PUT from the desk puts back ₹260 and buyers book 18,000 kg](../images/crud-operations/bug.png)

*Both saves succeeded and one of them vanished.*

It happened on 11 lots that morning. By one o'clock buyers had booked 18,000 kg at old prices. Nayna honoured every booking and paid traders the gap of about ₹5 lakh.

> 💡 **Step by Step**
> 
> - Every lot got a version that rose on each write and went out as a strong ETag.
> - PUT and PATCH needed If-Match. A missing header got 428 and an old one got 412.
> - The desk screen switched to a merge patch that carried only the lab fields.
> - On a 412 the screen reloaded the lot and highlighted what had changed.
> - A build test ran two editors against one lot and failed if either change vanished.

The dashboard caught 212 stale saves in the first month and each became a reload instead of a silent loss.

---

## 11. Build the Full CRUD Set in Node.js

This demo runs a lots API with every endpoint above. It creates lots both ways and edits one with PUT and both patch formats before two editors clash.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const WRITABLE = ["grade", "quantityKg", "pricePerKg", "moisture", "note"];
const REQUIRED = ["grade", "quantityKg", "pricePerKg"];
const PATCH_TYPES = ["application/merge-patch+json", "application/json-patch+json"];
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

const rows = new Map();
let nextId = 1001;

const view = (row) => ({ id: row.id, ...Object.fromEntries(WRITABLE.map((k) => [k, row[k] ?? null])) });
const etag = (row) => `"${row.version}"`;
const live = (id) => (rows.get(id)?.deleted ? undefined : rows.get(id));
const pick = (body) => Object.fromEntries(Object.entries(body).filter(([k]) => WRITABLE.includes(k)));
const missing = (body) => REQUIRED.filter((k) => body[k] === undefined || body[k] === null);

const send = (res, status, headers = {}, body) => {
  const text = body === undefined ? "" : JSON.stringify(body);
  res.writeHead(status, text ? { ...headers, "Content-Type": "application/json" } : headers);
  res.end(text);
};
const sendRow = (res, status, row, extra = {}) => send(res, status, { ETag: etag(row), ...extra }, view(row));

const precondition = (req, row) => {
  const sent = req.headers["if-match"];
  if (!sent) return [428, {}, { error: "Send If-Match with the ETag you read" }];
  if (sent !== etag(row)) return [412, { ETag: etag(row) }, { error: `Lot ${row.id} changed after you read it` }];
};

const mergePatch = (row, patch) => {
  const out = { ...row };
  for (const [k, v] of Object.entries(patch)) {
    if (v === null) delete out[k];
    else out[k] = v;
  }
  return { out };
};

const jsonPatch = (row, ops) => {
  const out = { ...row };
  for (const op of ops) {
    const key = op.path.slice(1);
    if (!WRITABLE.includes(key)) return { fail: [422, {}, { error: `Cannot patch ${op.path}` }] };
    if (op.op === "test" && out[key] !== op.value) return { fail: [409, {}, { error: `Test failed on ${op.path}`, actual: out[key] ?? null }] };
    if (op.op === "add" || op.op === "replace") out[key] = op.value;
    if (op.op === "remove") delete out[key];
  }
  return { out };
};

const save = (res, row, next, status = 200) => {
  const bad = missing(next);
  if (bad.length) return send(res, 422, {}, { error: "Required fields cannot be empty", missing: bad });
  const stored = { ...next, id: row.id, version: row.version + 1 };
  rows.set(row.id, stored);
  sendRow(res, status, stored);
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const [, base, id] = req.url.split("/");
  if (base !== "lots") return send(res, 404, {}, { error: "No such resource" });

  if (!id) {
    if (req.method === "GET") {
      const items = [...rows.values()].filter((r) => !r.deleted).map(view);
      return send(res, 200, {}, { items, count: items.length });
    }
    if (req.method !== "POST") return send(res, 405, { Allow: "GET, POST" }, { error: "Use GET or POST" });
    const bad = missing(body);
    if (bad.length) return send(res, 422, {}, { error: "Missing fields", missing: bad });
    const row = { id: `lot_${nextId++}`, ...pick(body), version: 1 };
    rows.set(row.id, row);
    return sendRow(res, 201, row, { Location: `/lots/${row.id}` });
  }

  const row = live(id);
  if (req.method === "PUT") {
    const bad = missing(body);
    if (bad.length) return send(res, 422, {}, { error: "PUT needs every required field", missing: bad });
    if (!row) {
      if (!UUID.test(id)) return send(res, 400, {}, { error: "A client id must be a UUID" });
      const created = { id, ...pick(body), version: 1 };
      rows.set(id, created);
      return sendRow(res, 201, created, { Location: `/lots/${id}` });
    }
    if (JSON.stringify(view({ id, ...pick(body) })) === JSON.stringify(view(row))) return sendRow(res, 200, row);
    const fail = precondition(req, row);
    if (fail) return send(res, ...fail);
    return save(res, row, pick(body));
  }

  if (!row) return send(res, 404, {}, { error: `Lot ${id} not found` });
  if (req.method === "GET") return sendRow(res, 200, row);

  if (req.method === "PATCH") {
    const type = req.headers["content-type"];
    if (!PATCH_TYPES.includes(type)) return send(res, 415, { "Accept-Patch": PATCH_TYPES.join(", ") }, { error: "Use a patch format" });
    const fail = precondition(req, row);
    if (fail) return send(res, ...fail);
    const result = type === PATCH_TYPES[0] ? mergePatch(row, pick(body)) : jsonPatch(row, body);
    if (result.fail) return send(res, ...result.fail);
    return save(res, row, result.out);
  }

  if (req.method === "DELETE") {
    const sent = req.headers["if-match"];
    if (sent && sent !== etag(row)) return send(res, 412, { ETag: etag(row) }, { error: `Lot ${id} changed after you read it` });
    rows.set(id, { ...row, deleted: true, version: row.version + 1 });
    return send(res, 204);
  }

  send(res, 405, { Allow: "GET, PUT, PATCH, DELETE" }, { error: "Method not allowed" });
});

let base = "";
const call = async (method, path, body, headers = {}) => {
  const init = { method, headers: { ...headers } };
  if (body !== undefined) {
    init.body = JSON.stringify(body);
    init.headers["Content-Type"] ??= "application/json";
  }
  const res = await fetch(base + path, init);
  const text = await res.text();
  const h = (name) => res.headers.get(name);
  return { status: res.status, etag: h("etag"), location: h("location"), acceptPatch: h("accept-patch"), body: text ? JSON.parse(text) : null };
};

const show = (label, r, withBody = true) => {
  const parts = [`${label}  ->  ${r.status}`];
  if (r.location) parts.push(`location ${r.location}`);
  if (r.etag) parts.push(`etag ${r.etag}`);
  if (r.acceptPatch) parts.push(`accept-patch ${r.acceptPatch}`);
  console.log(parts.join("  "));
  if (withBody && r.body) console.log(`   ${JSON.stringify(r.body)}`);
};

const listLine = async () => {
  const r = await call("GET", "/lots");
  console.log(`GET /lots  ->  ${r.status}  count ${r.body.count}  ids ${r.body.items.map((x) => x.id).join(" ")}`);
};

const MERGE = { "Content-Type": PATCH_TYPES[0] };
const JPATCH = { "Content-Type": PATCH_TYPES[1] };
const LOT = { grade: "A", quantityKg: 2000, pricePerKg: 260, moisture: null, note: "Machine cleaned" };
const APP_ID = "0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30";
const URL1 = "/lots/lot_1001";

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. Create with a server id ==");
  show("POST /lots", await call("POST", "/lots", LOT));
  show("POST /lots sent again as a retry", await call("POST", "/lots", LOT), false);
  await listLine();

  console.log("\n== 2. Create with a client id ==");
  const appLot = { grade: "B", quantityKg: 1200, pricePerKg: 248, moisture: null, note: null };
  console.log(`the app made the id ${APP_ID}`);
  show("PUT /lots/{app id}", await call("PUT", `/lots/${APP_ID}`, appLot), false);
  show("the same PUT sent again as a retry", await call("PUT", `/lots/${APP_ID}`, appLot), false);
  await listLine();

  console.log("\n== 3. Read one ==");
  show(`GET ${URL1}`, await call("GET", URL1));
  show("GET /lots/lot_4040", await call("GET", "/lots/lot_4040"));

  console.log("\n== 4. Replace with PUT ==");
  show(`PUT ${URL1} without pricePerKg`, await call("PUT", URL1, { grade: "A", quantityKg: 1800 }, { "If-Match": '"1"' }));
  show(`PUT ${URL1} without note`, await call("PUT", URL1, { grade: "A", quantityKg: 1800, pricePerKg: 260, moisture: null }, { "If-Match": '"1"' }));

  console.log("\n== 5. Change part with PATCH ==");
  show("PATCH as plain JSON", await call("PATCH", URL1, { moisture: 7.5 }, { "If-Match": '"2"' }), false);
  show("merge patch moisture and note", await call("PATCH", URL1, { moisture: 7.5, note: "Lab checked" }, { ...MERGE, "If-Match": '"2"' }));
  show("merge patch pricePerKg null", await call("PATCH", URL1, { pricePerKg: null }, { ...MERGE, "If-Match": '"3"' }));
  const raise = [{ op: "test", path: "/pricePerKg", value: 260 }, { op: "replace", path: "/pricePerKg", value: 288 }];
  show("JSON Patch test 260 then replace 288", await call("PATCH", URL1, raise, { ...JPATCH, "If-Match": '"3"' }));
  show("the same JSON Patch again", await call("PATCH", URL1, raise, { ...JPATCH, "If-Match": '"4"' }));

  console.log("\n== 6. Two editors and one lot ==");
  const deskRead = await call("GET", URL1);
  const traderRead = await call("GET", URL1);
  console.log(`desk and trader both read etag ${deskRead.etag} with price ${deskRead.body.pricePerKg}`);
  show("trader merge patch price 295", await call("PATCH", URL1, { pricePerKg: 295 }, { ...MERGE, "If-Match": traderRead.etag }), false);
  const stale = pick({ ...deskRead.body, moisture: 7.2 });
  show(`desk PUT old copy with If-Match ${deskRead.etag}`, await call("PUT", URL1, stale, { "If-Match": deskRead.etag }));
  show("desk merge patch with no If-Match", await call("PATCH", URL1, { moisture: 7.2 }, MERGE));
  const fresh = await call("GET", URL1);
  const redo = pick({ ...fresh.body, moisture: 7.2 });
  show(`desk reloads and PUTs with If-Match ${fresh.etag}`, await call("PUT", URL1, redo, { "If-Match": fresh.etag }));

  console.log("\n== 7. Delete ==");
  show("DELETE /lots/lot_1002", await call("DELETE", "/lots/lot_1002"));
  show("DELETE /lots/lot_1002 again", await call("DELETE", "/lots/lot_1002"));
  show("GET /lots/lot_1002", await call("GET", "/lots/lot_1002"));
  await listLine();
  console.log(`row kept in the store: ${JSON.stringify(rows.get("lot_1002"))}`);

  server.close();
  server.closeAllConnections();
});
```

Save the file as crud_lots.mjs and run `node crud_lots.mjs` in a terminal.

```plaintext
== 1. Create with a server id ==
POST /lots  ->  201  location /lots/lot_1001  etag "1"
   {"id":"lot_1001","grade":"A","quantityKg":2000,"pricePerKg":260,"moisture":null,"note":"Machine cleaned"}
POST /lots sent again as a retry  ->  201  location /lots/lot_1002  etag "1"
GET /lots  ->  200  count 2  ids lot_1001 lot_1002

== 2. Create with a client id ==
the app made the id 0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30
PUT /lots/{app id}  ->  201  location /lots/0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30  etag "1"
the same PUT sent again as a retry  ->  200  etag "1"
GET /lots  ->  200  count 3  ids lot_1001 lot_1002 0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30

== 3. Read one ==
GET /lots/lot_1001  ->  200  etag "1"
   {"id":"lot_1001","grade":"A","quantityKg":2000,"pricePerKg":260,"moisture":null,"note":"Machine cleaned"}
GET /lots/lot_4040  ->  404
   {"error":"Lot lot_4040 not found"}

== 4. Replace with PUT ==
PUT /lots/lot_1001 without pricePerKg  ->  422
   {"error":"PUT needs every required field","missing":["pricePerKg"]}
PUT /lots/lot_1001 without note  ->  200  etag "2"
   {"id":"lot_1001","grade":"A","quantityKg":1800,"pricePerKg":260,"moisture":null,"note":null}

== 5. Change part with PATCH ==
PATCH as plain JSON  ->  415  accept-patch application/merge-patch+json, application/json-patch+json
merge patch moisture and note  ->  200  etag "3"
   {"id":"lot_1001","grade":"A","quantityKg":1800,"pricePerKg":260,"moisture":7.5,"note":"Lab checked"}
merge patch pricePerKg null  ->  422
   {"error":"Required fields cannot be empty","missing":["pricePerKg"]}
JSON Patch test 260 then replace 288  ->  200  etag "4"
   {"id":"lot_1001","grade":"A","quantityKg":1800,"pricePerKg":288,"moisture":7.5,"note":"Lab checked"}
the same JSON Patch again  ->  409
   {"error":"Test failed on /pricePerKg","actual":288}

== 6. Two editors and one lot ==
desk and trader both read etag "4" with price 288
trader merge patch price 295  ->  200  etag "5"
desk PUT old copy with If-Match "4"  ->  412  etag "5"
   {"error":"Lot lot_1001 changed after you read it"}
desk merge patch with no If-Match  ->  428
   {"error":"Send If-Match with the ETag you read"}
desk reloads and PUTs with If-Match "5"  ->  200  etag "6"
   {"id":"lot_1001","grade":"A","quantityKg":1800,"pricePerKg":295,"moisture":7.2,"note":"Lab checked"}

== 7. Delete ==
DELETE /lots/lot_1002  ->  204
DELETE /lots/lot_1002 again  ->  404
   {"error":"Lot lot_1002 not found"}
GET /lots/lot_1002  ->  404
   {"error":"Lot lot_1002 not found"}
GET /lots  ->  200  count 2  ids lot_1001 0b9d3c52-6f1a-4e7b-9c2d-8a5e4f1b7d30
row kept in the store: {"id":"lot_1002","grade":"A","quantityKg":2000,"pricePerKg":260,"moisture":null,"note":"Machine cleaned","version":2,"deleted":true}
```

Here is what each part of the code does.

1. **precondition.** Answers 428 without If-Match and 412 for a stale tag.
2. **mergePatch and jsonPatch.** Apply the two formats. A failed test step stops the patch with 409.
3. **save.** Refuses empty required fields with 422 and raises the version.
4. **The PUT branch.** Creates a lot for a fresh UUID and replaces an existing one only after the version check.
5. **The DELETE branch.** Marks the row deleted so every read skips it.

Notice that the retried POST made lot_1002 while the retried PUT left one app lot. The second JSON Patch failed its test because the price was already 288. In part 6 the desk's old copy got 412 instead of undoing the trader's price. The deleted lot vanishes from reads yet its row stays.

Try these changes yourself.

1. Make PUT answer 412 when `If-None-Match: *` arrives for an id that exists.
2. Add a restore route that clears the deleted flag.
3. Remove the If-Match check and watch part 6 lose the trader's price.

---

## 12. Common Mistakes

These show up in almost every first CRUD API.

- Answering a create with 200 and no Location.
- Returning no body after a write so the client must call GET again.
- Treating a PUT with missing fields like a PATCH.
- Taking plain JSON for PATCH with no documented rules.
- Edit screens with no version check so the last save wins.
- Hard deleting rows that orders and invoices still point to.
- Missing the deleted_at filter in one query so removed lots come back.
- Answering 404 for an empty list.

---

## 13. Interview Questions

These test whether you can design endpoints and not just name methods.

| Question | Short Answer |
|---|---|
| What should a create return? | 201 with a Location header and the new resource. An ETag helps later edits. |
| When should the client pick the id? | For offline apps and safe retries. A PUT to its own UUID cannot make duplicates. |
| Merge Patch or JSON Patch? | Merge Patch is a partial document where null clears a field. JSON Patch is a list of steps such as replace and test. |
| What does a second DELETE return? | Usually 404 and sometimes 204. The server state is the same. |
| Soft or hard delete? | Soft for records that other rows point to. Hard for personal data that must be erased. |
| How do you stop lost updates? | ETag on reads and If-Match on writes. A stale tag gets 412 and a missing one gets 428. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Collections take POST and GET while items take GET and PUT and PATCH and DELETE.
- A create answers 201 with Location and the full resource.
- A client generated id turns a create into a PUT that is safe to repeat.
- PUT replaces everything and PATCH uses a merge patch or a list of steps.
- DELETE answers 204 and a soft delete keeps the row hidden from reads.
- ETag on reads and If-Match on writes turn a lost update into a 412.

The next lesson **Nested Resources** looks at lots that belong to a trader and how deep such URLs should go.
