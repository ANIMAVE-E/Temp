# Filtering

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/filtering

A list endpoint that returns every row is rarely what a screen needs. A buyer wants grade A ashwagandha under 8 percent moisture listed today. **Filters** are query parameters that narrow the list on the server. Each one is a small contract. A misread date drops payments and an ignored name returns the wrong lots. A filter that trusts the client can show one customer the data of another.

![The client sends grade and moisture filters. The API checks them in the allow list and parses the values. The login scope comes first and an index finds the rows. The page returns with a cursor tied to the filters](../images/filtering/overview.png)

*Six steps from a query string to a filtered page.*

This lesson covers equality filters and lists and ranges. It explains dates and time zones and booleans and missing values. Then it builds an allow list with clear 400 errors and safe SQL. It shows when OR is worth it and why filters never widen access. It ends with indexes and cursors and a story from a herb market in Neemuch.

---

## 1. Understanding the Words

These terms come up whenever a list needs narrowing.

- **Filter:** A query parameter that keeps only matching rows such as `status=paid`.
- **Operator:** The comparison to apply such as equals or greater than.
- **Allow list:** The fixed set of fields and operators an endpoint accepts.
- **Range filter:** A lower or upper bound on a number or a date.
- **Half open range:** A range that includes its start and excludes its end.
- **Scope:** The rows a caller may see at all. It comes from the login and never from the query.
- **Composite index:** One index over several columns in a set order.

> 💡 **Think of It Like This**
> 
> Think about a rental property dealer near a college. A family wants a 1 BHK or 2 BHK with rent between ₹8,000 and ₹14,000. It must be furnished and free from the first of July. He shows only flats that meet every wish.
> 
> When the father asks for a lucky number 7 he says his register has no such column. He does not quietly show every flat instead. Flats promised to another family never leave his drawer.
> 
> His register is arranged by area and then rent so he finds matches fast. Five more continues the same list. A new rent band starts from the top.
> 
> **Each wish is a filter. The flat types are a list of values and the rent band is a range. Furnished is a boolean and July is a date filter. All wishes join with AND. The missing column is a 400 for an unknown field. The promised flats are the security scope. The register is an index and five more is a cursor tied to the same wishes.**

---

## 2. Equality and Lists of Values

The simplest filter compares one field with one value.

```plaintext
GET /lots?herb=ashwagandha&grade=A
```

Values are exact so `herb=Ashwagandha` gets a 400 and is not guessed. Partial matches belong to search in the next lesson. For several values there are two common spellings.

| Style | Example | Watch Out For |
|---|---|---|
| Comma list | `grade=A,B` | Values that contain commas need escaping |
| Repeated key | `grade=A&grade=B` | `URLSearchParams.get` returns the first value while Express builds an array and PHP keeps the last |

Pick the comma list for ids and enums because they never contain a comma. A list means OR inside one field. Cap it at about 20 values.

> **Golden Rule**
> 
> One field takes one comma list. Answer a repeated key with a 400 so nobody wonders which value won.

---

## 3. Ranges and Operators

Prices and moisture need bounds and not exact matches. APIs spell bounds in three common ways.

| Style | Example | Trade Off |
|---|---|---|
| Suffix names | `price_min=300` | Easy to read but every field needs two names and docs must say if bounds are included |
| Bracket operators | `price_per_kg[gte]=300` | One pattern for every field. Stripe lists use `created[gte]` |
| Operator in the value | `price=gte:300` | Short but a colon may be real data |

This lesson uses bracket operators from a small fixed set of `eq` and `gt` and `gte` and `lt` and `lte`. Each field allows only the operators that make sense. Moisture gets bounds while grade gets equality only.

![Six kinds of filter with the query sent and the SQL run. Equality and a comma list and a price range. A day in IST becomes two UTC bounds. A boolean and a missing buyer become a column test](../images/filtering/kinds.png)

*Every filter ends as a column and an operator and a placeholder.*

---

## 4. Dates and Time Zones

Dates cause more filter bugs than any other type. A date means nothing until you name its time zone.

- **Timestamps carry an offset** such as `2026-03-14T06:00:00+05:30`. Reject a time without one.
- **A bare date is a day in a documented zone.** For an Indian marketplace that zone is IST. A global API can use the account zone.
- **The day becomes two bounds in UTC.** Rows from the start up to but not including the end.
- **Unclear formats get a 400.** `03/04/2026` is March in the US and April in India.

