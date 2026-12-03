# Sorting

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/sorting

Every list endpoint returns rows in some order. Buyers want the cheapest marble first and yard owners want new listings on top. The **sort parameter** lets the client choose. It looks small but it touches security and correctness and speed. A value pasted into SQL is an injection hole and a missing tiebreaker makes pages repeat rows.

![The client sends sort as minus rate then name. The API checks each field in the allow list and builds fixed SQL with id added last. An index returns the rows and the reply echoes the sort](../images/sorting/overview.png)

*Six steps between a sort value and a sorted page.*

This lesson covers sort styles and allow lists and the injection risk in ORDER BY. It explains default sorts and tiebreakers and sorts on several or computed fields. Then it covers text collation and cursors and indexes. A marble market app in Kishangarh shows each mistake in one month.

---

## 1. Understanding the Words

These terms appear in every discussion about ordering a list.

- **Sort parameter:** The query parameter that names the order such as `sort=-rate`.
- **Sort field:** A public name the client may sort by. The server maps it to a column.
- **Allow list:** The fixed set of sort fields an endpoint accepts.
- **Default sort:** The order used when the client sends no sort.
- **Tiebreaker:** A unique column added last so equal values keep a fixed order.
- **Computed field:** A value worked out at query time such as area from length and width.
- **Collation:** The rules a database uses to compare text.

> 💡 **Think of It Like This**
> 
> Think about the points table at a colony cricket tournament. Boys keep asking the scorer for the teams in different orders.
> 
> He offers points and wins and team name. Points is the usual order. Asked to rank teams by the captain's height he says that is not an option. Two teams on 8 points are split by net run rate and then by registration number so the chart never changes between looks.
> 
> He keeps a tally sheet for each order so he answers in seconds. Hindi and English team names follow one alphabet rule. A boy who stopped at rank 6 starts again if he switches order.
> 
> **The three orders are the allow list and points is the default sort. Refusing the captain's height is the 400. Net run rate is a second sort field and the registration number is the tiebreaker. The tally sheets are indexes and the alphabet rule is the collation. Rank 6 is a cursor that fits only its own sort.**

---

## 2. Pick One Sort Style for the Whole API

Public APIs spell sort in a few common ways and one API should use only one.

| Style | Example | Seen In | Trade Off |
|---|---|---|---|
| Minus for descending | `sort=-rate,name` | The JSON:API spec | Short and handles many fields |
| Separate order | `sort=rate&order=desc` | Many older APIs | One field and one direction |
| Two named parameters | `sort_by=rate&sort_dir=desc` | GitHub with sort and direction | Clear but one field |
| Direction as a word | `order_by=rate desc,name` | Google AIP 132 | Readable but the space needs encoding |

The minus style suits most new APIs because one value holds several fields. Avoid a plus sign for ascending. A query string turns `+` into a space so the server receives `" rate"`.

> **Golden Rule**
> 
> One API gets one sort style. Clients should never check which list uses `order` and which uses `direction`.

---

## 3. Accept Only the Fields You Offer

The client sends public names. The server maps each name to fixed SQL text so nothing the client typed reaches the query.

```js
const SORTS = new Map([
  ["listed_at", "listed_at"],
  ["rate", "rate_per_sqft"],
  ["area", "area_sqft"],
  ["name", 'name COLLATE "und-x-icu"'],
]);

function parseSort(raw) {
  const parts = (raw ?? "-listed_at").split(",");
  if (parts.length > 3) throw badSort("at most 3 sort fields are allowed");
  const seen = new Set();
  return parts.map((part) => {
    const desc = part.startsWith("-");
    const name = desc ? part.slice(1) : part;
    if (!SORTS.has(name)) throw badSort(`unknown sort field "${name}"`);
    if (seen.has(name)) throw badSort(`sort field "${name}" appears twice`);
    seen.add(name);
    return `${SORTS.get(name)} ${desc ? "DESC" : "ASC"}`;
  });
}
```

- **Unknown field:** 400 listing the allowed names.
- **Repeated field:** 400 because `rate,-rate` means nothing clear.
- **Too many or empty fields:** 400 above a cap of three or for `rate,,name`.
- **Exact names:** No trimming and no guessing.

```json
{
  "error": {
    "code": "invalid_sort",
    "message": "unknown sort field \"floor_rate\". Allowed: listed_at, rate, area, name"
  }
}
```

Ignoring a bad field silently is worse because the client shows an unsorted list as sorted. Use a `Map` or `Object.hasOwn` since a plain object also finds `constructor` on its prototype.