```plaintext
listed_on=2026-03-14            a day in IST
listed_at >= '2026-03-13T18:30:00Z'
listed_at <  '2026-03-14T18:30:00Z'
```

Never end a day at `23:59:59` because a row stamped at 23:59:59.400 falls into the gap.

![Read as a UTC day two early morning payments on 14 March are left out and one from 15 March is counted by mistake. Read as an IST day every payment lands on its own date](../images/filtering/timezone.png)

*India runs five and a half hours ahead of UTC.*

---

## 5. Booleans and Missing Values

A boolean filter looks easy but hides two traps.

Query values are text and `Boolean("false")` gives true in JavaScript. Accept exactly `true` and `false` and send a 400 for `yes` or `1`.

A value like `buyer_id=null` is unclear because the client may mean the word or a missing value. Pick an explicit form.

- **Derived Boolean**: `has_buyer=false` becomes `buyer_id IS NULL` and hides the column name.
- **Exists Operator**: `buyer_id[exists]=false` works for any optional field.

---

## 6. The Allow List and Clear 400 Errors

Each endpoint declares its fields with the operators and value type for each. Anything outside that list is an error.

```js
const LOT_FILTERS = new Map([
  ["herb", { column: "herb", type: "enum", values: ["ashwagandha", "isabgol", "kalonji"], ops: ["eq"] }],
  ["grade", { column: "grade", type: "enum", values: ["A", "B", "C"], ops: ["eq"] }],
  ["moisture_pct", { column: "moisture_pct", type: "number", ops: ["eq", "gte", "lte"] }],
  ["listed_on", { column: "listed_at", type: "date", ops: ["eq", "gte", "lt"] }],
  ["has_buyer", { column: "buyer_id", type: "presence", ops: ["eq"] }],
]);
```

```json
{
  "error": {
    "code": "invalid_filter",
    "message": "unknown filter field \"moisture_max\". Allowed: herb, grade, village, moisture_pct, price_per_kg, listed_on, has_lab_report, has_buyer"
  }
}
```

Unknown operators and bad values get the same treatment. Ignoring a field is the worst choice because the client believes the list is filtered. Keep `sort` and `limit` and `cursor` as reserved names. Never offer a filter on a field the caller cannot read. A filter on a hidden commission rate leaks the secret one yes or no at a time.

---

## 7. Build the SQL With Placeholders

Column names come from the allow list and values travel as parameters.

```js
const SQL_OPS = { eq: "=", gte: ">=", gt: ">", lte: "<=", lt: "<" };

function toSql(conditions) {
  const params = [];
  const parts = conditions.map((c) => {
    if (c.op === "null") return `${c.column} IS NULL`;
    if (c.op === "notnull") return `${c.column} IS NOT NULL`;
    params.push(c.value);
    if (c.op === "in") return `${c.column} = ANY($${params.length})`;
    return `${c.column} ${SQL_OPS[c.op]} $${params.length}`;
  });
  return { where: parts.length ? `WHERE ${parts.join(" AND ")}` : "", params };
}
```

```plaintext
?village=Manasa' OR '1'='1
  WHERE village = $1
  params ["Manasa' OR '1'='1"]
```

The injection string arrives as a plain value and matches no village. PostgreSQL binds a whole list with `= ANY($2)` so the SQL text stays the same for two values or twenty. MySQL needs one placeholder per value inside `IN`.

---

## 8. AND by Default and When OR Is Worth It

Different fields join with AND. Values inside one field join with OR.

```plaintext
GET /lots?herb=ashwagandha&grade=A,B&moisture_pct[lte]=8
```

Every extra filter narrows the list just like filter chips on a screen. OR across fields is rarer such as lots with a lab report OR from Manasa. A named view like `view=export_ready` often covers it with a fixed query the server indexes. A real expression language needs a parser and limits on depth and length.

- **JSON:API filter**: The spec reserves the `filter` family such as `filter[status]=open` and leaves the rules to each API.
- **OData $filter**: `$filter=grade eq 'A' and moisture_pct le 8` is a full language with boolean logic and functions.

A full language lets clients write slow queries you never indexed. The last lesson of this module returns to dynamic query builders.

---

## 9. Filters Never Widen Access

Filters choose rows inside what the caller may see. They never decide what the caller may see.

```plaintext
WHERE buyer_id = $1     from the login token
  AND status = $2       from the query
  AND lot_id = $3       from the query
```

- **Scope first.** The server adds the user condition from the token on every query.
- **Ownership fields stay out.** A buyer gets 400 for `buyer_id` while staff may have it in their own allow list.
- **Empty and not forbidden.** A filter for another buyer's lot returns an empty list. A 403 would confirm it exists.
- **One query path.** Every list query goes through one function that adds the scope.

![A buyer token asks for lot 206. A field outside the buyer allow list gets 400. Otherwise the token scope comes first and the filters join with AND so the lot of another buyer gives an empty list](../images/filtering/scope.png)

*The login sets the boundary and filters only narrow it.*

> **Golden Rule**
> 
> Scope comes from the login and filters come from the query. Join them with AND so a filter can only narrow the rows.

---

## 10. Index the Common Combinations

Every filter you offer is a promise of speed. Without an index it scans the table on each request.

- **Equality columns first and the range column last** as in `(herb, grade, listed_at)`. Sort columns and the tiebreaker follow.
- **Partial indexes for hot subsets.** Most traffic wants unsold lots so an index on those rows stays small.
- **Skip lone booleans.** An index on a true or false column alone rarely helps.
- **Log filter combinations** and index the few that carry most traffic.

```sql
CREATE INDEX lots_unsold_by_herb
  ON lots (herb, grade, listed_at DESC, id DESC)
  WHERE buyer_id IS NULL;
```

On a scoped table the tenant column leads such as `(buyer_id, status, paid_at)` for orders.

---

## 11. Filters and Cursors

A cursor marks a position in one filtered list. It means nothing in a different list.

The last lesson put the sort inside the cursor. Here the server also sorts the filter fields and values and hashes them into a fingerprint that the cursor carries.

```plaintext
next_cursor eyJmIjoiOGZiZDI5NmNhM2NhIiwiayI6MjEwfQ
holds {"f":"8fbd296ca3ca","k":210}
```

- `grade=B,A` matches `grade=A,B` so paging continues.
- A changed filter with an old cursor gets 400 `cursor_filter_mismatch`.
- A lot sold mid paging just drops out because the cursor holds a key and not an offset.

---

## 12. A Real Story: The Moisture Limit the API Ignored

Neemuch in western Madhya Pradesh runs one of the largest medicinal herb markets in India. Ashwagandha root and isabgol and kalonji fill its mandi.

A startup there lets about 260 traders list lots for 140 Ayurveda makers and exporters. Founder Shobha Porwal grew up in her father's trading firm. Developer Mayank Dhakad built the API on PostgreSQL. One season brought four problems.

- **The ignored filter.** An exporter's buying script sent `moisture_max=8` and the API skipped the unknown name. It bought 3.5 tonnes of root at 11 percent moisture. Drying it again cost ₹1.6 lakh and a missed container.
- **The open orders list.** Orders trusted a `buyer_id` sent by the app. A new screen forgot to send it and showed 11,000 orders from every buyer with prices.
- **The short statements.** Payouts read `paid_on` as a UTC day. Payments from midnight to 5:30 AM fell into the day before and 42 traders called about missing money.
- **The slow mornings.** The lot list took 1.8 seconds at the 10 AM rush.

> 💡 **Step by Step**
> 
> - Mayank answered any unknown field or operator with a 400 listing the allowed names.
> - Orders took the buyer from the token and dropped `buyer_id` from the buyer allow list.
> - Bare dates came to mean IST days with UTC bounds.
> - Booleans began to reject anything except the two exact words.
> - Logged filter combinations showed one common pattern and it got a partial index.
> - Each cursor began to carry a filter fingerprint.

![Before an unknown field returned every lot and a screen showed every order. Early payments fell a day back and pages took 1.8 s. After that a 400 names the fields and buyers see their own orders. Payments land on the right day and pages take 12 ms](../images/filtering/story.png)

*Four fixes and no new server.*

Shobha added one rule to the API review. A new filter ships with its allow list entry and its index and a test that sends a wrong value.

---

## 13. Build Safe Filters in Node.js

This demo runs a lot API and an orders API. It prints the SQL for each filter and shows the scope and the time zone and the cursor at work.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createServer } from "node:http";
import { createHash } from "node:crypto";

const IST_OFFSET_MIN = 330;
const DAY_MS = 86400000;
const MAX_VALUES = 20;
const DEFAULT_LIMIT = 3;
const RESERVED = new Set(["limit", "cursor"]);