---

## 4. Why ORDER BY Is an Injection Hole

Placeholders protect values but cannot stand in for a column name or a direction. So many developers glue the sort value into the SQL string.

```js
const sql = `SELECT id, name, rate_per_sqft FROM slabs ORDER BY ${req.query.sort} LIMIT 20`;
```

Now the client writes part of your SQL.

- **Private columns.** `sort=floor_rate` ranks rows by a column the API never returns and the order leaks the secret.
- **Blind injection.** A CASE expression with a subquery sorts one way when a guess is right. Each request reveals one fact from any table.
- **Error leaks.** A typo comes back as a 500 that may print SQL and table names.

```plaintext
?sort=(CASE WHEN (SELECT substr(email,1,1) FROM admins LIMIT 1)='n' THEN rate_per_sqft ELSE area_sqft END)
```

![Rate sorts fine both ways. Pasted into SQL a private column ranks rows and a CASE expression leaks facts and a typo shows a SQL error. The allow list answers those three with a 400](../images/sorting/injection.png)

*Four values with and without an allow list.*

Raw order helpers in query builders pass strings straight through. Quoting the identifier still lets clients sort by any column. Only the allow list decides what clients may sort by.

---

## 5. A Default Sort and a Hidden Tiebreaker

Every list needs an order even when the client asks for none. Without ORDER BY rows come back in plan order and that can change after a vacuum or a new index.

- Pick a default for each endpoint and document it. Feeds suit newest first and reference data suits name.
- Stripe list endpoints take no sort parameter and return the most recent first. A fixed order is fine when users need no other order.
- Echo the effective sort such as `"sort": "-listed_at"` in the response.

Sort values repeat. Thousands of slabs cost exactly ₹60 and the database may return those ties in a new order on each query. With offset pages one slab shows twice and another never.

So the server appends a unique id to every sort. Clients never ask for it and the docs say ties break by id. It copies the direction of the last field so one index serves the whole ORDER BY.

| Client Sends | Server Runs |
|---|---|
| No sort parameter | `ORDER BY listed_at DESC, id DESC` |
| `sort=rate` | `ORDER BY rate_per_sqft ASC, id ASC` |
| `sort=-rate,name` | `ORDER BY rate_per_sqft DESC, name ASC, id ASC` |

> **Golden Rule**
> 
> Every ORDER BY ends with a unique column. The same request must return the same order every time.

---

## 6. Sorting by Several Fields

A multi field sort works like a phone book. The first field decides and later fields only break its ties.

`sort=-rate,name` means most expensive first and A to Z within one rate.

- Cap fields at two or three.
- Offer only combinations a screen shows since each may need an index.
- Mixed directions need an index with the same mix.

---

## 7. Sorting on Computed and Related Fields

Some useful orders have no column behind them and cost more than they look.

| Sort | Value Comes From | Cost | Cheaper Option |
|---|---|---|---|
| Largest slab | Length times width | Computed for every row | Stored generated column with an index |
| Nearest yard | Distance from the buyer | Differs per buyer so no index fits | Filter to a radius and sort the few left |
| Top rated | Average of reviews | Join and GROUP BY per page | Keep the average on the yard row |
| Yard name | A joined table | Join before every sort | Copy the name onto the slab row |

LIMIT 20 does not help. The database must compute the value for every matching row before it knows which 20 come first.

```sql
ALTER TABLE slabs
  ADD COLUMN area_sqft integer GENERATED ALWAYS AS (length_ft * width_ft) STORED;
CREATE INDEX slabs_area ON slabs (area_sqft, id);
```

A computed sort is fine on 300 filtered rows and painful on 3 lakh.

---

## 8. Sorting Text and Collation

The database compares strings with a collation and the default may not match what users expect.

![Byte order puts Udaipur before banswara and Block 10 before Block 9 and Hindi names after Z. Text rates put ₹1050 before ₹85. A linguistic collation fixes the first three but rates need a number type](../images/sorting/collation.png)

*Three problems a collation fixes and one it cannot.*

- **Case.** A binary or C collation puts every capital before every small letter. Linguistic collations compare letters first and case last.
- **Numbers in text.** Block 9 before Block 10 needs numeric ordering such as the ICU locale `en-u-kn-true`.
- **Hindi and other scripts.** Byte order puts Devanagari or Tamil after all English names while a Hindi locale puts Devanagari first. PostgreSQL with ICU offers `hi-x-icu` and MySQL 8 defaults to `utf8mb4_0900_ai_ci`.
- **Numbers stored as text.** `'1050'` sorts before `'85'` under any collation so fix the column type.