const LOT_FILTERS = new Map([
  ["herb", { column: "herb", type: "enum", values: ["ashwagandha", "isabgol", "kalonji"], ops: ["eq"] }],
  ["grade", { column: "grade", type: "enum", values: ["A", "B", "C"], ops: ["eq"] }],
  ["village", { column: "village", type: "text", ops: ["eq"] }],
  ["moisture_pct", { column: "moisture_pct", type: "number", ops: ["eq", "gte", "lte"] }],
  ["price_per_kg", { column: "price_per_kg", type: "number", ops: ["gte", "gt", "lte", "lt"] }],
  ["listed_on", { column: "listed_at", type: "date", ops: ["eq", "gte", "lt"] }],
  ["has_lab_report", { column: "lab_report", type: "boolean", ops: ["eq"] }],
  ["has_buyer", { column: "buyer_id", type: "presence", ops: ["eq"] }],
]);

const ORDER_FILTERS = new Map([
  ["status", { column: "status", type: "enum", values: ["placed", "paid", "dispatched"], ops: ["eq"] }],
  ["lot_id", { column: "lot_id", type: "number", ops: ["eq"] }],
]);

class ApiError extends Error {
  constructor(code, message) {
    super(message);
    this.code = code;
  }
}
const fail = (message, code = "invalid_filter") => {
  throw new ApiError(code, message);
};

const iso = (ms) => new Date(ms).toISOString();
function istDayStart(text, field) {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(text);
  const utc = m ? Date.UTC(+m[1], +m[2] - 1, +m[3]) : NaN;
  if (!m || iso(utc).slice(0, 10) !== text) fail(`${field} must be a date like 2026-03-14`);
  return utc - IST_OFFSET_MIN * 60000;
}

function readValue(field, spec, raw) {
  if (spec.type === "number") {
    if (!/^\d+(\.\d+)?$/.test(raw)) fail(`${field} must be a number`);
    return Number(raw);
  }
  if (spec.type === "boolean" || spec.type === "presence") {
    if (raw !== "true" && raw !== "false") fail(`${field} must be true or false`);
    return raw === "true";
  }
  if (spec.type === "enum" && !spec.values.includes(raw)) fail(`${field} must be one of ${spec.values.join(", ")}`);
  if (raw === "") fail(`${field} has an empty value`);
  return raw;
}

function parseFilters(params, allowed) {
  const seen = new Set();
  const conditions = [];
  const echo = [];
  for (const [key, raw] of params) {
    if (RESERVED.has(key)) continue;
    if (seen.has(key)) fail(`${key} appears twice. Send one comma list such as ${key}=A,B`);
    seen.add(key);
    const m = /^([a-z_]+)(?:\[([a-z]+)\])?$/.exec(key);
    if (!m || !allowed.has(m[1])) fail(`unknown filter field ${JSON.stringify(key.slice(0, 40))}. Allowed: ${[...allowed.keys()].join(", ")}`);
    const [, field, op = "eq"] = m;
    const spec = allowed.get(field);
    if (!spec.ops.includes(op)) fail(`${field} does not support [${op}]. Allowed: ${spec.ops.join(", ")}`);
    if (spec.type === "enum" || spec.type === "text") {
      const values = [...new Set(raw.split(",").map((v) => readValue(field, spec, v)))].sort();
      if (values.length > MAX_VALUES) fail(`${field} takes at most ${MAX_VALUES} values`);
      conditions.push(values.length === 1 ? { column: spec.column, op: "eq", value: values[0] } : { column: spec.column, op: "in", value: values });
      echo.push(`${key}=${values.join(",")}`);
    } else if (spec.type === "date") {
      const start = istDayStart(raw, field);
      if (op !== "lt") conditions.push({ column: spec.column, op: "gte", value: iso(start) });
      if (op !== "gte") conditions.push({ column: spec.column, op: "lt", value: iso(op === "lt" ? start : start + DAY_MS) });
      echo.push(`${key}=${raw}`);
    } else if (spec.type === "presence") {
      conditions.push({ column: spec.column, op: readValue(field, spec, raw) ? "notnull" : "null" });
      echo.push(`${key}=${raw}`);
    } else {
      conditions.push({ column: spec.column, op, value: readValue(field, spec, raw) });
      echo.push(`${key}=${raw}`);
    }
  }
  return { conditions, echo: echo.sort().join("&") };
}

const SQL_OPS = { eq: "=", gte: ">=", gt: ">", lte: "<=", lt: "<" };
function toSql(conditions) {
  const params = [];
  const parts = conditions.map((c) => {
    if (c.op === "null") return `${c.column} IS NULL`;
    if (c.op === "notnull") return `${c.column} IS NOT NULL`;
    params.push(c.value);
    if (c.op === "in") return `${c.column} = ANY($${params.length})`;
    return `${c.column} ${SQL_OPS[c.op]} $${params.length}`;
  });
  return { where: parts.length ? `WHERE ${parts.join(" AND ")}` : "(no WHERE)", params };
}

const TESTS = {
  eq: (a, b) => a === b, in: (a, b) => b.includes(a), gte: (a, b) => a >= b, gt: (a, b) => a > b,
  lte: (a, b) => a <= b, lt: (a, b) => a < b, null: (a) => a === null, notnull: (a) => a !== null,
};
const matches = (row, conditions) => conditions.every((c) => TESTS[c.op](row[c.column], c.value));

const lots = [
  [201, "ashwagandha", "A", 7, 420, 1200, "Manasa", "2026-03-13T09:10", true, null],
  [202, "isabgol", "B", 9, 128, 3000, "Jawad", "2026-03-13T10:05", false, null],
  [203, "ashwagandha", "B", 11, 310, 3500, "Singoli", "2026-03-13T16:40", false, null],
  [204, "kalonji", "A", 6, 210, 800, "Rampura", "2026-03-13T22:30", true, "b_42"],
  [205, "ashwagandha", "A", 8, 445, 900, "Manasa", "2026-03-14T00:50", true, null],
  [206, "ashwagandha", "C", 12, 240, 2000, "Jiran", "2026-03-14T04:20", false, "b_42"],
  [207, "isabgol", "A", 7, 142, 2500, "Manasa", "2026-03-14T07:15", true, "b_17"],
  [208, "ashwagandha", "B", 8, 335, 1500, "Jawad", "2026-03-14T09:45", true, "b_17"],
  [209, "kalonji", "B", 9, 188, 1100, "Singoli", "2026-03-14T11:00", false, null],
  [210, "ashwagandha", "A", 9, 430, 700, "Rampura", "2026-03-14T13:30", false, null],
  [211, "ashwagandha", "B", 7, 325, 1800, "Manasa", "2026-03-14T15:20", true, null],
  [212, "isabgol", "B", 10, 118, 4000, "Jiran", "2026-03-14T18:05", false, null],
].map(([id, herb, grade, moisture_pct, price_per_kg, weight_kg, village, ist, lab_report, buyer_id]) => (
  { id, herb, grade, moisture_pct, price_per_kg, weight_kg, village, listed_at: iso(Date.parse(`${ist}:00+05:30`)), lab_report, buyer_id }
));

const orders = [
  { id: 9001, buyer_id: "b_17", lot_id: 208, status: "paid", amount: 502500 },
  { id: 9002, buyer_id: "b_42", lot_id: 204, status: "dispatched", amount: 168000 },
  { id: 9003, buyer_id: "b_42", lot_id: 206, status: "placed", amount: 480000 },
  { id: 9004, buyer_id: "b_17", lot_id: 207, status: "placed", amount: 355000 },
];
const TOKENS = new Map([["tok_b17", "b_17"], ["tok_b42", "b_42"]]);

const fingerprint = (echo) => createHash("sha256").update(echo).digest("hex").slice(0, 12);
const makeCursor = (f, k) => Buffer.from(JSON.stringify({ f, k })).toString("base64url");
function readCursor(token) {
  try {
    return JSON.parse(Buffer.from(token, "base64url").toString("utf8"));
  } catch {
    return fail("cursor could not be read", "invalid_cursor");
  }
}

function listLots(params) {
  const { conditions, echo } = parseFilters(params, LOT_FILTERS);
  const f = fingerprint(echo);
  let after = Infinity;
  if (params.has("cursor")) {
    const cursor = readCursor(params.get("cursor"));
    if (cursor.f !== f) fail("cursor was made for other filters. Drop the cursor to start a new list", "cursor_filter_mismatch");
    after = cursor.k;
  }
  const limit = Number(params.get("limit") ?? DEFAULT_LIMIT);
  const rows = lots.filter((r) => r.id < after && matches(r, conditions)).sort((a, b) => b.id - a.id);
  const data = rows.slice(0, limit);
  return { data, meta: { filters: echo, next_cursor: rows.length > limit ? makeCursor(f, data.at(-1).id) : null } };
}