Pick one collation per text field and document it. An index serves an ORDER BY only with the same collation so a sort per user language needs an index per collation.

---

## 9. Sort and Cursor Pagination

A cursor holds the sort values of the last row. They mean something only under the sort that produced them.

For `sort=-rate` the key is rate and id. Add name to the sort and the key grows to match.

![Page 1 uses sort minus rate and its cursor holds that sort with key 140 and 4411. A request with the same sort or none seeks after that key and a changed sort gets 400](../images/sorting/cursor.png)

*The cursor carries its own sort.*

- **Cursor Carries the Sort**: The token holds the sort string. A next link needs only the cursor.
- **Client Repeats the Sort**: The client sends sort on every page and the server rejects a change.

The demo allows both and answers a changed sort with `cursor_sort_mismatch`. A new sort is a fresh list that starts at page 1.

---

## 10. Index Only the Sorts You Offer

The allow list is also an index list. Each offered sort needs a matching index or every page sorts the table.

- Ship a sort option and its index in the same pull request.
- Put equality filters first such as `(yard_id, rate_per_sqft, id)`.
- Log sort usage because an unused index still slows inserts.
- Removing a sort breaks clients so deprecate it first.

---

## 11. A Real Story: The Slab List Anyone Could Sort

Kishangarh in Rajasthan runs one of the largest marble markets in Asia. Yards along the highway stack white Makrana and green Udaipur slabs in the sun.

A startup there lets about 700 yards list 1.8 lakh slabs for builders and contractors. Founder Nirmala Kumawat grew up in her family's yard and developer Yogesh Jhanwar built the API on PostgreSQL in six weeks.

To save time Yogesh wrote `ORDER BY ${sort}`. Within one month four complaints came in.

- **Leaked floor rates.** A rival trader used `sort=floor_rate` to rank slabs by the secret lowest price each yard accepts. A security researcher then read the admin email through a CASE expression.
- **Text rates.** Rates came from Excel as text so cheapest first put ₹1,050 Statuario above ₹85 Makrana.
- **No tiebreaker.** About 14,000 slabs cost ₹60. Contractors saw repeats across pages and some yards never appeared.
- **Computed sort.** Biggest first ran `ORDER BY length_ft * width_ft` at 1.4 seconds a page and CPU hit 90 percent in the evening rush.

> 💡 **Step by Step**
> 
> - Yogesh swapped the pasted value for a map of four sorts with a 400 for any other value.
> - He rotated the admin password and moved floor rates where the API role cannot read them.
> - Rates moved to an integer column backfilled from the text.
> - Every ORDER BY gained id in the direction of the last field.
> - Area became a generated column with an index.
> - Cursors began carrying their sort.
> - Each of the four sorts got one matching index.

![Before the sort went into ORDER BY and rivals ranked floor rates. Text rates put ₹1,050 first and ₹60 slabs repeated and biggest first took 1.4 s. After four mapped sorts and numeric rates every slab showed once and biggest first took 9 ms](../images/sorting/story.png)

*One map and two column fixes closed four problems.*

Nirmala added one line to the review checklist. A new sort ships only with its index and its entry in the allow list.

---

## 12. Build a Safe Sort Parameter in Node.js

This demo runs a slab API with an allow list and a hidden tiebreaker. It also compares collations and shows a cursor carrying its sort.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createServer } from "node:http";

const SORTS = new Map([
  ["listed_at", { sql: "listed_at", value: (s) => s.listedAt }],
  ["rate", { sql: "rate_per_sqft", value: (s) => s.rate }],
  ["area", { sql: "area_sqft", value: (s) => s.area }],
  ["name", { sql: 'name COLLATE "und-x-icu"', value: (s) => s.name }],
]);
const DEFAULT_SORT = "-listed_at";
const MAX_FIELDS = 3;
const DEFAULT_LIMIT = 4;
const byName = new Intl.Collator("en", { sensitivity: "base", numeric: true });