function listOrders(params, buyer) {
  const { conditions, echo } = parseFilters(params, ORDER_FILTERS);
  const scoped = [{ column: "buyer_id", op: "eq", value: buyer }, ...conditions];
  const { where, params: values } = toSql(scoped);
  console.log(`  server SQL  ${where}  ${JSON.stringify(values)}`);
  return { data: orders.filter((o) => matches(o, scoped)), meta: { filters: echo } };
}

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const send = (status, body) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(body));
  };
  try {
    if (url.pathname === "/lots") return send(200, listLots(url.searchParams));
    const buyer = TOKENS.get((req.headers.authorization ?? "").replace("Bearer ", ""));
    if (!buyer) return send(401, { error: { code: "unauthorized", message: "log in first" } });
    return send(200, listOrders(url.searchParams, buyer));
  } catch (err) {
    if (err instanceof ApiError) return send(400, { error: { code: err.code, message: err.message } });
    throw err;
  }
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

async function show(path, token) {
  console.log(`GET ${path}${token ? `  (token ${token})` : ""}`);
  const res = await fetch(base + path, { headers: token ? { Authorization: `Bearer ${token}` } : {} });
  const body = await res.json();
  if (res.status !== 200) {
    console.log(`  ${res.status} ${body.error.code}: ${body.error.message}`);
    return body;
  }
  console.log(`  200 rows=${body.data.length}  filters: ${body.meta.filters || "(none)"}`);
  for (const r of body.data) {
    if (r.herb) console.log(`  ${r.id}  ${r.herb.padEnd(12)}${r.grade}  ${String(r.moisture_pct).padStart(2)}%  ₹${r.price_per_kg}/kg  ${String(r.weight_kg).padStart(4)} kg  ${r.village}`);
    else console.log(`  order ${r.id}  lot ${r.lot_id}  ${r.status.padEnd(11)}${rupees(r.amount)}`);
  }
  return body;
}

console.log("1. Parse filters into SQL with placeholders");
const queries = [
  "herb=ashwagandha&grade=A,B&moisture_pct[lte]=8",
  "price_per_kg[gte]=300&price_per_kg[lt]=430",
  "listed_on=2026-03-14",
  "has_lab_report=true&has_buyer=false",
  "village=Manasa' OR '1'='1",
  "moisture_max=8",
  "moisture_pct[like]=8",
  "grade=A&grade=B",
  "herb=Ashwagandha",
  "has_lab_report=yes",
  "listed_on=14/03/2026",
];
for (const q of queries) {
  console.log(`?${q}`);
  try {
    const { where, params } = toSql(parseFilters(new URLSearchParams(q), LOT_FILTERS).conditions);
    console.log(`  ${where}`);
    console.log(`  params ${JSON.stringify(params)}`);
  } catch (err) {
    console.log(`  400 ${err.code}: ${err.message}`);
  }
}
console.log(`Boolean("false") gives ${Boolean("false")} while "false" === "true" gives ${"false" === "true"}`);

console.log("\n2. Requests to the lot list");
await show("/lots?herb=ashwagandha&grade=A,B&moisture_pct[lte]=8");
await show("/lots?moisture_max=8");
await show("/lots?listed_on=2026-03-14&has_buyer=false");
await show("/lots?price_per_kg[gte]=300&price_per_kg[lt]=430&has_lab_report=true");

console.log("\n3. The login decides whose orders come back");
await show("/orders", "tok_b17");
await show("/orders?status=paid", "tok_b17");
await show("/orders?lot_id=206", "tok_b17");
await show("/orders?buyer_id=b_42", "tok_b17");

console.log("\n4. One date read in two time zones");
const payments = [
  ["pay_1", "2026-03-13T23:20"], ["pay_2", "2026-03-14T00:40"], ["pay_3", "2026-03-14T05:10"],
  ["pay_4", "2026-03-14T11:30"], ["pay_5", "2026-03-14T23:50"], ["pay_6", "2026-03-15T02:15"],
].map(([id, ist]) => ({ id, ist, paid_at: Date.parse(`${ist}:00+05:30`) }));
console.log(`payments in IST  ${payments.map((p) => `${p.id} ${p.ist.slice(5, 10)} ${p.ist.slice(11)}`).join("  ")}`);
const utcStart = Date.UTC(2026, 2, 14);
const istStart = istDayStart("2026-03-14", "paid_on");
for (const [label, start] of [["UTC", utcStart], ["IST", istStart]]) {
  const picked = payments.filter((p) => p.paid_at >= start && p.paid_at < start + DAY_MS).map((p) => p.id);
  console.log(`paid_on=2026-03-14 read in ${label}  from ${iso(start)} to ${iso(start + DAY_MS)}`);
  console.log(`  picks ${picked.join(" ")}`);
}

console.log("\n5. The cursor is tied to its filters");
const page1 = await show("/lots?herb=ashwagandha&grade=A,B&limit=2");
const cursor = page1.meta.next_cursor;
console.log(`  next_cursor ${cursor} holds ${Buffer.from(cursor, "base64url").toString("utf8")}`);
await show(`/lots?grade=B,A&herb=ashwagandha&limit=2&cursor=${cursor}`);
await show(`/lots?herb=ashwagandha&grade=A&limit=2&cursor=${cursor}`);

server.close();
```

Save the file as filtering.mjs and run `node filtering.mjs` in a terminal.

```plaintext
1. Parse filters into SQL with placeholders
?herb=ashwagandha&grade=A,B&moisture_pct[lte]=8
  WHERE herb = $1 AND grade = ANY($2) AND moisture_pct <= $3
  params ["ashwagandha",["A","B"],8]
?price_per_kg[gte]=300&price_per_kg[lt]=430
  WHERE price_per_kg >= $1 AND price_per_kg < $2
  params [300,430]
?listed_on=2026-03-14
  WHERE listed_at >= $1 AND listed_at < $2
  params ["2026-03-13T18:30:00.000Z","2026-03-14T18:30:00.000Z"]
?has_lab_report=true&has_buyer=false
  WHERE lab_report = $1 AND buyer_id IS NULL
  params [true]
?village=Manasa' OR '1'='1
  WHERE village = $1
  params ["Manasa' OR '1'='1"]
?moisture_max=8
  400 invalid_filter: unknown filter field "moisture_max". Allowed: herb, grade, village, moisture_pct, price_per_kg, listed_on, has_lab_report, has_buyer
?moisture_pct[like]=8
  400 invalid_filter: moisture_pct does not support [like]. Allowed: eq, gte, lte
?grade=A&grade=B
  400 invalid_filter: grade appears twice. Send one comma list such as grade=A,B
?herb=Ashwagandha
  400 invalid_filter: herb must be one of ashwagandha, isabgol, kalonji
?has_lab_report=yes
  400 invalid_filter: has_lab_report must be true or false
?listed_on=14/03/2026
  400 invalid_filter: listed_on must be a date like 2026-03-14
Boolean("false") gives true while "false" === "true" gives false

2. Requests to the lot list
GET /lots?herb=ashwagandha&grade=A,B&moisture_pct[lte]=8
  200 rows=3  filters: grade=A,B&herb=ashwagandha&moisture_pct[lte]=8
  211  ashwagandha B   7%  ₹325/kg  1800 kg  Manasa
  208  ashwagandha B   8%  ₹335/kg  1500 kg  Jawad
  205  ashwagandha A   8%  ₹445/kg   900 kg  Manasa
GET /lots?moisture_max=8
  400 invalid_filter: unknown filter field "moisture_max". Allowed: herb, grade, village, moisture_pct, price_per_kg, listed_on, has_lab_report, has_buyer
GET /lots?listed_on=2026-03-14&has_buyer=false
  200 rows=3  filters: has_buyer=false&listed_on=2026-03-14
  212  isabgol     B  10%  ₹118/kg  4000 kg  Jiran
  211  ashwagandha B   7%  ₹325/kg  1800 kg  Manasa
  210  ashwagandha A   9%  ₹430/kg   700 kg  Rampura
GET /lots?price_per_kg[gte]=300&price_per_kg[lt]=430&has_lab_report=true
  200 rows=3  filters: has_lab_report=true&price_per_kg[gte]=300&price_per_kg[lt]=430
  211  ashwagandha B   7%  ₹325/kg  1800 kg  Manasa
  208  ashwagandha B   8%  ₹335/kg  1500 kg  Jawad
  201  ashwagandha A   7%  ₹420/kg  1200 kg  Manasa

3. The login decides whose orders come back
GET /orders  (token tok_b17)
  server SQL  WHERE buyer_id = $1  ["b_17"]
  200 rows=2  filters: (none)
  order 9001  lot 208  paid       ₹5,02,500
  order 9004  lot 207  placed     ₹3,55,000
GET /orders?status=paid  (token tok_b17)
  server SQL  WHERE buyer_id = $1 AND status = $2  ["b_17","paid"]
  200 rows=1  filters: status=paid
  order 9001  lot 208  paid       ₹5,02,500
GET /orders?lot_id=206  (token tok_b17)
  server SQL  WHERE buyer_id = $1 AND lot_id = $2  ["b_17",206]
  200 rows=0  filters: lot_id=206