const slabs = [
  [4401, "Makrana Albeta", 85, 9, 5, 610], [4402, "Udaipur Green", 60, 8, 5, 610],
  [4403, "Ambaji White", 60, 10, 6, 615], [4404, "Italian Statuario", 1050, 9, 6, 620],
  [4405, "Rajnagar White", 120, 10, 5, 620], [4406, "Banswara White", 60, 7, 4, 620],
  [4407, "Udaipur Green", 60, 9, 5, 630], [4408, "Makrana Kumari", 450, 11, 6, 635],
  [4409, "Ambaji White", 95, 8, 4, 635], [4410, "Rajnagar White", 85, 12, 6, 640],
  [4411, "Banswara White", 140, 9, 6, 650], [4412, "Makrana Albeta", 85, 6, 4, 650],
].map(([id, name, rate, lengthFt, widthFt, listedAt]) => ({ id, name, rate, area: lengthFt * widthFt, listedAt }));

function parseSort(raw) {
  const text = raw ?? DEFAULT_SORT;
  const parts = text.split(",");
  if (parts.length > MAX_FIELDS) return { error: `at most ${MAX_FIELDS} sort fields are allowed` };
  const fields = [];
  for (const part of parts) {
    const desc = part.startsWith("-");
    const name = desc ? part.slice(1) : part;
    if (name === "") return { error: "sort has an empty field" };
    if (!SORTS.has(name)) return { error: `unknown sort field ${JSON.stringify(name.slice(0, 40))}. Allowed: ${[...SORTS.keys()].join(", ")}` };
    if (fields.some((f) => f.name === name)) return { error: `sort field "${name}" appears twice` };
    fields.push({ name, desc });
  }
  return { text, fields };
}

const tieDir = (fields) => (fields.at(-1).desc ? "DESC" : "ASC");
const orderBy = (fields) => `ORDER BY ${[...fields.map((f) => `${SORTS.get(f.name).sql} ${f.desc ? "DESC" : "ASC"}`), `id ${tieDir(fields)}`].join(", ")}`;
const keyOf = (row, fields) => [...fields.map((f) => SORTS.get(f.name).value(row)), row.id];

function compareKeys(a, b, fields) {
  const dirs = [...fields.map((f) => (f.desc ? -1 : 1)), tieDir(fields) === "DESC" ? -1 : 1];
  for (let i = 0; i < a.length; i++) {
    const diff = typeof a[i] === "string" ? byName.compare(a[i], b[i]) : a[i] - b[i];
    if (diff !== 0) return diff * dirs[i];
  }
  return 0;
}

const makeCursor = (sort, key) => Buffer.from(JSON.stringify({ s: sort, k: key })).toString("base64url");
function readCursor(token) {
  try {
    return JSON.parse(Buffer.from(token, "base64url").toString("utf8"));
  } catch {
    return null;
  }
}

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const send = (status, body) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(body));
  };
  const fail = (code, message) => send(400, { error: { code, message } });
  const token = url.searchParams.get("cursor");
  const cursor = token ? readCursor(token) : null;
  if (token && !cursor) return fail("invalid_cursor", "cursor could not be read");
  const asked = url.searchParams.get("sort");
  if (cursor && asked !== null && asked !== cursor.s) {
    return fail("cursor_sort_mismatch", `cursor belongs to sort "${cursor.s}". Drop the cursor to sort by "${asked}"`);
  }
  const sort = parseSort(cursor ? cursor.s : asked);
  if (sort.error) return fail("invalid_sort", sort.error);
  const limit = Number(url.searchParams.get("limit") ?? DEFAULT_LIMIT);
  let rows = [...slabs].sort((a, b) => compareKeys(keyOf(a, sort.fields), keyOf(b, sort.fields), sort.fields));
  if (cursor) rows = rows.filter((r) => compareKeys(keyOf(r, sort.fields), cursor.k, sort.fields) > 0);
  const data = rows.slice(0, limit);
  const next = rows.length > limit ? makeCursor(sort.text, keyOf(data.at(-1), sort.fields)) : null;
  send(200, { data, meta: { sort: sort.text, next_cursor: next } });
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

async function show(path) {
  const res = await fetch(base + path);
  const body = await res.json();
  console.log(`GET ${path}`);
  if (res.status !== 200) {
    console.log(`  ${res.status} ${body.error.code}: ${body.error.message}`);
    return body;
  }
  console.log(`  ${res.status} sort=${body.meta.sort}`);
  for (const s of body.data) console.log(`  ${String(s.id).padEnd(6)}${s.name.padEnd(19)}₹${String(s.rate).padEnd(6)}${s.area} sqft`);
  return body;
}