GET /orders?buyer_id=b_42  (token tok_b17)
  400 invalid_filter: unknown filter field "buyer_id". Allowed: status, lot_id

4. One date read in two time zones
payments in IST  pay_1 03-13 23:20  pay_2 03-14 00:40  pay_3 03-14 05:10  pay_4 03-14 11:30  pay_5 03-14 23:50  pay_6 03-15 02:15
paid_on=2026-03-14 read in UTC  from 2026-03-14T00:00:00.000Z to 2026-03-15T00:00:00.000Z
  picks pay_4 pay_5 pay_6
paid_on=2026-03-14 read in IST  from 2026-03-13T18:30:00.000Z to 2026-03-14T18:30:00.000Z
  picks pay_2 pay_3 pay_4 pay_5

5. The cursor is tied to its filters
GET /lots?herb=ashwagandha&grade=A,B&limit=2
  200 rows=2  filters: grade=A,B&herb=ashwagandha
  211  ashwagandha B   7%  ₹325/kg  1800 kg  Manasa
  210  ashwagandha A   9%  ₹430/kg   700 kg  Rampura
  next_cursor eyJmIjoiOGZiZDI5NmNhM2NhIiwiayI6MjEwfQ holds {"f":"8fbd296ca3ca","k":210}
GET /lots?grade=B,A&herb=ashwagandha&limit=2&cursor=eyJmIjoiOGZiZDI5NmNhM2NhIiwiayI6MjEwfQ
  200 rows=2  filters: grade=A,B&herb=ashwagandha
  208  ashwagandha B   8%  ₹335/kg  1500 kg  Jawad
  205  ashwagandha A   8%  ₹445/kg   900 kg  Manasa
GET /lots?herb=ashwagandha&grade=A&limit=2&cursor=eyJmIjoiOGZiZDI5NmNhM2NhIiwiayI6MjEwfQ
  400 cursor_filter_mismatch: cursor was made for other filters. Drop the cursor to start a new list
```

Here is what each part of the code does.

1. **LOT_FILTERS and ORDER_FILTERS.** Map public names to a column and type and allowed operators.
2. **parseFilters.** Rejects unknown fields and operators and repeated keys. It reads lists and numbers and IST dates and booleans.
3. **toSql and matches.** Turn each condition into SQL with placeholders and an in memory test.
4. **listOrders.** Puts the buyer from the token before every client filter.
5. **Parts 4 and 5.** Read one date in two zones and tie each cursor to its filters.

Notice that the injection string matched nothing. The UTC reading dropped pay_2 and pay_3 and pulled in pay_6. Reordering grades kept the cursor valid while dropping grade B broke it.

Try these changes yourself.

1. Add a `weight_kg` filter with `gte` and `lte` and plan its index.
2. Let a staff token filter orders by `buyer_id` while buyers still get a 400.
3. Remove the fingerprint check and change filters between pages to see rows skipped.

---

## 14. Common Mistakes

These come from treating filters as a small convenience.

- Ignoring unknown filter fields instead of returning 400.
- Taking the user or tenant id from a query parameter.
- Reading a bare date as a UTC day for users in India.
- Ending a day at 23:59:59 instead of the next midnight.
- Parsing booleans with a truthy check.
- Gluing filter values into SQL text.
- Letting a cursor survive a change of filters.

---

## 15. Interview Questions

Filter questions mix API design with security and databases.

| Question | Short Answer |
|---|---|
| How would you design filter parameters? | Equality like `status=paid` plus comma lists and bracket operators with an allow list per endpoint. |
| What should an unknown filter return? | A 400 that lists the allowed fields. Ignoring it returns rows the client never asked for. |
| How do you filter by date for Indian users? | Treat a bare date as an IST day and turn it into a UTC start and an exclusive end. |
| How do you stop SQL injection in filters? | Columns come from the allow list and values are bound as parameters. |
| Can a filter enforce access control? | No. Scope comes from the token and filters only narrow it. |
| When would you support OR? | Inside one field as a list. Across fields through named views or a parsed language with limits. |
| How do filters affect cursors? | The cursor holds a filter fingerprint and a changed filter gets a 400. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Fields join with AND while a comma list means OR within one field.
- Bracket operators express ranges such as `price[gte]=100`.
- A bare date is a day in a documented zone with an exclusive end.
- Anything outside the allow list gets a clear 400.
- Values go in placeholders and the login scope always comes first.
- Index common combinations and tie each cursor to its filters.

The next lesson **Searching** handles the free text a user types into a search box.