console.log("1. Parse the sort parameter");
const queries = ["", "sort=rate", "sort=-rate,name", "sort=-area", "sort=floor_rate", "sort=(CASE+WHEN+1=1+THEN+rate+END)", "sort=+rate", "sort=constructor", "sort=rate,-rate", "sort=rate,area,name,listed_at", "sort=rate,,name"];
for (const q of queries) {
  const result = parseSort(new URLSearchParams(q).get("sort"));
  console.log(q ? `?${q}` : "(no sort parameter)");
  console.log(`  ${result.error ? `400 invalid_sort: ${result.error}` : orderBy(result.fields)}`);
}

console.log("\n2. Requests to the slab list");
await show("/slabs");
await show("/slabs?sort=rate");
await show("/slabs?sort=-rate,name");
await show("/slabs?sort=-area&limit=5");
await show("/slabs?sort=floor_rate");

console.log("\n3. Rates stored as text and as numbers");
const rates = ["1050", "120", "85", "60", "450"];
console.log(`text    ${[...rates].sort().join(" ")}`);
console.log(`number  ${rates.map(Number).sort((a, b) => a - b).join(" ")}`);

console.log("\n4. Three ways to sort stone names");
const names = ["Udaipur Green", "banswara white", "Block 10", "मकराना", "Block 9", "Ambaji White"];
console.log(`code units   ${[...names].sort().join(", ")}`);
console.log(`en collator  ${[...names].sort(byName.compare).join(", ")}`);
console.log(`hi collator  ${[...names].sort(new Intl.Collator("hi", { numeric: true }).compare).join(", ")}`);

console.log("\n5. The cursor carries the sort");
const page1 = await show("/slabs?sort=-rate&limit=3");
const cursor = page1.meta.next_cursor;
console.log(`  next_cursor ${cursor} holds ${Buffer.from(cursor, "base64url").toString("utf8")}`);
await show(`/slabs?sort=-rate&limit=3&cursor=${cursor}`);
await show(`/slabs?limit=3&cursor=${cursor}`);
await show(`/slabs?sort=area&limit=3&cursor=${cursor}`);

server.close();
```

Save the file as sorting.mjs and run `node sorting.mjs` in a terminal.

```plaintext
1. Parse the sort parameter
(no sort parameter)
  ORDER BY listed_at DESC, id DESC
?sort=rate
  ORDER BY rate_per_sqft ASC, id ASC
?sort=-rate,name
  ORDER BY rate_per_sqft DESC, name COLLATE "und-x-icu" ASC, id ASC
?sort=-area
  ORDER BY area_sqft DESC, id DESC
?sort=floor_rate
  400 invalid_sort: unknown sort field "floor_rate". Allowed: listed_at, rate, area, name
?sort=(CASE+WHEN+1=1+THEN+rate+END)
  400 invalid_sort: unknown sort field "(CASE WHEN 1=1 THEN rate END)". Allowed: listed_at, rate, area, name
?sort=+rate
  400 invalid_sort: unknown sort field " rate". Allowed: listed_at, rate, area, name
?sort=constructor
  400 invalid_sort: unknown sort field "constructor". Allowed: listed_at, rate, area, name
?sort=rate,-rate
  400 invalid_sort: sort field "rate" appears twice
?sort=rate,area,name,listed_at
  400 invalid_sort: at most 3 sort fields are allowed
?sort=rate,,name
  400 invalid_sort: sort has an empty field

2. Requests to the slab list
GET /slabs
  200 sort=-listed_at
  4412  Makrana Albeta     ₹85    24 sqft
  4411  Banswara White     ₹140   54 sqft
  4410  Rajnagar White     ₹85    72 sqft
  4409  Ambaji White       ₹95    32 sqft
GET /slabs?sort=rate
  200 sort=rate
  4402  Udaipur Green      ₹60    40 sqft
  4403  Ambaji White       ₹60    60 sqft
  4406  Banswara White     ₹60    28 sqft
  4407  Udaipur Green      ₹60    45 sqft
GET /slabs?sort=-rate,name
  200 sort=-rate,name
  4404  Italian Statuario  ₹1050  54 sqft
  4408  Makrana Kumari     ₹450   66 sqft
  4411  Banswara White     ₹140   54 sqft
  4405  Rajnagar White     ₹120   50 sqft
GET /slabs?sort=-area&limit=5
  200 sort=-area
  4410  Rajnagar White     ₹85    72 sqft
  4408  Makrana Kumari     ₹450   66 sqft
  4403  Ambaji White       ₹60    60 sqft
  4411  Banswara White     ₹140   54 sqft
  4404  Italian Statuario  ₹1050  54 sqft
GET /slabs?sort=floor_rate
  400 invalid_sort: unknown sort field "floor_rate". Allowed: listed_at, rate, area, name

3. Rates stored as text and as numbers
text    1050 120 450 60 85
number  60 85 120 450 1050

4. Three ways to sort stone names
code units   Ambaji White, Block 10, Block 9, Udaipur Green, banswara white, मकराना
en collator  Ambaji White, banswara white, Block 9, Block 10, Udaipur Green, मकराना
hi collator  मकराना, Ambaji White, banswara white, Block 9, Block 10, Udaipur Green

5. The cursor carries the sort
GET /slabs?sort=-rate&limit=3
  200 sort=-rate
  4404  Italian Statuario  ₹1050  54 sqft
  4408  Makrana Kumari     ₹450   66 sqft
  4411  Banswara White     ₹140   54 sqft
  next_cursor eyJzIjoiLXJhdGUiLCJrIjpbMTQwLDQ0MTFdfQ holds {"s":"-rate","k":[140,4411]}
GET /slabs?sort=-rate&limit=3&cursor=eyJzIjoiLXJhdGUiLCJrIjpbMTQwLDQ0MTFdfQ
  200 sort=-rate
  4405  Rajnagar White     ₹120   50 sqft
  4409  Ambaji White       ₹95    32 sqft
  4412  Makrana Albeta     ₹85    24 sqft
GET /slabs?limit=3&cursor=eyJzIjoiLXJhdGUiLCJrIjpbMTQwLDQ0MTFdfQ
  200 sort=-rate
  4405  Rajnagar White     ₹120   50 sqft
  4409  Ambaji White       ₹95    32 sqft
  4412  Makrana Albeta     ₹85    24 sqft
GET /slabs?sort=area&limit=3&cursor=eyJzIjoiLXJhdGUiLCJrIjpbMTQwLDQ0MTFdfQ
  400 cursor_sort_mismatch: cursor belongs to sort "-rate". Drop the cursor to sort by "area"
```

Here is what each part of the code does.

1. **SORTS.** A Map from public names to SQL text. It has no prototype names so `constructor` fails.
2. **parseSort.** Reads a leading minus as descending and rejects unknown and repeated and empty fields.
3. **orderBy and compareKeys.** Add id last in the last field's direction and compare text with a numeric English collator.
4. **The server.** Echoes the sort in meta and stores it in the cursor.
5. **Parts 3 and 4.** Sort rates as text and numbers and names three ways.

Notice the four ₹60 slabs in id order and the two 54 sqft slabs with the higher id first. The plus sign arrived as a space and a changed sort was refused.

Try these changes yourself.

1. Add a `yard` sort field and decide its index first.
2. Change MAX_FIELDS to 2 and run part 1 again.
3. Remove the id from keyOf and page through `sort=rate&limit=2` to find the missing ₹60 slabs.

---

## 13. Common Mistakes

These come from treating sort as a small feature.

- Pasting the sort value into ORDER BY.
- Ignoring an unknown sort field instead of returning 400.
- Letting clients sort by private columns.
- No default sort and no unique tiebreaker.
- Sorting numbers stored as text.
- Computing a sort value for every row on every page.
- Accepting a cursor after the sort changed.

---

## 14. Interview Questions

Sorting questions check security and correctness together.

| Question | Short Answer |
|---|---|
| How would you design a sort parameter? | One style such as `sort=-price,name` across the API with an allow list of fields. |
| Why not put the sort value into SQL? | Placeholders cannot bind column names. The value becomes SQL and allows injection. |
| What should an unknown sort field return? | A 400 with a clear code and the allowed fields. |
| Why add a hidden tiebreaker? | Equal values come back in any order. A unique id stops repeats and gaps across pages. |
| How do you sort by a computed value cheaply? | Store it in a generated or copied column and index it. |
| Why can text sort in a surprising order? | The collation decides. Byte order puts capitals first and other scripts after English. |
| What if the sort changes during cursor paging? | The key belongs to the old sort so the server returns 400 and the client restarts. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Use one sort style such as `sort=-rate,name` across the API.
- Map public sort names to fixed SQL and reject the rest with a 400.
- Give every list a default sort and end every sort with a unique id.
- Computed and joined sorts need a stored and indexed column.
- Choose a collation for text and store numbers as numbers.
- Cursors carry their sort and every offered sort has an index.

The next lesson **Filtering** designs the parameters that narrow a list before it is sorted and paged.
